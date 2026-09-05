//! `voidcensus` — Obligation O5, stage 1: the DEAD-SAMPLE CENSUS.
//!
//! EXPLORATORY tier. Exact integer counting only; no solver runs, no
//! sampling, no floats. Cited by nothing above the Ideas tier.
//!
//! THE QUESTION. SCENARIO-PLAYER.md Def 4.3 declares that walt's modeled
//! minds (σ0 = `Level0Field`, and `Solver::pi` at every level) draw their
//! belief worlds from the *no-void sizes-fiber*: a Fisher-Yates shuffle of
//! the unseen tiles into the other seats' hand sizes, ignoring the voids
//! the public record has already proved. The outer sampler
//! (`solver::sample_belief`) is void-correct by shuffle-and-reject. The
//! declared cost of that inner simplification is UNMEASURED (Obligation
//! O5). This binary measures its first coordinate exactly: at every
//! decision point of a corpus of transcribed hands, what fraction of the
//! sizes-fiber is IMPOSSIBLE — worlds the record already refutes.
//!
//! THE TWO COUNTS, both exact and both from the existing kernel
//! authorities (no fiber arithmetic is reimplemented here):
//!
//! - `Kernel::unconstrained_count()` — |sizes-fiber|, the multinomial that
//!   ignores every void. This is exactly σ0's sampling space.
//! - `Kernel::count()` — |Φ(C)|, the lawful-completion fiber, by the §2.1
//!   grouped-multinomial DP (`kernel::fiber::FiberDp`). This is the
//!   support the outer sampler targets and the truth the record permits.
//!
//! DEAD FRACTION = (sizes − lawful) / sizes, reported in per-mille floored
//! toward zero. It is a BIAS FLOOR, not variance: every dead world is
//! impossible in one direction (it hands a void seat a tile the record has
//! proved it cannot hold, and correspondingly drains that tile from the
//! seats that must hold it), and the fraction does not shrink with n0.
//! The n0-world all-dead probability (sizes−lawful)^n0 / sizes^n0 is
//! reported for the live epoch n0 = 2 and for n0 = 8.
//!
//! DOMAIN CAVEAT, stated once and repeated in the record. These are the
//! information states ON THE PLAYED LINE — the outer seat's own decisions.
//! The modeled minds σ0 actually consults inside a solve sit at the same
//! public record but at SAMPLED hands, so their pools and capacities differ
//! from the transcript's. The played-line census is the record-derived
//! first-order measurement, not a census of the inner nodes.
//!
//! Corpus: the frozen `rob/receipts/verify_player.txt` transcript (rob's
//! own determinism freeze — read here as a corpus of lawful play, never as
//! an axiom; TRUST-01), plus any extra receipt-grammar file passed with
//! `--extra <path>` (the Gran G1 anchor is passed this way rather than
//! vendored, so this probe never becomes a second authority for it).
//!
//! Usage: `voidcensus [--extra <receipt-path>]...`

use std::collections::BTreeMap;

use walt::kernel::ReceiptDecision;
use walt::rules::receipt::{locate_verify_player, parse_file, Receipt, ReceiptHand};
use walt::rules::replay::TRICKS_PER_HAND;
use walt::rules::{legal_plays, Decl, Domino, DominoSet};

/// One decision point's exact census row.
struct Row {
    source: String,
    hand: usize,
    trick: usize,
    /// The seat to move.
    seat: usize,
    /// Position in the trick: 0 leads.
    ply: usize,
    /// Legal tiles the seat could play (1 = forced).
    legal: usize,
    /// |sizes-fiber| — σ0's sampling space.
    sizes: u128,
    /// |Φ(C)| — the lawful-completion fiber.
    lawful: u128,
    /// Hidden slots (of 3) carrying at least one deduced void.
    void_seats: usize,
    /// Total deduced void contexts over the three hidden slots.
    void_contexts: usize,
}

impl Row {
    /// Dead fraction in per-mille, floored: (sizes − lawful)·1000 / sizes.
    fn dead_permille(&self) -> u128 {
        debug_assert!(self.lawful <= self.sizes, "the lawful fiber is a subset");
        (self.sizes - self.lawful) * 1000 / self.sizes
    }

    /// Probability that ALL n0 of σ0's drawn worlds are impossible, in
    /// per-mille floored: (sizes − lawful)^n0 · 1000 / sizes^n0. Exact —
    /// the draws are independent shuffles of the same space.
    fn all_dead_permille(&self, n0: u32) -> u128 {
        let dead = self.sizes - self.lawful;
        let mut num: u128 = 1000;
        let mut den: u128 = 1;
        // Keep the ratio bounded: reduce by the gcd each step so the
        // numerator cannot run away on a 21-tile pool.
        for _ in 0..n0 {
            num = num.checked_mul(dead).expect("dead^n0 fits u128");
            den = den.checked_mul(self.sizes).expect("sizes^n0 fits u128");
            let g = gcd(num, den);
            num /= g;
            den /= g;
        }
        num / den
    }
}

