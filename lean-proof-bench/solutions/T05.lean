by
  intro n
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [oddSum, ih, Nat.succ_mul n (n + 1), Nat.mul_succ n n]
    omega
