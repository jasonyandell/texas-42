//! `o5match` — Obligation O5, stage 4: a MIRRORED match, void-aware
//! level-1 against void-blind level-1.
//!
//! EXPLORATORY tier. Sampled play, small n, no strength claim survives
//! this file: a mirrored margin over a few dozen deals is an observation,
//! not a result. Nothing here is a receipt.
//!
//! WHY IT EXISTS. Every other O5 measurement says the belief epoch CHANGES
//! decisions. None of them says which epoch is better. Only play does.
//!
//! THE DRIVER IS OVER THE LIBRARY AUTHORITY. Both seats' decisions are
//! `solver::level1_evaluate` — the same function the live player's policy
//! is, reached through `policy::continuation_frame` — so this binary adds
//! no fourth copy of the level-1 policy and no second implementation of
//! the void epoch. It could not be built on `playout.rs` or
//! `walt_bridge.rs`: each of those carries a PRIVATE `Key`/`PiKey`/`Solver`
//! copy, and `playout.rs`'s copy deliberately retains the filed §3.4
//! banked-PiKey defect.
//!
//! THE MIRROR. For each deal index d:
//!
//! - game A: seats of T1 run the VOID-AWARE epoch, seats of T0 the
//!   VOID-BLIND one;
//! - game B: the same deal, the epochs swapped.
//!
//! The deal is identical in both games, so deal luck cancels exactly. The
//! aware side's pair total is `banked_T1(A) + (42 − banked_T1(B))`, and
//! the two totals sum to 84 by count conservation — an assertion here, not
//! an assumption.
//!
//! THE FRAME, declared and fixed (this driver has no auction): contract
//! P30 held by T1, declarer S1 leads trick 1, declaration is taken from a
//! declared cycle over the corpus's declarations so the match is not one
//! trump repeated. Every seat plays its own level-1 best response; there
//! is no dealer, no bidding model, and no claim that the contract is a
//! reasonable one on any particular deal.
//!
//! Usage: `o5match [--deals N] [--from N] [--n-outer N] [--n0 N]
//!                 [--per-move SECS]`

use std::time::Instant;

use walt::rules::rules::{legal_plays, Trick};
use walt::rules::{Decl, Domino, DominoSet, Pip, Seat, Team};
use walt::solver::adaptive::RootPosition;
use walt::solver::policy::{continuation_frame, t1_frame_bid};
use walt::solver::{level1_evaluate, mask_of, SplitMix64};

const CONTRACT: u32 = 30;

/// The declaration cycle: one per corpus declaration family, so the match
/// is not seven tricks of one trump repeated. Doubles-trump and no-trump
/// are deliberately included — `stepped_voids` delegates follow to the
/// rules layer, and this is where that delegation gets exercised in play.
fn declaration(index: usize) -> Decl {
    let p = |v: u8| Pip::new(v).expect("pip");
    match index % 9 {
        n @ 0..=6 => Decl::PipTrump(p(n as u8)),
        7 => Decl::DoublesTrump,
        _ => Decl::NoTrump,
    }
}

/// A deal: 28 tiles shuffled into four hands of seven, from a frozen
/// per-index stream. No wall clock, no ambient entropy.
fn deal(index: usize) -> [DominoSet; 4] {
    const DEAL_SEED: u64 = 0x0F1E_2D3C_4B5A_6978;
    let mut rng = SplitMix64(DEAL_SEED ^ walt::solver::mix(index as u64));
    let mut tiles: Vec<Domino> = (0..28)
        .map(|i| Domino::from_index(i).expect("tile"))
        .collect();
    for i in (1..tiles.len()).rev() {
        let j = rng.below((i + 1) as u64) as usize;
        tiles.swap(i, j);
    }
    core::array::from_fn(|s| tiles[s * 7..(s + 1) * 7].iter().copied().collect())
}

struct Epochs {
    /// Which team runs the void-aware epoch this game.
    aware_team: Team,
    /// The deal this game is playing. It enters the belief seed so that
    /// two DIFFERENT deals do not share an outer draw stream at the same
    /// (seat, played mask) — at trick 1 the played mask is empty in every
    /// deal, so without this every deal's opening lead would run on one
    /// stream per seat. It is deliberately NOT the epoch: both arms of a
    /// mirrored pair carry the same deal index and therefore the same
    /// seeds, which is what makes the pair a controlled comparison.
    deal: usize,
    n_outer: usize,
    n0: usize,
    per_move: u64,
}

