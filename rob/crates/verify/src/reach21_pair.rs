//! REACH-27 at (5,5,6). Left leads or answers, partner answers.
use super::reach21_six::DeclTables;
use super::reach21_zero::{tiles, viewer_bits, FULL};
use rob_core::{
    algebra_for, compile_total_support, validate_symbolic_trace, AbstractCells, DominoSet, Play,
    Seat, SymbolicTraceCertificate, GAME_DECLARATIONS,
};

#[derive(Clone)]
struct Context<'a> {
    table: &'a DeclTables,
    lead: u32,
    suit: u32,
    trump: u32,
    powered: u32,
    checked: Vec<u128>,
}

impl Context<'_> {
    fn certify(&mut self, out: u32, w: usize, void: usize, answer: usize, tail: [u32; 3]) {
        let reserved = tail[0] | tail[1] | tail[2];
        let rest = out ^ reserved;
        // The construction has two winner modes (follow or cut).
        // Within a declaration and suit pair, replay one example for
        // every mode, winner and pair of hidden void masks.
        let wins_off =
            void & w != 0 || (w == 0 && (rest & self.suit).count_ones() + void.count_ones() == 3);
        let index = 2 * void + usize::from(wins_off);
        let bit = 1u128 << (answer + 36 * w);
        if self.checked[index] & bit != 0 {
            return;
        }
        self.checked[index] |= bit;
        // Reserve the strongest eligible winner, then lead with a remaining
        // leadable tile if the winner cannot itself lead this context.
        let algebra = algebra_for(self.table.contracts[0].declaration());
        let q = algebra.led_suit(tiles(out & self.lead & !reserved).next().unwrap());

        let best = tiles(out & !reserved & if wins_off { self.trump } else { self.suit })
            .max_by_key(|&id| algebra.trick_key(id, q))
            .unwrap();
        let winner = if w == 0 { 0 } else { 1 };
        let mut remaining = (out ^ reserved) ^ (1 << best.index());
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

        let flags = answer / 9;
        let extra = self.table.follow_mask[answer % 9];
        for (s, bits) in tail.into_iter().enumerate() {
            if bits != 0 {
                trace.push(Play {
                    actor: Seat::ALL[s],
                    domino: tiles(bits).next().unwrap(),
                });
            }
        }
        let pool: Vec<_> = tiles(FULL ^ out).collect();
        let possible = std::array::from_fn(|s| {
            pool.iter()
                .map(|id| {
                    (flags & (1 << s) == 0 || extra & (1 << id.index()) == 0)
                        && (void & (1 << s) == 0 || self.suit & (1 << id.index()) == 0)
                })
                .collect()
        });
        let k = [5, 5, 6];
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
                "{e:?} {w} {void} {answer} {:?} {:?} {out:x} suit {:x}",
                cert.trace, cert.contract, self.suit
            )
        });
    }
}

// After reservation the viewer either follows (all hidden voids must
// discard harmlessly) or cuts (all remaining suit tiles are played).
fn winner_possible(c: &Context<'_>, rest: u32, v: usize, w: usize) -> bool {
    let n = (rest & c.suit).count_ones() + v.count_ones();
    if rest & c.lead == 0 || n < 3 {
        return false;
    }
    if v & w != 0 || (w == 0 && n == 3) {
        rest & c.trump != 0
    } else {
        (rest & !(c.suit | c.trump)).count_ones() >= v.count_ones() + u32::from(n == 3)
    }
}

// Removing more tiles cannot create a lead or a harmless discard.
// A viewer cut remains an option until we know the final suit count.
fn possible(c: &Context<'_>, rest: u32, v: usize, w: usize) -> bool {
    winner_possible(c, rest, v, w)
        || (w == 0
            && rest & c.trump != 0
            && rest & c.lead != 0
            && (rest & c.suit).count_ones() + v.count_ones() >= 3)
}
// A pip permutation transports following and trump membership, but
// may change which end of a tile is higher. Keep all 7! orderings
// as bits, intersect the two leads for each history, and union the
// histories for each support. Any eligible winner can be made strongest
// by assigning it the highest available rank in its tier.

type Orders = [u64; 79];
type Map = [u32; 28];

