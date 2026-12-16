# AHB-to-AXI4 bridge verification plan

## 1. Identification and approval

Block-level draft for G0. The boundary is `m_ahb2axi_top`, including synchronous buffering, the AHB5 Subordinate and AXI4 Manager interfaces, and `i_ahb_burst_end`. The sources are bridge specification v0.2, Arm IHI 0033C and Arm IHI 0022H.c. See the [verification report](../verification_report.md) for baseline pinning and [signoff.md](signoff.md) for gate status.

## 2. Configuration scope

| Scope group | Proposed coverage |
|---|---|
| CFG-BEHAVIOR | Full baseline `(1,1)`. Repeat interaction, reset and boundary cases on `(1,8)`, `(8,1)` and `(8,8)`. |
| CFG-ID-ALL | Exercise both directions beyond one complete rotation in each of the 64 read/write ID-count pairs from 1 through 8. |
| CFG-STATIC | Check the fixed interface, reset, clock and register topology. Test count 0 and 9 per direction with a valid companion count. |

Expand groups into concrete configurations and reconcile normal, boundary, error, recovery, reset, backpressure and concurrency dimensions before freezing the contract. Scope the approved defensive 4 KiB split and attribute-variation allowances to their negative scenarios. External reset generation, system timing, technology mapping and CDC are outside this block's implementation scope. Check interface restrictions for excluded protocol features such as parity, exclusives and USER sidebands.

## 3. Features, methods and functional matrix

