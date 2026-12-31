# Ashutosh

**Mathematics and Computing · IIT Delhi**

[![Verify portfolio](https://github.com/Ashutosh-Error404/Ashutosh-Error404/actions/workflows/verify.yml/badge.svg)](https://github.com/Ashutosh-Error404/Ashutosh-Error404/actions/workflows/verify.yml)

I study optimization, algorithms and probability. The projects below pair formal proofs in Lean 4 with computational checks in Python and MATLAB.

## When the largest weight loses

Which vertices on a path give the greatest total weight if you can’t pick two neighbors?

![Selecting the center gives 9. Selecting both endpoints gives 5 plus 5, or 10.](path-optimum/path-example.png)

A greedy algorithm takes the 9 and blocks both neighbors. The two endpoints together score 10. The [Lean proof](https://github.com/Ashutosh-Error404/Ashutosh-Error404/blob/main/path-optimum/PathOpt.lean) handles every list of integer weights by tracking two cases for each remaining path. Its first vertex is either available or blocked by the previous choice.

[Try the solver](https://github.com/Ashutosh-Error404/Ashutosh-Error404/tree/main/path-optimum) · [Inspect the Python oracle](https://github.com/Ashutosh-Error404/Ashutosh-Error404/blob/main/path-optimum/tests/compare.py)

## Selected work

| Project | Question | Evidence |
| --- | --- | --- |
| [Verified path optimization](https://github.com/Ashutosh-Error404/Ashutosh-Error404/tree/main/path-optimum) | Is every returned selection feasible and optimal? | Lean 4 proof and 20,000 comparisons against exhaustive search in Python |
| [Lean proof benchmark](https://github.com/Ashutosh-Error404/Ashutosh-Error404/tree/main/lean-proof-bench) | Does a candidate prove the specified theorem? | 12 fixed goals, reference proofs, an axiom audit and seven evaluator tests |
| [Cross-intersecting families](https://github.com/Ashutosh-Error404/Ashutosh-Error404/tree/main/intersecting-families) | When is a maximal pair also maximum? | Mathlib proof of the exact deficit and 65,812 small cases in Python |
| [Heat equation lab](https://github.com/Ashutosh-Error404/Ashutosh-Error404/tree/main/heat-equation-lab) | How does a finer grid change the error? | MATLAB solvers and 1,002 nodal values checked against exact solutions in Python |

## Background

I’m pursuing a B.Tech. in Mathematics and Computing at the Indian Institute of Technology Delhi. My work has included data validation at Accenture and predictive modeling during a remote research internship at the University of New South Wales.

[LinkedIn](https://www.linkedin.com/in/ashutoshiitd)

<sub>These portfolio projects were developed with OpenAI Codex. Each project includes its source, reproduction steps and the scope of its checks. MATLAB code was tested with GNU Octave.</sub>
