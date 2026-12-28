//! EXPLORATORY LEVEL-2 SOLVER — sits below every evidentiary tier and is
//! cited by nothing above it (wiki/ideas tier; outputs are ESTIMATES).
//!
//! level1.rs iterated once more: the field seats stop being solipsists and
//! start being LEVEL-1 MINDS. Each field seat, at its own information
//! state, best-responds to a field of level-0 minds over its own small
//! belief sample — i.e. each modeled opponent and partner is exactly the
//! player that beat the eq champion, in miniature. S1 best-responds to
//! that. This is the first level at which S1's model of its partner
//! contains partnership: the modeled partner coordinates back, so plays
//! can carry value THROUGH the partner's reading of them.
//!
//! The field model is now a parameter (Jason's framing): Dice at the
//! bottom, Level(k) above it. A level-k mind's solver has a Level(k-1)
//! field; level 0's has Dice. Stacking further is one line — the piper is
//! the product of the per-level sample sizes.
//!
//! Modeled minds at every level use the no-void size-consistent inner
//! belief (the stated level-0 simplification, carried up unchanged); the
//! outer S1 solve still conditions its worlds on the replayed boundary
//! voids. Level-0 minds are seeded bit-identically with level1.rs, so any
//! divergence from the level-1 answer is the model upgrade, not a reseed.
//!
//! Devices carried unchanged (ruled SOUND for the exact solve;
//! exact-on-the-sample here): decided cutoffs, viewer early exit, pmake
//! key reduction, interned alive sets, alive-set partition at field nodes
//! (Bayes on policy-consistent deals — now against level-1 behavior).
//!
//! PARALLEL: the outer solve fans out on rayon — root candidate leads,
//! field-node bucket recursion, and per-node batches of modeled-mind
//! policy calls. Modeled minds are the leaf tasks and stay serial. Every
//! policy value is a pure function of its full information-state key
//! (PiKey now includes the banked totals — see its doc; the serial probes
//! aliased these) and all sums are exact rationals, so RESULT lines are
//! identical at any thread count; only the stats can drift (two threads
//! may race the same transposed subtree before the memo fills,
//! duplicating work).
//!
//! CARRIER IS A PARAMETER (added for the Gran G1 run, 2026-09-04). The
//! solver never knew anything about receipt hand 8 except through five
//! facts: the declaration, the viewer seat, the viewer's own initial
//! hand, the public prefix, and which team declared at what bid. Those
//! five are now a `Carrier`. `main`'s original argv path builds the
//! FROZEN hand-8 carrier and its RESULT lines are byte-identical to the
//! 2026-08-17 ladder; a second `fixture` subcommand builds a carrier
//! from any `rules::receipt` anchor plus a decision point given as
//! (trick, plies-already-played), with optional `--sub` overrides of the
//! record's own tiles so a counterfactual history can be solved. The
//! boundary may now sit MID-TRICK, which is what a non-leading seat's
//! decision is.
//!
//! FIELD LEVEL IS A PARAMETER TOO. `--field-level 1` (the default) is
//! the level-2 player of the 08-17 ladder: the field seats are level-1
//! minds. `--field-level 0` makes the field seats level-0 minds, which
//! is exactly level1.rs's model — the control run, over the SAME outer
//! world sample from the same seed, so the only thing that moves is the
//! model. It is not level1.rs's *binary*: this one carries the PiKey
//! banked-totals correction that level1.rs still lacks.
//!
//! Arithmetic: integer counts and BigRational values. No floats.
//! Nothing here is quotable above exploratory tier; not a P-A21 statement.

use std::collections::hash_map::DefaultHasher;
use std::collections::HashMap;
use std::hash::{Hash, Hasher};
use std::path::Path;
use std::sync::atomic::{AtomicBool, AtomicU64, Ordering};
use std::sync::{Arc, Mutex};
use std::time::Instant;

use num_bigint::BigInt;
use num_rational::BigRational;
use num_traits::{One, Zero};
use rayon::prelude::*;

use walt::carrier::VIEWER;
use walt::rules::receipt::{self, ReceiptHand};
use walt::rules::replay::deal as receipt_deal;
use walt::rules::rules::{legal_plays, Trick};
use walt::rules::{Context, Decl, Domino, DominoSet, Pip, Seat, Team};

/// All 28 tiles.
const FULL_MASK: u32 = 0x0FFF_FFFF;

/// Refuse to materialize a support larger than this (worlds, upper bound).
const SUPPORT_CAP: u128 = 30_000_000;

/// Frozen outer-deal seed (same stream discipline as level1.rs).
const OUTER_SEED: u64 = 0x8CB9_2BA7_2F3D_8DD7;

/// Frozen seed for inner-mind sampling. Level-0 minds mix exactly as in
/// level1.rs; level-k minds (k >= 1) add a level tag to the mix.
const INNER_SEED: u64 = 0x243F_6A88_85A3_08D3;

struct SplitMix64(u64);

impl SplitMix64 {
    fn next_u64(&mut self) -> u64 {
        self.0 = self.0.wrapping_add(0x9E37_79B9_7F4A_7C15);
        let mut z = self.0;
        z = (z ^ (z >> 30)).wrapping_mul(0xBF58_476D_1CE4_E5B9);
        z = (z ^ (z >> 27)).wrapping_mul(0x94D0_49BB_1331_11EB);
        z ^ (z >> 31)
    }

    fn below(&mut self, n: u64) -> u64 {
        let zone = u64::MAX - (u64::MAX % n);
        loop {
            let v = self.next_u64();
            if v < zone {
                return v % n;
            }
        }
    }
}

fn mix(h: u64) -> u64 {
    let mut z = h.wrapping_add(0x9E37_79B9_7F4A_7C15);
    z = (z ^ (z >> 30)).wrapping_mul(0xBF58_476D_1CE4_E5B9);
    z = (z ^ (z >> 27)).wrapping_mul(0x94D0_49BB_1331_11EB);
    z ^ (z >> 31)
}

fn d(hi: u8, lo: u8) -> Domino {
    Domino::new(Pip::new(hi).expect("hi pip"), Pip::new(lo).expect("lo pip"))
}

/// Trump fives: the FROZEN carrier's declaration (receipt hand 8, "called P5").
fn decl() -> Decl {
    Decl::PipTrump(Pip::new(5).expect("pip 5 exists"))
}

/// Everything the solver needs to know about WHICH hand, WHICH chair and
/// WHICH decision it is solving. The frozen hand-8 ladder is one value of
/// this type; a Gran anchor plus a decision point is another. Nothing
/// below this struct knows a hand number.
struct Carrier {
    dcl: Decl,
    /// The seat whose best response we are computing.
    viewer: Seat,
    /// Which team declared, and the points it must bank to make.
    declaring: Team,
    bid: u8,
    /// The viewer's tiles AS DEALT (a seat always sees its own hand).
    viewer_initial: u32,
    /// Seat that led trick 1.
    first_leader: u8,
    /// Complete public tricks before the boundary trick, in play order
    /// from each trick's own leader.
    prefix: Vec<[Domino; 4]>,
    /// Plays already made in the BOUNDARY trick, in play order from its
    /// leader. Empty when the boundary sits at a trick start.
    partial: Vec<Domino>,
    /// A one-line description of the carrier, echoed in the banner.
    label: String,
}

