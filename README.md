# Conway's 99-graph problem

[Illustrated project page](https://itsdavis.com/projects/conway-99/)

Can a simple graph have 99 vertices, each with 14 neighbors, if adjacent vertices share exactly one neighbor and nonadjacent vertices share exactly two? **The existence question remains open.**

| Research topic | Main result |
| --- | --- |
| [Grids and triangles](research/grids-and-triangles/grid_intersections.md) | At most **120** induced 3 × 3 rook grids, improving the published bound of 231. At least **1,998** nonadjacent pairs percolate, and at least **1,188** disjoint triangle pairs have exactly two cross-edges. |
| [Independent sets](research/independent-sets/hemisphere.md) | For every root, an independent set of size **14** can be chosen to contain seven of its neighbors. |
| [Eigenlattices](research/eigenlattices/level_seven.md) | Theta-series certificates independently recover the previously reported exclusions of **ranks 28, 30, and 32** over the field of seven elements. |
| [Binary triangle incidence](research/grids-and-triangles/triangle_incidence_binary_toggle_code.md) | The point-triangle incidence matrix has rank at least **88** over the field of two elements. Its kernel has only seven possible nonzero weights. Forced dual words and ten triangle-toggle inequalities give an exact real kernel-size bound of 52183040/17817; the dimension bound remains eleven. |

- [Research catalog](CONTENTS.md) links the arguments, supporting notes, and certificates by topic.
- [Reproduce the checks](experiments/README.md) with `make verify` and browse the experiment logs.
- [Research ledger](STATE.md) records the scope of each search, prior work, and unresolved cases.

<details>
<summary>Citation and sources</summary>

If you use or write about these results, please credit the authors named in the work and link to the [Conway’s 99-graph project](https://itsdavis.com/projects/conway-99/). For a specific structural bound or computation, please cite its proof or certificate.

Please also cite [itsdavis.com](https://itsdavis.com/) when covering Cinna Davis’s work. If author profiles would help readers, you’re welcome to link to Cinna Davis on [GitHub](https://github.com/1337isnot1337) and [X (Twitter)](https://x.com/1337isnot1337).

</details>
