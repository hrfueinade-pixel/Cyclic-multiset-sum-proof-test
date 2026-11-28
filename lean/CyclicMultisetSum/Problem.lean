import CyclicMultisetSum.Basic
import Mathlib.Data.ZMod.Defs

/-! The cyclic eight-point problem as stated in the repository. -/

namespace CyclicMultisetSum

/-- Existence of eight distinct residues whose full sum has a unique
representation by eight terms from the same residues. -/
def HasValidEight (N : ℕ) : Prop :=
  0 < N ∧ ∃ A : Multiset (ZMod N), A.Nodup ∧ A.card = 8 ∧ Valid A

/-- The arbitrary-set lower bound from the written proof. -/
def EightPointLowerBound : Prop :=
  ∀ N : ℕ, HasValidEight N → 248 ≤ N

end CyclicMultisetSum
