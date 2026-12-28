//! REACH-21 opening. Before a trick closes only the lead and follow
//! predicates matter. For a fixed context, permutations within lead,
//! follow-only and off-suit classes preserve legality and support updates.
//! Count labelled pools directly, checking one trace per class histogram.
use super::reach21_six::DeclTables;
use rob_core::{
    all_ids, compile_total_support, validate_symbolic_trace, AbstractCells, DominoId, DominoSet,
    Play, Seat, SymbolicTraceCertificate, GAME_DECLARATIONS,
};
use std::collections::HashSet;
use std::fmt::Write;

const FULL: u32 = (1 << 28) - 1;
fn tiles(bits: u32) -> impl Iterator<Item = DominoId> {
    all_ids().filter(move |id| bits & (1 << id.index()) != 0)
}

struct Context<'a> {
    table: &'a DeclTables,
    lead: u32,
    suit: u32,
    checked: HashSet<([usize; 3], usize, u32, u32)>,
}

impl Context<'_> {
    fn certify(&mut self, k: [usize; 3], void: usize, out: u32) {
        let key = (
            k,
            void,
            (out & self.lead).count_ones(),
            (out & self.suit).count_ones(),
        );
        if !self.checked.insert(key) {
            return;
        }
        let mut remaining = out;
        let mut trace = Vec::new();
        let actors = order(k, void);
        for &actor in actors {
            // Give hidden followers their required tiles first. The viewer can
            // use any leftover off-suit tile iff its whole remaining hand is void.
            let choices = if trace.is_empty() {
                self.lead
            } else if actor == 0 {
                let reserved = (1..=3)
                    .filter(|&s| {
                        k[s - 1] == 6
                            && void & (1 << (s - 1)) == 0
                            && !trace.iter().any(|p: &Play| p.actor == Seat::ALL[s])
                    })
                    .count();
                if (remaining & self.suit).count_ones() as usize > reserved {
                    self.suit
                } else {
                    !self.suit
                }
            } else if void & (1 << (actor - 1)) != 0 {
                !self.suit
            } else {
                self.suit
            };
            let domino = tiles(remaining & choices)
                .next()
                .unwrap_or_else(|| panic!("{key:?} {actor} {remaining:x}"));
            remaining &= !(1 << domino.index());
            trace.push(Play {
                actor: Seat::ALL[actor],
                domino,
            });
        }
        let pool: Vec<_> = tiles(FULL ^ out).collect();
        let possible = std::array::from_fn(|s| {
            pool.iter()
                .map(|id| void & (1 << s) == 0 || self.suit & (1 << id.index()) == 0)
                .collect()
        });
        let cells = AbstractCells::new(pool.len(), possible, k).unwrap();
        let cert = SymbolicTraceCertificate {
            viewer: Seat::ALL[0],
            viewer_initial_hand: DominoSet::from_ids(tiles(remaining | viewer_bits(&trace))),
            contract: self.table.contracts[actors.first().copied().unwrap_or(0)],
            trace,
            claimed_pool: DominoSet::from_ids(pool),
            claimed_final: compile_total_support(&cells, None),
        };
        assert!(validate_symbolic_trace(&cert).is_ok(), "{cert:?}");
    }
}

fn viewer_bits(trace: &[Play]) -> u32 {
    trace
        .iter()
        .filter(|p| p.actor == Seat::ALL[0])
        .fold(0, |bits, p| bits | (1 << p.domino.index()))
}

// Only a prefix of hidden plays can also have a viewer lead.
// Otherwise the hidden block starts the trick (possibly wrapping).
fn order(k: [usize; 3], void: usize) -> &'static [usize] {
    match k {
        [7, 7, 7] => &[],
        [6, 7, 7] if void == 0 => &[1],
        [6, 7, 7] => &[0, 1],
        [7, 6, 7] => &[2],
        [7, 7, 6] => &[3],
        [6, 6, 7] if void & 1 == 0 => &[1, 2],
        [6, 6, 7] => &[0, 1, 2],
        [6, 7, 6] => &[3, 0, 1],
        [7, 6, 6] => &[2, 3],
        _ => unreachable!(),
    }
}

