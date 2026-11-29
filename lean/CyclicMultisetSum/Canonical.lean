import CyclicMultisetSum.Normalization
import Mathlib.Data.Nat.Find

/-! Correctness of the symmetry reduction for the unit-root search. -/

namespace CyclicMultisetSum

open CyclicSearch

private def UnitRootWitness (n k : ℕ) : Prop :=
  ∃ (A : Multiset (Residue (n + 1))) (x : Point (n + 1)),
    Valid A ∧ A.Nodup ∧ A.card = 8 ∧
      (0 : Residue (n + 1)) ∈ A ∧ (1 : Residue (n + 1)) ∈ A ∧
      asResidue x ∈ A ∧ x ≠ 0 ∧ x ≠ 1 ∧ x.val = k

private theorem image_witness {n : ℕ} {A : Multiset (Residue (n + 1))}
    (hv : Valid A) (hn : A.Nodup) (hcard : A.card = 8)
    (hz : (0 : Residue (n + 1)) ∈ A) (ho : (1 : Residue (n + 1)) ∈ A)
    {x y : Point (n + 1)} (hx : asResidue x ∈ A)
    (hy : y ∈ thirdImages 0 1 x (unitResidues (n + 2))) :
    UnitRootWitness n y.val := by
  simp only [thirdImages, List.mem_flatMap, List.mem_map] at hy
  obtain ⟨a, ha, b, hb, c, hc, u, huf, rfl⟩ := hy
  have hm : ∀ z : Point (n + 1), z ∈ [0, 1, x] → asResidue z ∈ A := by
    intro z h
    simp only [List.mem_cons, List.not_mem_nil, or_false] at h
    rcases h with rfl | rfl | rfl <;> assumption
  have hc' := (List.mem_filter.mp hc).1
  have hcne : c ≠ a ∧ c ≠ b := by simpa using (List.mem_filter.mp hc).2
  have hfind := Option.mem_toList.mp huf
  have hu : isUnitResidue u = true :=
    (List.mem_filter.mp (List.mem_of_find?_eq_some hfind)).2
  have hs : (u * (b - a) == (1 : Point (n + 1))) = true :=
    List.find?_some (p := fun v => v * (b - a) == 1) hfind
  have hsend : u * (b - a) = 1 := beq_iff_eq.mp hs
  let f : Residue (n + 1) →+ Residue (n + 1) :=
    { toFun := fun z => (u.val : Residue (n + 1)) * z
      map_zero' := mul_zero _
      map_add' := mul_add _ }
  let affine := fun z => f z + -f (asResidue a)
  have hf : Function.Injective f := coprime_mul_injective (point_coprime.mp hu)
  have haff : Function.Injective affine := fun _ _ e => hf (add_right_cancel e)
  have hval (z : Point (n + 1)) : affine (asResidue z) = asResidue (u * (z - a)) := by
    change f (asResidue z) + -f (asResidue a) = _
    rw [← sub_eq_add_neg, ← map_sub f]
    have hcast : (u.val : Residue (n + 1)) = asResidue u :=
      Fin.ext (Nat.mod_eq_of_lt u.isLt)
    change (u.val : Residue (n + 1)) * asResidue (z - a) = _
    rw [hcast]
  have haff0 : affine (asResidue a) = 0 := add_neg_cancel _
  have haff1 : affine (asResidue b) = 1 := by rw [hval, hsend]
  refine ⟨A.map affine, u * (c - a), hv.map_affine f hf _,
    (Multiset.nodup_map_iff_of_injective haff).mpr hn, by simpa using hcard,
    Multiset.mem_map.mpr ⟨_, hm a ha, haff0⟩,
    Multiset.mem_map.mpr ⟨_, hm b hb, haff1⟩,
    Multiset.mem_map.mpr ⟨_, hm c hc', hval c⟩, ?_, ?_, rfl⟩
  · intro he
    apply hcne.1
    apply haff
    rw [hval, he, haff0]
  · intro he
    apply hcne.2
    apply haff
    rw [hval, he, haff1]

private theorem thirdFloor_le (x : Point (n + 1)) :
    thirdFloor 0 1 x (unitResidues (n + 2)) ≤ x.val := by
  unfold thirdFloor
  cases h : (x.val :: (thirdImages 0 1 x (unitResidues (n + 2))).map Fin.val).min? with
  | none => exact le_rfl
  | some v => simpa only [h, Option.getD_some] using
      (List.min?_eq_some_iff.mp h).2 x.val (List.mem_cons_self ..)

private theorem least_witness_le_floor {n k : ℕ}
    (hleast : ∀ j, UnitRootWitness n j → k ≤ j)
    {A : Multiset (Residue (n + 1))} (hv : Valid A) (hn : A.Nodup) (hcard : A.card = 8)
    (hz : (0 : Residue (n + 1)) ∈ A) (ho : (1 : Residue (n + 1)) ∈ A)
    {x : Point (n + 1)} (hx : asResidue x ∈ A) (hx0 : x ≠ 0) (hx1 : x ≠ 1) :
    k ≤ thirdFloor 0 1 x (unitResidues (n + 2)) := by
  have hself := hleast x.val ⟨A, x, hv, hn, hcard, hz, ho, hx, hx0, hx1, rfl⟩
  unfold thirdFloor
  cases h : (x.val :: (thirdImages 0 1 x (unitResidues (n + 2))).map Fin.val).min? with
  | none => simpa only [h, Option.getD_none] using hself
  | some v =>
    simp only [Option.getD_some]
    have hm := List.min?_mem h
    rcases List.mem_cons.mp hm with rfl | hm
    · exact hself
    · obtain ⟨y, hy, rfl⟩ := List.mem_map.mp hm
      exact hleast _ (image_witness hv hn hcard hz ho hx hy)

private theorem ranked_mem {n : ℕ} {x : Point (n + 1)} {terms : ℕ}
    (hx0 : x ≠ 0) (hx1 : x ≠ 1) :
    (Candidate.mkFor terms x, thirdFloor 0 1 x (unitResidues (n + 2))) ∈
      rankedCandidates terms 0 1 := by
  apply List.mem_map.mpr
  refine ⟨Candidate.mkFor terms x, List.mem_filter.mpr ⟨
    List.mem_map.mpr ⟨x, List.mem_finRange x, rfl⟩, ?_⟩, rfl⟩
  change allowedWithRoot 0 1 x = true
  simp [allowedWithRoot, hx0, hx1]

private theorem ranked_spec {n terms : ℕ} {p : Candidate (n + 2) terms × ℕ}
    (hp : p ∈ rankedCandidates terms 0 1) : CandidateSpec p.1 := by
  obtain ⟨a, ha, rfl⟩ := List.mem_map.mp hp
  obtain ⟨x, _, rfl⟩ := List.mem_map.mp (List.mem_filter.mp ha).1
  exact mkFor_spec x terms

private theorem unitRoot_from_least {n k : ℕ} (hw : UnitRootWitness n k)
    (hleast : ∀ j, UnitRootWitness n j → k ≤ j) :
    searchUnitRoot 8 (0 : Point (n + 1)) 1 = true := by
  obtain ⟨A, x, hv, hn, hc, hz, ho, hx, hx0, hx1, hval⟩ := hw
  have hfloor := least_witness_le_floor hleast hv hn hc hz ho hx hx0 hx1
  have hfloor_eq : x.val = thirdFloor 0 1 x (unitResidues (n + 2)) := by
    exact Nat.le_antisymm (hval.symm ▸ hfloor) (thirdFloor_le x)
  have hother (y : Point (n + 1)) (hy : asResidue y ∈ A) (hy0 : y ≠ 0) (hy1 : y ≠ 1) :
      x.val ≤ thirdFloor 0 1 y (unitResidues (n + 2)) :=
    hval.symm ▸ least_witness_le_floor hleast hv hn hc hz ho hy hy0 hy1
  obtain ⟨C, rfl⟩ := Multiset.exists_cons_of_mem hx
  have hoC := (Multiset.mem_cons.mp ho).resolve_left (Ne.symm hx1)
  obtain ⟨D, rfl⟩ := Multiset.exists_cons_of_mem hoC
  have h01 : (0 : Residue (n + 1)) ≠ 1 := by
    intro he
    have h := congrArg (fun z : Residue (n + 1) => (show Point (n + 1) from z).val) he
    change (0 : ℕ) = 1 at h
    omega
  have hzD := (Multiset.mem_cons.mp ((Multiset.mem_cons.mp hz).resolve_left
    (Ne.symm hx0))).resolve_left h01
  obtain ⟨B, rfl⟩ := Multiset.exists_cons_of_mem hzD
  let T := pairTable 8 (0 : Point (n + 1)) 1
  let a := Candidate.mkFor 8 x
  have hT₀ := extendTable_spec (emptyTable_spec (n + 1) 8) (mkFor_spec (0 : Point (n + 1)) 8)
  have hT : TableSpec T (1 ::ₘ 0 ::ₘ 0 : Multiset (Residue (n + 1))) :=
    extendTable_spec hT₀ (mkFor_spec (1 : Point (n + 1)) 8)
  have hnew : asResidue x ∉ (1 ::ₘ 0 ::ₘ 0 : Multiset (Residue (n + 1))) := by
    simp only [Multiset.mem_cons, Multiset.notMem_zero, or_false, not_or]
    exact ⟨hx1, hx0⟩
  have hsmall : asResidue x ::ₘ (1 : Residue (n + 1)) ::ₘ 0 ::ₘ 0 ≤
      asResidue x ::ₘ 1 ::ₘ 0 ::ₘ B :=
    Multiset.cons_le_cons _ (Multiset.cons_le_cons _ (Multiset.cons_le_cons _ (Multiset.zero_le _)))
  unfold searchUnitRoot
  apply List.any_eq_true.mpr
  refine ⟨(a, _), ranked_mem hx0 hx1, ?_⟩
  simp only [Bool.and_eq_true, dif_pos (by decide : 3 ≤ (8 : ℕ))]
  refine ⟨beq_iff_eq.mpr hfloor_eq, ?_, ?_⟩
  · exact canExtend_of_valid hT (mkFor_spec x 8) hnew (hv.hereditary hsmall) 1 (by simp) _ rfl
  · have heq : B + (asResidue x ::ₘ (1 : Residue (n + 1)) ::ₘ 0 ::ₘ 0) =
        asResidue x ::ₘ 1 ::ₘ 0 ::ₘ B := by
      rw [Multiset.add_comm]
      simp only [Multiset.cons_add, Multiset.zero_add]
    apply search_complete 5 (extendTable_spec hT (mkFor_spec x 8)) (by
      change (1 : Residue (n + 1)) + asResidue x = (asResidue x ::ₘ 1 ::ₘ 0 ::ₘ 0).sum
      simp [add_comm]) ?_ ?_ (heq.symm ▸ hv) (heq.symm ▸ hn) (heq.symm ▸ hc)
        (by simp only [Multiset.card_cons] at hc; omega)
    · intro b hb
      obtain ⟨p, hp, rfl⟩ := List.mem_map.mp hb
      exact ranked_spec (List.mem_filter.mp hp).1
    · intro y hy
      let p : Point (n + 1) := y
      obtain ⟨hnx, hnd⟩ := Multiset.nodup_cons.mp hn
      obtain ⟨hn1, hnd⟩ := Multiset.nodup_cons.mp hnd
      obtain ⟨hn0, _⟩ := Multiset.nodup_cons.mp hnd
      have hp0 : p ≠ 0 := fun e => hn0 (e ▸ hy)
      have hp1 : p ≠ 1 := fun e => hn1 (Multiset.mem_cons_of_mem (e ▸ hy))
      have hpx : p ≠ x := fun e => hnx
        (Multiset.mem_cons_of_mem (Multiset.mem_cons_of_mem (e ▸ hy)))
      have hpA : asResidue p ∈ asResidue x ::ₘ 1 ::ₘ 0 ::ₘ B :=
        Multiset.mem_cons_of_mem (Multiset.mem_cons_of_mem (Multiset.mem_cons_of_mem hy))
      refine ⟨Candidate.mkFor 8 p, List.mem_map.mpr ⟨
        (Candidate.mkFor 8 p, thirdFloor 0 1 p (unitResidues (n + 2))),
        List.mem_filter.mpr ⟨ranked_mem hp0 hp1, ?_⟩, rfl⟩, rfl⟩
      change (p != x && decide (x.val ≤ thirdFloor 0 1 p (unitResidues (n + 2)))) = true
      simp [hpx, hother p hpA hp0 hp1]

theorem hasNormalizedEight_complete {n : ℕ} {A : Multiset (Residue (n + 1))}
    (hnorm : checkNormalization (n + 2) = true) (hv : Valid A) (hn : A.Nodup)
    (hc : A.card = 8) : hasNormalizedEight (n + 2) = true := by
  obtain ⟨B, r, hB, hBn, hBc, hz, hr, hroot, hcompat⟩ :=
    exists_normalized hnorm hv hn hc (by decide)
  unfold hasNormalizedEight
  apply Bool.or_eq_true_iff.mpr
  by_cases h1 : r.val = 1
  · left
    have hr1 : r = 1 := Fin.ext h1
    have ho : (1 : Residue (n + 1)) ∈ B := hr1 ▸ hr
    let C := B.erase 0
    let D := C.erase 1
    have hC : 0 ::ₘ C = B := Multiset.cons_erase hz
    have hoC : (1 : Residue (n + 1)) ∈ C := by
      rw [← hC] at ho
      exact (Multiset.mem_cons.mp ho).resolve_left (by
        intro he
        have e := congrArg (fun z : Residue (n + 1) => (show Point (n + 1) from z).val) he
        change (1 : ℕ) = 0 at e
        omega)
    have hD : 1 ::ₘ D = C := Multiset.cons_erase hoC
    have hE : 0 ::ₘ 1 ::ₘ D = B := by rw [hD, hC]
    have hDne : D ≠ 0 := by
      intro he
      rw [← hE, he, Multiset.card_cons, Multiset.card_cons, Multiset.card_zero] at hBc
      omega
    obtain ⟨x, hx⟩ := Multiset.exists_mem_of_ne_zero hDne
    have hNd := Multiset.nodup_cons.mp (hE.symm ▸ hBn)
    have hx0 : x ≠ 0 := fun e => hNd.1 (Multiset.mem_cons_of_mem (e ▸ hx))
    have hx1 : x ≠ 1 := fun e => (Multiset.nodup_cons.mp hNd.2).1 (e ▸ hx)
    let p : Point (n + 1) := x
    have hex : ∃ k, UnitRootWitness n k :=
      ⟨p.val, B, p, hB, hBn, hBc, hz, ho,
        hE ▸ Multiset.mem_cons_of_mem (Multiset.mem_cons_of_mem hx), hx0, hx1, rfl⟩
    classical
    exact unitRoot_from_least (Nat.find_spec hex) (fun _ => Nat.find_min' hex)
  · right
    apply List.any_eq_true.mpr
    exact ⟨r, List.mem_finRange r, Bool.and_eq_true_iff.mpr
      ⟨Bool.and_eq_true_iff.mpr ⟨by simpa using h1, hroot⟩,
        search_from_root_complete hB hBn hBc (by decide) hz hr hroot hcompat⟩⟩

end CyclicMultisetSum
