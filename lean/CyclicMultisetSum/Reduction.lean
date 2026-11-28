import CyclicMultisetSum.Canonical
import CyclicMultisetSum.Baseline
import CyclicMultisetSum.Projection

/-! Reduction of the lower bound to the two intervals used in the search. -/

namespace CyclicMultisetSum

open CyclicSearch

theorem excluded_by_search {N terms : ℕ} [NeZero N] {A : Multiset (ZMod N)}
    (hcheck : checkNormalization N = true) (hsearch : hasNormalizedSet N terms = false)
    (hV : Valid A) (hN : A.Nodup) (hc : A.card = terms) (hsize : 2 ≤ terms) : False := by
  cases N with
  | zero => exact NeZero.ne 0 rfl
  | succ n =>
    have h := hasNormalizedSet_complete hcheck hV hN hc hsize
    rw [hsearch] at h
    contradiction

theorem excluded_eight_by_search {N : ℕ} {A : Multiset (ZMod N)}
    (h184 : 184 ≤ N) (hcheck : checkNormalization N = true)
    (hsearch : hasNormalizedEight N = false) (hV : Valid A) (hN : A.Nodup)
    (hc : A.card = 8) : False := by
  cases N with
  | zero => omega
  | succ n =>
    cases n with
    | zero => omega
    | succ n =>
      have h := hasNormalizedEight_complete (n := n) hcheck hV hN hc
      rw [hsearch] at h
      contradiction

theorem lower_bound_of_search
    (hNorm : ∀ N, 64 ≤ N → N < 248 → checkNormalization N = true)
    (hSeven : ∀ N, 64 ≤ N → N < 124 → hasNormalizedSet N 7 = false)
    (hEight : ∀ N, 184 ≤ N → N < 248 → hasNormalizedEight N = false) :
    EightPointLowerBound := by
  intro N h
  obtain ⟨hpos, A, hnd, hc, hv⟩ := h
  letI : NeZero N := ⟨Nat.ne_of_gt hpos⟩
  by_contra hbig
  have hsmall : N < 248 := Nat.lt_of_not_ge hbig
  by_cases h184 : 184 ≤ N
  · exact excluded_eight_by_search h184 (hNorm N (by omega) hsmall)
      (hEight N h184 hsmall) hv hnd hc
  by_cases hodd : Odd N
  · exact h184 (odd_eight_point_order_at_least_184 hodd ⟨hpos, A, hnd, hc, hv⟩)
  obtain ⟨M, rfl⟩ := Nat.not_odd_iff_even.mp hodd
  letI : NeZero M := ⟨by omega⟩
  apply h184 (eight_point_order_at_least_184 hv hnd hc ?_)
  intro a b ha hb hd
  by_contra hne
  have he := (halfOrderProjection_eq_iff_double_eq a b).mpr hd
  obtain ⟨B, rfl⟩ := Multiset.exists_cons_of_mem hb
  have haB := (Multiset.mem_cons.mp ha).resolve_left hne
  have hB := hv.half_order haB hne he
  have hBnd := hv.half_order_nodup hnd haB hne he
  have hBc : (B.map (halfOrderProjection M)).card = 7 := by
    rw [Multiset.card_map]
    simp only [Multiset.card_cons] at hc
    omega
  have hsubset := hB.pow_card_sub_one_le hBnd (by omega)
  rw [hBc, ZMod.card] at hsubset
  have h64 : 64 ≤ M := hsubset
  exact excluded_by_search (hNorm M h64 (by omega)) (hSeven M h64 (by omega))
    hB hBnd hBc (by decide)

end CyclicMultisetSum