/// The frozen 2026-08-17 ladder carrier: receipt hand 8, trump fives,
/// P30 by T1, S1 the viewer, boundary at the start of trick `t`.
fn frozen_hand8_carrier(t: usize) -> Carrier {
    assert!((1..=4).contains(&t), "the frozen ladder walks t in 1..=4");
    Carrier {
        dcl: decl(),
        viewer: VIEWER,
        declaring: Team::T1,
        bid: 30,
        viewer_initial: s1_initial_mask(),
        first_leader: VIEWER.index() as u8,
        prefix: prefix_tricks().into_iter().take(t - 1).collect(),
        partial: Vec::new(),
        label: String::from("receipt hand 8, trump fives, P30 by T1, viewer S1"),
    }
}

fn bit(dm: Domino) -> u32 {
    1u32 << dm.index()
}

fn mask_of(set: DominoSet) -> u32 {
    let mut m = 0u32;
    for dm in set.iter() {
        m |= bit(dm);
    }
    m
}

fn set_of(mask: u32) -> DominoSet {
    let mut s = DominoSet::default();
    let mut m = mask;
    while m != 0 {
        let i = m.trailing_zeros() as usize;
        s.insert(Domino::from_index(i).expect("index < 28"));
        m &= m - 1;
    }
    s
}

fn binom(n: u128, k: u128) -> u128 {
    if k > n {
        return 0;
    }
    let mut acc: u128 = 1;
    for i in 0..k {
        acc = acc * (n - i) / (i + 1);
    }
    acc
}

/// The three public prefix tricks of receipt hand 8, plays in seat order from
/// each trick's leader (S1 leads trick 1 as bidder; later leaders replayed).
fn prefix_tricks() -> [[Domino; 4]; 3] {
    [
        [d(5, 2), d(6, 3), d(5, 1), d(6, 5)],
        [d(4, 2), d(5, 4), d(4, 4), d(3, 2)],
        [d(1, 1), d(2, 2), d(1, 0), d(6, 1)],
    ]
}

/// S1's full initial hand: prefix plays 52/54/11 plus the frozen trick-4 hand.
fn s1_initial_mask() -> u32 {
    [
        d(5, 2),
        d(5, 4),
        d(1, 1),
        d(2, 1),
        d(3, 1),
        d(3, 3),
        d(5, 5),
    ]
    .into_iter()
    .map(bit)
    .fold(0, |a, b| a | b)
}

/// Public state of the carrier's hand at the decision point: trick `t`,
/// after `plays` have been made in it.
struct Boundary {
    t: usize,
    viewer: Seat,
    leader: u8,
    /// Tile indices already played in the boundary trick.
    plays: Vec<u8>,
    played: u32,
    banked_t1: u8,
    banked_t0: u8,
    viewer_initial: u32,
    pool: u32,
    /// Every seat's hand size at the START of the boundary trick (8 - t).
    hand_size: usize,
    /// Every seat's hand size at the boundary ROOT, after `plays`.
    sizes: [usize; 4],
    voids: [u32; 4],
}

impl Boundary {
    /// The three non-viewer seats in play order after the viewer. This
    /// rotation is the enumeration and shuffle order and is what keeps
    /// the frozen viewer-S1 carrier's world sample byte-identical.
    fn others(&self) -> [usize; 3] {
        let v = self.viewer.index();
        [(v + 1) % 4, (v + 2) % 4, (v + 3) % 4]
    }
}

fn build_boundary(c: &Carrier) -> Boundary {
    let dcl = c.dcl;
    let t = c.prefix.len() + 1;
    assert!((1..=7).contains(&t), "a boundary trick");
    assert!(
        c.partial.len() < 4,
        "a boundary is a DECISION point, never a completed trick"
    );
    let viewer_initial = c.viewer_initial;
    let mut played = 0u32;
    let mut banked_t1 = 0u8;
    let mut banked_t0 = 0u8;
    let mut leader = c.first_leader;
    let mut voids = [0u32; 4];
    for trick_doms in c.prefix.iter() {
        let lead_seat = Seat::from_index(usize::from(leader)).expect("leader");
        let trick = Trick::new(lead_seat, *trick_doms).expect("distinct prefix tiles");
        let ctx = trick.led(dcl);
        let ctx_mask = mask_of(dcl.effective_incidence(ctx));
        for (k, (seat, tile)) in trick.plays().into_iter().enumerate() {
            assert_eq!(bit(tile) & voids[seat.index()], 0, "void-consistent prefix");
            if k > 0 && !dcl.follows(tile, ctx) {
                voids[seat.index()] |= ctx_mask;
            }
            played |= bit(tile);
        }
        let winner = trick.winner(dcl);
        let value = trick.points() as u8;
        if winner.team() == Team::T1 {
            banked_t1 += value;
        } else {
            banked_t0 += value;
        }
        leader = winner.index() as u8;
    }
    let hand_size = 8 - t;
    let mut sizes = [hand_size; 4];
    let mut plays: Vec<u8> = Vec::with_capacity(c.partial.len());
    let mut led_ctx: Option<Context> = None;
    for (k, &tile) in c.partial.iter().enumerate() {
        let seat = (usize::from(leader) + k) % 4;
        assert_eq!(bit(tile) & played, 0, "a partial play is an unplayed tile");
        assert_eq!(bit(tile) & voids[seat], 0, "void-consistent partial trick");
        match led_ctx {
            None => led_ctx = Some(dcl.led_context(tile)),
            Some(ctx) => {
                if !dcl.follows(tile, ctx) {
                    voids[seat] |= mask_of(dcl.effective_incidence(ctx));
                }
            }
        }
        played |= bit(tile);
        plays.push(tile.index() as u8);
        sizes[seat] -= 1;
    }
    let pool = FULL_MASK & !played & !viewer_initial;
    let viewer = c.viewer;
    let others = [
        (viewer.index() + 1) % 4,
        (viewer.index() + 2) % 4,
        (viewer.index() + 3) % 4,
    ];
    assert_eq!(
        pool.count_ones() as usize,
        others.iter().map(|&s| sizes[s]).sum::<usize>(),
        "pool tiles fit the three hidden hands"
    );
    assert_eq!(
        (viewer_initial & !played).count_ones() as usize,
        sizes[viewer.index()],
        "the viewer's remaining hand matches its derived size"
    );
    Boundary {
        t,
        viewer,
        leader,
        plays,
        played,
        banked_t1,
        banked_t0,
        viewer_initial,
        pool,
        hand_size,
        sizes,
        voids,
    }
}

fn mask_bits(mask: u32) -> Vec<u8> {
    let mut v = Vec::with_capacity(mask.count_ones() as usize);
    let mut m = mask;
    while m != 0 {
        v.push(m.trailing_zeros() as u8);
        m &= m - 1;
    }
    v
}

