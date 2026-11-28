import CyclicMultisetSum.SubsetSums
import CyclicMultisetSum.Cubic

/-! The initial packing bound used before the parity exclusions. -/

namespace CyclicMultisetSum

variable {G : Type*} [AddCommGroup G] [DecidableEq G] [Fintype G]

/-- Repeated cubic values outside the original labels avoid the subset cube
of the nonzero labels. -/
private theorem repeated_outside_avoids_cube {B : Multiset G}
    (hA : Valid (0 ::ₘ B)) (hn : (0 ::ₘ B).Nodup) {x : G}
    (hrep : x ∈ repeatedValues (0 ::ₘ B) hn 3) (hx : x ∉ 0 ::ₘ B) :
    x ∉ subsetValues B (Multiset.nodup_cons.mp hn).2 := by
  intro hcube
  obtain ⟨C, hC, hsum⟩ := mem_subsetValues.mp hcube
  have hCA := hC.trans (Multiset.le_cons_self B 0)
  obtain ⟨W, hW, hwcard, hwsum, hwrep⟩ := (mem_repeatedValues hA hn).mp hrep
  by_cases hsmall : C.card < 2
  · have hc : C.card = 0 ∨ C.card = 1 := by omega
    rcases hc with hc | hc
    · rw [Multiset.card_eq_zero.mp hc, Multiset.sum_zero] at hsum
      exact hx (hsum ▸ Multiset.mem_cons_self _ _)
    · obtain ⟨a, rfl⟩ := Multiset.card_eq_one.mp hc
      have hm : a ∈ 0 ::ₘ B := Multiset.mem_of_le hCA (by simp)
      exact hx ((by simpa using hsum : a = x) ▸ hm)
  · by_cases htwo : C.card = 2
    · have hle : (0 : G) ::ₘ C ≤ 0 ::ₘ B := Multiset.cons_le_cons _ hC
      have hEq : W = 0 ::ₘ C := hA.protect hle hW
        (by simp [hwcard, htwo]) (by simpa [hsum] using hwsum)
      exact hwrep (hEq ▸ Multiset.nodup_of_le hle hn)
    · have hge : 3 ≤ C.card := by omega
      let W' := W + Multiset.replicate (C.card - 3) (0 : G)
      have hsub : ∀ y ∈ W', y ∈ 0 ::ₘ B := by
        intro y hy
        rcases Multiset.mem_add.mp hy with hy | hy
        · exact hW y hy
        · exact Multiset.mem_cons.mpr (Or.inl (Multiset.mem_replicate.mp hy).2)
      have hEq : W' = C := hA.protect hCA hsub
        (by simp [W', hwcard, Nat.add_sub_of_le hge]) (by simp [W', hwsum, hsum])
      exact hwrep (Multiset.nodup_of_le (Multiset.le_add_right _ _)
        (hEq ▸ Multiset.nodup_of_le hCA hn))

