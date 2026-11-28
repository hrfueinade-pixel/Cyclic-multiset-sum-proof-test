import Std

/-! The final arithmetic of the odd-order lower bound. -/

namespace CyclicMultisetSum

/-- The weighted count and the split and triangle conclusions imply the lower bound.
The signed arithmetic uses integers so that the negative credits are preserved. -/
theorem odd_bound_from_counts
    (N h R c t w q E o : Nat)
    (weighted : 496 + 2 * ((h : Int) + R + c) - 5 * t + 5 * w - 4 * q + E ≤ 2 * (N : Int))
    (source_count : 2 * q ≤ E)
    (assignment : q + o ≤ h)
    (triangles : t ≠ 0 → t = 1 ∧ 2 ≤ o) :
    248 ≤ N := by
  by_cases ht : t = 0
  · omega
  · obtain ⟨ht1, ho⟩ := triangles ht
    omega

end CyclicMultisetSum