/// Play one whole hand out. Returns `banked_T1` and the decisions made.
fn play(decl: Decl, hands0: [DominoSet; 4], e: &Epochs) -> (u32, usize, u128) {
    let mut hands = hands0;
    let mut leader = Seat::S1;
    let mut banked = [0u32; 2];
    let mut prior_played = DominoSet::EMPTY;
    let mut voids = [walt::rules::ContextSet::EMPTY; 4];
    let mut decisions = 0usize;
    let mut wall = 0u128;

    for _trick in 0..7 {
        let mut trick_plays: Vec<Domino> = Vec::new();
        for ply in 0..4 {
            let seat = leader.plus(ply);
            let led = trick_plays.first().map(|d| decl.led_context(*d));
            let legal = legal_plays(decl, hands[seat.index()], led);
            let tile = if legal.len() == 1 {
                legal.iter().next().expect("one tile")
            } else {
                let root = RootPosition {
                    decl,
                    bid: CONTRACT,
                    declaring_team: Team::T1,
                    leader,
                    banked,
                    trick_plays: Vec::new(),
                    prior_played,
                    voids,
                };
                let frame = continuation_frame(decl, &root, &trick_plays);
                assert_eq!(frame.seat, seat, "the frame's seat to move is the actor");
                let key = if seat.team() == e.aware_team {
                    frame.void_aware_key()
                } else {
                    frame.key.clone()
                };
                // One seed per (deal, seat, played mask): the belief stream
                // is a pure function of the structural coordinates, and
                // BOTH arms of a mirrored pair see the same stream because
                // the epoch is not one of those coordinates.
                let mut rng = SplitMix64(
                    0x0FE5_1A17_0000_0000
                        ^ walt::solver::mix(e.deal as u64)
                        ^ walt::solver::mix(seat.index() as u64)
                        ^ walt::solver::mix(u64::from(mask_of(prior_played))),
                );
                let t = Instant::now();
                let opts = level1_evaluate(
                    decl,
                    t1_frame_bid(CONTRACT, Team::T1),
                    seat,
                    mask_of(hands[seat.index()]),
                    mask_of(legal),
                    &key,
                    frame.sizes(),
                    frame.voids,
                    frame.trick_start_played,
                    frame.boundary_hand_size,
                    e.n_outer,
                    e.n0,
                    e.per_move,
                    &mut rng,
                )
                .unwrap_or_else(|err| panic!("level-1 refused mid-match: {err}"));
                wall += t.elapsed().as_micros();
                decisions += 1;
                let maximize = seat.team() == Team::T1;
                let mut best: Option<(u8, num_rational::BigRational)> = None;
                for (tile, v) in &opts {
                    let better = best
                        .as_ref()
                        .is_none_or(|(_, b)| if maximize { v > b } else { v < b });
                    if better {
                        best = Some((*tile, v.clone()));
                    }
                }
                Domino::from_index(usize::from(best.expect("a legal play").0)).expect("tile")
            };
            // Voids are a derived view of the play, taken through the rules
            // layer's own follow predicate.
            if let Some(led) = led {
                if !decl.follows(tile, led) {
                    voids[seat.index()].insert(led);
                }
            }
            assert!(hands[seat.index()].remove(tile), "the seat holds its tile");
            trick_plays.push(tile);
        }
        let doms: [Domino; 4] = core::array::from_fn(|i| trick_plays[i]);
        let trick = Trick::new(leader, doms).expect("distinct tiles");
        let winner = trick.winner(decl);
        banked[winner.team().index()] += trick.points();
        for d in doms {
            prior_played.insert(d);
        }
        leader = winner;
    }
    assert_eq!(banked[0] + banked[1], 42, "count conservation");
    (banked[Team::T1.index()], decisions, wall)
}

