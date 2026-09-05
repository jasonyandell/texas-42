//! `solver::policy` — the frozen policy authority (parent §16.2).
//!
//! EXPLORATORY tier. Implements parent `walt/math/calculated_evidence_v0.1.md`
//! §12 (frozen-policy materialization), §22 step 4 of the build program
//! adopted at ruling CE-A7 (`walt/CENSUS-RULINGS.md`); obligations O13, O22,
//! and O27 of `walt/SCENARIO-PLAYER.md` §10 name its discipline.
//!
//! Owns, per §16.2: [`FreezeTuple`], [`PolicyId`], the
//! information-consistent action key [`InfoKey`], lazy policy
//! materialization, the immutable action cache, and frozen-policy replay
//! ([`FrozenPolicy`] implements [`SlicePolicy`], so the slice's
//! `evaluate_pair` / `exact_frozen_pair` accept it unchanged).
//!
//! Three §12 invariants are structural here, not conventions:
//!
//! - **Information consistency (§12.3).** [`InfoKey`]'s only constructor
//!   takes the focal seat's own remaining hand plus a [`PublicRecord`] —
//!   this module never imports the kernel's `World`, so the evaluation
//!   world's hidden hands are unreachable from any key or any discovery
//!   derivation, by type.
//! - **Immutability (O22, §12.5).** A cache entry, once written, can never
//!   change: the cache is private, the only write path is the
//!   miss-then-insert in [`FrozenPolicy::action`], and no replacing or
//!   removing API exists. A cache miss extends the representation of the
//!   same frozen policy; changing a defined action is impossible by
//!   construction. Changing any [`FreezeTuple`] field is a new
//!   [`PolicyId`] and a new evidence epoch.
//! - **Discovery/evidence disjointness (§12.4, O13).** Discovery streams
//!   derive only from (freeze tuple, information state, counter) under
//!   [`DISCOVERY_DOMAIN`], a domain tag distinct from the evidence
//!   stream's `solver::adaptive::STREAM_DOMAIN`. Step 4's action rule is a
//!   deterministic function of the information state (a fixed preference
//!   order frozen in the tuple). Step 7 adds the SAMPLED discovery case
//!   ([`ActionRule::PinnedThenLevel1`]): materialization runs the existing
//!   level-1 machinery (`solver::level1_evaluate`, the live player's one
//!   authority) with its evaluation worlds drawn from
//!   [`FrozenPolicy::discovery_rng`] — a pure function of (PolicyId, the
//!   tuple's seed schedule, the information state) — never from any
//!   evaluation world or evidence stream.
//!
//! No floats anywhere; the declared inner sample schedule is an identity
//! field (a declared approximation visible in the PolicyId, CE-A5), never
//! a stopping rule.

use std::collections::HashMap;
use std::fmt;
use std::sync::atomic::Ordering;
use std::sync::{Arc, Mutex};
use std::time::Duration;

use num_bigint::{BigInt, Sign};
use num_rational::BigRational;

use crate::kernel::SplitMix64 as KernelRng;
use crate::rules::{Decl, Domino, DominoSet, Seat, Team};
use crate::solver::adaptive::{PublicRecord, RootPosition, SlicePolicy};
use crate::solver::{
    arena_decl_id, best_of, bit, key_step, level1_evaluate, mask_of, mix, Deadline, Field, Key,
    Shared, Solver, SplitMix64 as SolverRng,
};

/// Domain-separation tag for DISCOVERY seed derivation (§12.4). Distinct
/// from the evidence stream's `solver::adaptive::STREAM_DOMAIN` — the two
/// derivations must never collide, and a test asserts the tags differ.
pub const DISCOVERY_DOMAIN: u64 = 0xD15C_0FEE_D5EE_D001;

/// The per-move budget passed to the level-1 machinery during frozen
/// materialization: about 95 years, i.e. no wall-clock cutoff. A frozen
/// action must be a pure function of (freeze tuple, information state) —
/// a deadline that could fire would make it a function of machine speed.
pub const NO_DEADLINE_SECS: u64 = 3_000_000_000;

// ---------------------------------------------------------------------------
// A small vendored SHA-256 (integer-only, no dependencies).
// ---------------------------------------------------------------------------

/// FIPS 180-4 SHA-256 over the canonical serialization. Vendored because
/// the content address needs collision resistance and the workspace
/// carries no hashing dependency; all arithmetic is `u32` wrapping — no
/// floats. Verified in-module against the standard test vectors.
mod sha256 {
    const K: [u32; 64] = [
        0x428a_2f98,
        0x7137_4491,
        0xb5c0_fbcf,
        0xe9b5_dba5,
        0x3956_c25b,
        0x59f1_11f1,
        0x923f_82a4,
        0xab1c_5ed5,
        0xd807_aa98,
        0x1283_5b01,
        0x2431_85be,
        0x550c_7dc3,
        0x72be_5d74,
        0x80de_b1fe,
        0x9bdc_06a7,
        0xc19b_f174,
        0xe49b_69c1,
        0xefbe_4786,
        0x0fc1_9dc6,
        0x240c_a1cc,
        0x2de9_2c6f,
        0x4a74_84aa,
        0x5cb0_a9dc,
        0x76f9_88da,
        0x983e_5152,
        0xa831_c66d,
        0xb003_27c8,
        0xbf59_7fc7,
        0xc6e0_0bf3,
        0xd5a7_9147,
        0x06ca_6351,
        0x1429_2967,
        0x27b7_0a85,
        0x2e1b_2138,
        0x4d2c_6dfc,
        0x5338_0d13,
        0x650a_7354,
        0x766a_0abb,
        0x81c2_c92e,
        0x9272_2c85,
        0xa2bf_e8a1,
        0xa81a_664b,
        0xc24b_8b70,
        0xc76c_51a3,
        0xd192_e819,
        0xd699_0624,
        0xf40e_3585,
        0x106a_a070,
        0x19a4_c116,
        0x1e37_6c08,
        0x2748_774c,
        0x34b0_bcb5,
        0x391c_0cb3,
        0x4ed8_aa4a,
        0x5b9c_ca4f,
        0x682e_6ff3,
        0x748f_82ee,
        0x78a5_636f,
        0x84c8_7814,
        0x8cc7_0208,
        0x90be_fffa,
        0xa450_6ceb,
        0xbef9_a3f7,
        0xc671_78f2,
    ];

