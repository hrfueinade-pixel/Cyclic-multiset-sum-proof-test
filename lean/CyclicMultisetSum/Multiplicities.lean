import CyclicMultisetSum.Problem
import Mathlib.Algebra.BigOperators.Group.Finset.Basic

/-! The equivalence between multiset validity and the count-vector statement. -/

namespace CyclicMultisetSum

open scoped BigOperators

variable {G : Type*} [AddCommMonoid G] [DecidableEq G]

/-- The all-ones multiplicity vector is the unique vector of the given degree
with the same sum. The coordinates are indexed by the distinct residues. -/
def ValidCounts (A : Finset G) : Prop :=
  ∀ m : G → ℕ, (∑ x ∈ A, m x) = A.card →
    (∑ x ∈ A, m x • x) = ∑ x ∈ A, x →
    ∀ x ∈ A, m x = 1

theorem valid_iff_validCounts (A : Finset G) : Valid A.val ↔ ValidCounts A := by
  have hsumA : (∑ x ∈ A, x) = A.val.sum := by
    rw [Finset.sum_eq_multiset_sum]
    simp
  constructor
  · intro hv m hmCard hmSum x hx
    let B := ∑ y ∈ A, Multiset.replicate (m y) y
    have hB : ∀ y ∈ B, y ∈ A.val := by
      intro y hy
      obtain ⟨z, hz, hr⟩ := Multiset.mem_sum.mp hy
      exact (Multiset.mem_replicate.mp hr).2.symm ▸ hz
    have hbCard : B.card = A.val.card := by
      simpa [B, Multiset.card_sum] using hmCard
    have hbSum : B.sum = A.val.sum := by
      change Multiset.sumAddMonoidHom B = A.val.sum
      dsimp only [B]
      rw [map_sum]
      simpa only [Multiset.coe_sumAddMonoidHom, Multiset.sum_replicate] using hmSum.trans hsumA
    have hcount : B.count x = m x := by
      dsimp only [B]
      rw [Multiset.count_sum']
      simp only [Multiset.count_replicate]
      rw [Finset.sum_eq_single x]
      · simp
      · intro y _ hy
        simp [hy]
      · exact fun h => (h hx).elim
    rw [← hcount, hv B hB hbCard hbSum]
    exact Multiset.count_eq_one_of_mem A.nodup hx
  · intro hv B hB hbCard hbSum
    have hbMem : ∀ x ∈ B, x ∈ A := hB
    have hcard : (∑ x ∈ A, B.count x) = A.card :=
      (Multiset.sum_count_eq_card hbMem).trans hbCard
    have hsum : (∑ x ∈ A, B.count x • x) = ∑ x ∈ A, x := by
      have hsub : B.toFinset ⊆ A := fun _ hx => hbMem _ (Multiset.mem_toFinset.mp hx)
      calc
        _ = ∑ x ∈ B.toFinset, B.count x • x := (Finset.sum_subset hsub (by
          intro x _ hx
          have hnot : x ∉ B := fun h => hx (Multiset.mem_toFinset.mpr h)
          simp [Multiset.count_eq_zero_of_notMem hnot])).symm
        _ = B.sum := by simpa using (Finset.sum_multiset_map_count B (fun x => x)).symm
        _ = _ := hbSum.trans hsumA.symm
    apply Multiset.ext'
    intro x
    by_cases hx : x ∈ A
    · exact (hv (fun x => B.count x) hcard hsum x hx).trans
        (Multiset.count_eq_one_of_mem A.nodup hx).symm
    · have hn : x ∉ B := fun h => hx (hbMem x h)
      simp [Multiset.count_eq_zero_of_notMem hn, Multiset.count_eq_zero_of_notMem hx]

theorem hasValidEight_iff_counts (N : ℕ) :
    HasValidEight N ↔ 0 < N ∧ ∃ A : Finset (ZMod N), A.card = 8 ∧ ValidCounts A := by
  constructor
  · rintro ⟨hpos, A, hn, hc, hv⟩
    have he : A.toFinset.val = A := Multiset.dedup_eq_self.mpr hn
    exact ⟨hpos, A.toFinset, (Multiset.toFinset_card_of_nodup hn).trans hc,
      (valid_iff_validCounts A.toFinset).mp (he.symm ▸ hv)⟩
  · rintro ⟨hpos, A, hc, hv⟩
    exact ⟨hpos, A.val, A.nodup, hc, (valid_iff_validCounts A).mpr hv⟩

end CyclicMultisetSum
