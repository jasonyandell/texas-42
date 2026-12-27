import Mathlib.Tactic
import Zora.Revelation

/-!
# Revelation fixtures

Kernel-checked finite witnesses for packet fixtures ZF-01, ZF-03, and ZF-04.
-/

namespace Zora
namespace Fixtures
namespace Revelation

noncomputable section

private theorem bestValue_eq_of_all_le_of_eq
    {Ξ Policy : Type*} [Fintype Ξ] [Fintype Policy] [Nonempty Policy]
    (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ) (q : ℚ)
    (hall : ∀ ρ, S.weightedValue μ ρ ≤ q) (ρ : Policy)
    (hρ : S.weightedValue μ ρ = q) : S.bestValue μ = q := by
  apply le_antisymm
  · obtain ⟨a, ha⟩ := S.exists_weightedValue_eq_bestValue μ
    rw [← ha]
    exact hall a
  · rw [← hρ]
    exact S.weightedValue_le_bestValue μ ρ

private theorem atomwiseResponse_fin_two
    {Ξ : Type*} [Fintype Ξ] (S : ResponseSystem Ξ (Fin 2)) (ξ : Ξ) :
    S.atomwiseResponse ξ = max (S.response 0 ξ) (S.response 1 ξ) := by
  apply le_antisymm
  · unfold ResponseSystem.atomwiseResponse ResponseSystem.atomwiseValueSet
    apply Finset.max'_le
    intro y hy
    simp only [Finset.mem_image, Finset.mem_univ, true_and] at hy
    obtain ⟨ρ, rfl⟩ := hy
    fin_cases ρ <;> simp
  · exact max_le (S.response_le_atomwiseResponse 0 ξ)
      (S.response_le_atomwiseResponse 1 ξ)

def unitWeightTwo : FinWeight (Fin 2) where
  mass _ := 1
  nonneg _ := by norm_num

def unitWeightSquare : FinWeight (Fin 2 × Fin 2) where
  mass _ := 1
  nonneg _ := by norm_num

abbrev omegaPartition : FinPartition (Fin 2 × Fin 2) where
  Block := Fin 2
  fintypeBlock := inferInstance
  decEqBlock := inferInstance
  block := Prod.fst

abbrev thetaPartition : FinPartition (Fin 2 × Fin 2) where
  Block := Fin 2
  fintypeBlock := inferInstance
  decEqBlock := inferInstance
  block := Prod.snd

/-- The direct finite system obtained when an identity code is chosen separately
on every revealed block. -/
def identityBlockSystem {Ξ Policy : Type*} [Fintype Ξ] [Fintype Policy]
    (S : ResponseSystem Ξ Policy) (p : FinPartition Ξ) :
    ResponseSystem Ξ (p.Block → Policy) where
  response a ξ := S.response (a (p.block ξ)) ξ

