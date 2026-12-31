"""Independent continuous and discrete solution checks, using only Python's stdlib."""
import csv
from collections import defaultdict
from math import exp, isfinite, log2, pi, sin
from pathlib import Path
import argparse

GRIDS = [16, 32, 64, 128, 256]
MODES = [(1, 1.0), (3, 0.25)]


def analytic(x):
    return sum(a * sin(k*pi*x) * exp(-0.1*(k*pi)**2) for k, a in MODES)


def discrete(x, scheme, n, m):
    # A sine vector is an eigenvector of the discrete second difference.
    def factor(k):
        z = -4 * (0.1*n*n/m) * sin(k*pi/(2*n))**2
        return (1 + z) if scheme == "ftcs" else (1 + z/2)/(1 - z/2)
    return sum(a * sin(k*pi*x) * factor(k)**m for k, a in MODES)


def verify(folder):
    profiles = defaultdict(list)
    with (folder / "profiles.csv").open(encoding="utf-8") as file:
        for row in csv.DictReader(file):
            profiles[row["scheme"], int(row["N"])].append(
                (float(row["x"]), float(row["u"]), int(row["steps"])))
    if set(profiles) != {(s, n) for s in ("cn", "ftcs") for n in GRIDS}:
        raise ValueError("missing or unexpected grid")
    summary = []
    for scheme in ("cn", "ftcs"):
        previous = None
        for n in GRIDS:
            values = profiles[scheme, n]
            steps = n if scheme == "cn" else n*n//4
            if len(values) != n+1 or values[0][1] != 0 or values[-1][1] != 0:
                raise ValueError(f"invalid profile boundaries or size at {scheme} {n}")
            for i, (x, u, m) in enumerate(values):
                if x != i/n or not isfinite(u) or m != steps:
                    raise ValueError(f"invalid sample at {scheme} {n} row {i}")
            delta = max(abs(u - discrete(x, scheme, n, m)) for x, u, m in values)
            if delta > 2e-11:
                raise ValueError(f"discrete mode mismatch at {scheme} {n}: {delta}")
            error = max(abs(u - analytic(x)) for x, u, _ in values)
            order = log2(previous/error) if previous else None
            if order is not None and not 1.90 < order < 2.10:
                raise ValueError(f"unexpected convergence order {order} at {scheme} {n}")
            previous = error
            summary.append((scheme, n, steps, error, order, delta))
    return summary


def plot(rows, out):
    import matplotlib.pyplot as plt
    from matplotlib.ticker import ScalarFormatter
    fig, ax = plt.subplots(figsize=(8.2, 4.6), layout="constrained")
    for scheme, color, marker, name in (("cn", "#1258a7", "o", "Crank–Nicolson"),
                                        ("ftcs", "#b43d16", "s", "Forward Euler")):
        group = [r for r in rows if r[0] == scheme]
        ax.loglog(GRIDS, [r[3] for r in group], marker=marker, lw=2.2,
                  color=color, ms=7, label=f"{name}   ·   {group[-1][2]:,} steps at N = 256")
    ax.set_xticks(GRIDS)
    ax.xaxis.set_major_formatter(ScalarFormatter())
    ax.xaxis.set_minor_locator(plt.NullLocator())
    ax.grid(which="major", color="#dce4eb", lw=0.9)
    ax.set_xlabel("Spatial subintervals")
    ax.set_ylabel("Maximum absolute error at t = 0.1")
    ax.set_title("Doubling the spatial resolution cuts error by about 4×",
                 loc="left", fontsize=14, pad=15, weight="bold")
    ax.legend(frameon=False, loc="lower left")
    ax.spines[["top", "right"]].set_visible(False)
    fig.savefig(out, dpi=170)
    plt.close(fig)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--folder", type=Path, default=Path("results"))
    parser.add_argument("--plot", action="store_true")
    args = parser.parse_args()
    data = verify(args.folder)
    with (args.folder / "convergence.csv").open("w", newline="", encoding="utf-8") as f:
        writer = csv.writer(f, lineterminator="\n")
        writer.writerow(["scheme", "N", "steps", "max_error", "order", "discrete_delta"])
        writer.writerows(data)
    if args.plot:
        plot(data, args.folder / "convergence.png")
    print(f"Verified {len(data)} profiles and {sum(r[1]+1 for r in data)} grid values")
