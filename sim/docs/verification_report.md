# AHB-to-AXI4 bridge verification report

## 0. Status

| Item | Current result |
|---|---|
| Verification level | Block |
| Repository baseline inspected | `b8a1ca338acdad9677c6bff2b55d5ea9d6985279` |
| Design specification | `VLSIT-AHB2AXI-SPEC` v0.2. The user selected advance notification. |
| Verification plan and G0 | The project owner approved vplan v0.2 on 2026-12-17. The checker passed all 52 planned obligations. Option A was selected. G1 approval of the [design verification specification](00_plan/dv_spec.md) is pending. |
| Coverage target | 100% for each approved requirement, functional, assertion and supported code coverage metric, with separate denominators |
| Coverage measurements | Not measured. No coverage data for this baseline was found in the project. |
| Execution | 8/8 focused cases pass on the updated RTL. The block coverage campaign, formal proof and cold replay have not run. |
| Workspace integrity check | Pending. The package checker returned `ERROR: no retained baseline`. |
| Evidence bundle | [Focused change evidence](../runs/rtl_burst_end_verilator_05/comparison.json), separate from campaign receipts |

## 1. Inputs and tool baseline

- The [bridge specification](../../spec/AHB2AXI_Bridge_Design_Specification.md#3-requirements-and-traceability) identifies 22 requirements in §3, provides boundary and parameter information in §§6–8, and defines verification obligations in §15. The v0.2 file SHA-256 is `9a496f589b29f1664eb446e269ecbd9f05db6a5c4619c37d653a9583b61ea854`. The [expanded planning inventory](00_plan/requirements.txt) includes the requirement IDs and applicable protocol clauses.
- Both licensed reference texts listed in specification §2.1 were found at their recorded local paths. The required revisions are Advanced High-performance Bus (AHB) IHI 0033 Version C and Advanced eXtensible Interface (AXI) IHI 0022 Issue H.c. The reference texts remain at their licensed locations.
- The existing [verification Makefile](../../verification/env/verificationMakefile) uses Verilator for simulation. Both the OSS CAD Suite simulator and coverage collector reported `Verilator 5.053 devel rev v5.052-352-gc265bd444 (mod)`. Python reported `3.12.10`. Formal executables were found in the installed suite. This preflight left the compiler, formal back end and coverage instrumentation unqualified.
- The repository inventory identified a bridge-local SystemVerilog testbench. No qualified AHB5 or AXI4 Verification Intellectual Property (VIP) manifest was found in the workspace. A reusable VIP supplied by the project remains a possible input. Retain the legacy bench for comparison and evaluate it against the approved requirements before crediting any result it produces.

## 2. Specification-owner decisions before G0

| Decision | Status | User response on 2026-12-16 |
|---|---|---|
| Baseline revision | Confirmed | Use v0.1 as the verification baseline, with the documented clarifications |
| REQ-FUNC-005 aggregation | Confirmed | Require a matching AXI burst for every eligible case, including AWLEN=3 for INCR4 |
| REQ-PERF-002 directly issued fixed-burst singles | Confirmed | Start at each accepted AHB beat, such as beat 0 of Device-E INCR4 |
| REQ-FUNC-009 early termination response | Confirmed via option A | Use an advance input from the interconnect to return status on the original pending beat. For local rejection, use the rejected beat. |
| TEST-05 standalone reserved HBURST bin | Confirmed | Mark reserved standalone HBURST inapplicable and cover all eight encodings, including INCR16 at 0b111 |

**REQ-FUNC-009 interface resolution.** AHB5 §3.6.2 permits multilayer interconnect preemption without defining an advance notification. Under §4.2, the next address and control phase is sampled with `HREADY=1`, which also completes the current data phase. This made the v0.1 interface insufficient to guarantee response ownership. Version 0.2 adds `i_ahb_burst_end` for the interconnect to pulse before the target beat completes. [Arm IHI 0033C](https://documentation-service.arm.com/static/6141bf0d674a052ae36ca811#page=36), [bridge port contract](../../spec/AHB2AXI_Bridge_Design_Specification.md#interconnect-advance-termination).

The [draft verification plan](00_plan/verification_plan.md) enables `OB-015`, `OB-030` and `OB-038` for planning. The [bug report](bug_report.md) records the interface issue and two defects exposed by the burst checks.

## 3. Historical evidence and compatibility

The [legacy waveform comparison](../../verification/docs/legacy_evidencewaveform_compare.md) records deviations in WF-003, WF-004 and WF-006. They remain reproduction candidates. Their status on the inspected revision is unknown. The existing bench and Makefiles stay in their original locations for baseline comparison. The [simulation workspace guide](../README.md) maps them to the new campaign layout.

## 4. Coverage and evidence readiness

The denominators need the reviewed requirements, legal configurations, scenario obligations, assertion and functional bin catalogs, and actual simulator instrumentation. The specification allows two independently selectable counts in `1..8`. The plan should make configuration coverage explicit, including defaults, wrap and invalid-parameter elaboration. Test independence, checker activity, mutation detection, resource usage, waves, exclusions, waivers, formal results, package sealing, cold replay and engineer review are pending. No historical failure is credited as a current defect.

The directed change comparison ran on Verilator 5.050. The revised RTL passed reset/idle, complete INCR4, Device-nE SINGLE, a pulse on a full burst's final beat, two-beat drain with both aggregate results, first-beat termination with SLVERR, and new-Manager handoff. These runs recorded eight separate waveform files, source hashes and commands. They do not freeze or measure the campaign coverage denominators. The lint comparison reported zero new diagnostics. [Focused cases](../runs/rtl_burst_end_verilator_05/comparison.json) · [Lint delta](../runs/rtl_burst_end_lint_03/lint_diff.json)

| Rule | Status | Evidence or dependency |
|---|---|---|
| R-100 | Passed | Current measurements and historical observations are identified separately in this report. |
| R-101 | Passed | Only the new simulation scaffold and intake records were written. |
| R-102 | Passed | The [block rule slice](00_plan/block_rules.txt) was generated and retained. |
| R-103, R-104, R-105, R-232 | Manual | Intake used specification and standards for expected behavior. Owner decisions are recorded as open in §2. |
| R-106, R-113, R-160, R-200, R-245, R-260, R-265 | Manual | Draft CSV check passed with zero errors and zero findings. G0 approval, scope reconciliation and the frozen coverage contract are pending. |
| R-254, R-256, R-261, R-262 | Manual | Workspace VIP inventory performed. The block environment and any reuse decision are pending. |
| R-272 | Passed | Separate workspace initialized and legacy paths recorded. |
| R-273 to R-280 | Not run | Dependency export, resource review, run admission and evidence retention require a configured campaign. |
| R-167, R-168, R-202 to R-208, R-266 to R-268, R-281 to R-287 | Not run | Simulation, proof, tool coverage, mutation, waveform and review evidence are pending. |

The remaining applicable verification rules await their respective artifacts and execution stages. The full per-rule campaign compliance ledger is pending.
