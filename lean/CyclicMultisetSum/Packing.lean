import CyclicMultisetSum.CyclicArithmetic
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Multiset.Powerset

/-! Complementary packing and the midpoint exclusion in Lemma 2. -/

namespace CyclicMultisetSum

open Finset

variable {G : Type*} [AddCommGroup G] [DecidableEq G]

/-- The degree-`d` values of squarefree submultisets of the labels. -/
def squarefreeValues (A : Multiset G) (hnd : A.Nodup) (d : ℕ) : Finset G :=
  (⟨A.powersetCard d, hnd.powersetCard⟩ : Finset (Multiset G)).image Multiset.sum

theorem mem_squarefreeValues {A : Multiset G} {hnd : A.Nodup} {d : ℕ} {s : G} :
    s ∈ squarefreeValues A hnd d ↔ ∃ B : Multiset G, B ≤ A ∧ B.card = d ∧ B.sum = s := by
  simp [squarefreeValues, Multiset.mem_powersetCard, and_assoc]

theorem card_squarefreeValues {A : Multiset G} (hA : Valid A) (hnd : A.Nodup) (d : ℕ) :
    (squarefreeValues A hnd d).card = A.card.choose d := by
  unfold squarefreeValues
  rw [Finset.card_image_of_injOn]
  · exact Multiset.card_powersetCard _ _
  · intro B hB C hC h
    change B ∈ A.powersetCard d at hB
    change C ∈ A.powersetCard d at hC
    obtain ⟨hBA, hb⟩ := Multiset.mem_powersetCard.mp hB
    obtain ⟨hCA, hc⟩ := Multiset.mem_powersetCard.mp hC
    exact (hA.protect hCA (fun x hx => Multiset.mem_of_le hBA hx) (hb.trans hc.symm) h)

variable [Fintype G]

/-- The degree-`d` values of all words on the labels. -/
noncomputable def degreeValues (A : Multiset G) (d : ℕ) : Finset G :=
  @Finset.filter G (Reachable A d) (Classical.decPred _) Finset.univ

omit [DecidableEq G] in
@[simp] theorem mem_degreeValues {A : Multiset G} {d : ℕ} {s : G} :
    s ∈ degreeValues A d ↔ Reachable A d s := by
  classical
  simp [degreeValues]

/-- The values left after removing squarefree values. On valid distinct labels
these are exactly the values with a repeated-label representation. -/
noncomputable def repeatedValues (A : Multiset G) (hnd : A.Nodup) (d : ℕ) : Finset G :=
  degreeValues A d \ squarefreeValues A hnd d

theorem mem_repeatedValues {A : Multiset G} (hA : Valid A) (hnd : A.Nodup) {d : ℕ} {s : G} :
    s ∈ repeatedValues A hnd d ↔
      ∃ B : Multiset G, (∀ x ∈ B, x ∈ A) ∧ B.card = d ∧ B.sum = s ∧ ¬ B.Nodup := by
  simp only [repeatedValues, Finset.mem_sdiff, mem_degreeValues, mem_squarefreeValues]
  constructor
  · rintro ⟨⟨B, hB, hb, hs⟩, hnot⟩
    refine ⟨B, hB, hb, hs, fun hBn => ?_⟩
    exact hnot ⟨B, (Multiset.le_iff_subset hBn).mpr hB, hb, hs⟩
  · rintro ⟨B, hB, hb, hs, hn⟩
    refine ⟨⟨B, hB, hb, hs⟩, ?_⟩
    rintro ⟨C, hC, hc, hcs⟩
    have he := hA.protect hC hB (hb.trans hc.symm) (hs.trans hcs.symm)
    exact hn (he ▸ Multiset.nodup_of_le hC hnd)

private theorem card_degreeValues {A : Multiset G} (hA : Valid A) (hnd : A.Nodup) (d : ℕ) :
    (degreeValues A d).card = (repeatedValues A hnd d).card + A.card.choose d := by
  have hsub : squarefreeValues A hnd d ⊆ degreeValues A d := by
    intro s hs
    obtain ⟨B, hB, hb, hbs⟩ := mem_squarefreeValues.mp hs
    exact mem_degreeValues.mpr ⟨B, fun x hx => Multiset.mem_of_le hB hx, hb, hbs⟩
  rw [← card_squarefreeValues hA hnd d]
  exact (Finset.card_sdiff_add_card_eq_card hsub).symm

