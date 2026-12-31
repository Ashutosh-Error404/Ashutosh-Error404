by
  intro xs
  induction xs using swapPairs.induct <;> simp [swapPairs, *]
