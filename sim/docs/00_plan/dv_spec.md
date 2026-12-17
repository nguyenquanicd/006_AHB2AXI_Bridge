# AHB-to-AXI4 Bridge Design Verification Specification

| Item | Value |
|---|---|
| Document | `sim/docs/00_plan/dv_spec.md` |
| IP | AHB-to-AXI4 Bridge, `m_ahb2axi_top` |
| Version | 0.1 |
| Issue | design |
| Date | 2026-12-17 |
| Status | Draft for engineering review. No part of this document is a sign-off. |
| Author | Codex, GPT-6 |
| Companion documents | [Vplan](vplan.csv), [requirements](requirements.txt), [configuration inventory](configuration_inventory.csv), [gate record](signoff.md), [bug report](../bug_report.md) |
| Diagram source | [Option A](figures/option_a_batch.drawio), [Option B](figures/option_b_stream.drawio), [Environment](figures/dv_environment.drawio), [Testbench structure](figures/dv_structure.drawio), [Oracle flow](figures/dv_observation.drawio) |

**How to read this document.** References are relative to the bridge root and were read on 2026-12-17. Sections 1–3 describe the approved scope, verification goals, and architecture choice. Sections 4–8 describe the selected design and its contracts. Sections 9–14 state the pending campaign evidence and gates. Planned files and commands still need implementation. This document changes verification records only.

## 1. Introduction

### 1.1 Purpose

Give the verification and design leads an architecture choice for the approved 100% coverage campaign and define what the environment must check before results can receive credit.

### 1.2 Scope

