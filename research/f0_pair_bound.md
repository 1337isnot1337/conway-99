# A two-point bound from the omitted cubic component

In the [split eighteen-plus-eighteen case](root_prism_free_f0_components.md), a pair of exterior vertices sees at most six sites of the second component. We can test the projector on the other twelve sites without knowing this component, its fibre alignment or the two exterior signatures on that side.

For the fixed F0 component the resulting inequality forces **336 exterior edges to zero**. These include the 132 spectral pair zeros. Of the 336, **168 lie outside the union of 1,956 literal and spectral zeros** in the [support ledger](../experiments/logs/root-prism-free/f0-spectral-triangle-support-ledger01.json). This is a comparison with that ledger alone.

## The inequality

Use the notation of the [spectral gap calculation](root_prism_free_f0_spectral_gap_pair_minor.md). Keep just the first cubic component $C_0$, the second component $C_2$ and the exterior vertices in $27I-9A+J$. This matrix is positive semidefinite by the spectrum of $A$. Condition on $K=27I-9C_0+J$, which is positive definite since the connected cubic component has simple top eigenvalue three.

Writing $H,H_2$ for the two incidence matrices and $D$ for exterior adjacency, put

$$
S_0=27I-9D+J-(J-9H)^t K^{-1}(J-9H).
$$

For **every** exterior pair $P$ we have

$$
120 S_0[P,P]-252J \succeq 0.
$$

The distinction between $S_0$ and the Schur matrix $S$ conditioned on the full 21-site core matters. The formula uses $S_0$ throughout.

Indeed, $K^{-1}\mathbf1=\mathbf1/18$, the components are anticomplete, and both incidence matrices have column sum three. The Schur complement on the exterior and second component is therefore

$$
\begin{pmatrix}
 S_0 & V^t\\
 V & 9L
\end{pmatrix}\succeq0,
\qquad
V=\tfrac32 J-9H_2,\qquad L=3I-C_2.
$$

Take any real vector $x$ supported on the pair and write $s=\sum x_i$. Choose a set $R$ of six vertices containing both second-component triples, padding arbitrarily if they overlap. Set $r=0$ on $R$. On the other twelve vertices set $r=4$ for those with at most one neighbour in $R$, and $r=3$ for those with at least two. Call the two classes low and high. Since $r^tH_2x=0$, testing on $(x,-sr/30)$ gives

$$
100 x^t S_0 x \ge s^2(10\textstyle\sum r_i-r^tLr).
$$

Let $l,h$ count low and high vertices, and $a,b$ count their respective edges to $R$. At most $3h-b$ edges join the two classes. Summing squared differences along edges gives

$$
 r^t Lr \le 16a+9b+3h-b.
$$

Here $l+h=12$, $a\le l$, $b\ge2h$ and $a+b\le18$. In particular $a\le\min(l,18-2h)$. Hence

$$
10\textstyle\sum r_i-r^tLr
\ge 40l+27h-144-8a
\ge 180+13l-8\min(l,2l-6)\ge210.
$$

The last minimum occurs at $l=6$. This proves the bound for both signs of $s$ and includes $s=0$.

The constant 210 is attainable in this cubic calculation. Use three six-sets $R$, low and high. Join $R$ to high by a 12-cycle, join low to each of the others by a perfect matching and add a perfect matching inside low. All inequalities are equalities. For disjoint triples partitioning $R$ and equal exterior weights, $L(-sr/30)=H_2x-s\mathbf1/6$, so the trial vector even minimises the quadratic form on the omitted block. This example only tests the cubic argument. It makes no claim of extension to a strongly regular graph.

## Exact census

The [verifier](../experiments/workspace/f0_pair_bound.py) uses only the 18 adjacency masks of the fixed component, in the order of the [original domain](../experiments/logs/root-prism-free/f0-exterior-row-domains02.json.gz). It reconstructs the 480 signatures from the Gram and mixed quotas, inverts $K$ over the rationals, and tests every possible nonedge and all 68,394 eligible edges with integer determinants. It checks the ordered signature and edge hashes before reporting zero-based edge IDs. For each of the 36 selector covers it checks that the two signatures share exactly two sites with a common-neighbor quota of one. Selecting both signatures would use that quota twice.

For example, edge 193 joins signatures 0 and 390. Its residual two-by-two determinant is $1432\cdot1360-1432^2=-103104$. Negative determinants forbid the corresponding state. A passing determinant gives only a necessary condition.

Run from the repository root with Python 3.10 or later.

~~~sh
python3 -I -B experiments/workspace/f0_pair_bound.py
python3 -I -B experiments/workspace/f0_pair_bound.py --compare
python3 -I -B experiments/workspace/test_f0_pair_bound.py
~~~

The standalone calculation uses no saved solver result. The optional comparison reads the pinned support ledger and reconstructs the [recorded triangle minors](root_prism_free_f0_recorded_triangle_spectral_gap_results.md). For a triangle the old matrix in the comparison is $120S_0+180J-30\eta^t\eta-540I$, since $S=S_0-(\eta^t\eta-3J)/2$ and the second incidence Gram block is $3I$.

Of 5,364 recorded supports, 3,156 fail the previous determinant test. The pair bound removes a further **1,320** of the 2,208 that passed. It forces **60 of the 84 live target edges** to zero directly. The remaining 888 records cover all 24 remaining targets. This calculation neither changes the native model nor resolves the component.
