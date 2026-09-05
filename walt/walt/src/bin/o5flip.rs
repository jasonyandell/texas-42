//! `o5flip` — Obligation O5, stage 3: the σ0 DECISION FLIP RATE, and the
//! discovery run that pins stage 2's strictness witness.
//!
//! EXPLORATORY tier. Every number here is an ESTIMATE from a declared
//! sampled epoch, never a receipt.
//!
//! WHAT IT MEASURES. At every decision point of the corpus (the frozen
//! `rob/receipts/verify_player.txt` transcript, plus any receipt-grammar
//! file passed with `--extra`), it asks the level-0 modeled mind — the
//! field the live level-1 player models — for its choice under both
//! declared belief epochs at the same information state:
//!
//! - VOID-BLIND (`Level0Field::new`, SCENARIO-PLAYER.md Def 4.3, the
//!   default and the epoch of every pre-O5 receipt): the mind draws its n0
//!   worlds from the no-void sizes-fiber.
//! - VOID-AWARE (`Level0Field::void_aware`, O5 stage 2): the same mind,
//!   drawing from the LAWFUL fiber and keying void-distinct positions
//!   apart.
//!
//! A FLIP is a decision point where the two epochs choose different tiles.
//! The flip rate is reported per trick at each declared n0, alongside the
//! exact dead fraction stage 1 counted at the same point, so a reader can
//! see the two together. Forced points (one legal tile) are excluded: no
//! mind samples there.
//!
//! The wall-clock and π-cache columns are the price of voids in the key:
//! same solves, same worlds count, but a key that can no longer merge
//! void-distinct positions.
//!
//! Usage: `o5flip [--n0 N]... [--extra <receipt-path>]... [--tricks A-B]`

use std::time::Instant;

use walt::kernel::ReceiptDecision;
use walt::rules::receipt::{locate_verify_player, parse_file, Receipt};
use walt::rules::replay::state_before_trick;
use walt::rules::{legal_plays, Seat};
use walt::solver::adaptive::{PublicRecord, RootPosition, SlicePolicy};
use walt::solver::policy::Level0Field;

struct Point {
    source: String,
    hand: usize,
    trick: usize,
    seat: Seat,
    dead_permille: u128,
    lawful: u128,
    sizes: u128,
}

