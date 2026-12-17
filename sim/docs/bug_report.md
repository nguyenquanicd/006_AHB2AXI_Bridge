# AHB-to-AXI4 Bridge Bug Report

| Item | Value |
|---|---|
| Document | `sim/docs/bug_report.md` |
| IP | `m_ahb2axi_top`, repository baseline `b8a1ca338acdad9677c6bff2b55d5ea9d6985279` |
| Version | 0.6 |
| Date | 2026-12-17 |
| Status | Analysis for engineering decision |
| Author | Codex (GPT-6), AI-generated analysis |
| Revision 0.3 | Recorded the BUG-005 RTL fix, the Verilator regression evidence for BUG-002 through BUG-005, and the BUG-001 resolution with the new completion-edge handoff case 8. |
| Revision 0.4 | Added fresh focused re-verification evidence for BUG-001 through BUG-005. |
| Revision 0.5 | Normalized the recorded engineer decisions and statuses to the checker vocabulary. Engineer names, dates, and resolutions were preserved. |
| Revision 0.6 | Restored Nguyen Quan as the Engineer Confirmation entry for BUG-001 through BUG-005, which revision 0.5 had replaced with the proposed action. Kept the Closed status. |
| Companion documents | [Verification report](verification_report.md), [verification plan](00_plan/verification_plan.md) |

The engineer records the disposition and resolution in the last four decision rows.

## 1. Index

| Bug ID | Title | Severity | Classification | Proposed action | Engineer Confirmation | Status |
|---|---|---|---|---|---|---|
| BUG-001 | Advance notification for fixed-burst preemption is unspecified | High | Specification ambiguity | Update document | Nguyen Quan | Closed |
| BUG-002 | The first buffered write descriptor is misclassified as a continuation | High | RTL defect | Fix RTL | Nguyen Quan | Closed |
| BUG-003 | Pipelined address can disappear on the old response edge | High | RTL defect | Fix RTL | Nguyen Quan | Closed |
| BUG-004 | AXI burst waits for BRESP after its first W beat | High | RTL defect | Fix RTL | Nguyen Quan | Closed |
| BUG-005 | Misaligned SEQ stalls HREADY during buffered INCR4 | High | RTL defect | Fix RTL | Nguyen Quan | Closed |

## 3. Bugs

### BUG-001 Advance notification for fixed-burst preemption is unspecified

| Field | Value |
|---|---|
| ID | BUG-001 |
| Title | Advance notification for fixed-burst preemption is unspecified |
| Level | block |
| Found by | Specification review against Arm IHI 0033C §§3.6.2, 3.7 and 4.2 |
| Testcase | Planned `t_bridge_preemption`, baseline ID counts `(1,1)` |
| Seed | Not random |
| Log | No runtime log. Static review only. The conflicting requirements are at `spec/AHB2AXI_Bridge_Design_Specification.md:147` and `spec/AHB2AXI_Bridge_Design_Specification.md:292`. |
| Reproduction | From the bridge root, run `rg -n -e REQ-FUNC-009 -e i_ahb_hsel -e i_ahb_hready -e i_ahb_htrans -e "interconnect termination" spec/AHB2AXI_Bridge_Design_Specification.md` and compare AHB5 §§3.6.2 and 4.2. |
| Symptom | The pending old beat must carry aggregated B status, but the standard qualified next address phase becomes observable at the completion edge of that data phase. |
| Expected | REQ-FUNC-009 and the user clarification require draining the accepted prefix and returning the aggregated response on its pending final beat before completing it. |
| Root-cause analysis | The bridge port list at `spec/AHB2AXI_Bridge_Design_Specification.md:229` and handshake contract at `spec/AHB2AXI_Bridge_Design_Specification.md:292` define only the ordinary AHB address/control path. AHB5 §3.6.2 describes interconnect truncation but does not define advance notice. §4.2 qualifies sampling on HREADY high, which also completes the current data phase. |
| Evidence | Static comparison of the bridge port list and [AHB5 §§3.6.2 and 4.2](https://documentation-service.arm.com/static/6141bf0d674a052ae36ca811). No waveform has been captured. |
| Classification | Specification ambiguity |
| Confidence | FACT for the documented ports and qualification rule. The actual RTL behavior is unmeasured. |
| Severity | High. The missing contract prevents the checker from establishing original-Manager response ownership. |
| Proposed action | Update document. v0.2 §6.3 records the selected advance notification contract and timing. Validate with `t_bridge_preemption` using a partial INCR4 and injected SLVERR followed by another Manager's NONSEQ. |
| Conclusion | Treat a qualified NONSEQ as a new burst boundary. The current specification needs an explicit advance-notice or post-completion error contract before evaluating preemption. |
| Engineer Confirmation | Nguyen Quan |
| Engineer | Nguyen Quan |
| Date | 2026-12-17 |
| Resolution | Resolved by specification update. `spec/AHB2AXI_Bridge_Design_Specification.md` v0.2 adds the `i_ahb_burst_end` advance-termination input (port table, line 240), the §6.3 "Interconnect advance termination" contract and DEC-BURST-END-001. The interconnect pulses the input in the pending data phase of the last retained beat, independent of HREADY. The bridge suppresses early OKAY, drains the prefix as AXI singles and returns the combined B status on that original beat before the next Manager's NONSEQ is qualified. Local rejection instead completes on the rejected beat. A NONSEQ during capture without the pulse is outside this contract. Validation is `tb_bridge_burst_end` in `sim/runs/rtl_burst_end_verilator_07` (Verilator 5.050, 9 of 9 cases met for baseline and modified RTL), standing in for the planned `t_bridge_preemption`. Case 7 `manager_handoff` (partial INCR4, injected SLVERR, then a new Manager's NONSEQ after 3 idle cycles) passes `terminal_status_on_original_beat`, `two_cycle_error_shape`, `new_manager_independent_okay` and `new_manager_one_axi_single`. Case 8 `edge_handoff`, added 2026-12-17, drives the new Manager's Device-nE NONSEQ with the pulse and holds it through the stall. It is therefore sampled on the completion edge of the original beat. It passes `terminal_status_on_original_beat` after the two-cycle ERROR, `no_new_aw_before_completion_edge`, `edge_handoff_independent_okay`, `edge_handoff_one_axi_single` and the AW/W address and data order checks. The baseline snapshot fails case 8 at `terminal_data_phase_held`, as it does case 7. Cases 1–3 cover OKAY, error and first-beat termination. |
| Status | Closed |

