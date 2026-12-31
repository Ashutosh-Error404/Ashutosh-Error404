import Std

/-!
# Maximum weight independent sets on a path

A bit selects the vertex at the same position in the weight list. The specification
generates valid decisions independently of the dynamic program. In particular it
does not mention max, the tie rule or the two running optima.
-/
namespace PathOpt

structure Plan where
  bits : List Bool
  score : Int
  deriving DecidableEq, Repr

/-- The flag records whether the previous vertex was taken. -/
inductive Feasible : Bool → List Int → List Bool → Int → Prop where
  | done {b} : Feasible b [] [] 0
  | skip {b w ws bits z} : Feasible false ws bits z →
      Feasible b (w :: ws) (false :: bits) z
  | take {w ws bits z} : Feasible true ws bits z →
      Feasible false (w :: ws) (true :: bits) (w + z)

theorem Feasible.length_eq {b ws bits z} (h : Feasible b ws bits z) :
    bits.length = ws.length := by
  induction h <;> simp_all

/-- A second description of the adjacency condition, useful to clients. -/
def Spaced (prev : Bool) : List Bool → Prop
  | [] => True
  | x :: xs => (prev = true → x = false) ∧ Spaced x xs

theorem Feasible.spaced {b ws bits z} (h : Feasible b ws bits z) :
    Spaced b bits := by
  induction h <;> simp_all [Spaced]

def value : List Int → List Bool → Int
  | w :: ws, x :: xs => (if x then w else 0) + value ws xs
  | _, _ => 0

theorem Feasible.value_eq {b ws bits z} (h : Feasible b ws bits z) :
    value ws bits = z := by
  induction h <;> simp_all [value]

/-- Completeness prevents a specification that accidentally excludes some competitors. -/
theorem feasible_of_spaced {ws : List Int} {bits : List Bool} {b : Bool}
    (hl : bits.length = ws.length) (hs : Spaced b bits) :
    Feasible b ws bits (value ws bits) := by
  induction ws generalizing b bits with
  | nil =>
    cases bits with
    | nil => exact .done
    | cons => simp at hl
  | cons w ws ih =>
    cases bits with
    | nil => simp at hl
    | cons x xs =>
      have tail := ih (b := x) (bits := xs) (by simpa using hl) hs.2
      cases x with
      | false => simpa only [value, Bool.false_eq_true, ↓reduceIte, Int.zero_add]
                    using (Feasible.skip (b := b) (w := w) tail)
      | true =>
        cases b with
        | false => exact .take tail
        | true => simp [Spaced] at hs

def Plan.skip (p : Plan) : Plan := ⟨false :: p.bits, p.score⟩
def Plan.take (w : Int) (p : Plan) : Plan := ⟨true :: p.bits, w + p.score⟩

/-- Prefer skipping the current vertex on ties. -/
def better (skip take : Plan) : Plan :=
  if skip.score < take.score then take else skip

/-- The first plan is unrestricted. The second must skip the first vertex. -/
def table : List Int → Plan × Plan
  | [] => (⟨[], 0⟩, ⟨[], 0⟩)
  | w :: ws =>
    let (free, blocked) := table ws
    (better free.skip (blocked.take w), free.skip)

def solve (ws : List Int) : Plan := (table ws).1

def Optimal (b : Bool) (ws : List Int) (p : Plan) : Prop :=
  Feasible b ws p.bits p.score ∧ ∀ bits z, Feasible b ws bits z → z ≤ p.score

private theorem step {w : Int} {ws : List Int} {p q : Plan}
    (hp : Optimal false ws p) (hq : Optimal true ws q) :
    Optimal false (w :: ws) (better p.skip (q.take w)) ∧
    Optimal true (w :: ws) p.skip := by
  have hs : Feasible false (w :: ws) p.skip.bits p.skip.score := .skip hp.1
  have ht : Feasible false (w :: ws) (q.take w).bits (q.take w).score := .take hq.1
  have low₁ : p.skip.score ≤ (better p.skip (q.take w)).score := by
    unfold better
    split <;> omega
  have low₂ : (q.take w).score ≤ (better p.skip (q.take w)).score := by
    unfold better
    split <;> omega
  constructor
  · constructor
    · unfold better
      split
      · exact ht
      · exact hs
    · intro bits z h
      cases h with
      | skip h' => exact Int.le_trans (hp.2 _ _ h') low₁
      | take h' => exact Int.le_trans (Int.add_le_add_left (hq.2 _ _ h') w) low₂
  · refine ⟨.skip hp.1, ?_⟩
    intro bits z h
    cases h with
    | skip h' => exact hp.2 _ _ h'

theorem table_optimal (ws : List Int) :
    Optimal false ws (table ws).1 ∧ Optimal true ws (table ws).2 := by
  induction ws with
  | nil =>
    constructor <;> refine ⟨.done, ?_⟩ <;> intro bits z h <;> cases h <;> exact Int.le_refl _
  | cons w ws ih => exact step ih.1 ih.2

theorem solve_correct (ws : List Int) :
    (solve ws).bits.length = ws.length ∧
    Spaced false (solve ws).bits ∧
    value ws (solve ws).bits = (solve ws).score ∧
    ∀ bits, bits.length = ws.length → Spaced false bits →
      value ws bits ≤ (solve ws).score := by
  have h : Optimal false ws (solve ws) := (table_optimal ws).1
  exact ⟨h.1.length_eq, h.1.spaced, h.1.value_eq,
    fun bits hl hs => h.2 bits _ (feasible_of_spaced hl hs)⟩

end PathOpt
