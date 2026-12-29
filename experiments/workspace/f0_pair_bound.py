"""Exact pair cuts for the split F0 component. Run with Python 3.10+."""

from fractions import Fraction
from hashlib import sha256
from itertools import combinations
from json import dumps, loads
from pathlib import Path
import sys

# Component adjacency masks, in the order of f0-exterior-row-domains02.
ROWS = (4162, 8321, 16648, 33284, 66592, 133136, 8449, 5122, 32836,
        18440, 131216, 66080, 16513, 65602, 4612, 131336, 10256, 33824)
SITES = range(18)


def check(condition, message):
    if not condition:
        raise ValueError(message)


def digest(values):
    return sha256(dumps(values, separators=(",", ":")).encode()).hexdigest()


def trial():
    """Enumerate all necessary (low count, low contacts, high contacts) cases."""
    best = None
    for low in range(13):
        high = 12 - low
        for left in range(low + 1):
            for right in range(2 * high, 3 * high + 1):
                if left + right > 18:
                    continue
                # The high group can supply at most this many crossing edges.
                crossing = 3 * high - right
                energy = 16 * left + 9 * right + crossing
                numerator = 10 * (4 * low + 3 * high) - energy
                best = numerator if best is None else min(best, numerator)
    check(best == 210, "trial bound")
    return 120 * best // 100


