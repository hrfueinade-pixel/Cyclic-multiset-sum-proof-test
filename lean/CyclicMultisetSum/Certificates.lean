import CyclicMultisetSum.CyclicArithmetic

/-! Soundness of the rival identities used to separate certified values. -/

namespace CyclicMultisetSum

/-- A rival identity with a multiplier coprime to the modulus certifies that
two values differ. The coprimality premise allows powers of two at odd order
while retaining the torsion of any factor shared with the modulus. -/
theorem separates_of_rival_identity {N k : ℕ} [NeZero N] {A R : Multiset (ZMod N)}
    (hA : Valid A) (hR : ∀ x ∈ R, x ∈ A) (hcard : R.card = A.card) (hne : R ≠ A)
    (hk : Nat.Coprime k N) {x y : ZMod N}
    (identity : (k : ZMod N) * (R.sum - A.sum) = x - y) :
    x ≠ y := by
  intro he
  have hzero : R.sum - A.sum = 0 := coprime_mul_injective hk
    (by simpa only [he, sub_self, mul_zero] using identity)
  exact hne (hA R hR hcard (sub_eq_zero.mp hzero))

end CyclicMultisetSum
