import CyclicMultisetSum.Problem

/-! A finite exhaustive check of the equality example, with a proof of the checker. -/

namespace CyclicMultisetSum

variable {G : Type*} [AddCommGroup G] [DecidableEq G]

/-- Enumerate the possible multiplicities of each label to decide reachability. -/
def reaches : List G → ℕ → G → Bool
  | [], d, s => decide (d = 0 ∧ s = 0)
  | a :: A, d, s =>
      (List.range (d + 1)).any fun k => reaches A (d - k) (s - k • a)

theorem reaches_iff (A : List G) (d : ℕ) (s : G) :
    reaches A d s = true ↔ Reachable (A : Multiset G) d s := by
  induction A generalizing d s with
  | nil =>
    simp only [reaches, decide_eq_true_eq]
    constructor
    · rintro ⟨rfl, rfl⟩
      exact reachable_zero_iff.mpr rfl
    · rintro ⟨B, hB, hbCard, hbSum⟩
      have h : B = 0 := Multiset.eq_zero_of_forall_notMem fun x hx => by simpa using hB x hx
      subst B
      exact ⟨hbCard.symm, hbSum.symm⟩
  | cons a A ih =>
    simp only [reaches, List.any_eq_true, List.mem_range, ← Multiset.cons_coe,
      reachable_cons_iff, ih, Nat.lt_succ_iff]
    constructor
    · rintro ⟨k, hk, hw⟩
      exact ⟨k, hk, s - k • a, hw, sub_add_cancel _ _⟩
    · rintro ⟨k, hk, t, ht, hs⟩
      exact ⟨k, hk, (eq_sub_of_add_eq hs : t = s - k • a) ▸ ht⟩

/-- Test the unique representation at the full sum, one label at a time. -/
def checkValid : List G → Bool
  | [] => true
  | a :: A =>
      !A.contains a && checkValid A &&
        (List.range (A.length + 2)).all fun k =>
          k == 1 || !reaches A (A.length + 1 - k) (A.sum + a - k • a)

theorem checkValid_sound (A : List G) (h : checkValid A = true) :
    (A : Multiset G).Nodup ∧ Valid (A : Multiset G) := by
  induction A with
  | nil =>
    refine ⟨by simp, ?_⟩
    intro B _ hcard _
    exact Multiset.card_eq_zero.mp hcard
  | cons a A ih =>
    simp only [checkValid, Bool.and_eq_true] at h
    obtain ⟨⟨ha, hA⟩, hcopies⟩ := h
    have hnot : a ∉ (A : Multiset G) := by simpa using ha
    obtain ⟨hnd, hv⟩ := ih hA
    rw [← Multiset.cons_coe]
    refine ⟨Multiset.nodup_cons.mpr ⟨hnot, hnd⟩, (valid_cons_iff hnot).mpr ⟨hv, ?_⟩⟩
    rintro k hk hk1 ⟨t, ht, heq⟩
    have hkt := List.all_eq_true.mp hcopies k (List.mem_range.mpr (by simpa using Nat.lt_succ_of_le hk))
    have he : t = A.sum + a - k • a := eq_sub_of_add_eq (by simpa using heq)
    have hreach : reaches A (A.length + 1 - k) (A.sum + a - k • a) = true :=
      (reaches_iff A _ _).mpr (by simpa [← he] using ht)
    simp [hk1, hreach] at hkt

/-- The explicit eight-point witness in the repository's equality argument. -/
def equalityExample : List (ZMod 248) := [0, 1, 3, 7, 15, 31, 63, 127]

set_option maxRecDepth 10000 in
theorem equality_at_248 : HasValidEight 248 := by
  have h := checkValid_sound equalityExample (by decide)
  exact ⟨by decide, (equalityExample : Multiset (ZMod 248)), h.1, rfl, h.2⟩

end CyclicMultisetSum
