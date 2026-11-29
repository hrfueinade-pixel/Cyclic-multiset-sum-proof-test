import CyclicMultisetSum.SubsetSums

/-! The validity argument for projecting an antipodal pair. -/

namespace CyclicMultisetSum

variable {G H : Type*} [AddCommGroup G] [AddCommGroup H]

/-- If the fiber of the common image of `a` and `b` consists of those two elements,
deleting `b` and projecting preserves validity. A lifted rival can be completed
with whichever of `a` and `b` corrects its sum. -/
theorem Valid.project_pair {A : Multiset G} {a b : G} (hA : Valid (b ::ₘ A))
    (ha : a ∈ A) (f : G →+ H) (himage : f a = f b)
    (hfiber : ∀ x, f x = f a → x = a ∨ x = b) : Valid (A.map f) := by
  intro R hR hcard hsum
  obtain ⟨C, hC, rfl⟩ := exists_supported_preimage f A R hR
  have hcard' : C.card = A.card := by simpa using hcard
  have hsum' : f C.sum = f A.sum := by simpa only [Multiset.sum_hom] using hsum
  let x := (b ::ₘ A).sum - C.sum
  have hx : f x = f a := by
    simp [x, hsum', himage]
  have hxA : x ∈ b ::ₘ A := by
    rcases hfiber x hx with he | he
    · exact he.symm ▸ Multiset.mem_cons_of_mem ha
    · exact he.symm ▸ Multiset.mem_cons_self _ _
  have he := hA (x ::ₘ C) (fun y hy => by
    rcases Multiset.mem_cons.mp hy with rfl | hy
    · exact hxA
    · exact Multiset.mem_cons_of_mem (hC y hy))
    (by simp [hcard']) (by simp [x])
  have hmap := congrArg (Multiset.map f) he
  apply (Multiset.cons_inj_right (f b)).mp
  simpa [hx, himage] using hmap

/-- Validity rules out any second collision among the retained labels. -/
theorem Valid.project_pair_nodup {A : Multiset G} {a b : G} (hA : Valid (b ::ₘ A))
    (hn : (b ::ₘ A).Nodup) (ha : a ∈ A) (f : G →+ H)
    (hfiber : ∀ x, f x = f a → x = a ∨ x = b) : (A.map f).Nodup := by
  obtain ⟨hb, hnd⟩ := Multiset.nodup_cons.mp hn
  apply (Multiset.nodup_map_iff_of_inj_on (s := A) ?_).mpr hnd
  intro x hx y hy hxy
  by_contra hne
  have hxa : x ≠ a := by
    intro he
    subst x
    exact (hfiber y hxy.symm).elim (fun h => hne h.symm) (fun h => hb (h ▸ hy))
  have hf : f (x - y + a) = f a := by simp [hxy]
  have hsum : x + a = y + b := by
    rcases hfiber _ hf with he | he
    · exact (hne (sub_eq_zero.mp (add_right_cancel (he.trans (zero_add a).symm)))).elim
    · calc
        x + a = (x - y + a) + y := by rw [add_right_comm, sub_add_cancel]
        _ = y + b := by rw [he, add_comm]
  have hle : x ::ₘ a ::ₘ 0 ≤ b ::ₘ A := by
    apply (Multiset.le_iff_subset (by simp [hxa])).mpr
    intro z hz
    rcases (show z = x ∨ z = a by simpa using hz) with rfl | rfl
    · exact Multiset.mem_cons_of_mem hx
    · exact Multiset.mem_cons_of_mem ha
  have hEq : y ::ₘ b ::ₘ (0 : Multiset G) = x ::ₘ a ::ₘ 0 :=
    hA.protect hle (by
      intro z hz
      rcases (show z = y ∨ z = b by simpa using hz) with rfl | rfl
      · exact Multiset.mem_cons_of_mem hy
      · exact Multiset.mem_cons_self _ _)
      (by simp) (by simpa using hsum.symm)
  have hmem : b ∈ x ::ₘ a ::ₘ (0 : Multiset G) := hEq ▸
    (by simp : b ∈ y ::ₘ b ::ₘ (0 : Multiset G))
  exact hb ((show b = x ∨ b = a by simpa using hmem).elim (· ▸ hx) (· ▸ ha))

/-- Reduction from order `M + M` to order `M`. -/
def halfOrderProjection (M : ℕ) [NeZero M] : ZMod (M + M) →+ ZMod M := by
  cases M with
  | zero => exact (NeZero.ne 0 rfl).elim
  | succ m =>
    let reduce (x : Fin (m.succ + m.succ)) : Fin m.succ :=
      ⟨x.val % m.succ, Nat.mod_lt _ (Nat.succ_pos _)⟩
    refine { toFun := reduce, map_zero' := ?_, map_add' := ?_ }
    · rfl
    · intro x y
      apply Fin.ext
      let a : Fin (m.succ + m.succ) := x
      let b : Fin (m.succ + m.succ) := y
      change ((a.val + b.val) % (m.succ + m.succ)) % m.succ =
        (a.val % m.succ + b.val % m.succ) % m.succ
      have hd : m.succ ∣ m.succ + m.succ := Nat.dvd_add (dvd_refl _) (dvd_refl _)
      simp [hd]

private theorem val_eq_remainder_or_add {M : ℕ} (x : Fin (M + M)) :
    x.val = x.val % M ∨ x.val = x.val % M + M := by
  by_cases hx : x.val < M
  · exact Or.inl (Nat.mod_eq_of_lt hx).symm
  · right
    rw [Nat.mod_eq_sub_mod (by omega : M ≤ x.val), Nat.mod_eq_of_lt (by omega : x.val - M < M)]
    omega

theorem halfOrderProjection_fiber {M : ℕ} [NeZero M] {a b : ZMod (M + M)}
    (hne : a ≠ b) (hab : halfOrderProjection M a = halfOrderProjection M b)
    (x : ZMod (M + M)) (hx : halfOrderProjection M x = halfOrderProjection M a) :
    x = a ∨ x = b := by
  cases M with
  | zero => exact (NeZero.ne 0 rfl).elim
  | succ m =>
    let af : Fin (m.succ + m.succ) := a
    let bf : Fin (m.succ + m.succ) := b
    let xf : Fin (m.succ + m.succ) := x
    have hab' : af.val % m.succ = bf.val % m.succ :=
      congrArg (fun z : ZMod m.succ => (show Fin m.succ from z).val) hab
    have hx' : xf.val % m.succ = af.val % m.succ :=
      congrArg (fun z : ZMod m.succ => (show Fin m.succ from z).val) hx
    have hne' : af.val ≠ bf.val := fun h => hne (Fin.ext h)
    have hp : xf.val = af.val ∨ xf.val = bf.val := by
      rcases val_eq_remainder_or_add af with ha | ha <;>
        rcases val_eq_remainder_or_add bf with hb | hb <;>
        rcases val_eq_remainder_or_add xf with hx | hx <;> omega
    exact hp.imp Fin.ext Fin.ext

/-- Two residues have the same half-order image exactly when their doubles agree. -/
theorem halfOrderProjection_eq_iff_double_eq {M : ℕ} [NeZero M] (a b : ZMod (M + M)) :
    halfOrderProjection M a = halfOrderProjection M b ↔ a + a = b + b := by
  cases M with
  | zero => exact (NeZero.ne 0 rfl).elim
  | succ m =>
    let af : Fin (m.succ + m.succ) := a
    let bf : Fin (m.succ + m.succ) := b
    change (⟨af.val % m.succ, Nat.mod_lt _ (Nat.succ_pos _)⟩ : Fin m.succ) =
      ⟨bf.val % m.succ, Nat.mod_lt _ (Nat.succ_pos _)⟩ ↔ af + af = bf + bf
    rw [Fin.ext_iff, Fin.ext_iff, Fin.val_add, Fin.val_add]
    change af.val ≡ bf.val [MOD m.succ] ↔
      af.val + af.val ≡ bf.val + bf.val [MOD m.succ + m.succ]
    simpa only [two_mul] using
      (Nat.ModEq.mul_left_cancel_iff' (a := af.val) (b := bf.val) (m := m.succ)
        (by decide : (2 : ℕ) ≠ 0)).symm

/-- Validity descends to half order after deleting one endpoint of a distinct
pair identified by reduction. -/
theorem Valid.half_order {M : ℕ} [NeZero M] {A : Multiset (ZMod (M + M))}
    {a b : ZMod (M + M)} (hA : Valid (b ::ₘ A)) (ha : a ∈ A) (hne : a ≠ b)
    (hab : halfOrderProjection M a = halfOrderProjection M b) :
    Valid (A.map (halfOrderProjection M)) :=
  hA.project_pair ha _ hab (halfOrderProjection_fiber hne hab)

/-- Half-order projection also preserves distinctness after deleting the
identified endpoint. -/
theorem Valid.half_order_nodup {M : ℕ} [NeZero M] {A : Multiset (ZMod (M + M))}
    {a b : ZMod (M + M)} (hA : Valid (b ::ₘ A)) (hn : (b ::ₘ A).Nodup)
    (ha : a ∈ A) (hne : a ≠ b) (hab : halfOrderProjection M a = halfOrderProjection M b) :
    (A.map (halfOrderProjection M)).Nodup :=
  hA.project_pair_nodup hn ha _ (halfOrderProjection_fiber hne hab)

end CyclicMultisetSum