    const H0: [u32; 8] = [
        0x6a09_e667,
        0xbb67_ae85,
        0x3c6e_f372,
        0xa54f_f53a,
        0x510e_527f,
        0x9b05_688c,
        0x1f83_d9ab,
        0x5be0_cd19,
    ];

    pub fn digest(message: &[u8]) -> [u8; 32] {
        let mut h = H0;
        let bit_len = (message.len() as u64).wrapping_mul(8);
        let mut data = message.to_vec();
        data.push(0x80);
        while data.len() % 64 != 56 {
            data.push(0);
        }
        data.extend_from_slice(&bit_len.to_be_bytes());
        for block in data.chunks_exact(64) {
            let mut w = [0u32; 64];
            for (slot, word) in w.iter_mut().zip(block.chunks_exact(4)) {
                *slot = u32::from_be_bytes([word[0], word[1], word[2], word[3]]);
            }
            for i in 16..64 {
                let s0 = w[i - 15].rotate_right(7) ^ w[i - 15].rotate_right(18) ^ (w[i - 15] >> 3);
                let s1 = w[i - 2].rotate_right(17) ^ w[i - 2].rotate_right(19) ^ (w[i - 2] >> 10);
                w[i] = w[i - 16]
                    .wrapping_add(s0)
                    .wrapping_add(w[i - 7])
                    .wrapping_add(s1);
            }
            let [mut a, mut b, mut c, mut d, mut e, mut f, mut g, mut hh] = h;
            for i in 0..64 {
                let s1 = e.rotate_right(6) ^ e.rotate_right(11) ^ e.rotate_right(25);
                let ch = (e & f) ^ (!e & g);
                let t1 = hh
                    .wrapping_add(s1)
                    .wrapping_add(ch)
                    .wrapping_add(K[i])
                    .wrapping_add(w[i]);
                let s0 = a.rotate_right(2) ^ a.rotate_right(13) ^ a.rotate_right(22);
                let maj = (a & b) ^ (a & c) ^ (b & c);
                let t2 = s0.wrapping_add(maj);
                hh = g;
                g = f;
                f = e;
                e = d.wrapping_add(t1);
                d = c;
                c = b;
                b = a;
                a = t1.wrapping_add(t2);
            }
            for (slot, v) in h.iter_mut().zip([a, b, c, d, e, f, g, hh]) {
                *slot = slot.wrapping_add(v);
            }
        }
        let mut out = [0u8; 32];
        for (chunk, word) in out.chunks_exact_mut(4).zip(h) {
            chunk.copy_from_slice(&word.to_be_bytes());
        }
        out
    }
}

/// Crate-internal content-digest access for sibling solver modules that
/// need a canonical content address (the controller's §5.3 epoch identity)
/// without re-vendoring SHA-256.
pub(crate) fn content_digest(message: &[u8]) -> [u8; 32] {
    sha256::digest(message)
}

// ---------------------------------------------------------------------------
// Canonical serialization.
// ---------------------------------------------------------------------------

/// A deterministic byte writer: every variable-length field is
/// length-prefixed and every field carries a tag byte, so no two distinct
/// tuples serialize to the same bytes by field aliasing. `pub(crate)` so
/// sibling solver modules with their own content addresses (the field
/// identity of `solver::field`) share one writer instead of re-vendoring
/// it; every user MUST open with a fresh header string, so no two
/// serialization families can alias each other.
pub(crate) struct Canon {
    pub(crate) bytes: Vec<u8>,
}

impl Canon {
    pub(crate) fn new(header: &str) -> Canon {
        let mut canon = Canon { bytes: Vec::new() };
        canon.str_field(0x00, header);
        canon
    }

    pub(crate) fn tag(&mut self, tag: u8) {
        self.bytes.push(tag);
    }

    pub(crate) fn u8(&mut self, v: u8) {
        self.bytes.push(v);
    }

    pub(crate) fn u32(&mut self, v: u32) {
        self.bytes.extend_from_slice(&v.to_be_bytes());
    }

    pub(crate) fn u64(&mut self, v: u64) {
        self.bytes.extend_from_slice(&v.to_be_bytes());
    }

    pub(crate) fn len(&mut self, n: usize) {
        self.u64(n as u64);
    }

    pub(crate) fn str_field(&mut self, tag: u8, s: &str) {
        self.tag(tag);
        self.len(s.len());
        self.bytes.extend_from_slice(s.as_bytes());
    }

