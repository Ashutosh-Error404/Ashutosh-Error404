by
  intro xs
  induction xs with
  | nil => intro t d; simp [mergeCost]
  | cons x xs ih =>
    intro t d
    rw [mergeCost, mergeCost, show t + d + 1 = t + 1 + d by omega,
        ih, List.length_cons, Nat.succ_mul]
    omega