### BUG-002 The first buffered write descriptor is misclassified as a continuation

| Field | Value |
|---|---|
| ID | BUG-002 |
| Title | The first buffered write descriptor is misclassified as a continuation |
| Level | block |
| Found by | Verilator directed full-burst case |
| Testcase | `tb_bridge_burst_end` case 0, ID counts `(1,1)` |
| Seed | 0 |
| Log | `sim/runs/rtl_burst_end_verilator_02/baseline/full_burst/run.log:8`, first FAIL `aw_length` at 85 ns. |
| Reproduction | Run `sim/scripts/run_burst_end.py` with the recorded argv in the Verilator run's comparison.json. The original baseline should issue a single during the full burst case. |
| Symptom | Eligible INCR4 enters AXI singles instead of issuing a matching AXI burst. |
| Expected | REQ-FUNC-005 in specification v0.2 requires a matching AXI burst after capture of all four beats. |
| Root-cause analysis | The task-start file `sim/snapshots/pre_early_end_rtl/m_ahb2axi_ctrl.sv:513` treated any queued NONSEQ as a stop, including the initial descriptor while the FSM was still in IDLE. The sequential fallback latch preserved that false stop when entering capture. |
| Evidence | `sim/runs/rtl_burst_end_verilator_02/modified/full_burst/bridge_burst_end.vcd`, 55–95 ns. `w_cap_stop` was high while the first NONSEQ was at the queue head in IDLE. |
| Classification | RTL defect |
| Confidence | FACT |
| Severity | High. Legal fixed writes can miss their required burst mapping. |
| Proposed action | Fix RTL. Qualify continuation validation with WR_CAPTURE and preserve only an actual termination event across first-command capture. Repeat cases 0 and 4. |
| Conclusion | The first descriptor starts capture. Testing it as a continuation causes false fallback. |
| Engineer Confirmation | Nguyen Quan |
| Engineer | Nguyen Quan |
| Date | 2026-12-17 |
| Resolution | Fixed in `rtl/m_ahb2axi_ctrl.sv`: continuation validation is qualified with WR_CAPTURE. Regression `sim/runs/rtl_burst_end_verilator_06` (Verilator 5.050, `run_burst_end.py --verilator`): cases 0 `full_burst` and 4 `pulse_on_final_beat` pass with AWLEN=3; comparison.json met for all 8 cases. Fail-before: rtl_burst_end_verilator_02/baseline/full_burst/run.log:8. Pass-after: rtl_burst_end_reverify_02/modified/full_burst/run.log. RTL commit: 97cfbe7. |
| Status | Closed |


