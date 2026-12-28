//! REACH-24: the fifth play identifies the winner of the first trick.
use super::reach21_six::DeclTables;
use super::reach21_zero::{tiles, viewer_bits, FULL};
use rob_core::{
    algebra_for, compile_total_support, domino_from_id, natural_incidence, validate_symbolic_trace,
    AbstractCells, DominoSet, Play, Seat, SymbolicTraceCertificate, GAME_DECLARATIONS, PIPS,
};
use std::collections::HashSet;
use std::fmt::Write;

struct Context<'a> {
    table: &'a DeclTables,
    lead: u32,
    suit: u32,
    trump: u32,
    checked: HashSet<(usize, usize, u32, u32, u32)>,
}

impl Context<'_> {
    fn certify(&mut self, out: u32, w: usize, void: usize) {
        let key = (
            w,
            void,
            (out & self.lead).count_ones(),
            (out & self.suit).count_ones(),
            (out & self.trump).count_ones(),
        );
        if !self.checked.insert(key) {
            return;
        }
        // Reserve the strongest eligible winner, then lead with a remaining
        // leadable tile if the winner cannot itself lead this context.
        let algebra = algebra_for(self.table.contracts[0].declaration());
        let q = algebra.led_suit(tiles(out & self.lead).next().unwrap());
        let wins_off = void & w != 0;
        let best = tiles(out & if wins_off { self.trump } else { self.suit })
            .max_by_key(|&id| algebra.trick_key(id, q))
            .unwrap();
        let winner = w.trailing_zeros() as usize + 1;
        let mut remaining = out ^ (1 << best.index());
        let follows = |s: usize| s != 0 && void & (1 << (s - 1)) == 0;
        let leader = if self.lead & (1 << best.index()) != 0 {
            winner
        } else {
            (1..4).find(|&s| s != winner && follows(s)).unwrap_or(0)
        };
        let mut plays = [None; 4];
        plays[winner] = Some(best);
        for s in [leader, 1, 2, 3, 0] {
            if plays[s].is_some() {
                continue;
            }
            let choices = if s == leader {
                self.lead
            } else if follows(s) || (s == 0 && remaining & self.suit != 0) {
                self.suit
            } else if wins_off {
                !self.suit
            } else {
                !(self.suit | self.trump)
            };
            let id = tiles(remaining & choices).next().unwrap();
            remaining ^= 1 << id.index();
            plays[s] = Some(id);
        }
        let mut trace: Vec<_> = (0..4)
            .map(|i| {
                let s = (leader + i) % 4;
                Play {
                    actor: Seat::ALL[s],
                    domino: plays[s].unwrap(),
                }
            })
            .collect();
        // A seat that showed void cannot have held a follower for
        // its next lead. At least four outside tiles are off suit.
        let second = tiles(remaining & if wins_off { !self.suit } else { FULL })
            .next()
            .unwrap();
        remaining ^= 1 << second.index();
        trace.push(Play {
            actor: Seat::ALL[winner],
            domino: second,
        });
        let pool: Vec<_> = tiles(FULL ^ out).collect();
        let possible = std::array::from_fn(|s| {
            pool.iter()
                .map(|id| void & (1 << s) == 0 || self.suit & (1 << id.index()) == 0)
                .collect()
        });
        let mut k = [6; 3];
        k[winner - 1] = 5;
        let cells = AbstractCells::new(pool.len(), possible, k).unwrap();
        let cert = SymbolicTraceCertificate {
            viewer: Seat::ALL[0],
            viewer_initial_hand: DominoSet::from_ids(tiles(remaining | viewer_bits(&trace))),
            contract: self.table.contracts[leader],
            trace,
            claimed_pool: DominoSet::from_ids(pool),
            claimed_final: compile_total_support(&cells, None),
        };
        validate_symbolic_trace(&cert).unwrap_or_else(|e| {
            panic!(
                "{e:?} {key:?} {:?} {:?} {out:x} suit {:x}",
                cert.trace, cert.contract, self.suit
            )
        });
    }
}

