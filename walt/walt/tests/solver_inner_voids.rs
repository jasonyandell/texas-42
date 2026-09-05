//! Obligation O5, stage 2 — the void-aware inner minds, one gate per law.
//!
//! EXPLORATORY tier. These gate the machinery, not a play-strength claim.
//!
//! THE EPOCH MARKER. `Key::voids` is the single authority for which belief
//! a modeled mind holds. `None` is SCENARIO-PLAYER.md Def 4.3 — the
//! no-void sizes-fiber, the default, and the epoch of every pre-O5
//! receipt. `Some(v)` is the void-aware epoch: `stepped_voids` accumulates
//! each seat's proved voids through the rules layer's own follow
//! predicate, and `Solver::pi` hands the mask to `sample_belief`, whose
//! shuffle-and-reject then draws uniformly from the LAWFUL fiber.
//!
//! The four laws, one coordinate each, plus a pinned strictness witness:
//!
//! 1. ACCUMULATION. The voids the solve carries down a path are the voids
//!    the record derives — checked against two independent derivations
//!    (`continuation_frame`'s own replay loop and `voids_before_trick`, the
//!    kernel's authority), at every one of the 28 plays of every hand of
//!    the frozen transcript.
//! 2. LAWFULNESS. Every world drawn in the void-aware epoch is a member of
//!    the kernel's lawful fiber Φ(C) — `Kernel::contains`, which re-checks
//!    the whole cell system rather than the mask this crate accumulated.
//! 3. UNIFORMITY, by construction and exactly. Rejection is EXACTLY the
//!    lawful predicate: on one shared seed the void-aware draw sequence is
//!    element-for-element the lawful subsequence of the void-blind one. No
//!    lawful world is over- or under-weighted, so uniformity on the
//!    sizes-fiber transports to uniformity on Φ(C) unchanged (§4.2), and
//!    the per-world probability is exactly 1/Z by construction. The
//!    companion coordinate is exhaustive support coverage on a 7-world
//!    fiber: nothing lawful is structurally unreachable.
//! 4. KEY DISTINCTNESS. Two positions with equal reduced record κ and
//!    different void histories are ONE key in the default epoch and TWO in
//!    the void-aware epoch. The witness is a legal play pair, exhibited
//!    with the hands that make both branches legal.
//!
//! STRICTNESS, two directions, both PINNED:
//!
//! - the void-aware σ0 plays a different tile from the void-blind σ0 at a
//!   named information state (so the mask is not decorative);
//! - the void-blind σ0 reproduces the PRE-SLICE oracle exactly. Those 117
//!   decisions were captured by running byte-identical source at commit
//!   a0d594b, the parent of this slice, and the sample pinned below is a
//!   verbatim excerpt of that capture. The default epoch is not permitted
//!   to move, and re-deriving it here would prove nothing — the anchor is
//!   the older binary's output.

mod common;

use std::sync::Arc;
use std::time::Duration;

use common::receipt;
use walt::kernel::ReceiptDecision;
use walt::rules::receipt::ReceiptHand;
use walt::rules::replay::{state_before_trick, voids_before_trick};
use walt::rules::{legal_plays, ContextSet, Decl, Domino, DominoSet, Pip, Seat};
use walt::solver::adaptive::{PublicRecord, RootPosition, SlicePolicy};
use walt::solver::policy::{continuation_frame, Level0Field};
use walt::solver::{
    mask_of, sample_belief, set_of, Deadline, Field, Key, Shared, Solver, SplitMix64,
};

/// The declared epoch of every σ0 in this file: the live one.
const N0: usize = 2;

fn pip(v: u8) -> Pip {
    Pip::new(v).expect("a pip")
}

fn dom(a: u8, b: u8) -> Domino {
    Domino::new(pip(a), pip(b))
}

/// A tile mask from a seat's void CONTEXTS, through the rules layer's
/// effective incidence — the same fold `continuation_frame` and the
/// kernel's `allowed` use. Suit logic is never reimplemented here.
fn mask_from_contexts(decl: Decl, contexts: ContextSet) -> u32 {
    contexts
        .iter()
        .fold(0u32, |a, q| a | mask_of(decl.effective_incidence(q)))
}

