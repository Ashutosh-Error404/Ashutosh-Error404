# How many time steps does heat diffusion need?

This reproducible experiment compares Crank–Nicolson with forward Euler using centered differences (FTCS). Both solve $u_t=u_{xx}$ on $[0,1]$ with zero boundary values. The initial condition combines two frequencies so that a solver can get the slow mode right while mishandling the faster one.

![Log scales of maximum absolute error against resolution for two methods](results/convergence.png)

On the finest grid, Crank–Nicolson used **256 steps** and FTCS used **16,384**. The smaller step count has a cost. Each implicit step needs two triangular solves, whereas FTCS only needs a sparse matrix-vector product. Step counts alone do not establish a speed advantage.

## Reproduce

Run in this directory with MATLAB or GNU Octave, then Python 3.10 or newer. The archived measurements use Octave 9.4.

```sh
octave-cli -qfH --eval "test_heat1d; run_study"
python3 verify.py
```

In MATLAB, run `test_heat1d; run_study`. The Python verifier uses the standard library. To regenerate the figure, install `matplotlib==3.10.8` and run `python3 verify.py --plot`.

## Independent checks

The [solver](heat1d.m) implements the finite-difference equations. It reuses the Cholesky factor of the implicit matrix and rejects FTCS inputs with $r=\\Delta t/\\Delta x^2>1/2$.

The [Python verifier](verify.py) checks every stored node against two solutions.

* **Continuous solution.** At $t=0.1$, each initial mode $a_k\\sin(k\\pi x)$ decays by $\\exp(-0.1 k^2\\pi^2)$, with $a_1=1$ and $a_3=1/4$.
* **Discrete solution.** For $N$ spatial intervals, set $z=-4r\\sin^2(k\\pi/(2N))$. One FTCS step multiplies each mode by $1+z$. Crank–Nicolson multiplies it by $(1+z/2)/(1-z/2)$. Raising these factors to the time-step count gives an independent prediction of the grid values.

The second check separates programming errors from discretization error. Across [1,002 nodal values](results/profiles.csv), the largest discrepancy from the discrete prediction was below $4.0\\times10^{-13}$.

## Observed convergence

| Intervals | CN steps | CN max error | FTCS steps | FTCS max error |
| ---: | ---: | ---: | ---: | ---: |
| 16 | 16 | 1.065e−3 | 64 | 1.652e−3 |
| 32 | 32 | 2.661e−4 | 256 | 4.112e−4 |
| 64 | 64 | 6.651e−5 | 1,024 | 1.026e−4 |
| 128 | 128 | 1.663e−5 | 4,096 | 2.566e−5 |
| 256 | 256 | 4.157e−6 | 16,384 | 6.414e−6 |

[Full results](results/convergence.csv) include $\\log_2(E_N/E_{2N})$. Both slopes approach 2 under the chosen refinement schedule. FTCS is first order in time, so its step size decreases quadratically with the mesh width. Crank–Nicolson is second order in time and uses a step size proportional to the mesh width.