### BUG-004 AXI burst waits for BRESP after its first W beat

| Field | Value |
|---|---|
| ID | BUG-004 |
| Title | AXI burst waits for BRESP after its first W beat |
| Level | block |
| Found by | Verilator full-burst regression after command capture repair |
| Testcase | `tb_bridge_burst_end` case 0, ID counts `(1,1)` |
| Seed | 0 |
| Log | `sim/runs/rtl_burst_end_verilator_03/modified/full_burst/run.log:14`, first FAIL `one_terminal_response` at 940 ns. |
| Reproduction | Use the recorded compile/run argv in the Verilator 03 comparison.json. An eligible INCR4 issues AWLEN=3 and accepts its first W beat. |
| Symptom | WVALID drops after the first data handshake, where WLAST is low. The endpoint waits for the remaining data and never issues B. |
| Expected | REQ-FUNC-005/006 require all four data beats and a WLAST on the fourth. The BFM issues B after accepting WLAST. |
| Root-cause analysis | `sim/snapshots/pre_early_end_rtl/m_ahb2axi_ctrl.sv:636` advances from WR_BURST to WR_BBURST on any W handshake. The response-wait state has no logic to send the remaining W beats. |
| Evidence | `sim/runs/rtl_burst_end_verilator_03/modified/full_burst/bridge_burst_end.vcd`, 125–145 ns. AWLEN is 3 at AW, followed by one W handshake with WLAST low and the transition to WR_BBURST. |
| Classification | RTL defect |
| Confidence | FACT |
| Severity | High. The original AHB data phase remains pending indefinitely under compliant endpoint behavior. |
| Proposed action | Fix RTL. Gate the write-burst to response transition on a final W handshake or recorded data completion. Repeat the full INCR4 case and check every W beat and terminal AHB response. |
| Conclusion | The existing burst state must issue all W beats before it can wait for B. |
| Engineer Confirmation | Nguyen Quan |
| Engineer | Nguyen Quan |
| Date | 2026-12-17 |
| Resolution | Fixed in `rtl/m_ahb2axi_ctrl.sv`: WR_BURST leaves for WR_BBURST only on the WLAST handshake. Regression `sim/runs/rtl_burst_end_verilator_06`: case 0 `full_burst` passes four W beats, `wlast_position` and `one_terminal_response`; comparison.json met for all 8 cases. Fail-before: rtl_burst_end_verilator_03/modified/full_burst/run.log:14. Pass-after: rtl_burst_end_reverify_02/modified/full_burst/run.log. RTL commit: 97cfbe7. |
| Status | Closed |

### BUG-003 Pipelined address can disappear on the old response edge

| Field | Value |
|---|---|
| ID | BUG-003 |
| Title | Pipelined address can disappear on the old response edge |
| Level | block |
| Found by | Directed preemption trace and AHB phase source review |
| Testcase | `tb_bridge_burst_end` case 2, ID counts `(1,1)` |
| Seed | 0 |
| Log | `sim/runs/rtl_burst_end_iverilog_01/case2.log:5`, first FAIL `terminal_data_phase_held` at 65 ns. |
| Reproduction | Compare case 2 before and after the AHB address-valid ordering repair. Observe HREADY, the second SEQ and the AHB request-valid signal on the first write completion edge. |
| Symptom | The next address appears accepted at HREADY high but is omitted internally when the old data phase also completes. |
| Expected | REQ-FUNC-001/002 preserve each qualified request and maintain the address/data phase association. |
| Root-cause analysis | `sim/snapshots/pre_early_end_rtl/m_ahb2axi_ahb_if.sv:87` calculates request-valid from response-ready before the combinational block calculates response-ready for the current cycle at line 97. |
| Evidence | Compare the request-valid ordering in the frozen baseline with the second-address accept and two distinct AXI write beats in the modified prefix-error case. |
| Classification | RTL defect |
| Confidence | FACT for the procedural dependency. |
| Severity | High. A lost address leaves the subsequent data phase unavailable for preemption. |
| Proposed action | Fix RTL. Calculate address validity after response readiness. Compare the baseline and modified case 2, checking both AXI writes. |
| Conclusion | Address acceptance and prior-response completion are legal on the same edge. The old procedural order could drop the new address. |
| Engineer Confirmation | Nguyen Quan |
| Engineer | Nguyen Quan |
| Date | 2026-12-17 |
| Resolution | Fixed in `rtl/m_ahb2axi_ahb_if.sv`: request-valid is computed after response-ready. Regression `sim/runs/rtl_burst_end_verilator_06`: case 2 `prefix_error` passes `terminal_data_phase_held` with two distinct AXI writes; comparison.json met for all 8 cases. Fail-before: rtl_burst_end_iverilog_01/case2.log:5. Pass-after: rtl_burst_end_reverify_02/modified/prefix_error/run.log. RTL commit: 97cfbe7. |
| Status | Closed |

