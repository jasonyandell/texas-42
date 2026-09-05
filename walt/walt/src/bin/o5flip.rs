//! `o5flip` — Obligation O5, stage 3: what the no-void simplification
//! COSTS, and what fixing it costs.
//!
//! EXPLORATORY tier. Every decision number here is an ESTIMATE from a
//! declared sampled epoch, never a receipt. Walls are the only approximate
//! quantities and are contended.
//!
//! WHAT IT MEASURES. At every unforced decision point of the corpus (the
//! frozen `rob/receipts/verify_player.txt` transcript, plus any
//! receipt-grammar file passed with `--extra`), it asks the level-0
//! modeled mind — the field the live level-1 player models — for its
//! choice under both declared belief epochs at the same information state:
//!
//! - VOID-BLIND (`Level0Field::new`, SCENARIO-PLAYER.md Def 4.3, the
//!   default and the epoch of every pre-O5 receipt): the mind draws its
//!   n0 worlds from the no-void sizes-fiber, so a fraction of its belief
//!   is worlds the record has already refuted.
//! - VOID-AWARE (`Level0Field::void_aware`, O5 stage 2): the same mind,
//!   drawing from the LAWFUL fiber, with void-distinct positions keyed
//!   apart in the memo and the π cache.
//!
//! THREE COLUMNS.
//!
//! 1. FLIP RATE — the fraction of unforced points where the two epochs
//!    choose different tiles, per trick and per dead-fraction band. Every
//!    row carries the exact dead fraction stage 1 counted at that point,
//!    so the reader sees cause and effect together. Reported at each
//!    declared n0: the defect is a BIAS FLOOR, so the flip rate is not
//!    expected to fall as n0 rises.
//! 2. MEMO PRICE — π lookups, π misses (each a full inner solve), distinct
//!    π keys, and solver nodes, per epoch. Voids in the key stop the cache
//!    merging void-distinct positions; this is what that costs.
//! 3. WALL — per epoch, summed over the corpus. Contended, approximate,
//!    and reported as a ratio in per-mille as well as raw microseconds.
//!
//! Forced points (one legal tile) are excluded throughout: no mind
//! samples there, and including them would dilute every rate reported.
//!
//! Usage: `o5flip [--n0 N]... [--extra <path>]... [--tricks A-B]`

use std::time::Instant;

use walt::kernel::ReceiptDecision;
use walt::rules::receipt::{locate_verify_player, parse_file, Receipt};
use walt::rules::replay::state_before_trick;
use walt::rules::{legal_plays, Seat};
use walt::solver::adaptive::{PublicRecord, RootPosition, SlicePolicy};
use walt::solver::policy::{FieldRun, Level0Field};

/// One unforced decision point, both epochs.
struct Row {
    source: String,
    hand: usize,
    trick: usize,
    seat: Seat,
    dead_permille: u128,
    lawful: u128,
    sizes: u128,
    blind: FieldRun,
    aware: FieldRun,
    wall_blind: u128,
    wall_aware: u128,
}

impl Row {
    fn flipped(&self) -> bool {
        self.blind.choice != self.aware.choice
    }
}

/// Integer per-mille of a/b, floored; 0 when b is 0.
fn permille(a: u128, b: u128) -> u128 {
    if b == 0 {
        0
    } else {
        a * 1000 / b
    }
}