/// Every tile of a hand in play order.
fn played_line(hand: &ReceiptHand) -> Vec<Domino> {
    hand.tricks
        .iter()
        .flat_map(|t| t.plays.iter().map(|(_, d)| *d))
        .collect()
}

/// A solver whose only job is to own `child_after_play` — no worlds, no
/// evaluation. The step semantics are what is under test.
fn stepper(decl: Decl) -> Solver {
    let sh = Arc::new(Shared::new(
        decl,
        30,
        vec![N0],
        0,
        7,
        Deadline::after(Duration::from_secs(3600)),
    ));
    Solver::new(
        sh,
        Seat::S0,
        0,
        true,
        Vec::new(),
        Vec::new(),
        Field::Level(0),
    )
}

/// The frame a decision point presents to a sampler: viewer, own hand,
/// played mask, sizes, and the record's void masks.
struct Frame {
    viewer: usize,
    viewer_hand: u32,
    played: u32,
    sizes: [usize; 4],
    voids: [u32; 4],
}

fn frame_at(hand: &ReceiptHand, trick_no: usize, seat: Seat) -> Frame {
    let (hands, _) = state_before_trick(hand, trick_no).expect("a trick boundary");
    let ctx = voids_before_trick(hand, trick_no);
    Frame {
        viewer: seat.index(),
        viewer_hand: mask_of(hands[seat.index()]),
        played: mask_of(
            hand.tricks
                .iter()
                .take(trick_no - 1)
                .flat_map(|t| t.plays.iter().map(|(_, d)| *d))
                .collect::<DominoSet>(),
        ),
        sizes: core::array::from_fn(|s| hands[s].len()),
        voids: core::array::from_fn(|s| mask_from_contexts(hand.decl, ctx[s])),
    }
}

// ---------------------------------------------------------------------------
// LAW 1 — accumulation: the carried voids ARE the record's voids.
// ---------------------------------------------------------------------------

/// Stepping a void-aware key down a hand's played line reproduces, at
/// every ply, the voids two independent derivations read off the record:
/// `continuation_frame`'s own replay loop (which walks the history with
/// its own follow test, from a key that carries no marker) and
/// `voids_before_trick` (the kernel's authority, at trick boundaries). The
/// default epoch carries no voids at all, at any ply.
#[test]
fn carried_voids_match_the_record_at_every_ply() {
    let r = receipt();
    let mut checked_plies = 0usize;
    let mut checked_boundaries = 0usize;
    for hand in &r.hands {
        let decl = hand.decl;
        let root = RootPosition::from_receipt_trick(hand, 1).expect("a trick-1 root");
        assert!(
            root.voids.iter().all(|v| v.is_empty()),
            "nothing is deduced before the first lead"
        );
        let line = played_line(hand);
        let s = stepper(decl);

        let blind = continuation_frame(decl, &root, &[]).key;
        let mut aware = continuation_frame(decl, &root, &[]).void_aware_key();
        assert_eq!(blind.voids, None, "the default epoch carries no voids");
        assert_eq!(
            aware.voids,
            Some([0; 4]),
            "the void-aware epoch starts from the record's empty voids"
        );

        let mut blind_walk = blind.clone();
        for (i, &tile) in line.iter().enumerate() {
            aware = s.child_after_play(&aware, tile, 0);
            blind_walk = s.child_after_play(&blind_walk, tile, 0);
            assert_eq!(
                blind_walk.voids, None,
                "hand {} ply {i}: the default epoch never starts tracking",
                hand.id
            );

            // Derivation two: continuation_frame's own history replay.
            let frame = continuation_frame(decl, &root, &line[..=i]);
            assert_eq!(
                aware.voids,
                Some(frame.voids),
                "hand {} ply {i}: carried voids differ from the record's replay",
                hand.id
            );
            checked_plies += 1;

            // Derivation three, at trick boundaries: the kernel authority.
            if (i + 1) % 4 == 0 && (i + 1) / 4 < 7 {
                let trick_no = (i + 1) / 4 + 1;
                let ctx = voids_before_trick(hand, trick_no);
                let expect: [u32; 4] = core::array::from_fn(|s| mask_from_contexts(decl, ctx[s]));
                assert_eq!(
                    aware.voids,
                    Some(expect),
                    "hand {} before trick {trick_no}: carried voids differ from \
                     voids_before_trick",
                    hand.id
                );
                checked_boundaries += 1;
            }
        }
        // The reduced record itself is untouched by the epoch.
        assert_eq!(aware.played, blind_walk.played, "hand {}", hand.id);
        assert_eq!(aware.banked_t1, blind_walk.banked_t1, "hand {}", hand.id);
        assert_eq!(aware.banked_t0, blind_walk.banked_t0, "hand {}", hand.id);
        assert_eq!(aware.leader, blind_walk.leader, "hand {}", hand.id);
    }
    assert_eq!(checked_plies, 28 * 13, "every ply of every receipt hand");
    assert_eq!(checked_boundaries, 6 * 13, "every interior trick boundary");
}