fn gcd(a: u128, b: u128) -> u128 {
    let (mut a, mut b) = (a, b);
    while b != 0 {
        let t = a % b;
        a = b;
        b = t;
    }
    a.max(1)
}

/// Every decision point of one hand, in play order: for each trick, each
/// of the four seats in turn. `ReceiptDecision::at` derives the acting
/// seat's kernel — pool, capacities and voids, the last including follow
/// failures INSIDE the current partial trick — from the transcript by
/// replay. Nothing is stored authority.
fn rows_for_hand(source: &str, hand: &ReceiptHand) -> Vec<Row> {
    let mut out = Vec::new();
    for trick_no in 1..=TRICKS_PER_HAND {
        let trick = &hand.tricks[trick_no - 1];
        let leader = trick.plays[0].0;
        for ply in 0..4 {
            let seat = leader.plus(ply);
            let d = ReceiptDecision::at(hand, trick_no, seat).expect("a lawful decision point");
            assert_eq!(d.ply, ply, "the replayed ply matches the trick order");
            let k = &d.kernel;
            let legal = legal_count(hand.decl, k.viewer_hand(), &d.prefix);
            let void_seats = k.hidden().iter().filter(|h| !h.voids.is_empty()).count();
            let void_contexts: usize = k.hidden().iter().map(|h| h.voids.iter().count()).sum();
            out.push(Row {
                source: source.to_string(),
                hand: hand.id,
                trick: trick_no,
                seat: seat.index(),
                ply,
                legal,
                sizes: k.unconstrained_count(),
                lawful: k.count(),
                void_seats,
                void_contexts,
            });
        }
    }
    out
}

/// How many tiles the seat may lawfully play. The rules layer decides
/// follow; this never reimplements suit logic.
fn legal_count(decl: Decl, hand: DominoSet, prefix: &[Domino]) -> usize {
    let led = prefix.first().map(|d| decl.led_context(*d));
    legal_plays(decl, hand, led).len()
}

/// Median by the lower-median convention on a sorted slice (integers only
/// — no float average of the two middles).
fn lower_median(sorted: &[u128]) -> u128 {
    assert!(!sorted.is_empty(), "a median needs a sample");
    sorted[(sorted.len() - 1) / 2]
}

fn summarize(label: &str, rows: &[&Row]) {
    if rows.is_empty() {
        println!("{label}: (no nodes)");
        return;
    }
    let mut dead: Vec<u128> = rows.iter().map(|r| r.dead_permille()).collect();
    dead.sort_unstable();
    let mut d2: Vec<u128> = rows.iter().map(|r| r.all_dead_permille(2)).collect();
    d2.sort_unstable();
    let mut d8: Vec<u128> = rows.iter().map(|r| r.all_dead_permille(8)).collect();
    d8.sort_unstable();
    let with_voids = rows.iter().filter(|r| r.void_seats > 0).count();
    println!(
        "{label:<10} n={:<4} dead‰ min {:<4} med {:<4} max {:<4} | \
         all-dead‰ n0=2 min {:<4} med {:<4} max {:<4} | n0=8 med {:<4} max {:<4} | \
         nodes with a live void {}/{}",
        rows.len(),
        dead[0],
        lower_median(&dead),
        dead[dead.len() - 1],
        d2[0],
        lower_median(&d2),
        d2[d2.len() - 1],
        lower_median(&d8),
        d8[d8.len() - 1],
        with_voids,
        rows.len(),
    );
}

fn load(path: &std::path::Path) -> Receipt {
    parse_file(path).unwrap_or_else(|e| panic!("{} does not parse: {e}", path.display()))
}

