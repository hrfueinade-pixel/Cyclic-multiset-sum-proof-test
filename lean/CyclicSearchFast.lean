import CyclicSearch

/-! Fused bitset rotations for the finite coverage checks. -/

namespace CyclicSearchFast

open CyclicSearch

private theorem mask_or (x y mask : Nat) :
    (x ||| y) &&& mask = (x &&& mask) ||| (y &&& mask) := by
  rw [Nat.and_comm (x ||| y) mask, Nat.and_or_distrib_left,
    Nat.and_comm mask x, Nat.and_comm mask y]

def raw (x : BitVec N) (k : Nat) : Nat :=
  (x.toNat <<< k) ||| (x.toNat >>> (N - k))

theorem masked_raw {N : Nat} (x : BitVec N) (k : Nat) :
    raw x k &&& (BitVec.allOnes N).toNat = (x.rotateLeftAux k).toNat := by
  rw [raw, mask_or, BitVec.rotateLeftAux, BitVec.toNat_allOnes,
    BitVec.toNat_or, BitVec.toNat_shiftLeft, BitVec.toNat_ushiftRight,
    Nat.and_two_pow_sub_one_eq_mod, Nat.and_two_pow_sub_one_eq_mod]
  rw [Nat.mod_eq_of_lt (Nat.lt_of_le_of_lt (Nat.shiftRight_le x.toNat (N - k)) x.isLt)]

theorem fold_masked {N : Nat} {α : Type} (xs : List α)
    (word : α → BitVec N) (offset : α → Nat) (acc : Nat) (ys : BitVec N)
    (h : acc &&& (BitVec.allOnes N).toNat = ys.toNat) :
    (xs.foldl (fun b k => b ||| raw (word k) (offset k)) acc) &&& (BitVec.allOnes N).toNat =
      (xs.foldl (fun b k => b ||| (word k).rotateLeftAux (offset k)) ys).toNat := by
  induction xs generalizing acc ys with
  | nil => exact h
  | cons k rest ih =>
    apply ih
    rw [mask_or, h, masked_raw, BitVec.toNat_or]

@[inline] def extendLevelFast (T : Table N terms) (a : Candidate N terms)
    (d : Fin (terms + 1)) : BitVec N :=
  let mask := BitVec.allOnes N
  let accumulated := Nat.fold (d.val + 1) (fun k _ bits =>
    bits ||| raw (T[d.val - k]'(by omega)) (a.shifts[k]'(by omega)).val) 0
  BitVec.ofNatLT (accumulated &&& mask.toNat) (Nat.and_lt_two_pow _ mask.isLt)

