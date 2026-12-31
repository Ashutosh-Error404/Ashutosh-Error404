by
  intro xs
  induction xs with
  | nil => exact ⟨0, rfl⟩
  | cons b bs ih =>
    obtain ⟨k, hk⟩ := ih
    cases b
    · refine ⟨k + 1, ?_⟩
      simp only [List.length_cons, walk, Bool.false_eq_true, ↓reduceIte]
      omega
    · refine ⟨k, ?_⟩
      simp only [List.length_cons, walk, ↓reduceIte]
      omega