    pub(crate) fn u64s_field(&mut self, tag: u8, vs: &[u64]) {
        self.tag(tag);
        self.len(vs.len());
        for v in vs {
            self.u64(*v);
        }
    }

    pub(crate) fn dominoes_field(&mut self, tag: u8, ds: &[Domino]) {
        self.tag(tag);
        self.len(ds.len());
        for d in ds {
            self.u8(d.index() as u8);
        }
    }

    fn bigint(&mut self, v: &BigInt) {
        let (sign, magnitude) = v.to_bytes_be();
        self.u8(match sign {
            Sign::Minus => 0,
            Sign::NoSign => 1,
            Sign::Plus => 2,
        });
        self.len(magnitude.len());
        self.bytes.extend_from_slice(&magnitude);
    }

    pub(crate) fn rational_field(&mut self, tag: u8, r: Option<&BigRational>) {
        self.tag(tag);
        match r {
            None => self.u8(0),
            Some(r) => {
                self.u8(1);
                self.bigint(r.numer());
                self.bigint(r.denom());
            }
        }
    }

    pub(crate) fn finish(self) -> Vec<u8> {
        self.bytes
    }
}

// ---------------------------------------------------------------------------
// The freeze tuple (§12.1) and its content address.
// ---------------------------------------------------------------------------

/// The tie-handling rule frozen into a policy's identity (§12.1). Both
/// rules are deterministic; under [`ActionRule::Preference`] the total
/// preference order leaves no ties to break, but the declared rule is
/// still part of the identity — changing it is a new [`PolicyId`].
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum TieRule {
    /// Ties break toward the earlier tile in the frozen preference order.
    FirstInPreference,
    /// Ties break toward the lowest stable tile index.
    LowestTileIndex,
}

impl TieRule {
    fn code(self) -> u8 {
        match self {
            TieRule::FirstInPreference => 0,
            TieRule::LowestTileIndex => 1,
        }
    }
}

/// The exact/heuristic mode flag of §12.1: any flag that changes decisions
/// is identity.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum DecisionMode {
    Exact,
    Heuristic,
}

impl DecisionMode {
    fn code(self) -> u8 {
        match self {
            DecisionMode::Exact => 0,
            DecisionMode::Heuristic => 1,
        }
    }
}

/// The inner sample schedule (§12.1). A count here is a DECLARED
/// APPROXIMATION parameter made visible in the policy identity (CE-A5's
/// lawful residence for a fixed count) — it is never a stopping rule, and
/// this step's deterministic action rule uses `None`.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum InnerSchedule {
    /// No inner sampling: the action rule is a deterministic function of
    /// the information state.
    None,
    /// A declared per-depth inner sample schedule (later steps).
    Declared(Vec<u64>),
}

/// The frozen action rule: how a materialization miss computes its action
/// from the information state, parameterized entirely by the tuple.
///
/// Step 4's rule is deterministic: a fixed total preference order over all
/// 28 tiles. Step 7 adds §12.4's sampled-discovery case: a frozen level-1
/// continuation whose evaluation worlds come from
/// [`FrozenPolicy::discovery_rng`], never from any evaluation stream.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum ActionRule {
    /// Play the most-preferred legal tile of a total order over all 28.
    Preference(Vec<Domino>),
    /// §22 step 7 — play `pinned` at the policy's root information state
    /// (the state with empty post-root history), then continue as the
    /// level-1 player under this freeze tuple: at every later focal state,
    /// `solver::level1_evaluate` (the live player's one authority,
    /// saturation-tie refinement included — 4× fresh discovery samples per
    /// round, capped at 16× the declared outer count) runs on worlds drawn
    /// from the policy's DISCOVERY stream, and exact value ties break by
    /// the tuple's [`TieRule::LowestTileIndex`] (the stack's ascending
    /// evaluation order). The tuple's `inner_schedule` MUST be
    /// `InnerSchedule::Declared([n_outer, n0])` — declared identity
    /// fields, never stopping rules (CE-A5).
    PinnedThenLevel1 {
        /// The pinned first action.
        pinned: Domino,
    },
}

/// §12.1 — the complete frozen identity of a policy. Every field that can
/// change a decision is here; hashing the canonical serialization of the
/// whole tuple yields the [`PolicyId`]. Changing ANY field produces a new
/// `PolicyId` and a new evidence epoch (§12.5).
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct FreezeTuple {
    /// Solver semantic version / source identity.
    pub solver_source: String,
    /// The declaration the policy is frozen for.
    pub decl: Decl,
    /// The contract in points.
    pub bid: u32,
    /// The declaring team of the frozen contract.
    pub declaring_team: Team,
    /// Field model name (how non-focal seats are modeled during
    /// discovery).
    pub field_model: String,
    /// Field model level.
    pub field_level: u64,
    /// Inner sample schedule (declared approximation; identity only).
    pub inner_schedule: InnerSchedule,
    /// Discovery stream identity (§12.4).
    pub discovery_stream: String,
    /// Discovery seed schedule: base seeds folded into every per-state
    /// discovery derivation.
    pub discovery_seed_schedule: Vec<u64>,
    /// Tie-handling rule.
    pub tie_rule: TieRule,
    /// Any practical-equivalence parameter affecting actions (a rational
    /// ε; `None` this step).
    pub practical_equivalence: Option<BigRational>,
    /// Policy-library version.
    pub policy_library: String,
    /// Exact/heuristic mode flag.
    pub mode: DecisionMode,
    /// The frozen action rule and its parameters.
    pub action_rule: ActionRule,
}

