by
  intro e
  induction e with
  | lit n => intro s k; rfl
  | sub x y hx hy =>
    intro s k
    rw [emit, hx, hy, run, eval]
