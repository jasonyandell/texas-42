import Std

/-!
# Walt on a finite sample

A record includes the entire public path. The viewer's hand is constant
within a cell. A scenario carries its own tape, even for duplicate deals.
Scores are exact integer units (clear common denominators before summing).
The game supplies legal menus in tie order, acting hands and viewer utility.
Source for the definitions below: mk5-main@c2f16ba386,
scenario/core/src/planner.rs (line references below). This is a separate
mathematical model of the first-best rule, with no margin-band reranking.
-/
namespace Texas42.Walt

/-- One weighted draw, with its tape fixed across alternatives (899–941). -/
structure Scenario (Deal Tape : Type) where
  deal : Deal
  tape : Tape
  weight : Nat

/-- An invocation records whether it exhausted the fiber (941). -/
structure Sample (Deal Tape : Type) where
  rows : List (Scenario Deal Tape)
  enumerated : Bool

/-- Inputs to the recursion (517, 899–941, 998–1026). The menu at a
record uses the acting hand. The field includes the fallback for delegation. -/
structure Game (Record Hand Deal Tape Move : Type) where
  hand : Deal → Record → Hand
  first : Record → Hand → Move
  rest : Record → Hand → List Move
  advance : Record → Move → Record
  own : Record → Prop
  settled : Record → Prop
  sample : Nat → Record → Hand → Sample Deal Tape
  /-- Individual plays including the root. -/
  horizon : Nat → Nat
  floor : Nat → Nat
  field : Record → Hand → Move
  dice : Tape → Record → Hand → Move
  explore : Tape → Record → Bool
  /-- Upper bound on remaining plays, e.g. 28 for a hand. -/
  limit : Nat
  utility : Hand → Record → Deal → Int

variable {R H D T A : Type} [DecidableEq A]

/-- First maximizer in a nonempty menu (953–956). -/
def pick (score : A → Int) (a : A) : List A → A
  | [] => a
  | b :: bs =>
    let c := pick score b bs
    if score c > score a then c else a

variable (g : Game R H D T A)

/-- A modeled seat receives only the record and its hand (1289–1305). -/
abbrev Player (R H A : Type) := R → H → A

/-- The field sees the acting hand. Only the base field uses scenario dice. -/
def reply (lower : Player R H A) (base : Bool) (r : R) (s : Scenario D T) : A :=
  let h := g.hand s.deal r
  if base && g.explore s.tape r then g.dice s.tape r h else lower r h

/-- At the frontier even the viewer plays from the same fixed tape. -/
noncomputable def rollout (h : H) (d : D) (t : T) : Nat → R → Int
  | 0, r => g.utility h r d
  | n+1, r => by
    classical
    exact if g.settled r then g.utility h r d else
      rollout h d t n (g.advance r (g.dice t r (g.hand d r)))

/-- Unnormalized weighted sum, including repeated draws (998–1004). -/
noncomputable def leafScore (h : H) (r : R) (xs : List (Scenario D T)) : Int :=
  (xs.map fun s => (s.weight : Int) * rollout g h s.deal s.tape g.limit r).sum

/-- Sum once per distinct observed reply (1020–26). -/
def total (f : A → Int) (as : List A) := (as.map f).sum

/-- Use the legal menu in its supplied order (978–89). -/
def best (r : R) (h : H) (score : A → Int) :=
  pick score (g.first r h) (g.rest r h)

/-- Parameterize the deciding turn (1008–19) to compare with fixed plans. -/
abbrev Choice (R H A : Type) := R → H → (A → Int) → A

/-- Back up one public play at a time. A zero threshold disables delegation. -/
noncomputable def value (lower : Player R H A) (base : Bool) (floor : Nat)
    (choose : Choice R H A) (h : H) : Nat → R → List (Scenario D T) → Int
  | 0, r, xs => leafScore g h r xs
  | n+1, r, xs => by
    classical
    exact if g.settled r then
      (leafScore g h r xs)
    else if g.own r then
      let score := fun a => value lower base floor choose h n (g.advance r a) xs
      score (if xs.length < floor then lower r h else choose r h score)
    else
      let move := reply g lower base r
      total (fun a => value lower base floor choose h n (g.advance r a)
        (xs.filter fun s => move s == a)) (xs.map move).eraseDups

