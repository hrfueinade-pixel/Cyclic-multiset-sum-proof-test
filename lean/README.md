# Lean proof of the eight-point minimum

The project uses Lean 4.24.0 and the matching mathlib release. Run `lake build`
from this directory. A first build runs the finite exclusions from scratch.
Lake caches completed exclusion modules, so subsequent builds can reuse them.

`CyclicMultisetSum.eight_point_minimum` states that order 248 admits a valid
eight-point set and that every valid eight-point set requires order at least
248. Import `CyclicMultisetSum` to use it.
`CyclicMultisetSum.hasValidEight_iff_counts` connects the theorem to the
all-ones multiplicity vector in [the written statement](../PROOF.md).

## Proof

- `Sharpness.lean` checks the explicit set `{0, 1, 3, 7, 15, 31, 63, 127}`
  using a proved reachability test and ordinary Lean `decide`.
- `Baseline.lean` gives the bound 184 when doubling is injective on the
  labels. `Projection.lean` shows that a distinct pair with the same
  double in even order descends to a valid seven-point set in half the order.
  The subset-sum bound makes that half-order at least 64.
- `Reduction.lean` combines these facts with the seven-point exclusions at
  orders 64 through 123 and the eight-point exclusions at orders 184
  through 247. The latter use a direct search in place of the written
  proof's separate parity and symbolic certificate families.
- `CyclicSearch.lean` implements the search. `Sumsets.lean`, `Search.lean`,
  `Normalization.lean`, and `Canonical.lean` prove its coverage. In
  particular, pruning with a saturated sumset, rejecting an invalid
  extension, and minimizing the third point after affine normalization
  all preserve potential counterexamples. For the lower eight-point batches,
  `CyclicSearchFast.lean` uses fused bitset rotations and proves that the
  optimized checker returns the same result as the reference checker.

The finite checks in `CyclicMultisetSum/Exclusions/` use `native_decide`.
Their conclusions rely on Lean's compiled evaluator (`Lean.ofReduceBool`).
The search and its coverage proofs are written in Lean and take no
certificate files or Python output as inputs.

## Build options

Build a single exclusion batch from this directory with, for example,
`lake build CyclicMultisetSum.Exclusions.From240`. Each batch covers eight
eight-point orders.

Lake can build mathlib from source. Where mathlib's cache is reachable,
download the compiled dependencies before building:

```sh
lake exe cache get Mathlib.Data.ZMod.Defs \
  Mathlib.Algebra.BigOperators.Group.Multiset.Basic \
  Mathlib.Data.Multiset.Filter Mathlib.Data.Multiset.Powerset Mathlib.Data.Fintype.Card \
  Mathlib.Algebra.Order.BigOperators.Group.Finset Mathlib.Data.Nat.Prime.Basic \
  Mathlib.Data.Nat.Find
lake build
```
