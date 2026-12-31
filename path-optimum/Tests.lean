import PathOpt
open PathOpt
example : solve [] = ⟨[], 0⟩ := by decide
example : solve [-4, -1] = ⟨[false, false], 0⟩ := by decide
example : solve [7, 7] = ⟨[false, true], 7⟩ := by decide
example : solve [5, 9, 5] = ⟨[true, false, true], 10⟩ := by decide
example : solve [0, 0, 0] = ⟨[false, false, false], 0⟩ := by decide
#print axioms PathOpt.solve_correct
