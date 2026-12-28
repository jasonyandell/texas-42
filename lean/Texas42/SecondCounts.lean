/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.SecondTrick
import Mathlib.Combinatorics.Hall.Basic

/-!
# Texas 42 — the second trick by counting

`SecondTrick` decides reachability through the second trick by naming the
tiles played to it. This file replaces the names by counts (OPEN-12, wiki
`reachability`).

What the two tricks have shown is said in suits and seats: suit `q` was led,
the seats `F` followed, `ℓ` among them led, `w` won and led suit `r`, and the
seats `R` that have answered did not follow. Each play is a place, and
`fit` is the set of tiles that could fill it. Two families of inequalities
remain (`SecondCounts`), both over sets `X` of places:

* `supply`: at least `|X|` seen tiles fit some place of `X`;
* `spare`, if the viewer did not follow in `q`: at most as many seen tiles of
  `q` fit no place of `X` as there are places outside `X`.

The first is Hall's condition that the places can be filled by distinct
tiles. The second says that the seen tiles of `q` can all be used up, as they
must be when the viewer holds none. `exists_covering_iff` shows that the two
together suffice for one assignment that does both.

`mem_reachableSupports_iff_secondCounts` proves the test exact at all seven
capacity profiles, for every viewer.
-/

namespace Texas42

/-! ## Filling places and using up tiles -/

/-- The places of `P` can be filled by distinct tiles that fit and include
all of `Q` exactly when both counts allow it. -/
theorem exists_covering_iff {ι α : Type*} [DecidableEq ι] [Finite α]
    [DecidableEq α] [Nonempty α] (P : Finset ι) (t : ι → Finset α)
    (Q : Finset α) :
    (∃ f : ι → α, Set.InjOn f P ∧ (∀ i ∈ P, f i ∈ t i)
      ∧ ∀ d ∈ Q, ∃ i ∈ P, f i = d)
      ↔ (∀ X ⊆ P, X.card ≤ (X.biUnion t).card)
        ∧ ∀ X ⊆ P, (Q \ X.biUnion t).card ≤ (P \ X).card := by
  have := Fintype.ofFinite α
  constructor
  · rintro ⟨f, hf, ht, hQ⟩
    refine ⟨fun X hX => ?_, fun X hX => ?_⟩
    · rw [← Finset.card_image_of_injOn (hf.mono (Finset.coe_subset.mpr hX))]
      refine Finset.card_le_card fun d hd => ?_
      obtain ⟨i, hi, rfl⟩ := Finset.mem_image.mp hd
      exact Finset.mem_biUnion.mpr ⟨i, hi, ht i (hX hi)⟩
    · refine (Finset.card_le_card fun d hd => ?_).trans
        (Finset.card_image_le (f := f))
      obtain ⟨hd, hn⟩ := Finset.mem_sdiff.mp hd
      obtain ⟨i, hi, rfl⟩ := hQ d hd
      exact Finset.mem_image_of_mem _ (Finset.mem_sdiff.mpr ⟨hi, fun h =>
        hn (Finset.mem_biUnion.mpr ⟨i, h, ht i hi⟩)⟩)
  · rintro ⟨h1, h2⟩
    have hP : P.card ≤ Fintype.card α :=
      (h1 P subset_rfl).trans (Finset.card_le_univ _)
    -- one more place for every other tile, which takes no tile of `Q`
    let u : P ⊕ Fin (Fintype.card α - P.card) → Finset α :=
      Sum.elim (fun i => t i) fun _ => Qᶜ
    obtain ⟨g, hg, hgu⟩ :=
        (Finset.all_card_le_biUnion_card_iff_exists_injective u).mp (by
      intro Y
      obtain ⟨X, hX, hXc, hXu⟩ : ∃ X ⊆ P, X.card = Y.toLeft.card
          ∧ X.biUnion t = Y.toLeft.biUnion fun i => t i := by
        refine ⟨Y.toLeft.map (Function.Embedding.subtype _), fun i hi => ?_,
          Finset.card_map _, by ext; simp⟩
        obtain ⟨j, -, rfl⟩ := Finset.mem_map.mp hi
        exact j.2
      have hY := Finset.card_toLeft_add_card_toRight (u := Y)
      have hsub : X.biUnion t ⊆ Y.biUnion u := by
        rw [hXu]
        intro d hd
        obtain ⟨i, hi, hd⟩ := Finset.mem_biUnion.mp hd
        exact Finset.mem_biUnion.mpr ⟨.inl i, Finset.mem_toLeft.mp hi, hd⟩
      rcases Y.toRight.eq_empty_or_nonempty with h0 | ⟨j, hj⟩
      · rw [h0, Finset.card_empty] at hY
        have := h1 X hX
        have := Finset.card_le_card hsub
        omega
      · have hc : (Q \ X.biUnion t)ᶜ ⊆ Y.biUnion u := by
          intro d hd
          by_cases hdX : d ∈ X.biUnion t
          · exact hsub hdX
          · refine Finset.mem_biUnion.mpr
              ⟨.inr j, Finset.mem_toRight.mp hj, Finset.mem_compl.mpr ?_⟩
            exact fun hQ => Finset.mem_compl.mp hd
              (Finset.mem_sdiff.mpr ⟨hQ, hdX⟩)
        have := Finset.card_le_card hc
        rw [Finset.card_compl] at this
        have := h2 X hX
        rw [Finset.card_sdiff_of_subset hX] at this
        have := Finset.card_le_card hX
        have := Finset.card_le_univ Y.toRight
        rw [Fintype.card_fin] at this
        omega)
    have hgs : Function.Surjective g :=
      ((Fintype.bijective_iff_injective_and_card g).mpr ⟨hg, by
        simp only [Fintype.card_sum, Fintype.card_coe, Fintype.card_fin]
        omega⟩).2
    refine ⟨fun i => if hi : i ∈ P then g (.inl ⟨i, hi⟩)
      else Classical.arbitrary α, fun i hi j hj hij => ?_, fun i hi => ?_,
      fun d hd => ?_⟩
    · have hi := Finset.mem_coe.mp hi
      have hj := Finset.mem_coe.mp hj
      simp only [dif_pos hi, dif_pos hj] at hij
      exact congrArg Subtype.val (Sum.inl_injective (hg hij))
    · simp only [dif_pos hi]
      exact hgu (.inl ⟨i, hi⟩)
    · obtain ⟨i | j, rfl⟩ := hgs d
      · exact ⟨i, i.2, by simp⟩
      · exact absurd hd (Finset.mem_compl.mp (hgu (.inr j)))

