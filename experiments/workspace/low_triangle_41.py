"""A degree-tuple certificate for at least 41 triangles on at most two grids."""

from collections import Counter
from itertools import combinations_with_replacement
from math import comb


def check(condition, message):
    if not condition:
        raise ValueError(message)


def parameters(d):
    edges = sum(d) // 2
    disjoint = comb(edges, 2) - sum(comb(i, 2) for i in d)
    zero = d.count(0)
    excess = sum(i <= 2 for i in d) - 1
    r = zero - 1
    weight = (4 * disjoint - 4 * sum(6 - i for i in d if i > 0)
              + zero**2 + 16 * zero - 6 * max(r, 0))
    theta = 28 * excess - 17 + weight - 22 * r
    return excess, r, theta


def certify():
    near = {}
    total = 0
    for d in combinations_with_replacement(range(7), 7):
        if sum(d) % 2:
            continue
        total += 1
        c, r, theta = parameters(d)
        check(theta >= max(2 * r, -9 * r, -13 * r - 4 * c), "local bound")
        if c == r and theta - 2 * r <= 1:
            near[d] = (r, theta - 2 * r)
    check(total == 868, "degree tuples")
    check(near == {
        (0, 3, 3, 3, 3, 3, 3): (0, 0),
        (0, 0, 3, 3, 3, 3, 4): (1, 1),
        (0, 0, 0, 3, 3, 3, 3): (2, 0),
    }, "boundary tuples")

    possible = []
    for t in range(-99, 22, 3):
        for x in range(-99, t + 1, 3):
            slack = 28 * t + (x // 3)**2 - 594
            if slack >= max(2 * x, -9 * x, -13 * x - 4 * t):
                possible.append((t, x, slack - 2 * x))
    check(possible == [(21, 21, 1)], "global bound")

    # Only the two exceptional profiles can contribute to x.
    cases = []
    for singles in range(2):
        for doubles in range(11):
            if singles + 2 * doubles != 21:
                continue
            counts = Counter()
            for d, (r, _) in near.items():
                copies = (99 - singles - doubles, singles, doubles)[r]
                for i in d:
                    counts[i] += copies
            cases.append((singles, doubles, counts[4]))
            check(counts[4] % 3 != 0, "population survives divisibility")
    check(cases == [(1, 10, 1)], "last population")
    return total, len(near), len(cases)


if __name__ == "__main__":
    print("degree tuples, boundary tuples, impossible populations", certify())