theorem extendLevelFast_eq (T : Table N terms) (a : Candidate N terms)
    (d : Fin (terms + 1)) : extendLevelFast T a d = extendLevel T a d := by
  apply BitVec.eq_of_toNat_eq
  unfold extendLevelFast extendLevel
  simp only [BitVec.toNat_ofNatLT, Nat.fold_eq_finRange_foldl]
  exact fold_masked (List.finRange (d.val + 1)) (fun k => T[d.val - k.val]'(by omega))
    (fun k => (a.shifts[k.val]'(by omega)).val) 0 (0#N) (by simp)

@[inline] def extendTableFast (T : Table N terms) (a : Candidate N terms) (top : BitVec N) :
    Table N terms :=
  Vector.ofFn fun d => if d.val = terms then top else extendLevelFast T a d

/-- Search increasing extensions of the prefix. A saturated top degree cannot
be extended to a valid set, because its target would omit every new label. -/
def searchFast (T : Table N terms) (s : Fin N) (candidates : List (Candidate N terms)) :
    Nat → Bool
  | 0 => true
  | left + 1 =>
    if h : left + 1 ≤ terms then
      if T[terms] == BitVec.allOnes N then false else
      let next := candidates.filter (fun a => canExtend T s a ⟨terms - left, by omega⟩)
      anyChoice (fun a rest =>
        if left = 0 then true else
        let top := extendLevelFast T a ⟨terms, by omega⟩
        if top == BitVec.allOnes N then false
        else searchFast (extendTableFast T a top) (s + a.point) rest left)
        (left + 1) next.length next
    else false

def addCandidateFast (T : Table N terms) (a : Candidate N terms) : Table N terms :=
  extendTableFast T a (extendLevelFast T a ⟨terms, by omega⟩)

def pairTableFast (terms : Nat) (zero r : Fin N) : Table N terms :=
  addCandidateFast (addCandidateFast (emptyTable N terms) (Candidate.mkFor terms zero))
    (Candidate.mkFor terms r)

def searchFromPairFast (terms : Nat) (zero r : Fin N) : Bool :=
  searchFast (pairTableFast terms zero r) r (pairCandidates terms zero r) (terms - 2)

def searchUnitRootFast (terms : Nat) (zero one : Fin N) : Bool :=
  let table := pairTableFast terms zero one
  let candidates := rankedCandidates terms zero one
  candidates.any fun (a, rank) =>
    a.point.val == rank &&
      (if h : 3 ≤ terms then
        canExtend table one a ⟨3, by omega⟩ &&
          searchFast (addCandidateFast table a) (one + a.point)
            (thirdCandidates candidates a.point) (terms - 3)
      else false)

/-- Eight-point search with the unit-root cases reduced by the minimum third image. -/
def hasNormalizedEightFast (N : Nat) : Bool :=
  match N with
  | 0 | 1 => false
  | n + 2 =>
    let zero : Fin (n + 2) := ⟨0, by omega⟩
    let one : Fin (n + 2) := ⟨1, by omega⟩
    searchUnitRootFast 8 zero one ||
      (List.finRange (n + 2)).any fun r =>
        (r.val != 1 && isRoot r) && searchFromPairFast 8 zero r


private theorem extendTableFast_eq (T : Table N terms) (a : Candidate N terms) (top : BitVec N) :
    extendTableFast T a top = extendTable T a top := by
  simp only [extendTableFast, extendTable, extendLevelFast_eq]

private theorem searchFast_eq (T : Table N terms) (s : Fin N) (xs : List (Candidate N terms))
    (left : Nat) : searchFast T s xs left = search T s xs left := by
  induction left generalizing T s xs with
  | zero => rfl
  | succ left ih =>
    simp only [searchFast, search, extendLevelFast_eq, extendTableFast_eq, ih]

private theorem addCandidateFast_eq (T : Table N terms) (a : Candidate N terms) :
    addCandidateFast T a = addCandidate T a := by
  simp only [addCandidateFast, addCandidate, extendTableFast_eq, extendLevelFast_eq]

private theorem pairTableFast_eq (terms : Nat) (zero r : Fin N) :
    pairTableFast terms zero r = pairTable terms zero r := by
  simp only [pairTableFast, pairTable, addCandidateFast_eq]

private theorem searchUnitRootFast_eq (terms : Nat) (zero one : Fin N) :
    searchUnitRootFast terms zero one = searchUnitRoot terms zero one := by
  simp only [searchUnitRootFast, searchUnitRoot, pairTableFast_eq,
    addCandidateFast_eq, searchFast_eq]

private theorem searchFromPairFast_eq (terms : Nat) (zero r : Fin N) :
    searchFromPairFast terms zero r = searchFromPair terms zero r := by
  simp only [searchFromPairFast, searchFromPair, pairTableFast_eq, searchFast_eq]

theorem hasNormalizedEightFast_eq (N : Nat) :
    hasNormalizedEightFast N = hasNormalizedEight N := by
  match N with
  | 0 | 1 => rfl
  | n + 2 =>
    simp only [hasNormalizedEightFast, hasNormalizedEight, searchUnitRootFast_eq,
      searchFromPairFast_eq]

end CyclicSearchFast
