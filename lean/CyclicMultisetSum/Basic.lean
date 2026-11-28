import Mathlib.Algebra.BigOperators.Group.Multiset.Basic
import Mathlib.Data.Multiset.Filter

/-! Validity and the elementary protection and invariance arguments in Lemma 1. -/

namespace CyclicMultisetSum

section Protection

variable {G : Type*} [AddCommMonoid G]

/-- Every same-size multiset of elements from `A` with the same sum is `A`.
For a nodup multiset `A`, this is the uniqueness of the all-ones count vector. -/
def Valid (A : Multiset G) : Prop :=
  ∀ B : Multiset G, (∀ x ∈ B, x ∈ A) → B.card = A.card → B.sum = A.sum → B = A

/-- A sum attained by exactly `d` terms chosen from `A`, with repetition allowed. -/
def Reachable (A : Multiset G) (d : ℕ) (s : G) : Prop :=
  ∃ B : Multiset G, (∀ x ∈ B, x ∈ A) ∧ B.card = d ∧ B.sum = s

/-- Appending the complement in `A` protects any submultiset of `A`. -/
theorem Valid.protect {A B C : Multiset G} (hA : Valid A) (hB : B ≤ A)
    (hC : ∀ x ∈ C, x ∈ A) (hcard : C.card = B.card) (hsum : C.sum = B.sum) : C = B := by
  classical
  obtain ⟨D, rfl⟩ := Multiset.le_iff_exists_add.mp hB
  have h := hA (C + D) (by
    intro x hx
    rcases Multiset.mem_add.mp hx with hx | hx
    · exact hC x hx
    · exact Multiset.mem_add.mpr (Or.inr hx))
    (by simp [hcard]) (by simp [hsum])
  exact Multiset.add_left_inj.mp h

theorem Valid.hereditary {A B : Multiset G} (hA : Valid A) (hB : B ≤ A) : Valid B := by
  intro C hC hcard hsum
  exact hA.protect hB (fun x hx => Multiset.mem_of_le hB (hC x hx)) hcard hsum

/-- Reachability is monotone in the available labels. -/
theorem Reachable.mono {A B : Multiset G} {d : ℕ} {s : G} (h : Reachable A d s)
    (hAB : ∀ x ∈ A, x ∈ B) : Reachable B d s := by
  obtain ⟨W, hW, hd, hs⟩ := h
  exact ⟨W, fun x hx => hAB x (hW x hx), hd, hs⟩

/-- A set of available labels that omits an original point cannot attain the
full target in the full degree. This is the saturation pruning rule. -/
theorem Valid.not_reachable_of_missing_label {A B : Multiset G} {a : G} (hA : Valid A)
    (hBA : ∀ x ∈ B, x ∈ A) (ha : a ∈ A) (hnot : a ∉ B) :
    ¬ Reachable B A.card A.sum := by
  rintro ⟨C, hC, hcard, hsum⟩
  have he := hA C (fun x hx => hBA x (hC x hx)) hcard hsum
  exact hnot (hC a (he.symm ▸ ha))

/-- Two representations whose total cardinality and sum match those of a valid multiset
must be complementary submultisets of it. -/
theorem Valid.complementary {A B C : Multiset G} (hA : Valid A)
    (hB : ∀ x ∈ B, x ∈ A) (hC : ∀ x ∈ C, x ∈ A)
    (hcard : B.card + C.card = A.card) (hsum : B.sum + C.sum = A.sum) : B + C = A :=
  hA (B + C) (fun x hx => (Multiset.mem_add.mp hx).elim (hB x) (hC x))
    (by simpa using hcard) (by simpa using hsum)

theorem reachable_zero_iff {A : Multiset G} {s : G} : Reachable A 0 s ↔ s = 0 := by
  constructor
  · rintro ⟨B, _, hcard, hs⟩
    simpa [Multiset.card_eq_zero.mp hcard] using hs.symm
  · rintro rfl
    exact ⟨0, by simp, rfl, rfl⟩

end Protection

