import Zora.Bellman

/-!
# Focal policy grammars and residual response regions

This module proves theorem-ledger rows ZR-T49--T50.  A grammar is an explicitly
nonempty subset of the focal action type.  Its pure response range embeds in the
full focal range.  The omitted response region is defined exactly by the
complementary actions, giving both an exact range cover and a residual support
upper theorem.
-/

namespace Zora

namespace ResponseTree

/-- An explicitly nonempty grammar of focal actions.  Empty grammars do not
have an exact finite maximum and are excluded at the trust surface. -/
structure FocalGrammar (Action : Type*) [Fintype Action] [DecidableEq Action]
    where
  actions : Finset Action
  nonempty : actions.Nonempty

namespace FocalGrammar

variable {Action : Type*} [Fintype Action] [DecidableEq Action]

/-- The action subtype admitted by a focal grammar. -/
def ActionType (G : FocalGrammar Action) := {a : Action // a ∈ G.actions}

instance (G : FocalGrammar Action) : DecidableEq G.ActionType :=
  Subtype.instDecidableEq

instance (G : FocalGrammar Action) : Fintype G.ActionType :=
  Subtype.fintype _

instance (G : FocalGrammar Action) : Nonempty G.ActionType :=
  ⟨⟨G.nonempty.choose, G.nonempty.choose_spec⟩⟩

end FocalGrammar

variable {Ξ Action : Type*} [Fintype Ξ] [DecidableEq Ξ]
variable [Fintype Action] [DecidableEq Action] [Nonempty Action]

/-- The focal response system after restricting the available actions to a
grammar. -/
def grammarSystem (live : Finset Ξ) (Policy : Action → Type*)
    (child : (a : Action) → ResponseSystem Ξ (Policy a))
    (G : FocalGrammar Action) :
    ResponseSystem Ξ (FocalPolicy fun a : G.ActionType ↦ Policy a.1) :=
  focalSystem live (fun a : G.ActionType ↦ Policy a.1)
    (fun a ↦ child a.1)

/-- **ZR-T49 (pure-response form).** Grammar restriction produces an inner
pure response set: every grammar response is a full focal response. -/
theorem grammar_response_range_subset (live : Finset Ξ)
    (Policy : Action → Type*)
    (child : (a : Action) → ResponseSystem Ξ (Policy a))
    (G : FocalGrammar Action) :
    Set.range (grammarSystem live Policy child G).response ⊆
      Set.range (focalSystem live Policy child).response := by
  rintro v ⟨⟨a, policy⟩, hv⟩
  exact ⟨⟨a.1, policy⟩, hv⟩

/-- **ZR-T49 (support form).** Restricting a focal node to a nonempty action
grammar cannot increase its exact support value. -/
theorem grammar_bestValue_le (μ : FinWeight Ξ) (live : Finset Ξ)
    (Policy : Action → Type*) [∀ a, Fintype (Policy a)]
    [∀ a, DecidableEq (Policy a)] [∀ a, Nonempty (Policy a)]
    (child : (a : Action) → ResponseSystem Ξ (Policy a))
    (G : FocalGrammar Action) :
    (grammarSystem live Policy child G).bestValue μ ≤
      (focalSystem live Policy child).bestValue μ := by
  classical
  obtain ⟨⟨a, policy⟩, hbest⟩ :=
    (grammarSystem live Policy child G).exists_weightedValue_eq_bestValue μ
  rw [← hbest]
  have hvalue :
      (grammarSystem live Policy child G).weightedValue μ ⟨a, policy⟩ =
        (focalSystem live Policy child).weightedValue μ ⟨a.1, policy⟩ := by
    rfl
  rw [hvalue]
  exact (focalSystem live Policy child).weightedValue_le_bestValue μ
    ⟨a.1, policy⟩

/-- Pure focal responses omitted by a grammar.  This is a set, not an asserted
polytope: it is exactly the union of child response families for actions outside
the grammar. -/
def residualResponseSet (live : Finset Ξ) (Policy : Action → Type*)
    (child : (a : Action) → ResponseSystem Ξ (Policy a))
    (G : FocalGrammar Action) : Set (Ξ → ℚ) :=
  {v | ∃ a, a ∉ G.actions ∧
    ∃ policy : Policy a,
      v = maskedResponse live ((child a).response policy)}

/-- **ZR-T50 (exact residual cover).** The full focal pure-response set is the
union of the grammar response set and the precisely defined omitted region. -/
theorem focal_response_range_eq_grammar_union_residual (live : Finset Ξ)
    (Policy : Action → Type*)
    (child : (a : Action) → ResponseSystem Ξ (Policy a))
    (G : FocalGrammar Action) :
    Set.range (focalSystem live Policy child).response =
      Set.range (grammarSystem live Policy child G).response ∪
        residualResponseSet live Policy child G := by
  ext v
  constructor
  · intro hv
    obtain ⟨a, policy, hv⟩ :=
      (mem_focal_response_range_iff live Policy child v).mp hv
    by_cases ha : a ∈ G.actions
    · left
      refine ⟨⟨⟨a, ha⟩, policy⟩, ?_⟩
      exact hv.symm
    · right
      exact ⟨a, ha, policy, hv⟩
  · intro hv
    rcases hv with hgrammar | hresidual
    · exact grammar_response_range_subset live Policy child G hgrammar
    · obtain ⟨a, -, policy, hv⟩ := hresidual
      exact (mem_focal_response_range_iff live Policy child v).mpr
        ⟨a, policy, hv⟩

/-- **ZR-T50 (residual support upper).** If every omitted child policy is
bounded by `residualUpper`, the full focal value is bounded by the maximum of
the grammar value and that residual upper.  This theorem remains meaningful
when the omitted region is empty. -/
theorem focal_bestValue_le_max_grammar_residual (μ : FinWeight Ξ)
    (live : Finset Ξ) (Policy : Action → Type*)
    [∀ a, Fintype (Policy a)] [∀ a, DecidableEq (Policy a)]
    [∀ a, Nonempty (Policy a)]
    (child : (a : Action) → ResponseSystem Ξ (Policy a))
    (G : FocalGrammar Action) (residualUpper : ℚ)
    (hresidual : ∀ a, a ∉ G.actions → ∀ policy : Policy a,
      (child a).weightedValue (restrictWeight μ live) policy ≤ residualUpper) :
    (focalSystem live Policy child).bestValue μ ≤
      max ((grammarSystem live Policy child G).bestValue μ) residualUpper := by
  classical
  obtain ⟨⟨a, policy⟩, hbest⟩ :=
    (focalSystem live Policy child).exists_weightedValue_eq_bestValue μ
  rw [← hbest, focal_weightedValue]
  by_cases ha : a ∈ G.actions
  · let grammarPolicy :
        FocalPolicy (fun b : G.ActionType ↦ Policy b.1) :=
      ⟨⟨a, ha⟩, policy⟩
    have hvalue :
        (child a).weightedValue (restrictWeight μ live) policy =
          (grammarSystem live Policy child G).weightedValue μ grammarPolicy := by
      change (child a).weightedValue (restrictWeight μ live) policy =
        (focalSystem live (fun b : G.ActionType ↦ Policy b.1)
          (fun b ↦ child b.1)).weightedValue μ grammarPolicy
      exact (focal_weightedValue μ live
        (fun b : G.ActionType ↦ Policy b.1) (fun b ↦ child b.1)
        grammarPolicy).symm
    rw [hvalue]
    exact ((grammarSystem live Policy child G).weightedValue_le_bestValue μ
      grammarPolicy).trans (le_max_left _ _)
  · exact (hresidual a ha policy).trans (le_max_right _ _)

#print axioms grammar_response_range_subset
#print axioms grammar_bestValue_le
#print axioms focal_response_range_eq_grammar_union_residual
#print axioms focal_bestValue_le_max_grammar_residual

end ResponseTree

end Zora
