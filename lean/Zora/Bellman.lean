import Zora.ResponseTree

/-!
# Support-value Bellman algebra

This module proves theorem-ledger rows ZR-T44--T48 for the exact finite pure
response constructors in `Zora.ResponseTree`.  These are support/value results;
they do not claim the deferred convex-hull packaging.
-/

namespace Zora

namespace ResponseTree

variable {Ξ : Type*} [Fintype Ξ] [DecidableEq Ξ]

/-- Masking a response is equivalent, under the weighted dot product, to
restricting the weight to the same live atom set. -/
theorem sum_maskedResponse_eq_restrictWeight (μ : FinWeight Ξ)
    (live : Finset Ξ) (v : Ξ → ℚ) :
    (∑ ξ, μ.mass ξ * maskedResponse live v ξ) =
      ∑ ξ, (restrictWeight μ live).mass ξ * v ξ := by
  apply Finset.sum_congr rfl
  intro ξ _
  by_cases hξ : ξ ∈ live <;>
    simp [maskedResponse, restrictWeight, hξ]

/-- **ZR-T41/ZR-T46, terminal support form.** The best value at a terminal
node is its live-support weighted terminal reward. -/
theorem terminal_bestValue (μ : FinWeight Ξ) (live : Finset Ξ)
    (reward : Ξ → ℚ) :
    (terminalSystem live reward).bestValue μ =
      ∑ ξ, (restrictWeight μ live).mass ξ * reward ξ := by
  apply le_antisymm
  · obtain ⟨policy, hpolicy⟩ :=
      (terminalSystem live reward).exists_weightedValue_eq_bestValue μ
    rw [← hpolicy]
    exact le_of_eq (sum_maskedResponse_eq_restrictWeight μ live reward)
  · rw [← sum_maskedResponse_eq_restrictWeight μ live reward]
    exact (terminalSystem live reward).weightedValue_le_bestValue μ ()

/-- Weighted value of a focal composite policy is the corresponding child
value under the parent-live restricted weight. -/
theorem focal_weightedValue {Action : Type*} (μ : FinWeight Ξ)
    (live : Finset Ξ) (Policy : Action → Type*)
    (child : (a : Action) → ResponseSystem Ξ (Policy a))
    (ap : FocalPolicy Policy) :
    (focalSystem live Policy child).weightedValue μ ap =
      (child ap.1).weightedValue (restrictWeight μ live) ap.2 :=
  sum_maskedResponse_eq_restrictWeight μ live _

/-- Finite maximum of a rational-valued family. -/
def finiteMax {Index : Type*} [Fintype Index] [Nonempty Index]
    (f : Index → ℚ) : ℚ :=
  let values := Finset.univ.image f
  values.max' (Finset.univ_nonempty.image f)

/-- Every member of a finite nonempty family is below its `finiteMax`. -/
theorem le_finiteMax {Index : Type*} [Fintype Index] [Nonempty Index]
    (f : Index → ℚ) (i : Index) :
    f i ≤ finiteMax f := by
  unfold finiteMax
  apply Finset.le_max'
  exact Finset.mem_image.mpr ⟨i, Finset.mem_univ i, rfl⟩

/-- A pointwise upper bound bounds a finite maximum. -/
theorem finiteMax_le {Index : Type*} [Fintype Index] [Nonempty Index]
    (f : Index → ℚ) (c : ℚ) (h : ∀ i, f i ≤ c) :
    finiteMax f ≤ c := by
  unfold finiteMax
  apply Finset.max'_le
  intro y hy
  rcases Finset.mem_image.mp hy with ⟨i, -, rfl⟩
  exact h i

/-- A finite maximum is attained. -/
theorem exists_eq_finiteMax {Index : Type*} [Fintype Index] [Nonempty Index]
    (f : Index → ℚ) :
    ∃ i, f i = finiteMax f := by
  unfold finiteMax
  have hm := Finset.max'_mem (Finset.univ.image f)
    (Finset.univ_nonempty.image f)
  rcases Finset.mem_image.mp hm with ⟨i, -, hi⟩
  exact ⟨i, hi⟩

/-- Best child support value for a focal node. -/
def focalBellmanValue {Action : Type*} [Fintype Action] [Nonempty Action]
    (μ : FinWeight Ξ) (live : Finset Ξ) (Policy : Action → Type*)
    [∀ a, Fintype (Policy a)] [∀ a, DecidableEq (Policy a)]
    [∀ a, Nonempty (Policy a)]
    (child : (a : Action) → ResponseSystem Ξ (Policy a)) : ℚ :=
  finiteMax fun a ↦ (child a).bestValue (restrictWeight μ live)

