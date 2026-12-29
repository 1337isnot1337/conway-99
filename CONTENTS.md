# Research catalog

Every structural result below concerns a hypothetical strongly regular graph with parameters $(99,14,1,2)$. The ledger gives the assumptions and stopping points of the construction and solver runs. [Research ledger](STATE.md)

## Grids and triangles

- [Grid bounds, percolation, and triangle pairs](research/grids-and-triangles/grid_intersections.md) proves the bounds of 120 grids in total and 15 through any vertex, at least 1,998 percolating nonedges, and at least 1,188 disjoint triangle pairs joined by exactly two edges. The finite enumerations and the 21-grid exclusion are included in `make verify`. [Run logs](experiments/logs/grids-and-triangles/)
- [Counting witnesses by triangle degree](research/grids-and-triangles/triangle-witness-bound.md) raises the lower bound on disjoint triangle pairs with two cross-edges to 1,203.
- [Fifteen grids through a point](research/grids-and-triangles/fifteen-grid-root.md) reduces the missing-axis graph to one type and classifies its eight-point pieces.
- [Full triangles are disjoint](research/grids-and-triangles/two-full-axes.md) exhausts the matching interfaces at two intersecting full triangles. The resulting [global bounds](research/grids-and-triangles/disjoint-full-bounds.md) give at most 114 grids, at most 14 through a point, and at least 2,106 percolating nonedges.
- [Fourteen-grid root exclusion](research/grids-and-triangles/fourteen-grid-root.md) lowers the pointwise bound to thirteen grids and gives at least 32 percolating partners for every point.
- [Parallel triangle deficits](research/grids-and-triangles/parallel-triangle-deficits.md) gives a triangle inequality with factor two for each parallel class. If two parallel lines have twelve three-edge partners, the graph partitions into 33 triangles and the third line has 35 possible marked neighborhoods.
- [Branching among parallel full triangles](research/grids-and-triangles/branching-full-triangles.md) excludes a configuration of five grids. It gives the global bounds of 113 grids, 2,124 percolating nonedges, and 1,206 two-edge triangle pairs.
- [Full-triangle components](research/grids-and-triangles/full-triangle-components.md) gives at most 24 full triangles and 112 grids, at least 2,142 percolating nonedges, and seven triangles on at most two grids. Its component census uses an integer obstruction on 45 vertices.
- [The nine-triangle rook cover](research/grids-and-triangles/nine-triangle-cover.md) excludes the 27-point configuration in which full matchings join the triangles on a three-by-three rook graph.
- [The eight-triangle rook cover](https://github.com/1337isnot1337/conway-99/blob/94e7df00b83b73f7bd37c85c281814803176767b/research/grids-and-triangles/eight-triangle-cover.md) forces each component of full triangles to be a pencil.
- [Double witnesses](https://github.com/1337isnot1337/conway-99/blob/94e7df00b83b73f7bd37c85c281814803176767b/research/grids-and-triangles/double-partner-witness.md) tighten the capacity at triangles on two grids and give at most twenty full triangles.
- [Eight grids cannot all preserve opposite corners](research/grids-and-triangles/aligned-grid-subfamilies.md) proves an unrestricted matching obstruction and the bound of seven grids at a one-fixed-point involution.
- [A central grid and its ten disjoint pairs](research/grids-and-triangles/central-grid-neighborhood.md) exclude the $K_{2,4}$ thirteen-grid case and leave one possible support.
- [At most twelve grids through a vertex](research/grids-and-triangles/twelve-grid-bound.md) excludes both two-missing-pair configurations opposite a grid and finishes the unrestricted thirteen-grid exclusion.
- [At most eleven grids through a vertex](research/grids-and-triangles/eleven-grid-bound.md) excludes all four three-missing-pair shapes and the remaining twelve-grid supports.
- [At least five missing pairs opposite every rooted grid](research/grids-and-triangles/four-missing-cones.md) excludes all six four-edge shapes, including all 19 alternating profiles of the four-cycle.
- [At most ten grids through a vertex](research/grids-and-triangles/ten-grid-bound.md) rules out the last eleven-grid case by two equal eigenvectors and three square profiles.
- [A triangle on exactly four grids](research/grids-and-triangles/four-grid-triangle.md) leaves fourteen residual cores, each of which fixes the incidences of all sixty exterior vertices with twelve neighbors.
- [Grids at different points of a full triangle](research/grids-and-triangles/full-triangle-cross-grids.md) are disjoint when formed from its prism axes. Three ten-grid roots would force at least two index pairs common to all three.
- [Common prism pairs](https://github.com/1337isnot1337/conway-99/blob/94e7df00b83b73f7bd37c85c281814803176767b/research/grids-and-triangles/full-triangle-common-pair.md) exclude a pair of prisms that spans a grid at all three points of a full triangle.
- [At most 104 grids](research/grids-and-triangles/104-grid-bound.md) combines the common prism-pair exclusion with the three-root table and integer witness count. Every vertex lies on a triangle of grid degree at most two.
- [At least 36 triangles on at most two grids](research/grids-and-triangles/low-triangle-cover.md) excludes the possible 33-triangle partition and forces a nine-point grid at equality.
- [At least 39 triangles on at most two grids](research/grids-and-triangles/zero-triangle-capacity.md) follows by counting the witnesses lost to partners on no grid.
- [At least 41 triangles on at most two grids](https://github.com/1337isnot1337/conway-99/blob/29c4031aee1811364e26f141431f8535b087c7a6/research/grids-and-triangles/low-triangle-41.md) follows from orda-aska’s degree count and divisibility argument.
- [Nine-vertex grid partitions](research/grids-and-triangles/affine_grids.md) studies a construction using eleven disjoint grids and an obstruction to a particular affine matching assignment.
- [A grid with its center missing](research/grids-and-triangles/incomplete_grid.md) derives an exterior-incidence reduction for an eight-vertex core.
- [Corner fibers of every induced square](research/grids-and-triangles/incomplete-corner-fibers.md) excludes transitivity on each ten-point fiber and gives a square determinant test when both opposite-tip edges are present.
- [Diagonally opposite grid corners](research/grids-and-triangles/grid-diagonal-halves.md) classifies 3,978 connected marked cubic graphs and excludes 41 of them in a complete grid by counting intersections with seven ten-point fibers.
- [Complete triangle stars](research/grids-and-triangles/triangle_star.md) derives a 48-vertex shell from an independent exterior signature.

- [The 60-vertex triangle exterior](research/grids-and-triangles/triangle-exterior.md) determines its spectrum from the cubic shell and rules out every transitive automorphism group of the exterior.

## Independent sets

- [Extending independent triples](research/independent-sets/triples/README.md) proves in Lean that every independent triple lies in an independent set of size 15.
- [Fourteen independent vertices through a neighborhood transversal](research/independent-sets/hemisphere.md) gives a 14-vertex independent set with seven neighbors of any chosen root. It extends to a maximal independent set of size 14 through 20. [Independent-set experiments](experiments/logs/independent-sets/)

## Eigenlattices

- [Theta-series rank restrictions](research/eigenlattices/level_seven.md) derives contradictions at three ranks over $\mathbb F_7$. The exact coefficient certificates are part of `make verify`. [Rank 28](experiments/workspace/level-seven-certificate-28.json) · [Rank 30](experiments/workspace/level-seven-certificate-30.json) · [Rank 32](experiments/workspace/level-seven-certificate-32.json) · [Run logs](experiments/logs/eigenlattices/)
- [ahrazzle’s standalone verifier and Lean proof](https://github.com/1337isnot1337/conway-99/pull/6) check the level-seven arithmetic. The [Lean rank exclusions](https://github.com/1337isnot1337/conway-99/blob/a85f9b8a864347487d30a29f00897fc5520cda18/lean/Conway99LevelSeven.lean) assume the Fricke relation and the stated shell bounds. The [standalone verifier](https://github.com/1337isnot1337/conway-99/blob/a85f9b8a864347487d30a29f00897fc5520cda18/experiments/workspace/level_seven_standalone_verify.py) also checks the three archived JSON certificates.
- [Square principal minors](research/eigenlattices/square_certificate.md) gives the determinant test on every 44-vertex set and explains its relation to prior work on the mod-7 rank.
- [Shortest vectors and maximum independent sets](research/eigenlattices/shortest_vectors.md) identifies norm-14 integral vectors in the $-4$ eigenspace with pairs of maximum independent sets meeting in 15 vertices.
- [Cube classes](research/eigenlattices/cube_shells.md) bounds the populations of the two shortest integral shells.
- [Nine translated lattices](research/eigenlattices/nine_cosets.md) gives shell identities and a maximal-lattice relaxation.
- [The positive eigenspace](research/eigenlattices/positive_lattice.md) gives a companion construction in the $3$ eigenspace.

## Involutions

- [The one-shared-axis exclusion](research/involutions/one-shared-axis.md) proves that some paired far orbits have disjoint or identical labels. Fifteen integer norm budgets exclude the last six-axis component.
- [Six-axis eigenvector frames](research/involutions/six-axis-frame.md) exclude any connected component on six or more axes among the squares sharing one axis, for arbitrary remaining squares.
- [Disconnected endpoint graph](research/involutions/connected-endpoint-squares.md) allows repeated endpoint pairs and forces component sizes six and one when all 21 squares have one shared axis.
- [Distinct endpoint pairs](research/involutions/distinct-endpoint-squares.md) rules out every assignment of centers when all 21 squares have one shared axis and their endpoint pairs are distinct. The proof uses two exact norm counts.
- [The Fano-plane square pairing](research/involutions/fano-square-pairing.md) excludes all 104 interface classes at a one-fixed-point involution, allowing the interfaces to break all Fano-plane symmetries.

## Other computations

- [A doubled Hoffman–Singleton graph](research/doubled-hoffman-singleton.md) gives a 14-regular 99-vertex graph satisfying 4,313 of the 4,950 scalar constraints. Its 49 twin pairs account for all positive residuals.

- [Moments and subgraph counts](experiments/logs/moments-and-counts/) includes integer count witnesses, modular consistency checks, and semidefinite relaxations.
- [Construction searches](experiments/logs/construction-searches/) includes rooted searches, quotient cases, and checks of sampled partial graphs.
- [Experiment guide](experiments/README.md) gives the workspace layout, replay commands, and limits of the archived runs.
