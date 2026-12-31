import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Finset.BooleanAlgebra
import Mathlib.Data.Finset.Card

/-!
# Completing cross-intersecting families

For a fixed family A, its blocker is the set of all possible partners. Taking
the blocker twice simply adds the supersets missing from A. This gives a
canonical completion to a maximum pair and an exact count of missing sets.
-/
namespace Cross
open Finset

abbrev Family (α : Type*) := Finset (Finset α)

variable {α : Type*} [DecidableEq α] [Fintype α]

def Meets (x y : Finset α) : Prop := ∃ a ∈ x, a ∈ y

def Compatible (A B : Family α) : Prop := ∀ x ∈ A, ∀ y ∈ B, Meets x y

def upward (A : Family α) : Family α :=
  univ.filter fun x => ∃ y ∈ A, y ⊆ x

def blocker (A : Family α) : Family α :=
  univ.filter fun y => ∀ x ∈ A, ∃ a ∈ x, a ∈ y

variable {A B : Family α} {x y : Finset α}

theorem mem_upward : x ∈ upward A ↔ ∃ s ∈ A, s ⊆ x := by
  simp [upward]

theorem mem_blocker : y ∈ blocker A ↔ ∀ x ∈ A, Meets x y := by
  simp [blocker, Meets]

theorem subset_upward (A : Family α) : A ⊆ upward A :=
  fun s hs => mem_upward.mpr ⟨s, hs, Subset.rfl⟩

theorem compatible_iff : Compatible A B ↔ B ⊆ blocker A := by
  constructor
  · intro h y hy
    exact mem_blocker.mpr fun x hx => h x hx y hy
  · intro h x hx y hy
    exact mem_blocker.mp (h hy) x hx

omit [DecidableEq α] [Fintype α] in
theorem Compatible.symm (h : Compatible A B) : Compatible B A := by
  intro y hy x hx
  obtain ⟨a, ha, hb⟩ := h x hx y hy
  exact ⟨a, hb, ha⟩

/-- The complement of a hitting set contains no member of A. -/
theorem blocker_duality : y ∈ blocker A ↔ yᶜ ∉ upward A := by
  rw [mem_blocker, mem_upward]
  constructor
  · rintro h ⟨x, hx, hxy⟩
    obtain ⟨a, ha, hb⟩ := h x hx
    exact mem_compl.mp (hxy ha) hb
  · intro h x hx
    by_contra hn
    exact h ⟨x, hx, fun a ha => mem_compl.mpr fun hb => hn ⟨a, ha, hb⟩⟩

theorem upward_idem (A : Family α) : upward (upward A) = upward A := by
  apply Subset.antisymm _ (subset_upward _)
  intro x hx
  obtain ⟨y, hy, hyx⟩ := mem_upward.mp hx
  obtain ⟨z, hz, hzy⟩ := mem_upward.mp hy
  exact mem_upward.mpr ⟨z, hz, hzy.trans hyx⟩

theorem upward_blocker (A : Family α) : upward (blocker A) = blocker A := by
  apply Subset.antisymm _ (subset_upward _)
  intro x hx
  obtain ⟨y, hy, hyx⟩ := mem_upward.mp hx
  apply mem_blocker.mpr
  intro z hz
  obtain ⟨a, ha, hay⟩ := mem_blocker.mp hy z hz
  exact ⟨a, ha, hyx hay⟩

theorem double_blocker (A : Family α) : blocker (blocker A) = upward A := by
  ext y
  rw [blocker_duality, upward_blocker, blocker_duality, compl_compl, not_not]

theorem blocker_upward (A : Family α) : blocker (upward A) = blocker A := by
  ext y
  rw [blocker_duality, upward_idem, blocker_duality]

theorem completion (A : Family α) : Compatible (upward A) (blocker A) := by
  rw [compatible_iff, blocker_upward]

/-- Count the complement image of the upward closure, with no nonempty assumptions. -/
theorem partition_card (A : Family α) :
    (blocker A).card + (upward A).card = 2 ^ Fintype.card α := by
  have eq : (univ : Family α) \ blocker A = (upward A).image (fun x => xᶜ) := by
    ext y
    simp only [mem_sdiff, mem_univ, true_and, blocker_duality, not_not, mem_image]
    constructor
    · exact fun h => ⟨yᶜ, h, compl_compl _⟩
    · rintro ⟨z, hz, rfl⟩
      simpa using hz
  have h := card_sdiff_add_card_eq_card (subset_univ (blocker A))
  rw [eq, card_image_of_injective _ compl_injective, card_univ, Fintype.card_finset] at h
  exact (Nat.add_comm _ _).trans h

/-- A quantitative form of the extremal inequality. -/
theorem deficit (h : Compatible A B) :
    A.card + B.card + (upward A \ A).card + (blocker A \ B).card =
      2 ^ Fintype.card α := by
  have left := card_sdiff_add_card_eq_card (subset_upward A)
  have right := card_sdiff_add_card_eq_card (compatible_iff.mp h)
  have total := partition_card A
  omega

theorem sum_bound (h : Compatible A B) : A.card + B.card ≤ 2 ^ Fintype.card α := by
  have := deficit h
  omega

theorem sharp_iff (h : Compatible A B) :
    A.card + B.card = 2 ^ Fintype.card α ↔ upward A = A ∧ blocker A = B := by
  have total := partition_card A
  constructor
  · intro he
    have ha := card_le_card (subset_upward A)
    have hb := card_le_card (compatible_iff.mp h)
    exact ⟨(eq_of_subset_of_card_le (subset_upward A) (by omega)).symm,
      (eq_of_subset_of_card_le (compatible_iff.mp h) (by omega)).symm⟩
  · rintro ⟨h₁, h₂⟩
    rw [h₁, h₂] at total
    omega

/-- Even an inclusion-maximal pair is globally optimal. -/
def MaximalPair (A B : Family α) : Prop :=
  Compatible A B ∧ ∀ C D, Compatible C D → A ⊆ C → B ⊆ D → C = A ∧ D = B

theorem maximal_iff_sharp (h : Compatible A B) :
    MaximalPair A B ↔ A.card + B.card = 2 ^ Fintype.card α := by
  constructor
  · intro hm
    exact (sharp_iff h).mpr (hm.2 _ _ (completion A) (subset_upward A) (compatible_iff.mp h))
  · intro he
    refine ⟨h, ?_⟩
    intro C D hc hac hbd
    have := sum_bound hc
    have ca := card_le_card hac
    have db := card_le_card hbd
    exact ⟨(eq_of_subset_of_card_le hac (by omega)).symm,
      (eq_of_subset_of_card_le hbd (by omega)).symm⟩

def star (a : α) : Family α := univ.filter fun x => a ∈ x

theorem star_self_dual (a : α) : blocker (star a) = star a := by
  ext x
  rw [mem_blocker]
  constructor
  · intro h
    obtain ⟨b, hb, hbx⟩ := h {a} (by simp [star])
    rw [mem_singleton] at hb
    subst b
    simpa [star] using hbx
  · intro hx y hy
    exact ⟨a, (mem_filter.mp hy).2, (mem_filter.mp hx).2⟩

theorem star_sharp (a : α) : (star a).card + (star a).card = 2 ^ Fintype.card α := by
  have hu := double_blocker (star a)
  rw [star_self_dual, star_self_dual] at hu
  have h := partition_card (star a)
  rwa [star_self_dual, ← hu] at h

end Cross
