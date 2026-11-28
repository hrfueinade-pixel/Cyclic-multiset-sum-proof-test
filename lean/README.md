# Lean formalization

This Lake project uses Lean 4.24.0 and the matching mathlib release. From this
directory, run `lake build`. Lake can build mathlib from source. On systems that
can reach mathlib's cache, the following downloads the compiled dependencies
used by this project and speeds up the first build.

```sh
lake exe cache get Mathlib.Data.ZMod.Defs \
  Mathlib.Algebra.BigOperators.Group.Multiset.Basic \
  Mathlib.Data.Multiset.Filter Mathlib.Data.Multiset.Powerset Mathlib.Data.Fintype.Card \
  Mathlib.Algebra.Order.BigOperators.Group.Finset Mathlib.Data.Nat.Prime.Basic
lake build
```

`CyclicMultisetSum.Problem` defines validity and the target proposition
`EightPointLowerBound`, following [the theorem statement](../PROOF.md).
The current Lean proofs cover:

- Squarefree protection, heredity, affine invariance, and the test for
  extending a valid multiset by a new label.
- The general subset-sum bound, which gives `128 ≤ N` for eight distinct
  residues. The antipodal-free packing improves this to `184 ≤ N` for eight
  labels and `62 ≤ N` for six labels. The eight-label bound applies to every
  odd order.
- Complementary packing in degrees three and five and the unused midpoint
  in odd order, which yield inequalities (1) and (2). The repeated cubic
  count also gives at least 36 values in odd order.
- The half-order projection for an antipodal pair. It preserves validity
  and distinctness after deleting one of the two identified labels.
- The order-248 example. The calculation tests all relevant multiplicities
  through a proved reachability checker and Lean's ordinary `decide`.
- The rival-identity rule for coprime multipliers and the final arithmetic
  implication from the weighted count, source assignment, and triangle
  hypotheses.

The arbitrary-set bound of 248 still requires the seven-point bound, the parity
exclusions, the refinement from 184 to 187, the weighted count, and the
symbolic certificate families with their coverage arguments. The
[dependency ledger](../certificates/dependencies.json) lists those obligations.
