"""Verify the certificate, its local algebra and failure under source changes."""

from itertools import combinations_with_replacement
from pathlib import Path

CHANGES = (
    ("sum(d) // 2", "sum(d) // 3"),
    ("comb(edges, 2)", "comb(edges, 3)"),
    ("comb(i, 2)", "comb(i, 3)"),
    ("d.count(0)", "d.count(1)"),
    ("i <= 2", "i < 2"),
    ("for i in d) - 1", "for i in d) + 1"),
    ("r = zero - 1", "r = zero + 1"),
    ("4 * disjoint", "2 * disjoint"),
    ("- 4 * sum", "- 2 * sum"),
    ("6 - i", "5 - i"),
    ("if i > 0", "if i > 1"),
    ("zero**2", "zero**3"),
    ("16 * zero", "15 * zero"),
    ("6 * max", "7 * max"),
    ("max(r, 0)", "min(r, 0)"),
    ("28 * excess", "29 * excess"),
    ("- 17 + weight", "- 18 + weight"),
    ("- 22 * r", "- 21 * r"),
    ("range(7), 7", "range(6), 7"),
    ("range(7), 7", "range(7), 6"),
    ("if sum(d) % 2:", "if not sum(d) % 2:"),
    ("theta >= max", "theta > max"),
    ("c == r", "c >= r"),
    ("theta - 2 * r <= 1", "theta - 2 * r < 1"),
    ("(r, theta - 2 * r)", "(r, theta - 3 * r)"),
    ("range(-99, 22, 3)", "range(-99, 21, 3)"),
    ("t + 1, 3", "t, 3"),
    ("28 * t", "27 * t"),
    ("x // 3", "x // 4"),
    ("- 594", "- 593"),
    ("max(2 * x", "max(3 * x"),
    ("-9 * x", "9 * x"),
    ("-13 * x", "-10 * x"),
    ("slack - 2 * x", "slack - 3 * x"),
    ("range(2)", "range(1)"),
    ("range(11)", "range(10)"),
    ("+ 2 * doubles", "+ 3 * doubles"),
    ("!= 21", "== 21"),
    ("counts[i] += copies", "counts[i] -= copies"),
    ("counts[4] % 3 != 0", "counts[4] % 3 == 0"),
)


def run(source):
    namespace = {"__name__": "test"}
    exec(compile(source, "low_triangle_41.py", "exec"), namespace)
    namespace["certify"]()
    for d in combinations_with_replacement(range(7), 7):
        if sum(d) % 2:
            continue
        # Expand the square and collect the degree-linear terms separately.
        z, e = d.count(0), sum(d) // 2
        c = z + d.count(1) + d.count(2) - 1
        m4 = 2*e*(e+1) - 2*sum(i*i for i in d)
        w = m4 + 8*e - 168 + 40*z + z*z - 6*(z-1 if z else 0)
        if namespace["parameters"](d) != (c, z-1, w + 28*c + 5 - 22*z):
            raise ValueError("expanded weight")


def test_changes():
    source = Path(__file__).with_name("low_triangle_41.py").read_text(encoding="utf-8")
    run(source)
    survived = []
    for before, after in CHANGES:
        if source.count(before) != 1:
            raise ValueError(f"ambiguous source change {before!r}")
        try:
            run(source.replace(before, after))
        except ValueError:
            continue
        survived.append(before)
    if survived:
        raise ValueError(f"survived {survived}")
    print(f"{len(CHANGES)} source changes rejected, unmodified certificate passed")


if __name__ == "__main__":
    test_changes()