/-- Separate the copies of the new label from all other terms. -/
private theorem split_word {G : Type*} [DecidableEq G] {A B : Multiset G} {a : G}
    (hB : ∀ x ∈ B, x ∈ a ::ₘ A) :
    ∃ C : Multiset G, ∃ k : ℕ, (∀ x ∈ C, x ∈ A) ∧ B = C + Multiset.replicate k a := by
  let C := B.filter (· ≠ a)
  let D := B.filter (· = a)
  have hsplit : C + D = B := by
    simpa only [C, D, ne_eq, not_not] using Multiset.filter_add_not (· ≠ a) B
  have hD : D = Multiset.replicate D.card a := by
    apply Multiset.eq_replicate_card.mpr
    intro x hx
    exact (Multiset.mem_filter.mp hx).2
  refine ⟨C, D.card, ?_, hsplit.symm.trans (congrArg (C + ·) hD)⟩
  intro x hx
  rcases Multiset.mem_cons.mp (hB x (Multiset.mem_filter.mp hx).1) with he | hm
  · exact False.elim ((Multiset.mem_filter.mp hx).2 he)
  · exact hm

private theorem word_with_copies {G : Type*} {A B : Multiset G} {a : G} {k : ℕ}
    (hB : ∀ x ∈ B, x ∈ A) : ∀ x ∈ B + Multiset.replicate k a, x ∈ a ::ₘ A := by
  intro x hx
  rcases Multiset.mem_add.mp hx with hx | hx
  · exact Multiset.mem_cons_of_mem (hB x hx)
  · exact Multiset.mem_cons.mpr (Or.inl (Multiset.mem_replicate.mp hx).2)

section Reachability

variable {G : Type*} [AddCommMonoid G] [DecidableEq G]

/-- A word over `a ::ₘ A` splits into a word over `A` and copies of `a`. -/
theorem reachable_cons_iff {A : Multiset G} {a s : G} {d : ℕ} :
    Reachable (a ::ₘ A) d s ↔
      ∃ k ≤ d, ∃ t, Reachable A (d - k) t ∧ t + k • a = s := by
  constructor
  · rintro ⟨B, hB, hd, hs⟩
    obtain ⟨C, k, hC, rfl⟩ := split_word hB
    simp only [Multiset.card_add, Multiset.card_replicate] at hd
    exact ⟨k, by omega, C.sum, ⟨C, hC, by omega, rfl⟩, by simpa using hs⟩
  · rintro ⟨k, hk, t, ⟨B, hB, hcard, hsum⟩, ht⟩
    refine ⟨B + Multiset.replicate k a, word_with_copies hB, ?_, ?_⟩
    · simp [hcard, Nat.sub_add_cancel hk]
    · simpa [hsum] using ht

end Reachability

section Extension

variable {G : Type*} [AddCancelCommMonoid G] [DecidableEq G]

/-- Exact validity test when inserting a fresh point. The case of one copy reduces to
validity of the prefix, and every other copy count would give a rival. -/
theorem valid_cons_iff {A : Multiset G} {a : G} (ha : a ∉ A) :
    Valid (a ::ₘ A) ↔
      Valid A ∧ ∀ k ≤ A.card + 1, k ≠ 1 →
        ¬ ∃ t, Reachable A (A.card + 1 - k) t ∧ t + k • a = A.sum + a := by
  constructor
  · intro h
    refine ⟨h.hereditary (Multiset.le_cons_self _ _), ?_⟩
    rintro k hk hk1 ⟨t, ⟨B, hB, hbCard, hbSum⟩, ht⟩
    have hEq := h (B + Multiset.replicate k a) (word_with_copies hB)
      (by simp [hbCard, Nat.sub_add_cancel hk]) (by simpa [hbSum, add_comm a] using ht)
    have hba : a ∉ B := fun hmem => ha (hB a hmem)
    have hc := congrArg (Multiset.count a) hEq
    simp [Multiset.count_eq_zero_of_notMem hba, Multiset.count_eq_zero_of_notMem ha] at hc
    exact hk1 hc
  · rintro ⟨hA, hNo⟩ B hB hcard hsum
    obtain ⟨C, k, hC, rfl⟩ := split_word hB
    simp only [Multiset.card_add, Multiset.card_replicate, Multiset.card_cons] at hcard
    have htarget : C.sum + k • a = A.sum + a := by simpa [add_comm a] using hsum
    have hk1 : k = 1 := by
      by_contra hn
      exact hNo k (by omega) hn ⟨C.sum, ⟨C, hC, by omega, rfl⟩, htarget⟩
    have hEq : C = A := hA C hC (by omega) (add_right_cancel (b := a) (by simpa [hk1] using htarget))
    rw [hEq, hk1, Multiset.replicate_one, Multiset.add_comm, Multiset.singleton_add]

end Extension

end CyclicMultisetSum
