# Bridge verification gates

| Gate | Decision | Approver | Date | Evidence |
|---|---|---|---|---|
| G0 | Approved | Project owner, direct approval in this conversation | 2026-12-17 | vplan v0.2, 52 obligations. The worksheet and its inventory passed the plan checker. |
| G1 | Approved | Project owner, direct approval in this conversation | 2026-12-17 | [Design verification specification v0.1](dv_spec.md). Option A. |
| G2 | Applicability pending | | | Qualification scope depends on the selected verification components |
| G3 | Pending | | | Block plan, reference model and coverage model |
| G4 | Not applicable | | | Standalone block scope |
| G5 | Pending | | | Coverage report, reviewed exclusions and remaining risk |
| G6 | Pending | | | Regression evidence and project lead disposition |

G0 approval received verbatim up to the decision sentence: “Tôi duyệt G0 cho vplan v0.2.” The approving user did not state a personal name in that message. The approval is tied to [vplan.csv](vplan.csv) SHA-256 `2c5876bf2691baa95f8a9bf1af1f136a5d3c870a8f8f831d5fe1dbdacaa9bb72`, [verification_plan.md](verification_plan.md) SHA-256 `74cb9ac426cdf8daf2dd18a2205c35469d326858b41809a1f8befd8ce8ae6ea9`, and [requirements.txt](requirements.txt) SHA-256 `0a904c1dcc331c28d7dad491f7de60e2119d5e01595b9061d505bc003a5a14af`. Expanded execution catalogs and subsequent gates each require their own review.

Earlier specification-authority and behavior decisions are in the [verification report](../verification_report.md#2-specification-owner-decisions-before-g0).