fn rename(mut mask: u32, map: &Map) -> u32 {
    let mut result = 0;
    while mask != 0 {
        result |= map[mask.trailing_zeros() as usize];
        mask &= mask - 1;
    }
    result
}

struct Orbit {
    maps: Vec<Map>,
    // Called pips and natural pips can share a follow mask.
    leads: std::collections::HashMap<u32, Vec<Orders>>,
}

fn lead_key(c: &Context<'_>, s: u32) -> u32 {
    s | (u32::from(c.powered == s) << 28)
}
impl Orbit {
    fn new(cs: &[Context<'_>]) -> Self {
        fn permute(p: &mut [usize; 7], i: usize, maps: &mut Vec<Map>) {
            if i == 7 {
                let mut map = [0; 28];
                for id in tiles(FULL) {
                    let d = rob_core::domino_from_id(id);
                    let a = p[d.high().value() as usize];
                    let b = p[d.low().value() as usize];
                    let hi = a.max(b);
                    map[id.index()] = 1 << (hi * (hi + 1) / 2 + a.min(b));
                }
                maps.push(map);
                return;
            }
            for j in i..7 {
                p.swap(i, j);
                permute(p, i + 1, maps);
                p.swap(i, j);
            }
        }
        let mut maps = Vec::new();
        permute(&mut [0, 1, 2, 3, 4, 5, 6], 0, &mut maps);
        let mut leads = std::collections::HashMap::new();
        for c in cs {
            let masks = leads
                .entry(lead_key(c, c.suit))
                .or_insert_with(|| vec![[0u64; 79]; 28]);
            for (i, map) in maps.iter().enumerate() {
                let suit = rename(c.suit, map);
                // Under doubles the lowest natural pip has no legal lead.
                // Preserve that empty fibre when transporting a context.
                let Some(target) = cs
                    .iter()
                    .find(|t| t.suit == suit && t.powered == rename(c.powered, map))
                else {
                    continue;
                };
                for id in tiles(c.suit) {
                    if target.lead & map[id.index()] != 0 {
                        masks[id.index()][i / 64] |= 1 << (i % 64);
                    }
                }
            }
        }
        Self { maps, leads }
    }
}

struct Census<'a, 'b> {
    orbit: &'a Orbit,
    real: &'a mut [Context<'b>],
    keys: std::collections::HashMap<u128, Orders>,
}

