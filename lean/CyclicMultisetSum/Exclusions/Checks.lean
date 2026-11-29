import CyclicSearch

namespace CyclicMultisetSum

open CyclicSearch

def normalizationRange (first stop : Nat) : Bool :=
  (List.range' first (stop - first)).all checkNormalization

def exclusionRange (terms first stop : Nat) : Bool :=
  (List.range' first (stop - first)).all fun n => !hasNormalizedSet n terms

def eightExclusionRange (first stop : Nat) : Bool :=
  (List.range' first (stop - first)).all fun n => !hasNormalizedEight n

theorem in_checked_range {p : Nat → Bool} {first stop n : Nat}
    (h : ((List.range' first (stop - first)).all p) = true)
    (hfirst : first ≤ n) (hstop : n < stop) : p n = true := by
  apply List.all_eq_true.mp h
  apply List.mem_range'.mpr
  exact ⟨n - first, by omega, by omega⟩

end CyclicMultisetSum