fn count(contexts: &mut [Context<'_>], out: u32, excluded: Option<u32>) -> [u64; 3] {
    // D and the two winner-constrained unions. At most 63 distinct
    // denied sets. Each has <=5 tiles, so even the smallest nonvoid
    // hand can take them all. The denied tiles recover the missing
    // edges at void seats. If five fill the sole accepting hand,
    // that hand is forced and its five tiles recover the same key.
    let mut seen = [(0u32, [0u8; 3]); 128];
    let mut totals = [1; 3];
    let mut unrestricted = false;
    for c in contexts {
        if c.lead & out == 0 {
            continue;
        }
        let n = (out & c.suit).count_ones();
        if !unrestricted && n >= 3 {
            for w in [2, 4] {
                c.certify(out, w, 0)
            }
            unrestricted = true;
        }
        let denied = c.suit & !out;
        if denied == 0 || denied.count_ones() > 5 {
            continue;
        }
        let mut slot = (denied.wrapping_mul(0x9e3779b9) >> 25) as usize;
        while seen[slot].0 != 0 && seen[slot].0 != denied {
            slot = (slot + 1) % seen.len()
        }
        seen[slot].0 = denied;
        let masks = &mut seen[slot].1;
        // Eleven outside, at most seven following. For D there are
        // always enough discards. A void winner must trump off suit.
        // A following winner must keep all hidden discards below suit.
        let can_cut = out & c.trump != 0;
        let safe = (out & !(c.suit | c.trump)).count_ones();
        for v in 1usize..7 {
            let needed = v.count_ones();
            if n + needed < 3 {
                continue;
            }
            let bit = 1 << v;
            if masks[0] & bit == 0 {
                masks[0] |= bit;
                totals[0] += 1
            }
            for (i, w) in [(1, 2), (2, 4)] {
                if masks[i] & bit != 0 {
                    continue;
                }
                let wins = if v & w != 0 { can_cut } else { safe >= needed };
                if wins {
                    c.certify(out, w, v);
                    masks[i] |= bit;
                    totals[i] += 1;
                }
            }
        }
    }
    assert!(unrestricted, "outside {out:x}");
    if let Some(d) = excluded {
        assert!(seen.iter().any(|&(a, m)| a == d && m[0] & 4 != 0));
        assert!(
            !seen.iter().any(|&(a, m)| a == d && m[1] & 4 != 0),
            "Unwon admitted: outside {out:x}, denied {d:x}"
        );
    }
    totals
}

/// Enumerate labelled complements and compare only after both unions close.
pub fn receipt() -> String {
    let tables: Vec<_> = GAME_DECLARATIONS.into_iter().map(DeclTables::new).collect();
    let mut contexts = Vec::new();
    for table in &tables {
        let algebra = algebra_for(table.contracts[0].declaration());
        for q in table.lead_ctxs {
            let lead = table.lead_mask[q];
            let suit = table.follow_mask[q];
            let trump = algebra
                .powered()
                .iter()
                .fold(0u32, |b, id| b | (1 << id.index()))
                & !suit;
            contexts.push(Context {
                table,
                lead,
                suit,
                trump,
                checked: HashSet::new(),
            });
        }
    }
    let incidence = |p| {
        natural_incidence(PIPS[p])
            .iter()
            .fold(0u32, |b, id| b | (1 << id.index()))
    };
    let small = FULL & !(incidence(4) | incidence(5) | incidence(6));
    // REACH-25: all small tiles except 3:3, plus 6:5 and 6:6.
    let double_three = tiles(small & incidence(3))
        .find(|&id| domino_from_id(id).is_double())
        .unwrap();
    let high = tiles(incidence(6))
        .filter(|&id| {
            let tile = domino_from_id(id);
            tile.is_double() || tile.contains(PIPS[5])
        })
        .fold(0u32, |b, id| b | (1 << id.index()));
    let unwon = (small ^ (1 << double_three.index())) | high;
    assert_eq!(unwon.count_ones(), 11);
    count(&mut contexts, unwon, Some(incidence(6) & !unwon));
    let mut out = (1u32 << 11) - 1;
    let mut totals = [0u64; 3];
    let mut pools = 0;
    while out <= FULL {
        pools += 1;
        for (sum, n) in totals.iter_mut().zip(count(&mut contexts, out, None)) {
            *sum += n
        }
        let low = out & out.wrapping_neg();
        let next = out + low;
        out = next | (((next ^ out) >> 2) / low);
    }
    let [d, partner, right] = totals;
    let mut result = format!(
        "REACH-25 Unwon excluded at [6, 5, 6]\n{pools} pools each, lead and follow = {d}\n"
    );
    for (profile, n) in [([6, 5, 6], partner), ([6, 6, 5], right)] {
        writeln!(result, "{profile:?} {} excluded, {n} supports", d - n).unwrap();
    }
    assert_eq!(
        (pools, totals),
        (21_474_180, [3_667_406_310, 3_474_948_235, 3_474_948_235]),
        "{result}"
    );
    result
}
