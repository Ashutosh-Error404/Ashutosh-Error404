"""Check the executable witness, including tie order, against enumeration."""
import argparse
from functools import cache
from itertools import product
from pathlib import Path
import random
import subprocess
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[1]


@cache
def choices(n):
    """List every admissible subset in lexicographic order, without the DP."""
    return [(mask, [i for i, bit in enumerate(mask) if bit == "1"])
            for bits in product("01", repeat=n)
            if "11" not in (mask := "".join(bits))]


def exhaustive(weights):
    # max keeps the first option on a tie. The empty subset always exists.
    score, mask = max(((sum(weights[i] for i in indices), mask)
                       for mask, indices in choices(len(weights))),
                      key=lambda entry: entry[0])
    return f"{score}|{mask}"


def cases():
    for n in range(7):
        yield from product(range(-2, 3), repeat=n)
    rng = random.Random(712)
    for _ in range(469):
        yield tuple(rng.randint(-100, 100) for _ in range(rng.randint(7, 12)))


def check(label, actual, paths, expected):
    if len(actual) != len(paths):
        raise AssertionError(f"{label}: {len(actual)} rows, expected {len(paths)}")
    for ws, got, want in zip(paths, actual, expected, strict=True):
        if got != want:
            raise AssertionError(f"{label}: {ws} returned {got}, expected {want}")
    print(f"{label}: {len(paths):,} scores and selection masks match enumeration")


def octave(data):
    with TemporaryDirectory() as folder:
        tmp = Path(folder)
        (tmp / "input.txt").write_text(data, encoding="ascii")
        matlab = str(ROOT / "matlab").replace("'", "''")
        subprocess.run(["octave-cli", "-qfH", "--eval",
                        f"addpath('{matlab}'); test_path_optimum; "
                        "batch_paths('input.txt','output.txt')"],
                       cwd=tmp, check=True, timeout=120)
        return (tmp / "output.txt").read_text(encoding="ascii").splitlines()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--octave", action="store_true",
                        help="also run the MATLAB files with GNU Octave")
    args = parser.parse_args()
    paths = list(cases())
    data = "".join(" ".join(map(str, ws)) + "\n" for ws in paths)
    expected = [exhaustive(ws) for ws in paths]
    exe = ROOT / ".lake" / "build" / "bin" / "pathopt"
    result = subprocess.run([exe], input=data, text=True, capture_output=True,
                            check=True, timeout=60)
    check("Lean", result.stdout.splitlines(), paths, expected)
    bad = subprocess.run([exe], input="3 ? 4\n", text=True, capture_output=True,
                         timeout=5)
    if bad.returncode != 2 or bad.stdout:
        raise AssertionError("malformed input must fail with status 2")
    if args.octave:
        check("MATLAB via Octave", octave(data), paths, expected)


if __name__ == "__main__":
    main()
