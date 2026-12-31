# Checking Lean proof attempts against fixed targets

This small benchmark asks a precise question. Given a target proposition and the definitions it depends on, can a candidate supply one Lean term that proves it? A submission cannot choose its own statement. The runner checks the resulting theorem's transitive axioms.

**Reproduced on Lean 4.19.0** · 12/12 reference solutions accepted · 2/12 solved by the arithmetic baseline · 7/7 verifier tests passed.

## Try one task

Install [Lean via elan](https://lean-lang.org/install/) and Python 3.10+. No additional Python packages are required. Run the commands from this directory.

```sh
lake build
printf 'by\n  intro n k\n  omega\n' > /tmp/packing.lean
python3 verify.py --task T02 --proof /tmp/packing.lean
python3 verify.py --references --json /tmp/reference.json
python3 verify.py --baseline --json /tmp/baseline.json
python3 -m unittest discover -s tests -v
```

For T02 the fixed goal is `∀ n k : Nat, (n + 2) / 3 ≤ k ↔ n ≤ 3 * k`. A candidate contains only a proof term. In a new attempt, use [the formal targets](Bench/Tasks.lean) and the problem descriptions below. The reference directory is deliberately separate from the imports used for evaluation.

## Task catalogue

Difficulty is an editorial estimate of the reasoning needed. The baseline unfolds the target, introduces binders and calls `omega`. It is a deterministic tactic experiment. No language model was evaluated.

| ID | Level | Problem | Key step in the reference | Baseline |
| --- | --- | --- | --- | --- |
| [T01](solutions/T01.lean) | Basic | Restore a budget after subtracting two affordable costs. | The budget hypothesis rules out truncation. | Pass |
| [T02](solutions/T02.lean) | Basic | Characterize when objects fit into groups of three. | Express ceiling division as a floor. | Pass |
| [T03](solutions/T03.lean) | Basic | Recover injectivity of the inner map from a composition. | Apply the outer map to the equality. | Fail |
| [T04](solutions/T04.lean) | Basic | Prove the difference of squares for signed integers. | Commute the cross terms before cancellation. | Fail |
| [T05](solutions/T05.lean) | Intermediate | Sum the first n odd numbers. | Expand the successor square after induction. | Fail |
| [T06](solutions/T06.lean) | Intermediate | Show that swapping neighboring pairs twice restores a list. | Include the singleton case in two-step induction. | Fail |
| [T07](solutions/T07.lean) | Intermediate | Specify reverse with an accumulator. | Leave the accumulator general in the induction hypothesis. | Fail |
| [T08](solutions/T08.lean) | Intermediate | Bound the marginal gain from prepending a path vertex. | Prove nonnegativity for the tail before bounding the head. | Fail |
| [T09](solutions/T09.lean) | Intermediate | Relate the parity of a walk's length and displacement. | Build the witness counting backward steps. | Fail |
| [T10](solutions/T10.lean) | Advanced | Prove correctness of a stack compiler for subtraction. | Strengthen induction to any stack and continuation. | Fail |
| [T11](solutions/T11.lean) | Advanced | Compute the change in total cost when start times shift. | Align both recursive calls at the shifted start. | Fail |
| [T12](solutions/T12.lean) | Advanced | Derive a scalar recurrence from a two-state path optimizer. | Subtract the blocked score from the free score. | Fail |

## What counts as a pass?

1. [Python](verify.py) selects a fixed target ID, writes the submitted term as data and starts a fresh Lean process. Attempts are limited to 32 KiB and 30 seconds.
2. [Lean](Bench.lean) parses one complete term with `Parser.runParserCategory` and elaborates it as the proof of a declaration with the selected target. Extra commands are rejected.
3. The checker uses `Lean.collectAxioms` and accepts only dependencies from `propext`, `Classical.choice` and `Quot.sound`. A placeholder or a proof relying on an extra axiom fails the audit.
4. The runner requires success from Lean and an explicit acceptance message for that task. References and single submissions return a nonzero exit code on failure. Baseline mode reports misses as experimental results.

[Tests](tests/test_verifier.py) cover a valid proof, a different proposition, placeholders, a trailing command, an unknown ID, input size and timeout. A common false start on T10 is to fix the continuation before induction. The left subtree must instead run with the right subtree's code still pending, which explains the stronger statement.

**Trust boundary.** Only run reviewed submissions locally. Lean terms can invoke metaprograms. This harness checks correctness in a trusted environment and provides no operating-system isolation. For untrusted runs, use a disposable offline environment without credentials or writable host mounts and enforce process, memory and CPU limits externally.