Block-level verification of the fixed interfaces and buffering, including recovery, shared reset, ordering, request latency, data mapping and protocol obligations. Scope is pinned to the approved [vplan](vplan.csv) and [configuration groups](verification_plan.md#2-configuration-scope). Technology mapping, physical timing and end-system reset generation are external. Clock-domain crossing (CDC) injection is inapplicable to the specified single clock. Actual upstream interconnect timing remains an integration responsibility. See `spec/AHB2AXI_Bridge_Design_Specification.md:214`, `:302`, `:356` and `:542`.

Out of scope: deployed SoC integration, physical sign-off, and disabled optional USER/exclusive functions beyond verifying the boundary restrictions.

### 1.3 References

The bridge design specification v0.2 governs behavior. Arm IHI 0033C and IHI 0022H.c apply to the selected bus profiles. The compatible simulator in the directed runs is Verilator 5.050. The tool version and actual commands are retained in the [focused comparison](../runs/rtl_burst_end_reverify_02/comparison.json). Sources: `spec/AHB2AXI_Bridge_Design_Specification.md:101`, `:133`, `:214`, `:538`.

### 1.4 Abbreviations

AHB means Advanced High-performance Bus. AXI means Advanced eXtensible Interface. BFM means Bus Functional Model. DUT means Design Under Test. DPI-C means Direct Programming Interface for C. RTL means Register-Transfer Level. SVA means SystemVerilog Assertions. VIP means Verification Intellectual Property.

### 1.5 DUT boundary

| Item | Value |
|---|---|
| Top and parameters | `m_ahb2axi_top`, two independent ID counts in 1–8, both default 1. Behavior and ID matrix are in the approved plan. `spec/AHB2AXI_Bridge_Design_Specification.md:162` and `:382`. |
| Interfaces | AHB5 Subordinate, AXI4 Manager, the separate interconnect `i_ahb_burst_end` input, one shared clock and reset. `spec/AHB2AXI_Bridge_Design_Specification.md:214`. |
| Environment scope | AHB Manager/interconnect, AXI Subordinate, and shared clock/reset source are models. The internal buffering is inside the DUT. `spec/AHB2AXI_Bridge_Design_Specification.md:172`, `:214`, `:356`. |

### 1.6 Superseded documents

The legacy `verification/docs/verificationREADME.md` and `legacy_evidencewaveform_compare.md` remain historical references. The new campaign will use this document for architecture and run interpretation. The approved [G0 plan](verification_plan.md) remains the scope and acceptance decision, and the [bug report](../bug_report.md) remains the defect record.

| Earlier document | Successor for the campaign |
|---|---|
| `verification/docs/verificationREADME.md` | Architecture and test guide in §§4–8 |
| `verification/docs/legacy_evidencewaveform_compare.md` | Campaign evidence and coverage status in §§9–12 |

## 2. Verification strategy

### 2.1 Goals

1. Compare each accepted AHB payload, address, beat and mapped status with independently predicted AXI and AHB observations. Judge completion by end-to-end runtime scoreboards.
2. Prove or exercise the handshakes, no speculative read, ordering, page boundaries and reset behavior with protocol and control assertions.
3. Qualify conditional request latency and buffering cadence with a cycle counter driven by interface events and the specified preconditions.
4. Close the approved legal requirement, functional, assertion and supported code coverage denominators. Preserve raw and eligible denominators independently.

### 2.2 Levels

| Level | Scope | Tool candidate | Oracle |
|---|---|---|---|
| Model qualification | Known-answer and error vectors without DUT | Python 3.12 or native C++ | Independent hand-calculated outcomes from v0.2 |
| Block simulation | Clocked bus and error interaction | Verilator 5.050 | Always-on assertions and pin-derived scoreboard |
| Formal | Safety and reachability obligations approved in the vplan | Yosys/SymbiYosys toolchain subject to frontend qualification | Formal properties with reviewed assumptions and non-vacuity covers |

### 2.3 Principles

The model uses the specification and incorporated clauses. Use passive monitors to sample the accepted address and its later data phase separately. Restrict stimulus from the specification, compare actual accepted events in each run, retain negative tests and reproduce failures from the same seed and source hashes. Report any simulator capability gap as unmeasured.

### 2.4 Method allocation

| Feature group | Method and verdict | Status |
|---|---|---|
| Ordering, handshake stability, no speculation and reset | Bind-able protocol checks plus formal safety properties | Planned |
| Translation, attributes, data lanes, IDs, bursts and errors | Independent transaction comparison with pin-sampled handshakes | Planned |
| Conditional latency and throughput | Cycle measurements under the approved READY and capacity preconditions | Planned |
| Interface shape and configuration validity | Elaborated boundary and legal/illegal parameter review | Planned |

### 2.5 Goals that drive the environment

The project has 15 planned test IDs and 52 obligations. Use a block bench that can later be embedded in a system bench and reuse monitors and stimulus APIs on other bridges. The [draft configuration inventory](configuration_inventory.csv) expands CFG-ID-ALL to 64 legal pairs and CFG-STATIC to four out-of-range parameter cases. It identifies the baseline and extrema behavior tiers. Reuse targets are design proposals. No verified delivery date, team preference, or commercial simulator license was identified. Existing tool availability and the no-VIP inventory are recorded in the [verification report](../verification_report.md). A four-state simulation option for applicability requiring X/Z observation remains to be confirmed.

### 2.6 Traceability

The [functional matrix](functional_matrix.md) is generated by `vlsit_verify_plan.py matrix vplan.csv`. The [vplan](vplan.csv) links requirements to tests, checkers and bins, including `OB-015`, `OB-030`, and `OB-038` for termination and handoff. Source-bound run IDs and activity status populate this mapping after the first campaign.

```sh
python SKILL_SCRIPTS/vlsit_verify_plan.py export sim/docs/00_plan/vplan.csv --format markdown
```

| Requirements | Testcases | Checks | Result |
|---|---|---|---|
| REQ-FUNC-009, REQ-PERF-002 | `t_bridge_preemption` | `chk_prefix_drain_preemption`, `chk_preempted_prefix_issue_bound` | Not run: design issue |

## 3. Environment options and the user's choice

### 3.1 Option summaries

#### Option A — SystemVerilog bus models and independent Python batch prediction

The Python model takes a versioned scenario and scheduled endpoint response stream to produce expected transactions. The SystemVerilog bench independently observes AHB acceptance and AXI handshakes and compares them with expected records at runtime. A stall or reset changes observed state and completion timing under separate protocol and latency checks. Checks on accepted AHB input detect skipped or duplicated stimulus. Review both the model and the vector contract. Add a test by selecting a configuration and composing the existing scenario calls, then generate deterministic expected vectors for the selected seed. Reuse the established native Verilator flow and legacy pin-level tests as regression references. [Editable environment diagram](figures/option_a_batch.drawio)

#### Option B — SystemVerilog bus models and an online C++ predictor

Use the same pin-layer roles. Feed accepted AHB address, data, reset and endpoint response records from passive monitors into an independent C++ model through DPI-C. The model emits queued predictions. The runtime scoreboard verifies observed AXI and AHB output against that queue. Add a test through the same scenario API and select the endpoint schedule. This option handles dynamically reactive traffic within a run. Native compiler and DPI integration need qualification on the selected simulator. [Editable environment diagram](figures/option_b_stream.drawio)

### 3.2 Comparison

| Criterion | Option A | Option B |
|---|---|---|
| Reuse across tests | Stable scenario API and versioned records | Same API and live transaction contract |
| Vertical reuse | Run self-contained cases inside a larger bench | Can predict transactions from wider-system monitors as they arrive |
| Horizontal reuse | Reuse Python vector contracts and SystemVerilog monitors | Reuse native predictor ABI and SystemVerilog monitors |
| Effort per new testcase | Compose scenarios and generate reproducible vectors | Compose scenarios and select endpoint schedules |
| Environment build effort | Python standard library plus SystemVerilog compilation | C++ alongside SystemVerilog, with a DPI binding and build checks |
| Simulation speed | Batch starts and runtime queue comparisons; unmeasured | No file switch between TX records; native call overhead unmeasured |
| Random and coverage support | One seed for each planned case, scenario vectors, pin coverage | Same coverage with more flexibility for adaptive traffic |
| Model integration | File-based schema and independent expected records | In-process adaptation of accepted events |
| Debug | Compare exact input vectors, runtime checkpoints and VCD | Trace model calls, queues, runtime checkpoints and VCD |
| Tools and licenses | Installed Python and Verilator, subject to baseline approval | Native compiler and simulator DPI support; ABI qualification pending |
| Learning curve | Python and ordinary SystemVerilog | SystemVerilog, C++ and DPI lifecycle |
| Main risk | Need explicit event timing checks to keep the untimed model separate from protocol observation | Need to qualify ownership, lifetime and ordering across the DPI API |
| Fit for the DUT | Fits the approved bounded scenarios and fixed endpoint schedules | Fits if the team needs runtime-adaptive scenarios or early SoC reuse |

### 3.3 Recommendation

Choose Option A. It covers the approved scenarios with the verified local build path and avoids introducing a DPI runtime dependency before feedback-driven traffic is required.

### 3.4 User's choice

| Decision | Value |
|---|---|
| Chosen option | A — SystemVerilog BFM và mô hình Python sinh kết quả kỳ vọng theo batch |
| User's reason or own idea (verbatim) | Tôi chọn A vì tận dụng được Verilator hiện có và mô hình Python độc lập phù hợp với các kịch bản đã duyệt. |
| Date and person | 2026-12-17, project owner in this conversation. |

## 4. Environment architecture

### 4.1 Block diagrams

![Figure 1 - Environment](figures/dv_environment.svg)

![Figure 2 - Testbench structure](figures/dv_structure.svg)

![Figure 3 - Oracle levels, component internals and verdict](figures/dv_observation.svg)

The legend marks active stimulus and prediction in green, passive checking in blue, and the DUT in gray. All checkers use boundary pins. The testbench drives stimulus before the rising sampling edge of a shared clock and asserts reset asynchronously with synchronized release. A 10 ns period is proposed for simulation convenience. Cycle comparisons use edge count and `spec/AHB2AXI_Bridge_Design_Specification.md:356` leaves the integration frequency open.

### 4.2 Layers

| Layer | Contents |
|---|---|
| Test | `bridge_case` selects configuration and composes scenario names. |
| Scenario | Constrained AHB actions, endpoint schedule, reset offsets, and bounded allowances. |
| Environment | Active BFMs, live pin monitors and assertions, batch-vector reader, runtime scoreboard and coverage. |
| Wrapper | Single shared clock/reset, bus interface records, DUT port map and bind files. |

### 4.3 File map

All entries below are proposed files with implementation pending G1.

| Path | Role |
|---|---|
| `sim/tb/tb_bridge_top.sv` | Top, shared clock/reset, boundary mapping and active environment instance |
| `sim/env/bridge_interfaces.sv`, `sim/env/bridge_bind.sv` | Full pin grouping and reusable checker attachment |
| `sim/env/ahb_bfm.sv`, `sim/env/axi_bfm.sv` | AHB manager/interconnect and AXI subordinate stimulus |
| `sim/env/bridge_monitor.sv`, `sim/env/bridge_checkers.sv` | Passive transaction assembly and pin protocol checks |
| `sim/env/bridge_scoreboard.sv`, `sim/env/bridge_coverage.sv` | Runtime verdict and event coverage |
| `sim/models/bridge_reference.py` | Independent ordered vector prediction |
| `sim/tests/cases/`, `sim/tests/testlist.json` | Per-test scenario composition and one regression inventory |
| `sim/scripts/run_bridge.py`, `sim/scripts/generators/` | Portable build/run adapter and deterministic case/component generation |
| `sim/env/filelist.f`, `sim/dut/` | Package-relative verification and DUT compiler inputs |

### 4.4 Configuration

| Field | Values | Source and effect |
|---|---|---|
| `PARA_RD_ID_COUNT`, `PARA_WR_ID_COUNT` | Independent integers 1–8, default 1 | Select ID rotation. Negative elaboration cases use 0 or 9 only; `spec/AHB2AXI_Bridge_Design_Specification.md:382`. |
| `cfg`, `case`, `seed` | Named inventory ID, case ID, deterministic unsigned 32-bit seed | Selects build, scenario and repeatable data/response schedule. |
| Capture | Risk-ranked case or nominated diagnostic, bounded scope/window | Compile and enable waveform capture for the selected case. |

### 4.5 Directory layout

Keep editable sources under `env/`, `tb/`, `models/` and `tests/`, frozen compiles under `dut/` and `snapshots/`, and results under `runs/RUN_ID/`. Coverage catalogs and merge receipts go under `coverage/`.

### 4.6 Interfaces and signals

The signal widths and directions are from `spec/AHB2AXI_Bridge_Design_Specification.md:233` through `:288`. Clock is the shared rising `i_clk_core`. Reset is the same active-low `i_rst_n_core` for every pin group. The receiver of each output observes it on the designated handshake.

| Interface | Signals (width in bits) | Direction from DUT | Clock | Reset | Driver / observer |
|---|---|---|---|---|---|
| Clock/reset | `i_clk_core[1]`, `i_rst_n_core[1]` | Input | Core | Active-low | Clock/reset source, all layers |
| AHB5 address/control | `i_ahb_hsel[1]`, `i_ahb_hready[1]`, `i_ahb_haddr[32]`, `i_ahb_htrans[2]`, `i_ahb_hwrite[1]`, `i_ahb_hsize[3]`, `i_ahb_hburst[3]`, `i_ahb_hprot[7]`, `i_ahb_hnonsec[1]`, `i_ahb_hmastlock[1]` | Input | Core | Shared | AHB BFM/interconnect, passive AHB monitor/checkers |
| AHB5 data/response | `i_ahb_hwdata[32]`, `i_ahb_hwstrb[4]`, `o_ahb_hreadyout[1]`, `o_ahb_hresp[1]`, `o_ahb_hrdata[32]` | First two input, last three output | Core | Shared | AHB BFM and DUT, passive AHB monitor/checkers |
| Bridge extension | `i_ahb_burst_end[1]` | Input | Core | Shared | AHB interconnect BFM, passive termination checker |
| AXI4 AW | `o_axi_awid[3]`, `o_axi_awaddr[32]`, `o_axi_awlen[8]`, `o_axi_awsize[3]`, `o_axi_awburst[2]`, `o_axi_awlock[1]`, `o_axi_awcache[4]`, `o_axi_awprot[3]`, `o_axi_awvalid[1]`, `i_axi_awready[1]` | AWREADY input, others output | Core | Shared | AXI BFM and DUT, passive AXI monitor/checkers |
| AXI4 W | `o_axi_wdata[32]`, `o_axi_wstrb[4]`, `o_axi_wlast[1]`, `o_axi_wvalid[1]`, `i_axi_wready[1]` | WREADY input, others output | Core | Shared | AXI BFM and DUT, passive AXI monitor/checkers |
| AXI4 B | `i_axi_bid[3]`, `i_axi_bresp[2]`, `i_axi_bvalid[1]`, `o_axi_bready[1]` | BREADY output, others input | Core | Shared | AXI BFM and DUT, passive AXI monitor/checkers |
| AXI4 AR | `o_axi_arid[3]`, `o_axi_araddr[32]`, `o_axi_arlen[8]`, `o_axi_arsize[3]`, `o_axi_arburst[2]`, `o_axi_arlock[1]`, `o_axi_arcache[4]`, `o_axi_arprot[3]`, `o_axi_arvalid[1]`, `i_axi_arready[1]` | ARREADY input, others output | Core | Shared | AXI BFM and DUT, passive AXI monitor/checkers |
| AXI4 R | `i_axi_rid[3]`, `i_axi_rdata[32]`, `i_axi_rresp[2]`, `i_axi_rlast[1]`, `i_axi_rvalid[1]`, `o_axi_rready[1]` | RREADY output, others input | Core | Shared | AXI BFM and DUT, passive AXI monitor/checkers |
| Runtime records | Accepted-transfer key, cycle, address/data/status, reset epoch and ownership; expected records carry sequence and config ID | Environment-internal | Sampled core edge or batch input | Epoch change flush | Monitors/model feed scoreboard and coverage |

### 4.7 Build flow

Proposed commands from bridge root. `SIM_ROOT` resolves to checkout-relative `sim/`. Tool setup, compiler, and include paths will be recorded by the runner. No full-campaign command has been implemented.

| Configuration | Filelist | Simulator | Command | Output |
|---|---|---|---|---|
| Baseline smoke | `sim/env/filelist.f` | Verilator 5.050 candidate | `python sim/scripts/run_bridge.py --cfg cfg_rd1_wr1 --case t_bridge_mixed --seed 1 --run-id smoke_001` | `sim/runs/smoke_001` |
| All legal/invalid catalog entries | `sim/env/filelist.f` | Verilator 5.050 candidate | `python sim/scripts/run_bridge.py --tier full --inventory sim/docs/00_plan/configuration_inventory.csv --run-id full_001` | `sim/runs/full_001` |

## 5. Component description

### 5.1 ahb_bfm: active AHB manager and interconnect source

**Purpose.** Drive pipelined AHB controls, data, Global READY feedback and the approved pulse. Sample completion on the specified edge, preserving response ownership during waits. API accepts scenario records and bounds each wait with the test watchdog. Default shared timing is defined in §4.1. **Internal diagram.** Figure 3 shows the source and passive acceptance boundary. **Limitations.** No arbitration policy for an actual multi-Manager fabric.

### 5.2 axi_bfm: active subordinate

**Purpose.** Apply channel-specific READY/response schedules from the case, using AXI request handshakes to qualify B and R. Record actual latency separately. **Internal diagram.** Figure 3 shows channel handshake observation. **Limitations.** Models the bridge's protocol profile and scoped negative endpoint cases.

### 5.3 bridge_monitor: passive protocol sampler

**Purpose.** Sample shared-clock pins and publish address, data, response, reset and transfer identity events. Keep AHB address acceptance and the corresponding data phase distinct. **Internal diagram.** Figure 3 shows sampling and transaction transfer. **Limitations.** Can observe accepted pins only. Cross-layer results depend on the independent model and protocol properties.

### 5.4 bridge_reference.py: independent vector predictor

**Purpose.** Translate immutable scenario and response records into expected accepted AHB, AXI and response streams. Use a separate model of address stepping, attribute maps, ID-count rotation, and reset/error semantics. **Internal diagram.** Figure 3 shows scenario prediction to the runtime queue. **Limitations.** Untimed records cannot detect a one-cycle timing error. Pin checks judge timing.

### 5.5 bridge_scoreboard: runtime verdict

**Purpose.** Match observed records to configuration-specific expected records. Track address/data association, pending counts, last-beat status and response ownership. Commit counts at actual handshakes and check expected queues on reset and end of test. **Internal diagram.** Figure 3 shows model and passive observation entering queue matching, then runtime verdict. **Limitations.** Only compares fields in the approved record schema.

### 5.6 bridge_checkers: bind-able pin properties and timing

**Purpose.** Apply protocol, no-speculation, page-limit, reset and issue-latency checks with event counters. Definitions and exceptions are versioned separately from test files. **Internal diagram.** Figure 3 gives its pin activity and verdict interface. **Limitations.** Bounded simulation cannot establish a universal absence of failure.

### 5.7 bridge_coverage: accepted observation collection

**Purpose.** Record legal bin hits from qualified sampled handshakes or successful validated comparisons. Merge per-configuration distinct bin IDs. Retain the source case, seed and run ID. **Internal diagram.** Figure 3 shows matched observations entering coverage. **Limitations.** Hits measure observed activity. Fault detection and behavior are evaluated by the oracles.

### 5.8 clock_reset: shared timing source

**Purpose.** Drive simulation clock and the synchronized release sequence bearing the specification's active-low reset. **Internal diagram.** Not needed for the clock/reset source; Figure 2 shows fanout. **Limitations.** No external reset synchronizer fidelity, no real timing sign-off.

### 5.9 run_bridge.py: retained runner

**Purpose.** Select a case and seed, invoke the generator/validator, compile once per configuration, and preserve raw tool and case results under a fresh run ID. Report rejected, failed and unevidenced outcomes separately. **Internal diagram.** Figure 3 shows how the receipt reconciles the outputs. **Limitations.** Eligibility depends on tool capability and valid dependency/export records.

## 6. Methodology and reuse design

### 6.1 Methodology

Qualify reference and monitors with known traces before DUT simulation. Run formal safety where supported. Execute directed combined traffic before coverage-directed random. Use actual protocol sampling order, reset episodes, finite per-test watchdogs, and independently generated response scripts.

### 6.2 Reuse design

A new case selects a configuration and composes library scenarios. Cases call a stable API and cannot replace checkers. Keep configuration paths, scenario templates, generator inputs and generated files in the retained workspace with source hashes and check/diff commands.

### 6.3 Coverage strategy

| Metric | Target | Evidence |
|---|---|---|
| Requirement and scenario obligations | 100% approved | Reviewed scope matrix, executed trials and qualified source-bound receipts |
| Legal functional and protocol bins | 100% approved | Qualified hit counts for each legal ID, plus distinct bin union |
| Assertion evidence | 100% applicable | Unbounded proof with non-vacuity or active reconciled simulation counters |
| Code families supported by the configured tool | 100% approved coverable per metric | Raw and eligible counts by family and by instance |
| Mutation | 100% of the approved non-equivalent fault set | Known-bad or mutant rejection receipts |

- Merge: union qualified coverage bins by configuration and stable bin identity, validating the exact contributor run IDs.
- Exclusions: record technical reason, proof or clause, alternative evidence and named approval. Keep the raw denominator available.
- Fast closure: target distinct holes after directed grading, favor formal covers for rare controls, and retain historical bug and fault tests.

### 6.4 Regression and branches

| Tier | Scope | Seeds | Time budget |
|---|---|---|---|
| Smoke | Mixed, aggregate and reset baseline | One fixed seed | 60 seconds per simulation case, provisional |
| Nightly | Admitted directed and baseline random | 16 random seeds | 120 seconds per simulation case, provisional |
| Full | Configuration pairs, directed, formal and mutants | 32 over selected behavior configs | 120 seconds per simulation case, formal budget pending pilot |

| Branch | Applies | Command or reason |
|---|---|---|
| RTL | Yes | Full runner from §4.7, candidate tool as recorded |
| Netlist | Conditional | Build and reuse block scenarios after approved synthesis technology and tool baseline; pending |
| Metastability | No | One specified shared clock and no internal synchronizer or crossing |

## 7. How to write a test

### 7.1 File template

```systemverilog
// Purpose: Combined reads, writes and backpressure under the approved baseline.
// Risk and requirements: High; REQ-FUNC-001 through REQ-FUNC-004; REQ-PERF-002.
// Configuration and preconditions: cfg_rd1_wr1, coordinated reset.
// Protocol flow: release reset, issue mixed single and fixed-read transfers,
// apply the endpoint schedule, then drain the scoreboard.
// Checks: acceptance, one AR per read, no speculation, data order, issue latency.
// Oracle: bridge_scoreboard plus the always-on bridge_checkers.
// Defect: lost pipelined address or speculative read.
// Replay: python sim/scripts/run_bridge.py --cfg cfg_rd1_wr1 --case t_bridge_mixed --seed 1 --run-id replay_001
// Waveform: capture mixed AHB/AXI port windows under the risk-ranked policy.
task automatic t_bridge_mixed(bridge_case tc);
  tc.schedule_mixed_traffic();
endtask
```

### 7.2 Build-time configuration

Case authors select the catalog ID and scenario configuration. They set no DUT force, source macro or private hierarchy dependency.

### 7.3 Environment API

| Call | Contract |
|---|---|
| `schedule_mixed_traffic()` | Compose the baseline mixed traffic and endpoint schedule. Always-on checking starts at reset release. |
| `schedule_prefix_end(trigger)` | Schedule either the documented pulse or local rejection. Apply the correct terminal-response owner oracle. |
| `schedule_reset(phase)` | Coordinate source and endpoint reset at the given phase and check flush and recovery. |

### 7.4 Rules for a test

1. Select the approved case and configuration using a single printed seed.
2. Express expected behavior through specification-derived records and active assertions.
3. Register every deliberate protocol violation with exact trigger, duration and approved scope.
4. Keep every test bounded and preserve its priority capture.

### 7.5 Worked example

Run the mixed scenario at the baseline. Wait on the first read's AR and delay its response. Follow the legal AHB address/data sequence with a write and independent AW/W stalls. The scoreboard checks order, write payload and response ownership. Assertions compare the actual qualified address edge and the eventual AR handshake to prevent speculation and enable the conditional latency check.

### 7.6 Running a test

Proposed after G1 implementation.
```sh
python sim/scripts/run_bridge.py --cfg cfg_rd1_wr1 --case t_bridge_mixed --seed 1 --run-id mixed_001
```

### 7.7 Review checklist

| Question | Evidence |
|---|---|
| Does each expected outcome cite an approved rule? | Header and vplan |
| Does the seed replay the exact scheduler choices? | Command and manifest |
| Are all five tagged checks runtime-executable? | Checker inventory |
| Are wait and reset modeled in their correct cycle phases? | Capture and monitor |
| Are deliberate violations scoped and reviewed? | Allowance record |
| Does the checker reject a relevant fault? | Qualification receipt |

### 7.8 Testcase structure, randomization and self-checking

Use one unsigned 32-bit seed for scenario generation. Replay with the same case, config and seed and the frozen inputs. Self-check every output at runtime against data generated before stimulus or a live property. The runner reconciles PASS with checked completion, rather than interpreting diagnostic output as an oracle.

## 8. How correctness is ensured

### 8.1 Oracles

| Oracle | Inputs and comparison | What it cannot detect |
|---|---|---|
| Reference plus runtime scoreboard | Scenario, sampled pins and expected per-beat/transaction records | Timing hazards outside recorded markers |
| Protocol and ordering checkers | Sampled AHB and AXI signals with spec timing and reset context | Behavior in unexercised traces |
| Formal property | Reviewed protocol assumptions and bounded model or unbounded proof as declared | Behaviors excluded by its assumptions and implementation model |

### 8.2 Qualification of the oracles

| Oracle | Required known answers and faults | Status |
|---|---|---|
| Predictor and queue comparator | Fixed and fallback write, several sizes, error and reset; injected lost beat, duplicate, wrong lane and early response | Planned, unmeasured |
| Protocol checkers | Legal hold, payload change under backpressure, no-speculation and deliberate reset/termination | Planned, unmeasured |

### 8.3 Allowance rule

Each allowed negative waveform identifies the protocol clause, exact cycle range, permitted check outcomes, named approver, and required recovery. Keep unrelated checkers active.

### 8.4 Pass rule

The runner requires successful checked completion, seed and source match, positive activity for applicable required checks, zero unexpected errors, and an empty scoreboard. Missing receipts or an unexplained hole gives no credit.

### 8.5 Evidence and reproducibility

Retain actual compiler/runtime inputs, commands, tool versions, logs, enabled-check counters, coverage, resource usage and named priority waveforms. Perform a new run directory replay against a retained source-bound reference.

### 8.6 Fail-before and pass-after

Regression candidates for BUG-001 through BUG-005 come from the [bug report](../bug_report.md). Qualify every new bug test on the failing baseline or a representative controlled fault, then verify the approved repaired design.

### 8.7 Residual risk

The single-clock block harness does not represent an actual multi-Manager integration and a two-state simulator cannot establish X propagation. Formal frontend and measurement eligibility remain to be resolved under G1.

### 8.8 Assertions and checkers

| Unit | Bind target | Requirement | Hit count | Disable |
|---|---|---|---|---|
| AHB checker | `m_ahb2axi_top` AHB pins | REQ-FUNC-002, REQ-ERR-001/002 | Acceptance/ERROR attempts and completions | Reset and scoped negative allowance only |
| AXI checker | `m_ahb2axi_top` AXI pins | REQ-FUNC-003/006/010 and PROTO-AXI4-A3 | Per-channel antecedent, valid/ready and WLAST completion | Reset and scoped negative allowance only |
| Termination and response checker | `m_ahb2axi_top` AHB extension, AHB response, AXI status pins | REQ-FUNC-007/009, REQ-PERF-002 | Termination occurrences, B receipts and completion | Reset ends prior epoch |

An unexercised checker or assertion is a gap with no coverage credit. Report failure where a required activity criterion applies to the checked case.

### 8.9 Scoreboard and reference model

| Scoreboard | Matching rule | End-of-test | Verdict |
|---|---|---|---|
| AHB | Reset epoch and order: pair observed addresses, data phases and response completions with expected accepted beats | No unmatched addresses or responses | Mismatch or lost association fails |
| AXI | Reset epoch and direction: match AW/AR per sequential expected transaction, W by write beat order, B/R by direction and ID | No pending expected or unexpected transactions | Wrong field, count, ID or ordering fails |

## 9. Test inventory

The approved [matrix](functional_matrix.md) defines the test order and requirement links.

| Test | Source | Result |
|---|---|---|
| `t_bridge_mixed` | Approved vplan and generated matrix | Not run: design issue |
| `t_bridge_aggregate` | Approved vplan and generated matrix | Not run: design issue |
| `t_bridge_attribute` | Approved vplan and generated matrix | Not run: design issue |
| `t_bridge_device` | Approved vplan and generated matrix | Not run: design issue |
| `t_bridge_reset` | Approved vplan and generated matrix | Not run: design issue |
| `t_bridge_stall` | Approved vplan and generated matrix | Not run: design issue |
| `t_bridge_reject_prefix` | Approved vplan and generated matrix | Not run: design issue |
| `t_bridge_preemption` | Approved vplan and generated matrix | Not run: design issue |
| `t_bridge_elaboration` | Approved vplan and generated matrix | Not run: design issue |
| `t_bridge_ids` | Approved vplan and generated matrix | Not run: design issue |
| `t_bridge_random` | Approved vplan and generated matrix | Not run: design issue |
| `t_bridge_split` | Approved vplan and generated matrix | Not run: design issue |
| `t_bridge_status` | Approved vplan and generated matrix | Not run: design issue |
| `t_bridge_authoring` | Approved vplan and generated matrix | Not run: design issue |
| `t_bridge_invalid_id` | Approved vplan and generated matrix | Not run: design issue |

## 10. Results

Not run: design issue. Historic focused checks are retained independently.

## 11. Coverage and assertion status

Not run: design issue. Targets are in §6.3.

## 12. Known gaps and inconsistencies

### 12.1 Inconsistencies between files

Not run: design issue. The vplan and the selected architecture must be reconciled with the executable filelist and scenario catalog after implementation.

### 12.2 Gaps of the method

The formal elaboration path and availability of four-state checks are pending qualification. The campaign workload and peak memory have not been measured.

## 13. Risks, open questions and recommendations

The design and verification leads review the final catalog, architecture assumptions, resource budget and tool capability. Keep the completion-edge handoff, early termination and split tests early in the campaign because faults can misattribute or lose bus transactions.

## 14. Approval

| Gate | Date | Reviewer | Disposition |
|---|---|---|---|
| G0 | 2026-12-17 | Project owner | Approved vplan v0.2. See [signoff.md](signoff.md). |
| G1 | 2026-12-17 | Project owner in this conversation | Approved design issue v0.1 and selected Option A. |

Reviewer checklist: confirm the pin-level boundary and legal configurations; independently sample the source of expected values; verify checker activation and queue-drain verdicts; review coverage denominators, exclusions and resource limits; and confirm that the proposed tools, replay commands and waveform scope fit the team's needs.

## Appendix A — Reproduction

Use §7.6 once the runner is implemented and follow the source-bound replay instructions in the simulation workspace. Prior scoped commands remain in the [verification report](../verification_report.md).
