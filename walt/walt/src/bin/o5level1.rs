//! `o5level1` — Obligation O5, stage 3: the LEVEL-1 half of the
//! measurement. What the void epoch does to the seat that actually plays.
//!
//! EXPLORATORY tier. Decisions here are ESTIMATES from a declared sampled
//! epoch, never receipts; walls are contended and approximate.
//!
//! `o5flip` prices the modeled mind σ0 in isolation. This prices the LIVE
//! player: level-1 walt, whose own belief has always been void-correct
//! (`sample_belief` at the root) but whose modeled field was not. Both
//! arms run `level1_evaluate_counted` — the one authority, not a copy —
//! at the same information state, the same n_outer, the same n0, the same
//! outer void mask and the same seed. The ONLY difference is the epoch
//! marker on the root key:
//!
//! - blind arm: `ContinuationFrame::key`      (`voids: None`, Def 4.3)
//! - aware arm: `ContinuationFrame::void_aware_key()` (`Some(v)`, O5)
//!
//! Reported per decision: the argmax tile and its exact rational value in
//! each arm, whether the recommendation moved, the tie-refinement rounds
//! each arm needed, and the π-cache traffic. The π columns are the real
//! memo price of voids in the key: at level 1 the modeled minds are
//! consulted thousands of times per evaluation, and a key that carries
//! voids can no longer merge two positions whose reduced records agree but
//! whose deduced voids do not.
//!
//! Usage:
//!   `o5level1 [--extra <path>] [--hands a,b,c] [--tricks A-B]
//!             [--seat N] [--n-outer N] [--n0 N] [--per-move SECS]`
//!
//! Defaults are the LIVE epoch of `walt_bridge`: n_outer = 50, n0 = 8,
//! per-move 120 s.

use std::time::Instant;

use num_rational::BigRational;
use walt::kernel::ReceiptDecision;
use walt::rules::receipt::{locate_verify_player, parse_file, Receipt};
use walt::rules::replay::state_before_trick;
use walt::rules::{legal_plays, Domino, Seat, Team};
use walt::solver::adaptive::RootPosition;
use walt::solver::policy::{continuation_frame, t1_frame_bid};
use walt::solver::{level1_evaluate_counted, mask_of, Key, Level1Work, SplitMix64};

/// One arm's outcome at one decision.
struct Arm {
    choice: Domino,
    /// The chosen action's value in the DECLARING side's frame (see
    /// [`declaring_make`]).
    value: BigRational,
    /// Every legal action's value, same frame, in the solver's evaluation
    /// order.
    options: Vec<(Domino, BigRational)>,
    work: Level1Work,
    wall_us: u128,
}

/// THE QUANTITY, stated once. `level1_evaluate` returns
/// `P(banked_T1 >= t1_frame_bid)` — the make probability of the solver's
/// INTERNAL T1 frame, which is the declaring side only when the declaring
/// team is already T1. On a T0-declared hand (G1, and 8 of the 14 corpus
/// hands) the raw value is the probability the declaring side is SET.
///
/// Everything this binary prints is rotated here to
/// **P(the declaring side makes its contract)**, which is the quantity
/// the walt records and the level-2 probe quote. The argmax is taken on
/// the RAW value with the seat's own maximize direction and is unaffected
/// by the rotation: rotating is order-reversing exactly when the seat is
/// minimizing, so the chosen tile is identical either way.
fn declaring_make(v: &BigRational, declaring: Team) -> BigRational {
    match declaring {
        Team::T1 => v.clone(),
        Team::T0 => BigRational::from_integer(num_bigint::BigInt::from(1)) - v,
    }
}

fn permille(a: u128, b: u128) -> u128 {
    (a * 1000).checked_div(b).unwrap_or(0)
}

fn permille_of(v: &BigRational) -> i64 {
    use num_bigint::BigInt;
    let scaled = (v * BigRational::from_integer(BigInt::from(1000))).to_integer();
    scaled.to_string().parse().unwrap_or(0)
}

#[allow(clippy::too_many_arguments)]
fn arm(
    label: &str,
    key: &Key,
    decl: walt::rules::Decl,
    bid: u8,
    seat: Seat,
    hand: u32,
    legal: u32,
    sizes: [usize; 4],
    voids: [u32; 4],
    trick_start_played: u32,
    boundary_hand_size: usize,
    n_outer: usize,
    n0: usize,
    per_move: u64,
    maximize: bool,
    declaring: Team,
) -> Arm {
    // One seed for BOTH arms: the outer draw must be the same sequence, so
    // any difference is the modeled minds and nothing else.
    // A declared probe seed, frozen here and shared by both arms.
    let mut rng = SplitMix64(0x0FE5_1A17_0000_00A5);
    let t = Instant::now();
    let (opts, work) = level1_evaluate_counted(
        decl,
        bid,
        seat,
        hand,
        legal,
        key,
        sizes,
        voids,
        trick_start_played,
        boundary_hand_size,
        n_outer,
        n0,
        per_move,
        &mut rng,
    )
    .unwrap_or_else(|e| panic!("{label} arm refused: {e}"));
    let wall_us = t.elapsed().as_micros();
    // Def 6.1's argmax: fixed low-index-first order, strict improvement to
    // replace — the same rule the live seat uses.
    let mut best: Option<(u8, BigRational)> = None;
    for (tile, v) in &opts {
        let better = best
            .as_ref()
            .is_none_or(|(_, b)| if maximize { v > b } else { v < b });
        if better {
            best = Some((*tile, v.clone()));
        }
    }
    let (tile, value) = best.expect("a legal play exists");
    Arm {
        choice: Domino::from_index(usize::from(tile)).expect("tile"),
        value: declaring_make(&value, declaring),
        options: opts
            .iter()
            .map(|(t, v)| {
                (
                    Domino::from_index(usize::from(*t)).expect("tile"),
                    declaring_make(v, declaring),
                )
            })
            .collect(),
        work,
        wall_us,
    }
}

