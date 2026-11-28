import CyclicMultisetSum.Problem
import Mathlib.Data.Multiset.Powerset
import Mathlib.Data.Fintype.Card

/-! Translation invariance and the subset-sum bound from the parity chapter. -/

namespace CyclicMultisetSum

section Affine

variable {G H : Type*} [AddCommMonoid G] [AddCommMonoid H]

private theorem sum_map_affine (B : Multiset G) (f : G →+ H) (c : H) :
    (B.map fun x => f x + c).sum = f B.sum + B.card • c := by
  induction B using Multiset.induction_on with
  | empty => simp
  | cons x B ih =>
    rw [Multiset.map_cons, Multiset.sum_cons, ih, Multiset.sum_cons, f.map_add,
      Multiset.card_cons, add_nsmul, one_nsmul]
    ac_rfl

omit [AddCommMonoid G] [AddCommMonoid H] in
theorem exists_supported_preimage (f : G → H) (A : Multiset G) (B : Multiset H)
    (hB : ∀ x ∈ B, x ∈ A.map f) :
    ∃ C : Multiset G, (∀ x ∈ C, x ∈ A) ∧ C.map f = B := by
  induction B using Multiset.induction_on with
  | empty => exact ⟨0, by simp, by simp⟩
  | cons x B ih =>
    obtain ⟨y, hy, rfl⟩ := Multiset.mem_map.mp (hB x (Multiset.mem_cons_self _ _))
    obtain ⟨C, hC, hmap⟩ := ih fun z hz => hB z (Multiset.mem_cons_of_mem hz)
    refine ⟨y ::ₘ C, ?_, by simp [hmap]⟩
    intro z hz
    rcases Multiset.mem_cons.mp hz with rfl | hz
    · exact hy
    · exact hC z hz

/-- Injective additive maps followed by a translation preserve validity.
This includes translations and multiplication by units in cyclic groups. -/
theorem Valid.map_affine {K : Type*} [AddCancelCommMonoid K] {A : Multiset G} (hA : Valid A)
    (f : G →+ K) (hf : Function.Injective f) (c : K) :
    Valid (A.map fun x => f x + c) := by
  intro B hB hcard hsum
  obtain ⟨C, hC, rfl⟩ := exists_supported_preimage _ A B hB
  have hc : C.card = A.card := by simpa using hcard
  rw [sum_map_affine, sum_map_affine, hc] at hsum
  have hs : C.sum = A.sum := hf (add_right_cancel hsum)
  rw [hA C hC hc hs]

end Affine

section SubsetSums

variable {G : Type*} [AddCommGroup G]

/-- With zero available as padding, even subset sums of different sizes are distinct. -/
theorem Valid.subset_sums_injective {A : Multiset G} (hA : Valid (0 ::ₘ A)) (h0 : 0 ∉ A)
    {B C : Multiset G} (hB : B ≤ A) (hC : C ≤ A) (hsum : B.sum = C.sum) : B = C := by
  classical
  have aux : ∀ {X Y : Multiset G}, X ≤ A → Y ≤ A → X.card ≤ Y.card →
      X.sum = Y.sum → X = Y := by
    intro X Y hx hy hcard hsum
    let P := X + Multiset.replicate (Y.card - X.card) (0 : G)
    have hP : P = Y := hA.protect (hy.trans (Multiset.le_cons_self _ _))
      (fun x hx' => by
        rcases Multiset.mem_add.mp hx' with hm | hm
        · exact Multiset.mem_cons_of_mem (Multiset.mem_of_le hx hm)
        · exact Multiset.mem_cons.mpr (Or.inl (Multiset.mem_replicate.mp hm).2))
      (by simp [P, Nat.add_sub_of_le hcard]) (by simpa [P] using hsum)
    have hx0 : 0 ∉ X := fun hx0 => h0 (Multiset.mem_of_le hx hx0)
    have hy0 : 0 ∉ Y := fun hy0 => h0 (Multiset.mem_of_le hy hy0)
    have hfilter := congrArg (Multiset.filter (· ≠ (0 : G))) hP
    have hfx : X.filter (· ≠ (0 : G)) = X :=
      Multiset.filter_eq_self.mpr fun x hx' he => hx0 (he ▸ hx')
    have hfy : Y.filter (· ≠ (0 : G)) = Y :=
      Multiset.filter_eq_self.mpr fun x hy' he => hy0 (he ▸ hy')
    have hfzero : (Multiset.replicate (Y.card - X.card) (0 : G)).filter (· ≠ 0) = 0 := by
      apply Multiset.filter_eq_nil.mpr
      intro x hx
      simp [(Multiset.mem_replicate.mp hx).2]
    simpa [P, hfx, hfy, hfzero] using hfilter
  rcases le_total B.card C.card with h | h
  · exact aux hB hC h hsum
  · exact (aux hC hB h hsum.symm).symm