private theorem revelationValue_identity_eq_blockBestValue
    {Ξ Policy : Type*} [Fintype Ξ] [Fintype Policy] [Nonempty Policy]
    (S : ResponseSystem Ξ Policy) (p : FinPartition Ξ) (μ : FinWeight Ξ) :
    S.revelationValue PolicySignature.identity p μ =
      (identityBlockSystem S p).bestValue μ := by
  apply le_antisymm
  · obtain ⟨a, ha⟩ :=
      (S.revelationSystem PolicySignature.identity p).exists_weightedValue_eq_bestValue μ
    unfold ResponseSystem.revelationValue
    rw [← ha]
    let a' : p.Block → Policy := fun b => (a b).1
    calc
      (S.revelationSystem PolicySignature.identity p).weightedValue μ a =
          (identityBlockSystem S p).weightedValue μ a' := by
        apply Finset.sum_congr rfl
        intro ξ _
        change μ.mass ξ * S.envelope PolicySignature.identity (a (p.block ξ)) ξ =
          μ.mass ξ * S.response (a' (p.block ξ)) ξ
        rw [S.envelope_identity]
      _ ≤ (identityBlockSystem S p).bestValue μ :=
        (identityBlockSystem S p).weightedValue_le_bestValue μ a'
  · obtain ⟨a, ha⟩ := (identityBlockSystem S p).exists_weightedValue_eq_bestValue μ
    unfold ResponseSystem.revelationValue
    rw [← ha]
    let a' : p.Block → (PolicySignature.identity (Policy := Policy)).LiveCode :=
      fun b => ⟨a b, ⟨a b, rfl⟩⟩
    calc
      (identityBlockSystem S p).weightedValue μ a =
          (S.revelationSystem PolicySignature.identity p).weightedValue μ a' := by
        apply Finset.sum_congr rfl
        intro ξ _
        change μ.mass ξ * S.response (a (p.block ξ)) ξ =
          μ.mass ξ * S.envelope PolicySignature.identity (a' (p.block ξ)) ξ
        rw [S.envelope_identity]
      _ ≤ (S.revelationSystem PolicySignature.identity p).bestValue μ :=
        (S.revelationSystem PolicySignature.identity p).weightedValue_le_bestValue μ a'

/-! ## ZF-01: two-bit glue synergy -/

def twoBitSystem : ResponseSystem (Fin 2) (Fin 4) where
  response ρ ξ :=
    if (ρ = 0 ∨ ρ = 3) ∧ ξ = 0 ∨ (ρ = 1 ∨ ρ = 2) ∧ ξ = 1 then 1 else 0

def firstBitSignature : PolicySignature (Fin 4) where
  Code := Fin 2
  fintypeCode := inferInstance
  code ρ := if ρ = 0 ∨ ρ = 1 then 0 else 1

def secondBitSignature : PolicySignature (Fin 4) where
  Code := Fin 2
  fintypeCode := inferInstance
  code ρ := if ρ = 0 ∨ ρ = 2 then 0 else 1

private theorem twoBit_atomwiseResponse (ξ : Fin 2) :
    twoBitSystem.atomwiseResponse ξ = 1 := by
  apply le_antisymm
  · unfold ResponseSystem.atomwiseResponse ResponseSystem.atomwiseValueSet
    apply Finset.max'_le
    intro y hy
    simp only [Finset.mem_image, Finset.mem_univ, true_and] at hy
    obtain ⟨ρ, rfl⟩ := hy
    fin_cases ρ <;> fin_cases ξ <;> norm_num [twoBitSystem] <;> decide
  · fin_cases ξ
    · exact calc
        1 = twoBitSystem.response 0 0 := by norm_num [twoBitSystem]
        _ ≤ twoBitSystem.atomwiseResponse 0 :=
          twoBitSystem.response_le_atomwiseResponse 0 0
    · exact calc
        1 = twoBitSystem.response 1 1 := by norm_num [twoBitSystem]
        _ ≤ twoBitSystem.atomwiseResponse 1 :=
          twoBitSystem.response_le_atomwiseResponse 1 1

private theorem firstBit_envelope (γ : firstBitSignature.LiveCode) (ξ : Fin 2) :
    twoBitSystem.envelope firstBitSignature γ ξ = 1 := by
  apply le_antisymm
  · apply twoBitSystem.envelope_le
    rintro ⟨ρ, -⟩
    fin_cases ρ <;> fin_cases ξ <;> norm_num [twoBitSystem] <;> decide
  · obtain ⟨ρ, hρ⟩ := γ.2
    fin_cases ρ <;> fin_cases ξ
    · exact calc
        1 = twoBitSystem.response 0 0 := by norm_num [twoBitSystem]
        _ ≤ twoBitSystem.envelope firstBitSignature γ 0 :=
          twoBitSystem.response_le_envelope firstBitSignature γ 0 (by
            simpa [firstBitSignature] using hρ) 0
    · exact calc
        1 = twoBitSystem.response 1 1 := by norm_num [twoBitSystem]
        _ ≤ twoBitSystem.envelope firstBitSignature γ 1 :=
          twoBitSystem.response_le_envelope firstBitSignature γ 1 (by
            simpa [firstBitSignature] using hρ) 1
    · exact calc
        1 = twoBitSystem.response 0 0 := by norm_num [twoBitSystem]
        _ ≤ twoBitSystem.envelope firstBitSignature γ 0 :=
          twoBitSystem.response_le_envelope firstBitSignature γ 0 (by
            simpa [firstBitSignature] using hρ) 0
    · exact calc
        1 = twoBitSystem.response 1 1 := by norm_num [twoBitSystem]
        _ ≤ twoBitSystem.envelope firstBitSignature γ 1 :=
          twoBitSystem.response_le_envelope firstBitSignature γ 1 (by
            simpa [firstBitSignature] using hρ) 1
    · exact calc
        1 = twoBitSystem.response 3 0 := by norm_num [twoBitSystem]
        _ ≤ twoBitSystem.envelope firstBitSignature γ 0 :=
          twoBitSystem.response_le_envelope firstBitSignature γ 3 (by
            simpa [firstBitSignature] using hρ) 0
    · exact calc
        1 = twoBitSystem.response 2 1 := by norm_num [twoBitSystem]
        _ ≤ twoBitSystem.envelope firstBitSignature γ 1 :=
          twoBitSystem.response_le_envelope firstBitSignature γ 2 (by
            simpa [firstBitSignature] using hρ) 1
    · exact calc
        1 = twoBitSystem.response 3 0 := by norm_num [twoBitSystem]
        _ ≤ twoBitSystem.envelope firstBitSignature γ 0 :=
          twoBitSystem.response_le_envelope firstBitSignature γ 3 (by
            simpa [firstBitSignature] using hρ) 0
    · exact calc
        1 = twoBitSystem.response 2 1 := by norm_num [twoBitSystem]
        _ ≤ twoBitSystem.envelope firstBitSignature γ 1 :=
          twoBitSystem.response_le_envelope firstBitSignature γ 2 (by
            simpa [firstBitSignature] using hρ) 1

private theorem secondBit_envelope (γ : secondBitSignature.LiveCode) (ξ : Fin 2) :
    twoBitSystem.envelope secondBitSignature γ ξ = 1 := by
  apply le_antisymm
  · apply twoBitSystem.envelope_le
    rintro ⟨ρ, -⟩
    fin_cases ρ <;> fin_cases ξ <;> norm_num [twoBitSystem] <;> decide
  · obtain ⟨ρ, hρ⟩ := γ.2
    fin_cases ρ <;> fin_cases ξ
    · exact calc
        1 = twoBitSystem.response 0 0 := by norm_num [twoBitSystem]
        _ ≤ twoBitSystem.envelope secondBitSignature γ 0 :=
          twoBitSystem.response_le_envelope secondBitSignature γ 0 (by
            simpa [secondBitSignature] using hρ) 0
    · exact calc
        1 = twoBitSystem.response 2 1 := by norm_num [twoBitSystem]
        _ ≤ twoBitSystem.envelope secondBitSignature γ 1 :=
          twoBitSystem.response_le_envelope secondBitSignature γ 2 (by
            simpa [secondBitSignature] using hρ) 1
    · exact calc
        1 = twoBitSystem.response 3 0 := by norm_num [twoBitSystem]
        _ ≤ twoBitSystem.envelope secondBitSignature γ 0 :=
          twoBitSystem.response_le_envelope secondBitSignature γ 3 (by
            simpa [secondBitSignature] using hρ) 0
    · exact calc
        1 = twoBitSystem.response 1 1 := by norm_num [twoBitSystem]
        _ ≤ twoBitSystem.envelope secondBitSignature γ 1 :=
          twoBitSystem.response_le_envelope secondBitSignature γ 1 (by
            simpa [secondBitSignature] using hρ) 1
    · exact calc
        1 = twoBitSystem.response 0 0 := by norm_num [twoBitSystem]
        _ ≤ twoBitSystem.envelope secondBitSignature γ 0 :=
          twoBitSystem.response_le_envelope secondBitSignature γ 0 (by
            simpa [secondBitSignature] using hρ) 0
    · exact calc
        1 = twoBitSystem.response 2 1 := by norm_num [twoBitSystem]
        _ ≤ twoBitSystem.envelope secondBitSignature γ 1 :=
          twoBitSystem.response_le_envelope secondBitSignature γ 2 (by
            simpa [secondBitSignature] using hρ) 1
    · exact calc
        1 = twoBitSystem.response 3 0 := by norm_num [twoBitSystem]
        _ ≤ twoBitSystem.envelope secondBitSignature γ 0 :=
          twoBitSystem.response_le_envelope secondBitSignature γ 3 (by
            simpa [secondBitSignature] using hρ) 0
    · exact calc
        1 = twoBitSystem.response 1 1 := by norm_num [twoBitSystem]
        _ ≤ twoBitSystem.envelope secondBitSignature γ 1 :=
          twoBitSystem.response_le_envelope secondBitSignature γ 1 (by
            simpa [secondBitSignature] using hρ) 1

/-- ZF-01 (`04-ZORA-FINITE-FIXTURES.md`): the unsplit optimum is exactly one. -/
theorem twoBit_bestValue : twoBitSystem.bestValue unitWeightTwo = 1 := by
  refine bestValue_eq_of_all_le_of_eq twoBitSystem unitWeightTwo 1 ?_ 0 ?_
  · intro ρ
    fin_cases ρ <;>
      norm_num [ResponseSystem.weightedValue, twoBitSystem, unitWeightTwo,
        Fin.sum_univ_succ] <;> decide
  · norm_num [ResponseSystem.weightedValue, twoBitSystem, unitWeightTwo,
      Fin.sum_univ_succ]
    decide

/-- ZF-01: independent atomwise choice has value two. -/
theorem twoBit_atomwiseBestValue :
    twoBitSystem.atomwiseBestValue unitWeightTwo = 2 := by
  simp [ResponseSystem.atomwiseBestValue, unitWeightTwo, twoBit_atomwiseResponse]

/-- ZF-01: revealing only the first bit leaves the relaxed value at two. -/
theorem twoBit_firstBitValue :
    twoBitSystem.signatureValue firstBitSignature unitWeightTwo = 2 := by
  obtain ⟨γ, hγ⟩ :=
    (twoBitSystem.relaxationSystem firstBitSignature).exists_weightedValue_eq_bestValue
      unitWeightTwo
  unfold ResponseSystem.signatureValue
  rw [← hγ]
  simp [ResponseSystem.weightedValue, ResponseSystem.relaxationSystem,
    unitWeightTwo, firstBit_envelope]

/-- ZF-01: revealing only the second bit leaves the relaxed value at two. -/
theorem twoBit_secondBitValue :
    twoBitSystem.signatureValue secondBitSignature unitWeightTwo = 2 := by
  obtain ⟨γ, hγ⟩ :=
    (twoBitSystem.relaxationSystem secondBitSignature).exists_weightedValue_eq_bestValue
      unitWeightTwo
  unfold ResponseSystem.signatureValue
  rw [← hγ]
  simp [ResponseSystem.weightedValue, ResponseSystem.relaxationSystem,
    unitWeightTwo, secondBit_envelope]

/-- ZF-01: the joint identity code recovers the exact value one. -/
theorem twoBit_jointIdentityValue :
    twoBitSystem.signatureValue PolicySignature.identity unitWeightTwo = 1 := by
  rw [twoBitSystem.signatureValue_identity]
  exact twoBit_bestValue

/-- ZF-01: both unary glue gains vanish, while their joint gain is one. -/
theorem twoBit_glueSynergy :
    twoBitSystem.atomwiseBestValue unitWeightTwo -
        twoBitSystem.signatureValue firstBitSignature unitWeightTwo = 0 ∧
      twoBitSystem.atomwiseBestValue unitWeightTwo -
        twoBitSystem.signatureValue secondBitSignature unitWeightTwo = 0 ∧
      twoBitSystem.atomwiseBestValue unitWeightTwo -
        twoBitSystem.signatureValue PolicySignature.identity unitWeightTwo = 1 := by
  rw [twoBit_atomwiseBestValue, twoBit_firstBitValue, twoBit_secondBitValue,
    twoBit_jointIdentityValue]
  norm_num

/-! ## ZF-03 and ZF-04: two independent revelation axes -/

/-- ZF-03A response table, indexed by policy, physical state, then type. -/
def axisSystem03A : ResponseSystem (Fin 2 × Fin 2) (Fin 2) where
  response ρ ξ :=
    (![![![0, 0], ![0, 1]], ![![0, 1], ![0, 0]]] :
      Fin 2 → Fin 2 → Fin 2 → ℚ) ρ ξ.1 ξ.2

/-- ZF-03B response table, obtained by moving the second policy's singleton
success from the type axis to the physical axis. -/
def axisSystem03B : ResponseSystem (Fin 2 × Fin 2) (Fin 2) where
  response ρ ξ :=
    (![![![0, 0], ![0, 1]], ![![0, 0], ![1, 0]]] :
      Fin 2 → Fin 2 → Fin 2 → ℚ) ρ ξ.1 ξ.2

/-- ZF-04A response table with positive physical/type interaction. -/
def interactionSystem04A : ResponseSystem (Fin 2 × Fin 2) (Fin 2) where
  response ρ ξ :=
    (![![![0, 0], ![0, 1]], ![![0, 1], ![1, 0]]] :
      Fin 2 → Fin 2 → Fin 2 → ℚ) ρ ξ.1 ξ.2

/-- ZF-04B response table with negative physical/type interaction. -/
def interactionSystem04B : ResponseSystem (Fin 2 × Fin 2) (Fin 2) where
  response ρ ξ :=
    (![![![0, 0], ![0, 1]], ![![1, 0], ![0, 0]]] :
      Fin 2 → Fin 2 → Fin 2 → ℚ) ρ ξ.1 ξ.2

/-- The mixed discrete derivative of identity-signature revelation along the
physical and type partitions. -/
def revelationInteraction (S : ResponseSystem (Fin 2 × Fin 2) (Fin 2)) : ℚ :=
  S.revelationValue PolicySignature.identity
      (FinPartition.atomic (Ξ := Fin 2 × Fin 2)) unitWeightSquare -
    S.revelationValue PolicySignature.identity omegaPartition unitWeightSquare -
    S.revelationValue PolicySignature.identity thetaPartition unitWeightSquare +
    S.bestValue unitWeightSquare

private theorem axis03A_best : axisSystem03A.bestValue unitWeightSquare = 1 := by
  refine bestValue_eq_of_all_le_of_eq axisSystem03A unitWeightSquare 1 ?_ 0 ?_
  · intro ρ
    fin_cases ρ <;>
      norm_num [ResponseSystem.weightedValue, axisSystem03A, unitWeightSquare,
        Fintype.sum_prod_type, Fin.sum_univ_succ]
  · norm_num [ResponseSystem.weightedValue, axisSystem03A, unitWeightSquare,
      Fintype.sum_prod_type, Fin.sum_univ_succ]

private theorem axis03B_best : axisSystem03B.bestValue unitWeightSquare = 1 := by
  refine bestValue_eq_of_all_le_of_eq axisSystem03B unitWeightSquare 1 ?_ 0 ?_
  · intro ρ
    fin_cases ρ <;>
      norm_num [ResponseSystem.weightedValue, axisSystem03B, unitWeightSquare,
        Fintype.sum_prod_type, Fin.sum_univ_succ]
  · norm_num [ResponseSystem.weightedValue, axisSystem03B, unitWeightSquare,
      Fintype.sum_prod_type, Fin.sum_univ_succ]

private theorem interaction04A_best :
    interactionSystem04A.bestValue unitWeightSquare = 2 := by
  refine bestValue_eq_of_all_le_of_eq interactionSystem04A unitWeightSquare 2 ?_ 1 ?_
  · intro ρ
    fin_cases ρ <;>
      norm_num [ResponseSystem.weightedValue, interactionSystem04A, unitWeightSquare,
        Fintype.sum_prod_type, Fin.sum_univ_succ]
  · norm_num [ResponseSystem.weightedValue, interactionSystem04A, unitWeightSquare,
      Fintype.sum_prod_type, Fin.sum_univ_succ]

private theorem interaction04B_best :
    interactionSystem04B.bestValue unitWeightSquare = 1 := by
  refine bestValue_eq_of_all_le_of_eq interactionSystem04B unitWeightSquare 1 ?_ 0 ?_
  · intro ρ
    fin_cases ρ <;>
      norm_num [ResponseSystem.weightedValue, interactionSystem04B, unitWeightSquare,
        Fintype.sum_prod_type, Fin.sum_univ_succ]
  · norm_num [ResponseSystem.weightedValue, interactionSystem04B, unitWeightSquare,
      Fintype.sum_prod_type, Fin.sum_univ_succ]

private theorem axis03A_atomwise :
    axisSystem03A.atomwiseBestValue unitWeightSquare = 2 := by
  simp [ResponseSystem.atomwiseBestValue, atomwiseResponse_fin_two,
    axisSystem03A, unitWeightSquare, Fintype.sum_prod_type, Fin.sum_univ_succ]
  norm_num

private theorem axis03B_atomwise :
    axisSystem03B.atomwiseBestValue unitWeightSquare = 2 := by
  simp [ResponseSystem.atomwiseBestValue, atomwiseResponse_fin_two,
    axisSystem03B, unitWeightSquare, Fintype.sum_prod_type, Fin.sum_univ_succ]
  norm_num

private theorem interaction04A_atomwise :
    interactionSystem04A.atomwiseBestValue unitWeightSquare = 3 := by
  simp [ResponseSystem.atomwiseBestValue, atomwiseResponse_fin_two,
    interactionSystem04A, unitWeightSquare, Fintype.sum_prod_type, Fin.sum_univ_succ]
  norm_num

private theorem interaction04B_atomwise :
    interactionSystem04B.atomwiseBestValue unitWeightSquare = 2 := by
  simp [ResponseSystem.atomwiseBestValue, atomwiseResponse_fin_two,
    interactionSystem04B, unitWeightSquare, Fintype.sum_prod_type, Fin.sum_univ_succ]
  norm_num

private theorem axis03A_omega :
    axisSystem03A.revelationValue PolicySignature.identity omegaPartition
      unitWeightSquare = 2 := by
  rw [revelationValue_identity_eq_blockBestValue]
  refine bestValue_eq_of_all_le_of_eq
    (identityBlockSystem axisSystem03A omegaPartition) unitWeightSquare 2 ?_
      ![1, 0] ?_
  · intro a
    have h0 : a 0 = 0 ∨ a 0 = 1 := by omega
    have h1 : a 1 = 0 ∨ a 1 = 1 := by omega
    rcases h0 with h0 | h0 <;> rcases h1 with h1 | h1 <;>
      norm_num [ResponseSystem.weightedValue, identityBlockSystem, axisSystem03A,
        omegaPartition, unitWeightSquare, Fintype.sum_prod_type, Fin.sum_univ_succ,
        h0, h1]
  · norm_num [ResponseSystem.weightedValue, identityBlockSystem, axisSystem03A,
      omegaPartition, unitWeightSquare, Fintype.sum_prod_type, Fin.sum_univ_succ]

private theorem axis03A_theta :
    axisSystem03A.revelationValue PolicySignature.identity thetaPartition
      unitWeightSquare = 1 := by
  rw [revelationValue_identity_eq_blockBestValue]
  refine bestValue_eq_of_all_le_of_eq
    (identityBlockSystem axisSystem03A thetaPartition) unitWeightSquare 1 ?_
      ![0, 0] ?_
  · intro a
    have h0 : a 0 = 0 ∨ a 0 = 1 := by omega
    have h1 : a 1 = 0 ∨ a 1 = 1 := by omega
    rcases h0 with h0 | h0 <;> rcases h1 with h1 | h1 <;>
      norm_num [ResponseSystem.weightedValue, identityBlockSystem, axisSystem03A,
        thetaPartition, unitWeightSquare, Fintype.sum_prod_type, Fin.sum_univ_succ,
        h0, h1]
  · norm_num [ResponseSystem.weightedValue, identityBlockSystem, axisSystem03A,
      thetaPartition, unitWeightSquare, Fintype.sum_prod_type, Fin.sum_univ_succ]

private theorem axis03B_omega :
    axisSystem03B.revelationValue PolicySignature.identity omegaPartition
      unitWeightSquare = 1 := by
  rw [revelationValue_identity_eq_blockBestValue]
  refine bestValue_eq_of_all_le_of_eq
    (identityBlockSystem axisSystem03B omegaPartition) unitWeightSquare 1 ?_
      ![0, 0] ?_
  · intro a
    have h0 : a 0 = 0 ∨ a 0 = 1 := by omega
    have h1 : a 1 = 0 ∨ a 1 = 1 := by omega
    rcases h0 with h0 | h0 <;> rcases h1 with h1 | h1 <;>
      norm_num [ResponseSystem.weightedValue, identityBlockSystem, axisSystem03B,
        omegaPartition, unitWeightSquare, Fintype.sum_prod_type, Fin.sum_univ_succ,
        h0, h1]
  · norm_num [ResponseSystem.weightedValue, identityBlockSystem, axisSystem03B,
      omegaPartition, unitWeightSquare, Fintype.sum_prod_type, Fin.sum_univ_succ]

private theorem axis03B_theta :
    axisSystem03B.revelationValue PolicySignature.identity thetaPartition
      unitWeightSquare = 2 := by
  rw [revelationValue_identity_eq_blockBestValue]
  refine bestValue_eq_of_all_le_of_eq
    (identityBlockSystem axisSystem03B thetaPartition) unitWeightSquare 2 ?_
      ![1, 0] ?_
  · intro a
    have h0 : a 0 = 0 ∨ a 0 = 1 := by omega
    have h1 : a 1 = 0 ∨ a 1 = 1 := by omega
    rcases h0 with h0 | h0 <;> rcases h1 with h1 | h1 <;>
      norm_num [ResponseSystem.weightedValue, identityBlockSystem, axisSystem03B,
        thetaPartition, unitWeightSquare, Fintype.sum_prod_type, Fin.sum_univ_succ,
        h0, h1]
  · norm_num [ResponseSystem.weightedValue, identityBlockSystem, axisSystem03B,
      thetaPartition, unitWeightSquare, Fintype.sum_prod_type, Fin.sum_univ_succ]

private theorem interaction04A_omega :
    interactionSystem04A.revelationValue PolicySignature.identity omegaPartition
      unitWeightSquare = 2 := by
  rw [revelationValue_identity_eq_blockBestValue]
  refine bestValue_eq_of_all_le_of_eq
    (identityBlockSystem interactionSystem04A omegaPartition) unitWeightSquare 2 ?_
      ![1, 0] ?_
  · intro a
    have h0 : a 0 = 0 ∨ a 0 = 1 := by omega
    have h1 : a 1 = 0 ∨ a 1 = 1 := by omega
    rcases h0 with h0 | h0 <;> rcases h1 with h1 | h1 <;>
      norm_num [ResponseSystem.weightedValue, identityBlockSystem, interactionSystem04A,
        omegaPartition, unitWeightSquare, Fintype.sum_prod_type, Fin.sum_univ_succ,
        h0, h1]
  · norm_num [ResponseSystem.weightedValue, identityBlockSystem, interactionSystem04A,
      omegaPartition, unitWeightSquare, Fintype.sum_prod_type, Fin.sum_univ_succ]

private theorem interaction04A_theta :
    interactionSystem04A.revelationValue PolicySignature.identity thetaPartition
      unitWeightSquare = 2 := by
  rw [revelationValue_identity_eq_blockBestValue]
  refine bestValue_eq_of_all_le_of_eq
    (identityBlockSystem interactionSystem04A thetaPartition) unitWeightSquare 2 ?_
      ![1, 0] ?_
  · intro a
    have h0 : a 0 = 0 ∨ a 0 = 1 := by omega
    have h1 : a 1 = 0 ∨ a 1 = 1 := by omega
    rcases h0 with h0 | h0 <;> rcases h1 with h1 | h1 <;>
      norm_num [ResponseSystem.weightedValue, identityBlockSystem, interactionSystem04A,
        thetaPartition, unitWeightSquare, Fintype.sum_prod_type, Fin.sum_univ_succ,
        h0, h1]
  · norm_num [ResponseSystem.weightedValue, identityBlockSystem, interactionSystem04A,
      thetaPartition, unitWeightSquare, Fintype.sum_prod_type, Fin.sum_univ_succ]

private theorem interaction04B_omega :
    interactionSystem04B.revelationValue PolicySignature.identity omegaPartition
      unitWeightSquare = 2 := by
  rw [revelationValue_identity_eq_blockBestValue]
  refine bestValue_eq_of_all_le_of_eq
    (identityBlockSystem interactionSystem04B omegaPartition) unitWeightSquare 2 ?_
      ![1, 0] ?_
  · intro a
    have h0 : a 0 = 0 ∨ a 0 = 1 := by omega
    have h1 : a 1 = 0 ∨ a 1 = 1 := by omega
    rcases h0 with h0 | h0 <;> rcases h1 with h1 | h1 <;>
      norm_num [ResponseSystem.weightedValue, identityBlockSystem, interactionSystem04B,
        omegaPartition, unitWeightSquare, Fintype.sum_prod_type, Fin.sum_univ_succ,
        h0, h1]
  · norm_num [ResponseSystem.weightedValue, identityBlockSystem, interactionSystem04B,
      omegaPartition, unitWeightSquare, Fintype.sum_prod_type, Fin.sum_univ_succ]

private theorem interaction04B_theta :
    interactionSystem04B.revelationValue PolicySignature.identity thetaPartition
      unitWeightSquare = 2 := by
  rw [revelationValue_identity_eq_blockBestValue]
  refine bestValue_eq_of_all_le_of_eq
    (identityBlockSystem interactionSystem04B thetaPartition) unitWeightSquare 2 ?_
      ![1, 0] ?_
  · intro a
    have h0 : a 0 = 0 ∨ a 0 = 1 := by omega
    have h1 : a 1 = 0 ∨ a 1 = 1 := by omega
    rcases h0 with h0 | h0 <;> rcases h1 with h1 | h1 <;>
      norm_num [ResponseSystem.weightedValue, identityBlockSystem, interactionSystem04B,
        thetaPartition, unitWeightSquare, Fintype.sum_prod_type, Fin.sum_univ_succ,
        h0, h1]
  · norm_num [ResponseSystem.weightedValue, identityBlockSystem, interactionSystem04B,
      thetaPartition, unitWeightSquare, Fintype.sum_prod_type, Fin.sum_univ_succ]

/-- ZF-03A (`04-ZORA-FINITE-FIXTURES.md`): the component tuple
`(Q, U_Ω, U_Θ, U_joint)` is exactly `(1, 2, 1, 2)`. -/
theorem physicalAxisAdvantage_exactValues :
    axisSystem03A.bestValue unitWeightSquare = 1 ∧
      axisSystem03A.revelationValue PolicySignature.identity omegaPartition
          unitWeightSquare = 2 ∧
      axisSystem03A.revelationValue PolicySignature.identity thetaPartition
          unitWeightSquare = 1 ∧
      axisSystem03A.revelationValue PolicySignature.identity
          (FinPartition.atomic (Ξ := Fin 2 × Fin 2)) unitWeightSquare = 2 := by
  refine ⟨axis03A_best, axis03A_omega, axis03A_theta, ?_⟩
  rw [axisSystem03A.revelationValue_atomicPartition]
  exact axis03A_atomwise

/-- ZF-03B: the component tuple `(Q, U_Ω, U_Θ, U_joint)` is exactly
`(1, 1, 2, 2)`. -/
theorem typeAxisAdvantage_exactValues :
    axisSystem03B.bestValue unitWeightSquare = 1 ∧
      axisSystem03B.revelationValue PolicySignature.identity omegaPartition
          unitWeightSquare = 1 ∧
      axisSystem03B.revelationValue PolicySignature.identity thetaPartition
          unitWeightSquare = 2 ∧
      axisSystem03B.revelationValue PolicySignature.identity
          (FinPartition.atomic (Ξ := Fin 2 × Fin 2)) unitWeightSquare = 2 := by
  refine ⟨axis03B_best, axis03B_omega, axis03B_theta, ?_⟩
  rw [axisSystem03B.revelationValue_atomicPartition]
  exact axis03B_atomwise

/-- ZF-03A/B: physical-state and type revelation are incomparable: each is
strictly more valuable than the other in one exact finite witness. -/
theorem revelationAxes_areIncomparable :
    axisSystem03A.revelationValue PolicySignature.identity thetaPartition
        unitWeightSquare <
      axisSystem03A.revelationValue PolicySignature.identity omegaPartition
        unitWeightSquare ∧
    axisSystem03B.revelationValue PolicySignature.identity omegaPartition
        unitWeightSquare <
      axisSystem03B.revelationValue PolicySignature.identity thetaPartition
        unitWeightSquare := by
  rw [axis03A_theta, axis03A_omega, axis03B_omega, axis03B_theta]
  norm_num

/-- ZF-04A (`04-ZORA-FINITE-FIXTURES.md`): the component tuple is
`(Q, U_Ω, U_Θ, U_joint) = (2, 2, 2, 3)` and its interaction is `+1`. -/
theorem positiveInteraction_exactValues :
    interactionSystem04A.bestValue unitWeightSquare = 2 ∧
      interactionSystem04A.revelationValue PolicySignature.identity omegaPartition
          unitWeightSquare = 2 ∧
      interactionSystem04A.revelationValue PolicySignature.identity thetaPartition
          unitWeightSquare = 2 ∧
      interactionSystem04A.revelationValue PolicySignature.identity
          (FinPartition.atomic (Ξ := Fin 2 × Fin 2)) unitWeightSquare = 3 ∧
      revelationInteraction interactionSystem04A = 1 := by
  have hjoint :
      interactionSystem04A.revelationValue PolicySignature.identity
          (FinPartition.atomic (Ξ := Fin 2 × Fin 2)) unitWeightSquare = 3 := by
    rw [interactionSystem04A.revelationValue_atomicPartition]
    exact interaction04A_atomwise
  refine ⟨interaction04A_best, interaction04A_omega, interaction04A_theta,
    hjoint, ?_⟩
  unfold revelationInteraction
  rw [hjoint, interaction04A_omega, interaction04A_theta, interaction04A_best]
  norm_num

/-- ZF-04B: the component tuple is `(Q, U_Ω, U_Θ, U_joint) = (1, 2, 2, 2)`
and its interaction is `-1`. -/
theorem negativeInteraction_exactValues :
    interactionSystem04B.bestValue unitWeightSquare = 1 ∧
      interactionSystem04B.revelationValue PolicySignature.identity omegaPartition
          unitWeightSquare = 2 ∧
      interactionSystem04B.revelationValue PolicySignature.identity thetaPartition
          unitWeightSquare = 2 ∧
      interactionSystem04B.revelationValue PolicySignature.identity
          (FinPartition.atomic (Ξ := Fin 2 × Fin 2)) unitWeightSquare = 2 ∧
      revelationInteraction interactionSystem04B = -1 := by
  have hjoint :
      interactionSystem04B.revelationValue PolicySignature.identity
          (FinPartition.atomic (Ξ := Fin 2 × Fin 2)) unitWeightSquare = 2 := by
    rw [interactionSystem04B.revelationValue_atomicPartition]
    exact interaction04B_atomwise
  refine ⟨interaction04B_best, interaction04B_omega, interaction04B_theta,
    hjoint, ?_⟩
  unfold revelationInteraction
  rw [hjoint, interaction04B_omega, interaction04B_theta, interaction04B_best]
  norm_num

end

end Revelation
end Fixtures
end Zora