impl FreezeTuple {
    /// The deterministic canonical serialization the [`PolicyId`] hashes:
    /// a fixed field order, tag bytes, and length prefixes — equal tuples
    /// serialize identically, distinct tuples distinctly.
    pub fn canonical_bytes(&self) -> Vec<u8> {
        let mut canon = Canon::new("walt-freeze-tuple-v1");
        canon.str_field(0x01, &self.solver_source);
        canon.tag(0x02);
        canon.u8(arena_decl_id(self.decl) as u8);
        canon.tag(0x03);
        canon.u32(self.bid);
        canon.tag(0x04);
        canon.u8(self.declaring_team.index() as u8);
        canon.str_field(0x05, &self.field_model);
        canon.tag(0x06);
        canon.u64(self.field_level);
        match &self.inner_schedule {
            InnerSchedule::None => canon.u64s_field(0x07, &[]),
            InnerSchedule::Declared(counts) => {
                canon.tag(0x07);
                canon.u8(1);
                canon.len(counts.len());
                for c in counts {
                    canon.u64(*c);
                }
            }
        }
        canon.str_field(0x08, &self.discovery_stream);
        canon.u64s_field(0x09, &self.discovery_seed_schedule);
        canon.tag(0x0A);
        canon.u8(self.tie_rule.code());
        canon.rational_field(0x0B, self.practical_equivalence.as_ref());
        canon.str_field(0x0C, &self.policy_library);
        canon.tag(0x0D);
        canon.u8(self.mode.code());
        match &self.action_rule {
            ActionRule::Preference(order) => canon.dominoes_field(0x0E, order),
            ActionRule::PinnedThenLevel1 { pinned } => {
                canon.tag(0x0F);
                canon.u8(pinned.index() as u8);
            }
        }
        canon.finish()
    }

    /// The content address of the complete tuple (§12.1).
    pub fn policy_id(&self) -> PolicyId {
        PolicyId(sha256::digest(&self.canonical_bytes()))
    }
}

/// §12.1 — the content address (SHA-256) of a complete [`FreezeTuple`].
/// Every evidence observation names immutable `PolicyId`s (O22).
#[derive(Clone, Copy, PartialEq, Eq, Hash, Debug)]
pub struct PolicyId([u8; 32]);

impl PolicyId {
    pub const fn bytes(&self) -> &[u8; 32] {
        &self.0
    }

    /// The first eight bytes as a big-endian `u64`, for folding the id
    /// into integer seed derivations.
    pub fn fold64(&self) -> u64 {
        u64::from_be_bytes([
            self.0[0], self.0[1], self.0[2], self.0[3], self.0[4], self.0[5], self.0[6], self.0[7],
        ])
    }
}

impl fmt::Display for PolicyId {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        for byte in &self.0 {
            write!(f, "{byte:02x}")?;
        }
        Ok(())
    }
}

// ---------------------------------------------------------------------------
// The information-consistent action key (§12.3).
// ---------------------------------------------------------------------------

/// §12.3 — the focal action key: the focal seat's own remaining hand, the
/// FULL public record (root frame plus every play since it — no
/// reduction is claimed at this step), and the freeze tuple (by its
/// [`PolicyId`]).
///
/// INFORMATION CONSISTENCY IS TYPE-ENFORCED: the only constructor is
/// [`InfoKey::from_public`], whose inputs are one `DominoSet` (the focal
/// seat's own hand) and a [`PublicRecord`] (public data only). No
/// constructor accepts the kernel's `World` or any other seat's hand —
/// this module does not import `World` at all. The evaluation world
/// determines which public observations occur; it can never directly
/// select the focal action.
///
/// Equality and hashing go through the projected public state itself
/// (root frame, play history, hand), never through a digest, so distinct
/// information states can never collide in the memo table. The seat to
/// move and the current legal set are derived views of this key, not
/// stored fields.
#[derive(Clone, PartialEq, Eq, Hash, Debug)]
pub struct InfoKey {
    policy: PolicyId,
    hand: DominoSet,
    root: RootPosition,
    history: Vec<Domino>,
}

impl InfoKey {
    /// The one constructor (see the type-level contract above). Panics if
    /// the claimed hand overlaps publicly played tiles — an information
    /// state must be internally consistent.
    pub fn from_public(policy: PolicyId, hand: DominoSet, record: &PublicRecord<'_>) -> InfoKey {
        let played: DominoSet = record
            .root
            .trick_plays
            .iter()
            .chain(record.history.iter())
            .copied()
            .collect();
        assert!(
            hand.is_disjoint(played),
            "a remaining hand is disjoint from the public play history"
        );
        InfoKey {
            policy,
            hand,
            root: record.root.clone(),
            history: record.history.to_vec(),
        }
    }

