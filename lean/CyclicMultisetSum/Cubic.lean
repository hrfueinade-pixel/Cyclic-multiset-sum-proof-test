import CyclicMultisetSum.Packing
import Mathlib.Algebra.Order.BigOperators.Group.Finset

/-! The repeated cubic lower bound in Lemma 2. -/

namespace CyclicMultisetSum

open Finset

variable {G : Type*} [AddCommGroup G] [DecidableEq G]

omit [AddCommGroup G] [DecidableEq G] in
private theorem pair_le {A : Multiset G} {x y : G}
    (hx : x ∈ A) (hy : y ∈ A) (hne : x ≠ y) : x ::ₘ y ::ₘ 0 ≤ A := by
  apply (Multiset.le_iff_subset (by simp [hne])).mpr
  intro z hz
  have hh : z = x ∨ z = y := by simpa using hz
  rcases hh with rfl | rfl
  · exact hx
  · exact hy

/-- Ordered differences of distinct points of a valid multiset are unique
when doubling is injective. -/
theorem Valid.ordered_difference_unique {A : Multiset G} (hA : Valid A)
    (double_inj : ∀ ⦃x y⦄, x ∈ A → y ∈ A → x + x = y + y → x = y)
    {a b c d : G} (ha : a ∈ A) (hb : b ∈ A) (hc : c ∈ A) (hd : d ∈ A)
    (hab : a ≠ b) (hcd : c ≠ d) (he : a - b = c - d) : a = c ∧ b = d := by
  have hsum : a + d = c + b := (sub_eq_sub_iff_add_eq_add).mp he
  by_cases had : a = d
  · subst d
    by_cases hcb : c = b
    · subst c
      exact (hab (double_inj ha hb hsum)).elim
    · have hEq : a ::ₘ a ::ₘ 0 = c ::ₘ b ::ₘ 0 :=
        hA.protect (pair_le hc hb hcb) (by
          intro x hx
          have e : x = a := by simpa using hx
          exact e ▸ ha) (by simp) (by simpa using hsum)
      have hmem : c ∈ a ::ₘ a ::ₘ (0 : Multiset G) := hEq ▸
        (by simp : c ∈ c ::ₘ b ::ₘ (0 : Multiset G))
      exact (hcd (by simpa using hmem)).elim
  · have hEq : c ::ₘ b ::ₘ 0 = a ::ₘ d ::ₘ 0 :=
      hA.protect (pair_le ha hd had) (by
        intro x hx
        have hh : x = c ∨ x = b := by simpa using hx
        exact hh.elim (· ▸ hc) (· ▸ hb)) (by simp) (by simpa using hsum.symm)
    have hmem : c ∈ a ::ₘ d ::ₘ (0 : Multiset G) := hEq ▸
      (by simp : c ∈ c ::ₘ b ::ₘ (0 : Multiset G))
    have hca : c = a := (show c = a ∨ c = d by simpa using hmem).resolve_right hcd
    rw [hca] at hsum
    exact ⟨hca.symm, (add_left_cancel hsum).symm⟩