### BUG-005 Misaligned SEQ stalls HREADY during buffered INCR4

| Field | Value |
|---|---|
| ID | BUG-005 |
| Title | Misaligned SEQ stalls HREADY during buffered INCR4 |
| Level | block |
| Found by | Directed Verilator 5.050 replay of the static rule-review finding |
| Testcase | `tb_hready_local_reject` with `+MISALIGN`, default ID counts `(1,1)`. The aligned control runs on the same compiled RTL. |
| Seed | 0, directed |
| Log | [First failing check](../runs/bug005_hready_repro/evidence/misaligned_seq/run.log) at `sim/runs/bug005_hready_repro/evidence/misaligned_seq/run.log:6`. [Aligned control](../runs/bug005_hready_repro/evidence/aligned_control/run.log) passed at 215 ns. |
| Reproduction | From the bridge root run `python sim/runs/bug005_hready_repro/replay.py C:/Users/PC/Tools/msys64/ucrt64/bin sim/runs/bug005_replay_01` with a fresh output directory. The BFM feeds HREADYOUT back to HREADY, keeps AWREADY/WREADY high, and holds the third address stable during the stall. [Executed commands and source hashes](../runs/bug005_hready_repro/evidence/commands.json). |
| Symptom | The bridge accepts word addresses `0x100` and `0x104` at 45 ns and 55 ns. The Manager presents misaligned SEQ address `0x109` at 60 ns with `i_ahb_burst_end=0`. The bench observes 32 stalled cycles. At its 375 ns watchdog, HREADY and HRESP are both 0 and AW/W/B handshake counts are all 0. The watchdog is a test observation bound. |
| Expected | REQ-FUNC-009 and REQ-ERR-002 in `spec/AHB2AXI_Bridge_Design_Specification.md:147` and `:153` require the two accepted writes to drain as ordered AXI singles, no AXI request for `0x109`, and two-cycle AHB ERROR on the rejected beat. The aligned control uses `0x108` as the third address and completes one normal four-beat AXI burst. |
| Root-cause analysis | The controller detects the invalid address but disables admission with `~w_input_err` in WR_CAPTURE at `rtl/m_ahb2axi_ctrl.sv:580`. The AHB adapter then holds HREADYOUT low for the selected non-idle address at `rtl/m_ahb2axi_ahb_if.sv:102`. The controller's local termination predicate at `rtl/m_ahb2axi_ctrl.sv:431` requires that same feedback HREADY to be high. The queued-descriptor stop at line 517 cannot fire for an address that never handshakes. Both accepted beats remain buffered. |
| Evidence | [Negative VCD](../runs/bug005_hready_repro/evidence/misaligned_seq/hready_local_reject.vcd), 85–370 ns. The trace shows WR_CAPTURE, address and data counts both 2, `w_input_err=1`, and `w_req_ready`, `w_req_hs`, `w_burst_term`, `w_cap_stop` all 0. [Trace check](../runs/bug005_hready_repro/evidence/waveform_check.log) verified 58 timestamps in this interval. |
| Classification | RTL defect |
| Confidence | FACT. Pin-level negative outcome, passing aligned control and captured internal signals agree with the RTL path. |
| Severity | High. With ordinary HREADY feedback, the stall blocks AHB progress and prevents accepted writes from reaching the AXI endpoint. |
| Proposed action | Fix RTL. Break the circular dependency between local rejection and request admission without accepting an unqualified address. Rerun the same negative test unchanged and require two ordered AXI singles and two-cycle ERROR on the rejected beat. Keep the aligned control and the explicit burst-end tests passing. |
| Conclusion | Verilator reproduced a local-rejection deadlock with two accepted write beats still buffered. The change case is open for engineering disposition. |
| Engineer Confirmation | Nguyen Quan |
| Engineer | Nguyen Quan |
| Date | 2026-12-17 |
| Resolution | Fixed in `rtl/m_ahb2axi_ctrl.sv`. (1) WR_CAPTURE admits a qualified invalid SEQ write as a non-stored descriptor, removing `~w_input_err` from request admission. (2) `w_burst_term` is reduced to the explicit `i_ahb_burst_end` term, removing the HREADY-dependent local-rejection term and its loop through early OKAY and HREADYOUT. (3) The rejected descriptor at the capture-queue head stops capture and sets `reg_burst_local_rej`. The accepted prefix, already early-acknowledged, drains as ordered AXI singles. WR_B then returns to IDLE without posting a prefix response. The rejected descriptor takes ENUM_ST_LOCAL and returns the two-cycle ERROR, per DEC-BURST-END-001. Regression on Verilator 5.050: `sim/runs/bug005_fix_verilator_01`, with the unchanged `tb_hready_local_reject`. `misaligned_seq` passes with 2 AW, 2 W and 2 B. The rejected data phase ends with a two-cycle ERROR at 245 ns. `aligned_control` passes with one AWLEN=3 burst. The replay script exits 1 by design because it expects the defect. `sim/runs/rtl_burst_end_verilator_06`: all 8 burst-end cases pass. `verilator --lint-only -Wall` gives the same 30 pre-existing FIFO-pin warnings as before the fix and no new warnings. Fail-before: bug005_hready_repro/evidence/misaligned_seq/run.log:6. Pass-after: bug005_hready_reverify_01/misaligned_seq/run.log. RTL commit: 97cfbe7. |
| Status | Closed |