    /// A 64-bit fold of the key's canonical serialization, for discovery
    /// seed derivation (§12.4). Collisions here cost discovery-stream
    /// overlap only — never memo-table identity, which uses the full key.
    pub fn digest64(&self) -> u64 {
        let mut canon = Canon::new("walt-info-key-v1");
        canon.tag(0x01);
        canon.bytes.extend_from_slice(self.policy.bytes());
        canon.tag(0x02);
        canon.u32(self.hand.bits());
        canon.tag(0x03);
        canon.u8(arena_decl_id(self.root.decl) as u8);
        canon.u32(self.root.bid);
        canon.u8(self.root.declaring_team.index() as u8);
        canon.u8(self.root.leader.index() as u8);
        canon.u32(self.root.banked[0]);
        canon.u32(self.root.banked[1]);
        canon.dominoes_field(0x04, &self.root.trick_plays);
        canon.dominoes_field(0x05, &self.history);
        canon.tag(0x06);
        canon.u32(self.root.prior_played.bits());
        for voids in &self.root.voids {
            canon.u8(voids.iter().fold(0u8, |acc, q| acc | (1 << q.index())));
        }
        let digest = sha256::digest(&canon.finish());
        u64::from_be_bytes([
            digest[0], digest[1], digest[2], digest[3], digest[4], digest[5], digest[6], digest[7],
        ])
    }
}

// ---------------------------------------------------------------------------
// The frozen policy: lazy materialization over an immutable cache
// (§12.2, §12.5).
// ---------------------------------------------------------------------------

/// A frozen policy: a [`FreezeTuple`], its [`PolicyId`], and the per-id
/// memo table (information state → chosen legal action) of §12.2.
///
/// First visit to an information state computes the action under the
/// frozen discovery configuration and caches it; every later replay reads
/// the cache (§13.1's cure: replay is cheap after materialization). The
/// cache is IMMUTABLE in the O22 sense: entries are only ever inserted on
/// a miss, and no API can replace or remove one.
pub struct FrozenPolicy {
    tuple: FreezeTuple,
    id: PolicyId,
    label: String,
    cache: Mutex<HashMap<InfoKey, Domino>>,
}

impl FrozenPolicy {
    /// Freeze a tuple. Validates the action rule's parameters (a
    /// preference order must be a permutation of all 28 tiles; a level-1
    /// continuation must declare its inner sample schedule and name the
    /// tie rule its algorithm actually applies).
    pub fn new(tuple: FreezeTuple) -> FrozenPolicy {
        match &tuple.action_rule {
            ActionRule::Preference(order) => {
                let mut seen = DominoSet::EMPTY;
                for d in order {
                    assert!(seen.insert(*d), "a preference order lists a tile twice");
                }
                assert_eq!(seen, DominoSet::FULL, "a preference order covers all 28");
            }
            ActionRule::PinnedThenLevel1 { .. } => {
                let InnerSchedule::Declared(schedule) = &tuple.inner_schedule else {
                    panic!("a sampled action rule declares its inner schedule (CE-A5)");
                };
                assert_eq!(
                    schedule.len(),
                    2,
                    "the level-1 continuation schedule is [n_outer, n0]"
                );
                assert!(
                    schedule.iter().all(|n| *n >= 1),
                    "declared sample counts are positive"
                );
                assert_eq!(
                    tuple.tie_rule,
                    TieRule::LowestTileIndex,
                    "level1_evaluate breaks exact ties toward the lowest tile index; \
                     the declared tie rule must name what the algorithm does"
                );
            }
        }
        let id = tuple.policy_id();
        let label = format!("frozen:{id}");
        FrozenPolicy {
            tuple,
            id,
            label,
            cache: Mutex::new(HashMap::new()),
        }
    }

    pub fn policy_id(&self) -> PolicyId {
        self.id
    }

    pub fn tuple(&self) -> &FreezeTuple {
        &self.tuple
    }

    /// §12.2 — materialize the action at `key`. On a miss, the action is
    /// computed under the frozen configuration from the information state
    /// alone and cached; on a hit, the cached action is returned
    /// unchanged. `legal` is the caller's derived legal set — a pure
    /// function of the key's public data plus the hand, asserted
    /// consistent with whatever the cache holds.
    ///
    /// The miss computation runs OUTSIDE the cache lock (a level-1
    /// materialization can be long). If two threads race the same key,
    /// both compute the same pure value; the immutability contract (O22)
    /// is asserted as value equality on the second insert.
    pub fn action(&self, key: InfoKey, legal: DominoSet) -> Domino {
        assert!(!legal.is_empty(), "a seat to move holds a legal tile");
        assert!(
            legal.is_subset_of(key.hand),
            "the legal set is drawn from the focal hand"
        );
        if let Some(&cached) = self
            .cache
            .lock()
            .expect("the action cache is unpoisoned")
            .get(&key)
        {
            assert!(
                legal.contains(cached),
                "a cached action is legal: the legal set is a function of its key"
            );
            return cached;
        }
        let chosen = match &self.tuple.action_rule {
            ActionRule::Preference(order) => *order
                .iter()
                .find(|d| legal.contains(**d))
                .expect("a total preference order meets a nonempty legal set"),
            ActionRule::PinnedThenLevel1 { pinned } => {
                if key.history.is_empty() {
                    assert!(
                        legal.contains(*pinned),
                        "the pinned first action is legal at the root information state"
                    );
                    *pinned
                } else if legal.len() == 1 {
                    // A forced play needs no discovery solve.
                    legal.iter().next().expect("one legal tile")
                } else {
                    self.level1_continuation(&key, legal)
                }
            }
        };
        let mut cache = self.cache.lock().expect("the action cache is unpoisoned");
        match cache.insert(key, chosen) {
            None => {}
            Some(previous) => assert_eq!(
                previous, chosen,
                "a cache entry, once written, never changes (O22)"
            ),
        }
        chosen
    }