fn combos(items: &[u8], k: usize, f: &mut impl FnMut(u32)) {
    fn rec(items: &[u8], k: usize, start: usize, acc: u32, f: &mut impl FnMut(u32)) {
        if k == 0 {
            f(acc);
            return;
        }
        let mut i = start;
        while i + k <= items.len() {
            rec(items, k - 1, i + 1, acc | (1u32 << items[i]), f);
            i += 1;
        }
    }
    rec(items, k, 0, 0, f);
}

/// Enumerates the void-consistent support at the boundary, or returns the raw
/// assignment count if it exceeds the materialization cap.
fn enumerate_support(b: &Boundary) -> Result<Vec<[u32; 4]>, u128> {
    let n = u128::from(b.pool.count_ones());
    let [oa, ob, oc] = b.others();
    let (sa, sb) = (b.sizes[oa] as u128, b.sizes[ob] as u128);
    let raw = binom(n, sa) * binom(n - sa, sb);
    if raw > SUPPORT_CAP {
        return Err(raw);
    }
    let viewer_now = b.viewer_initial & !b.played;
    let a_allowed = mask_bits(b.pool & !b.voids[oa]);
    let mut out: Vec<[u32; 4]> = Vec::new();
    combos(&a_allowed, b.sizes[oa], &mut |a_mask| {
        let rem = b.pool & !a_mask;
        let b_allowed = mask_bits(rem & !b.voids[ob]);
        combos(&b_allowed, b.sizes[ob], &mut |b_mask| {
            let c_mask = rem & !b_mask;
            if c_mask & b.voids[oc] == 0 {
                let mut w = [0u32; 4];
                w[b.viewer.index()] = viewer_now;
                w[oa] = a_mask;
                w[ob] = b_mask;
                w[oc] = c_mask;
                out.push(w);
            }
        });
    });
    Ok(out)
}

/// One void-consistent deal drawn uniformly by shuffle-and-reject.
fn draw_world(b: &Boundary, tiles: &mut [u8], rng: &mut SplitMix64) -> [u32; 4] {
    let viewer_now = b.viewer_initial & !b.played;
    let others = b.others();
    let mask_slice = |sl: &[u8]| sl.iter().fold(0u32, |a, &x| a | (1u32 << x));
    loop {
        for i in (1..tiles.len()).rev() {
            let j = rng.below((i + 1) as u64) as usize;
            tiles.swap(i, j);
        }
        let mut w = [0u32; 4];
        w[b.viewer.index()] = viewer_now;
        let mut off = 0;
        let mut bad = false;
        for &seat in others.iter() {
            let m = mask_slice(&tiles[off..off + b.sizes[seat]]);
            off += b.sizes[seat];
            if m & b.voids[seat] != 0 {
                bad = true;
            }
            w[seat] = m;
        }
        if bad {
            continue;
        }
        return w;
    }
}

type Alive = Arc<Vec<u32>>;

#[derive(Clone, PartialEq, Eq, Hash)]
struct Key {
    played: u32,
    leader: u8,
    plays: Vec<u8>,
    banked_t1: u8,
    banked_t0: u8,
    alive: u32,
}

fn record_hash(key: &Key) -> u64 {
    let mut h = mix(u64::from(key.played));
    h = mix(h ^ (u64::from(key.leader) << 32));
    for &p in &key.plays {
        h = mix(h ^ (0x100 | u64::from(p)));
    }
    h
}

fn nth_set_bit(mask: u32, n: u32) -> u32 {
    let mut m = mask;
    for _ in 0..n {
        m &= m - 1;
    }
    m.trailing_zeros()
}

/// How the field seats behave inside a solver: dice at the bottom, a
/// level-k policy above it. THE FIELD MODEL IS A PARAMETER.
#[derive(Clone, Copy)]
enum Field {
    Dice,
    Level(usize),
}

/// Cache key for a modeled mind's decision: its entire information state.
/// The banked totals are part of that state (the pmake objective conditions
/// on them) and are NOT derivable from the reduced record — omitting them
/// (as the serial probes did) aliased policies across banked contexts,
/// first-come-wins. Including them makes every cache entry a pure function
/// of its key, which is also what makes the parallel solve deterministic.
#[derive(Clone, PartialEq, Eq, Hash)]
struct PiKey {
    seat: u8,
    hand: u32,
    played: u32,
    leader: u8,
    plays: Vec<u8>,
    banked_t1: u8,
    banked_t0: u8,
}

/// Shard count for the concurrent policy cache (power of two).
const PI_SHARDS: usize = 64;

type PiShard = Mutex<HashMap<(u8, PiKey), u8>>;

/// State shared by every solver in the recursion: the global budget, the
/// cross-level policy cache, and the per-level inner sample sizes.
struct Shared {
    dcl: Decl,
    /// The team that declared, and its bid. `pmake` is P(this team banks
    /// at least `bid`); the two decided cutoffs are its make and its set.
    declaring: Team,
    bid: u8,
    /// n_inner[k] = belief sample size of a modeled level-k mind.
    n_inner: Vec<usize>,
    boundary_played: u32,
    boundary_hand_size: usize,
    /// Plays already made in the boundary trick at the root (0..=3).
    boundary_plays_len: usize,
    deadline: Instant,
    pi_cache: Vec<PiShard>,
    pi_calls: AtomicU64,
    nodes: AtomicU64,
    dead: AtomicBool,
}

impl Shared {
    fn pi_shard(&self, k: u8, pk: &PiKey) -> &PiShard {
        let mut h = DefaultHasher::new();
        (k, pk).hash(&mut h);
        &self.pi_cache[(h.finish() as usize) & (PI_SHARDS - 1)]
    }

    /// (banked by the declaring team, banked by its opponents).
    fn split(&self, key: &Key) -> (u8, u8) {
        if self.declaring == Team::T1 {
            (key.banked_t1, key.banked_t0)
        } else {
            (key.banked_t0, key.banked_t1)
        }
    }

    fn pi_cache_len(&self) -> usize {
        self.pi_cache
            .iter()
            .map(|s| s.lock().expect("pi shard poisoned").len())
            .sum()
    }
}

/// Interned alive sets: id 0 is always the full sample.
struct Intern {
    list: Vec<Alive>,
    map: HashMap<Alive, u32>,
}

struct Solver {
    sh: Arc<Shared>,
    viewer: Seat,
    viewer_hand0: u32,
    maximize: bool,
    /// Fan subtrees and policy batches out on rayon. Outer solver only;
    /// modeled minds are the leaf tasks and stay serial.
    parallel: bool,
    worlds: Vec<[u32; 4]>,
    /// Per-scenario dice seeds (Dice field only; empty otherwise).
    seeds: Vec<u64>,
    field: Field,
    intern: Mutex<Intern>,
    memo: Mutex<HashMap<Key, BigRational>>,
    /// Nodes visited by this solver; flushed to the global count in 64k
    /// chunks (and finally by `flush_nodes`) to keep 18 cores off one
    /// cache line.
    local_nodes: AtomicU64,
}

