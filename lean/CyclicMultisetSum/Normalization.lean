import CyclicMultisetSum.Search

/-! Affine normalization and its connection to the two-point search roots. -/

namespace CyclicMultisetSum

open CyclicSearch

theorem point_coprime {x : Point n} :
    isUnitResidue x = true ↔ Nat.Coprime x.val (n + 1) := by
  simp [isUnitResidue, Nat.Coprime]

private theorem affine_pair {A : Multiset (Residue n)} {x y : Point n}
    (hnorm : checkNormalization (n + 1) = true)
    (hV : Valid A) (hN : A.Nodup) (hx : asResidue x ∈ A) (hy : asResidue y ∈ A) (hn : x ≠ y) :
    ∃ (B : Multiset (Residue n)) (r : Point n), Valid B ∧ B.Nodup ∧ B.card = A.card ∧
      (0 : Residue n) ∈ B ∧ asResidue r ∈ B ∧ isRoot r = true ∧
      (isUnitResidue (y - x) = true → r.val = 1) := by
  let d := y - x
  have hd : d.val ≠ 0 := fun he => hn (sub_eq_zero.mp (Fin.ext he)).symm
  unfold checkNormalization at hnorm
  have hcheck := List.all_eq_true.mp hnorm d (List.mem_finRange d)
  have hw : ∃ u, isUnitResidue u = true ∧
      (if isUnitResidue d then (u * d).val == 1 else isRoot (u * d)) = true := by
    have hb : (d.val == 0) = false := Bool.eq_false_iff.mpr fun he => hd (beq_iff_eq.mp he)
    rw [hb, Bool.false_or] at hcheck
    obtain ⟨u, hu, hr⟩ := List.any_eq_true.mp hcheck
    exact ⟨u, (List.mem_filter.mp hu).2, hr⟩
  obtain ⟨u, hu, hr⟩ := hw
  have hu' := point_coprime.mp hu
  let f : Residue n →+ Residue n :=
    { toFun := fun z => (u.val : Residue n) * z
      map_zero' := mul_zero _
      map_add' := mul_add _ }
  let t := -f (asResidue x)
  let B := A.map (fun z => f z + t)
  let r := u * d
  have huCast : (u.val : Residue n) = asResidue u := by
    apply Fin.ext
    exact Nat.mod_eq_of_lt u.isLt
  have hfr : f (asResidue d) = asResidue r := by
    change (u.val : Residue n) * asResidue d = asResidue r
    rw [huCast]
  have hf : Function.Injective f := coprime_mul_injective hu'
  refine ⟨B, r, hV.map_affine f hf t, (Multiset.nodup_map_iff_of_injective ?_).mpr hN,
    Multiset.card_map _ _, ?_, ?_, ?_, ?_⟩
  · intro a b he
    exact hf (add_right_cancel he)
  · exact Multiset.mem_map.mpr ⟨asResidue x, hx, add_neg_cancel _⟩
  · refine Multiset.mem_map.mpr ⟨asResidue y, hy, ?_⟩
    change f (asResidue y) + -f (asResidue x) = _
    rw [← sub_eq_add_neg, ← map_sub f]
    exact hfr
  · split at hr
    · have he : r.val = 1 := beq_iff_eq.mp hr
      simp [isRoot, he, Nat.mod_one]
    · exact hr
  · intro he
    change isUnitResidue d = true at he
    rw [if_pos he] at hr
    exact beq_iff_eq.mp hr

theorem search_from_root_complete {A : Multiset (Residue n)} {r : Point n}
    (hV : Valid A) (hN : A.Nodup) (hcard : A.card = terms) (hsize : 2 ≤ terms)
    (hz : (0 : Residue n) ∈ A) (hr : asResidue r ∈ A) (hroot : isRoot r = true)
    (hcompat : ∀ x : Point n, asResidue x ∈ A → x ≠ 0 → x ≠ r →
      allowedWithRoot 0 r x = true) :
    searchFromPair terms 0 r = true := by
  have hrne : r ≠ 0 := by
    intro he
    simp [he, isRoot] at hroot
  obtain ⟨C, rfl⟩ := Multiset.exists_cons_of_mem hr
  have hzC : (0 : Residue n) ∈ C :=
    (Multiset.mem_cons.mp hz).resolve_left (Ne.symm hrne)
  obtain ⟨B, rfl⟩ := Multiset.exists_cons_of_mem hzC
  let a := Candidate.mkFor terms r
  let z : Point n := ⟨0, Nat.succ_pos n⟩
  let T := emptyTable (n + 1) terms
  let T₀ := extendTable T (Candidate.mkFor terms z)
    (extendLevel T (Candidate.mkFor terms z) ⟨terms, by omega⟩)
  let T₁ := extendTable T₀ a (extendLevel T₀ a ⟨terms, by omega⟩)
  let xs := ((List.finRange (n + 1)).map (Candidate.mkFor terms)).filter
    (fun p => allowedWithRoot z a.point p.point)
  change search T₁ r xs (terms - 2) = true
  have hT₀ := extendTable_spec (emptyTable_spec n terms) (mkFor_spec z terms)
  have hT₁ := extendTable_spec hT₀ (mkFor_spec r terms)
  have hnorm : B + (asResidue r ::ₘ 0 ::ₘ 0) = asResidue r ::ₘ 0 ::ₘ B := by
    rw [Multiset.add_comm, Multiset.cons_add, Multiset.cons_add, Multiset.zero_add]
  apply search_complete (terms - 2) hT₁ (by
    change asResidue r = (asResidue r ::ₘ (0 : Residue n) ::ₘ 0).sum
    simp) ?_ ?_
    (hnorm.symm ▸ hV) (hnorm.symm ▸ hN) (hnorm.symm ▸ hcard) (by
      simp only [Multiset.card_cons] at hcard
      omega)
  · intro p hp
    obtain ⟨x, _, rfl⟩ := List.mem_map.mp (List.mem_filter.mp hp).1
    exact mkFor_spec x terms
  · intro x hx
    let p : Point n := x
    refine ⟨Candidate.mkFor terms p, List.mem_filter.mpr ⟨
      List.mem_map.mpr ⟨p, List.mem_finRange p, rfl⟩, ?_⟩, rfl⟩
    have hnd := Multiset.nodup_cons.mp hN
    apply hcompat p (Multiset.mem_cons_of_mem (Multiset.mem_cons_of_mem hx))
    · exact fun e => (Multiset.nodup_cons.mp hnd.2).1 (e ▸ hx)
    · exact fun e => hnd.1 (Multiset.mem_cons_of_mem (e ▸ hx))

theorem exists_normalized {A : Multiset (Residue n)}
    (hnorm : checkNormalization (n + 1) = true) (hV : Valid A) (hN : A.Nodup)
    (hcard : A.card = terms) (hsize : 2 ≤ terms) :
    ∃ (B : Multiset (Residue n)) (r : Point n),
      Valid B ∧ B.Nodup ∧ B.card = terms ∧ (0 : Residue n) ∈ B ∧
        asResidue r ∈ B ∧ isRoot r = true ∧
        (∀ x : Point n, asResidue x ∈ B → x ≠ 0 → x ≠ r → allowedWithRoot 0 r x = true) := by
  have hne : A ≠ 0 := by intro h; simp [h] at hcard; omega
  obtain ⟨x, hx⟩ := Multiset.exists_mem_of_ne_zero hne
  obtain ⟨C, hC⟩ := Multiset.exists_cons_of_mem hx
  have hCne : C ≠ 0 := by
    intro h
    rw [hC, h, Multiset.card_cons, Multiset.card_zero] at hcard
    omega
  obtain ⟨y, hy⟩ := Multiset.exists_mem_of_ne_zero hCne
  have hxy : x ≠ y := fun he => (Multiset.nodup_cons.mp (hC ▸ hN)).1 (he.symm ▸ hy)
  obtain ⟨B, r, hB, hBN, hBc, hBz, hBr, hroot, _⟩ :=
    affine_pair (x := x) (y := y) hnorm hV hN hx
      (hC.symm ▸ Multiset.mem_cons_of_mem hy) hxy
  by_cases hun : ∃ x y : Point n, asResidue x ∈ B ∧ asResidue y ∈ B ∧
      x ≠ y ∧ isUnitResidue (y - x) = true
  · obtain ⟨x, y, hx, hy, hxy, hunit⟩ := hun
    obtain ⟨D, q, hD, hDN, hDc, hDz, hDq, hqr, hq⟩ :=
      affine_pair hnorm hB hBN hx hy hxy
    refine ⟨D, q, hD, hDN, hDc.trans (hBc.trans hcard), hDz, hDq, hqr, ?_⟩
    intro p _ hp0 hpq
    simp [allowedWithRoot, hp0, hpq, hq hunit]
  · refine ⟨B, r, hB, hBN, hBc.trans hcard, hBz, hBr, hroot, ?_⟩
    intro p hp hp0 hpr
    have hpu : isUnitResidue p = false := Bool.eq_false_iff.mpr fun he => by
      apply hun
      exact ⟨0, p, hBz, hp, hp0.symm, by simpa using he⟩
    have hru : isUnitResidue (p - r) = false :=
      Bool.eq_false_iff.mpr fun he => hun ⟨r, p, hBr, hp, hpr.symm, he⟩
    simp [allowedWithRoot, hp0, hpr, hpu, hru]

theorem hasNormalizedSet_complete {A : Multiset (Residue n)}
    (hnorm : checkNormalization (n + 1) = true) (hV : Valid A) (hN : A.Nodup)
    (hcard : A.card = terms) (hsize : 2 ≤ terms) :
    hasNormalizedSet (n + 1) terms = true := by
  obtain ⟨B, r, hB, hBn, hBc, hz, hr, hroot, hcompat⟩ :=
    exists_normalized hnorm hV hN hcard hsize
  unfold hasNormalizedSet
  apply List.any_eq_true.mpr
  exact ⟨r, List.mem_finRange r, Bool.and_eq_true_iff.mpr
    ⟨hroot, search_from_root_complete hB hBn hBc hsize hz hr hroot hcompat⟩⟩

end CyclicMultisetSum