impl Census<'_, '_> {
    fn count(&mut self, contexts: &[Context<'_>], out: u32) -> u64 {
        self.keys.clear();
        for c in contexts {
            let a = c.suit & !out;
            // The three low bits denote left, partner and right.
            for v in 0usize..8 {
                if (out & c.suit).count_ones() + v.count_ones() < 3 {
                    continue;
                }
                for w in 0..2 {
                    if !possible(c, out, v, w) {
                        continue;
                    }
                    for q in 0..8 {
                        let b = c.table.follow_mask[q] & !out;
                        if out & c.table.follow_mask[q] == 0 {
                            continue;
                        }
                        for flags in [0, 1, 2, 3] {
                            if flags & w != 0 {
                                continue;
                            }
                            let mut denied: [u32; 3] = std::array::from_fn(|s| {
                                (if v & (1 << s) != 0 { a } else { 0 })
                                    | (if flags & (1 << s) != 0 { b } else { 0 })
                            });
                            if !normalize(&mut denied, !out & FULL) {
                                continue;
                            }
                            let orders = self.keys.entry(pack(denied)).or_insert([0; 79]);
                            if full(orders) {
                                continue;
                            }
                            let history = History {
                                c,
                                out,
                                v,
                                w,
                                q,
                                flags,
                            };
                            history.reserve(self.orbit, self.real, orders);
                        }
                    }
                }
            }
        }
        self.keys
            .values()
            .flatten()
            .map(|x| u64::from(x.count_ones()))
            .sum()
    }
}

struct History<'a, 'b> {
    c: &'a Context<'b>,
    out: u32,
    v: usize,
    w: usize,
    q: usize,
    flags: usize,
}
impl History<'_, '_> {
    // Reserve distinct second plays, respecting every first-trick void.
    // The viewer must keep no first-suit tile when winning by a cut.
    fn reserve(&self, orbit: &Orbit, real: &mut [Context<'_>], orders: &mut Orders) {
        let Self {
            c,
            out,
            v,
            w,
            q,
            flags,
        } = *self;
        let mut roles = [0; 3];
        for (s, slot) in roles.iter_mut().enumerate().skip(w) {
            let choices =
                out & (if v & ((1usize << s) >> 1) != 0 {
                    !c.suit
                } else {
                    FULL
                }) & if s == w {
                    c.table.follow_mask[q]
                } else if flags & (1 << (s - 1)) != 0 {
                    !c.table.follow_mask[q]
                } else {
                    c.table.follow_mask[q]
                };
            *slot = choices;
        }
        let mut leads = roles[w];
        'lead: while leads != 0 {
            let lead = leads & leads.wrapping_neg();
            leads ^= lead;
            let rest = out ^ lead;
            if !possible(c, rest, v, w) {
                continue;
            }
            let mut covered = 0;
            let mut left = if w == 1 { lead } else { roles[1] & rest };
            while left != 0 {
                let l = left & left.wrapping_neg();
                left ^= l;
                let before = rest & !l;
                if !possible(c, before, v, w) {
                    continue;
                }
                let mut partners = roles[2] & before;
                while partners != 0 {
                    let p = partners & partners.wrapping_neg();
                    partners ^= p;
                    let remaining = before ^ p;
                    if (w == 0
                        && lead & c.suit != 0
                        && (remaining & c.suit).count_ones() + v.count_ones() < 4)
                        || !winner_possible(c, remaining, v, w)
                    {
                        continue;
                    }
                    // Once these two leads have been witnessed, changing
                    // the followers cannot change support or lead legality.
                    let mut options = remaining & c.suit & !covered;
                    covered |= options;
                    while options != 0 {
                        let tile = options.trailing_zeros() as usize;
                        options &= options - 1;
                        let first = &orbit.leads[&lead_key(c, c.suit)][tile];
                        let second = &orbit.leads[&lead_key(c, c.table.follow_mask[q])]
                            [lead.trailing_zeros() as usize];
                        if let Some(i) = include(orders, first, second) {
                            let tail = [if w == 0 { lead } else { 0 }, l, p];
                            self.replay(real, &orbit.maps[i], tail);
                            if full(orders) {
                                return;
                            }
                        }
                    }
                    if covered == rest & c.suit {
                        continue 'lead;
                    }
                }
            }
        }
    }

    fn replay(&self, real: &mut [Context<'_>], map: &Map, tail: [u32; 3]) {
        let Self {
            c,
            out,
            v,
            w,
            q,
            flags,
        } = *self;
        let powered = rename(c.powered, map);
        let suit = rename(c.suit, map);
        let next = rename(c.table.follow_mask[q], map);
        let target = real
            .iter_mut()
            .find(|t| t.suit == suit && t.powered == powered)
            .unwrap();
        let r = target
            .table
            .lead_ctxs
            .into_iter()
            .find(|&r| target.table.follow_mask[r] == next)
            .unwrap();
        target.certify(
            rename(out, map),
            w,
            v,
            r + 9 * flags,
            tail.map(|m| rename(m, map)),
        );
    }
}

fn full(orders: &Orders) -> bool {
    orders[78] == 65535 && orders[..78].iter().all(|&x| x == u64::MAX)
}

// Add the intersection and return one newly covered ordering for replay.
fn include(orders: &mut Orders, first: &Orders, second: &Orders) -> Option<usize> {
    let mut example = None;
    for (i, ((word, &x), &y)) in orders.iter_mut().zip(first).zip(second).enumerate() {
        let new = x & y & !*word;
        if new != 0 && example.is_none() {
            example = Some(64 * i + new.trailing_zeros() as usize);
        }
        *word |= x & y;
    }
    example
}

// Hall bounds for the three hands. A tight pair forces all tiles
// it excludes into the third hand. A tight singleton takes every
// allowed tile. After closing these equalities every surviving edge
// extends to a deal (fixing one edge costs at most one unit of slack).
fn normalize(d: &mut [u32; 3], pool: u32) -> bool {
    if d[0] & d[1] & d[2] != 0 {
        return false;
    }
    loop {
        let previous = *d;
        for i in 0..3 {
            let j = (i + 1) % 3;
            let k = (i + 2) % 3;
            let cap = [5, 5, 6][i];
            let forced = d[j] & d[k];
            if forced.count_ones() > cap || d[i].count_ones() > 16 - cap {
                return false;
            }
            if d[i].count_ones() == 16 - cap {
                d[j] |= pool & !d[i];
                d[k] |= pool & !d[i];
            }
            if forced.count_ones() == cap {
                d[i] = pool & !forced;
            }
        }
        if *d == previous {
            return true;
        }
    }
}

fn pack(d: [u32; 3]) -> u128 {
    u128::from(d[0]) | (u128::from(d[1]) << 28) | (u128::from(d[2]) << 56)
}
/// Enumerate labelled complements and compare only after both unions close.
fn contexts(tables: &[DeclTables]) -> Vec<Context<'_>> {
    let mut contexts = Vec::new();
    for table in tables {
        let algebra = algebra_for(table.contracts[0].declaration());
        for q in 0..8 {
            if table.follow_mask[q] == 0 {
                continue;
            }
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
                powered: algebra
                    .powered()
                    .iter()
                    .fold(0u32, |m, id| m | (1 << id.index())),
                trump,
                checked: vec![0; 16],
            });
        }
    }
    contexts
}