/-- **ZR-T44/ZR-T46, focal support form.** A focal node selects one shared
action on its current information state, so its exact support value is the
maximum of the action-child support values. -/
theorem focal_bestValue {Action : Type*} [Fintype Action] [DecidableEq Action]
    [Nonempty Action] (μ : FinWeight Ξ) (live : Finset Ξ)
    (Policy : Action → Type*) [∀ a, Fintype (Policy a)]
    [∀ a, DecidableEq (Policy a)] [∀ a, Nonempty (Policy a)]
    (child : (a : Action) → ResponseSystem Ξ (Policy a)) :
    (focalSystem live Policy child).bestValue μ =
      focalBellmanValue μ live Policy child := by
  classical
  let a₀ : Action := Classical.choice (inferInstance : Nonempty Action)
  letI : Nonempty (FocalPolicy Policy) :=
    ⟨⟨a₀, Classical.choice (inferInstance : Nonempty (Policy a₀))⟩⟩
  apply le_antisymm
  · obtain ⟨ap, hap⟩ :=
      (focalSystem live Policy child).exists_weightedValue_eq_bestValue μ
    rw [← hap, focal_weightedValue]
    exact (child ap.1).weightedValue_le_bestValue (restrictWeight μ live) ap.2
      |>.trans (le_finiteMax
        (fun a ↦ (child a).bestValue (restrictWeight μ live)) ap.1)
  · unfold focalBellmanValue
    obtain ⟨a, ha⟩ := exists_eq_finiteMax
      (fun a ↦ (child a).bestValue (restrictWeight μ live))
    obtain ⟨policy, hpolicy⟩ :=
      (child a).exists_weightedValue_eq_bestValue (restrictWeight μ live)
    calc
      finiteMax (fun a ↦ (child a).bestValue (restrictWeight μ live)) =
          (child a).bestValue (restrictWeight μ live) := ha.symm
      _ = (child a).weightedValue (restrictWeight μ live) policy :=
        hpolicy.symm
      _ = (focalSystem live Policy child).weightedValue μ ⟨a, policy⟩ :=
        (focal_weightedValue μ live Policy child ⟨a, policy⟩).symm
      _ ≤ (focalSystem live Policy child).bestValue μ :=
        (focalSystem live Policy child).weightedValue_le_bestValue μ
          ⟨a, policy⟩

/-- A branchwise-pasted public policy's value is the sum of its independently
selected child-policy values on the disjoint observation blocks. -/
theorem public_weightedValue_eq_sum {Observation : Type*}
    [Fintype Observation] [DecidableEq Observation]
    (μ : FinWeight Ξ) (live : Finset Ξ) (obs : Ξ → Observation)
    (Policy : Observation → Type*)
    (child : (o : Observation) → ResponseSystem Ξ (Policy o))
    (select : PublicPolicy Policy) :
    (publicSystem live obs Policy child).weightedValue μ select =
      ∑ o, (child o).weightedValue (branchWeight μ live obs o) (select o) := by
  simp only [ResponseSystem.weightedValue]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro ξ _
  by_cases hξ : ξ ∈ live
  · simp [publicSystem, branchWeight, hξ]
  · simp [publicSystem, branchWeight, hξ]

/-- **ZR-T45/ZR-T46, public support form.** Because a public pure policy is a
dependent product of branch policies, its exact support value is the sum of
the independently optimized branch support values. -/
theorem public_bestValue {Observation : Type*}
    [Fintype Observation] [DecidableEq Observation]
    (μ : FinWeight Ξ) (live : Finset Ξ) (obs : Ξ → Observation)
    (Policy : Observation → Type*) [∀ o, Fintype (Policy o)]
    [∀ o, DecidableEq (Policy o)] [∀ o, Nonempty (Policy o)]
    (child : (o : Observation) → ResponseSystem Ξ (Policy o)) :
    (publicSystem live obs Policy child).bestValue μ =
      ∑ o, (child o).bestValue (branchWeight μ live obs o) := by
  classical
  apply le_antisymm
  · obtain ⟨select, hselect⟩ :=
      (publicSystem live obs Policy child).exists_weightedValue_eq_bestValue μ
    rw [← hselect, public_weightedValue_eq_sum]
    apply Finset.sum_le_sum
    intro o _
    exact (child o).weightedValue_le_bestValue
      (branchWeight μ live obs o) (select o)
  · have hexists : ∀ o, ∃ policy : Policy o,
        (child o).weightedValue (branchWeight μ live obs o) policy =
          (child o).bestValue (branchWeight μ live obs o) :=
      fun o ↦ (child o).exists_weightedValue_eq_bestValue
        (branchWeight μ live obs o)
    choose select hselect using hexists
    calc
      (∑ o, (child o).bestValue (branchWeight μ live obs o)) =
          ∑ o, (child o).weightedValue
            (branchWeight μ live obs o) (select o) := by
              apply Finset.sum_congr rfl
              intro o _
              exact (hselect o).symm
      _ = (publicSystem live obs Policy child).weightedValue μ select :=
        (public_weightedValue_eq_sum μ live obs Policy child select).symm
      _ ≤ (publicSystem live obs Policy child).bestValue μ :=
        (publicSystem live obs Policy child).weightedValue_le_bestValue μ select

