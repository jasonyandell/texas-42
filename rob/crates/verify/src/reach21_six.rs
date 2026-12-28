//! Independent REACH-21 verifier for the six-completed-trick endgame slice
//! (`max k == 1`, seven capacity profiles) and the terminal singleton
//! (`(0, 0, 0)`).
//!
//! Uses only rob's own declaration algebra, legal-play rules, and support normal
//! form (`rob_core`). Does not import either REACH-21 census output.
//!
//! Method (soundness + completeness):
//! - **Upper bound (completeness):** For each profile and each `C(28, n)` pool,
//!   enumerate every distinct `FeasibleSupportNormalForm` statically decodable
//!   by at least one `(declaration, void_masks)` whose used contexts all have a
//!   lead witness outside the pool (REACH-07) and satisfy schedule admissibility
//!   (REACH-06). Every reachable support must lie in this set.
//! - **Lower bound (soundness):** For every such candidate support, construct a
//!   concrete legal play trace (deal-free `SymbolicTraceCertificate`) and
//!   validate it through `rob_core::validate_symbolic_trace`, checking that
//!   rob's own legal-play and support-update semantics accept the trace and
//!   produce the exact target `(pool, FeasibleSupportNormalForm)`.

use std::collections::{BTreeMap, HashMap};

use rob_core::{
    algebra_for, all_ids, apply_auction_action, begin_deal_attempt, close_auction,
    compile_total_support, contract_from_auction, reachable_capacity_profiles, schedule_admissible,
    validate_symbolic_trace, AbstractCells, AuctionAction, BidValue, CloseAuctionOutcome, Contract,
    DealWorld, Declaration, DeclarationAlgebra, DominoId, DominoSet, FeasibleSupportNormalForm,
    LedSuit, LedSuitSet, MatchState, Play, PointAmount, RulesConfig, Seat,
    SymbolicTraceCertificate, TotalSupportNormalForm, GAME_DECLARATIONS,
};

use crate::receipt::{fmt_commas, Receipt};

/// The seven six-completed-trick capacity profiles (`7 - max k == 6`, i.e.
/// `max k == 1` with `max - min <= 1`).
pub const SIX_TRICK_PROFILES: [[usize; 3]; 7] = [
    [1, 1, 1],
    [0, 1, 1],
    [1, 0, 1],
    [1, 1, 0],
    [1, 0, 0],
    [0, 1, 0],
    [0, 0, 1],
];

/// The terminal capacity profile (`7 - max k == 7`).
pub const TERMINAL_PROFILE: [usize; 3] = [0, 0, 0];

/// Per-profile summary of the six-trick reachability check.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ProfileResult {
    /// Hidden capacities `(k0, k1, k2)`.
    pub capacities: [usize; 3],
    /// Number of pools `C(28, sum k)`.
    pub pools: u64,
    /// Distinct feasible supports statically decodable with lead-witness and
    /// schedule admissibility (upper bound on reachable supports).
    pub outer_decodable: u64,
    /// Distinct supports certified reachable by a concrete legal play trace
    /// accepted by `rob_core::validate_symbolic_trace` (lower bound).
    pub certified_reachable: u64,
    /// Outer-decodable supports for which no witness was found (must be 0 for
    /// exact equality `outer_decodable == certified_reachable`).
    pub unresolved: u64,
}

/// Complete result across the seven six-trick profiles and the terminal profile.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct SixTrickCensus {
    /// Per-profile results for the seven six-completed-trick profiles.
    pub six_trick_profiles: Vec<ProfileResult>,
    /// Total distinct outer-decodable supports across the seven six-trick profiles.
    pub six_trick_outer_total: u64,
    /// Total distinct certified-reachable supports across the seven six-trick profiles.
    pub six_trick_reachable_total: u64,
    /// Total unresolved supports across the seven six-trick profiles.
    pub six_trick_unresolved_total: u64,
    /// Terminal `(0, 0, 0)` profile result.
    pub terminal: ProfileResult,
}

/// Precomputed bitmask tables for one declaration, derived directly from
/// `rob_core::algebra_for(declaration)`.
pub(super) struct DeclTables {
    algebra: DeclarationAlgebra,
    /// Contracts indexed by first leader `0..4`.
    pub(super) contracts: [Contract; 4],
    /// Bitmask of tiles in `lead_fiber(q)` for each context index `0..8`.
    pub(super) lead_mask: [u32; 8],
    /// Bitmask of tiles that follow context `q` for each context index `0..8`.
    pub(super) follow_mask: [u32; 8],
    /// Context index of `led_suit(d)` for each tile index `0..28`.
    led_ctx: [usize; 28],
    /// Leadable context indices (always 7 of them).
    pub(super) lead_ctxs: [usize; 7],
}

