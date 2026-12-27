# Computations and replay

## Main checks

Use Python, GNU Make, a C++20 compiler and the Boost.Multiprecision headers. Run the commands from the repository root with Python assertions enabled. The archived checks were replayed with Python 3.14 and GCC 16.

```sh
python -m venv .venv
.venv/bin/python -m pip install -r experiments/requirements-verify.txt
make verify
```

`make verify` uses the repository's `.venv` when present. Set `PYTHON` to the absolute path of a different interpreter or set `CXX` to select the compiler.

| Check | Scope |
| --- | --- |
| [`grid_intersections.py`](workspace/grid_intersections.py) | Enumerates all 2,097,152 labeled seven-vertex graphs for the grid-count inequalities and equality case. |
| [`grid_support.cpp`](workspace/grid_support.cpp) | Computes disjoint-pair minima and the weighted minimum of 97 for the triangle-pair bound. [Log](logs/grids-and-triangles/grid-support.log) |
| [`grid_agreements.py`](workspace/grid_agreements.py) and [`grid_leaf.py`](workspace/grid_leaf.py) | Check the four-point maps and eight-point possibilities for a fifteen-grid root. |
| [Four-point cell profiles](workspace/root_cell_profiles.py) | Checks all 41 populations of the seven-edge theta graph on the axes. |
| [Full-triangle component census](workspace/full_triangle_components.py) | Enumerates connected components, forces additional triangles and checks the integer bounds on their total contributions. |
| [Two-full-axis checks](../research/grids-and-triangles/two-full-axes.md) | Test sign transports and the rank of the 59-vertex core. The C++ template verifier uses Boost.Multiprecision headers. |
| [`root_cover_audit.py`](workspace/root_cover_audit.py) | Replays the parity and transport cases used to exclude a root contained in 21 grids. [Log](logs/grids-and-triangles/root-cover-audit.log) |
| [`level_seven_check.py`](workspace/level_seven_check.py) | Replays the rational rank certificates and checks the theta transform on five explicit lattice controls. [Log](logs/eigenlattices/level-seven-check.log) |

The full proof that two triangles on six grids cannot intersect is an additional computation. Run `make verify-full-axes` for the complete interface enumeration. Its [reference output](logs/grids-and-triangles/two-full-exhaustion.log) lists every even support size.

The [nine-triangle cover exclusion](../research/grids-and-triangles/nine-triangle-cover.md) and the [eight-triangle cover exclusion](https://github.com/1337isnot1337/conway-99/blob/94e7df00b83b73f7bd37c85c281814803176767b/research/grids-and-triangles/eight-triangle-cover.md) have separate SAT replays. Install `python-sat` in the verification environment and place CaDiCaL and DRAT-trim on the executable path or set `CADICAL` and `DRAT_TRIM`. Run `make verify-nine-triangle-cover` for the 86 cases and `make verify-eight-triangle-cover` for the 268 cases. Each run generates and checks DRAT proofs in temporary directories. The default target enumerates the attachments only. The complete replay used CaDiCaL 3.1.0 at `6b3d70b` and DRAT-trim at `2e3b2dc`.

The 41-triangle certificate uses only the Python standard library. Run `make verify-low-triangle-41` to check the 868 degree tuples, the last population and the independent expansion. It also runs as part of `make verify`.

The ten-grid proof uses `python-flint` in addition to the default dependencies. After `make verify` and `make verify-full-axes`, replay the successive root exclusions in order.

```sh
make verify-aligned-grid-subfamilies verify-central-grid-neighborhood
make verify-twelve-grid-bound verify-eleven-grid-bound
make verify-ten-grid-bound
```

The last target includes the four-missing-pair cases. For the total bound of 104, also run both SAT replays above and `make verify-double-partner` for the 919,143 six-grid cores. Install `ortools` and run `make verify-104-grid-bound` for the common-pair exclusion, three-root tables and final inequality. This target takes the preceding bounds as inputs.

[ahrazzle’s level-seven contribution](https://github.com/1337isnot1337/conway-99/pull/6) provides two additional checks. Run `make verify-level-seven-standalone` for the [exact Python checks](https://github.com/1337isnot1337/conway-99/blob/a85f9b8a864347487d30a29f00897fc5520cda18/experiments/workspace/level_seven_standalone_verify.py), including the three JSON certificates. Run `make verify-level-seven-lean` for the [kernel proof](https://github.com/1337isnot1337/conway-99/blob/a85f9b8a864347487d30a29f00897fc5520cda18/lean/Conway99LevelSeven.lean) of the arithmetic implications under the stated Fricke and shell hypotheses. This target requires Lean 4. Set `LEAN` to the executable path if needed.

## Explore the archive

Run the individual research scripts from [`experiments/workspace/`](workspace/). The Python and C++ sources, certificate JSON, candidate arrays, and cached moment data share this directory because the scripts use sibling paths.

The archived logs cover [grids and triangles](logs/grids-and-triangles/), [independent sets](logs/independent-sets/), [eigenlattices](logs/eigenlattices/), [moments and counts](logs/moments-and-counts/), and [construction searches](logs/construction-searches/). The [research ledger](../STATE.md) explains which runs concern relaxations or particular construction families.

Some exploratory scripts refer to solver builds and generated inputs in the original `/tmp/conway99-tools` directory, which was unavailable when the archive was published. The checks above use the archived files and the dependencies listed here. The [initial publication](https://github.com/1337isnot1337/conway-99/tree/270ae4f8c4cfb751f9c4b5b74949c41263b645ba) preserves the original paths.
