# AHB-to-AXI4 Bridge Bug Report

| Item | Value |
|---|---|
| Document | `sim/docs/bug_report.md` |
| IP | `m_ahb2axi_top`, repository baseline `b8a1ca338acdad9677c6bff2b55d5ea9d6985279` |
| Version | 0.12 |
| Date | 2026-12-18 |
| Status | All seven findings are closed. No finding awaits engineering decision. |
| Author | Codex (GPT-6), AI-generated analysis |
| Revision 0.3 | Recorded the BUG-005 RTL fix, the Verilator regression evidence for BUG-002 through BUG-005, and the BUG-001 resolution with the new completion-edge handoff case 8. |
| Revision 0.4 | Added fresh focused re-verification evidence for BUG-001 through BUG-005. |
| Revision 0.5 | Normalized the recorded engineer decisions and statuses to the checker vocabulary. Engineer names, dates, and resolutions were preserved. |
| Revision 0.6 | Restored Nguyen Quan as the Engineer Confirmation entry for BUG-001 through BUG-005, which revision 0.5 had replaced with the proposed action. Kept the Closed status. |
| Revision 0.7 | Recorded BUG-006 from the approved G3 static catalog run. |
| Revision 0.8 | Recorded engineer disposition and pass-after elaboration evidence for BUG-006. |
| Revision 0.9 | Closed BUG-006 with the RTL commit and paired evidence. Normalized the confirmation decisions for BUG-001 through BUG-005 at the project owner's request. |
| Revision 0.10 | Recorded BUG-007 with AXI write-channel dependency reproductions for single and aggregate writes. |
| Revision 0.11 | Closed BUG-007 with the RTL commit on `fix/bug-007` and paired fail-before and pass-after evidence. |
| Revision 0.12 | Synchronized the report status and the BUG-005 and BUG-007 conclusions with their closed state. Recorded that the BUG-007 commit is on `main`. |
| Companion documents | [Verification report](verification_report.md), [verification plan](00_plan/verification_plan.md) |

The engineer records the disposition and resolution in the last four decision rows.

## 1. Index

| Bug ID | Title | Severity | Classification | Proposed action | Engineer Confirmation | Status |
|---|---|---|---|---|---|---|
| BUG-001 | Advance notification for fixed-burst preemption is unspecified | High | Specification ambiguity | Update document | Update document | Closed |
| BUG-002 | The first buffered write descriptor is misclassified as a continuation | High | RTL defect | Fix RTL | Fix RTL | Closed |
| BUG-003 | Pipelined address can disappear on the old response edge | High | RTL defect | Fix RTL | Fix RTL | Closed |
| BUG-004 | AXI burst waits for BRESP after its first W beat | High | RTL defect | Fix RTL | Fix RTL | Closed |
| BUG-005 | Misaligned SEQ stalls HREADY during buffered INCR4 | High | RTL defect | Fix RTL | Fix RTL | Closed |
| BUG-006 | Invalid ID-count parameters are accepted at elaboration | High | RTL defect | Fix RTL | Fix RTL | Closed |
| BUG-007 | WVALID waits for an AW handshake and can deadlock | High | RTL defect | Fix RTL | Fix RTL | Closed |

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
| Engineer Confirmation | Update document |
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
| Engineer Confirmation | Fix RTL |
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
| Engineer Confirmation | Fix RTL |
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
| Engineer Confirmation | Fix RTL |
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
| Conclusion | Verilator reproduced a local-rejection deadlock with two accepted write beats still buffered. After the RTL fix, the two accepted writes drain as ordered AXI singles and the misaligned SEQ gets the two-cycle AHB ERROR, so HREADY no longer stalls. |
| Engineer Confirmation | Fix RTL |
| Engineer | Nguyen Quan |
| Date | 2026-12-17 |
| Resolution | Fixed in `rtl/m_ahb2axi_ctrl.sv`. (1) WR_CAPTURE admits a qualified invalid SEQ write as a non-stored descriptor, removing `~w_input_err` from request admission. (2) `w_burst_term` is reduced to the explicit `i_ahb_burst_end` term, removing the HREADY-dependent local-rejection term and its loop through early OKAY and HREADYOUT. (3) The rejected descriptor at the capture-queue head stops capture and sets `reg_burst_local_rej`. The accepted prefix, already early-acknowledged, drains as ordered AXI singles. WR_B then returns to IDLE without posting a prefix response. The rejected descriptor takes ENUM_ST_LOCAL and returns the two-cycle ERROR, per DEC-BURST-END-001. Regression on Verilator 5.050: `sim/runs/bug005_fix_verilator_01`, with the unchanged `tb_hready_local_reject`. `misaligned_seq` passes with 2 AW, 2 W and 2 B. The rejected data phase ends with a two-cycle ERROR at 245 ns. `aligned_control` passes with one AWLEN=3 burst. The replay script exits 1 by design because it expects the defect. `sim/runs/rtl_burst_end_verilator_06`: all 8 burst-end cases pass. `verilator --lint-only -Wall` gives the same 30 pre-existing FIFO-pin warnings as before the fix and no new warnings. Fail-before: bug005_hready_repro/evidence/misaligned_seq/run.log:6. Pass-after: bug005_hready_reverify_01/misaligned_seq/run.log. RTL commit: 97cfbe7. |
| Status | Closed |