/-! ## The test -/

/-- The plays of the two tricks. A seat that neither followed nor won is
left out when the winner ruffed: a tile for it is never lacking. So is the
viewer's answer in the second trick, unless it led. -/
def places (F : Finset Seat) (S : Finset (Fin 3)) (w : Seat) :
    Finset (Seat ⊕ Seat) :=
  (if w ∈ F then Finset.univ else insert w F).disjSum (namedSeats S w)

/-- The tiles that fit a place: `.inl s` is what seat `s` played to the first
trick, `.inr s` what it played to the second. -/
def fit (δ : Declaration) (q : Suit) (F : Finset Seat) (w ℓ : Seat) (r : Suit)
    (R : Finset Seat) : Seat ⊕ Seat → Finset Domino
  | .inl s =>
      if s = ℓ then δ.leadFiber q
      else if s ∈ F then δ.effSuit q
      else if s = w then δ.effSuit .called
      else (δ.effSuit q ∪ δ.effSuit .called)ᶜ
  | .inr s =>
      (if s = w then δ.leadFiber r
        else if s ∈ R then (δ.effSuit r)ᶜ else δ.effSuit r)
        \ if s ∈ F then ∅ else δ.effSuit q

/-- Suit `q` was led by `ℓ`, the seats of `F` followed, `w` won and led `r`,
and of the hidden seats `S` that have played since, those of `R` did not
follow. No tile is named. -/
structure SecondCounts (U : Finset Domino) (δ : Declaration) (q : Suit)
    (F : Finset Seat) (S : Finset (Fin 3)) (w ℓ : Seat) (r : Suit)
    (R : Finset Seat) : Prop where
  /-- The seats of `S` are those whose turn has come. -/
  turn : ∃ n ≤ 4, 0 < n ∧ ∀ i : Fin 3, i ∈ S ↔ (i.succ - w).val < n
  leader : ℓ ∈ F
  answered : R ⊆ (S.image Fin.succ).erase w
  /-- A trump lead cannot be ruffed. -/
  ruff : w ∉ F → q ≠ .called
  /-- Enough seen tiles for every set of places. -/
  supply : ∀ X ⊆ places F S w,
    X.card ≤ (X.biUnion fun p => fit δ q F w ℓ r R p \ U).card
  /-- If the viewer did not follow, room for every seen tile of `q`. -/
  spare : 0 ∉ F → ∀ X ⊆ places F S w,
    ((δ.effSuit q \ U) \ X.biUnion fun p => fit δ q F w ℓ r R p \ U).card
      ≤ (places F S w \ X).card