impl Solver {
    fn new(
        sh: Arc<Shared>,
        viewer: Seat,
        viewer_hand0: u32,
        maximize: bool,
        worlds: Vec<[u32; 4]>,
        seeds: Vec<u64>,
        field: Field,
    ) -> Self {
        let all: Alive = Arc::new((0..worlds.len() as u32).collect());
        let mut map = HashMap::new();
        map.insert(Arc::clone(&all), 0u32);
        Solver {
            sh,
            viewer,
            viewer_hand0,
            maximize,
            parallel: false,
            worlds,
            seeds,
            field,
            intern: Mutex::new(Intern {
                list: vec![all],
                map,
            }),
            memo: Mutex::new(HashMap::new()),
            local_nodes: AtomicU64::new(0),
        }
    }

    fn parallel(mut self) -> Self {
        self.parallel = true;
        self
    }

    fn intern(&self, v: Vec<u32>) -> u32 {
        let rc: Alive = Arc::new(v);
        let mut st = self.intern.lock().expect("intern poisoned");
        if let Some(&id) = st.map.get(&rc) {
            return id;
        }
        let id = st.list.len() as u32;
        st.list.push(Arc::clone(&rc));
        st.map.insert(rc, id);
        id
    }

    fn alive_of(&self, id: u32) -> Alive {
        Arc::clone(&self.intern.lock().expect("intern poisoned").list[id as usize])
    }

    /// Count one node; check budget on 64k-node boundaries of this solver's
    /// local count. Returns false when the global budget is dead.
    fn bump_node(&self) -> bool {
        if self.sh.dead.load(Ordering::Relaxed) {
            return false;
        }
        let n = self.local_nodes.fetch_add(1, Ordering::Relaxed) + 1;
        if n & 0xFFFF == 0 {
            if Instant::now() >= self.sh.deadline {
                self.sh.dead.store(true, Ordering::Relaxed);
                return false;
            }
            let before = self.sh.nodes.fetch_add(0x1_0000, Ordering::Relaxed);
            let after = before + 0x1_0000;
            if before / 50_000_000 != after / 50_000_000 {
                eprintln!(
                    "progress: nodes={} pi-calls={} pi-cache={}",
                    after,
                    self.sh.pi_calls.load(Ordering::Relaxed),
                    self.sh.pi_cache_len()
                );
            }
        }
        true
    }

    /// Flush the sub-64k remainder of this solver's node count into the
    /// global total. Call exactly once, after this solver's last solve.
    fn flush_nodes(&self) {
        self.sh.nodes.fetch_add(
            self.local_nodes.load(Ordering::Relaxed) & 0xFFFF,
            Ordering::Relaxed,
        );
    }

    fn child_after_play(&self, key: &Key, tile: Domino, alive: u32) -> Key {
        let mut plays = key.plays.clone();
        plays.push(tile.index() as u8);
        let played = key.played | bit(tile);
        if plays.len() == 4 {
            let doms = [
                Domino::from_index(usize::from(plays[0])).expect("p0"),
                Domino::from_index(usize::from(plays[1])).expect("p1"),
                Domino::from_index(usize::from(plays[2])).expect("p2"),
                Domino::from_index(usize::from(plays[3])).expect("p3"),
            ];
            let leader = Seat::from_index(usize::from(key.leader)).expect("leader");
            let trick = Trick::new(leader, doms).expect("distinct tiles in trick");
            let winner = trick.winner(self.sh.dcl);
            let value = trick.points() as u8;
            let t1_won = winner.team() == Team::T1;
            Key {
                played,
                leader: winner.index() as u8,
                plays: Vec::new(),
                banked_t1: key.banked_t1 + if t1_won { value } else { 0 },
                banked_t0: key.banked_t0 + if t1_won { 0 } else { value },
                alive,
            }
        } else {
            Key {
                played,
                leader: key.leader,
                plays,
                banked_t1: key.banked_t1,
                banked_t0: key.banked_t0,
                alive,
            }
        }
    }

    fn solve(&self, key: &Key) -> Option<BigRational> {
        if !self.bump_node() {
            return None;
        }
        let (decl_banked, opp_banked) = self.sh.split(key);
        if decl_banked >= self.sh.bid {
            return Some(BigRational::one());
        }
        if opp_banked > 42 - self.sh.bid {
            return Some(BigRational::zero());
        }
        if let Some(v) = self.memo.lock().expect("memo poisoned").get(key) {
            return Some(v.clone());
        }
        assert_ne!(key.played, FULL_MASK, "terminal states are always decided");
        let seat =
            Seat::from_index((usize::from(key.leader) + key.plays.len()) % 4).expect("seat index");
        let led: Option<Context> = key.plays.first().map(|&i| {
            self.sh
                .dcl
                .led_context(Domino::from_index(usize::from(i)).expect("led index"))
        });
        let val = if seat == self.viewer {
            self.solve_viewer(key, led)?
        } else {
            match self.field {
                Field::Dice => self.solve_field_dice(key, seat, led)?,
                Field::Level(k) => self.solve_field_policy(key, seat, led, k)?,
            }
        };
        self.memo
            .lock()
            .expect("memo poisoned")
            .insert(key.clone(), val.clone());
        Some(val)
    }

    fn solve_viewer(&self, key: &Key, led: Option<Context>) -> Option<BigRational> {
        let hand = self.viewer_hand0 & !key.played;
        let legal = legal_plays(self.sh.dcl, set_of(hand), led);
        let mut best: Option<BigRational> = None;
        for tile in legal.iter() {
            let child = self.child_after_play(key, tile, key.alive);
            let v = self.solve(&child)?;
            let better = best
                .as_ref()
                .is_none_or(|b| if self.maximize { v > *b } else { v < *b });
            if better {
                let decided = if self.maximize {
                    v.is_one()
                } else {
                    v.is_zero()
                };
                best = Some(v);
                if decided {
                    break;
                }
            }
        }
        Some(best.expect("viewer always has a legal play"))
    }

    fn solve_field_dice(&self, key: &Key, seat: Seat, led: Option<Context>) -> Option<BigRational> {
        let alive = self.alive_of(key.alive);
        let rh = record_hash(key);
        let mut buckets: Vec<Vec<u32>> = vec![Vec::new(); 28];
        for &sid in alive.iter() {
            let hand = self.worlds[sid as usize][seat.index()] & !key.played;
            let lm = mask_of(legal_plays(self.sh.dcl, set_of(hand), led));
            debug_assert!(lm != 0);
            let idx =
                SplitMix64(self.seeds[sid as usize] ^ rh).below(u64::from(lm.count_ones())) as u32;
            buckets[nth_set_bit(lm, idx) as usize].push(sid);
        }
        self.combine_buckets(key, alive.len(), buckets)
    }