/-- Always optimize the root. Horizon counts subsequent individual plays. -/
noncomputable def root (lower : Player R H A) (base : Bool) (floor n : Nat)
    (r : R) (h : H) (xs : List (Scenario D T)) :=
  best g r h fun a => value g lower base floor (best g) h n (g.advance r a) xs

/-- Index zero is the field. Index k+1 is Rust rung k. -/
noncomputable def walt : Nat → Player R H A
  | 0 => g.field
  | k+1 => fun r h =>
    let sample := g.sample k r h
    root g (walt k) (k == 0) (if sample.enumerated then 0 else g.floor k)
      (g.horizon k - 1) r h sample.rows

/-- A feedback plan can use the public record and its own hand alone. -/
def Legal (p : Player R H A) : Prop :=
  ∀ r h, p r h ∈ g.first r h :: g.rest r h

omit [DecidableEq A] in
theorem pick_spec (f : A → Int) (a : A) (as : List A) :
    pick f a as ∈ a :: as ∧ ∀ b ∈ a :: as, f b ≤ f (pick f a as) := by
  induction as generalizing a with
  | nil => simp [pick]
  | cons c cs ih =>
    obtain ⟨mem, bound⟩ := ih c
    rw [pick]
    split <;> constructor
    · exact List.mem_cons_of_mem _ mem
    · intro b hb
      rcases List.mem_cons.mp hb with rfl | h
      · omega
      · exact bound b h
    · exact List.mem_cons_self
    · intro b hb
      rcases List.mem_cons.mp hb with rfl | h
      · exact Int.le_refl _
      · exact Int.le_trans (bound b h) (by omega)

omit [DecidableEq A] in
theorem total_mono {f v : A → Int} (as : List A) (hb : ∀ a, f a ≤ v a) :
    total f as ≤ total v as := by
  induction as with
  | nil => exact Int.le_refl _
  | cons a as ih =>
    simp only [total, List.map_cons, List.sum_cons] at *
    exact Int.add_le_add (hb a) ih

/-- Follow p on every deciding turn. -/
def follow (p : Player R H A) : Choice R H A := fun r h _ => p r h

theorem dominates (lower : Player R H A) (base : Bool) (p : Player R H A)
    (hp : Legal g p) (h : H) (n : Nat) (r : R) (xs : List (Scenario D T)) :
    value g lower base 0 (follow p) h n r xs ≤
    value g lower base 0 (best g) h n r xs := by
  classical
  induction n generalizing r xs with
  | zero => simp [value]
  | succ n ih =>
    rw [value, value]
    split
    · exact Int.le_refl _
    split
    · simp only [Nat.not_lt_zero, if_false, follow]
      exact Int.le_trans (ih _ xs)
        ((pick_spec (fun a => value g lower base 0 (best g) h n (g.advance r a) xs)
          (g.first r h) (g.rest r h)).2 _ (hp r h))
    · exact total_mono _ fun a => ih (g.advance r a) _

/-- Witness that the score is attained by a contingent plan. At a watch
node the subplans are indexed by the observed move alone. -/
inductive Achieves (lower : Player R H A) (base : Bool) (h : H) :
    Nat → R → List (Scenario D T) → Int → Prop where
  | leaf (n r xs) (done : n = 0 ∨ g.settled r) :
    Achieves lower base h n r xs
      (leafScore g h r xs)
  | play {n r xs a v} (live : ¬ g.settled r) (turn : g.own r)
      (legal : a ∈ g.first r h :: g.rest r h)
      (child : Achieves lower base h n (g.advance r a) xs v) :
    Achieves lower base h (n+1) r xs v
  | watch {n r xs} (live : ¬ g.settled r) (turn : ¬ g.own r) (v : A → Int)
      (children : ∀ a, Achieves lower base h n (g.advance r a)
        (xs.filter fun s => reply g lower base r s == a) (v a)) :
    Achieves lower base h (n+1) r xs
      (total v (xs.map (reply g lower base r)).eraseDups)