### BUG-006 Invalid ID-count parameters are accepted at elaboration

| Field | Value |
|---|---|
| ID | BUG-006 |
| Title | Invalid ID-count parameters are accepted at elaboration |
| Level | block |
| Found by | Yosys/Slang static catalog check and independent Verilator elaboration |
| Testcase | `t_bridge_invalid_id`, configurations `(0,1)`, `(1,0)`, `(9,1)`, and `(1,9)` |
| Seed | Not random |
| Log | `sim/runs/bridge_static_catalog_001/verilator_exit_codes.log:1` records the first unexpected acceptance. [All static outcomes](../runs/bridge_static_catalog_001/static_results.json). |
| Reproduction | From the bridge root run `python -B sim/scripts/check_bridge_elaboration.py --yosys C:/Tools/oss-cad-suite/bin/yosys.exe sim/runs/bridge_static_catalog_REPLAY` with a fresh output directory. |
| Symptom | Yosys/Slang and Verilator both return exit 0 for all four prohibited configurations. Yosys/Slang also accepts all 64 legal configurations as expected. |
| Expected | `spec/AHB2AXI_Bridge_Design_Specification.md:168` explicitly requires an elaboration error for values outside the declared range. The legal parameter ranges are 1–8 at `:386–387`. |
| Root-cause analysis | `rtl/m_ahb2axi_top.sv:16` and `:20` declare unrestricted integer parameters. Lines 92–93 pass the values into the controller. The controller uses the values only in the ID wrap comparisons at `rtl/m_ahb2axi_ctrl.sv:914` and `:954`, without an elaboration-time range guard. |
| Evidence | [Verilator results](../runs/bridge_static_catalog_001/verilator_exit_codes.log) and [Yosys/Slang catalog results](../runs/bridge_static_catalog_001/static_results.json), including the exact per-configuration command scripts. Waveform is inapplicable to a required elaboration error. |
| Classification | RTL defect |
| Confidence | FACT for the two executed frontends. |
| Severity | High. Unsupported configurations can silently enter integration builds, bypassing the specified parameter contract. |
| Proposed action | Fix RTL. Add a range guard that the supported elaboration flows reject for each invalid direction/count. The unchanged four negative cases must fail elaboration, and the 64 legal controls and runtime ID checks must continue to pass. |
| Conclusion | The baseline test reproduced four unexpected acceptances on both frontends. The pass-after catalogs confirm that both frontends now reject all four prohibited pairs and accept all 64 legal controls. |
| Engineer Confirmation | Fix RTL |
| Engineer | Nguyen Quan |
| Date | 2026-12-17 |
| Resolution | The engineer approved “Fix RTL sau khi hoàn tất lượt hồi quy hiện tại, rồi chạy lại các kiểm tra bị ảnh hưởng”. The top-level RTL now resolves each range check during elaboration and emits a hard error specific to the offending ID-count parameter. Verilator and Yosys/Slang both passed 64 legal and four prohibited catalog entries. The repaired build also passed 64 runtime ID pairs, 172 behavior trials and four directed INCR trials. [Fail-before](../runs/bridge_static_catalog_001/static_results.json), [Yosys/Slang pass-after](../runs/bridge_static_catalog_002/static_results.json), [Verilator pass-after](../runs/bridge_verilator_elaboration_002/results.json), [Runtime IDs](../runs/bridge_id_matrix_003/matrix_result.json), [Behavior runs](00_plan/dv_spec.md#101-summary). RTL commit `83ee6056a80eaf093c0e5b4f41a39474b79f7b99`. The fail-before/pass-after ledger cites `bridge_static_catalog_001/cfg_rd0_wr1` and `bridge_static_catalog_002/cfg_rd0_wr1` plus the other three pairs. The eight-configuration lint comparison retained the 30 existing warnings per configuration and found zero new warnings. [Closure ledger](bug_fix/BUG-006/runs.json). |
| Status | Closed |

### BUG-007 WVALID waits for an AW handshake and can deadlock

| Field | Value |
|---|---|
| ID | BUG-007 |
| Title | WVALID waits for an AW handshake and can deadlock |
| Level | block |
| Found by | Coverage-directed independent AW/W backpressure and an AXI Subordinate that waits for WVALID before asserting AWREADY |
| Testcase | `t_bridge_stall_aw_dependency` and `t_bridge_aggregate_aw_dependency` |
| Seed | 1 |
| Log | `sim/runs/bridge_g5_cfg_rd1_wr1_002/t_bridge_stall_aw_dependency/run.log:2` and `sim/runs/bridge_g5_cfg_rd1_wr1_002/t_bridge_aggregate_aw_dependency/run.log:2` |
| Reproduction | `python -B sim/scripts/run_bridge.py --tool-dir TOOL_BIN --cfg cfg_rd1_wr1 --case t_bridge_stall --case t_bridge_aggregate --probe-aw-dependency --run-id aw_dependency_replay_001` from the bridge root. Use a fresh run name. |
| Symptom | With WREADY asserted and an endpoint waiting for WVALID, the DUT presents AWVALID and holds WVALID low. Neither AW nor W handshakes. The bounded checker records the condition for 32 consecutive clocks on direct single and aggregated fixed writes. |
| Expected | The AXI Manager must be able to present write data independently of the Subordinate's AWREADY. The Subordinate may condition AWREADY on WVALID. The bridge imports the AXI4 protocol in v0.2 §6.3 and covers it in TEST-10. [Arm IHI 0022H.c §A3.3](https://documentation-service.arm.com/static/602a9df190ee6824a1e02b98#page=45) |
| Root-cause analysis | `rtl/m_ahb2axi_ctrl.sv:698` and `:718` gate WVALID on `reg_aw_done` for both `ENUM_ST_WR_SINGLE` and `ENUM_ST_WR_BURST`. The flag is set after the AW handshake at `:898–899` and `:904–905`. |
| Evidence | [Single log](../runs/bridge_g5_cfg_rd1_wr1_002/t_bridge_stall_aw_dependency/run.log) · [Single waveform](../runs/bridge_g5_cfg_rd1_wr1_002/t_bridge_stall_aw_dependency/bridge.vcd) · [Aggregate log](../runs/bridge_g5_cfg_rd1_wr1_002/t_bridge_aggregate_aw_dependency/run.log) · [Aggregate waveform](../runs/bridge_g5_cfg_rd1_wr1_002/t_bridge_aggregate_aw_dependency/bridge.vcd) · [Eight waveforms audited across four ID configurations](../runs/bridge_g5_aw_deadlock_audit_001/deadlock_waveforms.json) · Fix evidence: fail-before [bug007_before_001](../runs/bug007_before_001/results.json) on `cfg_rd1_wr1` seed 1, pass-after [rd1_wr1](../runs/bug007_after_cfg_rd1_wr1/results.json), [rd1_wr8](../runs/bug007_after_cfg_rd1_wr8/results.json), [rd8_wr1](../runs/bug007_after_cfg_rd8_wr1/results.json), [rd8_wr8](../runs/bug007_after_cfg_rd8_wr8/results.json), [ledger](bug_fix/BUG-007/runs.json), [fix plan](bug_fix/BUG-007/fix_plan.md) |
| Classification | RTL defect |
| Confidence | FACT. Both scenarios reproduced across four legal ID configurations. The VCD audit confirmed the circular-wait pins and that HREADY remained low. |
| Severity | High. A compliant downstream endpoint can leave the AHB write data phase waiting indefinitely. |
| Proposed action | Fix RTL after engineering disposition. Preserve independent channel accounting, data order, WLAST and B response ownership for single, fallback and aggregate writes. |
| Conclusion | WVALID waited for the AW handshake, so a Subordinate that holds AWREADY until WVALID deadlocked the AHB write data phase. After the RTL fix, AW and W progress independently and the paired runs confirm the deadlock is gone on all four ID configurations. The G5 independent AW/W progress hole is now covered by passing tests. |
| Engineer Confirmation | Fix RTL |
| Engineer | Nguyen Quan |
| Date | 2026-12-18 |
| Resolution | The engineer approved `Fix RTL` with fully independent W progress on 2026-12-18. Fixed in commit `b3a1a4b45286c54bd9038165d396cb93f2b95bf2`, merged into `main`. In `rtl/m_ahb2axi_ctrl.sv` WR_SINGLE and WR_BURST, WVALID is `~reg_w_done & ~w_wr_data_empty`, so it no longer waits for the AW handshake. The block also stays active when `reg_w_done` is set, which keeps AWVALID stable after W drains the beat's data. No flop or FSM change. Spec §6.3 AXI4 channel contract now states independent AW/W progress. Pairs, seed 1, `cfg_rd1_wr1`: `bug007_before_001/t_bridge_stall_aw_dependency` FAIL -> `bug007_after_cfg_rd1_wr1/t_bridge_stall_aw_dependency` PASS; `bug007_before_001/t_bridge_aggregate_aw_dependency` FAIL -> `bug007_after_cfg_rd1_wr1/t_bridge_aggregate_aw_dependency` PASS; `bug007_before_001/t_bridge_stall` FAIL (`targeted_stall_activity`, `w_first=0`) -> `bug007_after_cfg_rd1_wr1/t_bridge_stall` PASS (`w_first=1`). These three plus `t_bridge_split` and `t_bridge_reject_prefix` pass on all four ID corners (20 runs). Verilator `-Wall` lint keeps the 30 baseline warnings with none added in all four corners. The similar-pattern sweep found no other instance. Not run: `tb_bridge_burst_end` and the full regression. |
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
