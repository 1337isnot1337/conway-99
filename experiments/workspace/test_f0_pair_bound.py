"""Run standalone. Every listed single-source change must fail a checked invariant."""

from pathlib import Path


MUTATIONS = (
    ("range(low + 1)", "range(low)"),
    ("3 * high - right", "2 * high - right"),
    ("left + right > 18", "left + right > 17"),
    ("left + right > 18", "left + right > 19"),
    ("16 * left", "15 * left"),
    ("9 * right", "10 * right"),
    ("right + crossing", "right - crossing"),
    ("4 * low", "3 * low"),
    ("+ 3 * high)", "+ 2 * high)"),
    ("10 * (4", "11 * (4"),
    ("- energy", "+ energy"),
    ("min(best, numerator)", "max(best, numerator)"),
    ("best == 210", "best == 211"),
    ("120 * best", "100 * best"),
    ("// 100", "// 90"),
    ("4162,", "4163,"),
    ("8321,", "-8321,"),
    ("16648,", "True,"),
    ("66592,", "66593,"),
    ("ROWS = (4162,", "ROWS = ("),
    ("33824)", "33825)"),
    ("27 * (i == j) - 9", "26 * (i == j) - 9"),
    ("- 9 * (j in nbr[i])", "+ 9 * (j in nbr[i])"),
    ("(j in nbr[i]) + 1", "(j in nbr[i]) + 2"),
    ("m[i][i] > 0", "m[i][i] < 0"),
    ("- (i // 6 == j // 6)", "+ (i // 6 == j // 6)"),
    ("- (j in nbr[i])", "+ (j in nbr[i])"),
    ("- len(nbr[i] & nbr[j])", "- len(nbr[i] | nbr[j])"),
    ("q = [2 -", "q = [3 -"),
    ("(i in h) - len", "(i in h) + len"),
    ("min(q) < 0", "min(q) <= 0"),
    ("h[0] // 6 == h[2]", "h[0] // 6 != h[2]"),
    ("if not q[i]", "if q[i]"),
    ("1080 * (sum", "1079 * (sum"),
    ("sum(row) - 9", "sum(row) - 8"),
    ("sum(c) == -540", "sum(c) == 540"),
    ("+ 60\n", "- 60\n"),
    ("i, i, 0) - floor", "i, i, 0) + floor"),
    ("intersection(b)) <= 1", "intersection(b)) < 1"),
    ("bans[j].isdisjoint(a)", "bans[j].isdisjoint(b)"),
    ("diagonal[i] * diagonal[j]", "diagonal[i] * diagonal[i]"),
    ("i, j, 0) - floor", "i, j, 0) + floor"),
    ("bound < off**2", "bound > off**2"),
    ("off - 1080", "off - 1000"),
    ("zeros.append(len(edges))", "zeros.append(len(edges) + 1)"),
    ("not eligible or edge_fails", "eligible or edge_fails"),
    ("len(shared) == 2", "len(shared) == 1"),
    ("gram_quota(nbr, *shared) == 1", "gram_quota(nbr, *shared) == 2"),
    ("covers.append((i, j))", "covers.append((j, i))"),
)


def run(source):
    namespace = {"__name__": "trial"}
    exec(compile(source, "f0_pair_bound.py", "exec"), namespace)
    for i in range(8):
        states = [0] if not i & 2 else [0, 1]
        survives = any(not i & (1 << (2 * edge)) for edge in states)
        if namespace["excluded"](bool(i & 1), bool(i & 2), bool(i & 4)) == survives:
            raise ValueError("selector logic")
    return namespace["solve"]()


def test_mutations():
    source = Path(__file__).with_name("f0_pair_bound.py").read_text(encoding="utf-8")
    report = run(source)
    if (report["eligible_edges"], len(report["edge_zeros"]), len(report["selector_covers"])) != (
            68394, 336, 36):
        raise ValueError("unmodified solver")
    survivors = []
    for original, changed in MUTATIONS:
        if source.count(original) != 1:
            raise ValueError(f"ambiguous mutation site {original!r}")
        try:
            run(source.replace(original, changed))
        except ValueError:
            continue
        survivors.append(original)
    if survivors:
        raise ValueError(f"survived {survivors}")
    print(f"{len(MUTATIONS)} source mutations rejected, unmodified solver passed")


if __name__ == "__main__":
    test_mutations()