fn main() {
    let mut extras: Vec<std::path::PathBuf> = Vec::new();
    let mut hands_filter: Option<Vec<usize>> = None;
    let mut seat_filter: Option<usize> = None;
    let mut lo = 1usize;
    let mut hi = 7usize;
    let mut n_outer = 50usize;
    let mut n0 = 8usize;
    let mut per_move = 120u64;
    let mut args = std::env::args().skip(1);
    while let Some(a) = args.next() {
        match a.as_str() {
            "--extra" => extras.push(args.next().expect("path").into()),
            "--hands" => {
                hands_filter = Some(
                    args.next()
                        .expect("a,b,c")
                        .split(',')
                        .map(|x| x.parse().expect("hand id"))
                        .collect(),
                )
            }
            "--seat" => seat_filter = Some(args.next().expect("N").parse().expect("seat")),
            "--tricks" => {
                let v = args.next().expect("A-B");
                let (a, b) = v.split_once('-').expect("A-B");
                lo = a.parse().expect("A");
                hi = b.parse().expect("B");
            }
            "--n-outer" => n_outer = args.next().expect("N").parse().expect("n_outer"),
            "--n0" => n0 = args.next().expect("N").parse().expect("n0"),
            "--per-move" => per_move = args.next().expect("S").parse().expect("secs"),
            other => panic!("unknown argument {other:?}"),
        }
    }

    let mut sources: Vec<(String, Receipt)> = Vec::new();
    if extras.is_empty() {
        let vp = locate_verify_player().expect("rob/receipts/verify_player.txt");
        sources.push((
            "verify_player".to_string(),
            parse_file(&vp).expect("parses"),
        ));
    }
    for p in &extras {
        let name = p.file_stem().expect("a name").to_string_lossy().to_string();
        sources.push((name, parse_file(p).expect("parses")));
    }

    println!("O5 STAGE 3 — LEVEL-1 DECISIONS UNDER BOTH BELIEF EPOCHS — EXPLORATORY tier\n");
    println!(
        "SAMPLED ESTIMATES, never receipts. Both arms are level1_evaluate_counted —\n\
         one authority, not a copy — at the same information state, same n_outer,\n\
         same n0, same outer void mask, same seed. The only difference is the epoch\n\
         marker on the root key:\n  \
         blind = ContinuationFrame::key            (voids None; Def 4.3)\n  \
         aware = ContinuationFrame::void_aware_key (voids Some; O5 stage 2)\n\
         The OUTER belief is void-correct in BOTH arms and always has been; only the\n\
         MODELED minds change.\n\
         EVERY PER-MILLE HERE IS P(THE DECLARING SIDE MAKES ITS CONTRACT), exact on\n\
         the sample and rotated out of the solver's internal T1 frame (which reports\n\
         P(banked_T1 >= t1_frame_bid) and is therefore the SET probability on a\n\
         T0-declared hand). The argmax is taken on the raw value with the seat's own\n\
         maximize direction, so the rotation never changes a chosen tile. A seat on\n\
         the defending side is MINIMISING the number printed beside its choice.\n\
         Walls are contended and approximate.\n\
         declared epoch: n_outer {n_outer}, n0 {n0}, per-move {per_move}s, \
         tie refinement per Def 6.3 (4x per round, bounded at 16x)\n\
         tricks {lo}..={hi}{}\n",
        match seat_filter {
            Some(s) => format!(", seat S{s} only"),
            None => String::new(),
        }
    );

    let mut flips = 0usize;
    let mut points = 0usize;
    let mut wall_b = 0u128;
    let mut wall_a = 0u128;
    let mut keys_b = 0u128;
    let mut keys_a = 0u128;
    let mut look_b = 0u128;
    let mut look_a = 0u128;
    let mut miss_b = 0u128;
    let mut miss_a = 0u128;

    for (name, r) in &sources {
        for hand in &r.hands {
            if let Some(f) = &hands_filter {
                if !f.contains(&hand.id) {
                    continue;
                }
            }
            let decl = hand.decl;
            let bid = hand.bid_points as u8;
            for trick_no in lo..=hi {
                for ply in 0..4 {
                    let (_, leader) = state_before_trick(hand, trick_no).expect("boundary");
                    let seat = leader.plus(ply);
                    if let Some(s) = seat_filter {
                        if seat.index() != s {
                            continue;
                        }
                    }
                    let decision = ReceiptDecision::at(hand, trick_no, seat).expect("decision");
                    let own = decision.kernel.viewer_hand();
                    let led = decision.prefix.first().map(|d| decl.led_context(*d));
                    let legal = legal_plays(decl, own, led);
                    if legal.len() < 2 {
                        println!(
                            "  {name} h{} t{trick_no} S{} — FORCED ({}), no evaluation",
                            hand.id,
                            seat.index(),
                            legal.iter().next().expect("one tile")
                        );
                        continue;
                    }
                    let root = RootPosition::from_receipt_trick(hand, trick_no).expect("root");
                    let frame = continuation_frame(decl, &root, &decision.prefix);
                    assert_eq!(frame.seat, seat, "the frame's seat to move is the actor");
                    let sizes = frame.sizes();
                    // The solver's internal convention: T1 maximizes, and
                    // the threshold is stated in that frame. The rotation
                    // is the library's `t1_frame_bid`, never re-derived.
                    let t1_bid = t1_frame_bid(u32::from(bid), root.declaring_team);
                    let go = |label: &str, key: &Key| {
                        arm(
                            label,
                            key,
                            decl,
                            t1_bid,
                            seat,
                            mask_of(own),
                            mask_of(legal),
                            sizes,
                            frame.voids,
                            frame.trick_start_played,
                            frame.boundary_hand_size,
                            n_outer,
                            n0,
                            per_move,
                            seat.team() == walt::rules::Team::T1,
                            root.declaring_team,
                        )
                    };
                    let b = go("blind", &frame.key);
                    let a = go("aware", &frame.void_aware_key());
                    let moved = b.choice != a.choice;
                    points += 1;
                    if moved {
                        flips += 1;
                    }
                    wall_b += b.wall_us;
                    wall_a += a.wall_us;
                    keys_b += b.work.pi_keys as u128;
                    keys_a += a.work.pi_keys as u128;
                    look_b += u128::from(b.work.pi_lookups);
                    look_a += u128::from(a.work.pi_lookups);
                    miss_b += u128::from(b.work.pi_calls);
                    miss_a += u128::from(a.work.pi_calls);
                    let dead = {
                        let sz = decision.kernel.unconstrained_count();
                        let lw = decision.kernel.count();
                        permille(sz - lw, sz)
                    };
                    let actions = |a: &Arm| {
                        a.options
                            .iter()
                            .map(|(t, v)| format!("{t}:{}", permille_of(v)))
                            .collect::<Vec<_>>()
                            .join(" ")
                    };
                    println!(
                        "  {name} h{} t{trick_no} S{} dead {dead}‰                          (declaring {:?}, seat {} it) {}\n\
                         \x20   blind {} ({}‰) | rounds {} | pi {} lookups {} misses \
                         ({}‰ hit) {} keys | {} nodes | {}us\n\
                         \x20   aware {} ({}‰) | rounds {} | pi {} lookups {} misses \
                         ({}‰ hit) {} keys | {} nodes | {}us",
                        hand.id,
                        seat.index(),
                        root.declaring_team,
                        if seat.team() == root.declaring_team {
                            "maximises"
                        } else {
                            "minimises"
                        },
                        if moved { "*** MOVED ***" } else { "" },
                        b.choice,
                        permille_of(&b.value),
                        b.work.rounds,
                        b.work.pi_lookups,
                        b.work.pi_calls,
                        permille(
                            u128::from(b.work.pi_lookups - b.work.pi_calls),
                            u128::from(b.work.pi_lookups)
                        ),
                        b.work.pi_keys,
                        b.work.nodes,
                        b.wall_us,
                        a.choice,
                        permille_of(&a.value),
                        a.work.rounds,
                        a.work.pi_lookups,
                        a.work.pi_calls,
                        permille(
                            u128::from(a.work.pi_lookups - a.work.pi_calls),
                            u128::from(a.work.pi_lookups)
                        ),
                        a.work.pi_keys,
                        a.work.nodes,
                        a.wall_us,
                    );
                    println!("      blind actions {}", actions(&b));
                    println!("      aware actions {}", actions(&a));
                }
            }
        }
    }

    println!("\n#### TOTALS ####");
    println!(
        "  decisions evaluated {points}; recommendation moved {flips} ({}‰)",
        permille(flips as u128, points as u128)
    );
    println!(
        "  pi lookups blind {look_b} aware {look_a} (aware/blind {}‰)",
        permille(look_a, look_b)
    );
    println!(
        "  pi misses  blind {miss_b} aware {miss_a} (aware/blind {}‰)",
        permille(miss_a, miss_b)
    );
    println!(
        "  pi hit rate blind {}‰ aware {}‰",
        permille(look_b - miss_b, look_b),
        permille(look_a - miss_a, look_a)
    );
    println!(
        "  distinct pi keys blind {keys_b} aware {keys_a} (aware/blind {}‰)",
        permille(keys_a, keys_b)
    );
    println!(
        "  wall blind {wall_b}us aware {wall_a}us (aware/blind {}‰)",
        permille(wall_a, wall_b)
    );
}
