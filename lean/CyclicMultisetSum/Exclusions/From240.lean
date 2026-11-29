import CyclicMultisetSum.Exclusions.Checks

namespace CyclicMultisetSum

set_option maxHeartbeats 0 in
theorem exclude_eight_from_240 : eightExclusionRange 240 248 = true := by native_decide

end CyclicMultisetSum