fn main() {
    let mut extras: Vec<std::path::PathBuf> = Vec::new();
    let mut args = std::env::args().skip(1);
    while let Some(a) = args.next() {
        match a.as_str() {
            "--extra" => extras.push(
                args.next()
                    .expect("--extra takes a receipt path")
                    .parse()
                    .expect("a path"),
            ),
            other => panic!("unknown argument {other:?}"),
        }
    }

    let mut sources: Vec<(String, Receipt)> = Vec::new();
    let vp = locate_verify_player().expect("rob/receipts/verify_player.txt above the workspace");
    sources.push(("verify_player".to_string(), load(&vp)));
    for p in &extras {
        let name = p
            .file_stem()
            .expect("a file name")
            .to_string_lossy()
            .to_string();
        sources.push((name, load(p)));
    }

    let mut rows: Vec<Row> = Vec::new();
    for (name, r) in &sources {
        for h in &r.hands {
            rows.extend(rows_for_hand(name, h));
        }
    }

    println!("O5 STAGE 1 — DEAD-SAMPLE CENSUS — EXPLORATORY tier, exact integer counts\n");
    println!(
        "what this costs the reader: nothing is sampled here. Every number is an exact\n\
         integer count from the kernel authorities — |sizes-fiber| =\n\
         Kernel::unconstrained_count (σ0's actual sampling space, Def 4.3) and\n\
         |lawful fiber| = Kernel::count (the §2.1 grouped-multinomial DP over Φ(C)).\n\
         DEAD = sizes − lawful: worlds σ0 can draw that the public record has already\n\
         refuted. Per-mille figures are floored toward zero. The all-dead column is\n\
         the exact probability that EVERY one of a mind's n0 draws is impossible.\n"
    );
    println!("corpus:");
    for (name, r) in &sources {
        println!("  {name}: {} hands", r.hands.len());
    }
    println!(
        "decision points: {} ({} per hand: 7 tricks x 4 seats)\n",
        rows.len(),
        4 * TRICKS_PER_HAND
    );
    println!(
        "DOMAIN: these are the played line's own information states. The modeled minds\n\
         σ0 consults inside a solve share this public record but sit at SAMPLED hands,\n\
         so their pools differ. This is the record-derived first-order measurement.\n"
    );

    // ---- per-trick, all nodes and unforced nodes ------------------------
    println!("#### PER TRICK — every decision point ####");
    for t in 1..=TRICKS_PER_HAND {
        let sel: Vec<&Row> = rows.iter().filter(|r| r.trick == t).collect();
        summarize(&format!("trick {t}"), &sel);
    }
    println!(
        "\n#### PER TRICK — UNFORCED points only (legal > 1: where a mind actually samples) ####"
    );
    for t in 1..=TRICKS_PER_HAND {
        let sel: Vec<&Row> = rows
            .iter()
            .filter(|r| r.trick == t && r.legal > 1)
            .collect();
        summarize(&format!("trick {t}"), &sel);
    }

    // ---- per seat -------------------------------------------------------
    println!("\n#### PER SEAT — every decision point ####");
    for s in 0..4 {
        let sel: Vec<&Row> = rows.iter().filter(|r| r.seat == s).collect();
        summarize(&format!("S{s}"), &sel);
    }

    // ---- per ply --------------------------------------------------------
    println!("\n#### PER PLY IN TRICK — every decision point ####");
    for p in 0..4 {
        let sel: Vec<&Row> = rows.iter().filter(|r| r.ply == p).collect();
        summarize(&format!("ply {p}"), &sel);
    }

    // ---- void liveness --------------------------------------------------
    println!("\n#### VOID LIVENESS — how many hidden slots carry a deduced void ####");
    let mut by_vs: BTreeMap<usize, Vec<&Row>> = BTreeMap::new();
    for r in &rows {
        by_vs.entry(r.void_seats).or_default().push(r);
    }
    for (k, sel) in &by_vs {
        summarize(&format!("{k} seat(s)"), sel);
    }
    println!("\ntotal deduced void contexts by trick (sum over the 3 hidden slots, all nodes):");
    for t in 1..=TRICKS_PER_HAND {
        let sel: Vec<&Row> = rows.iter().filter(|r| r.trick == t).collect();
        let total: usize = sel.iter().map(|r| r.void_contexts).sum();
        let live: usize = sel.iter().filter(|r| r.void_seats > 0).count();
        println!(
            "  trick {t}: {total} contexts over {} nodes; {live} nodes have at least one",
            sel.len()
        );
    }

    // ---- the full row dump ---------------------------------------------
    println!("\n#### EVERY DECISION POINT ####");
    println!(
        "source hand trick seat ply legal | sizes-fiber lawful-fiber dead‰ \
         alldead‰(n0=2) alldead‰(n0=8) voidseats voidctx"
    );
    for r in &rows {
        println!(
            "{:<13} {:>2} {:>3} S{} {:>2} {:>3} | {:>12} {:>12} {:>5} {:>6} {:>6} {:>3} {:>3}",
            r.source,
            r.hand,
            r.trick,
            r.seat,
            r.ply,
            r.legal,
            r.sizes,
            r.lawful,
            r.dead_permille(),
            r.all_dead_permille(2),
            r.all_dead_permille(8),
            r.void_seats,
            r.void_contexts,
        );
    }
}
