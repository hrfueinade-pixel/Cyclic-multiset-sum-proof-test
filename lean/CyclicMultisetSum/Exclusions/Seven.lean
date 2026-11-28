import CyclicMultisetSum.Exclusions.Checks

namespace CyclicMultisetSum

set_option maxHeartbeats 0 in
theorem exclude_seven_small : exclusionRange 7 64 124 = true := by native_decide

set_option maxHeartbeats 0 in
theorem normalize_small_orders : normalizationRange 64 248 = true := by native_decide

end CyclicMultisetSum