    /// §12.4's sampled-discovery materialization: the EXISTING level-1
    /// machinery (`solver::level1_evaluate` — belief sampling, bundled
    /// level-0 field solve, saturation-tie refinement) run at the key's
    /// information state, with its evaluation worlds drawn from this
    /// policy's DISCOVERY stream. The stream seed is a pure function of
    /// (PolicyId, the tuple's discovery seed schedule, the information
    /// state) — no evaluation world, no hidden hand, can reach it.
    fn level1_continuation(&self, key: &InfoKey, legal: DominoSet) -> Domino {
        let InnerSchedule::Declared(schedule) = &self.tuple.inner_schedule else {
            unreachable!("validated at freeze time");
        };
        let (n_outer, n0) = (schedule[0] as usize, schedule[1] as usize);
        let decl = key.root.decl;
        let frame = continuation_frame(decl, &key.root, &key.history);
        let seat = frame.seat;
        let sizes = frame.sizes();
        assert_eq!(
            sizes[seat.index()],
            key.hand.len(),
            "the focal hand size matches the replayed record"
        );
        let mut rng = SolverRng(self.discovery_rng(key, 0).next_u64());
        let opts = level1_evaluate(
            decl,
            t1_frame_bid(key.root.bid, key.root.declaring_team),
            seat,
            mask_of(key.hand),
            mask_of(legal),
            &frame.key,
            sizes,
            frame.voids,
            frame.trick_start_played,
            frame.boundary_hand_size,
            n_outer,
            n0,
            NO_DEADLINE_SECS,
            &mut rng,
        )
        .unwrap_or_else(|refusal| {
            panic!("a frozen level-1 materialization has no answer here: {refusal}")
        });
        let choice = best_of(&opts, seat.team() == Team::T1);
        Domino::from_index(usize::from(choice)).expect("tile < 28")
    }

    /// How many information states have been materialized so far. A
    /// replay that revisits only known states leaves this unchanged.
    pub fn cache_len(&self) -> usize {
        self.cache
            .lock()
            .expect("the action cache is unpoisoned")
            .len()
    }

    /// A snapshot of the memo table, for immutability gates: after any
    /// amount of further replay, every entry of an earlier snapshot must
    /// still be present with the same action.
    pub fn cache_snapshot(&self) -> HashMap<InfoKey, Domino> {
        self.cache
            .lock()
            .expect("the action cache is unpoisoned")
            .clone()
    }

    /// §12.4 — the counter-based DISCOVERY stream for one information
    /// state: a pure function of (domain tag, [`PolicyId`], the tuple's
    /// discovery seed schedule, the information state, `counter`). Its
    /// inputs are the key and the tuple alone — no evaluation world, no
    /// hidden hand, can reach it, by signature. This step's deterministic
    /// action rule never draws from it; §22 step 10's sampled discovery
    /// solver will.
    pub fn discovery_rng(&self, key: &InfoKey, counter: u64) -> KernelRng {
        let mut seed = mix(DISCOVERY_DOMAIN ^ self.id.fold64());
        for s in &self.tuple.discovery_seed_schedule {
            seed = mix(seed ^ s);
        }
        seed = mix(seed ^ key.digest64());
        seed = mix(seed ^ counter);
        KernelRng::new(seed)
    }
}

impl SlicePolicy for FrozenPolicy {
    /// The policy names itself by its content address: every result
    /// winner string carries the immutable [`PolicyId`] (O22).
    fn id(&self) -> &str {
        &self.label
    }

    fn choose(
        &self,
        decl: Decl,
        hand: DominoSet,
        legal: DominoSet,
        record: &PublicRecord<'_>,
    ) -> Domino {
        assert_eq!(
            decl, self.tuple.decl,
            "a frozen policy is asked only about its frozen declaration"
        );
        assert_eq!(
            record.root.decl, self.tuple.decl,
            "the record's root declaration matches the freeze tuple"
        );
        assert_eq!(
            record.root.bid, self.tuple.bid,
            "the record's root bid matches the freeze tuple"
        );
        assert_eq!(
            record.root.declaring_team, self.tuple.declaring_team,
            "the record's declaring team matches the freeze tuple"
        );
        let key = InfoKey::from_public(self.id, hand, record);
        self.action(key, legal)
    }
}

// ---------------------------------------------------------------------------
// The continuation frame: the level-1 machinery's inputs as derived views
// of the public record (root frame + post-root history).
// ---------------------------------------------------------------------------

/// The T1-frame contract parameter of the sampling stack. The `Solver`
/// hardcodes "T1 declares": make ⇔ `banked_t1 ≥ bid`. When T0 declares at
/// `b`, the equivalent parameter is `43 − b`: T0 makes ⇔
/// `banked_t0 ≥ b` ⇔ `banked_t1 ≤ 42 − b` ⇔ NOT `banked_t1 ≥ 43 − b`, so
/// T0 seats minimizing `P(banked_t1 ≥ 43 − b)` maximize their own pmake —
/// the same solver, exactly.
pub fn t1_frame_bid(bid: u32, declaring_team: Team) -> u8 {
    assert!((1..=42).contains(&bid), "a contract lies in 1..=42");
    match declaring_team {
        Team::T1 => bid as u8,
        Team::T0 => (43 - bid) as u8,
    }
}

