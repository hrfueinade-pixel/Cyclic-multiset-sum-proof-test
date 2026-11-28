import Std

/-! Executable part of the finite search. Each bit of a sumset records one residue. -/

namespace CyclicSearch

abbrev Table (N terms : Nat) := Vector (BitVec N) (terms + 1)

/-- The shifts for all possible multiplicities of one point. -/
structure Candidate (N terms : Nat) where
  point : Fin N
  shifts : Vector (Fin N) (terms + 1)

@[inline] def Candidate.mkFor (terms : Nat) (a : Fin N) : Candidate N terms :=
  ⟨a, Vector.ofFn fun k => ⟨(k.val * a.val) % N, Nat.mod_lt _ (by have := a.isLt; omega)⟩⟩

def emptyTable (N terms : Nat) : Table N terms :=
  Vector.ofFn fun d => if d.val = 0 then 1#N else 0#N

/-- Degree `d` after adjoining `a`, by the number of copies of `a`. -/
@[inline] def extendLevel (T : Table N terms) (a : Candidate N terms) (d : Fin (terms + 1)) :
    BitVec N :=
  Nat.fold (d.val + 1) (fun k _ bits =>
    let offset := a.shifts[k]'(by omega)
    bits ||| (T[d.val - k]'(by omega)).rotateLeftAux offset.val) (0#N)

@[inline] def extendTable (T : Table N terms) (a : Candidate N terms) (top : BitVec N) :
    Table N terms :=
  Vector.ofFn fun d => if d.val = terms then top else extendLevel T a d

/-- A word using any number of new-label copies other than one would be a rival. -/
@[inline] def canExtend (T : Table N terms) (s : Fin N) (a : Candidate N terms)
    (d : Fin (terms + 1)) : Bool :=
  let target := s + a.point
  Nat.all (d.val + 1) fun k _ =>
    k == 1 ||
      !(T[d.val - k]'(by omega)).getLsbD
        (target - a.shifts[k]'(by omega)).val

/-- Try each point with the suffix after it, leaving enough remaining choices. -/
def anyChoice (f : α → List α → Bool) (needed count : Nat) : List α → Bool
  | [] => false
  | a :: rest =>
    if count < needed then false
    else f a rest || anyChoice f needed (count - 1) rest

/-- Search increasing extensions of the prefix. A saturated top degree cannot
be extended to a valid set, because its target would omit every new label. -/
def search (T : Table N terms) (s : Fin N) (candidates : List (Candidate N terms)) :
    Nat → Bool
  | 0 => true
  | left + 1 =>
    if h : left + 1 ≤ terms then
      if T[terms] == BitVec.allOnes N then false else
      let next := candidates.filter (fun a => canExtend T s a ⟨terms - left, by omega⟩)
      anyChoice (fun a rest =>
        if left = 0 then true else
        let top := extendLevel T a ⟨terms, by omega⟩
        if top == BitVec.allOnes N then false
        else search (extendTable T a top) (s + a.point) rest left)
        (left + 1) next.length next
    else false

def isRoot (a : Fin N) : Bool := a.val != 0 && N % a.val == 0

def isUnitResidue (a : Fin N) : Bool := a.val.gcd N == 1

def allowedWithRoot (zero r x : Fin N) : Bool :=
  x != zero && x != r &&
    (r.val == 1 || (!isUnitResidue x && !isUnitResidue (x - r)))

/-- A finite check for the affine normalization of every nonzero difference.
A unit difference is sent to 1. Every other difference is sent to a divisor. -/
def checkNormalization (N : Nat) : Bool :=
  let points := List.finRange N
  let units := points.filter isUnitResidue
  points.all fun d => d.val == 0 || units.any fun u =>
    let r := u * d
    if isUnitResidue d then r.val == 1 else isRoot r

def addCandidate (T : Table N terms) (a : Candidate N terms) : Table N terms :=
  extendTable T a (extendLevel T a ⟨terms, by omega⟩)

def pairTable (terms : Nat) (zero r : Fin N) : Table N terms :=
  addCandidate (addCandidate (emptyTable N terms) (Candidate.mkFor terms zero))
    (Candidate.mkFor terms r)

def pairCandidates (terms : Nat) (zero r : Fin N) : List (Candidate N terms) :=
  ((List.finRange N).map (Candidate.mkFor terms)).filter (fun x => allowedWithRoot zero r x.point)

def searchFromPair (terms : Nat) (zero r : Fin N) : Bool :=
  search (pairTable terms zero r) r (pairCandidates terms zero r) (terms - 2)

def hasNormalizedSet (N terms : Nat) : Bool :=
  match N with
  | 0 => false
  | n + 1 =>
    let zero : Fin (n + 1) := ⟨0, Nat.succ_pos n⟩
    (List.finRange (n + 1)).any fun r => isRoot r && searchFromPair terms zero r

/-- Third-point images after an affine permutation sends two of the three points to 0 and 1. -/
def thirdImages (zero one x : Fin N) (units : List (Fin N)) : List (Fin N) :=
  let triple := [zero, one, x]
  triple.flatMap fun a =>
    triple.flatMap fun b =>
      let inverse := units.find? (fun u => u * (b - a) == one)
      (triple.filter (fun c => c != a && c != b)).flatMap fun c =>
        inverse.toList.map fun u => u * (c - a)

def unitResidues (N : Nat) : List (Fin N) := (List.finRange N).filter isUnitResidue

def thirdFloor (zero one x : Fin N) (units : List (Fin N)) : Nat :=
  (x.val :: (thirdImages zero one x units).map Fin.val).min?.getD x.val

/-- Precompute each label's minimum third image for use in every branch of the search. -/
def rankedCandidates (terms : Nat) (zero one : Fin N) :
    List (Candidate N terms × Nat) :=
  let units := unitResidues N
  (pairCandidates terms zero one).map fun a => (a, thirdFloor zero one a.point units)

def thirdCandidates (xs : List (Candidate N terms × Nat)) (x : Fin N) :
    List (Candidate N terms) :=
  (xs.filter fun y => y.1.point != x && decide (x.val ≤ y.2)).map Prod.fst

def searchUnitRoot (terms : Nat) (zero one : Fin N) : Bool :=
  let table := pairTable terms zero one
  let candidates := rankedCandidates terms zero one
  candidates.any fun (a, rank) =>
    a.point.val == rank &&
      (if h : 3 ≤ terms then
        canExtend table one a ⟨3, by omega⟩ &&
          search (addCandidate table a) (one + a.point)
            (thirdCandidates candidates a.point) (terms - 3)
      else false)

/-- Eight-point search with the unit-root cases reduced by the minimum third image. -/
def hasNormalizedEight (N : Nat) : Bool :=
  match N with
  | 0 | 1 => false
  | n + 2 =>
    let zero : Fin (n + 2) := ⟨0, by omega⟩
    let one : Fin (n + 2) := ⟨1, by omega⟩
    searchUnitRoot 8 zero one ||
      (List.finRange (n + 2)).any fun r =>
        (r.val != 1 && isRoot r) && searchFromPair 8 zero r

end CyclicSearch
