import CyclicMultisetSum.Problem
import CyclicSearch

/-! Correctness of the bitsets used by the finite search. -/

namespace CyclicMultisetSum

open CyclicSearch

abbrev Point (n : ℕ) := Fin (n + 1)
abbrev Residue (n : ℕ) := ZMod (n + 1)
abbrev asResidue {n : ℕ} (x : Point n) : Residue n := x

def TableSpec (T : Table (n + 1) terms) (A : Multiset (Residue n)) : Prop :=
  ∀ d : Fin (terms + 1), ∀ x : Point n,
    T[d.val].getLsbD x.val = true ↔ Reachable A d.val (asResidue x)

def CandidateSpec (a : Candidate (n + 1) terms) : Prop :=
  ∀ k : Fin (terms + 1), asResidue a.shifts[k.val] = k.val • asResidue a.point

theorem mkFor_spec (a : Point n) (terms : ℕ) : CandidateSpec (Candidate.mkFor terms a) := by
  intro k
  rw [nsmul_eq_mul]
  change asResidue ((Vector.ofFn fun j : Fin (terms + 1) =>
    (⟨(j.val * a.val) % (n + 1), Nat.mod_lt _ (Nat.succ_pos _)⟩ : Point n))[k.val]) = _
  simp only [Vector.getElem_ofFn]
  apply Fin.ext
  change k.val * a.val % (n + 1) = (k.val % (n + 1) * a.val) % (n + 1)
  exact ((Nat.mod_modEq k.val (n + 1)).mul_right a.val).symm

theorem emptyTable_spec (n terms : ℕ) :
    TableSpec (emptyTable (n + 1) terms) (0 : Multiset (Residue n)) := by
  intro d x
  have h : Reachable (0 : Multiset (Residue n)) d.val (asResidue x) ↔
      d.val = 0 ∧ x.val = 0 := by
    constructor
    · rintro ⟨B, hB, hd, hs⟩
      have he : B = 0 := Multiset.eq_zero_of_forall_notMem fun y hy => by simpa using hB y hy
      subst B
      exact ⟨hd.symm, congrArg (fun z : Residue n => (show Point n from z).val) hs.symm⟩
    · rintro ⟨hd, hx⟩
      exact ⟨0, by simp, hd.symm, Fin.ext hx.symm⟩
  rw [h]
  by_cases hd : d.val = 0
  · simp only [emptyTable, Vector.getElem_ofFn, if_true, BitVec.getLsbD_one,
      decide_true, Bool.true_and, decide_eq_true_eq, true_and, hd, Nat.succ_pos]
  · simp only [emptyTable, Vector.getElem_ofFn, if_false, BitVec.getLsbD_zero,
      Bool.false_eq_true, false_and, hd]

private theorem fold_test {α : Type*} {N : ℕ} (xs : List α) (f : α → BitVec N)
    (base : BitVec N) (i : ℕ) :
    (xs.foldl (fun acc a => acc ||| f a) base).getLsbD i =
      (base.getLsbD i || xs.any (fun a => (f a).getLsbD i)) := by
  induction xs generalizing base with
  | nil => simp
  | cons a rest ih => simp [ih, Bool.or_assoc]

private theorem rotate_test (B : BitVec N) (x a : Fin N) :
    (B.rotateLeftAux a.val).getLsbD x.val = B.getLsbD (x - a).val := by
  rw [← BitVec.rotateLeft_eq_rotateLeftAux_of_lt a.isLt,
    BitVec.getLsbD_rotateLeft_of_le a.isLt, Fin.sub_def]
  by_cases h : x.val < a.val
  · simp [h, Nat.mod_eq_of_lt (by have := a.isLt; omega : N - a.val + x.val < N)]
  · have he : N - a.val + x.val = N + (x.val - a.val) := by have := a.isLt; omega
    simp [h, he, x.isLt, Nat.mod_eq_of_lt (by have := x.isLt; omega : x.val - a.val < N)]