/// The sampling stack's frame at the end of a public record: the solver
/// `Key`, the observed void masks, and the current-trick boundary. Every
/// field is a derived view of (declaration, root frame, history) — nothing
/// here is stored authority.
pub struct ContinuationFrame {
    pub key: Key,
    /// The seat to move at the end of the record.
    pub seat: Seat,
    /// Union of effective-incidence masks of contexts each seat has failed
    /// to follow (root voids plus failures observed in `history`).
    pub voids: [u32; 4],
    /// Played mask at the current trick's start.
    pub trick_start_played: u32,
    /// Every seat's hand size at the current trick's start.
    pub boundary_hand_size: usize,
}

impl ContinuationFrame {
    /// Per-seat remaining hand sizes: the boundary size, minus one for
    /// each seat that has played in the current partial trick.
    pub fn sizes(&self) -> [usize; 4] {
        let mut sizes = [self.boundary_hand_size; 4];
        for i in 0..self.key.plays.len() {
            sizes[(usize::from(self.key.leader) + i) % 4] -= 1;
        }
        sizes
    }
}

/// Fold a public record (root frame plus post-root history) into the
/// sampling stack's frame. Root voids already include failures inside the
/// root's partial trick; history plays add their own observed voids as
/// they fold.
pub fn continuation_frame(
    decl: Decl,
    root: &RootPosition,
    history: &[Domino],
) -> ContinuationFrame {
    assert_eq!(decl, root.decl, "one declaration governs the record");
    let mut voids = [0u32; 4];
    for (seat, contexts) in root.voids.iter().enumerate() {
        for q in contexts.iter() {
            voids[seat] |= mask_of(decl.effective_incidence(q));
        }
    }
    assert!(
        root.prior_played.len().is_multiple_of(4),
        "completed tricks are whole"
    );
    let mut completed = root.prior_played.len() / 4;
    let mut trick_start_played = mask_of(root.prior_played);
    // The frame's key is VOID-BLIND (`voids: None`) — the Def 4.3 default
    // epoch, and what every existing caller replays. The record's deduced
    // voids ride alongside in `ContinuationFrame::voids`, where the outer
    // sampler already reads them; a caller entering the void-aware epoch
    // opts in through `ContinuationFrame::void_aware_key`, which is the
    // same derived view and not a second copy of it.
    let mut key = Key {
        played: trick_start_played,
        leader: root.leader.index() as u8,
        plays: Vec::new(),
        banked_t1: root.banked[Team::T1.index()] as u8,
        banked_t0: root.banked[Team::T0.index()] as u8,
        alive: 0,
        voids: None,
    };
    for d in &root.trick_plays {
        key.played |= bit(*d);
        key.plays.push(d.index() as u8);
    }
    for &tile in history {
        let seat = (usize::from(key.leader) + key.plays.len()) % 4;
        if let Some(&led_index) = key.plays.first() {
            let led = decl.led_context(Domino::from_index(usize::from(led_index)).expect("led"));
            if !decl.follows(tile, led) {
                voids[seat] |= mask_of(decl.effective_incidence(led));
            }
        }
        key_step(&mut key, decl, tile);
        if key.plays.is_empty() {
            completed += 1;
            trick_start_played = key.played;
        }
    }
    let seat = Seat::from_index((usize::from(key.leader) + key.plays.len()) % 4).expect("seat");
    ContinuationFrame {
        key,
        seat,
        voids,
        trick_start_played,
        boundary_hand_size: 7 - completed,
    }
}

impl ContinuationFrame {
    /// This frame's root key in the VOID-AWARE epoch (O5): the same key,
    /// carrying the record's deduced voids as its epoch marker so that
    /// `Solver::pi`'s modeled minds draw from the lawful fiber and
    /// void-distinct positions key apart. The voids are the frame's own
    /// derived view — `continuation_frame` computed them once from the
    /// record — so this copies nothing that could drift.
    pub fn void_aware_key(&self) -> Key {
        self.key.clone().with_voids(self.voids)
    }
}

// ---------------------------------------------------------------------------
// The level-0 field model as a SlicePolicy (§22 step 7's declared field).
// ---------------------------------------------------------------------------

/// The sampling stack's level-0 modeled mind as a deterministic
/// information-consistent [`SlicePolicy`]: at each seat's state it draws
/// its declared `n0` no-void belief worlds from the frozen `INNER_SEED`
/// derivation (a pure function of seat, hand, and record — no external
/// tape; SCENARIO-PLAYER.md Def 3.2/3.6) and best-responds against the
/// Dice field. This is exactly the field the live level-1 player models,
/// exposed through `Solver::modeled_choice` — one authority, never a copy.
pub struct Level0Field {
    n0: usize,
    /// The declared belief epoch (O5). `false` — the Def 4.3 no-void
    /// sizes-fiber, the default and every pre-O5 receipt's epoch.
    /// `true` — the lawful fiber, voids carried down the solve.
    inner_voids: bool,
    label: String,
}

impl Level0Field {
    /// The DEFAULT epoch: void-blind modeled minds (Def 4.3). Its policy
    /// id is unchanged, because its behavior is unchanged.
    pub fn new(n0: usize) -> Level0Field {
        assert!(n0 >= 1, "a declared sample count is positive");
        Level0Field {
            n0,
            inner_voids: false,
            label: format!("field:level0-n{n0}-v1"),
        }
    }