// ---------------------------------------------------------------------------
// LAW 2 — lawfulness: every drawn world is in Φ(C).
// ---------------------------------------------------------------------------

/// The transcript's most heavily refuted trick-start decision (stage 1's
/// census): hand 8, trick 4, the trick's leader S1. |Φ(C)| = 1200 against
/// a 34650-world sizes-fiber, so 965‰ of the void-blind mind's belief
/// there is a world the record has already ruled out.
const DEAD_SPECIMEN: (usize, usize) = (8, 4);

/// Every world the void-aware sampler draws at that decision is a member
/// of the lawful fiber, as decided by `Kernel::contains` — the full cell
/// system, independent of the mask this crate accumulated. The void-blind
/// sampler on the same frame draws worlds that are NOT members, in the
/// proportion the exact count predicts. That second half is the defect O5
/// measures, asserted rather than described.
#[test]
fn every_void_aware_world_is_lawful_and_the_blind_ones_are_not() {
    let r = receipt();
    let (hand_id, trick_no) = DEAD_SPECIMEN;
    let hand = &r.hands[hand_id];
    let (_, leader) = state_before_trick(hand, trick_no).expect("a trick boundary");
    let decision = ReceiptDecision::at(hand, trick_no, leader).expect("a decision point");
    let kernel = &decision.kernel;
    assert_eq!(kernel.count(), 1200, "the pinned lawful fiber");
    assert_eq!(
        kernel.unconstrained_count(),
        34650,
        "the pinned sizes-fiber"
    );

    let f = frame_at(hand, trick_no, leader);
    let lawful = |w: &[u32; 4]| {
        let world = kernel.world(core::array::from_fn(|slot| {
            set_of(w[kernel.hidden()[slot].seat.index()])
        }));
        kernel.contains(&world)
    };

    const DRAWS: usize = 4_000;
    let mut rng = SplitMix64(0x0000_0005_0000_0000);
    let aware = sample_belief(
        f.viewer,
        f.viewer_hand,
        f.played,
        f.sizes,
        f.voids,
        DRAWS,
        &mut rng,
    )
    .expect("the specimen frame is feasible");
    for (i, w) in aware.iter().enumerate() {
        assert!(lawful(w), "void-aware draw {i} is outside the lawful fiber");
    }

    let mut rng = SplitMix64(0x0000_0005_0000_0000);
    let blind = sample_belief(
        f.viewer,
        f.viewer_hand,
        f.played,
        f.sizes,
        [0; 4],
        DRAWS,
        &mut rng,
    )
    .expect("an all-zero void mask never rejects");
    let refuted = blind.iter().filter(|w| !lawful(w)).count();
    assert!(
        refuted * 1000 / DRAWS >= 900,
        "the void-blind mind's belief here is mostly refuted worlds \
         ({refuted} of {DRAWS}); the exact fiber ratio says 965‰"
    );
}

// ---------------------------------------------------------------------------
// LAW 3 — uniformity, by construction: rejection IS the lawful predicate.
// ---------------------------------------------------------------------------

