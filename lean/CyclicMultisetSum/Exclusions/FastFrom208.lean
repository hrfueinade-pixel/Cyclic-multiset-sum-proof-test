import CyclicMultisetSum.Exclusions.FastChecks

namespace CyclicMultisetSum

set_option maxHeartbeats 0 in
theorem exclude_eight_fast_from_208 : eightExclusionRange 208 216 = true := by
  apply eightExclusionRange_of_fast
  native_decide

end CyclicMultisetSum
