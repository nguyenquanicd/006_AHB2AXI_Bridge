## Test to function matrix

Order: combined tests first, the test with the most functions first (R-246).

| Order | Test | Kind | Test type | Priority | Functions exercised | Count | Interaction checked | Requirements |
|---:|---|---|---|---|---|---:|---|---|
| 1 | t_bridge_mixed | combined | combined | high | integrity; acceptance; reads; singles; boundary; latency | 6 | Accepted reads and writes share the AHB pipeline while independent AXI delays can expose speculation or lost ordering | REQ-FUNC-001; REQ-FUNC-002; REQ-FUNC-003; REQ-FUNC-004; REQ-FUNC-010; REQ-PERF-002; PROTO-AHB5-3.1 |
| 2 | t_bridge_aggregate | combined | combined | high | aggregation; byte_lanes; responses; throughput; latency | 5 | Buffered capture interacts with payload lane preservation and terminal responses under independent AXI channel timing | REQ-FUNC-005; REQ-FUNC-006; REQ-FUNC-007; REQ-PERF-001; REQ-PERF-002; PROTO-AHB5-2.2-2.3; PROTO-AXI4-A2; PROTO-AHB5-8 |
| 3 | t_bridge_attribute | combined | combined | high | aggregation; byte_lanes; responses; attributes | 4 | Fallback shares the buffered write path and must preserve per-beat metadata and every queued B status | REQ-FUNC-005; REQ-FUNC-006; REQ-FUNC-007; PROTO-AHB5-3.8-3.10; PROTO-AXI4-A4 |
| 4 | t_bridge_device | combined | combined | high | singles; device; latency | 3 | Device per-beat completion depends on B timing while AW timing is measured from each AHB acceptance | REQ-FUNC-005; REQ-FUNC-008; REQ-PERF-002; PROTO-AXI4-A8 |
| 5 | t_bridge_reset | combined | combined | high | clock; reset | 2 | Traffic and shared reset interact at both interfaces and can leave stale acknowledgments | REQ-CLK-001; REQ-RESET-001; PROTO-AHB5-7 |
| 6 | t_bridge_stall | combined | combined | high | stalls; acceptance | 2 | Concurrent AHB and AXI waits can expose payload changes or a spurious completion | REQ-PERF-003; PROTO-AHB5-3.7; PROTO-AHB5-4.2; PROTO-AXI4-A3 |
| 7 | t_bridge_reject_prefix | single | fault_injection | high | termination; rejection; latency | 3 | - | REQ-FUNC-009; REQ-ERR-002; REQ-PERF-002 |
| 8 | t_bridge_elaboration | single | directed | medium | interface; rtl_rules; registers | 3 | - | REQ-IF-001; REQ-RTL-001; REQ-REG-001; PROTO-AXI4-A7; PROTO-AHB5-11; PROTO-AHB5-12 |
| 9 | t_bridge_preemption | single | directed | high | termination; latency | 2 | - | REQ-FUNC-009; REQ-PERF-002; PROTO-AHB5-3.6.2 |
| 10 | t_bridge_ids | single | directed | high | ids | 1 | - | REQ-PARAM-001; PROTO-AXI4-A5 |
| 11 | t_bridge_random | single | constrained_random | high | integrity | 1 | - | REQ-FUNC-001 |
| 12 | t_bridge_split | single | fault_injection | high | boundary | 1 | - | REQ-FUNC-010; PROTO-AHB5-3.6 |
| 13 | t_bridge_status | single | fault_injection | high | errors | 1 | - | REQ-ERR-001; PROTO-AHB5-5.1 |
| 14 | t_bridge_authoring | single | directed | medium | independence | 1 | - | REQ-VER-001 |
| 15 | t_bridge_invalid_id | single | directed | medium | ids | 1 | - | REQ-PARAM-001 |

## Function to test matrix

| Function | Combined tests | Single-function tests | Status |
|---|---|---|---|
| termination | - | t_bridge_reject_prefix; t_bridge_preemption | no combination: requires isolated cancellation and response ownership |
| interface | - | t_bridge_elaboration | no combination: static top and port inspection |
| errors | - | t_bridge_status | no combination: isolate individual fault response timing |
| rejection | - | t_bridge_reject_prefix | no combination: isolate intentionally invalid drive |
| ids | - | t_bridge_ids; t_bridge_invalid_id | no combination: isolate wrap and invalid elaboration |
| rtl_rules | - | t_bridge_elaboration | no combination: static structural inspection |
| registers | - | t_bridge_elaboration | no combination: static interface review |
| independence | - | t_bridge_authoring | no combination: authoring process review |
| integrity | t_bridge_mixed | t_bridge_random | combined covered |
| acceptance | t_bridge_mixed; t_bridge_stall | - | combined covered |
| reads | t_bridge_mixed | - | combined covered |
| singles | t_bridge_mixed; t_bridge_device | - | combined covered |
| boundary | t_bridge_mixed | t_bridge_split | combined covered |
| latency | t_bridge_mixed; t_bridge_aggregate; t_bridge_device | t_bridge_reject_prefix; t_bridge_preemption | combined covered |
| aggregation | t_bridge_aggregate; t_bridge_attribute | - | combined covered |
| byte_lanes | t_bridge_aggregate; t_bridge_attribute | - | combined covered |
| responses | t_bridge_aggregate; t_bridge_attribute | - | combined covered |
| throughput | t_bridge_aggregate | - | combined covered |
| attributes | t_bridge_attribute | - | combined covered |
| device | t_bridge_device | - | combined covered |
| clock | t_bridge_reset | - | combined covered |
| reset | t_bridge_reset | - | combined covered |
| stalls | t_bridge_stall | - | combined covered |
