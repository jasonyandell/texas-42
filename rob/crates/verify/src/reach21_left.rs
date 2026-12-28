//! REACH-26: left leads or answers the viewer.
use super::reach21_six::DeclTables;
use super::reach21_zero::{tiles, viewer_bits, FULL};
use rob_core::{
    algebra_for, compile_total_support, validate_symbolic_trace, AbstractCells, DominoSet, Play,
    Seat, SymbolicTraceCertificate, GAME_DECLARATIONS,
};

struct Context<'a> {
    table: &'a DeclTables,
    lead: u32,
    suit: u32,
    trump: u32,
    checked: Vec<u64>,
}

impl Context<'_> {
    fn certify(&mut self, out: u32, w: usize, void: usize, answer: usize, tail: [u32; 2]) {
        let key = (
            w,
            answer,
            void,
            (out & self.lead).count_ones(),
            (out & self.suit).count_ones(),
            (out & self.trump).count_ones(),
        );
        // One bit per second void context (8 means none) and winner.
        let index = ((void * 8 + key.3 as usize) * 8 + key.4 as usize) * 8 + key.5 as usize;
        let bit = 1u64 << (answer + 9 * w);
        if self.checked[index] & bit != 0 {
            return;
        }
        self.checked[index] |= bit;
        // Reserve the strongest eligible winner, then lead with a remaining
        // leadable tile if the winner cannot itself lead this context.
        let algebra = algebra_for(self.table.contracts[0].declaration());
        let q = algebra.led_suit(tiles(out & self.lead & !tail[0] & !tail[1]).next().unwrap());
        let wins_off = void & w != 0 || (w == 0 && key.4 + void.count_ones() == 3);
        let best = tiles(out & !tail[0] & !tail[1] & if wins_off { self.trump } else { self.suit })
            .max_by_key(|&id| algebra.trick_key(id, q))
            .unwrap();
        let winner = if w == 0 { 0 } else { 1 };
        let mut remaining = (out ^ tail[0] ^ tail[1]) ^ (1 << best.index());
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
        let extra = if answer == 8 {
            0
        } else {
            self.table.follow_mask[answer]
        };
        let mut append = |seat: usize, choices: u32| {
            trace.push(Play {
                actor: Seat::ALL[seat],
                domino: tiles(choices).next().unwrap(),
            });
        };
        if winner == 1 {
            let second = remaining & if wins_off { !self.suit } else { FULL };
            append(1, second);
            remaining ^= second & second.wrapping_neg();
        } else {
            append(0, tail[0]);
            append(1, tail[1]);
        }
        let pool: Vec<_> = tiles(FULL ^ out).collect();
        let possible = std::array::from_fn(|s| {
            pool.iter()
                .map(|id| {
                    (s != 0 || extra & (1 << id.index()) == 0)
                        && (void & (1 << s) == 0 || self.suit & (1 << id.index()) == 0)
                })
                .collect()
        });
        let k = [5, 6, 6];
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

// Raw missing edges are canonical here. Only tiles denied to both
// partner and right can fill a hand (left, five). In that case every
// additional left denial is redundant. Otherwise each allowed edge
// extends to a deal: after fixing it, the single-seat Hall bounds
// have slack (at most 11,5,5 denied respectively), and each pair
// excludes fewer tiles than the remaining third capacity before fixing.
fn count(contexts: &mut [Context<'_>], out: u32, seen: &mut Vec<u64>) -> u64 {
    seen.clear();
    for c in contexts {
        if out & c.lead == 0 {
            continue;
        }
        let n = (out & c.suit).count_ones();
        let a = c.suit & !out;
        // Six denied require two voids (one outside follower).
        // No single hidden hand can take six: left has five slots,
        // and a void left cannot cut a seven-tile suit (trump or no-trump).
        if a.count_ones() > 5 {
            continue;
        }
        let safe = out & !(c.suit | c.trump);
        let cuts = out & c.trump;
        for v in 0usize..7 {
            let k = v.count_ones();
            if n + k < 3 {
                continue;
            }
            let left_void = v & 1 != 0;
            // High word: union denied to left. Low word: common
            // denied set and two-bit seat mask for partner and right.
            let base = (u64::from(a & if left_void { FULL } else { 0 }) << 32)
                | (if v >= 2 && a != 0 {
                    u64::from(a) * 8 + (v >> 1) as u64
                } else {
                    0
                });
            // A cut needs one trump. A following winner needs
            // a harmless discard for each void. At least four tiles
            // are off suit, enough for a void winner to lead again.
            let left_wins = if left_void {
                cuts != 0
            } else {
                safe.count_ones() >= k
            };
            if left_wins {
                seen.push(base);
                c.certify(out, 1, v, 8, [0, 0]);
            }
            // A second follow adds nothing
            // unless left was void: in that case left may have been
            // unable to cut. Otherwise left can already win as above.
            // Reserve the viewer's lead and left's response first.
            // The viewer can also cut: every first follower outside
            // must then be played by a hidden seat. Both later plays
            // are off suit and one trump must survive for the cut.
            let cut = n + k == 3;
            if (cut && cuts == 0) || (!cut && safe.count_ones() < k) {
                continue;
            }
            for q in c.table.lead_ctxs {
                let b = c.table.follow_mask[q];
                let leads = out & c.table.lead_mask[q] & if cut { !c.suit } else { FULL };
                if leads == 0 {
                    continue;
                }
                for show in [false, true] {
                    // Tiles refused by both other seats need left.
                    if show && v == 6 && a & b != 0 {
                        continue;
                    }
                    if !show && !left_void {
                        continue;
                    }
                    // A cut exhausts the first suit.
                    // Preserve one first lead, 4-k followers and k safe
                    // discards after removing both reserved tiles.
                    let answers = out
                        & (if left_void || cut { !c.suit } else { FULL })
                        & if show { !b } else { b };
                    if answers == 0 {
                        continue;
                    }
                    let mut choices = leads;
                    while choices != 0 {
                        let lead = choices & choices.wrapping_neg();
                        choices ^= lead;
                        if cut {
                            let trumps = cuts & !lead;
                            if trumps == 0 {
                                continue;
                            }
                            let valid = answers
                                & !lead
                                & if trumps.count_ones() == 1 {
                                    !trumps
                                } else {
                                    FULL
                                };
                            if valid == 0 {
                                continue;
                            }
                            let extra = if show && !(v == 6 && a.count_ones() == 5) {
                                b & !out
                            } else {
                                0
                            };
                            seen.push(base | (u64::from(extra) << 32));
                            c.certify(
                                out,
                                0,
                                v,
                                if show { q } else { 8 },
                                [lead, valid & valid.wrapping_neg()],
                            );
                            break;
                        }
                        if (out & c.lead & !lead) == 0
                            || (out & c.suit & !lead).count_ones() + k < 4
                        {
                            continue;
                        }
                        let rest = safe & !lead;
                        if rest.count_ones() < k {
                            continue;
                        }
                        let enough = if (out & c.suit & !lead).count_ones() + k == 4 {
                            !c.suit
                        } else {
                            FULL
                        };
                        let eligible = answers
                            & enough
                            & !lead
                            & if rest.count_ones() == k { !safe } else { FULL };
                        let eligible = if (out & c.lead & !lead).count_ones() == 1 {
                            eligible & !c.lead
                        } else {
                            eligible
                        };
                        if eligible == 0 {
                            continue;
                        }
                        let extra = if show && !(v == 6 && a.count_ones() == 5) {
                            b & !out
                        } else {
                            0
                        };
                        seen.push(base | (u64::from(extra) << 32));
                        c.certify(
                            out,
                            0,
                            v,
                            if show { q } else { 8 },
                            [lead, eligible & eligible.wrapping_neg()],
                        );
                        break;
                    }
                }
            }
        }
    }
    seen.sort_unstable();
    seen.dedup();
    seen.len() as u64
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
                checked: vec![0; 7 * 8 * 8 * 8],
            });
        }
    }
    let mut out = (1u32 << 11) - 1;
    let mut seen = Vec::new();
    let mut total = 0;
    let mut pools = 0;
    while out <= FULL {
        pools += 1;
        total += count(&mut contexts, out, &mut seen);
        let low = out & out.wrapping_neg();
        let next = out + low;
        out = next | (((next ^ out) >> 2) / low);
    }
    format!("[5, 6, 6] {pools} pools, {total} supports\n")
}
