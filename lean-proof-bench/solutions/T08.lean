by
  intro w ws
  have h : 0 ≤ gain ws := by
    cases ws <;> simp only [gain] <;> omega
  rw [gain]
  omega