/-- A degree-`d` value whose complement has degree `e` is squarefree
whenever `d+e` is the total number of labels. -/
theorem complementary_intersection {A : Multiset G} (hA : Valid A) (hnd : A.Nodup)
    {d e : ℕ} (hde : d + e = A.card) :
    degreeValues A d ∩ (degreeValues A e).image (A.sum - ·) = squarefreeValues A hnd d := by
  ext s
  simp only [Finset.mem_inter, Finset.mem_image, mem_degreeValues, mem_squarefreeValues]
  constructor
  · rintro ⟨⟨B, hB, hb, hs⟩, t, ⟨C, hC, hc, ht⟩, rfl⟩
    have h := hA.complementary hB hC (by omega) (by rw [hs, ht, sub_add_cancel])
    exact ⟨B, h ▸ Multiset.le_add_right _ _, hb, hs⟩
  · rintro ⟨B, hB, hb, rfl⟩
    obtain ⟨C, hC⟩ := Multiset.le_iff_exists_add.mp hB
    have hc : C.card = e := by
      rw [hC, Multiset.card_add] at hde
      omega
    refine ⟨⟨B, fun x hx => Multiset.mem_of_le hB hx, hb, rfl⟩,
      C.sum, ⟨C, ?_, hc, rfl⟩, ?_⟩
    · intro x hx
      rw [hC]
      exact Multiset.mem_add.mpr (Or.inr hx)
    · rw [hC, Multiset.sum_add, add_sub_cancel_right]

private theorem card_complementary_union {A : Multiset G} (hA : Valid A) (hnd : A.Nodup)
    {d e : ℕ} (hde : d + e = A.card) :
    (degreeValues A d ∪ (degreeValues A e).image (A.sum - ·)).card =
      A.card.choose e + (repeatedValues A hnd d).card + (repeatedValues A hnd e).card := by
  have hcard := Finset.card_union_add_card_inter (degreeValues A d)
    ((degreeValues A e).image (A.sum - ·))
  rw [complementary_intersection hA hnd hde, card_squarefreeValues hA hnd,
    Finset.card_image_of_injective _ (fun _ _ h => sub_right_injective h),
    card_degreeValues hA hnd d, card_degreeValues hA hnd e] at hcard
  omega

/-- Inequality (1) from complementary degrees three and five. -/
theorem cubic_quintic_packing {N : ℕ} [NeZero N] {A : Multiset (ZMod N)}
    (hA : Valid A) (hnd : A.Nodup) (hc : A.card = 8) :
    56 + (repeatedValues A hnd 3).card + (repeatedValues A hnd 5).card ≤ N := by
  have h := Finset.card_le_univ (degreeValues A 3 ∪ (degreeValues A 5).image (A.sum - ·))
  rw [card_complementary_union hA hnd (d := 3) (e := 5) hc.symm, hc, ZMod.card] at h
  exact h

omit [DecidableEq G] [Fintype G] in
/-- A midpoint of the full sum cannot be reached with half of the terms. -/
theorem midpoint_not_reachable {A : Multiset G} (hA : Valid A) (hnd : A.Nodup)
    {d : ℕ} (hd : 0 < d) (hcard : d + d = A.card) {s : G} (hs : s + s = A.sum) :
    ¬ Reachable A d s := by
  rintro ⟨B, hB, hb, hsum⟩
  have h := hA.complementary hB hB (by simpa [hb] using hcard) (by simpa [hsum] using hs)
  have hnodup : (B + B).Nodup := h ▸ hnd
  have hdisj := (Multiset.nodup_add.mp hnodup).2.2
  have hne : B ≠ 0 := by
    intro he
    simp [he] at hb
    omega
  obtain ⟨x, hx⟩ := Multiset.exists_mem_of_ne_zero hne
  exact Multiset.disjoint_left.mp hdisj hx hx

/-- Inequality (2) for odd cyclic orders. -/
theorem odd_quartic_packing {N : ℕ} [NeZero N] {A : Multiset (ZMod N)}
    (hodd : Odd N) (hA : Valid A) (hnd : A.Nodup) (hc : A.card = 8) :
    71 + 2 * (repeatedValues A hnd 4).card ≤ N := by
  obtain ⟨s, hs⟩ := Finite.surjective_of_injective (odd_double_injective hodd) A.sum
  change s + s = A.sum at hs
  let U := degreeValues A 4 ∪ (degreeValues A 4).image (A.sum - ·)
  have hnot := midpoint_not_reachable hA hnd (d := 4) (by decide) hc.symm hs
  have hmiss : s ∉ U := by
    simp only [U, Finset.mem_union, Finset.mem_image, mem_degreeValues]
    rintro (h | ⟨t, ht, he⟩)
    · exact hnot h
    · have hss : A.sum - s = s := by rw [← hs, add_sub_cancel_right]
      have hts : t = s := sub_right_injective (he.trans hss.symm)
      exact hnot (hts ▸ ht)
  have hlt' : U.card < (Finset.univ : Finset (ZMod N)).card :=
    Finset.card_lt_card (Finset.ssubset_univ_iff.mpr (fun h => hmiss (h ▸ Finset.mem_univ s)))
  have hlt : U.card < N := by simpa using hlt'
  change (degreeValues A 4 ∪ (degreeValues A 4).image (A.sum - ·)).card < N at hlt
  rw [card_complementary_union hA hnd (d := 4) (e := 4) hc.symm, hc] at hlt
  change 70 + (repeatedValues A hnd 4).card + (repeatedValues A hnd 4).card < N at hlt
  omega

end CyclicMultisetSum
