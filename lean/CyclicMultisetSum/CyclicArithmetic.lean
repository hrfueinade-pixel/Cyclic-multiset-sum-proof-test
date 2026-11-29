import CyclicMultisetSum.Problem
import Mathlib.Data.Nat.Prime.Basic

/-! Cancellation and doubling in cyclic groups. -/

namespace CyclicMultisetSum

/-- A multiplier coprime to the modulus acts injectively on the residues. -/
theorem coprime_mul_injective {N k : ℕ} [NeZero N] (hk : Nat.Coprime k N) :
    Function.Injective (fun x : ZMod N => (k : ZMod N) * x) := by
  cases N with
  | zero => exact (NeZero.ne 0 rfl).elim
  | succ n =>
    intro x y h
    let a : Fin (n + 1) := x
    let b : Fin (n + 1) := y
    change a = b
    apply Fin.ext
    have hmod : (k % (n + 1)) * a.val ≡ (k % (n + 1)) * b.val [MOD n + 1] :=
      congrArg (fun z : ZMod (n + 1) => (show Fin (n + 1) from z).val) h
    have ha := (Nat.mod_modEq k (n + 1)).mul_right a.val
    have hb := (Nat.mod_modEq k (n + 1)).mul_right b.val
    have hcancel := (ha.symm.trans (hmod.trans hb)).cancel_left_of_coprime hk.symm
    simpa only [Nat.ModEq, Nat.mod_eq_of_lt a.isLt, Nat.mod_eq_of_lt b.isLt] using hcancel

/-- Doubling is injective at odd order. -/
theorem odd_double_injective {N : ℕ} [NeZero N] (hodd : Odd N) :
    Function.Injective (fun x : ZMod N => x + x) := by
  intro x y h
  apply coprime_mul_injective hodd.coprime_two_left
  simpa only [Nat.cast_ofNat, two_mul] using h

end CyclicMultisetSum