    /// The VOID-AWARE epoch (O5): the same mind, believing the lawful
    /// fiber instead of the sizes-fiber. A DIFFERENT policy id, because it
    /// is a different field model — never silently swapped for the
    /// default, and never comparable to a `new` id as the same object.
    pub fn void_aware(n0: usize) -> Level0Field {
        assert!(n0 >= 1, "a declared sample count is positive");
        Level0Field {
            n0,
            inner_voids: true,
            label: format!("field:level0-voidaware-n{n0}-v1"),
        }
    }

    /// Whether this field's minds condition on the record's voids.
    pub fn conditions_on_voids(&self) -> bool {
        self.inner_voids
    }
}

/// One σ0 evaluation with the work it cost. The counters are the shared
/// state's own instruments, read once at the end of the run; the choice is
/// the same tile [`SlicePolicy::choose`] returns, from the same call.
/// This exists so the O5 probe can price the void epoch without a second
/// copy of the policy — `choose` is this function's `.choice`.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct FieldRun {
    pub choice: Domino,
    /// π entries, hit or miss.
    pub pi_lookups: u64,
    /// π MISSES — each one is a full inner solve.
    pub pi_calls: u64,
    /// Distinct (level, PiKey) entries the run created.
    pub pi_keys: usize,
    /// Solver nodes visited.
    pub nodes: u64,
    /// Whether the run was forced (one legal tile, no sampling at all).
    pub forced: bool,
}

impl Level0Field {
    /// The instrumented run behind [`SlicePolicy::choose`].
    pub fn run(
        &self,
        decl: Decl,
        hand: DominoSet,
        legal: DominoSet,
        record: &PublicRecord<'_>,
    ) -> FieldRun {
        if legal.len() == 1 {
            return FieldRun {
                choice: legal.iter().next().expect("one legal tile"),
                pi_lookups: 0,
                pi_calls: 0,
                pi_keys: 0,
                nodes: 0,
                forced: true,
            };
        }
        let frame = continuation_frame(decl, record.root, record.history);
        let seat = frame.seat;
        assert_eq!(
            frame.sizes()[seat.index()],
            hand.len(),
            "the modeled hand size matches the replayed record"
        );
        let shared = Arc::new(Shared::new(
            decl,
            t1_frame_bid(record.root.bid, record.root.declaring_team),
            vec![self.n0],
            frame.trick_start_played,
            frame.boundary_hand_size,
            Deadline::after(Duration::from_secs(NO_DEADLINE_SECS)),
        ));
        let host = Solver::new(
            shared,
            seat,
            mask_of(hand),
            seat.team() == Team::T1,
            Vec::new(),
            Vec::new(),
            Field::Level(0),
        );
        let key = if self.inner_voids {
            frame.void_aware_key()
        } else {
            frame.key.clone()
        };
        let choice = host
            .modeled_choice(0, &key, seat, mask_of(hand), mask_of(legal))
            .expect("a modeled mind runs without a wall-clock cutoff");
        let sh = &host.sh;
        FieldRun {
            choice: Domino::from_index(usize::from(choice)).expect("tile < 28"),
            pi_lookups: sh.pi_lookups.load(Ordering::Relaxed),
            pi_calls: sh.pi_calls.load(Ordering::Relaxed),
            pi_keys: sh.pi_cache_len(),
            nodes: sh.nodes.load(Ordering::Relaxed),
            forced: false,
        }
    }
}

impl SlicePolicy for Level0Field {
    fn id(&self) -> &str {
        &self.label
    }

    fn choose(
        &self,
        decl: Decl,
        hand: DominoSet,
        legal: DominoSet,
        record: &PublicRecord<'_>,
    ) -> Domino {
        self.run(decl, hand, legal, record).choice
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn hex(bytes: &[u8]) -> String {
        bytes.iter().map(|b| format!("{b:02x}")).collect()
    }

    /// The vendored SHA-256 against the standard FIPS 180-4 vectors.
    #[test]
    fn sha256_matches_the_standard_test_vectors() {
        assert_eq!(
            hex(&sha256::digest(b"")),
            "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"
        );
        assert_eq!(
            hex(&sha256::digest(b"abc")),
            "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
        );
        assert_eq!(
            hex(&sha256::digest(
                b"abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq"
            )),
            "248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1"
        );
        // A two-block message (length > 64 bytes).
        assert_eq!(
            hex(&sha256::digest(&[0x61u8; 112])),
            sha256_reference_112_a()
        );
    }

    /// SHA-256 of 112 'a' bytes, computed independently (python3 hashlib).
    fn sha256_reference_112_a() -> String {
        "f54353008a2553262ecdc4a34749563ba0950e8b0fc8652780b0a614b99683c1".to_string()
    }

    /// Length prefixes prevent adjacent-field aliasing in the canonical
    /// serialization.
    #[test]
    fn canonical_serialization_does_not_alias_adjacent_strings() {
        let mut one = Canon::new("t");
        one.str_field(0x01, "ab");
        one.str_field(0x02, "c");
        let mut two = Canon::new("t");
        two.str_field(0x01, "a");
        two.str_field(0x02, "bc");
        assert_ne!(one.finish(), two.finish());
    }
}