    fn solve_field_policy(
        &self,
        key: &Key,
        seat: Seat,
        led: Option<Context>,
        k: usize,
    ) -> Option<BigRational> {
        let alive = self.alive_of(key.alive);
        // Per-world hands and legal masks; the distinct undecided hands are
        // the modeled minds this node needs.
        let mut per_sid: Vec<(u32, u32)> = Vec::with_capacity(alive.len());
        let mut distinct: HashMap<u32, u32> = HashMap::new();
        for &sid in alive.iter() {
            let hand = self.worlds[sid as usize][seat.index()] & !key.played;
            let lm = mask_of(legal_plays(self.sh.dcl, set_of(hand), led));
            debug_assert!(lm != 0);
            if lm.count_ones() > 1 {
                distinct.entry(hand).or_insert(lm);
            }
            per_sid.push((hand, lm));
        }
        if self.parallel && distinct.len() > 1 {
            // Warm the shared policy cache for this node's minds in
            // parallel; values are key-deterministic, so fill order is
            // irrelevant.
            let reqs: Vec<(u32, u32)> = distinct.iter().map(|(&h, &lm)| (h, lm)).collect();
            let alive_count = reqs
                .par_iter()
                .filter(|&&(hand, lm)| self.pi(k, key, seat, hand, lm).is_some())
                .count();
            if alive_count != reqs.len() {
                return None;
            }
        }
        let mut buckets: Vec<Vec<u32>> = vec![Vec::new(); 28];
        for (i, &sid) in alive.iter().enumerate() {
            let (hand, lm) = per_sid[i];
            let tile = if lm.count_ones() == 1 {
                lm.trailing_zeros() as u8
            } else {
                self.pi(k, key, seat, hand, lm)?
            };
            buckets[usize::from(tile)].push(sid);
        }
        self.combine_buckets(key, alive.len(), buckets)
    }

    fn combine_buckets(
        &self,
        key: &Key,
        alive_len: usize,
        buckets: Vec<Vec<u32>>,
    ) -> Option<BigRational> {
        let denom = BigInt::from(alive_len);
        let mut children: Vec<(BigInt, Key)> = Vec::new();
        let mut redistributed: usize = 0;
        for (tile, bucket) in buckets.into_iter().enumerate() {
            if bucket.is_empty() {
                continue;
            }
            redistributed += bucket.len();
            let reach = BigInt::from(bucket.len());
            let child_alive = self.intern(bucket);
            children.push((
                reach,
                self.child_after_play(
                    key,
                    Domino::from_index(tile).expect("tile < 28"),
                    child_alive,
                ),
            ));
        }
        assert_eq!(redistributed, alive_len, "field partition conservation");
        let vals: Vec<Option<BigRational>> = if self.parallel && children.len() > 1 {
            children
                .par_iter()
                .map(|(_, child)| self.solve(child))
                .collect()
        } else {
            children
                .iter()
                .map(|(_, child)| self.solve(child))
                .collect()
        };
        let mut total = BigRational::zero();
        for ((reach, _), v) in children.iter().zip(vals) {
            let v = v?;
            if !v.is_zero() {
                total += v * BigRational::new(reach.clone(), denom.clone());
            }
        }
        Some(total)
    }

    fn hand_sizes_at(&self, key: &Key) -> [usize; 4] {
        let played_since = (key.played.count_ones() - self.sh.boundary_played.count_ones())
            as usize
            + self.sh.boundary_plays_len
            - key.plays.len();
        assert_eq!(played_since % 4, 0, "completed tricks are whole");
        let completed = played_since / 4;
        let mut sizes = [self.sh.boundary_hand_size - completed; 4];
        for i in 0..key.plays.len() {
            sizes[(usize::from(key.leader) + i) % 4] -= 1;
        }
        sizes
    }

    /// The level-k policy at a modeled seat's information state: a level-k
    /// mind samples n_inner[k] no-void size-consistent deals from its own
    /// chair and best-responds to a Level(k-1) field (Dice below level 0).
    /// Level-0 seeding is bit-identical with level1.rs.
    fn pi(&self, k: usize, key: &Key, seat: Seat, hand: u32, legal_mask: u32) -> Option<u8> {
        let pk = PiKey {
            seat: seat.index() as u8,
            hand,
            played: key.played,
            leader: key.leader,
            plays: key.plays.clone(),
            banked_t1: key.banked_t1,
            banked_t0: key.banked_t0,
        };
        let kb = k as u8;
        if let Some(&t) = self
            .sh
            .pi_shard(kb, &pk)
            .lock()
            .expect("pi shard poisoned")
            .get(&(kb, pk.clone()))
        {
            return Some(t);
        }
        self.sh.pi_calls.fetch_add(1, Ordering::Relaxed);
        let n_k = self.sh.n_inner[k];
        let sizes = self.hand_sizes_at(key);
        let unseen = FULL_MASK & !key.played & !hand;
        let others: Vec<usize> = (0..4).filter(|&s| s != seat.index()).collect();
        let need: usize = others.iter().map(|&s| sizes[s]).sum();
        assert_eq!(unseen.count_ones() as usize, need, "unseen tiles fit sizes");
        let level_tag = if k == 0 { 0 } else { mix(0x4C32 ^ k as u64) };
        let mut rng = SplitMix64(
            INNER_SEED
                ^ level_tag
                ^ mix(seat.index() as u64)
                ^ mix(u64::from(hand))
                ^ record_hash(key),
        );
        let mut tiles = mask_bits(unseen);
        let mask_slice = |sl: &[u8]| sl.iter().fold(0u32, |a, &x| a | (1u32 << x));
        let mut inner_worlds: Vec<[u32; 4]> = Vec::with_capacity(n_k);
        for _ in 0..n_k {
            for i in (1..tiles.len()).rev() {
                let j = rng.below((i + 1) as u64) as usize;
                tiles.swap(i, j);
            }
            let mut w = [0u32; 4];
            w[seat.index()] = hand;
            let mut off = 0;
            for &s in &others {
                w[s] = mask_slice(&tiles[off..off + sizes[s]]);
                off += sizes[s];
            }
            inner_worlds.push(w);
        }
        let (inner_field, inner_seeds) = if k == 0 {
            let seeds: Vec<u64> = (0..n_k).map(|_| rng.next_u64()).collect();
            (Field::Dice, seeds)
        } else {
            (Field::Level(k - 1), Vec::new())
        };
        let maximize = seat.team() == self.sh.declaring;
        let inner = Solver::new(
            Arc::clone(&self.sh),
            seat,
            hand,
            maximize,
            inner_worlds,
            inner_seeds,
            inner_field,
        );
        let root = Key {
            played: key.played,
            leader: key.leader,
            plays: key.plays.clone(),
            banked_t1: key.banked_t1,
            banked_t0: key.banked_t0,
            alive: 0,
        };
        let mut best: Option<(BigRational, u8)> = None;
        let mut lm = legal_mask;
        let mut died = false;
        while lm != 0 {
            let tile_idx = lm.trailing_zeros() as u8;
            lm &= lm - 1;
            let tile = Domino::from_index(usize::from(tile_idx)).expect("tile < 28");
            let child = inner.child_after_play(&root, tile, 0);
            match inner.solve(&child) {
                Some(v) => {
                    let better = best
                        .as_ref()
                        .is_none_or(|(b, _)| if maximize { v > *b } else { v < *b });
                    if better {
                        best = Some((v, tile_idx));
                    }
                }
                None => {
                    died = true;
                    break;
                }
            }
        }
        inner.flush_nodes();
        if died {
            return None;
        }
        let (_, choice) = best.expect("legal play exists");
        self.sh
            .pi_shard(kb, &pk)
            .lock()
            .expect("pi shard poisoned")
            .insert((kb, pk), choice);
        Some(choice)
    }
}