/-- What the two tricks have shown. -/
def shownVoids (q : Suit) (F : Finset Seat) (r : Suit) (R : Finset Seat)
    (i : Fin 3) : Finset Suit :=
  (if i.succ ∈ F then ∅ else {q}) ∪ if i.succ ∈ R then {r} else ∅

/-- The test by counts, when the hidden seats of `S` have played to the
second trick. It reads only the support. -/
def SupportNF.SecondCounts (N : SupportNF (Fin 3) Domino)
    (S : Finset (Fin 3)) : Prop :=
  ∃ δ q F w ℓ r R, Texas42.SecondCounts N.decode.pool δ q F S w ℓ r R
    ∧ (voidCells (midCap S) N.decode.pool δ (shownVoids q F r R)).Feasible
    ∧ (voidCells (midCap S) N.decode.pool δ (shownVoids q F r R)).compile = N

private theorem trickVoids_eq {δ : Declaration} {q r : Suit}
    {F R : Finset Seat} {S : Finset (Fin 3)} {w : Seat} {b : Seat → Domino}
    (hr : δ.ledSuit (b w) = r)
    (hR : ∀ i : Fin 3, i.succ ∈ R ↔ i ∈ S ∧ ¬ δ.effMem (b i.succ) r) :
    trickVoids δ q F S w b = shownVoids q F r R := by
  funext i
  unfold trickVoids shownVoids
  rw [hr]
  exact congrArg _ (if_congr (hR i).symm rfl rfl)

/-! ## Counts from tiles -/

private instance : Nonempty Domino :=
  Fintype.card_pos_iff.mp (by rw [Domino.card_domino]; omega)

private theorem exists_injOn {ι α : Type*} [Nonempty α]
    {A : Finset ι} {B : Finset α} (h : A.card ≤ B.card) :
    ∃ f : ι → α, Set.InjOn f A ∧ ∀ i ∈ A, f i ∈ B := by
  classical
  obtain ⟨e⟩ : Nonempty (A ↪ B) :=
    Function.Embedding.nonempty_of_card_le (by simpa using h)
  refine ⟨fun i => if hi : i ∈ A then e ⟨i, hi⟩ else Classical.arbitrary α,
    fun i hi j hj hij => ?_, fun i hi => ?_⟩
  · have hi := Finset.mem_coe.mp hi
    have hj := Finset.mem_coe.mp hj
    simp only [dif_pos hi, dif_pos hj] at hij
    exact congrArg Subtype.val (e.injective (Subtype.ext hij))
  · simp only [dif_pos hi]
    exact (e ⟨i, hi⟩).2