fn contract_with(bidder: Seat, declaration: Declaration) -> Contract {
    let config = RulesConfig::new(2, 7).expect("valid config");
    let shaker = bidder.offset(3);
    let (m0, _) = MatchState::start(config, shaker);
    let ids: Vec<DominoId> = all_ids().collect();
    let hands: [DominoSet; 4] =
        core::array::from_fn(|s| DominoSet::from_ids(ids[s * 7..(s + 1) * 7].iter().copied()));
    let deal = DealWorld::new(hands).expect("valid deal");
    let (mut attempt, m1, _, _) = begin_deal_attempt(&m0, deal, 0).expect("begin");
    let p30 = AuctionAction::Bid(BidValue::Point(PointAmount::new(30).expect("30")));
    for action in [
        p30,
        AuctionAction::Pass,
        AuctionAction::Pass,
        AuctionAction::Pass,
    ] {
        let (next, _) = apply_auction_action(&attempt, action, config).expect("legal");
        attempt = next;
    }
    let pending = match close_auction(attempt, &m1, config).expect("closes") {
        CloseAuctionOutcome::Pending(p) => p,
        CloseAuctionOutcome::AllPass(_) => unreachable!(),
    };
    contract_from_auction(pending.win(), declaration, config).expect("certified contract")
}

impl DeclTables {
    pub(super) fn new(declaration: Declaration) -> Self {
        let algebra = algebra_for(declaration);
        let contracts = core::array::from_fn(|s| contract_with(Seat::ALL[s], declaration));
        let mut lead_mask = [0u32; 8];
        let mut follow_mask = [0u32; 8];
        let mut led_ctx = [0usize; 28];
        for id in all_ids() {
            let idx = id.index();
            let lq = algebra.led_suit(id).context_index();
            led_ctx[idx] = lq;
            lead_mask[lq] |= 1u32 << idx;
            for q in LedSuit::all() {
                if algebra.follows(id, q) {
                    let qi = q.context_index();
                    follow_mask[qi] |= 1u32 << idx;
                }
            }
        }
        let lc = algebra.lead_contexts();
        assert_eq!(lc.len(), 7, "REACH-05: seven leadable contexts");
        let lead_ctxs = core::array::from_fn(|i| lc[i].context_index());
        Self {
            algebra,
            contracts,
            lead_mask,
            follow_mask,
            led_ctx,
            lead_ctxs,
        }
    }

    fn trick_winner(&self, leader: usize, tiles: [usize; 4]) -> usize {
        let q = LedSuit::from_context_index(self.led_ctx[tiles[0]]).expect("ctx");
        let mut best_offset = 0usize;
        let mut best_key = self
            .algebra
            .trick_key(DominoId::from_index(tiles[0]).expect("id"), q);
        for (offset, &tile) in tiles.iter().enumerate().skip(1) {
            let key = self
                .algebra
                .trick_key(DominoId::from_index(tile).expect("id"), q);
            if key > best_key {
                best_key = key;
                best_offset = offset;
            }
        }
        (leader + best_offset) % 4
    }
}

/// Enumerate all `n`-tile pools (as sorted `Vec<DominoId>`) for `n <= 3`.
fn pools_of_size(n: usize) -> Vec<Vec<DominoId>> {
    let ids: Vec<DominoId> = all_ids().collect();
    let mut out = Vec::new();
    match n {
        0 => out.push(Vec::new()),
        1 => {
            for &a in &ids {
                out.push(vec![a]);
            }
        }
        2 => {
            for i in 0..ids.len() {
                for j in (i + 1)..ids.len() {
                    out.push(vec![ids[i], ids[j]]);
                }
            }
        }
        3 => {
            for i in 0..ids.len() {
                for j in (i + 1)..ids.len() {
                    for k in (j + 1)..ids.len() {
                        out.push(vec![ids[i], ids[j], ids[k]]);
                    }
                }
            }
        }
        _ => unreachable!("six-trick slice has pool size <= 3"),
    }
    out
}

/// For one `(declaration, pool)`, compute all proper subsets of `pool` (as
/// bitmasks over `0..pool.len()`) that can be excluded by lead-witness-valid
/// contexts of `declaration`, together with a minimal generating context
/// bitmask (`u8` over context indices `0..8`).
fn excludable_masks(dt: &DeclTables, pool_vec: &[DominoId], pool_bits: u32) -> Vec<(u8, u8)> {
    let seen_bits = ((1u32 << 28) - 1) ^ pool_bits;
    let mut live: Vec<(usize, u8)> = Vec::new();
    for &qi in &dt.lead_ctxs {
        if (dt.lead_mask[qi] & seen_bits) == 0 {
            continue;
        }
        let mut mask = 0u8;
        for (idx, &d) in pool_vec.iter().enumerate() {
            if (dt.follow_mask[qi] & (1u32 << d.index())) != 0 {
                mask |= 1u8 << idx;
            }
        }
        if mask != 0 {
            live.push((qi, mask));
        }
    }

    let full_mask = (1u8 << pool_vec.len()) - 1;
    let mut best: BTreeMap<u8, u8> = BTreeMap::new();
    best.insert(0, 0);
    let limit = 1usize << live.len();
    for subset in 1..limit {
        let mut m = 0u8;
        let mut ctx_bits = 0u8;
        for (bit, &(qi, qm)) in live.iter().enumerate() {
            if subset & (1 << bit) != 0 {
                m |= qm;
                ctx_bits |= 1u8 << qi;
            }
        }
        if m == full_mask {
            continue;
        }
        let replace = match best.get(&m) {
            None => true,
            Some(&prev) => ctx_bits.count_ones() < prev.count_ones(),
        };
        if replace {
            best.insert(m, ctx_bits);
        }
    }
    best.into_iter().collect()
}