/// Count distinct reachable supports by hidden capacities.
pub fn census() -> Vec<([usize; 3], u64)> {
    let tables: Vec<_> = GAME_DECLARATIONS.into_iter().map(DeclTables::new).collect();
    let mut contexts = Vec::new();
    for table in &tables {
        for q in table.lead_ctxs {
            let lead = table.lead_mask[q];
            let suit = table.follow_mask[q];
            assert_eq!(lead & !suit, 0);
            contexts.push(Context {
                table,
                lead,
                suit,
                checked: HashSet::new(),
            });
        }
    }
    let mut rows = Vec::new();
    for k in [
        [7, 7, 7],
        [6, 7, 7],
        [7, 6, 7],
        [7, 7, 6],
        [6, 6, 7],
        [6, 7, 6],
        [7, 6, 6],
    ] {
        let n = 28 - k.iter().sum::<usize>();
        let mut out = (1u32 << n) - 1;
        let mut pools = 0u64;
        let mut count = 0u64;
        // At most 9 x 7 contexts. Zero is the empty slot.
        let mut seen = [(0u32, 0usize); 128];
        while out <= FULL {
            pools += 1;
            // With no void, choose a suit with enough outside followers.
            let base = contexts
                .iter_mut()
                .find(|c| c.lead & out != 0 && (c.suit & out).count_ones() >= n as u32 - 7)
                .unwrap();
            base.certify(k, 0, out);
            count += 1;
            seen.fill((0, 0));
            if k[0] == 6 || k == [7, 6, 6] {
                for c in &mut contexts {
                    if c.lead & out == 0 {
                        continue;
                    }
                    let denied = c.suit & !out;
                    if denied == 0 {
                        continue;
                    }
                    let outside = (c.suit & out).count_ones();
                    // Left can slough behind viewer or right. Partner can
                    // slough only behind left. A nonvoid hidden follower needs
                    // a second suit tile. At least two outside tiles are off
                    // suit since every suit has at most seven and n >= 8
                    // (two sloughs require n = 9).
                    let masks: &[usize] = match k {
                        [6, 6, 7] if outside >= 2 => &[1, 2, 3],
                        [6, 6, 7] => &[2, 3],
                        [7, 6, 6] => &[4],
                        _ => &[1],
                    };
                    // A nonempty denied set and seat mask uniquely determine
                    // the fiber: even two void seats leave one unrestricted
                    // seat with room for all (<=7) denied tiles here.
                    // The same restriction can have different outside
                    // witnesses. Union their permitted seat masks.
                    let mut slot = (denied.wrapping_mul(0x9e3779b9) >> 25) as usize;
                    while seen[slot].0 != 0 && seen[slot].0 != denied {
                        slot = (slot + 1) % seen.len();
                    }
                    seen[slot].0 = denied;
                    for &mask in masks {
                        if seen[slot].1 & (1 << mask) != 0 {
                            continue;
                        }
                        seen[slot].1 |= 1 << mask;
                        c.certify(k, mask, out);
                        count += 1;
                    }
                }
            }
            // Gosper's successor over all complements of this size.
            let low = out & out.wrapping_neg();
            let next = out + low;
            out = next | (((next ^ out) >> 2) / low);
        }
        if !k.contains(&6) || k == [7, 6, 7] || k == [7, 7, 6] {
            assert_eq!(count, pools)
        }
        rows.push((k, count));
    }
    rows
}

/// Deterministic release receipt.
pub fn receipt() -> String {
    let mut output = String::from("REACH-21 zero completed tricks\n");
    let mut total = 0;
    for (k, count) in census() {
        writeln!(output, "{k:?} {count}").unwrap();
        total += count;
    }
    writeln!(output, "total {total}").unwrap();
    assert_eq!(total, 1_145_980_847, "{output}");
    output
}