fn main() {
    let mut extras: Vec<std::path::PathBuf> = Vec::new();
    let mut n0s: Vec<usize> = Vec::new();
    let mut lo = 1usize;
    let mut hi = 7usize;
    let mut args = std::env::args().skip(1);
    while let Some(a) = args.next() {
        match a.as_str() {
            "--extra" => extras.push(args.next().expect("--extra takes a path").into()),
            "--n0" => n0s.push(
                args.next()
                    .expect("--n0 takes a count")
                    .parse()
                    .expect("n0"),
            ),
            "--tricks" => {
                let v = args.next().expect("--tricks takes A-B");
                let (a, b) = v.split_once('-').expect("A-B");
                lo = a.parse().expect("A");
                hi = b.parse().expect("B");
            }
            other => panic!("unknown argument {other:?}"),
        }
    }
    if n0s.is_empty() {
        n0s.push(2);
    }

    let mut sources: Vec<(String, Receipt)> = Vec::new();
    let vp = locate_verify_player().expect("rob/receipts/verify_player.txt above the workspace");
    sources.push((
        "verify_player".to_string(),
        parse_file(&vp).expect("the receipt parses"),
    ));
    for p in &extras {
        let name = p.file_stem().expect("a name").to_string_lossy().to_string();
        sources.push((name, parse_file(p).expect("the receipt parses")));
    }

    println!("O5 STAGE 3 — σ0 DECISION FLIP RATE — EXPLORATORY tier, SAMPLED estimates\n");
    println!(
        "epochs compared at the same information state:\n  \
         void-blind  = Level0Field::new(n0)        (Def 4.3, the default)\n  \
         void-aware  = Level0Field::void_aware(n0) (O5 stage 2, lawful fiber)\n\
         seeds: the frozen INNER_SEED derivation only — no wall clock, no global RNG.\n\
         forced points (one legal tile) are excluded: no mind samples there.\n\
         tricks {lo}..={hi}\n"
    );

    for &n0 in &n0s {
        let blind = Level0Field::new(n0);
        let aware = Level0Field::void_aware(n0);
        println!("#### n0 = {n0} ####");
        println!("  blind id {}", blind.id());
        println!("  aware id {}", aware.id());
        let mut rows: Vec<(Point, bool)> = Vec::new();
        let mut wall_blind = 0u128;
        let mut wall_aware = 0u128;
        for (name, r) in &sources {
            for hand in &r.hands {
                for trick_no in lo..=hi {
                    for ply in 0..4 {
                        let (hands, leader) =
                            state_before_trick(hand, trick_no).expect("a trick boundary");
                        let seat = leader.plus(ply);
                        let decision =
                            ReceiptDecision::at(hand, trick_no, seat).expect("a decision point");
                        let own = decision.kernel.viewer_hand();
                        let led = decision.prefix.first().map(|d| hand.decl.led_context(*d));
                        let legal = legal_plays(hand.decl, own, led);
                        if legal.len() < 2 {
                            continue;
                        }
                        // The public record at this ply: the root is the
                        // trick's start, the history is the partial trick.
                        let root =
                            RootPosition::from_receipt_trick(hand, trick_no).expect("a root");
                        let record = PublicRecord {
                            leader,
                            trick_plays: &decision.prefix,
                            banked: root.banked,
                            root: &root,
                            history: &decision.prefix,
                        };
                        let _ = hands;
                        let t0 = Instant::now();
                        let b = blind.choose(hand.decl, own, legal, &record);
                        wall_blind += t0.elapsed().as_micros();
                        let t1 = Instant::now();
                        let a = aware.choose(hand.decl, own, legal, &record);
                        wall_aware += t1.elapsed().as_micros();
                        let sizes = decision.kernel.unconstrained_count();
                        let lawful = decision.kernel.count();
                        rows.push((
                            Point {
                                source: name.clone(),
                                hand: hand.id,
                                trick: trick_no,
                                seat,
                                dead_permille: (sizes - lawful) * 1000 / sizes,
                                lawful,
                                sizes,
                            },
                            b != a,
                        ));
                        if b != a {
                            println!(
                                "  FLIP {name} h{} t{} S{} dead {}‰ | blind {b} aware {a}",
                                hand.id,
                                trick_no,
                                seat.index(),
                                (sizes - lawful) * 1000 / sizes
                            );
                        }
                    }
                }
            }
        }
        println!("\n  per trick: flips / unforced points (flip rate ‰) | median dead‰");
        for t in lo..=hi {
            let sel: Vec<&(Point, bool)> = rows.iter().filter(|(p, _)| p.trick == t).collect();
            if sel.is_empty() {
                println!("    trick {t}: (no unforced points)");
                continue;
            }
            let flips = sel.iter().filter(|(_, f)| *f).count();
            let mut dead: Vec<u128> = sel.iter().map(|(p, _)| p.dead_permille).collect();
            dead.sort_unstable();
            println!(
                "    trick {t}: {flips} / {} ({}‰) | median dead {}‰",
                sel.len(),
                flips * 1000 / sel.len(),
                dead[(dead.len() - 1) / 2]
            );
        }
        let flips = rows.iter().filter(|(_, f)| *f).count();
        println!(
            "  TOTAL: {flips} / {} ({}‰)",
            rows.len(),
            if rows.is_empty() {
                0
            } else {
                flips * 1000 / rows.len()
            }
        );
        println!("  wall (us, whole corpus, contended): blind {wall_blind} aware {wall_aware}\n");
        // Flip rate against dead fraction: does the bias bite where the
        // record refutes the most?
        println!("  flip rate by dead-fraction band:");
        for (lo_b, hi_b) in [
            (0u128, 1u128),
            (1, 250),
            (250, 500),
            (500, 750),
            (750, 1001),
        ] {
            let sel: Vec<&(Point, bool)> = rows
                .iter()
                .filter(|(p, _)| p.dead_permille >= lo_b && p.dead_permille < hi_b)
                .collect();
            if sel.is_empty() {
                continue;
            }
            let f = sel.iter().filter(|(_, x)| *x).count();
            println!(
                "    dead in [{lo_b}, {hi_b}): {f} / {} ({}‰)",
                sel.len(),
                f * 1000 / sel.len()
            );
        }
        println!();
        // The full flip list, for the record's table.
        println!("  every unforced point: source hand trick seat dead‰ lawful sizes flip");
        for (p, f) in &rows {
            println!(
                "    {:<13} {:>2} {:>2} S{} {:>4} {:>10} {:>10} {}",
                p.source,
                p.hand,
                p.trick,
                p.seat.index(),
                p.dead_permille,
                p.lawful,
                p.sizes,
                if *f { "FLIP" } else { "-" }
            );
        }
        println!();
    }
}