fn obstruction(census: &mut Census<'_, '_>, cs: &[Context<'_>]) {
    // REACH-23: 66,64,44 plus the nine tiles other than 00
    // with both ends at most three. Only 64 can bridge the two suits.
    let mut out = 0u32;
    let mut denied = [0; 3];
    for id in tiles(FULL) {
        let d = rob_core::domino_from_id(id);
        let hi = d.high().value();
        let lo = d.low().value();
        let bit = 1 << id.index();
        if (hi <= 3 && hi != 0) || matches!((hi, lo), (6, 6) | (6, 4) | (4, 4)) {
            out |= bit;
        }
        if hi == 4 || lo == 4 {
            denied[0] |= bit;
        }
        if hi == 6 {
            denied[2] |= bit;
        }
    }
    assert_eq!(out.count_ones(), 12);

    census.count(cs, out);
    assert!(!census
        .keys
        .get(&pack(denied.map(|m| m & !out)))
        .is_some_and(|bits| bits.iter().any(|&x| x != 0)));
}

/// Count each labelled support once across declarations and histories.
pub fn receipt() -> String {
    let tables: Vec<_> = GAME_DECLARATIONS.into_iter().map(DeclTables::new).collect();
    let mut real = contexts(&tables);
    let orbit = Orbit::new(&real);
    real.retain(|c| c.lead != 0);
    // Defer both lead tests to the ordering masks.
    let mut cs = contexts(&tables);
    for c in &mut cs {
        c.lead = c.suit;
    }
    let mut census = Census {
        orbit: &orbit,
        real: &mut real,
        keys: Default::default(),
    };
    obstruction(&mut census, &cs);
    // Every labelled image occurs equally often among the 5040
    // permutations (once per automorphism of the representative).
    let mut visited = vec![0u64; 1 << 22];
    let mut out = (1u32 << 12) - 1;
    let mut pools = 0;
    let mut representatives = 0;
    let mut total = 0;

    while out <= FULL {
        if visited[(out >> 6) as usize] & (1 << (out % 64)) == 0 {
            let mut size = 0;
            for map in &orbit.maps {
                let image = rename(out, map);
                let word = &mut visited[(image >> 6) as usize];
                let bit = 1 << (image % 64);
                if *word & bit == 0 {
                    *word |= bit;
                    size += 1;
                }
            }
            let n = census.count(&cs, out);
            assert_eq!(n * size % 5040, 0);
            total += n * size / 5040;
            pools += size;
            representatives += 1;
        }
        let low = out & out.wrapping_neg();
        let next = out + low;
        out = next | (((next ^ out) >> 2) / low);
    }
    assert_eq!(pools, 30_421_755);

    format!("[5, 5, 6] {pools} pools ({representatives} representatives), {total} supports\n")
}