## 4. Focused re-verification, 2026-12-17

Rebuilt the current RTL and testbenches using Verilator 5.050 at default ID counts `(1,1)`, seed 0. The burst regression passed all nine cases on the current RTL. The saved baseline passed reset and reproduced the eight expected case failures. The local-rejection regression passed both cases on the current RTL. The saved fail-before waveform and log for BUG-005 remain in the original reproduction bundle.

| Bug | Fresh result | Evidence |
|---|---|---|
| BUG-001 | PASS. The terminating beat received the accumulated ERROR and the next Manager received an independent OKAY. Tested both delayed and completion-edge handoff. | [Completion-edge run](../runs/rtl_burst_end_reverify_02/modified/edge_handoff/run.log), [delayed handoff](../runs/rtl_burst_end_reverify_02/modified/manager_handoff/run.log) |
| BUG-002 | PASS. An eligible full INCR4 issued one AXI burst with AWLEN=3. The final-beat pulse case also retained full-burst mapping. | [Full burst](../runs/rtl_burst_end_reverify_02/modified/full_burst/run.log), [final-beat pulse](../runs/rtl_burst_end_reverify_02/modified/pulse_on_final_beat/run.log) |
| BUG-003 | PASS. The pipelined address was retained, and the prefix error case drained two distinct writes in order before the terminal response. | [Prefix error](../runs/rtl_burst_end_reverify_02/modified/prefix_error/run.log) |
| BUG-004 | PASS. Four W beats completed, WLAST marked the fourth beat, and the terminal response followed B. | [Full burst](../runs/rtl_burst_end_reverify_02/modified/full_burst/run.log) |
| BUG-005 | PASS. The invalid SEQ at 0x109 generated no AXI request. Two singles at 0x100 and 0x104 drained before ERROR at 235 ns with HREADY low and 245 ns with HREADY high. The aligned control also passed. | [Misaligned run](../runs/bug005_hready_reverify_01/misaligned_seq/run.log), [sampled waveform evidence](../runs/bug005_hready_reverify_01/waveform_check.log), [aligned control](../runs/bug005_hready_reverify_01/aligned_control/run.log) |

The burst suite was rebuilt a second time because its testbench file changed during the first rerun. Source hashes and all 18 baseline/current VCD files were checked for the final run. Both simulator subprocesses in the local-rejection replay exited 0 and printed PASS. Its historical wrapper returned 1 because its success condition is reproducing the former failure. [Burst comparison](../runs/rtl_burst_end_reverify_02/comparison.json), [local-rejection commands and hashes](../runs/bug005_hready_reverify_01/commands.json).

At the time of the focused rerun, the bug-report schema checker rejected the original engineer-confirmation and status labels. Revision 0.5 normalized those labels using the existing decisions and preserved the engineer names, dates, and resolutions. This focused rerun establishes the listed bug behavior at the tested configuration. Full block coverage remains unmeasured.
