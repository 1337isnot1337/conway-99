# At least 41 triangles lie on at most two grids

Proof and certificate by [orda-aska](https://github.com/1337isnot1337/conway-99/pull/7).

Suppose a strongly regular graph with parameters $(99,14,1,2)$ exists. Write $d_T$ for the number of induced nine-point rook grids containing a triangle $T$. Then **at least 41 triangles have $d_T\le2$**.

The change to the [zero-triangle capacity argument](zero-triangle-capacity.md) is to allow two crossing witnesses per partner at *every* positive-degree triangle. We give up the tighter individual capacities at degrees one and two. In exchange, whenever the partner lies on no grid, we can charge both unused witnesses. The resulting count needs only seven integers between zero and six with even sum at each vertex.

## Crossing counts

Each edge lies in a unique triangle, so the triangles through each point $p$ partition its fourteen neighbours into seven pairs. Make a graph on these seven axes, joining two when they span a grid. Every grid through $p$ contributes one edge. A nonadjacent pair in a grid generates that grid by adjoining common neighbours, since all its common neighbours are already inside. Thus any two axes span at most one grid. The seven degrees are the corresponding $d_T$. Write $m_p$ for the number of unordered disjoint edge pairs in this graph. They count pairs of grids meeting only at $p$.

For a fixed triangle $T$, a vertex outside has at most one neighbour in $T$. The three sets of twelve neighbours, one set per point of $T$, induce perfect matchings within each set and between any two sets. The latter follows by counting the two common neighbours of a point in one set and the centre of another. Write $12-s_T$ for the number of disjoint triangles with three edges to $T$. The number with two edges to $T$ is $3s_T$, since each three-edge partner uses three of the 36 between-set matching edges and each two-edge partner uses one.

Use the [crossing witnesses](triangle-witness-bound.md) for a two-edge pair. To recall the count, every exterior point has one neighbour in a grid, by the common-neighbour parameters and the 90 edges leaving it. For two grids meeting only at $p$, the opposite four-cycles match perfectly. A vertex there already has its two common neighbours with $p$ in its own grid. At least two edges of one four-cycle map to edges of the other. Each gives a square whose two internal sides lie in triangles joined by two edges, with nonadjacent tips adjacent to $p$. For a fixed pair of side triangles, the tips have at most two common neighbours, and the centre and one endpoint on each side determine both grids. Counting at both triangle ends, the witness totals $W_T$ therefore satisfy

$$
4\sum_p m_p \le \sum_T W_T .
$$

Let $\mathcal Z$ be the triangles on no grid, $N=|\mathcal Z|$, and $z_p$ their number through $p$. For positive-degree $T$ let $h_i(T)$ count its $i$-edge partners in $\mathcal Z$. Each grid on $T$ provides two distinct parallel three-edge partners. No witness can use a zero-degree partner. Consequently

$$
h_3(T)\le 12-s_T-2d_T,\qquad W_T\le 2(3s_T-h_2(T)).
$$

The unused part of the allowance $6(12-2d_T)$ is at least $2(3h_3(T)+h_2(T))$. Let $m_i$ count unordered disjoint pairs in $\mathcal Z$ linked by $i$ edges. Summing the unused allowances, and counting partners from the zero-degree end, gives

$$
 2(36N-6m_3-2m_2)
 \le \sum_p \left(4\sum_{T\ni p,\ d_T>0}(6-d_T)-4m_p\right).
 \tag{1}
$$

Indeed each zero-degree triangle contributes $3(12-s_T)+3s_T=36$ before subtracting pairs internal to $\mathcal Z$. The factor four on the right counts each triangle at three points.

## Partners of triangles on no grid

Put $a=\sum_p (z_p-1)_+$ and $D=m_1+2m_2+3m_3$. The [partner count](zero-triangle-capacity.md) gives

$$
6m_3-18N\le m_1+6a.
$$

For clarity, if $T\in\mathcal Z$ has $u$ three-edge partners in $\mathcal Z$, these use $u$ distinct sites in each of its three sets of twelve. The matching in each set has at least $u-6$ edges among them. Each such edge joins two partners with exactly one cross-edge. They can only meet by aligned edges, since their between-set matches lie inside the partners. Two aligned edges would give a [rook graph missing one edge](../../STATE.md), which is impossible, and three would give a grid on $T$. A repeated charge of the same pair must occur at the unique common neighbour of the cross-edge endpoints. At that point each zero-degree triangle beyond the first charges at most six edges. This proves the inequality.

It follows that $4(m_1+m_2)\ge2D-18N-6a$. Write $B_p=4m_p-4\sum_{T\ni p,\ d_T>0}(6-d_T)$. From (1),

$$
 \sum_p B_p\le -72N+4D-4(m_1+m_2)\le2D-54N+6a.
$$

With $A$ the adjacency matrix, $2D=z^tAz-6N-4\sum_p z_p(z_p-1)$. These subtractions remove self-pairs and ordered pairs of triangles sharing a point. The largest nonconstant eigenvalue is three, so $z^tAz\le 3\sum z_p^2+(\sum z_p)^2/9$. Substituting $\sum z_p=3N$ gives

$$
\sum_p w_p\le(\sum_p z_p)^2/9,\qquad
w_p=B_p+z_p^2+16z_p-6(z_p-1)_+ .
$$

## The degree certificate

At a point let $\ell$ count axes with $d\le2$, $c=\ell-1$, $r=z-1$, and $\theta=28c-17+w-22r$. For the seven degrees put $e=\sum d/2$, so $m_p=\binom e2-\sum\binom d2$. The [integer certificate](../../experiments/workspace/low_triangle_41.py) checks all 868 nondecreasing seven-tuples in $0,\ldots,6$ with even sum. Each satisfies

$$
\theta\ge\max(2r,-9r,-13r-4c).
$$

Suppose there are at most 40 low triangles. Then $t=\sum c\le21$ and $x=\sum r\le t$ are multiples of three in $[-99,21]$. Expanding the preceding quadratic bound,

$$
594\le 28t+x^2/9-\sum\theta
\le 28t+x^2/9-\max(2x,-9x,-13x-4t).
$$

Only $x=t=21$ survives. In particular $c=r$ at every point since $c\ge r$, and $\sum(\theta-2r)\le1$. The same tuple check gives precisely three possibilities.

| Degrees | $r$ | $\theta-2r$ |
|---|---:|---:|
| $0,3,3,3,3,3,3$ | 0 | 0 |
| $0,0,3,3,3,3,4$ | 1 | 1 |
| $0,0,0,3,3,3,3$ | 2 | 0 |

The odd sum 21 forces the middle type exactly once. This gives one incidence with a degree-four triangle, whereas incidences of each degree occur in multiples of three. This contradiction proves the bound.

Run the finite check and its independent expansion from the repository root.

~~~sh
python3 -I -B experiments/workspace/low_triangle_41.py
python3 -I -B experiments/workspace/test_low_triangle_41.py
~~~