/-- Named tiles satisfy the counts. -/
theorem SecondTrick.exists_secondCounts {U : Finset Domino} {δ : Declaration}
    {q : Suit} {F : Finset Seat} {S : Finset (Fin 3)} {w : Seat}
    {b : Seat → Domino} (hT : SecondTrick U δ q F S w b) :
    ∃ ℓ r R, SecondCounts U δ q F S w ℓ r R
      ∧ trickVoids δ q F S w b = shownVoids q F r R := by
  obtain ⟨hturn, hseen, hbinj, hkept, ⟨c, hc⟩, hsup, hsp, hunb, hruf⟩ := hT
  have hUW : U ⊆ besides U S w b := Finset.subset_union_left
  have hbW : ∀ s ∈ namedSeats S w, b s ∈ besides U S w b := fun s hs =>
    Finset.mem_union_right _ (Finset.mem_image_of_mem _ hs)
  have hWb : ∀ d ∈ besides U S w b, d ∉ U → ∃ s ∈ namedSeats S w, b s = d :=
    fun d hd hU => Finset.mem_image.mp ((Finset.mem_union.mp hd).resolve_left hU)
  generalize besides U S w b = W at *
  obtain ⟨hcq, hcW⟩ := Finset.mem_sdiff.mp hc
  have hcA : c ∈ δ.effSuit q \ W := Finset.mem_sdiff.mpr
    ⟨Declaration.mem_effSuit.mpr
      (Declaration.mem_leadFiber.mp hcq ▸ δ.effMem_ledSuit c), hcW⟩
  obtain ⟨ℓ, hℓ⟩ : F.Nonempty := by
    by_contra h
    rw [Finset.not_nonempty_iff_eq_empty] at h
    have h1 := hsp (by simp [h])
    rw [h, Finset.card_empty] at h1
    exact absurd (Finset.card_pos.mpr ⟨c, hcA⟩) (by omega)
  -- tiles for the first trick
  obtain ⟨a, haℓ, haF, haFi, haw, haZ, haZi⟩ : ∃ a : Seat → Domino, a ℓ = c
      ∧ (∀ s ∈ F, a s ∈ δ.effSuit q \ W) ∧ Set.InjOn a F
      ∧ (w ∉ F → a w ∈ δ.effSuit .called \ W)
      ∧ (w ∈ F → ∀ s ∉ F, a s ∈ (Wᶜ \ δ.effSuit q) \ δ.effSuit .called)
      ∧ (w ∈ F → ∀ s ∉ F, ∀ s' ∉ F, a s = a s' → s = s') := by
    obtain ⟨g, hgi, hg⟩ := exists_injOn (A := F.erase ℓ)
      (B := (δ.effSuit q \ W).erase c) (by
        rw [Finset.card_erase_of_mem hℓ, Finset.card_erase_of_mem hcA]
        omega)
    obtain ⟨h, hh⟩ : ∃ h : Seat → Domino,
        (w ∉ F → h w ∈ δ.effSuit .called \ W)
        ∧ (w ∈ F → ∀ s ∉ F, h s ∈ (Wᶜ \ δ.effSuit q) \ δ.effSuit .called)
        ∧ (w ∈ F → ∀ s ∉ F, ∀ s' ∉ F, h s = h s' → s = s') := by
      by_cases hw : w ∈ F
      · obtain ⟨h, hi, hh⟩ := exists_injOn (hunb hw)
        exact ⟨h, fun h' => absurd hw h',
          fun _ s hs => hh s (Finset.mem_compl.mpr hs),
          fun _ s hs s' hs' he => hi (by simpa using hs) (by simpa using hs') he⟩
      · obtain ⟨-, x, hx⟩ := hruf hw
        exact ⟨fun _ => x, fun _ => hx, fun h => absurd h hw,
          fun h => absurd h hw⟩
    have hne : ∀ s ∉ F, s ≠ ℓ := fun s hs h => hs (h ▸ hℓ)
    refine ⟨fun s => if s = ℓ then c else if s ∈ F then g s else h s,
      if_pos rfl, fun s hs => ?_, fun s hs s' hs' he => ?_, fun hw => ?_,
      fun hw s hs => ?_, fun hw s hs s' hs' he => ?_⟩
    · by_cases hsℓ : s = ℓ
      · simpa [hsℓ] using hcA
      · simp only [if_neg hsℓ, if_pos hs]
        exact Finset.mem_of_mem_erase (hg s (Finset.mem_erase.mpr ⟨hsℓ, hs⟩))
    · have hs := Finset.mem_coe.mp hs
      have hs' := Finset.mem_coe.mp hs'
      simp only [if_pos hs, if_pos hs'] at he
      split_ifs at he with h1 h2 h2
      · rw [h1, h2]
      · exact absurd he.symm (Finset.ne_of_mem_erase
          (hg s' (Finset.mem_erase.mpr ⟨h2, hs'⟩)))
      · exact absurd he (Finset.ne_of_mem_erase
          (hg s (Finset.mem_erase.mpr ⟨h1, hs⟩)))
      · exact hgi (Finset.mem_coe.mpr (Finset.mem_erase.mpr ⟨h1, hs⟩))
          (Finset.mem_coe.mpr (Finset.mem_erase.mpr ⟨h2, hs'⟩)) he
    · simp only [if_neg (hne w hw), if_neg hw]
      exact hh.1 hw
    · simp only [if_neg (hne s hs), if_neg hs]
      exact hh.2.1 hw s hs
    · simp only [if_neg (hne s hs), if_neg hs, if_neg (hne s' hs'),
        if_neg hs'] at he
      exact hh.2.2 hw s hs s' hs' he
  have hin : ∀ s, .inl s ∈ places F S w ↔ w ∈ F ∨ s = w ∨ s ∈ F := by
    intro s
    unfold places
    rw [Finset.inl_mem_disjSum]
    split_ifs with h <;> simp [h]
  have hinr : ∀ s, .inr s ∈ places F S w ↔ s ∈ namedSeats S w := fun s =>
    Finset.inr_mem_disjSum
  have hout : ∀ s, .inl s ∈ places F S w → s ∉ F → a s ∉ δ.effSuit q := by
    intro s hs hF h
    by_cases hw : w ∈ F
    · exact (Finset.mem_sdiff.mp (Finset.mem_sdiff.mp (haZ hw s hF)).1).2 h
    · obtain rfl : s = w := by simpa [hw, hF] using (hin s).mp hs
      exact not_called _ _ _ (hruf hw).1 (Declaration.mem_effSuit.mp h)
        (Declaration.mem_effSuit.mp (Finset.mem_sdiff.mp (haw hw)).1)
  have haW : ∀ s, .inl s ∈ places F S w → a s ∉ W := by
    intro s hs
    by_cases hF : s ∈ F
    · exact (Finset.mem_sdiff.mp (haF s hF)).2
    · by_cases hw : w ∈ F
      · exact Finset.mem_compl.mp (Finset.mem_sdiff.mp
          (Finset.mem_sdiff.mp (haZ hw s hF)).1).1
      · obtain rfl : s = w := by simpa [hw, hF] using (hin s).mp hs
        exact (Finset.mem_sdiff.mp (haw hw)).2
  obtain ⟨R, hR⟩ : ∃ R, R = (S.image Fin.succ).filter
      fun s => ¬ δ.effMem (b s) (δ.ledSuit (b w)) := ⟨_, rfl⟩
  have hmR : ∀ s, s ∈ R ↔ s ∈ S.image Fin.succ
      ∧ ¬ δ.effMem (b s) (δ.ledSuit (b w)) := fun s => by
    rw [hR, Finset.mem_filter]
  have key := (exists_covering_iff (places F S w)
    (fun p => fit δ q F w ℓ (δ.ledSuit (b w)) R p \ U)
    (if 0 ∈ F then ∅ else δ.effSuit q \ U)).mp ⟨Sum.elim a b, ?_, ?_, ?_⟩
  · refine ⟨ℓ, δ.ledSuit (b w), R, ⟨hturn, hℓ, fun s hs => ?_,
      fun hw => (hruf hw).1, key.1, fun h0 => ?_⟩,
      trickVoids_eq rfl fun i => ?_⟩
    · obtain ⟨h1, h2⟩ := (hmR s).mp hs
      exact Finset.mem_erase.mpr
        ⟨fun h => h2 (h ▸ δ.effMem_ledSuit _), h1⟩
    · simpa only [if_neg h0] using key.2
    · rw [hmR]
      simp
  · rintro (s | s) hs (s' | s') hs' he
    · have hs := Finset.mem_coe.mp hs
      have hs' := Finset.mem_coe.mp hs'
      change a s = a s' at he
      by_cases h : s ∈ F <;> by_cases h' : s' ∈ F
      · exact congrArg _ (haFi h h' he)
      · exact absurd (he ▸ (Finset.mem_sdiff.mp (haF s h)).1) (hout s' hs' h')
      · exact absurd (he ▸ (Finset.mem_sdiff.mp (haF s' h')).1) (hout s hs h)
      · by_cases hw : w ∈ F
        · exact congrArg _ (haZi hw s h s' h' he)
        · have h1 : s = w := by simpa [hw, h] using (hin s).mp hs
          have h2 : s' = w := by simpa [hw, h'] using (hin s').mp hs'
          rw [h1, h2]
    · exact absurd ((show a s = b s' from he) ▸ hbW s' ((hinr s').mp hs'))
        (haW s hs)
    · exact absurd ((show b s = a s' from he) ▸ hbW s ((hinr s).mp hs))
        (haW s' hs')
    · exact congrArg _ (hbinj s ((hinr s).mp hs) s' ((hinr s').mp hs') he)
  · rintro (s | s) hs
    · refine Finset.mem_sdiff.mpr ⟨?_, fun h => haW s hs (hUW h)⟩
      change a s ∈ if s = ℓ then _ else _
      split_ifs with h1 h2 h3
      · rw [h1, haℓ]
        exact hcq
      · exact (Finset.mem_sdiff.mp (haF s h2)).1
      · subst h3
        exact (Finset.mem_sdiff.mp (haw h2)).1
      · have hw : w ∈ F := by simpa [h2, h3] using (hin s).mp hs
        have := haZ hw s h2
        simp only [Finset.mem_sdiff, Finset.mem_compl] at this
        simp [this]
    · have hs := (hinr s).mp hs
      refine Finset.mem_sdiff.mpr ⟨Finset.mem_sdiff.mpr ⟨?_, ?_⟩, hseen s hs⟩
      · change b s ∈ _
        split_ifs with h1 h2
        · rw [h1]
          exact Declaration.mem_leadFiber.mpr rfl
        · exact Finset.mem_compl.mpr fun h =>
            ((hmR s).mp h2).2 (Declaration.mem_effSuit.mp h)
        · have : s ∈ S.image Fin.succ := (Finset.mem_insert.mp hs).resolve_left h1
          by_contra h
          exact h2 ((hmR s).mpr
            ⟨this, fun h' => h (Declaration.mem_effSuit.mpr h')⟩)
      · change b s ∉ _
        split_ifs with h1
        · exact Finset.notMem_empty _
        · exact fun h => hkept s hs h1 (Declaration.mem_effSuit.mp h)
  · intro d hd
    split_ifs at hd with h0
    · exact absurd hd (Finset.notMem_empty _)
    obtain ⟨hdq, hdU⟩ := Finset.mem_sdiff.mp hd
    by_cases hdW : d ∈ W
    · obtain ⟨s, hs, rfl⟩ := hWb d hdW hdU
      exact ⟨.inr s, (hinr s).mpr hs, rfl⟩
    · have himg : F.image a = δ.effSuit q \ W :=
        Finset.eq_of_subset_of_card_le (fun e he => by
          obtain ⟨s, hs, rfl⟩ := Finset.mem_image.mp he
          exact haF s hs) (by
          rw [Finset.card_image_of_injOn haFi]
          exact hsp h0)
      obtain ⟨s, hs, rfl⟩ := Finset.mem_image.mp
        (himg ▸ Finset.mem_sdiff.mpr ⟨hdq, hdW⟩)
      exact ⟨.inl s, (hin s).mpr (Or.inr (Or.inr hs)), rfl⟩

/-! ## Tiles from counts -/

/-- When the counts hold there are tiles to name. -/
theorem SecondCounts.exists_secondTrick {U : Finset Domino} {δ : Declaration}
    {q : Suit} {F : Finset Seat} {S : Finset (Fin 3)} {w ℓ : Seat} {r : Suit}
    {R : Finset Seat} (hN : SecondCounts U δ q F S w ℓ r R) :
    ∃ b, SecondTrick U δ q F S w b
      ∧ trickVoids δ q F S w b = shownVoids q F r R := by
  obtain ⟨hturn, hℓ, hR, hruf, hsup, hsp⟩ := hN
  obtain ⟨f, hfi, hf, hfQ⟩ := (exists_covering_iff (places F S w)
    (fun p => fit δ q F w ℓ r R p \ U)
    (if 0 ∈ F then ∅ else δ.effSuit q \ U)).mpr ⟨hsup, fun X hX => by
      split_ifs with h0
      · simp
      · exact hsp h0 X hX⟩
  have hin : ∀ s, .inl s ∈ places F S w ↔ w ∈ F ∨ s = w ∨ s ∈ F := by
    intro s
    unfold places
    rw [Finset.inl_mem_disjSum]
    split_ifs with h <;> simp [h]
  have hinr : ∀ s, .inr s ∈ places F S w ↔ s ∈ namedSeats S w := fun s =>
    Finset.inr_mem_disjSum
  have hwn : w ∈ namedSeats S w := Finset.mem_insert_self _ _
  have hne : ∀ s ∉ F, s ≠ ℓ := fun s hs h => hs (h ▸ hℓ)
  have hfW : ∀ s, .inl s ∈ places F S w →
      f (.inl s) ∉ besides U S w fun s => f (.inr s) := fun s hs =>
    notMem_besides.mpr ⟨(Finset.mem_sdiff.mp (hf _ hs)).2, fun s' hs' he =>
      Sum.inr_ne_inl (hfi ((hinr s').mpr hs') hs he)⟩
  have h1 : ∀ s, .inl s ∈ places F S w → f (.inl s) ∈ if s = ℓ then
      δ.leadFiber q else if s ∈ F then δ.effSuit q else if s = w then
      δ.effSuit .called else (δ.effSuit q ∪ δ.effSuit .called)ᶜ :=
    fun s hs => (Finset.mem_sdiff.mp (hf _ hs)).1
  have h2 : ∀ s ∈ namedSeats S w, f (.inr s) ∈ (if s = w then δ.leadFiber r
      else if s ∈ R then (δ.effSuit r)ᶜ else δ.effSuit r)
        \ if s ∈ F then ∅ else δ.effSuit q := fun s hs =>
    (Finset.mem_sdiff.mp (hf _ ((hinr s).mpr hs))).1
  have hFq : ∀ s ∈ F, f (.inl s) ∈ δ.effSuit q := by
    intro s hs
    have := h1 s ((hin s).mpr (Or.inr (Or.inr hs)))
    split_ifs at this
    · exact Declaration.mem_effSuit.mpr
        (Declaration.mem_leadFiber.mp this ▸ δ.effMem_ledSuit _)
    · exact this
  have hFi : ∀ s s', .inl s ∈ places F S w → .inl s' ∈ places F S w →
      f (.inl s) = f (.inl s') → s = s' := fun s s' hs hs' he =>
    Sum.inl_injective (hfi hs hs' he)
  have hr : δ.ledSuit (f (.inr w)) = r := by
    have := (Finset.mem_sdiff.mp (h2 w hwn)).1
    rw [if_pos rfl] at this
    exact Declaration.mem_leadFiber.mp this
  refine ⟨fun s => f (.inr s), ⟨hturn, fun s hs =>
      (Finset.mem_sdiff.mp (hf _ ((hinr s).mpr hs))).2,
      fun s hs s' hs' he => Sum.inr_injective
        (hfi ((hinr s).mpr hs) ((hinr s').mpr hs') he),
      fun s hs hF h => ?_, ⟨f (.inl ℓ), ?_⟩, ?_, fun h0 => ?_, fun hw => ?_,
      fun hw => ⟨hruf hw, f (.inl w), ?_⟩⟩, trickVoids_eq hr fun i => ?_⟩
  · have := (Finset.mem_sdiff.mp (h2 s hs)).2
    rw [if_neg hF] at this
    exact this (Declaration.mem_effSuit.mpr h)
  · have hp := (hin ℓ).mpr (Or.inr (Or.inr hℓ))
    have := h1 ℓ hp
    rw [if_pos rfl] at this
    exact Finset.mem_sdiff.mpr ⟨this, hfW ℓ hp⟩
  · rw [← Finset.card_image_of_injOn (s := F) (f := fun s => f (.inl s))
      fun s hs s' hs' he => hFi s s' ((hin s).mpr (Or.inr (Or.inr hs)))
        ((hin s').mpr (Or.inr (Or.inr hs'))) he]
    refine Finset.card_le_card fun d hd => ?_
    obtain ⟨s, hs, rfl⟩ := Finset.mem_image.mp hd
    exact Finset.mem_sdiff.mpr
      ⟨hFq s hs, hfW s ((hin s).mpr (Or.inr (Or.inr hs)))⟩
  · refine (Finset.card_le_card fun d hd => ?_).trans
      (Finset.card_image_le (s := F) (f := fun s => f (.inl s)))
    obtain ⟨hdq, hdW⟩ := Finset.mem_sdiff.mp hd
    obtain ⟨hdU, hdb⟩ := notMem_besides.mp hdW
    obtain ⟨s | s, hs, rfl⟩ := hfQ d (by
      rw [if_neg h0]
      exact Finset.mem_sdiff.mpr ⟨hdq, hdU⟩)
    · refine Finset.mem_image_of_mem (fun s => f (.inl s)) ?_
      by_contra hF
      have := h1 s hs
      rw [if_neg (hne s hF), if_neg hF] at this
      split_ifs at this with hsw
      · subst hsw
        exact not_called _ _ _ (hruf hF) (Declaration.mem_effSuit.mp hdq)
          (Declaration.mem_effSuit.mp this)
      · exact Finset.mem_compl.mp this (Finset.mem_union_left _ hdq)
    · exact absurd rfl (hdb s ((hinr s).mp hs))
  · have hp : ∀ s, .inl s ∈ places F S w := fun s => (hin s).mpr (Or.inl hw)
    rw [← Finset.card_image_of_injOn (s := Fᶜ) (f := fun s => f (.inl s))
      fun s _ s' _ he => hFi s s' (hp s) (hp s') he]
    refine Finset.card_le_card fun d hd => ?_
    obtain ⟨s, hs, rfl⟩ := Finset.mem_image.mp hd
    have hF := Finset.mem_compl.mp hs
    have := h1 s (hp s)
    rw [if_neg (hne s hF), if_neg hF, if_neg fun h : s = w => hF (h ▸ hw),
      Finset.mem_compl, Finset.mem_union, not_or] at this
    exact Finset.mem_sdiff.mpr ⟨Finset.mem_sdiff.mpr
      ⟨Finset.mem_compl.mpr (hfW s (hp s)), this.1⟩, this.2⟩
  · have hp := (hin w).mpr (Or.inr (Or.inl rfl))
    have := h1 w hp
    rw [if_neg (hne w hw), if_neg hw, if_pos rfl] at this
    exact Finset.mem_sdiff.mpr ⟨this, hfW w hp⟩
  · constructor
    · intro hi
      obtain ⟨hiw, hS⟩ := Finset.mem_erase.mp (hR hi)
      have := (Finset.mem_sdiff.mp
        (h2 _ (Finset.mem_insert_of_mem hS))).1
      rw [if_neg hiw, if_pos hi] at this
      exact ⟨by simpa using hS, fun h => Finset.mem_compl.mp this
        (Declaration.mem_effSuit.mpr h)⟩
    · rintro ⟨hS, hn⟩
      by_contra hi
      have := (Finset.mem_sdiff.mp (h2 _ (succ_mem_namedSeats hS))).1
      rw [if_neg hi] at this
      split_ifs at this with hiw
      · exact hn (Declaration.mem_leadFiber.mp this ▸ δ.effMem_ledSuit _)
      · exact hn (Declaration.mem_effSuit.mp this)

/-! ## The theorem -/

/-- Counting decides what naming tiles decides. -/
theorem SupportNF.secondTrick_iff_secondCounts {N : SupportNF (Fin 3) Domino}
    {S : Finset (Fin 3)} : N.SecondTrick S ↔ N.SecondCounts S := by
  constructor
  · rintro ⟨δ, q, F, w, b, hT, hC⟩
    obtain ⟨ℓ, r, R, hN, hv⟩ := hT.exists_secondCounts
    exact ⟨δ, q, F, w, ℓ, r, R, hN, hv ▸ hC⟩
  · rintro ⟨δ, q, F, w, ℓ, r, R, hN, hC⟩
    obtain ⟨b, hT, hv⟩ := hN.exists_secondTrick
    exact ⟨δ, q, F, w, b, hT, hv.symm ▸ hC⟩

/-- OPEN-12 through the second trick, with no tile named: when each hidden
seat has played one tile, or two if it belongs to `S`, `SecondCounts` decides
reachability, for every viewer. -/
theorem mem_reachableSupports_iff_secondCounts {m : Seat}
    {S : Finset (Fin 3)} (hS : S.Nonempty) {N : SupportNF (Fin 3) Domino}
    (hk : N.decode.cap = midCap S) :
    N ∈ reachableSupports m ↔ N.SecondCounts S :=
  (mem_reachableSupports_iff_secondTrick hS hk).trans
    N.secondTrick_iff_secondCounts

end Texas42
