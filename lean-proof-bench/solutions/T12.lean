by
  intro ws
  induction ws with
  | nil => rfl
  | cons w ws ih =>
    simp only [best, gain]
    omega