/// On one shared seed the void-aware draw sequence is EXACTLY the lawful
/// subsequence of the void-blind one, element for element. That is the
/// whole of the §4.2 rejection argument made mechanical: the acceptance
/// region is the lawful set and nothing else, so a source uniform on the
/// sizes-fiber stays uniform after filtering — no lawful world is
/// over-weighted, none is dropped, and the per-world probability is
/// exactly 1/Z by construction rather than by measurement.
#[test]
fn rejection_is_exactly_the_lawful_predicate() {
    let r = receipt();
    let (hand_id, trick_no) = DEAD_SPECIMEN;
    let hand = &r.hands[hand_id];
    let (_, leader) = state_before_trick(hand, trick_no).expect("a trick boundary");
    let f = frame_at(hand, trick_no, leader);

    const SOURCE: usize = 20_000;
    const SEED: u64 = 0x00A5_A5A5_0000_0011;
    let mut rng = SplitMix64(SEED);
    let blind = sample_belief(
        f.viewer,
        f.viewer_hand,
        f.played,
        f.sizes,
        [0; 4],
        SOURCE,
        &mut rng,
    )
    .expect("an all-zero void mask never rejects");
    let lawful_subsequence: Vec<[u32; 4]> = blind
        .iter()
        .copied()
        .filter(|w| (0..4).all(|s| w[s] & f.voids[s] == 0))
        .collect();
    assert!(
        lawful_subsequence.len() > 100,
        "the specimen must accept enough draws to be a test"
    );

    let mut rng = SplitMix64(SEED);
    let aware = sample_belief(
        f.viewer,
        f.viewer_hand,
        f.played,
        f.sizes,
        f.voids,
        lawful_subsequence.len(),
        &mut rng,
    )
    .expect("the specimen frame is feasible");
    assert_eq!(
        aware, lawful_subsequence,
        "the void-aware stream is the lawful subsequence of the void-blind stream"
    );
}

/// The companion coordinate: on a small fiber the sampler reaches ALL of
/// Φ(C) — nothing lawful is structurally unreachable — and nothing
/// outside it. Hand 8 trick 6 has |Φ(C)| = 7 against a 90-world
/// sizes-fiber, so the comparison is exhaustive. The per-world counts are
/// a PINNED integer witness at the declared seed and draw count, not a
/// statistical test: uniformity is law 3's construction argument, and this
/// is the reproducible fingerprint of the stream that argument describes.
#[test]
fn the_small_fiber_support_is_covered_exactly() {
    let r = receipt();
    let hand = &r.hands[8];
    let trick_no = 6;
    let (_, leader) = state_before_trick(hand, trick_no).expect("a trick boundary");
    let decision = ReceiptDecision::at(hand, trick_no, leader).expect("a decision point");
    let kernel = &decision.kernel;
    assert_eq!(kernel.count(), 7, "the pinned small lawful fiber");
    assert_eq!(kernel.unconstrained_count(), 90, "the pinned sizes-fiber");

    let f = frame_at(hand, trick_no, leader);
    let mut enumerated: Vec<[u32; 4]> = kernel
        .worlds()
        .map(|w| core::array::from_fn(|s| mask_of(w.hand(Seat::from_index(s).expect("seat")))))
        .collect();
    enumerated.sort_unstable();
    assert_eq!(enumerated.len(), 7, "the enumeration agrees with the count");

    const DRAWS: usize = 7_000;
    let mut rng = SplitMix64(0x00C0_FFEE_0000_0007);
    let drawn = sample_belief(
        f.viewer,
        f.viewer_hand,
        f.played,
        f.sizes,
        f.voids,
        DRAWS,
        &mut rng,
    )
    .expect("the specimen frame is feasible");
    let mut counts = vec![0usize; enumerated.len()];
    for w in &drawn {
        let idx = enumerated
            .binary_search(w)
            .expect("every draw is an enumerated lawful world");
        counts[idx] += 1;
    }
    assert!(
        counts.iter().all(|&c| c > 0),
        "every lawful world is reachable: {counts:?}"
    );
    assert_eq!(counts.iter().sum::<usize>(), DRAWS, "every draw is counted");
    assert_eq!(counts, PINNED_SMALL_FIBER_COUNTS, "the pinned draw counts");
}

/// Per-world draw counts at seed 0x00C0FFEE00000007 over 7000 draws on the
/// 7-world fiber of hand 8 trick 6. A determinism freeze, not a claim.
const PINNED_SMALL_FIBER_COUNTS: [usize; 7] = [991, 1035, 1035, 1009, 1000, 960, 970];

// ---------------------------------------------------------------------------
// LAW 4 — key distinctness across a void-distinct pair with equal κ.
// ---------------------------------------------------------------------------