fn ctx_bits_to_led_suit_set(bits: u8) -> LedSuitSet {
    let mut set = LedSuitSet::empty();
    for qi in 0..8 {
        if bits & (1u8 << qi) != 0 {
            set.insert(LedSuit::from_context_index(qi).expect("ctx"));
        }
    }
    set
}

/// Bitmask of tiles forbidden to a seat with prior voids `void_bits`.
#[inline]
fn forbidden_tile_mask(dt: &DeclTables, void_bits: u8) -> u32 {
    let mut m = 0u32;
    let mut b = void_bits;
    while b != 0 {
        let qi = b.trailing_zeros() as usize;
        b &= b - 1;
        m |= dt.follow_mask[qi];
    }
    m
}

/// Iterate set bit positions of a `u32` mask.
struct BitIter(u32);
impl Iterator for BitIter {
    type Item = usize;
    #[inline]
    fn next(&mut self) -> Option<usize> {
        if self.0 == 0 {
            None
        } else {
            let tz = self.0.trailing_zeros() as usize;
            self.0 &= self.0 - 1;
            Some(tz)
        }
    }
}

/// Parameters for searching a legal play trace realizing `(dt, capacities, pool_bits, target_voids)`.
struct SearchSpec<'a> {
    dt: &'a DeclTables,
    /// Number of completed tricks (`6` for six-trick profiles, `7` for terminal).
    completed_tricks: usize,
    /// Number of plays in the partial final trick (`0..=3`).
    partial_plays: usize,
    /// Required leader of the partial final trick (`Some(seat)` if `partial_plays > 0`).
    partial_leader: Option<usize>,
    /// Target hidden void bitmasks for hidden seats `0..3` (seats `1, 2, 3`).
    target_voids: [u8; 3],
    /// Union of `target_voids`.
    all_target_voids: u8,
    /// Whether hidden seat `h` has capacity 0 (so any extra voids don't affect NF).
    zero_cap: [bool; 3],
    /// Node budget to prevent exponential blowup on any single candidate.
    budget: usize,
}

/// Mutable state during trace search.
struct SearchState {
    /// Plays accumulated so far: `(actor_seat, tile_index)`.
    plays: Vec<(usize, usize)>,
    /// First leader of trick 0.
    first_leader: usize,
    /// Nodes visited.
    nodes: usize,
}

