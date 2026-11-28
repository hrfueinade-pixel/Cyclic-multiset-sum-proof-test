import CyclicMultisetSum.Reduction
import CyclicMultisetSum.Sharpness
import CyclicMultisetSum.Exclusions.Seven
import CyclicMultisetSum.Exclusions.FastFrom184
import CyclicMultisetSum.Exclusions.FastFrom192
import CyclicMultisetSum.Exclusions.FastFrom200
import CyclicMultisetSum.Exclusions.FastFrom208
import CyclicMultisetSum.Exclusions.FastFrom216
import CyclicMultisetSum.Exclusions.From224
import CyclicMultisetSum.Exclusions.From232
import CyclicMultisetSum.Exclusions.From240

/-! The exact minimum, by exhaustive search of the orders left by the elementary bounds. -/

namespace CyclicMultisetSum

open CyclicSearch

private theorem excluded_seven (N : ℕ) (hfirst : 64 ≤ N) (hstop : N < 124) :
    hasNormalizedSet N 7 = false := by
  have h := in_checked_range exclude_seven_small hfirst hstop
  simpa using h

private theorem excluded_eight (N : ℕ) (hfirst : 184 ≤ N) (hstop : N < 248) :
    hasNormalizedEight N = false := by
  have h : (!hasNormalizedEight N) = true := by
    by_cases h192 : N < 192
    · exact in_checked_range exclude_eight_fast_from_184 hfirst h192
    by_cases h200 : N < 200
    · exact in_checked_range exclude_eight_fast_from_192 (by omega) h200
    by_cases h208 : N < 208
    · exact in_checked_range exclude_eight_fast_from_200 (by omega) h208
    by_cases h216 : N < 216
    · exact in_checked_range exclude_eight_fast_from_208 (by omega) h216
    by_cases h224 : N < 224
    · exact in_checked_range exclude_eight_fast_from_216 (by omega) h224
    by_cases h232 : N < 232
    · exact in_checked_range exclude_eight_from_224 (by omega) h232
    by_cases h240 : N < 240
    · exact in_checked_range exclude_eight_from_232 (by omega) h240
    exact in_checked_range exclude_eight_from_240 (by omega) hstop
  simpa using h

/-- Eight distinct residues with unique full-sum representation require order at least 248. -/
theorem eight_point_lower_bound : EightPointLowerBound :=
  lower_bound_of_search (fun _ => in_checked_range normalize_small_orders)
    excluded_seven excluded_eight

/-- The eight-point cyclic minimum is exactly 248. -/
theorem eight_point_minimum :
    HasValidEight 248 ∧ ∀ N, HasValidEight N → 248 ≤ N :=
  ⟨equality_at_248, eight_point_lower_bound⟩

end CyclicMultisetSum
