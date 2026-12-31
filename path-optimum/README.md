# Maximum weight independent set on a path

For a row of weighted vertices, select a subset with maximum total weight and no two adjacent positions. Weights may be negative and selecting nothing is legal.

On the input `5 9 5`, a greedy choice takes 9 and blocks both neighbors. The optimal mask is `101`, worth 10. On `7 7` the two optima tie, and the implementation returns `01`.

## Run the solver

Install [Lean via elan](https://lean-lang.org/install/) and use Python 3.10 or newer. From this directory, run

```sh
lake build
printf '5 9 5\n7 7\n-3 -9\n\n' | .lake/build/bin/pathopt
lake env lean Tests.lean
python3 tests/compare.py --octave
```

The four output lines are `10|101`, `7|01`, `0|00` and `0|`. A blank input line represents an empty path. Omit `--octave` for Lean and Python alone. In MATLAB, run `addpath('matlab'); test_path_optimum; [z, mask] = path_optimum([5 9 5])`.

## What is proved

[`solve_correct`](PathOpt.lean) quantifies over **every list of integer weights**. The returned mask has the right length, has no adjacent selections and sums to the reported score. Every other mask of the right length with the same spacing constraint has score at most that value.

1. `Feasible` generates legal choices and their scores. The separate predicate `Spaced` states the adjacency rule directly. The proof `feasible_of_spaced` shows that every admissible competitor is covered.
2. For each suffix, `table` carries two plans. The free plan can take the first vertex. The blocked plan must skip it. If the suffix scores are $F$ and $B$, prepending weight $w$ produces $(\\max(F,w+B),F)$.
3. The inductive step splits each possible competitor by its first decision. Skipping uses the free suffix bound. Taking uses the blocked bound plus $w$. The larger candidate is itself feasible.
4. `table_optimal` proves both invariants together, and `solve_correct` removes the internal representation.

The algorithm performs a linear number of score comparisons and additions. The witness and recursion use linear space. Integer arithmetic costs depend on the size of the weights.

## What is tested

The [Python oracle](tests/compare.py) enumerates every legal bit mask independently of the recurrence. It considers masks in lexicographic order, so it also checks the skip-on-tie policy. The suite covers 19,531 paths of lengths 0–6 over $\\{-2,-1,0,1,2\\}$ and 469 reproducibly sampled paths of lengths 7–12.

| Implementation | Exact score and mask matches |
| --- | ---: |
| Lean 4.19 executable | 20,000 / 20,000 |
| [MATLAB implementation](matlab/path_optimum.m) under GNU Octave 9.4 | 20,000 / 20,000 |

The formal theorem covers the Lean function. The CLI, MATLAB port and tie order have executable checks. The MATLAB code accepts integer-valued doubles within a conservative precision limit and reconstructs its mask in a separate forward pass.