def core(rows):
    check(len(rows) == 18, "component size")
    check(all(type(v) is int and 0 <= v < 2**18 for v in rows), "row masks")
    nbr = [frozenset(i for i in SITES if row >> i & 1) for row in rows]
    for i in SITES:
        check(i not in nbr[i] and len(nbr[i]) == 3, "simple cubic")
        check(all(i in nbr[j] for j in nbr[i]), "symmetry")
        check({j // 6 for j in nbr[i]} == {0, 1, 2}, "fiber partition")
    return nbr


def inverse(nbr):
    """Gauss-Jordan on the first component. Leading pivots certify positivity."""
    m = [[Fraction(27 * (i == j) - 9 * (j in nbr[i]) + 1) for j in SITES]
         + [Fraction(i == j) for j in SITES] for i in SITES]
    for i in SITES:
        check(m[i][i] > 0, "positive pivot")
        m[i] = [x / m[i][i] for x in m[i]]
        for j in SITES:
            if j != i:
                m[j] = [x - m[j][i] * y for x, y in zip(m[j], m[i])]
    return [row[18:] for row in m]


def gram_quota(nbr, i, j):
    return 2 - (i // 6 == j // 6) - (j in nbr[i]) - len(nbr[i] & nbr[j])


def domain(nbr):
    sites, bans = [], []
    for h in combinations(SITES, 3):
        if not all(gram_quota(nbr, i, j) > 0 for i, j in combinations(h, 2)):
            continue
        q = [2 - (i in h) - len(nbr[i].intersection(h)) for i in SITES]
        if min(q) < 0 or h[0] // 6 == h[2] // 6:
            continue
        sites.append(h)
        bans.append(frozenset(i for i in SITES if not q[i]))
    check(digest(sites) == "c10de8bc9484041dcc4a2bae86a80d00a52bed7199f5cfbf6de2f9563192a8f1",
          "signature order")
    return sites, bans


def schur_columns(inv, sites):
    # 1080 K^-1 (1 - 9 h). Integrality is checked before conversion.
    columns = []
    for h in sites:
        col = [1080 * (sum(row) - 9 * sum(row[i] for i in h)) for row in inv]
        check(all(x.denominator == 1 for x in col), "scaled column")
        columns.append(tuple(map(int, col)))
    return columns


def compare(edges, zeros, sites, entry, path):
    """Use the recorded support tables only to compare the two cuts."""
    with path.open("rb") as stream:
        raw = stream.read(429106)
    check(sha256(raw).hexdigest() ==
          "0103baa3822afaae8992e2be6517e6a173615a937a721e3e5a83c724cdc89e86",
          "support ledger")
    ledger = loads(raw)
    old = set(ledger["final_zero_edge_ids"])
    spectral = {item["edge_id"] for item in ledger["initial_zero_authorities"]
                if any(o["kind"] == "spectral_zero" for o in item["origins"])}
    cuts = set(zeros)
    check(len(old) == 1956 and len(spectral) == 132 and spectral <= cuts, "old zeros")
    check(len(cuts - old) == 168, "additional zeros")

    def gap(i, j):
        # Add the central correction and recover 180 L on a triangle.
        a = [t // 6 for t in sites[i]]
        b = [t // 6 for t in sites[j]]
        dot = sum(b.count(t) for t in a)
        return entry(i, j, i != j) + 180 - 30 * dot - 540 * (i == j)

    alive, live = set(), set()
    total = negative = added = 0
    for group, table in zip(ledger["uneliminated_targets"], ledger["support_tables"], strict=True):
        target = group["edge_id"]
        check(target == table["edge_id"], "target order")
        live.add(target)
        i, j = edges[target]
        for index in group["surviving_support_indices"]:
            k, left, right, cover = table["supports"][index]
            check(cover == -1 and edges[left] == tuple(sorted((i, k))) and
                  edges[right] == tuple(sorted((j, k))), "side edges")
            total += 1
            a, b, c = gap(i, i), gap(j, j), gap(k, k)
            p, q, r = gap(i, j), gap(i, k), gap(j, k)
            check(min(a, b, c, a*b-p*p, a*c-q*q, b*c-r*r) > 0, "proper minor")
            det = a*b*c + 2*p*q*r - a*r*r - b*q*q - c*p*p
            check(det != 0, "singular triangle")
            if det < 0:
                negative += 1
            elif cuts.intersection((target, left, right)):
                added += 1
            else:
                alive.add(target)
    check((total, negative, added) == (5364, 3156, 1320), "triangle counts")
    check(len(live) == 84 and len(alive) == 24 and alive == live - cuts, "remaining targets")
    return {"outside_prior_union": sorted(cuts - old), "removed_targets": sorted(live & cuts),
            "remaining_records": total - negative - added, "remaining_targets": sorted(alive)}


def excluded(nonedge_fails, eligible, edge_fails):
    return nonedge_fails and (not eligible or edge_fails)


def solve(ledger=None):
    floor = trial()
    nbr = core(ROWS)
    sites, bans = domain(nbr)
    columns = schur_columns(inverse(nbr), sites)
    check(all(sum(c) == -540 for c in columns), "column sums")

    def entry(i, j, edge):
        # 120 S0. The constant 60 is minus the scaled column sum divided by nine.
        return (120 * (27 * (i == j) + 1 - 9 * edge) + 60
                + sum(columns[j][t] for t in sites[i]))

    diagonal = [entry(i, i, 0) - floor for i in range(len(sites))]
    check(min(diagonal) >= 0, "negative one-site residual")
    edges, zeros, covers = [], [], []
    for i, j in combinations(range(len(sites)), 2):
        a, b = sites[i], sites[j]
        eligible = (len(set(a).intersection(b)) <= 1 and
                    bans[i].isdisjoint(b) and bans[j].isdisjoint(a))
        bound = diagonal[i] * diagonal[j]
        off = entry(i, j, 0) - floor
        nonedge_fails = bound < off**2
        edge_fails = bound < (off - 1080)**2
        if eligible:
            if edge_fails:
                zeros.append(len(edges))
            edges.append((i, j))
        if excluded(nonedge_fails, eligible, edge_fails):
            shared = sorted(set(a).intersection(b))
            check(len(shared) == 2, "selector overlap")
            check(gram_quota(nbr, *shared) == 1, "selector unit Gram quota")
            covers.append((i, j))
    check(digest(edges) == "411052a41a473bb7199fe277516fb60c54018dec120309622a499229579791bb",
          "eligible edge order")
    check(digest(zeros) == "a4823a5779722ca31608ddb1e226fd6b54d4d638663bb8d43f069bcd5faf2253",
          "edge exclusions")
    check(digest(covers) == "63222b453b54f8c789c9a4237fae719c19c9728df1ef9222cf94b107c7ad0663",
          "selector covers")
    result = {"eligible_edges": len(edges), "edge_zeros": zeros, "selector_covers": covers}
    if ledger is not None:
        result["comparison"] = compare(edges, zeros, sites, entry, ledger)
    return result


if __name__ == "__main__":
    if sys.argv[1:] == ["--compare"]:
        logs = Path(__file__).resolve().parents[1] / "logs" / "root-prism-free"
        report = solve(logs / "f0-spectral-triangle-support-ledger01.json")
    elif not sys.argv[1:]:
        report = solve()
    else:
        raise SystemExit("Expected no arguments or --compare")
    print(dumps(report, sort_keys=True))