omit [AddCommGroup G] in
private theorem card_biUnion_lower {ι : Type*} [DecidableEq ι] (S : Finset ι)
    (V : ι → Finset G) (m : ℕ) (hcard : ∀ i ∈ S, (V i).card = m)
    (hpair : ∀ i ∈ S, ∀ j ∈ S, i ≠ j → (V i ∩ V j).card ≤ 1) :
    S.card * m ≤ (S.biUnion V).card + S.card.choose 2 := by
  induction S using Finset.induction_on with
  | empty => simp
  | insert a S ha ih =>
    have hold := ih (fun i hi => hcard i (Finset.mem_insert_of_mem hi))
      (fun i hi j hj hne => hpair i (Finset.mem_insert_of_mem hi) j
        (Finset.mem_insert_of_mem hj) hne)
    have he : V a ∩ S.biUnion V = S.biUnion fun b => V a ∩ V b := by
      ext z
      simp only [Finset.mem_inter, Finset.mem_biUnion]
      constructor
      · rintro ⟨hz, b, hb, hzb⟩
        exact ⟨b, hb, hz, hzb⟩
      · rintro ⟨b, hb, hz, hzb⟩
        exact ⟨hz, b, hb, hzb⟩
    have hoverlap : (V a ∩ S.biUnion V).card ≤ S.card := by
      rw [he]
      apply Finset.card_biUnion_le.trans
      simpa using Finset.sum_le_sum (fun b hb => hpair a (Finset.mem_insert_self a S)
        b (Finset.mem_insert_of_mem hb) (fun h => ha (h.symm ▸ hb)))
    have hunion := Finset.card_union_add_card_inter (V a) (S.biUnion V)
    rw [hcard a (Finset.mem_insert_self a S)] at hunion
    rw [Finset.card_insert_of_notMem ha, Finset.biUnion_insert,
      Nat.choose_succ_succ' _ 1, Nat.choose_one_right, Nat.add_mul, Nat.one_mul]
    change S.card * m + m ≤ (V a ∪ S.biUnion V).card + (S.card + S.card.choose 2)
    omega

/-- The translates `2a + A` contribute at least one incidence per ordered pair,
with at most one overlap per unordered pair of distinct centers. -/
theorem cubic_repeated_lower [Fintype G] {A : Multiset G}
    (hA : Valid A) (hnd : A.Nodup)
    (hdouble : ∀ ⦃x y⦄, x ∈ A → y ∈ A → x + x = y + y → x = y) :
    A.card * A.card ≤ (repeatedValues A hnd 3).card + A.card.choose 2 := by
  let S := A.toFinset
  let V := fun a => S.image (fun b => a + a + b)
  have hScard : S.card = A.card := Multiset.toFinset_card_of_nodup hnd
  have hVcard : ∀ a ∈ S, (V a).card = A.card := by
    intro a _
    change (S.image (fun b => a + a + b)).card = A.card
    rw [Finset.card_image_of_injective _ (fun _ _ h => add_left_cancel h), hScard]
  have hpair : ∀ a ∈ S, ∀ b ∈ S, a ≠ b → (V a ∩ V b).card ≤ 1 := by
    intro a ha b hb hab
    apply Finset.card_le_one.mpr
    intro x hx y hy
    simp only [V, Finset.mem_inter, Finset.mem_image] at hx hy
    obtain ⟨⟨c, hc, hcx⟩, ⟨d, hd, hdx⟩⟩ := hx
    obtain ⟨⟨e, he, hey⟩, ⟨f, hf, hfy⟩⟩ := hy
    have hdouble_ab : a + a ≠ b + b :=
      fun h => hab (hdouble (Multiset.mem_toFinset.mp ha) (Multiset.mem_toFinset.mp hb) h)
    have hcd : c ≠ d := fun h => hdouble_ab
      (add_right_cancel (b := d) (by simpa [h] using hcx.trans hdx.symm))
    have hef : e ≠ f := fun h => hdouble_ab
      (add_right_cancel (b := f) (by simpa [h] using hey.trans hfy.symm))
    have hdiff₁ : c - d = (b + b) - (a + a) := by
      apply sub_eq_sub_iff_add_eq_add.mpr
      simpa [add_comm] using hcx.trans hdx.symm
    have hdiff₂ : e - f = (b + b) - (a + a) := by
      apply sub_eq_sub_iff_add_eq_add.mpr
      simpa [add_comm] using hey.trans hfy.symm
    have hce := (hA.ordered_difference_unique hdouble
      (Multiset.mem_toFinset.mp hc) (Multiset.mem_toFinset.mp hd)
      (Multiset.mem_toFinset.mp he) (Multiset.mem_toFinset.mp hf) hcd hef
      (hdiff₁.trans hdiff₂.symm)).1
    calc
      x = a + a + c := hcx.symm
      _ = a + a + e := by rw [hce]
      _ = y := hey
  have hbound := card_biUnion_lower S V A.card hVcard hpair
  rw [hScard] at hbound
  have hsub : S.biUnion V ⊆ repeatedValues A hnd 3 := by
    intro z hz
    obtain ⟨a, ha, haz⟩ := Finset.mem_biUnion.mp hz
    obtain ⟨b, hb, rfl⟩ := Finset.mem_image.mp haz
    have ha' : a ∈ A := Multiset.mem_toFinset.mp ha
    have hb' : b ∈ A := Multiset.mem_toFinset.mp hb
    apply (mem_repeatedValues hA hnd).mpr
    refine ⟨a ::ₘ a ::ₘ b ::ₘ 0, ?_, by simp, by simp [add_assoc], by simp⟩
    intro x hx
    have hh : x = a ∨ x = b := by simpa using hx
    exact hh.elim (· ▸ ha') (· ▸ hb')
  exact hbound.trans (Nat.add_le_add_right (Finset.card_le_card hsub) _)

/-- In odd order the 64 repeated cubic words have at least 36 distinct values. -/
theorem odd_cubic_repeated_lower {N : ℕ} [NeZero N] {A : Multiset (ZMod N)}
    (hodd : Odd N) (hA : Valid A) (hnd : A.Nodup) (hc : A.card = 8) :
    36 ≤ (repeatedValues A hnd 3).card := by
  have h := cubic_repeated_lower hA hnd (by
    intro x y _ _ he
    exact odd_double_injective hodd he)
  rw [hc] at h
  change 64 ≤ (repeatedValues A hnd 3).card + 28 at h
  omega

end CyclicMultisetSum