theorem extendLevel_spec {T : Table (n + 1) terms} {A : Multiset (Residue n)}
    {a : Candidate (n + 1) terms} (hT : TableSpec T A) (ha : CandidateSpec a)
    (d : Fin (terms + 1)) (x : Point n) :
    (extendLevel T a d).getLsbD x.val = true ↔
      Reachable (asResidue a.point ::ₘ A) d.val (asResidue x) := by
  unfold extendLevel
  rw [Nat.fold_eq_finRange_foldl, fold_test, reachable_cons_iff]
  rw [BitVec.getLsbD_zero, Bool.false_or, List.any_eq_true]
  simp only [List.mem_finRange, true_and]
  constructor
  · rintro ⟨k, hk⟩
    rw [rotate_test] at hk
    have h := (hT ⟨d.val - k.val, by omega⟩ (x - a.shifts[k.val])).mp hk
    refine ⟨k.val, by omega, asResidue (x - a.shifts[k.val]), h, ?_⟩
    have hs := ha ⟨k.val, by omega⟩
    change asResidue x - asResidue a.shifts[k.val] + k.val • asResidue a.point = asResidue x
    rw [hs, sub_add_cancel]
  · rintro ⟨k, hk, y, hy, hs⟩
    let k' : Fin (d.val + 1) := ⟨k, by omega⟩
    refine ⟨k', ?_⟩
    rw [rotate_test]
    have h := ha ⟨k, by omega⟩
    have he : y = asResidue (x - a.shifts[k]) := by
      change y = asResidue x - asResidue a.shifts[k]
      rw [h]
      exact eq_sub_of_add_eq hs
    exact (hT ⟨d.val - k, by omega⟩ _).mpr (he ▸ hy)

theorem extendTable_spec {T : Table (n + 1) terms} {A : Multiset (Residue n)}
    {a : Candidate (n + 1) terms} (hT : TableSpec T A) (ha : CandidateSpec a) :
    TableSpec (extendTable T a (extendLevel T a ⟨terms, by omega⟩)) (asResidue a.point ::ₘ A) := by
  intro d x
  simp only [extendTable, Vector.getElem_ofFn]
  split
  · rename_i h
    simpa only [h] using extendLevel_spec hT ha ⟨terms, by omega⟩ x
  · exact extendLevel_spec hT ha _ _

theorem canExtend_of_valid {T : Table (n + 1) terms} {A : Multiset (Residue n)}
    {a : Candidate (n + 1) terms} (hT : TableSpec T A) (ha : CandidateSpec a)
    (hnew : asResidue a.point ∉ A) (hv : Valid (asResidue a.point ::ₘ A))
    (s : Point n) (hs : asResidue s = A.sum) (d : Fin (terms + 1)) (hd : d.val = A.card + 1) :
    canExtend T s a d = true := by
  unfold canExtend
  rw [Nat.all_eq_finRange_all]
  apply List.all_eq_true.mpr
  intro k _
  by_cases hk : k.val = 1
  · simp [hk]
  · simp only [beq_iff_eq, Bool.or_eq_true, Bool.not_eq_true']
    right
    apply Bool.eq_false_iff.mpr
    intro he
    have hk' : k.val ≤ A.card + 1 := by omega
    obtain ⟨_, hNo⟩ := (valid_cons_iff hnew).mp hv
    let x : Point n := s + a.point - a.shifts[k.val]
    have hr := (hT ⟨d.val - k.val, by omega⟩ x).mp he
    refine hNo k.val hk' hk ⟨asResidue x, ?_, ?_⟩
    · simpa only [hd] using hr
    · change asResidue s + asResidue a.point - asResidue a.shifts[k.val] +
        k.val • asResidue a.point = A.sum + asResidue a.point
      rw [ha ⟨k.val, by omega⟩, sub_add_cancel, hs]

end CyclicMultisetSum