theorem attained (lower : Player R H A) (base : Bool) (h : H)
    (n : Nat) (r : R) (xs : List (Scenario D T)) :
    Achieves g lower base h n r xs (value g lower base 0 (best g) h n r xs) := by
  classical
  induction n generalizing r xs with
  | zero => rw [value]; exact .leaf _ _ _ (.inl rfl)
  | succ n ih =>
    rw [value]
    split
    · exact .leaf _ _ _ (.inr ‹_›)
    split
    · simp only [Nat.not_lt_zero, if_false]
      exact .play ‹_› ‹_› (pick_spec _ _ _).1 (ih _ _)
    · exact .watch ‹_› ‹_› _ fun _ => ih _ _

/-- Any legal first move and subsequent record policy lose or tie against
the chosen root followed by the attained continuation. -/
theorem root_optimal (lower : Player R H A) (base : Bool) (h : H)
    (n : Nat) (r : R) (xs : List (Scenario D T)) (p : Player R H A) (hp : Legal g p) :
    let a := root g lower base 0 n r h xs
    a ∈ g.first r h :: g.rest r h ∧
    value g lower base 0 (follow p) h n (g.advance r (p r h)) xs ≤
      value g lower base 0 (best g) h n (g.advance r a) xs := by
  have spec := pick_spec (fun a => value g lower base 0 (best g) h n (g.advance r a) xs)
    (g.first r h) (g.rest r h)
  exact ⟨spec.1, Int.le_trans (dominates g lower base p hp h n _ xs) (spec.2 _ (hp r h))⟩

/-- Even allowing a separate subtree after each observation, no attainable
score beats the recursion. This also covers off-path choices independently. -/
theorem upper_bound {lower : Player R H A} {base : Bool} {h : H}
    {n : Nat} {r : R} {xs : List (Scenario D T)} {v : Int}
    (plan : Achieves g lower base h n r xs v) :
    v ≤ value g lower base 0 (best g) h n r xs := by
  classical
  induction plan with
  | leaf n r xs done =>
    cases n with
    | zero => simp [value]
    | succ n => simp [value, done.resolve_left (Nat.succ_ne_zero _)]
  | @play n r xs a v live turn legal _ ih =>
    rw [value, if_neg live, if_pos turn]
    simp only [Nat.not_lt_zero, if_false]
    exact Int.le_trans ih ((pick_spec
      (fun b => value g lower base 0 (best g) h n (g.advance r b) xs)
      (g.first r h) (g.rest r h)).2 a legal)
  | watch live turn _ _ ih =>
    rw [value, if_neg live, if_neg turn]
    exact total_mono _ ih

/-- Disable only the current rung's floor. Smaller players retain their own
thresholds. For enumeration the current threshold is already irrelevant. -/
theorem walt_optimal (k : Nat) (r : R) (h : H)
    (disabled : (g.sample k r h).enumerated = true ∨ g.floor k = 0) :
    let xs := (g.sample k r h).rows
    let n := g.horizon k - 1
    let a := walt g (k+1) r h
    let score := fun b => value g (walt g k) (k == 0) 0 (best g) h n (g.advance r b) xs
    a ∈ g.first r h :: g.rest r h ∧
    Achieves g (walt g k) (k == 0) h n (g.advance r a) xs (score a) ∧
    ∀ b ∈ g.first r h :: g.rest r h, ∀ v,
      Achieves g (walt g k) (k == 0) h n (g.advance r b) xs v → v ≤ score a := by
  have off : (if (g.sample k r h).enumerated then 0 else g.floor k) = 0 := by
    rcases disabled with he | hf
    · simp [he]
    · simp [hf]
  dsimp only
  simp only [walt, off]
  have spec := pick_spec (fun b => value g (walt g k) (k == 0) 0 (best g) h
    (g.horizon k - 1) (g.advance r b) (g.sample k r h).rows) (g.first r h) (g.rest r h)
  exact ⟨spec.1, attained g _ _ _ _ _ _,
    fun b hb _ plan => Int.le_trans (upper_bound g plan) (spec.2 b hb)⟩

end Texas42.Walt