fn show(v: &BigRational) -> String {
    let bp = (v * BigRational::from_integer(BigInt::from(10_000)))
        .to_integer()
        .to_string();
    let bp: u32 = bp.parse().unwrap_or(0);
    format!(
        "{}/{} (~{}.{:02}%)",
        v.numer(),
        v.denom(),
        bp / 100,
        bp % 100
    )
}

/// Floor of the value in parts per thousand. Exact integer arithmetic on
/// the rational; no floats.
fn permille(v: &BigRational) -> String {
    (v * BigRational::from_integer(BigInt::from(1000)))
        .to_integer()
        .to_string()
}

fn tile_name(dm: Domino) -> String {
    format!("{}{}", dm.hi().value(), dm.lo().value())
}

#[allow(clippy::too_many_arguments)]
fn run_boundary(
    c: &Carrier,
    budget_secs: u64,
    n_outer: usize,
    n1: usize,
    n0: usize,
    field_level: usize,
    fixture: bool,
) {
    let dcl = c.dcl;
    let b = build_boundary(c);
    let t = b.t;
    let level = field_level + 1;
    if b.plays.is_empty() {
        println!(
            "== boundary t={t}: LEVEL-{level} solve from the start of trick {t}, n_outer={n_outer}, n1={n1}, n0={n0}"
        );
    } else {
        let so_far: Vec<String> = b
            .plays
            .iter()
            .map(|&i| tile_name(Domino::from_index(usize::from(i)).expect("play index")))
            .collect();
        println!(
            "== boundary t={t} ply {}: LEVEL-{level} solve at S{}'s decision inside trick {t} (already played: {}), n_outer={n_outer}, n1={n1}, n0={n0}",
            b.plays.len(),
            c.viewer.index(),
            so_far.join(" ")
        );
    }
    let start = Instant::now();
    let mut rng = SplitMix64(OUTER_SEED ^ t as u64);
    let mut exact_support = false;
    let outer_worlds: Vec<[u32; 4]> = match enumerate_support(&b) {
        Ok(support) => {
            if n_outer >= support.len() {
                exact_support = true;
                println!(
                    "  support: {} void-consistent deals — running ALL of them (deterministic level-{field_level} field: no dice axis)",
                    support.len()
                );
                support
            } else {
                println!(
                    "  support: {} void-consistent deals; drawing {} with replacement",
                    support.len(),
                    n_outer
                );
                (0..n_outer)
                    .map(|_| support[rng.below(support.len() as u64) as usize])
                    .collect()
            }
        }
        Err(raw) => {
            println!(
                "  support: {raw} raw assignments (over the {SUPPORT_CAP}-world cap); drawing {n_outer} deals directly"
            );
            let mut tiles = mask_bits(b.pool);
            (0..n_outer)
                .map(|_| draw_world(&b, &mut tiles, &mut rng))
                .collect()
        }
    };
    if exact_support {
        println!(
            "  level-{level} values are EXACT over the support GIVEN the level-{field_level} field policy; approximations live inside the modeled minds (n1={n1}, n0={n0}, no-void inner beliefs)"
        );
    } else {
        println!(
            "  SAMPLED DEALS: seed=0x{:016X} — values are ESTIMATES",
            OUTER_SEED ^ t as u64
        );
    }
    let sh = Arc::new(Shared {
        dcl,
        declaring: c.declaring,
        bid: c.bid,
        n_inner: vec![n0, n1],
        boundary_played: b.played,
        boundary_hand_size: b.hand_size,
        boundary_plays_len: b.plays.len(),
        deadline: start + std::time::Duration::from_secs(budget_secs),
        pi_cache: (0..PI_SHARDS).map(|_| Mutex::new(HashMap::new())).collect(),
        pi_calls: AtomicU64::new(0),
        nodes: AtomicU64::new(0),
        dead: AtomicBool::new(false),
    });
    let n_deals = outer_worlds.len();
    let solver = Solver::new(
        Arc::clone(&sh),
        c.viewer,
        b.viewer_initial & !b.played,
        c.viewer.team() == c.declaring,
        outer_worlds,
        Vec::new(),
        Field::Level(field_level),
    )
    .parallel();
    let root = Key {
        played: b.played,
        leader: b.leader,
        plays: b.plays.clone(),
        banked_t1: b.banked_t1,
        banked_t0: b.banked_t0,
        alive: 0,
    };
    println!(
        "  root: leader S{}, banked T1={} T0={}, {} deals, budget {}s, {} rayon threads",
        b.leader,
        b.banked_t1,
        b.banked_t0,
        n_deals,
        budget_secs,
        rayon::current_num_threads()
    );
    let seat_to_act = (usize::from(b.leader) + b.plays.len()) % 4;
    if seat_to_act == c.viewer.index() {
        let hand = b.viewer_initial & !b.played;
        let led: Option<Context> = b
            .plays
            .first()
            .map(|&i| dcl.led_context(Domino::from_index(usize::from(i)).expect("led index")));
        let legal = legal_plays(dcl, set_of(hand), led);
        let tiles: Vec<Domino> = legal.iter().collect();
        // Root candidate plays have disjoint futures (the played tile is
        // in `played`), so they parallelize without memo interference.
        let results: Vec<Option<BigRational>> = tiles
            .par_iter()
            .map(|&tile| {
                let child = solver.child_after_play(&root, tile, 0);
                solver.solve(&child)
            })
            .collect();
        solver.flush_nodes();
        let mut values: Vec<(Domino, BigRational)> = Vec::new();
        for (tile, v) in tiles.into_iter().zip(results) {
            match v {
                Some(v) => values.push((tile, v)),
                None => {
                    report_death(&sh, t, start);
                    return;
                }
            }
        }
        let best = values
            .iter()
            .map(|(_, v)| v.clone())
            .max()
            .expect("legal plays");
        let word = if b.plays.is_empty() { "lead" } else { "play" };
        for (tile, v) in &values {
            println!(
                "  {word} {}  P(make) = {}{}",
                tile_name(*tile),
                show(v),
                if *v == best { "   <-- opt" } else { "" }
            );
        }
        let ties: Vec<String> = values
            .iter()
            .filter(|(_, v)| *v == best)
            .map(|(tile, _)| tile_name(*tile))
            .collect();
        println!(
            "  level-{level} pmake play at trick {t}: {}{}",
            ties.join(" / "),
            if ties.len() > 1 { "  (tie)" } else { "" }
        );
        if fixture {
            println!(
                "  RESULT-TABLE seat=S{} trick={t} ply={} field-level={field_level} worlds={n_deals} declaring={} bid={}",
                c.viewer.index(),
                b.plays.len(),
                c.declaring,
                c.bid
            );
            for (tile, v) in &values {
                println!(
                    "  RESULT {}  {}/{}  {}permille{}",
                    tile_name(*tile),
                    v.numer(),
                    v.denom(),
                    permille(v),
                    if *v == best { "  <-- argmax" } else { "" }
                );
            }
            println!("  RESULT-ARGMAX {}", ties.join(" / "));
        }
    } else {
        let v = solver.solve(&root);
        solver.flush_nodes();
        match v {
            Some(v) => {
                println!("  P(make) before trick {t} = {}", show(&v));
                if fixture {
                    println!(
                        "  RESULT-VALUE {}/{}  {}permille",
                        v.numer(),
                        v.denom(),
                        permille(&v)
                    );
                }
            }
            None => {
                report_death(&sh, t, start);
                return;
            }
        }
    }
    let ms = start.elapsed().as_millis();
    println!(
        "  stats: {} nodes (all levels), {} outer memo entries, {} alive-sets, {} pi evaluations ({} cached), {}.{:03}s",
        sh.nodes.load(Ordering::Relaxed),
        solver.memo.lock().expect("memo poisoned").len(),
        solver.intern.lock().expect("intern poisoned").list.len(),
        sh.pi_calls.load(Ordering::Relaxed),
        sh.pi_cache_len(),
        ms / 1000,
        ms % 1000
    );
    println!();
}

