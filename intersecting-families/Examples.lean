import Cross

open Cross
example : Compatible ({ {0} } : Family (Fin 2)) { {0}, {0,1} } := by
  intro x hx y hy
  simp at hx hy
  subst x
  rcases hy with rfl | rfl <;> exact ⟨0, by simp, by simp⟩

example : (star (0 : Fin 3)).card = 4 := by
  have h := star_sharp (0 : Fin 3)
  simp at h
  omega

example : (blocker ({∅} : Family (Fin 2))) = ∅ := by
  ext y
  simp [mem_blocker, Meets]

#print axioms Cross.deficit
#print axioms Cross.maximal_iff_sharp
#print axioms Cross.star_sharp
