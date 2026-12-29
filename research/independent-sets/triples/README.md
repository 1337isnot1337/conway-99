# Extending independent triples

In an SRG(99,14,1,2), every independent triple lies in an independent set of size 15. The [neighborhood transversal](../hemisphere.md) instead requires seven neighbors of a prescribed vertex.

Delete the closed neighborhoods of the three vertices successively. Let $D$ be the sum of residual degrees and $t$ the number of residual triangles. After two deletions there are 71 vertices, and the third vertex has degree 10 or 11. The [third deletion](TripleExtension.lean#L990) leaves 60 or 59 vertices with $D+t$ at most 600 or 577, respectively.

If the residual independence number were at most 11, [induction by neighborhood deletion](TripleExtension.lean#L778) would give $D+t$ at least 611 or 579, respectively. Thus twelve more independent vertices are available.

[`Conway99.Independent.triple_extension`](TripleExtension.lean#L1032) · [Deletion inequalities and source](https://github.com/adambetka2/solved-conjectures/blob/783cd72cc208310b3805967398b98d6f74fbf322/conjectures/partial/conway-99-graph/docs/independent_triples.md) · [MIT](LICENSE)

```sh
lake build
lake env leanchecker -v TripleExtension
```
