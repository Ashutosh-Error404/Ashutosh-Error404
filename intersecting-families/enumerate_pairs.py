"""Exhaust every ordered pair of families on a ground set of size at most three."""
from itertools import product


def family(bits, size):
    return frozenset(x for x in range(size) if bits >> x & 1)


def check(n):
    # Points and families are represented by bit masks of different widths.
    size = 2**n
    subsets = range(size)
    families = [family(k, size) for k in range(2**size)]
    blocker = {a: frozenset(y for y in subsets if all(x & y for x in a))
               for a in families}
    upward = {a: frozenset(y for y in subsets if any(x | y == y for x in a))
              for a in families}
    compatible = sharp = 0
    for a, b in product(families, repeat=2):
        if not all(x & y for x in a for y in b):
            continue
        compatible += 1
        slack = size - len(a) - len(b)
        maximal = blocker[a] == b and blocker[b] == a
        if slack != len(upward[a] - a) + len(blocker[a] - b):
            raise AssertionError(("deficit", a, b))
        if blocker[blocker[a]] != upward[a] or maximal != (slack == 0):
            raise AssertionError(("maximality", a, b))
        sharp += slack == 0
    return len(families)**2, compatible, sharp


if __name__ == "__main__":
    print("n  pairs  compatible  sharp")
    for n in range(4):
        print(n, *check(n))
