# Ashutosh

**Mathematics and Computing · IIT Delhi**

[![Verify portfolio](https://github.com/Ashutosh-Error404/Ashutosh-Error404/actions/workflows/verify.yml/badge.svg)](https://github.com/Ashutosh-Error404/Ashutosh-Error404/actions/workflows/verify.yml)

I study optimization, algorithms and probability. I’m interested in the gap between finding a plausible answer and proving that it works for every input.

## A three-vertex example

Suppose the weights are **5 — 9 — 5** and adjacent vertices cannot both be selected. Taking the heaviest vertex gives 9. Taking the two ends gives 10. The Lean proof tracks two optima for each suffix, depending on whether the previous vertex blocks the next choice.

[Read the Lean proof](https://github.com/Ashutosh-Error404/Ashutosh-Error404/blob/main/path-optimum/PathOpt.lean) · [Try the solver](https://github.com/Ashutosh-Error404/Ashutosh-Error404/tree/main/path-optimum) · [Inspect the Python oracle](https://github.com/Ashutosh-Error404/Ashutosh-Error404/blob/main/path-optimum/tests/compare.py)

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