/// Two legal completions of one trick that reach the SAME reduced record κ
/// through DIFFERENT void histories.
///
/// The construction: seat 0 leads a five, seat 1 trumps and wins, and
/// seats 2 and 3 hold between them one tile that FOLLOWS the led context
/// and one that does not. Across the two branches the played mask, the
/// winning tile, the winning SEAT, the trick's points and therefore the
/// banked totals are identical; only WHICH of seats 2 and 3 was shown void
/// differs. κ cannot see the difference. The void-aware key can, and that
/// is what lets the memo and the π cache stop merging two positions whose
/// modeled beliefs are not the same.
///
/// Both branches are exhibited as legal plays: the discarding seat is
/// checked to hold nothing of the led context, so the rules layer admits
/// the discard, and the following seat is checked to hold its tile there.
#[test]
fn a_void_distinct_pair_with_equal_kappa_keys_apart_only_in_the_new_epoch() {
    let decl = Decl::PipTrump(pip(6));
    let lead = dom(5, 4);
    let winner_tile = dom(6, 6);
    let follower = dom(5, 1);
    let discard = dom(3, 2);
    let led = decl.led_context(lead);
    assert!(decl.follows(follower, led), "5-1 follows a led five");
    assert!(
        !decl.follows(discard, led),
        "3-2 does not follow a led five"
    );
    assert!(!decl.follows(winner_tile, led), "6-6 is trump, not a five");

    // Hands that make BOTH branches legal: neither seat 2 nor seat 3 holds
    // any five beyond the one tile at issue, so whichever of them discards
    // is lawfully void there.
    let a_seat2: DominoSet = [follower, dom(4, 0)].into_iter().collect();
    let a_seat3: DominoSet = [discard, dom(4, 3)].into_iter().collect();
    let b_seat2: DominoSet = [discard, dom(4, 0)].into_iter().collect();
    let b_seat3: DominoSet = [follower, dom(4, 3)].into_iter().collect();
    for (label, h, tile) in [
        ("A seat2", a_seat2, follower),
        ("A seat3", a_seat3, discard),
        ("B seat2", b_seat2, discard),
        ("B seat3", b_seat3, follower),
    ] {
        assert!(
            legal_plays(decl, h, Some(led)).contains(tile),
            "{label} may lawfully play its branch tile"
        );
    }

    let s = stepper(decl);
    let walk = |voids: Option<[u32; 4]>, third: Domino, fourth: Domino| {
        let mut k = Key {
            played: 0,
            leader: 0,
            plays: Vec::new(),
            banked_t1: 0,
            banked_t0: 0,
            alive: 0,
            voids,
        };
        for t in [lead, winner_tile, third, fourth] {
            k = s.child_after_play(&k, t, 0);
        }
        k
    };

    let blind_a = walk(None, follower, discard);
    let blind_b = walk(None, discard, follower);
    assert_eq!(
        blind_a, blind_b,
        "the default epoch's key cannot tell the two void histories apart"
    );

    let aware_a = walk(Some([0; 4]), follower, discard);
    let aware_b = walk(Some([0; 4]), discard, follower);
    assert_ne!(
        aware_a, aware_b,
        "the void-aware key separates the two void histories"
    );

    // And it separates them for exactly the right reason. Seat 1 trumped
    // the led five, so it is shown void in fives in BOTH branches — the
    // rules layer's follow predicate does not care that the discard won
    // the trick. The branches differ in the ONE coordinate they should:
    // which of seats 2 and 3 discarded.
    let five_mask = mask_of(decl.effective_incidence(led));
    assert_eq!(
        aware_a.voids,
        Some([0, five_mask, 0, five_mask]),
        "branch A shows seats 1 and 3 void in the led context"
    );
    assert_eq!(
        aware_b.voids,
        Some([0, five_mask, five_mask, 0]),
        "branch B shows seats 1 and 2 void in the led context"
    );

    // κ itself is identical: strip the marker and the keys coincide.
    let mut stripped = aware_a.clone();
    stripped.voids = None;
    assert_eq!(
        stripped, blind_b,
        "the reduced record κ is the same position in both branches"
    );
}

// ---------------------------------------------------------------------------
// STRICTNESS — the flag bites, and the default does not move.
// ---------------------------------------------------------------------------

