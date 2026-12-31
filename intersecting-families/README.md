# Completing cross-intersecting families

Let $A$ and $B$ be families of subsets of an $n$-element ground set. They are **cross-intersecting** when every set in $A$ meets every set in $B$. How many more sets can be added without losing this property?

For example, let the ground set be $\\{1,2,3\\}$ and let both families consist only of $\\{1\\}$. Adding the three other sets containing 1 to each side gives two families of size four. Each pair across the two sides still meets at 1. The six new sets use all the available room.

## Main result

Write $U(A)$ for all supersets of members of $A$, and $H(A)$ for all sets meeting every member of $A$. The Lean theorem [`deficit`](Cross.lean) proves the identity

$$
|A| + |B| + |U(A) \\setminus A| + |H(A) \\setminus B| = 2^n.
$$

The two difference terms count the sets added by a particular completion. A completion with the same total size can distribute those additions differently.

| Formal result | Meaning |
| --- | --- |
| `blocker_duality` | A set meets every member of $A$ exactly when its complement contains no member of $A$. |
| `double_blocker` | $H(H(A)) = U(A)$. |
| `completion` | $U(A)$ and $H(A)$ are compatible and contain the original pair whenever it was compatible. |
| `partition_card` | Complementation matches the sets outside $H(A)$ bijectively with $U(A)$. |
| `sharp_iff` | Equality holds precisely when $A$ is upward closed and $B=H(A)$. |
| `maximal_iff_sharp` | Any pair that cannot be enlarged has the largest possible total size. |
| `star_sharp` | The family of all sets containing a fixed point attains equality when paired with itself. |

## Why it works

If a set $y$ misses some $x$ in $A$, then $x$ is contained in the complement of $y$. Conversely, any such containment gives a missed set. This proves the duality. Complementation is a bijection, so $|U(A)|+|H(A)|=2^n$.

Every set meeting $x$ meets every superset of $x$. Thus replacing $(A,B)$ by $(U(A),H(A))$ preserves compatibility, and counting the two differences gives the identity. If the original pair is maximal under inclusion, the completion adds nothing. Conversely, a pair with total size $2^n$ cannot grow.

The argument includes the empty ground set and empty families. A family containing the empty set has no possible hitting set.

## Reproduce

Install [Lean via elan](https://lean-lang.org/install/) and Python 3.10 or newer. The Lean toolchain and Mathlib revision are pinned. The first command downloads the required precompiled modules and can be skipped for a source build.

```sh
lake exe cache get Mathlib.Data.Fintype.Powerset Mathlib.Data.Finset.BooleanAlgebra Mathlib.Data.Finset.Card
lake build
lake env lean Examples.lean
python3 enumerate_pairs.py
```

[Examples](Examples.lean) include a non-saturated pair, a star and the empty-set edge case. The audited theorems use only `propext`, `Classical.choice` and `Quot.sound`. The independent [Python check](enumerate_pairs.py) represents subsets as bit masks and exhausts every ordered pair on up to three points.

| Points | Ordered pairs | Cross-intersecting | Maximum |
| ---: | ---: | ---: | ---: |
| 0 | 4 | 3 | 2 |
| 1 | 16 | 8 | 3 |
| 2 | 256 | 52 | 6 |
| 3 | 65,536 | 1,920 | 20 |

The finite checks help catch mismatches in the definitions. The Lean proof covers arbitrary finite ground sets. For related one-family results, see [Mathlib's intersecting families](https://github.com/leanprover-community/mathlib4/blob/v4.19.0/Mathlib/Combinatorics/SetFamily/Intersecting.lean).
