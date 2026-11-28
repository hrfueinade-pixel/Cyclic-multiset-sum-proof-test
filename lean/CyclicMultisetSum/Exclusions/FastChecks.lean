import CyclicMultisetSum.Exclusions.Checks
import CyclicSearchFast

namespace CyclicMultisetSum

/-- The same check with fused rotations, so the mask is truncated once per degree. -/
def fastExclusionRange (first stop : Nat) : Bool :=
  (List.range' first (stop - first)).all fun n => !CyclicSearchFast.hasNormalizedEightFast n

theorem eightExclusionRange_of_fast {first stop : Nat}
    (h : fastExclusionRange first stop = true) :
    eightExclusionRange first stop = true := by
  simpa only [fastExclusionRange, eightExclusionRange, CyclicSearchFast.hasNormalizedEightFast_eq]
    using h

end CyclicMultisetSum