fn main() {
    let mut deals = 8usize;
    let mut from = 0usize;
    let mut n_outer = 16usize;
    let mut n0 = 4usize;
    let mut per_move = 120u64;
    let mut args = std::env::args().skip(1);
    while let Some(a) = args.next() {
        match a.as_str() {
            "--deals" => deals = args.next().expect("N").parse().expect("deals"),
            "--from" => from = args.next().expect("N").parse().expect("from"),
            "--n-outer" => n_outer = args.next().expect("N").parse().expect("n_outer"),
            "--n0" => n0 = args.next().expect("N").parse().expect("n0"),
            "--per-move" => per_move = args.next().expect("S").parse().expect("secs"),
            other => panic!("unknown argument {other:?}"),
        }
    }

    println!("O5 STAGE 4 — MIRRORED MATCH, VOID-AWARE vs VOID-BLIND — EXPLORATORY tier\n");
    println!(
        "SAMPLED PLAY at small n. A mirrored margin here is an OBSERVATION, never a\n\
         strength result, and nothing in this output is a receipt.\n\
         Both seats decide by solver::level1_evaluate — the library authority, not a\n\
         copy. The ONLY difference between the arms is the epoch marker on the root\n\
         key (Key::voids: None vs Some).\n\
         frame: contract P{CONTRACT} held by T1, S1 leads trick 1, declaration cycles\n\
         over the nine straight declarations (doubles-trump and no-trump included).\n\
         There is no auction and no claim the contract is reasonable on any deal.\n\
         epoch: n_outer {n_outer}, n0 {n0}, per-move {per_move}s\n\
         deals {from}..{}, each played TWICE with the epochs swapped\n",
        from + deals
    );

    let mut aware_total = 0i64;
    let mut blind_total = 0i64;
    let mut aware_makes = 0usize;
    let mut blind_makes = 0usize;
    let mut aware_wins = 0usize;
    let mut blind_wins = 0usize;
    let mut ties = 0usize;
    let mut decisions = 0usize;
    let mut wall = 0u128;
    let mut margins: Vec<i64> = Vec::new();

    for d in from..(from + deals) {
        let decl = declaration(d);
        let hands = deal(d);
        let (a_t1, da, wa) = play(
            decl,
            hands,
            &Epochs {
                aware_team: Team::T1,
                deal: d,
                n_outer,
                n0,
                per_move,
            },
        );
        let (b_t1, db, wb) = play(
            decl,
            hands,
            &Epochs {
                aware_team: Team::T0,
                deal: d,
                n_outer,
                n0,
                per_move,
            },
        );
        decisions += da + db;
        wall += wa + wb;
        // Game A: aware is T1. Game B: aware is T0, whose points are 42 − T1's.
        let aware_pair = a_t1 as i64 + (42 - b_t1 as i64);
        let blind_pair = (42 - a_t1 as i64) + b_t1 as i64;
        assert_eq!(aware_pair + blind_pair, 84, "the mirrored pair conserves");
        aware_total += aware_pair;
        blind_total += blind_pair;
        margins.push(aware_pair - blind_pair);
        // Marks: the declaring side is T1 in both games, so game A scores
        // the aware epoch's contract and game B the blind epoch's.
        let a_made = a_t1 >= CONTRACT;
        let b_made = b_t1 >= CONTRACT;
        if a_made {
            aware_makes += 1;
        }
        if b_made {
            blind_makes += 1;
        }
        match aware_pair.cmp(&blind_pair) {
            std::cmp::Ordering::Greater => aware_wins += 1,
            std::cmp::Ordering::Less => blind_wins += 1,
            std::cmp::Ordering::Equal => ties += 1,
        }
        println!(
            "  deal {d:>3} {decl:?}: A(T1 aware) {a_t1}/42 {} | B(T1 blind) {b_t1}/42 {} \
             | pair aware {aware_pair} blind {blind_pair}",
            if a_made { "MADE" } else { "set " },
            if b_made { "MADE" } else { "set " },
        );
    }

    println!(
        "\n#### TOTALS over {deals} mirrored deals ({} games) ####",
        deals * 2
    );
    println!(
        "  points: aware {aware_total}, blind {blind_total} (they sum to {})",
        deals * 84
    );
    println!(
        "  margin: aware {}{} points over the pair set",
        if aware_total >= blind_total { "+" } else { "" },
        aware_total - blind_total
    );
    println!(
        "  contracts made as declarer: aware {aware_makes}/{deals}, blind {blind_makes}/{deals}"
    );
    println!("  mirrored pairs: aware ahead {aware_wins}, blind ahead {blind_wins}, level {ties}");
    println!("  decisions {decisions}, level-1 wall {wall}us (contended, approximate)");
    margins.sort_unstable();
    println!(
        "  per-pair point margin (aware minus blind): min {} median {} max {}",
        margins[0],
        margins[(margins.len() - 1) / 2],
        margins[margins.len() - 1],
    );
    println!(
        "\n  READ THIS AS AN OBSERVATION. {deals} mirrored deals at n_outer {n_outer} /\n\
         n0 {n0} is a small sample against a large per-deal variance, no interval is\n\
         computed (O6 is unbuilt), and the contract is fixed rather than bid. A margin\n\
         in either direction here does not settle which epoch plays better."
    );
}