impl<'a> SearchSpec<'a> {
    #[allow(clippy::too_many_arguments)]
    fn search_trick(
        &self,
        trick_idx: usize,
        leader: usize,
        avail: u32,
        shown_voids: [u8; 3],
        viewer_voids: u8,
        remaining_voids: u8,
        state: &mut SearchState,
    ) -> bool {
        if state.nodes >= self.budget {
            return false;
        }
        state.nodes += 1;

        if trick_idx == self.completed_tricks {
            return self.finish_partial(leader, avail, shown_voids, viewer_voids, state);
        }

        let tricks_left = self.completed_tricks - trick_idx;
        let rem_count = remaining_voids.count_ones() as usize;
        if rem_count > tricks_left {
            return false;
        }

        // Quick feasibility check for every remaining void context.
        let mut check_v = remaining_voids;
        while check_v != 0 {
            let qi = check_v.trailing_zeros() as usize;
            check_v &= check_v - 1;
            if (avail & self.dt.lead_mask[qi]) == 0 {
                return false;
            }
            let non_void_hidden = (0..3)
                .filter(|&h| !self.zero_cap[h] && (self.target_voids[h] & (1u8 << qi)) == 0)
                .count();
            if (avail & self.dt.follow_mask[qi]).count_ones() < non_void_hidden as u32 {
                return false;
            }
        }

        // Candidate contexts to lead in this trick:
        // If `rem_count == tricks_left`, must lead a remaining void context.
        // Otherwise, try non-void contexts first (so prior voids stay empty longer),
        // then remaining void contexts, then already-shown void contexts.
        let mut cand_ctxs = [0usize; 7];
        let mut cand_len = 0usize;
        if rem_count < tricks_left {
            for &qi in &self.dt.lead_ctxs {
                if (self.all_target_voids & (1u8 << qi)) == 0 {
                    cand_ctxs[cand_len] = qi;
                    cand_len += 1;
                }
            }
        }
        for &qi in &self.dt.lead_ctxs {
            if (remaining_voids & (1u8 << qi)) != 0 {
                cand_ctxs[cand_len] = qi;
                cand_len += 1;
            }
        }
        if rem_count < tricks_left {
            let already_shown = self.all_target_voids ^ remaining_voids;
            for &qi in &self.dt.lead_ctxs {
                if (already_shown & (1u8 << qi)) != 0 {
                    cand_ctxs[cand_len] = qi;
                    cand_len += 1;
                }
            }
        }

        // Allowed tiles for each seat given its prior voids.
        let seat_forbid: [u32; 4] = [
            forbidden_tile_mask(self.dt, viewer_voids),
            forbidden_tile_mask(self.dt, shown_voids[0]),
            forbidden_tile_mask(self.dt, shown_voids[1]),
            forbidden_tile_mask(self.dt, shown_voids[2]),
        ];

        // Tiles needed by remaining void contexts (prefer not to consume them
        // prematurely in non-void tricks or as sloughs).
        let mut reserved_leads = 0u32;
        let mut reserved_follows = 0u32;
        {
            let mut rv = remaining_voids;
            while rv != 0 {
                let rqi = rv.trailing_zeros() as usize;
                rv &= rv - 1;
                reserved_leads |= self.dt.lead_mask[rqi];
                reserved_follows |= self.dt.follow_mask[rqi];
            }
        }

        for &qi in &cand_ctxs[..cand_len] {
            if leader > 0 {
                let lh = leader - 1;
                if (self.target_voids[lh] & (1u8 << qi)) != 0 {
                    continue;
                }
            }
            let lead_cands = avail & self.dt.lead_mask[qi] & !seat_forbid[leader];
            if lead_cands == 0 {
                continue;
            }
            let other_reserved_leads = reserved_leads & !self.dt.lead_mask[qi];
            let other_reserved_follows = reserved_follows & !self.dt.follow_mask[qi];

            let order_mask = |m: u32| -> [u32; 3] {
                let p0 = m & !other_reserved_leads & !other_reserved_follows;
                let p1 = (m & !other_reserved_leads) & !p0;
                let p2 = m & other_reserved_leads;
                [p0, p1, p2]
            };

            let mut fol_masks = [0u32; 3];
            let mut viewer_off: Option<usize> = None;
            let mut viewer_follow_mask = 0u32;
            let mut viewer_slough_mask = 0u32;
            let mut possible = true;
            for off in 1..4 {
                let seat = (leader + off) % 4;
                let base = avail & !seat_forbid[seat];
                if seat == 0 {
                    viewer_off = Some(off - 1);
                    viewer_follow_mask = base & self.dt.follow_mask[qi];
                    viewer_slough_mask = base & !self.dt.follow_mask[qi];
                    if viewer_follow_mask == 0 && viewer_slough_mask == 0 {
                        possible = false;
                        break;
                    }
                } else {
                    let h = seat - 1;
                    let must_void = (self.target_voids[h] & (1u8 << qi)) != 0;
                    let m = if must_void {
                        base & !self.dt.follow_mask[qi]
                    } else {
                        base & self.dt.follow_mask[qi]
                    };
                    if m == 0 {
                        possible = false;
                        break;
                    }
                    fol_masks[off - 1] = m;
                }
            }
            if !possible {
                continue;
            }

            let mut next_shown = shown_voids;
            for off in 1..4 {
                let seat = (leader + off) % 4;
                if seat > 0 {
                    let h = seat - 1;
                    if (self.target_voids[h] & (1u8 << qi)) != 0 {
                        next_shown[h] |= 1u8 << qi;
                    }
                }
            }
            let next_rem = remaining_voids & !(1u8 << qi);

            let viewer_modes: [(bool, u32); 2] = if viewer_off.is_some() {
                [(false, viewer_follow_mask), (true, viewer_slough_mask)]
            } else {
                [(false, 0), (false, 0)]
            };
            let mode_count = if viewer_off.is_some() { 2 } else { 1 };

            for &(v_slough, v_mask) in &viewer_modes[..mode_count] {
                if let Some(vo) = viewer_off {
                    if v_mask == 0 {
                        continue;
                    }
                    fol_masks[vo] = v_mask;
                }
                let next_v_voids = if v_slough {
                    viewer_voids | (1u8 << qi)
                } else {
                    viewer_voids
                };

                let mut winner_tries = [0u8; 4];
                let mut total_tries = 0usize;
                let lead_tiers = order_mask(lead_cands);
                let f0_tiers = order_mask(fol_masks[0]);
                let f1_tiers = order_mask(fol_masks[1]);
                let f2_tiers = order_mask(fol_masks[2]);

                'combo: for &lt in &lead_tiers {
                    for d0 in BitIter(lt) {
                        let b0 = 1u32 << d0;
                        for &t1 in &f0_tiers {
                            for d1 in BitIter(t1 & !b0) {
                                let b1 = b0 | (1u32 << d1);
                                for &t2 in &f1_tiers {
                                    for d2 in BitIter(t2 & !b1) {
                                        let b2 = b1 | (1u32 << d2);
                                        for &t3 in &f2_tiers {
                                            for d3 in BitIter(t3 & !b2) {
                                                let tiles = [d0, d1, d2, d3];
                                                let winner = self.dt.trick_winner(leader, tiles);
                                                if trick_idx + 1 == self.completed_tricks {
                                                    if let Some(req) = self.partial_leader {
                                                        if winner != req {
                                                            continue;
                                                        }
                                                    }
                                                }
                                                if winner_tries[winner] >= 2 {
                                                    continue;
                                                }
                                                winner_tries[winner] += 1;
                                                total_tries += 1;
                                                let used = b2 | (1u32 << d3);
                                                for (off, &tile) in tiles.iter().enumerate() {
                                                    state.plays.push(((leader + off) % 4, tile));
                                                }
                                                if self.search_trick(
                                                    trick_idx + 1,
                                                    winner,
                                                    avail ^ used,
                                                    next_shown,
                                                    next_v_voids,
                                                    next_rem,
                                                    state,
                                                ) {
                                                    return true;
                                                }
                                                state.plays.truncate(state.plays.len() - 4);
                                                if total_tries >= 8 || state.nodes >= self.budget {
                                                    break 'combo;
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        false
    }

    fn finish_partial(
        &self,
        leader: usize,
        avail: u32,
        shown_voids: [u8; 3],
        viewer_voids: u8,
        state: &mut SearchState,
    ) -> bool {
        if self.partial_plays == 0 {
            let v_forbid = forbidden_tile_mask(self.dt, viewer_voids);
            return (avail & v_forbid) == 0;
        }
        debug_assert_eq!(Some(leader), self.partial_leader);
        let seat_forbid: [u32; 4] = [
            forbidden_tile_mask(self.dt, viewer_voids),
            forbidden_tile_mask(self.dt, shown_voids[0]),
            forbidden_tile_mask(self.dt, shown_voids[1]),
            forbidden_tile_mask(self.dt, shown_voids[2]),
        ];

        let lead_cands = avail & !seat_forbid[leader];
        for d0 in BitIter(lead_cands) {
            let qi = self.dt.led_ctx[d0];
            if self.partial_plays == 1 {
                let rem = avail ^ (1u32 << d0);
                if (rem & seat_forbid[0]) == 0 {
                    state.plays.push((leader, d0));
                    return true;
                }
                continue;
            }
            let s1 = (leader + 1) % 4;
            let avail1 = avail ^ (1u32 << d0);
            let m1 = if s1 == 0 {
                let f = avail1 & !seat_forbid[0] & self.dt.follow_mask[qi];
                if f != 0 {
                    f
                } else {
                    avail1 & !seat_forbid[0] & !self.dt.follow_mask[qi]
                }
            } else {
                let h = s1 - 1;
                if self.zero_cap[h] {
                    avail1 & !seat_forbid[s1]
                } else {
                    avail1 & !seat_forbid[s1] & self.dt.follow_mask[qi]
                }
            };
            for d1 in BitIter(m1) {
                let mut v_voids1 = viewer_voids;
                if s1 == 0 && (self.dt.follow_mask[qi] & (1u32 << d1)) == 0 {
                    v_voids1 |= 1u8 << qi;
                }
                if self.partial_plays == 2 {
                    let rem = avail1 ^ (1u32 << d1);
                    if (rem & forbidden_tile_mask(self.dt, v_voids1)) == 0 {
                        state.plays.push((leader, d0));
                        state.plays.push((s1, d1));
                        return true;
                    }
                    continue;
                }
                let s2 = (leader + 2) % 4;
                let avail2 = avail1 ^ (1u32 << d1);
                let m2 = if s2 == 0 {
                    let f =
                        avail2 & !forbidden_tile_mask(self.dt, v_voids1) & self.dt.follow_mask[qi];
                    if f != 0 {
                        f
                    } else {
                        avail2 & !forbidden_tile_mask(self.dt, v_voids1) & !self.dt.follow_mask[qi]
                    }
                } else {
                    let h = s2 - 1;
                    if self.zero_cap[h] {
                        avail2 & !seat_forbid[s2]
                    } else {
                        avail2 & !seat_forbid[s2] & self.dt.follow_mask[qi]
                    }
                };
                if let Some(d2) = BitIter(m2).next() {
                    let mut v_voids2 = v_voids1;
                    if s2 == 0 && (self.dt.follow_mask[qi] & (1u32 << d2)) == 0 {
                        v_voids2 |= 1u8 << qi;
                    }
                    let rem = avail2 ^ (1u32 << d2);
                    if (rem & forbidden_tile_mask(self.dt, v_voids2)) == 0 {
                        state.plays.push((leader, d0));
                        state.plays.push((s1, d1));
                        state.plays.push((s2, d2));
                        return true;
                    }
                }
            }
        }
        false
    }
}

/// Partial-trick schedule `(completed_tricks, partial_plays, partial_leader)`
/// for each endgame profile.
fn trick_schedule(capacities: [usize; 3]) -> (usize, usize, Option<usize>) {
    match capacities {
        [1, 1, 1] => (6, 0, None),
        [0, 1, 1] => (6, 1, Some(1)),
        [1, 0, 1] => (6, 1, Some(2)),
        [1, 1, 0] => (6, 1, Some(3)),
        [1, 0, 0] => (6, 2, Some(2)),
        [0, 1, 0] => (6, 3, Some(3)),
        [0, 0, 1] => (6, 2, Some(1)),
        [0, 0, 0] => (7, 0, None),
        _ => unreachable!("only six-trick and terminal profiles"),
    }
}

/// Construct a concrete `SymbolicTraceCertificate` for
/// `(dt, capacities, pool_set, target_voids, target_nf)` and validate it
/// through `rob_core::validate_symbolic_trace`.
fn find_and_validate_witness(
    dt: &DeclTables,
    capacities: [usize; 3],
    pool_bits: u32,
    pool_set: DominoSet,
    target_voids: [u8; 3],
    target_nf: &FeasibleSupportNormalForm,
    budget: usize,
) -> bool {
    let (completed_tricks, partial_plays, partial_leader) = trick_schedule(capacities);
    let seen_bits = ((1u32 << 28) - 1) ^ pool_bits;
    let all_target_voids = target_voids[0] | target_voids[1] | target_voids[2];
    let zero_cap = core::array::from_fn(|h| capacities[h] == 0);

    let spec = SearchSpec {
        dt,
        completed_tricks,
        partial_plays,
        partial_leader,
        target_voids,
        all_target_voids,
        zero_cap,
        budget,
    };

    for first_leader in 0..4usize {
        let mut state = SearchState {
            plays: Vec::with_capacity(28),
            first_leader,
            nodes: 0,
        };
        if spec.search_trick(
            0,
            first_leader,
            seen_bits,
            [0; 3],
            0,
            all_target_voids,
            &mut state,
        ) {
            let mut played_bits = 0u32;
            let mut viewer_hand = DominoSet::empty();
            let mut trace = Vec::with_capacity(state.plays.len());
            for &(actor, tile) in &state.plays {
                let id = DominoId::from_index(tile).expect("id");
                played_bits |= 1u32 << tile;
                if actor == 0 {
                    viewer_hand.insert(id);
                }
                trace.push(Play {
                    actor: Seat::ALL[actor],
                    domino: id,
                });
            }
            let leftover = seen_bits ^ played_bits;
            for tile in BitIter(leftover) {
                viewer_hand.insert(DominoId::from_index(tile).expect("id"));
            }
            debug_assert_eq!(viewer_hand.len(), 7);

            let cert = SymbolicTraceCertificate {
                viewer: Seat::ALL[0],
                viewer_initial_hand: viewer_hand,
                contract: dt.contracts[state.first_leader],
                trace,
                claimed_pool: pool_set,
                claimed_final: TotalSupportNormalForm::Feasible(target_nf.clone()),
            };
            if validate_symbolic_trace(&cert).is_ok() {
                return true;
            }
        }
    }
    false
}

/// Precompute `compile_total_support` for all `(m0, m1, m2)` exclusion-mask
/// triples of a fixed `capacities` profile (`n <= 3`).
fn build_nf_table(capacities: [usize; 3]) -> Vec<Option<FeasibleSupportNormalForm>> {
    let n: usize = capacities.iter().sum();
    let mask_count = 1usize << n;
    let mut table = vec![None; mask_count * mask_count * mask_count];
    for m0 in 0..mask_count {
        for m1 in 0..mask_count {
            for m2 in 0..mask_count {
                let seat_masks = [m0 as u8, m1 as u8, m2 as u8];
                let possible: [Vec<bool>; 3] = core::array::from_fn(|s| {
                    (0..n).map(|i| seat_masks[s] & (1u8 << i) == 0).collect()
                });
                let cells =
                    AbstractCells::new(n, possible, capacities).expect("structural conservation");
                if let TotalSupportNormalForm::Feasible(nf) = compile_total_support(&cells, None) {
                    table[(m0 * mask_count + m1) * mask_count + m2] = Some(nf);
                }
            }
        }
    }
    table
}

/// Verify a single pool under one capacity profile, returning
/// `(outer_decodable, certified_reachable, unresolved)`.
pub fn verify_single_pool(capacities: [usize; 3], pool_vec: &[DominoId]) -> (u64, u64, u64) {
    let tables: Vec<DeclTables> = GAME_DECLARATIONS
        .iter()
        .map(|&d| DeclTables::new(d))
        .collect();
    let nf_table = build_nf_table(capacities);
    verify_pool_with_tables(capacities, pool_vec, &tables, &nf_table)
}

fn verify_pool_with_tables(
    capacities: [usize; 3],
    pool_vec: &[DominoId],
    tables: &[DeclTables],
    nf_table: &[Option<FeasibleSupportNormalForm>],
) -> (u64, u64, u64) {
    let n: usize = capacities.iter().sum();
    debug_assert_eq!(pool_vec.len(), n);
    let mask_count = 1usize << n;
    let pool_set = DominoSet::from_ids(pool_vec.iter().copied());
    let mut pool_bits = 0u32;
    for &d in pool_vec {
        pool_bits |= 1u32 << d.index();
    }

    let mut candidates: HashMap<FeasibleSupportNormalForm, Vec<(usize, [u8; 3])>> = HashMap::new();

    for (di, dt) in tables.iter().enumerate() {
        let masks = excludable_masks(dt, pool_vec, pool_bits);
        let seat_choices: [Vec<(u8, u8)>; 3] = core::array::from_fn(|s| {
            if capacities[s] == 0 {
                vec![(0, 0)]
            } else {
                masks.clone()
            }
        });
        for &(m0, v0) in &seat_choices[0] {
            for &(m1, v1) in &seat_choices[1] {
                for &(m2, v2) in &seat_choices[2] {
                    let idx =
                        ((m0 as usize) * mask_count + (m1 as usize)) * mask_count + (m2 as usize);
                    let Some(nf) = &nf_table[idx] else {
                        continue;
                    };
                    let led_sets = [
                        ctx_bits_to_led_suit_set(v0),
                        ctx_bits_to_led_suit_set(v1),
                        ctx_bits_to_led_suit_set(v2),
                    ];
                    if !schedule_admissible(capacities, &led_sets) {
                        continue;
                    }
                    candidates
                        .entry(nf.clone())
                        .or_default()
                        .push((di, [v0, v1, v2]));
                }
            }
        }
    }

    let outer = candidates.len() as u64;
    let mut certified = 0u64;
    let mut unresolved = 0u64;

    for (nf, mut gens) in candidates {
        gens.sort_by_key(|&(_, v)| (v[0] | v[1] | v[2]).count_ones());
        let mut proved = false;
        for &(di, v) in &gens {
            if find_and_validate_witness(&tables[di], capacities, pool_bits, pool_set, v, &nf, 200)
            {
                proved = true;
                break;
            }
        }
        if !proved {
            for &(di, v) in &gens {
                if find_and_validate_witness(
                    &tables[di],
                    capacities,
                    pool_bits,
                    pool_set,
                    v,
                    &nf,
                    20_000,
                ) {
                    proved = true;
                    break;
                }
            }
        }
        if proved {
            certified += 1;
        } else {
            unresolved += 1;
        }
    }

    (outer, certified, unresolved)
}

/// Check whether a specific `(capacities, pool_vec, target_nf)` is
/// outer-decodable by any of the nine declarations with lead-witness and
/// schedule admissibility.
pub fn is_outer_decodable(
    capacities: [usize; 3],
    pool_vec: &[DominoId],
    target_nf: &FeasibleSupportNormalForm,
) -> bool {
    let tables: Vec<DeclTables> = GAME_DECLARATIONS
        .iter()
        .map(|&d| DeclTables::new(d))
        .collect();
    let nf_table = build_nf_table(capacities);
    let n: usize = capacities.iter().sum();
    let mask_count = 1usize << n;
    let mut pool_bits = 0u32;
    for &d in pool_vec {
        pool_bits |= 1u32 << d.index();
    }
    for dt in &tables {
        let masks = excludable_masks(dt, pool_vec, pool_bits);
        let seat_choices: [Vec<(u8, u8)>; 3] = core::array::from_fn(|s| {
            if capacities[s] == 0 {
                vec![(0, 0)]
            } else {
                masks.clone()
            }
        });
        for &(m0, v0) in &seat_choices[0] {
            for &(m1, v1) in &seat_choices[1] {
                for &(m2, v2) in &seat_choices[2] {
                    let idx =
                        ((m0 as usize) * mask_count + (m1 as usize)) * mask_count + (m2 as usize);
                    if nf_table[idx].as_ref() != Some(target_nf) {
                        continue;
                    }
                    let led_sets = [
                        ctx_bits_to_led_suit_set(v0),
                        ctx_bits_to_led_suit_set(v1),
                        ctx_bits_to_led_suit_set(v2),
                    ];
                    if schedule_admissible(capacities, &led_sets) {
                        return true;
                    }
                }
            }
        }
    }
    false
}

/// Count and certify distinct reachable supports for one endgame capacity profile.
pub fn verify_profile(capacities: [usize; 3]) -> ProfileResult {
    let tables: Vec<DeclTables> = GAME_DECLARATIONS
        .iter()
        .map(|&d| DeclTables::new(d))
        .collect();
    verify_profile_with_tables(capacities, &tables)
}

fn verify_profile_with_tables(capacities: [usize; 3], tables: &[DeclTables]) -> ProfileResult {
    let n: usize = capacities.iter().sum();
    let pools = pools_of_size(n);
    let nf_table = build_nf_table(capacities);
    let mut outer_decodable = 0u64;
    let mut certified_reachable = 0u64;
    let mut unresolved = 0u64;

    for pool_vec in &pools {
        let (o, c, u) = verify_pool_with_tables(capacities, pool_vec, tables, &nf_table);
        outer_decodable += o;
        certified_reachable += c;
        unresolved += u;
    }

    ProfileResult {
        capacities,
        pools: pools.len() as u64,
        outer_decodable,
        certified_reachable,
        unresolved,
    }
}

/// Verify that `SIX_TRICK_PROFILES` and `TERMINAL_PROFILE` match the
/// `7 - max k` partition of `rob_core::reachable_capacity_profiles()`.
pub fn check_profile_partition() {
    let all = reachable_capacity_profiles();
    assert_eq!(all.len(), 50, "REACH-04: 50 reachable capacity profiles");
    let six: Vec<[usize; 3]> = all
        .iter()
        .copied()
        .filter(|k| 7 - *k.iter().max().expect("three") == 6)
        .collect();
    let term: Vec<[usize; 3]> = all
        .iter()
        .copied()
        .filter(|k| 7 - *k.iter().max().expect("three") == 7)
        .collect();
    assert_eq!(six.len(), SIX_TRICK_PROFILES.len());
    for p in SIX_TRICK_PROFILES {
        assert!(six.contains(&p), "missing six-trick profile {p:?}");
    }
    assert_eq!(term, vec![TERMINAL_PROFILE]);
}

/// Run the complete six-completed-trick + terminal-singleton verification.
pub fn run_six_trick_census() -> SixTrickCensus {
    check_profile_partition();
    let tables: Vec<DeclTables> = GAME_DECLARATIONS
        .iter()
        .map(|&d| DeclTables::new(d))
        .collect();
    let mut six_trick_profiles = Vec::with_capacity(SIX_TRICK_PROFILES.len());
    let mut six_trick_outer_total = 0u64;
    let mut six_trick_reachable_total = 0u64;
    let mut six_trick_unresolved_total = 0u64;

    for cap in SIX_TRICK_PROFILES {
        let res = verify_profile_with_tables(cap, &tables);
        six_trick_outer_total += res.outer_decodable;
        six_trick_reachable_total += res.certified_reachable;
        six_trick_unresolved_total += res.unresolved;
        six_trick_profiles.push(res);
    }

    let terminal = verify_profile_with_tables(TERMINAL_PROFILE, &tables);

    SixTrickCensus {
        six_trick_profiles,
        six_trick_outer_total,
        six_trick_reachable_total,
        six_trick_unresolved_total,
        terminal,
    }
}

/// Build the deterministic receipt for the six-completed-trick REACH-21 slice
/// and the terminal singleton.
pub fn receipt() -> String {
    let census = run_six_trick_census();
    assert_eq!(
        census.six_trick_unresolved_total, 0,
        "all outer-decodable six-trick supports must be resolved"
    );
    assert_eq!(
        census.terminal.unresolved, 0,
        "terminal singleton must be resolved"
    );
    let mut r = Receipt::new("REACH-21 six-trick");
    r.line(
        "# scope",
        "six completed tricks (max k = 1, 7 profiles) and terminal singleton (0, 0, 0)",
    );
    r.line(
        "# method",
        "exhaustive outer-decodable upper bound + per-support validate_symbolic_trace witness certification",
    );
    r.line(
        "r_reach21_six_profiles",
        "7 profiles ([1,1,1], [0,1,1], [1,0,1], [1,1,0], [1,0,0], [0,1,0], [0,0,1])",
    );
    for p in &census.six_trick_profiles {
        let tag = format!(
            "r_reach21_six_{}{}{}",
            p.capacities[0], p.capacities[1], p.capacities[2]
        );
        r.line(
            &tag,
            &format!(
                "{} reachable ({} pools; {} outer-decodable; {} unresolved)",
                fmt_commas(p.certified_reachable as u128),
                fmt_commas(p.pools as u128),
                fmt_commas(p.outer_decodable as u128),
                p.unresolved,
            ),
        );
    }
    r.line(
        "r_reach21_six_total",
        &format!(
            "{} reachable ({} outer-decodable; {} unresolved)",
            fmt_commas(census.six_trick_reachable_total as u128),
            fmt_commas(census.six_trick_outer_total as u128),
            census.six_trick_unresolved_total,
        ),
    );
    let t = &census.terminal;
    r.line(
        "r_reach21_terminal",
        &format!(
            "{} reachable ({} pool; {} outer-decodable; {} unresolved)",
            fmt_commas(t.certified_reachable as u128),
            fmt_commas(t.pools as u128),
            fmt_commas(t.outer_decodable as u128),
            t.unresolved,
        ),
    );
    r.finish()
}