fn report_death(sh: &Shared, t: usize, start: Instant) {
    let ms = start.elapsed().as_millis();
    println!(
        "  DIED at t={t}: wall-clock budget exceeded after {} nodes, {} pi evaluations, {}.{:03}s",
        sh.nodes.load(Ordering::Relaxed),
        sh.pi_calls.load(Ordering::Relaxed),
        ms / 1000,
        ms % 1000
    );
    println!();
}

/// `level2 fixture <anchor.txt> <SEAT> <trick> <ply> [flags]` — the
/// carrier-as-a-parameter path. `trick` is 1-based; `ply` is how many
/// plays of that trick are already on the table when the viewer decides
/// (0 = the viewer leads). `--sub <trick>:<ply>:<hi>-<lo>` overrides one
/// of the record's OWN tiles before truncation, which is how a
/// counterfactual history is solved. Flags: `--budget`, `--worlds`,
/// `--n1`, `--n0`, `--field-level`.
fn run_fixture(args: &[String]) {
    let path = args
        .first()
        .expect("fixture <anchor.txt> <SEAT> <trick> <ply>");
    let seat_tok = args.get(1).expect("a seat like S2");
    let trick_no: usize = args
        .get(2)
        .expect("a 1-based trick")
        .parse()
        .expect("trick");
    let ply: usize = args
        .get(3)
        .expect("plies already played")
        .parse()
        .expect("ply");
    let mut budget_secs: u64 = 600;
    let mut n_outer: usize = 200;
    let mut n1: usize = 8;
    let mut n0: usize = 4;
    let mut field_level: usize = 1;
    let mut subs: Vec<(usize, usize, Domino)> = Vec::new();
    let mut viewer_hand_flag: Option<u32> = None;
    let mut i = 4;
    while i < args.len() {
        let flag = args[i].as_str();
        let val = || args.get(i + 1).expect("a value for the flag").clone();
        match flag {
            "--budget" => budget_secs = val().parse().expect("budget seconds"),
            "--worlds" => n_outer = val().parse().expect("outer deal count"),
            "--n1" => n1 = val().parse().expect("level-1 mind sample size"),
            "--n0" => n0 = val().parse().expect("level-0 mind sample size"),
            "--field-level" => field_level = val().parse().expect("field level 0 or 1"),
            "--viewer-hand" => {
                // The viewer's seven dealt tiles, e.g. 6-4,5-0,3-2,3-3,4-3,5-5,5-2.
                // Required when the anchor's record is INCOMPLETE, so the deal
                // is not derivable but the viewer's own hand is known anyway.
                let spec = val();
                let mut m = 0u32;
                for tok in spec.split(',') {
                    let pips: Vec<&str> = tok.split('-').collect();
                    assert_eq!(pips.len(), 2, "a tile like 6-4");
                    let tile = d(
                        pips[0].parse().expect("hi pip"),
                        pips[1].parse().expect("lo pip"),
                    );
                    assert_eq!(m & bit(tile), 0, "--viewer-hand lists each tile once");
                    m |= bit(tile);
                }
                viewer_hand_flag = Some(m);
            }
            "--sub" => {
                let spec = val();
                let parts: Vec<&str> = spec.split(':').collect();
                assert_eq!(parts.len(), 3, "--sub <trick>:<ply>:<hi>-<lo>");
                let pips: Vec<&str> = parts[2].split('-').collect();
                assert_eq!(pips.len(), 2, "a tile like 6-4");
                let hi: u8 = pips[0].parse().expect("hi pip");
                let lo: u8 = pips[1].parse().expect("lo pip");
                subs.push((
                    parts[0].parse().expect("trick"),
                    parts[1].parse().expect("ply"),
                    d(hi, lo),
                ));
            }
            other => panic!("unknown flag {other}"),
        }
        i += 2;
    }
    assert!(
        field_level <= 1,
        "the stack tops out at a level-1 field here"
    );
    let viewer = Seat::from_index(
        seat_tok
            .strip_prefix('S')
            .expect("a seat like S2")
            .parse()
            .expect("a seat index"),
    )
    .expect("a seat index 0..4");

    let parsed = receipt::parse_file(Path::new(path)).expect("the anchor parses");
    assert_eq!(parsed.hands.len(), 1, "an anchor fixture holds ONE hand");
    let hand: ReceiptHand = parsed.hands.into_iter().next().expect("one hand");
    let dcl = hand.decl;

    // Seat holdings AS DEALT, where they are known. A complete record
    // determines all four. An INCOMPLETE record (an anchor whose grid stops
    // early, e.g. G2/G3) determines none of them, but the viewer's own hand
    // may still be known from outside the grid — that is what --viewer-hand
    // supplies, and it is all a decision at the viewer's own chair needs.
    let mut known: [Option<u32>; 4] = [None; 4];
    let mut partial_record = false;
    match receipt_deal(&hand) {
        Ok(deal) => {
            for st in Seat::ALL {
                known[st.index()] = Some(mask_of(deal[st.index()]));
            }
        }
        Err(e) => {
            partial_record = true;
            assert!(
                viewer_hand_flag.is_some(),
                "this anchor's record is INCOMPLETE ({}), so the deal is not \
                 derivable; pass --viewer-hand <hi-lo,...> with the viewer's \
                 seven dealt tiles",
                e.message
            );
            println!(
                "  PARTIAL RECORD: the deal is NOT derivable ({}). The viewer's own \
                 hand comes from --viewer-hand; the other three seats' HOLDINGS are \
                 therefore not checked here, only tile distinctness and the record's \
                 own void-consistency.",
                e.message
            );
        }
    }
    if let Some(h) = viewer_hand_flag {
        if let Some(k) = known[viewer.index()] {
            assert_eq!(k, h, "--viewer-hand agrees with the record's derived deal");
        }
        known[viewer.index()] = Some(h);
    }
    let viewer_initial = known[viewer.index()].expect("the viewer's own dealt hand");
    assert_eq!(
        viewer_initial.count_ones(),
        7,
        "a dealt hand is seven tiles"
    );

    // The record's tiles, trick by trick, in the record's own play order,
    // with the substitutions applied.
    let mut grid: Vec<(Seat, [Domino; 4])> = hand
        .tricks
        .iter()
        .map(|tr| {
            (
                tr.plays[0].0,
                [tr.plays[0].1, tr.plays[1].1, tr.plays[2].1, tr.plays[3].1],
            )
        })
        .collect();
    for &(tn, pn, tile) in &subs {
        assert!(tn >= 1 && tn <= grid.len(), "--sub names a recorded trick");
        assert!(pn < 4, "--sub names a ply 0..=3");
        let was = grid[tn - 1].1[pn];
        grid[tn - 1].1[pn] = tile;
        println!(
            "  SUBSTITUTION trick {tn} ply {pn}: {} -> {} (counterfactual history)",
            tile_name(was),
            tile_name(tile)
        );
    }
    assert!(trick_no >= 1 && trick_no <= grid.len(), "a recorded trick");
    assert!(ply < 4, "a decision point, not a completed trick");

    // Validate the truncated history against the deal: every play is a
    // tile that seat actually holds AND a legal follow, and every trick's
    // winner leads the next one exactly as the record has it.
    let mut rem = known;
    let mut seen = 0u32;
    let mut leader = grid[0].0.index() as u8;
    for (ti, (rec_leader, tiles)) in grid.iter().enumerate().take(trick_no) {
        let plies = if ti + 1 == trick_no { ply } else { 4 };
        assert_eq!(
            rec_leader.index() as u8,
            leader,
            "trick {} is led by the seat the previous trick's winner is; a substitution moved it",
            ti + 1
        );
        let mut led: Option<Context> = None;
        for (k, &tile) in tiles.iter().enumerate().take(plies) {
            let st = (usize::from(leader) + k) % 4;
            assert_eq!(seen & bit(tile), 0, "{} is played once", tile_name(tile));
            seen |= bit(tile);
            if let Some(r) = rem[st] {
                assert_ne!(r & bit(tile), 0, "S{st} holds {}", tile_name(tile));
                let lm = mask_of(legal_plays(dcl, set_of(r), led));
                assert_ne!(
                    lm & bit(tile),
                    0,
                    "trick {} ply {k}: {} is a legal play for S{st}",
                    ti + 1,
                    tile_name(tile)
                );
                rem[st] = Some(r & !bit(tile));
            }
            if k == 0 {
                led = Some(dcl.led_context(tile));
            }
        }
        if plies == 4 {
            let lead_seat = Seat::from_index(usize::from(leader)).expect("leader");
            let trick = Trick::new(lead_seat, *tiles).expect("distinct tiles");
            leader = trick.winner(dcl).index() as u8;
        }
    }

    let carrier = Carrier {
        dcl,
        viewer,
        declaring: hand.declaring_team,
        bid: u8::try_from(hand.bid_points).expect("a points bid 30..=42"),
        viewer_initial,
        first_leader: grid[0].0.index() as u8,
        prefix: grid.iter().take(trick_no - 1).map(|(_, t)| *t).collect(),
        partial: grid[trick_no - 1].1.iter().copied().take(ply).collect(),
        label: format!(
            "{path}, {} {} by {} ({}), viewer S{}",
            hand.decl,
            hand.bid_points,
            hand.bidder,
            hand.declaring_team,
            viewer.index()
        ),
    };
    let hand_tiles: Vec<String> = set_of(viewer_initial).iter().map(tile_name).collect();
    println!(
        "carrier: {}{}",
        carrier.label,
        if partial_record {
            "  [PARTIAL RECORD — viewer hand supplied, deal not derivable]"
        } else {
            ""
        }
    );
    println!(
        "  viewer S{} dealt: {}",
        viewer.index(),
        hand_tiles.join(" ")
    );
    println!(
        "  history: tricks 1..{} complete, {ply} plies of trick {trick_no} on the table",
        trick_no - 1
    );
    println!(
        "  field model: LEVEL-{field_level} minds (so this is the LEVEL-{} player)",
        field_level + 1
    );
    println!();
    run_boundary(&carrier, budget_secs, n_outer, n1, n0, field_level, true);
}

