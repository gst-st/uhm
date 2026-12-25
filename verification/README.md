# Machine-checked operational laws

Run `python3 scripts/verify_readout_descent.py` from the repository root. The
checker selects `verification/lean/lean-toolchain` through Elan; it needs the
pinned Lean toolchain installed. No Mathlib dependency is required for these laws.
The normal corpus gate (`python3 scripts/verify_gate.py`) also runs the check.
An optional `--report /absolute/new/path.json` preserves source fingerprints,
compiler diagnostics, theorem axiom inventories and negative-control outcomes.
Existing reports are never overwritten.

`ReadoutDescent.lean` proves that a supplied split readout admits a unique
compatible transition exactly when that transition preserves observation fibres.
It includes identity/composition laws, partial-action availability and compatible
transport across different state/readout spaces. The dimensions and physical
morphology are unrestricted by these laws. The supplied lift is a section, not
an inverse; an explicit projection counterexample shows why a section alone
cannot recover erased action-relevant information.

All 16 theorem declarations have axiom audits. Only `propext` and `Quot.sound`
are permitted; no project axiom or `sorryAx` is accepted. Five false controls must
fail by evaluation of their false propositions; parser, import and tool failures
are not accepted as counterexample evidence.

This establishes conditional mathematical laws. It does not establish their
premises for an empirical encoder, certify a Rust implementation, provide a
native Verum certificate, or prove phenomenal experience or physical safety.
Verum integration and implementation correspondence require their own checked
artifacts. The full state, calibration, uncertainty and action provenance remain
part of the corpus contract.

## Reconstruction and publication

The corpus gate also builds and inventories the [network proof package](operational-reconstruction/network/README.md) with its pinned Lean version. It verifies that the bilingual proof pages agree on mathematics, declaration names, links and anchors and that those anchors occur in both renders. For the external kernel replay, native Verum, and the checked import of the actual Autogeny dynamics, follow the reconstruction package instructions. Each run identifies which proof engine it used.

## Adaptive observations and instrument scope

`python3 scripts/verify_adaptive_observation.py` checks eight finite groups:
four matrix-basis generator identities, separating jump variances, dephasing
purities, the full-charge QFI counterexample and exact tomography ranks6/27/48.
`python3 scripts/verify_fano_scope.py` solves the Sylvester equations in a
full-rank coherent witness: the absolute diagonal-sector noise constants fail
there, while the ratio11/9 happens to survive. It proves neither a universal
extension nor a universal failure of that ratio. Both run through verify_gate.

The RU/EN bridge and T-264(a′) corrections, exact receipts and build/render
checks are preserved in `runs/2026-10-29-adaptive-observation`. Autogeny chapters
1–55 and the sibling `lean4-mf-kernel` (135 Lean 4 modules, 60 in `Autogeny/`,
40,582 compiled `.olean` declarations, `0 Classical.choice`) live in
`math-foundations`; this repository imports 12 `MathFoundations.*` modules
(`Autogeny.Action{Observation,Reflection,Transfer,Frequency,Dynamics}`,
`Autogeny.{Autopoiema,AutReal2,AlgebraicOpenSynthesis}`,
`Metatheory.{DualActica13Axioms2Cat,FoundationalReconstructionV2}`,
`Origin.Apartness`, `ToposUHM.DimensionPinch`) and bridges `diakrisis/verification/ActicaSymmetry.lean`
via `check_action_access.py --diakrisis` without duplicating them.
Native Verum transfer and Omega implementation correspondence remain separately
tracked obligations.