fn totals(rows: &[&Row]) -> String {
    let f = |g: fn(&Row) -> u128| rows.iter().map(|r| g(r)).sum::<u128>();
    let lu_b = f(|r| u128::from(r.blind.pi_lookups));
    let ca_b = f(|r| u128::from(r.blind.pi_calls));
    let ke_b = f(|r| r.blind.pi_keys as u128);
    let no_b = f(|r| u128::from(r.blind.nodes));
    let lu_a = f(|r| u128::from(r.aware.pi_lookups));
    let ca_a = f(|r| u128::from(r.aware.pi_calls));
    let ke_a = f(|r| r.aware.pi_keys as u128);
    let no_a = f(|r| u128::from(r.aware.nodes));
    let wb = f(|r| r.wall_blind);
    let wa = f(|r| r.wall_aware);
    format!(
        "    blind: lookups {lu_b} misses {ca_b} (hit rate {}‰) keys {ke_b} nodes {no_b} wall {wb}us\n\
         \x20   aware: lookups {lu_a} misses {ca_a} (hit rate {}‰) keys {ke_a} nodes {no_a} wall {wa}us\n\
         \x20   aware/blind ‰: lookups {} misses {} keys {} nodes {} wall {}",
        permille(lu_b - ca_b, lu_b),
        permille(lu_a - ca_a, lu_a),
        permille(lu_a, lu_b),
        permille(ca_a, ca_b),
        permille(ke_a, ke_b),
        permille(no_a, no_b),
        permille(wa, wb),
    )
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

    println!("O5 STAGE 3 — THE COST OF THE NO-VOID SIMPLIFICATION — EXPLORATORY tier\n");
    println!(
        "SAMPLED ESTIMATES, never receipts. Two epochs, same information state:\n  \
         void-blind  = Level0Field::new(n0)        (Def 4.3, the default; sizes-fiber)\n  \
         void-aware  = Level0Field::void_aware(n0) (O5 stage 2; lawful fiber)\n\
         randomness: the frozen INNER_SEED derivation only — no wall clock, no global RNG,\n\
         so both epochs are reproducible functions of (seat, hand, record).\n\
         forced points (one legal tile) are excluded: no mind samples there.\n\
         dead‰ is the EXACT stage-1 count at that point, not an estimate.\n\
         walls are contended and approximate; every other number is exact for the run.\n\
         tricks {lo}..={hi}\n"
    );
    for (name, r) in &sources {
        println!("corpus: {name} — {} hands", r.hands.len());
    }
    println!();

    for &n0 in &n0s {
        let blind_field = Level0Field::new(n0);
        let aware_field = Level0Field::void_aware(n0);
        println!("#### n0 = {n0} ####");
        println!("  blind id {}", blind_field.id());
        println!("  aware id {}", aware_field.id());
        let mut rows: Vec<Row> = Vec::new();
        for (name, r) in &sources {
            for hand in &r.hands {
                for trick_no in lo..=hi {
                    for ply in 0..4 {
                        let (_, leader) =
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
                        // The record at this ply: the root is the trick's
                        // start; the partial trick is the post-root history.
                        let root =
                            RootPosition::from_receipt_trick(hand, trick_no).expect("a root");
                        let record = PublicRecord {
                            leader,
                            trick_plays: &decision.prefix,
                            banked: root.banked,
                            root: &root,
                            history: &decision.prefix,
                        };
                        let t0 = Instant::now();
                        let blind = blind_field.run(hand.decl, own, legal, &record);
                        let wall_blind = t0.elapsed().as_micros();
                        let t1 = Instant::now();
                        let aware = aware_field.run(hand.decl, own, legal, &record);
                        let wall_aware = t1.elapsed().as_micros();
                        let sizes = decision.kernel.unconstrained_count();
                        let lawful = decision.kernel.count();
                        let row = Row {
                            source: name.clone(),
                            hand: hand.id,
                            trick: trick_no,
                            seat,
                            dead_permille: permille(sizes - lawful, sizes),
                            lawful,
                            sizes,
                            blind,
                            aware,
                            wall_blind,
                            wall_aware,
                        };
                        if row.flipped() {
                            println!(
                                "  FLIP {name} h{} t{} S{} dead {}‰ | blind {} aware {}",
                                row.hand,
                                row.trick,
                                row.seat.index(),
                                row.dead_permille,
                                row.blind.choice,
                                row.aware.choice,
                            );
                        }
                        rows.push(row);
                    }
                }
            }
        }

        println!("\n  ## FLIP RATE PER TRICK (flips / unforced points) ##");
        for t in lo..=hi {
            let sel: Vec<&Row> = rows.iter().filter(|r| r.trick == t).collect();
            if sel.is_empty() {
                println!("    trick {t}: (no unforced points)");
                continue;
            }
            let flips = sel.iter().filter(|r| r.flipped()).count();
            let mut dead: Vec<u128> = sel.iter().map(|r| r.dead_permille).collect();
            dead.sort_unstable();
            println!(
                "    trick {t}: {flips} / {} ({}‰) | median dead {}‰ | max dead {}‰",
                sel.len(),
                permille(flips as u128, sel.len() as u128),
                dead[(dead.len() - 1) / 2],
                dead[dead.len() - 1],
            );
        }
        let all: Vec<&Row> = rows.iter().collect();
        let flips = rows.iter().filter(|r| r.flipped()).count();
        println!(
            "    TOTAL: {flips} / {} ({}‰)",
            rows.len(),
            permille(flips as u128, rows.len() as u128)
        );

        println!("\n  ## FLIP RATE BY DEAD-FRACTION BAND ##");
        for (a, b) in [
            (0u128, 1u128),
            (1, 250),
            (250, 500),
            (500, 750),
            (750, 1001),
        ] {
            let sel: Vec<&Row> = rows
                .iter()
                .filter(|r| r.dead_permille >= a && r.dead_permille < b)
                .collect();
            if sel.is_empty() {
                continue;
            }
            let f = sel.iter().filter(|r| r.flipped()).count();
            println!(
                "    dead in [{a}, {b}): {f} / {} ({}‰)",
                sel.len(),
                permille(f as u128, sel.len() as u128)
            );
        }

        println!("\n  ## MEMO AND WALL PRICE (whole corpus) ##");
        println!("{}", totals(&all));
        println!("\n  ## MEMO AND WALL PRICE PER TRICK ##");
        for t in lo..=hi {
            let sel: Vec<&Row> = rows.iter().filter(|r| r.trick == t).collect();
            if sel.is_empty() {
                continue;
            }
            println!("    trick {t}:");
            println!("{}", totals(&sel));
        }

        println!("\n  ## EVERY UNFORCED POINT ##");
        println!(
            "    source hand trick seat dead‰ lawful sizes | blind aware flip | \
             pikeys b/a nodes b/a wall b/a (us)"
        );
        for r in &rows {
            println!(
                "    {:<13} {:>2} {:>2} S{} {:>4} {:>10} {:>10} | {} {} {:<4} | \
                 {}/{} {}/{} {}/{}",
                r.source,
                r.hand,
                r.trick,
                r.seat.index(),
                r.dead_permille,
                r.lawful,
                r.sizes,
                r.blind.choice,
                r.aware.choice,
                if r.flipped() { "FLIP" } else { "-" },
                r.blind.pi_keys,
                r.aware.pi_keys,
                r.blind.nodes,
                r.aware.nodes,
                r.wall_blind,
                r.wall_aware,
            );
        }
        println!();
    }
}