/-- All subset sums, with no restriction on the number of terms. -/
def subsetValues [DecidableEq G] (A : Multiset G) (hnd : A.Nodup) : Finset G :=
  (⟨A.powerset, Multiset.nodup_powerset.mpr hnd⟩ : Finset (Multiset G)).image Multiset.sum

theorem mem_subsetValues [DecidableEq G] {A : Multiset G} {hnd : A.Nodup} {x : G} :
    x ∈ subsetValues A hnd ↔ ∃ B : Multiset G, B ≤ A ∧ B.sum = x := by
  simp [subsetValues, Multiset.mem_powerset]

theorem card_subsetValues [DecidableEq G] {A : Multiset G}
    (hA : Valid (0 ::ₘ A)) (h0 : 0 ∉ A) (hnd : A.Nodup) :
    (subsetValues A hnd).card = 2 ^ A.card := by
  unfold subsetValues
  rw [Finset.card_image_of_injOn]
  · exact Multiset.card_powerset A
  · intro B hB C hC he
    change B ∈ A.powerset at hB
    change C ∈ A.powerset at hC
    exact hA.subset_sums_injective h0 (Multiset.mem_powerset.mp hB) (Multiset.mem_powerset.mp hC) he

/-- Lower bound obtained by translating one point to zero and counting all subsets
of the other labels. -/
theorem Valid.pow_card_sub_one_le {A : Multiset G} [Fintype G] (hA : Valid A)
    (hnd : A.Nodup) (hpos : 0 < A.card) : 2 ^ (A.card - 1) ≤ Fintype.card G := by
  classical
  have hne : A ≠ 0 := fun h => by simp [h] at hpos
  obtain ⟨a, ha⟩ := Multiset.exists_mem_of_ne_zero hne
  obtain ⟨B, rfl⟩ := Multiset.exists_cons_of_mem ha
  let T := B.map (· + -a)
  have hv : Valid (0 ::ₘ T) := by
    simpa [T] using hA.map_affine (AddMonoidHom.id G) (fun _ _ h => h) (-a)
  have hb := (Multiset.nodup_cons.mp hnd).1
  have ht : 0 ∉ T := by
    intro h
    obtain ⟨x, hx, he⟩ := Multiset.mem_map.mp h
    exact hb ((eq_of_sub_eq_zero (by simpa [sub_eq_add_neg] using he)) ▸ hx)
  have hTnd : T.Nodup := (Multiset.nodup_map_iff_of_injective (fun _ _ h => add_right_cancel h)).mpr
    (Multiset.nodup_cons.mp hnd).2
  have hbound := Finset.card_le_univ (subsetValues T hTnd)
  rw [card_subsetValues hv ht hTnd] at hbound
  simpa [T] using hbound

/-- In particular, eight valid distinct residues require at least 128 residues. -/
theorem order_at_least_128 {N : ℕ} (hN : HasValidEight N) : 128 ≤ N := by
  obtain ⟨hpos, A, hnd, hc, hA⟩ := hN
  letI : NeZero N := ⟨Nat.ne_of_gt hpos⟩
  have h := hA.pow_card_sub_one_le hnd (by omega)
  simpa [hc, ZMod.card] using h

end SubsetSums

end CyclicMultisetSum
