import Std

namespace Tasks

/-- Splitting a remainder under natural-number subtraction. -/
def T01 : Prop := ∀ x y cap : Nat, x + y ≤ cap → cap - x - y + (x + y) = cap

/-- The smallest container needed to pack objects in threes. -/
def T02 : Prop := ∀ n k : Nat, (n + 2) / 3 ≤ k ↔ n ≤ 3 * k

/-- Transfer injectivity backwards through a composition. -/
def T03 : Prop := ∀ f g : Nat → Nat,
    (∀ a b, g (f a) = g (f b) → a = b) → ∀ a b, f a = f b → a = b

/-- A symmetric cancellation identity holds without sign assumptions. -/
def T04 : Prop := ∀ a b : Int, (a + b) * (a - b) = a * a - b * b

def oddSum : Nat → Nat
  | 0 => 0
  | n + 1 => oddSum n + (2 * n + 1)

def T05 : Prop := ∀ n, oddSum n = n * n

def swapPairs : List Nat → List Nat
  | [] => []
  | [x] => [x]
  | x :: y :: xs => y :: x :: swapPairs xs

def T06 : Prop := ∀ xs, swapPairs (swapPairs xs) = xs

def revInto : List Nat → List Nat → List Nat
  | [], acc => acc
  | x :: xs, acc => revInto xs (x :: acc)

def T07 : Prop := ∀ xs acc, revInto xs acc = xs.reverse ++ acc

def gain : List Int → Int
  | [] => 0
  | w :: ws => max 0 (w - gain ws)

def T08 : Prop := ∀ w ws, 0 ≤ gain (w :: ws) ∧ gain (w :: ws) ≤ max 0 w

def walk : List Bool → Int
  | [] => 0
  | b :: bs => (if b then 1 else -1) + walk bs

def T09 : Prop := ∀ xs, ∃ k : Int, (xs.length : Int) - walk xs = 2 * k

inductive Expr where
  | lit (n : Int)
  | sub (left right : Expr)

def eval : Expr → Int
  | .lit n => n
  | .sub x y => eval x - eval y

inductive Op where
  | push (n : Int)
  | sub

def run : List Op → List Int → Option (List Int)
  | [], s => some s
  | .push n :: ops, s => run ops (n :: s)
  | .sub :: ops, y :: x :: s => run ops ((x - y) :: s)
  | .sub :: _, _ => none

def emit : Expr → List Op → List Op
  | .lit n, k => .push n :: k
  | .sub x y, k => emit x (emit y (.sub :: k))

def T10 : Prop := ∀ e s k, run (emit e k) s = run k (eval e :: s)

def mergeCost : List Nat → Nat → Nat
  | [], _ => 0
  | x :: xs, t => (x + t) + mergeCost xs (t + 1)

def T11 : Prop := ∀ xs t d, mergeCost xs (t + d) = mergeCost xs t + xs.length * d

def best : List Int → Int × Int
  | [] => (0, 0)
  | w :: ws =>
    let (a, b) := best ws
    (max a (w + b), a)

def T12 : Prop := ∀ ws, (best ws).1 - (best ws).2 = gain ws

end Tasks
