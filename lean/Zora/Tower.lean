import Mathlib.Data.Fintype.Pigeonhole
import Mathlib.Logic.Function.Iterate

/-!
# Finite deterministic dynamics

This file proves the finite-dynamics core of Zora.  Iterating a deterministic
self-map of a finite type must revisit a state, and any such collision repeats
after every common number of further steps.
-/

namespace Zora

variable {α : Type*}

/-- A collision between two iterates persists after any common number of
additional iterations.

This is the propagation lemma used to turn the pigeonhole collision in ledger
row ZR-T71 (`Zora` formal specification, theorem target 33.1) into an eventual
periodicity statement.
-/
theorem iterate_add_eq_iterate_add_of_eq
    (T : α → α) (x : α) {i j : ℕ}
    (h : T^[i] x = T^[j] x) (n : ℕ) :
    T^[i + n] x = T^[j + n] x := by
  calc
    T^[i + n] x = T^[n + i] x := by rw [Nat.add_comm i n]
    _ = T^[n] (T^[i] x) := Function.iterate_add_apply T n i x
    _ = T^[n] (T^[j] x) := congrArg (T^[n]) h
    _ = T^[n + j] x := (Function.iterate_add_apply T n j x).symm
    _ = T^[j + n] x := by rw [Nat.add_comm n j]

/-- **ZR-T71 (collision form).** Every orbit of a deterministic self-map of a
finite type contains equal iterates at two distinct indices, which can be
ordered as `i < j`.

This is the pigeonhole core of eventual periodicity from `Zora` formal
specification theorem target 33.1 and theorem-ledger row ZR-T71.
-/
theorem exists_iterate_collision [Finite α] (T : α → α) (x : α) :
    ∃ i j : ℕ, i < j ∧ T^[i] x = T^[j] x := by
  obtain ⟨i, j, hij, hiter⟩ :=
    Finite.exists_ne_map_eq_of_infinite (fun n : ℕ ↦ T^[n] x)
  rcases lt_or_gt_of_ne hij with hij' | hji'
  · exact ⟨i, j, hij', hiter⟩
  · exact ⟨j, i, hji', hiter.symm⟩

/-- **ZR-T71 (eventual-period form).** The orbit of a deterministic self-map of
a finite type has a finite preperiod `start` and a positive period `period`.
From `start` onward, advancing by `period` leaves every iterate unchanged.

This proves the eventual-periodicity claim in `Zora` formal specification
theorem target 33.1.  It establishes detection of cycles, not convergence to a
fixed point or monotone improvement.
-/
theorem exists_eventual_period [Finite α] (T : α → α) (x : α) :
    ∃ start period : ℕ,
      0 < period ∧
      ∀ n : ℕ, T^[start + n] x = T^[start + period + n] x := by
  obtain ⟨i, j, hij, hiter⟩ := exists_iterate_collision T x
  refine ⟨i, j - i, Nat.sub_pos_of_lt hij, ?_⟩
  intro n
  have hshift := iterate_add_eq_iterate_add_of_eq T x hiter n
  rw [Nat.add_sub_of_le (Nat.le_of_lt hij)]
  exact hshift

#print axioms iterate_add_eq_iterate_add_of_eq
#print axioms exists_iterate_collision
#print axioms exists_eventual_period

end Zora