/-- **ZR-T47.** Merge before max: one choice shared across all cells cannot
outperform independently maximizing each cell. -/
theorem finiteMax_sum_le_sum_finiteMax {Choice Cell : Type*}
    [Fintype Choice] [Nonempty Choice] [Fintype Cell]
    (f : Choice → Cell → ℚ) :
    finiteMax (fun x ↦ ∑ c, f x c) ≤
      ∑ c, finiteMax (fun x ↦ f x c) := by
  apply finiteMax_le
  intro x
  apply Finset.sum_le_sum
  intro c _
  exact le_finiteMax (fun y ↦ f y c) x

/-- Strict merge-before-max criterion, suitable for finite witness ZF-05: if
every shared choice is strictly below the independently optimized sum, then
the merge-before-max inequality is strict. -/
theorem finiteMax_sum_lt_sum_finiteMax {Choice Cell : Type*}
    [Fintype Choice] [Nonempty Choice] [Fintype Cell]
    (f : Choice → Cell → ℚ)
    (hstrict : ∀ x, (∑ c, f x c) < ∑ c, finiteMax (fun y ↦ f y c)) :
    finiteMax (fun x ↦ ∑ c, f x c) <
      ∑ c, finiteMax (fun x ↦ f x c) := by
  obtain ⟨x, hx⟩ := exists_eq_finiteMax (fun x ↦ ∑ c, f x c)
  rw [← hx]
  exact hstrict x

/-- The two-cell response table from finite witness ZF-05: each action succeeds
on exactly its matching cell. -/
def twoCellResponse (choice cell : Fin 2) : ℚ :=
  if choice = cell then 1 else 0

/-- Every shared action in ZF-05 has total response one. -/
theorem twoCellResponse_shared_sum (choice : Fin 2) :
    (∑ cell : Fin 2, twoCellResponse choice cell) = 1 := by
  fin_cases choice <;> norm_num [twoCellResponse, Fin.sum_univ_two]

/-- The best shared-action response in ZF-05 is one. -/
theorem twoCellResponse_shared_max :
    finiteMax (fun choice : Fin 2 ↦
      ∑ cell : Fin 2, twoCellResponse choice cell) = 1 := by
  apply le_antisymm
  · apply finiteMax_le
    intro choice
    exact le_of_eq (twoCellResponse_shared_sum choice)
  · simpa [twoCellResponse, Fin.sum_univ_two] using
      le_finiteMax
        (fun choice : Fin 2 ↦ ∑ cell : Fin 2, twoCellResponse choice cell)
        (0 : Fin 2)

/-- Independently optimizing either ZF-05 cell has value one. -/
theorem twoCellResponse_cell_max (cell : Fin 2) :
    finiteMax (fun choice : Fin 2 ↦ twoCellResponse choice cell) = 1 := by
  apply le_antisymm
  · apply finiteMax_le
    intro choice
    by_cases h : choice = cell <;> simp [twoCellResponse, h]
  · simpa [twoCellResponse] using
      le_finiteMax (fun choice : Fin 2 ↦ twoCellResponse choice cell) cell

/-- **ZR-T48 / ZF-05.** Merge-before-max can be strict: one shared action has
value one, while independently selecting an action in each of two cells has
value two. -/
theorem strict_merge_before_max_two_cells :
    finiteMax (fun choice : Fin 2 ↦
      ∑ cell : Fin 2, twoCellResponse choice cell) <
      ∑ cell : Fin 2,
        finiteMax (fun choice : Fin 2 ↦ twoCellResponse choice cell) := by
  rw [twoCellResponse_shared_max]
  simp [twoCellResponse_cell_max]

#print axioms terminal_bestValue
#print axioms focal_bestValue
#print axioms public_weightedValue_eq_sum
#print axioms public_bestValue
#print axioms finiteMax_sum_le_sum_finiteMax
#print axioms finiteMax_sum_lt_sum_finiteMax
#print axioms strict_merge_before_max_two_cells

end ResponseTree

end Zora