fn main() {
    let args: Vec<String> = std::env::args().collect();
    if args.get(1).map(String::as_str) == Some("fixture") {
        println!("walt-m3-probe level-k solver: EXPLORATORY carrier-parameterized scenario player");
        println!(
            "field seats are LEVEL-k MINDS; the viewer best-responds over its own sampled worlds."
        );
        println!("No seat at any level conditions on hidden cards — no strategy fusion anywhere.");
        println!("ESTIMATES, never receipts; not a P-A21 statement.");
        println!();
        run_fixture(&args[2..]);
        println!(
            "nothing above exploratory tier; these values are never receipts; not a P-A21 statement"
        );
        return;
    }
    let only_t: Option<usize> = args.get(1).map(|s| s.parse().expect("t in 1..=4"));
    let budget_secs: u64 = args
        .get(2)
        .map(|s| s.parse().expect("budget seconds"))
        .unwrap_or(600);
    let n_outer: usize = args
        .get(3)
        .map(|s| s.parse().expect("outer deal count"))
        .unwrap_or(2000);
    let n1: usize = args
        .get(4)
        .map(|s| s.parse().expect("level-1 mind sample size"))
        .unwrap_or(8);
    let n0: usize = args
        .get(5)
        .map(|s| s.parse().expect("level-0 mind sample size"))
        .unwrap_or(4);

    println!("walt-m3-probe level-2 solver: EXPLORATORY twice-iterated scenario player");
    println!(
        "hand 8, trump fives, P30 by T1; field seats are LEVEL-1 MINDS (each best-responds over its"
    );
    println!(
        "own n1-world belief to a level-0 field, which best-responds over n0 worlds to dice);"
    );
    println!(
        "S1 best-responds to that — the first level whose model of the partner coordinates back."
    );
    println!("S1 keyed on public record + own hand only — no fusion at any level of the stack.");
    println!();

    match only_t {
        Some(t) => run_boundary(
            &frozen_hand8_carrier(t),
            budget_secs,
            n_outer,
            n1,
            n0,
            1,
            false,
        ),
        None => {
            for t in (1..=4).rev() {
                run_boundary(
                    &frozen_hand8_carrier(t),
                    budget_secs,
                    n_outer,
                    n1,
                    n0,
                    1,
                    false,
                );
            }
        }
    }
    println!(
        "nothing above exploratory tier; level-2 values are never receipts; not a P-A21 statement"
    );
}