Use formal with simulation for acceptance, non-speculative reads, ordering, page bounds, reset, status mapping and handshake control. Formal examines control interleavings. Simulation checks activation and compares the observed stream with an independent transaction model. Use simulation for datapath, byte lanes, burst forms, memory attributes, configuration behavior and conditional timing. Use elaboration/source review for static topology and authoring independence. The method, scenario, check and bin per obligation are in the [vplan](vplan.csv). The generated [function-to-test matrix](functional_matrix.md#function-to-test-matrix) maps requirements to combined and dedicated tests.

## 4. Failure modes

The vplan links every scenario to a failure-mode ID. Prioritize early, dropped or duplicate issue, incorrect address or byte lanes, AHB completion before AXI status is known, lost nonterminal B errors, stale state after reset, and assigning the old Manager's error to the new Manager. For local rejection, check that the rejected transfer carries ERROR after its accepted prefix drains. Interconnect preemption uses the explicit pulse defined in v0.2 §6.3.

## 5. Environment and always-on oracles

The architecture choice follows G0 and is a G1 deliverable. The project inventory found a local SystemVerilog testbench and no qualified protocol VIP manifest. Specify independent AHB and AXI observation, a specification-derived end-to-end predictor, protocol/ordering assertions and end-of-test drain checks. Keep applicable checkers active across the suite. Qualify them with known answers and injected faults. Use the available Verilator baseline subject to tool review. Begin with one job and record reviewed resource limits before executing.

## 6. Test plan

### 6.1 Planned checkpoint inventory

Use the following test-local checkpoint numbers with the test IDs and the requirement links in the [vplan](vplan.csv). A simulation checkpoint is an active runtime check. Static rows use elaboration or review evidence.

| Test suffix after `t_bridge_` | Planned checkpoints |
|---|---|
| mixed | 01 qualified acceptance, 02 exactly one AR per accepted read, 03 no speculative AR, 04 AXI single mapping, 05 response/data ordering, 06 conditional request latency |
| aggregate | 01 no burst AW before full capture, 02 matching address/size/length/type, 03 WDATA/WSTRB correspondence, 04 WLAST position, 05 terminal completion after BRESP, 06 conditional acceptance cadence |
| attribute | 01 detect attribute change, 02 single AW per beat, 03 per-beat address attributes, 04 data/lane ordering, 05 all B statuses reach terminal result |
| device | 01 one AW per beat, 02 size preservation, 03 one W with WLAST per AW, 04 wait for final-destination B, 05 conditional per-beat AW bound |
| reset | 01 shared-clock acceptance, 02 specified reset responses, 03 outgoing VALID cleared, 04 in-flight state discarded, 05 first post-reset transfer completes without stale response |
| stall | 01 no unqualified address acceptance, 02 AW stable, 03 W stable, 04 AR stable, 05 no completion before withheld response, 06 completion after response resumes |
| reject_prefix | 01 no AXI issue for rejected beat, 02 captured unissued prefix drains as singles, 03 order, 04 no repeat issue, 05 wait for all B responses before terminal ERROR |
| random | 01 legal acceptance, 02 AR correspondence, 03 payload and lane integrity, 04 ordered response, 05 empty scoreboards |
| split | 01 scoped AHB boundary deviation, 02 AXI page bounds, 03 sub-burst order/count, 04 WLAST per sub-burst, 05 aggregated B status |
| status | 01 R-to-AHB mapping, 02 B-to-AHB mapping, 03 first ERROR cycle extends transfer, 04 second ERROR cycle completes, 05 following transfer receives its own result |
| ids | 01 read ID range, 02 read wrap, 03 write ID range, 04 write wrap, 05 no same-direction transaction overlap |
| preemption | 01 sample the one-cycle pulse on the pending data phase even with HREADY low, 02 drain prefix as singles, 03 preserve order and uniqueness, 04 report on original pending beat, 05 accept the next Manager's new burst and check its independent outcome |
| elaboration | 01 sole top, 02 exact ports, 03 profile sideband exclusions, 04 one clock/reset, 05 absence of software-visible registers |
| invalid_id | 01 reject read 0, 02 reject read 9, 03 reject write 0, 04 reject write 9, 05 accept paired legal edge controls |
| authoring | 01 source revision, 02 exact protocol clauses, 03 stimulus assumptions, 04 independent expected values, 05 checks and bins trace to approved scope |

### 6.1a Test order and priority waves

Follow the generated [test-to-function matrix](functional_matrix.md#test-to-function-matrix). Plan one separate waveform for each of these ten risk-ranked cases: mixed, aggregate, attribute, device, reset, stall, reject_prefix, preemption, split and status. Limit each capture to the relevant reset, address, data, handshake and response windows.

### 6.2 Suggested tiers

| Tier | Scope | Candidate budget |
|---|---|---|
| Smoke | Default mixed, aggregate and reset | One fixed seed, 60 seconds per simulation case |
| Nightly | Admitted directed cases and baseline random seeds | 16 random seeds, 120 seconds per simulation case |
| Full | Nightly, configurations, formal and modeled faults | 32 random seeds per selected behavior configuration, 120 seconds per simulation case. Review formal timeout separately. |

Pilot measurements will refine these budgets. Keep every failed seed. Credit an outcome after checked completion, relevant checker activity and drain.

## 7. Formal plan

Plan unbounded safety obligations for acceptance, no speculation, loss and duplication, ordering, 4 KiB AXI page bounds, handshake hold, reset and response mapping. Constrain legal traffic from the stated protocol clauses and cover meaningful activations. Keep response fairness for liveness separate from safety because the bridge does not guarantee an AXI response bound. Constrain the interconnect pulse to the pending eligible data phase in legal proofs. Separately cover pulses outside that phase to verify they are ignored.

## 8. Coverage model

Freeze catalogs for direction, sizes, all eight HBURST codes, supported memory types, byte lanes/strobes, each response, per-channel READY delays, uniform and varied attributes, early termination by trigger, each legal ID-count pair, reset phases and the specified crosses. Record the reason and approval for every inapplicable cross. Grade additions by unique hits and fault detection while retaining directed and bug-regression cases. Retain distinct raw and approved-coverable counts for simulator metrics.

## 9. Proposed closure targets

| Metric | Target |
|---|---|
| Requirement obligations | 100% with accepted source-bound evidence |
| Functional bins | 100% of approved legal bins, with configuration-aware set union |
| Assertion evidence | 100% of applicable properties with allocated proof or exercised non-vacuous simulation |
| RTL code coverage | 100% of approved coverable items for each supported metric, reported independently and per instance |
| Checker mutation | 100% of the approved valid non-equivalent fault set |
| Regression | Clean approved full tier, all failures resolved |

Preemption remains in the requirement scope. A waiver or exclusion requires explicit approval and supporting evidence. Report a tool limitation as unmeasured.

## 10. Risks, approvals and provenance

Review proposed configuration groups, catalog denominators, four-state signal validity checks and resource budgets before G0. The top-level integration must connect the new input or tie it low when early termination is disabled. This AI-authored draft used the bridge specification, user clarifications and exact protocol revisions for behavior. DUT source and historical results were excluded from authoring expected results. Directed RTL change checks are tracked separately from the coverage campaign.