theorem normalized_subset_cubic_packing {B : Multiset G}
    (hA : Valid (0 ::ₘ B)) (hn : (0 ::ₘ B).Nodup) (hsize : 6 ≤ (0 ::ₘ B).card) :
    2 ^ B.card + 2 * (repeatedValues (0 ::ₘ B) hn 3 \ (0 ::ₘ B).toFinset).card ≤ Fintype.card G := by
  let A := (0 : G) ::ₘ B
  let S := subsetValues B (Multiset.nodup_cons.mp hn).2
  let E := repeatedValues A hn 3 \ A.toFinset
  let E' := E.image (A.sum - ·)
  have hS : S.card = 2 ^ B.card :=
    card_subsetValues hA (Multiset.nodup_cons.mp hn).1 (Multiset.nodup_cons.mp hn).2
  have hE : E'.card = E.card :=
    Finset.card_image_of_injective _ sub_right_injective
  have hcomp : ∀ z ∈ S, A.sum - z ∈ S := by
    intro z hz
    obtain ⟨C, hC, rfl⟩ := mem_subsetValues.mp hz
    obtain ⟨D, hB⟩ := Multiset.le_iff_exists_add.mp hC
    refine mem_subsetValues.mpr ⟨D, ?_, ?_⟩
    · rw [hB]
      exact Multiset.le_add_left _ _
    · simp [A, hB, add_comm C.sum]
  have hSE : Disjoint S E := by
    apply Finset.disjoint_left.mpr
    intro x hx hy
    obtain ⟨hrep, hnot⟩ := Finset.mem_sdiff.mp hy
    exact repeated_outside_avoids_cube hA hn hrep (fun h => hnot (Multiset.mem_toFinset.mpr h)) hx
  have hSE' : Disjoint S E' := by
    apply Finset.disjoint_left.mpr
    intro z hz hz'
    obtain ⟨y, hy, rfl⟩ := Finset.mem_image.mp hz'
    exact Finset.disjoint_left.mp hSE (by simpa using hcomp _ hz) hy
  have hEE' : Disjoint E E' := by
    apply Finset.disjoint_left.mpr
    intro z hz hz'
    obtain ⟨y, hy, rfl⟩ := Finset.mem_image.mp hz'
    obtain ⟨C, hC, hc, hcs, hCn⟩ :=
      (mem_repeatedValues hA hn).mp (Finset.mem_sdiff.mp hz).1
    obtain ⟨D, hD, hd, hds, _⟩ :=
      (mem_repeatedValues hA hn).mp (Finset.mem_sdiff.mp hy).1
    let W := C + D + Multiset.replicate (A.card - 6) (0 : G)
    have hW : ∀ x ∈ W, x ∈ A := by
      intro x hx
      rcases Multiset.mem_add.mp hx with h | h
      · exact (Multiset.mem_add.mp h).elim (hC x) (hD x)
      · exact Multiset.mem_cons.mpr (Or.inl (Multiset.mem_replicate.mp h).2)
    change 6 ≤ A.card at hsize
    have hEq : W = A := hA W hW
      (by
        change (C + D + Multiset.replicate (A.card - 6) (0 : G)).card = A.card
        simp only [Multiset.card_add, Multiset.card_replicate, hc, hd]
        exact Nat.add_sub_of_le hsize)
      (by simp [W, hcs, hds, A])
    have hle : C ≤ W := (Multiset.le_add_right _ _).trans (Multiset.le_add_right _ _)
    exact hCn (Multiset.nodup_of_le hle (hEq ▸ hn))
  have hU := Finset.card_le_univ (S ∪ E ∪ E')
  rw [Finset.card_union_of_disjoint (Finset.disjoint_union_left.mpr ⟨hSE', hEE'⟩),
    Finset.card_union_of_disjoint hSE, hS, hE] at hU
  change 2 ^ B.card + 2 * E.card ≤ Fintype.card G
  omega

/-- The subset cube and both copies of the exterior cubic values fit into
the group. Injective doubling on the labels is the no-antipodes hypothesis. -/
theorem packing_bound_without_antipodes {A : Multiset G} (hA : Valid A) (hn : A.Nodup)
    (hsize : 6 ≤ A.card)
    (hdouble : ∀ ⦃x y⦄, x ∈ A → y ∈ A → x + x = y + y → x = y) :
    2 ^ (A.card - 1) + 2 * (A.card * A.card - A.card.choose 2 - A.card) ≤ Fintype.card G := by
  have hne : A ≠ 0 := by
    intro h
    simp [h] at hsize
  obtain ⟨a, ha⟩ := Multiset.exists_mem_of_ne_zero hne
  obtain ⟨B, rfl⟩ := Multiset.exists_cons_of_mem ha
  let T := B.map (· + -a)
  have he : (a ::ₘ B).map (· + -a) = 0 ::ₘ T := by simp [T]
  have hv : Valid (0 ::ₘ T) := by
    simpa [he] using hA.map_affine (AddMonoidHom.id G) (fun _ _ h => h) (-a)
  have hnd : (0 ::ₘ T).Nodup := by
    rw [← he]
    exact (Multiset.nodup_map_iff_of_injective (fun _ _ h => add_right_cancel h)).mpr hn
  have hd : ∀ ⦃x y⦄, x ∈ 0 ::ₘ T → y ∈ 0 ::ₘ T → x + x = y + y → x = y := by
    intro x y hx hy hxy
    rw [← he] at hx hy
    obtain ⟨u, hu, rfl⟩ := Multiset.mem_map.mp hx
    obtain ⟨v, hv, rfl⟩ := Multiset.mem_map.mp hy
    have huv : u + u + (-a + -a) = v + v + (-a + -a) := by
      calc
        _ = (u + -a) + (u + -a) := by ac_rfl
        _ = (v + -a) + (v + -a) := hxy
        _ = _ := by ac_rfl
    rw [hdouble hu hv (add_right_cancel huv)]
  let m := (0 ::ₘ T).card
  have hm : m = (a ::ₘ B).card := by simp [m, T]
  have htCard : T.card = (a ::ₘ B).card - 1 := by simp [T]
  have hsize' : 6 ≤ m := hm.symm ▸ hsize
  have hpack := normalized_subset_cubic_packing hv hnd hsize'
  have hCubic := cubic_repeated_lower hv hnd hd
  let U := repeatedValues (0 ::ₘ T) hnd 3
  let E := U \ (0 ::ₘ T).toFinset
  have hCubic' : m * m ≤ U.card + m.choose 2 := hCubic
  have hE : U.card ≤ E.card + m := by
    have h := Finset.card_le_card_sdiff_add_card (s := U) (t := (0 ::ₘ T).toFinset)
    rwa [Multiset.toFinset_card_of_nodup hnd] at h
  have hlower : m * m - m.choose 2 - m ≤ E.card := by omega
  rw [← htCard, ← hm]
  exact (Nat.add_le_add_left (Nat.mul_le_mul_left 2 hlower) _).trans hpack

/-- The six-point bound used to reduce the seven-point search. -/
theorem six_point_order_at_least_62 {N : ℕ} [NeZero N] {A : Multiset (ZMod N)}
    (hA : Valid A) (hn : A.Nodup) (hc : A.card = 6)
    (hd : ∀ ⦃x y⦄, x ∈ A → y ∈ A → x + x = y + y → x = y) : 62 ≤ N := by
  have h := packing_bound_without_antipodes hA hn (by omega) hd
  rw [hc, ZMod.card] at h
  exact h

/-- The initial eight-point bound in the absence of antipodal pairs. -/
theorem eight_point_order_at_least_184 {N : ℕ} [NeZero N] {A : Multiset (ZMod N)}
    (hA : Valid A) (hn : A.Nodup) (hc : A.card = 8)
    (hd : ∀ ⦃x y⦄, x ∈ A → y ∈ A → x + x = y + y → x = y) : 184 ≤ N := by
  have h := packing_bound_without_antipodes hA hn (by omega) hd
  rw [hc, ZMod.card] at h
  exact h

/-- In odd order there are no distinct labels with the same double. -/
theorem odd_eight_point_order_at_least_184 {N : ℕ} (hodd : Odd N)
    (hN : HasValidEight N) : 184 ≤ N := by
  obtain ⟨hpos, A, hnd, hc, hA⟩ := hN
  letI : NeZero N := ⟨Nat.ne_of_gt hpos⟩
  apply eight_point_order_at_least_184 hA hnd hc
  intro x y _ _ he
  exact odd_double_injective hodd he

end CyclicMultisetSum