/// The information state where the two epochs' σ0 disagree: hand 8,
/// trick 5, its leader S3. |Φ(C)| = 92 against a 1680-world sizes-fiber,
/// so 945‰ of the void-blind mind's belief there is refuted.
const FLIP_SPECIMEN: (usize, usize) = (8, 5);

/// PINNED strictness witness. Without it every gate above would still pass
/// on a sampler that accepted the mask and ignored it.
#[test]
fn the_void_aware_field_changes_a_pinned_sigma0_choice() {
    let r = receipt();
    let (hand_id, trick_no) = FLIP_SPECIMEN;
    let hand = &r.hands[hand_id];
    let (hands, leader) = state_before_trick(hand, trick_no).expect("a trick boundary");
    let decision = ReceiptDecision::at(hand, trick_no, leader).expect("a decision point");
    assert_eq!(decision.kernel.count(), 92, "the pinned lawful fiber");
    assert_eq!(
        decision.kernel.unconstrained_count(),
        1680,
        "the pinned sizes-fiber"
    );

    let root = RootPosition::from_receipt_trick(hand, trick_no).expect("a root");
    let record = PublicRecord {
        leader,
        trick_plays: &[],
        banked: root.banked,
        root: &root,
        history: &[],
    };
    let own = hands[leader.index()];
    let legal = legal_plays(hand.decl, own, None);
    assert!(legal.len() > 1, "a specimen must offer a choice");

    let blind = Level0Field::new(N0);
    let aware = Level0Field::void_aware(N0);
    assert!(!blind.conditions_on_voids());
    assert!(aware.conditions_on_voids());
    assert_ne!(blind.id(), aware.id(), "a different field, a different id");

    let b = blind.choose(hand.decl, own, legal, &record);
    let a = aware.choose(hand.decl, own, legal, &record);
    assert_eq!(b, dom(5, 3), "the pinned void-blind choice");
    assert_eq!(a, dom(0, 0), "the pinned void-aware choice");
}

/// The PRE-SLICE oracle. These eleven decisions are a verbatim excerpt of
/// the 117 captured by running byte-identical source at commit a0d594b,
/// the parent of this slice, BEFORE `Key` carried a void marker. The
/// default epoch reproduces them exactly, which is what "flag off changes
/// nothing" means operationally: same stream, same worlds, same dice
/// seeds, same argmax.
const PRE_O5_HAND3_LINE: [(usize, usize, (u8, u8)); 11] = [
    (4, 2, (3, 1)),
    (4, 3, (3, 2)),
    (4, 0, (3, 0)),
    (5, 0, (4, 0)),
    (5, 1, (3, 3)),
    (5, 2, (3, 1)),
    (5, 3, (3, 2)),
    (6, 0, (5, 0)),
    (6, 1, (3, 3)),
    (6, 2, (4, 1)),
    (6, 3, (3, 2)),
];

#[test]
fn the_default_epoch_reproduces_the_pre_slice_oracle() {
    let r = receipt();
    let hand = &r.hands[3];
    let blind = Level0Field::new(N0);
    assert_eq!(blind.id(), "field:level0-n2-v1", "the pre-slice field id");
    for (trick_no, seat_index, tile) in PRE_O5_HAND3_LINE {
        let (_, leader) = state_before_trick(hand, trick_no).expect("a trick boundary");
        let seat = Seat::from_index(seat_index).expect("seat");
        let decision = ReceiptDecision::at(hand, trick_no, seat).expect("a decision point");
        let own = decision.kernel.viewer_hand();
        let led = decision.prefix.first().map(|d| hand.decl.led_context(*d));
        let legal = legal_plays(hand.decl, own, led);
        assert!(legal.len() > 1, "t{trick_no} S{seat_index} offers a choice");
        let root = RootPosition::from_receipt_trick(hand, trick_no).expect("a root");
        let record = PublicRecord {
            leader,
            trick_plays: &decision.prefix,
            banked: root.banked,
            root: &root,
            history: &decision.prefix,
        };
        assert_eq!(
            blind.choose(hand.decl, own, legal, &record),
            dom(tile.0, tile.1),
            "hand 3 trick {trick_no} S{seat_index} moved off the pre-slice oracle"
        );
    }
}
