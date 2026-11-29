import CyclicMultisetSum.Exclusions.FastChecks

namespace CyclicMultisetSum

set_option maxHeartbeats 0 in
theorem exclude_eight_fast_from_200 : eightExclusionRange 200 208 = true := by
  apply eightExclusionRange_of_fast
  native_decide

end CyclicMultisetSum
