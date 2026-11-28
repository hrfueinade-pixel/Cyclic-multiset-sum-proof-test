import CyclicMultisetSum.Sumsets
import CyclicMultisetSum.CyclicArithmetic
import CyclicMultisetSum.SubsetSums

/-! Completeness of the search over normalized sets. -/

namespace CyclicMultisetSum

open CyclicSearch

private def CoveredBy {α G : Type*} (p : α → G) (B : Multiset G) (xs : List α) : Prop :=
  ∀ z ∈ B, ∃ a ∈ xs, p a = z

private theorem anyChoice_complete {α G : Type*} (p : α → G) (f : α → List α → Bool)
    (xs : List α) (B : Multiset G) (hnd : B.Nodup) (hpos : 0 < B.card)
    (hcover : CoveredBy p B xs)
    (hf : ∀ a ∈ xs, ∀ tail B', B = p a ::ₘ B' → (∀ b ∈ tail, b ∈ xs) → CoveredBy p B' tail → f a tail = true) :
    anyChoice f B.card xs.length xs = true := by
  classical
  induction xs with
  | nil =>
    obtain ⟨z, hz⟩ := Multiset.exists_mem_of_ne_zero (s := B) (by
      intro he
      simp [he] at hpos)
    obtain ⟨a, ha, _⟩ := hcover z hz
    exact (List.not_mem_nil ha).elim
  | cons a xs ih =>
    have hle : B ≤ ((xs.cons a).map p : Multiset G) :=
      (Multiset.le_iff_subset hnd).mpr fun z hz => by
        obtain ⟨b, hb, rfl⟩ := hcover z hz
        exact Multiset.mem_coe.mpr (List.mem_map.mpr ⟨b, hb, rfl⟩)
    have hcard : B.card ≤ (a :: xs).length := by
      simpa using Multiset.card_le_card hle
    rw [anyChoice, if_neg (Nat.not_lt.mpr hcard)]
    by_cases ha : p a ∈ B
    · obtain ⟨B', he⟩ := Multiset.exists_cons_of_mem ha
      have hnot : p a ∉ B' := (Multiset.nodup_cons.mp (he ▸ hnd)).1
      have hc : CoveredBy p B' xs := by
        intro z hz
        obtain ⟨b, hb, hp⟩ := hcover z (he.symm ▸ Multiset.mem_cons_of_mem hz)
        rcases List.mem_cons.mp hb with rfl | hb
        · exact (hnot (hp.symm ▸ hz)).elim
        · exact ⟨b, hb, hp⟩
      rw [hf a (by simp) xs B' he (fun b hb => List.mem_cons_of_mem _ hb) hc, Bool.true_or]
    · have hc : CoveredBy p B xs := by
        intro z hz
        obtain ⟨b, hb, hp⟩ := hcover z hz
        rcases List.mem_cons.mp hb with rfl | hb
        · exact (ha (hp.symm ▸ hz)).elim
        · exact ⟨b, hb, hp⟩
      have hi := ih hc (fun b hb tail B' he htail =>
        hf b (List.mem_cons_of_mem _ hb) tail B' he
          (fun c hc => List.mem_cons_of_mem _ (htail c hc)))
      change (f a xs || anyChoice f B.card xs.length xs) = true
      rw [hi, Bool.or_true]

private theorem top_not_full {T : Table (n + 1) terms} {A B : Multiset (Residue n)}
    (hT : TableSpec T A) (hv : Valid (B + A)) (hn : (B + A).Nodup)
    (hcard : (B + A).card = terms) (hB : B ≠ 0) :
    T[terms] ≠ BitVec.allOnes (n + 1) := by
  intro he
  obtain ⟨z, hz⟩ := Multiset.exists_mem_of_ne_zero hB
  have hzA := Multiset.disjoint_left.mp (Multiset.nodup_add.mp hn).2.2 hz
  let s : Point n := (B + A).sum
  have hbit : T[terms].getLsbD s.val = true := by
    rw [he, BitVec.getLsbD_allOnes, decide_eq_true_eq]
    exact s.isLt
  have hm := (hT ⟨terms, by omega⟩ s).mp hbit
  rw [← hcard] at hm
  exact hv.not_reachable_of_missing_label
    (fun x hx => Multiset.mem_add.mpr (Or.inr hx))
    (Multiset.mem_add.mpr (Or.inl hz)) hzA hm

theorem search_complete (left : ℕ) {T : Table (n + 1) terms}
    {A B : Multiset (Residue n)} {s : Point n} {xs : List (Candidate (n + 1) terms)}
    (hT : TableSpec T A) (hs : asResidue s = A.sum)
    (hxs : ∀ a ∈ xs, CandidateSpec a)
    (hcover : CoveredBy (fun a : Candidate (n + 1) terms => asResidue a.point) B xs)
    (hv : Valid (B + A)) (hn : (B + A).Nodup)
    (hcard : (B + A).card = terms) (hB : B.card = left) :
    search T s xs left = true := by
  induction left generalizing T A B s xs with
  | zero => rfl
  | succ left ih =>
    have hBpos : 0 < B.card := by omega
    have hBne : B ≠ 0 := by intro he; simp [he] at hBpos
    have hsize : A.card + (left + 1) = terms := by
      rw [Multiset.card_add] at hcard
      omega
    have hd : left + 1 ≤ terms := by omega
    have hns := top_not_full hT hv hn hcard hBne
    rw [search, dif_pos hd, if_neg (by simpa using hns)]
    let next := xs.filter (fun a => canExtend T s a ⟨terms - left, by omega⟩)
    have hcover' : CoveredBy (fun a : Candidate (n + 1) terms => asResidue a.point) B next := by
      intro z hz
      obtain ⟨a, ha, rfl⟩ := hcover z hz
      have hsub : asResidue a.point ::ₘ A ≤ B + A := by
        rw [← Multiset.singleton_add]
        exact Multiset.add_le_add_right (Multiset.singleton_le.mpr hz)
      have hnot := Multiset.disjoint_left.mp (Multiset.nodup_add.mp hn).2.2 hz
      exact ⟨a, List.mem_filter.mpr ⟨ha, canExtend_of_valid hT (hxs a ha) hnot
        (hv.hereditary hsub) s hs ⟨terms - left, by omega⟩ (by simp; omega)⟩, rfl⟩
    rw [← hB]
    apply anyChoice_complete (B := B) _ _ next (Multiset.nodup_add.mp hn).1 hBpos hcover'
    intro a ha rest B' he htail hrest
    have hap := hxs a (List.mem_filter.mp ha).1
    by_cases hzero : left = 0
    · simp [hzero]
    · rw [if_neg hzero]
      have hB' : B'.card = left := by
        rw [he, Multiset.card_cons] at hB
        omega
      have hB'ne : B' ≠ 0 := by
        intro h
        simp [h] at hB'
        exact hzero hB'.symm
      have heq : B' + (asResidue a.point ::ₘ A) = B + A := by
        rw [he, Multiset.add_cons, Multiset.cons_add]
      have hT' := extendTable_spec hT hap
      have hns' := top_not_full hT' (heq.symm ▸ hv) (heq.symm ▸ hn)
        (heq.symm ▸ hcard) hB'ne
      have htop : extendLevel T a ⟨terms, by omega⟩ ≠ BitVec.allOnes (n + 1) := by
        simpa only [extendTable, Vector.getElem_ofFn, if_pos rfl] using hns'
      rw [if_neg (by simpa using htop)]
      apply ih hT' (by
        change asResidue s + asResidue a.point = (asResidue a.point ::ₘ A).sum
        simp [hs, add_comm]) (fun b hb => hxs b (List.mem_filter.mp (htail b hb)).1) hrest
          (heq.symm ▸ hv) (heq.symm ▸ hn) (heq.symm ▸ hcard) hB'

end CyclicMultisetSum
