# RTL IP Report — AHB-to-AXI4 bridge — advance burst termination — plan version 1

Status: Implemented

## 1. Inputs and scope

| Item | Value |
|---|---|
| Top | m_ahb2axi_top |
| RTL | rtl/ and ../002_SyncFIFO/rtl for the existing dependency |
| Requirement | User chose option A to support advance interconnect notification at the original pending write data phase |
| Baseline | sim/snapshots/pre_early_end_rtl, 1,382 executable bridge RTL lines |
| Analysis limits | Text-level source scan. The external memory macro in the optional FIFO branch is not resolved by the scan. |
| Working tree | The simulation planning scaffold predates this change. The bridge RTL was clean before modification. |

## 2. Hierarchy (top-down)

The [source scan](sim/docs/rtl_change/scan.json) records module sources, paths, ports and parameters. The top instantiates one controller. The controller instantiates one AHB interface, one AXI interface and five synchronous FIFOs. Each FIFO has one write-pointer, one read-pointer and one memory instance. The selected FIFO instantiations use the synchronous register-memory configuration. The memory macro branch remains outside this change.

### Hierarchy (top-down)

| Level | Instance path | Module | Count at this level | Count basis | Source |
| --- | --- | --- | --- | --- | --- |
| 0 | m_ahb2axi_top | m_ahb2axi_top | 1 | top module | rtl/m_ahb2axi_top.sv:12 |
| 1 | u_ahb2axi_ctrl | m_ahb2axi_ctrl | 1 |  | rtl/m_ahb2axi_top.sv:90 |
| 2 | u_ahb2axi_ctrl.u_ahb2axi_ahb_if | m_ahb2axi_ahb_if | 1 |  | rtl/m_ahb2axi_ctrl.sv:952 |
| 2 | u_ahb2axi_ctrl.u_ahb2axi_axi_if | m_ahb2axi_axi_if | 1 |  | rtl/m_ahb2axi_ctrl.sv:990 |
| 2 | u_ahb2axi_ctrl.u_vlsit_sfifo_top_0 | m_vlsit_sfifo_top | 1 |  | rtl/m_ahb2axi_ctrl.sv:1063 |
| 3 | u_ahb2axi_ctrl.u_vlsit_sfifo_top_0.u_vlsit_sfifo_wr | m_vlsit_sfifo_wr | 1 |  | rtl/m_vlsit_sfifo_top.sv:82 |
| 3 | u_ahb2axi_ctrl.u_vlsit_sfifo_top_0.u_vlsit_sfifo_rd | m_vlsit_sfifo_rd | 1 |  | rtl/m_vlsit_sfifo_top.sv:107 |
| 3 | u_ahb2axi_ctrl.u_vlsit_sfifo_top_0.u_vlsit_sfifo_mem | m_vlsit_sfifo_mem | 1 |  | rtl/m_vlsit_sfifo_top.sv:130 |
| 2 | u_ahb2axi_ctrl.u_vlsit_sfifo_top_1 | m_vlsit_sfifo_top | 1 |  | rtl/m_ahb2axi_ctrl.sv:1087 |
| 3 | u_ahb2axi_ctrl.u_vlsit_sfifo_top_1.u_vlsit_sfifo_wr | m_vlsit_sfifo_wr | 1 |  | rtl/m_vlsit_sfifo_top.sv:82 |
| 3 | u_ahb2axi_ctrl.u_vlsit_sfifo_top_1.u_vlsit_sfifo_rd | m_vlsit_sfifo_rd | 1 |  | rtl/m_vlsit_sfifo_top.sv:107 |
| 3 | u_ahb2axi_ctrl.u_vlsit_sfifo_top_1.u_vlsit_sfifo_mem | m_vlsit_sfifo_mem | 1 |  | rtl/m_vlsit_sfifo_top.sv:130 |
| 2 | u_ahb2axi_ctrl.u_vlsit_sfifo_top_2 | m_vlsit_sfifo_top | 1 |  | rtl/m_ahb2axi_ctrl.sv:1111 |
| 3 | u_ahb2axi_ctrl.u_vlsit_sfifo_top_2.u_vlsit_sfifo_wr | m_vlsit_sfifo_wr | 1 |  | rtl/m_vlsit_sfifo_top.sv:82 |
| 3 | u_ahb2axi_ctrl.u_vlsit_sfifo_top_2.u_vlsit_sfifo_rd | m_vlsit_sfifo_rd | 1 |  | rtl/m_vlsit_sfifo_top.sv:107 |
| 3 | u_ahb2axi_ctrl.u_vlsit_sfifo_top_2.u_vlsit_sfifo_mem | m_vlsit_sfifo_mem | 1 |  | rtl/m_vlsit_sfifo_top.sv:130 |
| 2 | u_ahb2axi_ctrl.u_vlsit_sfifo_top_3 | m_vlsit_sfifo_top | 1 |  | rtl/m_ahb2axi_ctrl.sv:1135 |
| 3 | u_ahb2axi_ctrl.u_vlsit_sfifo_top_3.u_vlsit_sfifo_wr | m_vlsit_sfifo_wr | 1 |  | rtl/m_vlsit_sfifo_top.sv:82 |
| 3 | u_ahb2axi_ctrl.u_vlsit_sfifo_top_3.u_vlsit_sfifo_rd | m_vlsit_sfifo_rd | 1 |  | rtl/m_vlsit_sfifo_top.sv:107 |
| 3 | u_ahb2axi_ctrl.u_vlsit_sfifo_top_3.u_vlsit_sfifo_mem | m_vlsit_sfifo_mem | 1 |  | rtl/m_vlsit_sfifo_top.sv:130 |
| 2 | u_ahb2axi_ctrl.u_vlsit_sfifo_top_4 | m_vlsit_sfifo_top | 1 |  | rtl/m_ahb2axi_ctrl.sv:1159 |
| 3 | u_ahb2axi_ctrl.u_vlsit_sfifo_top_4.u_vlsit_sfifo_wr | m_vlsit_sfifo_wr | 1 |  | rtl/m_vlsit_sfifo_top.sv:82 |
| 3 | u_ahb2axi_ctrl.u_vlsit_sfifo_top_4.u_vlsit_sfifo_rd | m_vlsit_sfifo_rd | 1 |  | rtl/m_vlsit_sfifo_top.sv:107 |
| 3 | u_ahb2axi_ctrl.u_vlsit_sfifo_top_4.u_vlsit_sfifo_mem | m_vlsit_sfifo_mem | 1 |  | rtl/m_vlsit_sfifo_top.sv:130 |

### Instance totals under the top

| Module | Total instances under the top | Parent modules | Source |
| --- | --- | --- | --- |
| m_ahb2axi_ahb_if | 1 | m_ahb2axi_ctrl | rtl/m_ahb2axi_ahb_if.sv:12 |
| m_ahb2axi_axi_if | 1 | m_ahb2axi_ctrl | rtl/m_ahb2axi_axi_if.sv:12 |
| m_ahb2axi_ctrl | 1 | m_ahb2axi_top | rtl/m_ahb2axi_ctrl.sv:13 |
| m_vlsit_sfifo_mem | 5 | m_vlsit_sfifo_top | rtl/m_vlsit_sfifo_mem.sv:17 |
| m_vlsit_sfifo_rd | 5 | m_vlsit_sfifo_top | rtl/m_vlsit_sfifo_rd.sv:21 |
| m_vlsit_sfifo_top | 5 | m_ahb2axi_ctrl | rtl/m_vlsit_sfifo_top.sv:18 |
| m_vlsit_sfifo_wr | 5 | m_vlsit_sfifo_top | rtl/m_vlsit_sfifo_wr.sv:19 |

Instances of modules outside the scanned tree:

| Parent | Instance | Module | Source |
| --- | --- | --- | --- |
| m_vlsit_sfifo_mem | u_vlsit_sfifo_ram_macro | m_vlsit_sfifo_ram_macro | rtl/m_vlsit_sfifo_mem.sv:75 |

## 3. Block diagrams

### 3.1 TOP block diagram: `m_ahb2axi_top`

![Top block diagram](sim/docs/rtl_change/figures/top_m_ahb2axi_top.svg)

Source: [draw.io](sim/docs/rtl_change/figures/top_m_ahb2axi_top.drawio). Content tier: full.

### 3.2 Level 1 block diagrams

#### Level 1 block diagram: `m_ahb2axi_ctrl`

![Controller blocks](sim/docs/rtl_change/figures/l1_m_ahb2axi_ctrl.svg)

Source: [draw.io](sim/docs/rtl_change/figures/l1_m_ahb2axi_ctrl.drawio). Content tier: blocks only.

### 3.3 Level 2 block diagrams

#### Level 2 block diagram: `m_vlsit_sfifo_top`

![FIFO hierarchy](sim/docs/rtl_change/figures/l2_m_vlsit_sfifo_top.svg)

Source: [draw.io](sim/docs/rtl_change/figures/l2_m_vlsit_sfifo_top.drawio). Content tier: sibling links only.

### 3.4 draw.io diagram

Module diagrams and their editable files appear above. A separate deep-hierarchy diagram was not produced.

## 4. Functional analysis by instance

| Instance | Receives from | Sends to | Role and evidence |
|---|---|---|---|
| u_ahb2axi_ctrl | Top AHB and AXI pins | Both interfaces, FIFO inputs and top outputs | Qualifies writes and chooses full capture, fallback drain or ordinary response. rtl/m_ahb2axi_top.sv:90 and rtl/m_ahb2axi_ctrl.sv:563. |
| u_ahb2axi_ahb_if | Controller response and top AHB pins | Accepted address/data to controller and AHB response to original transfer | Holds one data phase and implements two-cycle ERROR. rtl/m_ahb2axi_ahb_if.sv:77. |
| u_ahb2axi_axi_if | Controller channel requests and endpoint handshakes | AXI pins and controller handshake status | Adapts each AXI channel independently. rtl/m_ahb2axi_ctrl.sv:990. |
| u_vlsit_sfifo_top_0 through _4 | Controller queues and shared clock/reset | Buffered commands, data and responses to controller | Five synchronous queues. rtl/m_ahb2axi_ctrl.sv:1063. |
| FIFO write/read pointers and memory | Each FIFO's inputs and status | Slot index, capacity and payload for parent | Store payload and enforce pointer ordering. ../002_SyncFIFO/rtl/m_vlsit_sfifo_top.sv:82. |

## 5. Module interfaces and signals

The [interface inventory](sim/docs/rtl_change/scan.json) gives the source-declared names, widths and directions. The AHB address phase uses global HREADY; the response belongs to the tracked data phase. AXI uses independent VALID/READY channel handshakes. Controller-to-FIFO signals are synchronous in the core domain. Both ID-count parameters default to 1 and define independent wrap limits.

#### `m_ahb2axi_top` (rtl/m_ahb2axi_top.sv:12)

| Parameter | Default | Kind |
| --- | --- | --- |
| `PARA_RD_ID_COUNT` | `32'd1` | parameter |
| `PARA_WR_ID_COUNT` | `32'd1` | parameter |

| Port | Direction | Width | Type | Function (fill from the source) | Line |
| --- | --- | --- | --- | --- | --- |
| `i_clk_core` | input | 1 | wire | <fill> | 21 |
| `i_rst_n_core` | input | 1 | wire | <fill> | 21 |
| `i_ahb_hsel` | input | 1 | wire | <fill> | 21 |
| `i_ahb_hready` | input | 1 | wire | <fill> | 21 |
| `i_ahb_haddr` | input | [31:0] | wire | <fill> | 21 |
| `i_ahb_htrans` | input | [1:0] | wire | <fill> | 21 |
| `i_ahb_hwrite` | input | 1 | wire | <fill> | 21 |
| `i_ahb_hsize` | input | [2:0] | wire | <fill> | 21 |
| `i_ahb_hburst` | input | [2:0] | wire | <fill> | 21 |
| `i_ahb_hprot` | input | [6:0] | wire | <fill> | 21 |
| `i_ahb_hnonsec` | input | 1 | wire | <fill> | 21 |
| `i_ahb_hmastlock` | input | 1 | wire | <fill> | 21 |
| `i_ahb_hwdata` | input | [31:0] | wire | <fill> | 21 |
| `i_ahb_hwstrb` | input | [3:0] | wire | <fill> | 21 |
| `o_ahb_hreadyout` | output | 1 | logic | <fill> | 21 |
| `o_ahb_hresp` | output | 1 | logic | <fill> | 21 |
| `o_ahb_hrdata` | output | [31:0] | logic | <fill> | 21 |
| `o_axi_awid` | output | [2:0] | logic | <fill> | 21 |
| `o_axi_awaddr` | output | [31:0] | logic | <fill> | 21 |
| `o_axi_awlen` | output | [7:0] | logic | <fill> | 21 |
| `o_axi_awsize` | output | [2:0] | logic | <fill> | 21 |
| `o_axi_awburst` | output | [1:0] | logic | <fill> | 21 |
| `o_axi_awlock` | output | 1 | logic | <fill> | 21 |
| `o_axi_awcache` | output | [3:0] | logic | <fill> | 21 |
| `o_axi_awprot` | output | [2:0] | logic | <fill> | 21 |
| `o_axi_awvalid` | output | 1 | logic | <fill> | 21 |
| `i_axi_awready` | input | 1 | wire | <fill> | 21 |
| `o_axi_wdata` | output | [31:0] | logic | <fill> | 21 |
| `o_axi_wstrb` | output | [3:0] | logic | <fill> | 21 |
| `o_axi_wlast` | output | 1 | logic | <fill> | 21 |
| `o_axi_wvalid` | output | 1 | logic | <fill> | 21 |
| `i_axi_wready` | input | 1 | wire | <fill> | 21 |
| `i_axi_bid` | input | [2:0] | wire | <fill> | 21 |
| `i_axi_bresp` | input | [1:0] | wire | <fill> | 21 |
| `i_axi_bvalid` | input | 1 | wire | <fill> | 21 |
| `o_axi_bready` | output | 1 | logic | <fill> | 21 |
| `o_axi_arid` | output | [2:0] | logic | <fill> | 21 |
| `o_axi_araddr` | output | [31:0] | logic | <fill> | 21 |
| `o_axi_arlen` | output | [7:0] | logic | <fill> | 21 |
| `o_axi_arsize` | output | [2:0] | logic | <fill> | 21 |
| `o_axi_arburst` | output | [1:0] | logic | <fill> | 21 |
| `o_axi_arlock` | output | 1 | logic | <fill> | 21 |
| `o_axi_arcache` | output | [3:0] | logic | <fill> | 21 |
| `o_axi_arprot` | output | [2:0] | logic | <fill> | 21 |
| `o_axi_arvalid` | output | 1 | logic | <fill> | 21 |
| `i_axi_arready` | input | 1 | wire | <fill> | 21 |
| `i_axi_rid` | input | [2:0] | wire | <fill> | 21 |
| `i_axi_rdata` | input | [31:0] | wire | <fill> | 21 |
| `i_axi_rresp` | input | [1:0] | wire | <fill> | 21 |
| `i_axi_rlast` | input | 1 | wire | <fill> | 21 |
| `i_axi_rvalid` | input | 1 | wire | <fill> | 21 |
| `o_axi_rready` | output | 1 | logic | <fill> | 21 |

#### `m_ahb2axi_ahb_if` (rtl/m_ahb2axi_ahb_if.sv:12)

| Port | Direction | Width | Type | Function (fill from the source) | Line |
| --- | --- | --- | --- | --- | --- |
| `i_clk_core` | input | 1 | wire | <fill> | 12 |
| `i_rst_n_core` | input | 1 | wire | <fill> | 12 |
| `i_ahb_hsel` | input | 1 | wire | <fill> | 12 |
| `i_ahb_hready` | input | 1 | wire | <fill> | 12 |
| `i_ahb_haddr` | input | [31:0] | wire | <fill> | 12 |
| `i_ahb_htrans` | input | [1:0] | wire | <fill> | 12 |
| `i_ahb_hwrite` | input | 1 | wire | <fill> | 12 |
| `i_ahb_hsize` | input | [2:0] | wire | <fill> | 12 |
| `i_ahb_hburst` | input | [2:0] | wire | <fill> | 12 |
| `i_ahb_hprot` | input | [6:0] | wire | <fill> | 12 |
| `i_ahb_hnonsec` | input | 1 | wire | <fill> | 12 |
| `i_ahb_hmastlock` | input | 1 | wire | <fill> | 12 |
| `i_ahb_hwdata` | input | [31:0] | wire | <fill> | 12 |
| `i_ahb_hwstrb` | input | [3:0] | wire | <fill> | 12 |
| `o_ahb_hreadyout` | output | 1 | logic | <fill> | 12 |
| `o_ahb_hresp` | output | 1 | logic | <fill> | 12 |
| `o_ahb_hrdata` | output | [31:0] | logic | <fill> | 12 |
| `o_req_valid` | output | 1 | logic | <fill> | 12 |
| `i_req_ready` | input | 1 | wire | <fill> | 12 |
| `o_req_addr` | output | [31:0] | logic | <fill> | 12 |
| `o_req_trans` | output | [1:0] | logic | <fill> | 12 |
| `o_req_wr` | output | 1 | logic | <fill> | 12 |
| `o_req_size` | output | [2:0] | logic | <fill> | 12 |
| `o_req_burst` | output | [2:0] | logic | <fill> | 12 |
| `o_req_prot` | output | [6:0] | logic | <fill> | 12 |
| `o_req_nonsec` | output | 1 | logic | <fill> | 12 |
| `o_req_lock` | output | 1 | logic | <fill> | 12 |
| `o_data_valid` | output | 1 | logic | <fill> | 12 |
| `i_data_ready` | input | 1 | wire | <fill> | 12 |
| `o_data` | output | [31:0] | logic | <fill> | 12 |
| `o_strb` | output | [3:0] | logic | <fill> | 12 |
| `i_rsp_valid` | input | 1 | wire | <fill> | 12 |
| `o_rsp_ready` | output | 1 | logic | <fill> | 12 |
| `i_rsp_err` | input | 1 | wire | <fill> | 12 |
| `i_rsp_data` | input | [31:0] | wire | <fill> | 12 |

#### `m_ahb2axi_axi_if` (rtl/m_ahb2axi_axi_if.sv:12)

| Port | Direction | Width | Type | Function (fill from the source) | Line |
| --- | --- | --- | --- | --- | --- |
| `i_rst_n_core` | input | 1 | wire | <fill> | 12 |
| `o_axi_awid` | output | [2:0] | logic | <fill> | 12 |
| `o_axi_awaddr` | output | [31:0] | logic | <fill> | 12 |
| `o_axi_awlen` | output | [7:0] | logic | <fill> | 12 |
| `o_axi_awsize` | output | [2:0] | logic | <fill> | 12 |
| `o_axi_awburst` | output | [1:0] | logic | <fill> | 12 |
| `o_axi_awlock` | output | 1 | logic | <fill> | 12 |
| `o_axi_awcache` | output | [3:0] | logic | <fill> | 12 |
| `o_axi_awprot` | output | [2:0] | logic | <fill> | 12 |
| `o_axi_awvalid` | output | 1 | logic | <fill> | 12 |
| `i_axi_awready` | input | 1 | wire | <fill> | 12 |
| `o_axi_wdata` | output | [31:0] | logic | <fill> | 12 |
| `o_axi_wstrb` | output | [3:0] | logic | <fill> | 12 |
| `o_axi_wlast` | output | 1 | logic | <fill> | 12 |
| `o_axi_wvalid` | output | 1 | logic | <fill> | 12 |
| `i_axi_wready` | input | 1 | wire | <fill> | 12 |
| `i_axi_bid` | input | [2:0] | wire | <fill> | 12 |
| `i_axi_bresp` | input | [1:0] | wire | <fill> | 12 |
| `i_axi_bvalid` | input | 1 | wire | <fill> | 12 |
| `o_axi_bready` | output | 1 | logic | <fill> | 12 |
| `o_axi_arid` | output | [2:0] | logic | <fill> | 12 |
| `o_axi_araddr` | output | [31:0] | logic | <fill> | 12 |
| `o_axi_arlen` | output | [7:0] | logic | <fill> | 12 |
| `o_axi_arsize` | output | [2:0] | logic | <fill> | 12 |
| `o_axi_arburst` | output | [1:0] | logic | <fill> | 12 |
| `o_axi_arlock` | output | 1 | logic | <fill> | 12 |
| `o_axi_arcache` | output | [3:0] | logic | <fill> | 12 |
| `o_axi_arprot` | output | [2:0] | logic | <fill> | 12 |
| `o_axi_arvalid` | output | 1 | logic | <fill> | 12 |
| `i_axi_arready` | input | 1 | wire | <fill> | 12 |
| `i_axi_rid` | input | [2:0] | wire | <fill> | 12 |
| `i_axi_rdata` | input | [31:0] | wire | <fill> | 12 |
| `i_axi_rresp` | input | [1:0] | wire | <fill> | 12 |
| `i_axi_rlast` | input | 1 | wire | <fill> | 12 |
| `i_axi_rvalid` | input | 1 | wire | <fill> | 12 |
| `o_axi_rready` | output | 1 | logic | <fill> | 12 |
| `i_req_aw_valid` | input | 1 | wire | <fill> | 12 |
| `o_req_aw_ready` | output | 1 | logic | <fill> | 12 |
| `i_req_aw_id` | input | [2:0] | wire | <fill> | 12 |
| `i_req_aw_addr` | input | [31:0] | wire | <fill> | 12 |
| `i_req_aw_len` | input | [7:0] | wire | <fill> | 12 |
| `i_req_aw_size` | input | [2:0] | wire | <fill> | 12 |
| `i_req_aw_burst` | input | [1:0] | wire | <fill> | 12 |
| `i_req_aw_cache` | input | [3:0] | wire | <fill> | 12 |
| `i_req_aw_prot` | input | [2:0] | wire | <fill> | 12 |
| `i_req_w_valid` | input | 1 | wire | <fill> | 12 |
| `o_req_w_ready` | output | 1 | logic | <fill> | 12 |
| `i_req_w_data` | input | [31:0] | wire | <fill> | 12 |
| `i_req_w_strb` | input | [3:0] | wire | <fill> | 12 |
| `i_req_w_last` | input | 1 | wire | <fill> | 12 |
| `o_resp_b_valid` | output | 1 | logic | <fill> | 12 |
| `i_resp_b_ready` | input | 1 | wire | <fill> | 12 |
| `o_resp_b_id` | output | [2:0] | logic | <fill> | 12 |
| `o_resp_b_sts` | output | [1:0] | logic | <fill> | 12 |
| `i_req_ar_valid` | input | 1 | wire | <fill> | 12 |
| `o_req_ar_ready` | output | 1 | logic | <fill> | 12 |
| `i_req_ar_id` | input | [2:0] | wire | <fill> | 12 |
| `i_req_ar_addr` | input | [31:0] | wire | <fill> | 12 |
| `i_req_ar_len` | input | [7:0] | wire | <fill> | 12 |
| `i_req_ar_size` | input | [2:0] | wire | <fill> | 12 |
| `i_req_ar_burst` | input | [1:0] | wire | <fill> | 12 |
| `i_req_ar_cache` | input | [3:0] | wire | <fill> | 12 |
| `i_req_ar_prot` | input | [2:0] | wire | <fill> | 12 |
| `o_resp_r_valid` | output | 1 | logic | <fill> | 12 |
| `i_resp_r_ready` | input | 1 | wire | <fill> | 12 |
| `o_resp_r_id` | output | [2:0] | logic | <fill> | 12 |
| `o_resp_r_data` | output | [31:0] | logic | <fill> | 12 |
| `o_resp_r_sts` | output | [1:0] | logic | <fill> | 12 |
| `o_resp_r_last` | output | 1 | logic | <fill> | 12 |

#### `m_ahb2axi_ctrl` (rtl/m_ahb2axi_ctrl.sv:13)

| Parameter | Default | Kind |
| --- | --- | --- |
| `PARA_RD_ID_COUNT` | `32'd1` | parameter |
| `PARA_WR_ID_COUNT` | `32'd1` | parameter |
| `LPARA_CMD_DEPTH` | `32'd2` | parameter |
| `LPARA_DATA_DEPTH` | `32'd16` | parameter |
| `LPARA_RSP_DEPTH` | `32'd2` | parameter |
| `LPARA_CMD_W` | `32'd50` | parameter |
| `LPARA_DATA_W` | `32'd36` | parameter |
| `LPARA_RD_RSP_W` | `32'd34` | parameter |
| `LPARA_WR_RSP_W` | `32'd2` | parameter |
| `LPARA_BURST_4` | `32'd4` | parameter |
| `LPARA_BURST_8` | `32'd8` | parameter |
| `LPARA_BURST_16` | `32'd16` | parameter |

| Port | Direction | Width | Type | Function (fill from the source) | Line |
| --- | --- | --- | --- | --- | --- |
| `i_clk_core` | input | 1 | wire | <fill> | 32 |
| `i_rst_n_core` | input | 1 | wire | <fill> | 32 |
| `i_ahb_hsel` | input | 1 | wire | <fill> | 32 |
| `i_ahb_hready` | input | 1 | wire | <fill> | 32 |
| `i_ahb_haddr` | input | [31:0] | wire | <fill> | 32 |
| `i_ahb_htrans` | input | [1:0] | wire | <fill> | 32 |
| `i_ahb_hwrite` | input | 1 | wire | <fill> | 32 |
| `i_ahb_hsize` | input | [2:0] | wire | <fill> | 32 |
| `i_ahb_hburst` | input | [2:0] | wire | <fill> | 32 |
| `i_ahb_hprot` | input | [6:0] | wire | <fill> | 32 |
| `i_ahb_hnonsec` | input | 1 | wire | <fill> | 32 |
| `i_ahb_hmastlock` | input | 1 | wire | <fill> | 32 |
| `i_ahb_hwdata` | input | [31:0] | wire | <fill> | 32 |
| `i_ahb_hwstrb` | input | [3:0] | wire | <fill> | 32 |
| `o_ahb_hreadyout` | output | 1 | logic | <fill> | 32 |
| `o_ahb_hresp` | output | 1 | logic | <fill> | 32 |
| `o_ahb_hrdata` | output | [31:0] | logic | <fill> | 32 |
| `o_axi_awid` | output | [2:0] | logic | <fill> | 32 |
| `o_axi_awaddr` | output | [31:0] | logic | <fill> | 32 |
| `o_axi_awlen` | output | [7:0] | logic | <fill> | 32 |
| `o_axi_awsize` | output | [2:0] | logic | <fill> | 32 |
| `o_axi_awburst` | output | [1:0] | logic | <fill> | 32 |
| `o_axi_awlock` | output | 1 | logic | <fill> | 32 |
| `o_axi_awcache` | output | [3:0] | logic | <fill> | 32 |
| `o_axi_awprot` | output | [2:0] | logic | <fill> | 32 |
| `o_axi_awvalid` | output | 1 | logic | <fill> | 32 |
| `i_axi_awready` | input | 1 | wire | <fill> | 32 |
| `o_axi_wdata` | output | [31:0] | logic | <fill> | 32 |
| `o_axi_wstrb` | output | [3:0] | logic | <fill> | 32 |
| `o_axi_wlast` | output | 1 | logic | <fill> | 32 |
| `o_axi_wvalid` | output | 1 | logic | <fill> | 32 |
| `i_axi_wready` | input | 1 | wire | <fill> | 32 |
| `i_axi_bid` | input | [2:0] | wire | <fill> | 32 |
| `i_axi_bresp` | input | [1:0] | wire | <fill> | 32 |
| `i_axi_bvalid` | input | 1 | wire | <fill> | 32 |
| `o_axi_bready` | output | 1 | logic | <fill> | 32 |
| `o_axi_arid` | output | [2:0] | logic | <fill> | 32 |
| `o_axi_araddr` | output | [31:0] | logic | <fill> | 32 |
| `o_axi_arlen` | output | [7:0] | logic | <fill> | 32 |
| `o_axi_arsize` | output | [2:0] | logic | <fill> | 32 |
| `o_axi_arburst` | output | [1:0] | logic | <fill> | 32 |
| `o_axi_arlock` | output | 1 | logic | <fill> | 32 |
| `o_axi_arcache` | output | [3:0] | logic | <fill> | 32 |
| `o_axi_arprot` | output | [2:0] | logic | <fill> | 32 |
| `o_axi_arvalid` | output | 1 | logic | <fill> | 32 |
| `i_axi_arready` | input | 1 | wire | <fill> | 32 |
| `i_axi_rid` | input | [2:0] | wire | <fill> | 32 |
| `i_axi_rdata` | input | [31:0] | wire | <fill> | 32 |
| `i_axi_rresp` | input | [1:0] | wire | <fill> | 32 |
| `i_axi_rlast` | input | 1 | wire | <fill> | 32 |
| `i_axi_rvalid` | input | 1 | wire | <fill> | 32 |
| `o_axi_rready` | output | 1 | logic | <fill> | 32 |

#### `m_vlsit_sfifo_mem` (rtl/m_vlsit_sfifo_mem.sv:17)

| Parameter | Default | Kind |
| --- | --- | --- |
| `PARA_SFIFO_DEPTH` | `8` | parameter |
| `PARA_SFIFO_DATA_W` | `32` | parameter |
| `PARA_SFIFO_MEM_USE_MACRO` | `0` | parameter |
| `LPARA_ADDR_W` | `$clog2(PARA_SFIFO_DEPTH)` | parameter |

| Port | Direction | Width | Type | Function (fill from the source) | Line |
| --- | --- | --- | --- | --- | --- |
| `i_clk_wr` | input | 1 | wire | <fill> | 31 |
| `i_wr_en` | input | 1 | wire | <fill> | 31 |
| `i_wr_addr` | input | [LPARA_ADDR_W-1:0] | wire | <fill> | 31 |
| `i_wr_data` | input | [PARA_SFIFO_DATA_W-1:0] | wire | <fill> | 31 |
| `i_clk_rd` | input | 1 | wire | <fill> | 31 |
| `i_rd_addr` | input | [LPARA_ADDR_W-1:0] | wire | <fill> | 31 |
| `o_rd_data` | output | [PARA_SFIFO_DATA_W-1:0] | logic | <fill> | 31 |

#### `m_vlsit_sfifo_rd` (rtl/m_vlsit_sfifo_rd.sv:21)

| Parameter | Default | Kind |
| --- | --- | --- |
| `PARA_SFIFO_DEPTH` | `8` | parameter |
| `PARA_SFIFO_DATA_W` | `32` | parameter |
| `PARA_SFIFO_PTR_RETIME` | `0` | parameter |
| `LPARA_ADDR_W` | `$clog2(PARA_SFIFO_DEPTH)` | parameter |
| `LPARA_PTR_W` | `$clog2(2 * PARA_SFIFO_DEPTH)` | parameter |
| `LPARA_OCC_W` | `$clog2(PARA_SFIFO_DEPTH + 1)` | parameter |
| `LPARA_PTR_MOD` | `2 * PARA_SFIFO_DEPTH` | parameter |
| `LPARA_ARITH_W` | `32` | parameter |

| Port | Direction | Width | Type | Function (fill from the source) | Line |
| --- | --- | --- | --- | --- | --- |
| `i_clk_rd` | input | 1 | wire | <fill> | 39 |
| `i_rst_n_rd` | input | 1 | wire | <fill> | 39 |
| `i_rd_en` | input | 1 | wire | <fill> | 39 |
| `i_empty_thr` | input | [LPARA_OCC_W-1:0] | wire | <fill> | 39 |
| `o_rd_data` | output | [PARA_SFIFO_DATA_W-1:0] | logic | <fill> | 39 |
| `o_empty` | output | 1 | logic | <fill> | 39 |
| `o_empty_thr` | output | 1 | logic | <fill> | 39 |
| `o_underflow` | output | 1 | logic | <fill> | 39 |
| `o_rd_blk` | output | 1 | logic | <fill> | 39 |
| `i_req_wr` | input | 1 | wire | <fill> | 39 |
| `o_ack_rd` | output | 1 | logic | <fill> | 39 |
| `i_wr_ptr` | input | [LPARA_PTR_W-1:0] | wire | <fill> | 39 |
| `o_rd_ptr` | output | [LPARA_PTR_W-1:0] | logic | <fill> | 39 |
| `o_mem_rd_addr` | output | [LPARA_ADDR_W-1:0] | logic | <fill> | 39 |
| `i_mem_rd_data` | input | [PARA_SFIFO_DATA_W-1:0] | wire | <fill> | 39 |

#### `m_vlsit_sfifo_top` (rtl/m_vlsit_sfifo_top.sv:18)

| Parameter | Default | Kind |
| --- | --- | --- |
| `PARA_SFIFO_DEPTH` | `8` | parameter |
| `PARA_SFIFO_DATA_W` | `32` | parameter |
| `PARA_SFIFO_PTR_RETIME` | `0` | parameter |
| `PARA_SFIFO_MEM_USE_MACRO` | `0` | parameter |
| `LPARA_ADDR_W` | `$clog2(PARA_SFIFO_DEPTH)` | parameter |
| `LPARA_PTR_W` | `$clog2(2 * PARA_SFIFO_DEPTH)` | parameter |
| `LPARA_OCC_W` | `$clog2(PARA_SFIFO_DEPTH + 1)` | parameter |

| Port | Direction | Width | Type | Function (fill from the source) | Line |
| --- | --- | --- | --- | --- | --- |
| `i_clk_wr` | input | 1 | wire | <fill> | 39 |
| `i_rst_n_wr` | input | 1 | wire | <fill> | 39 |
| `i_wr_en` | input | 1 | wire | <fill> | 39 |
| `i_wr_data` | input | [PARA_SFIFO_DATA_W-1:0] | wire | <fill> | 39 |
| `i_full_thr` | input | [LPARA_OCC_W-1:0] | wire | <fill> | 39 |
| `o_full` | output | 1 | logic | <fill> | 39 |
| `o_full_thr` | output | 1 | logic | <fill> | 39 |
| `o_overflow` | output | 1 | logic | <fill> | 39 |
| `i_rst_n_sw` | input | 1 | wire | <fill> | 39 |
| `o_sw_rst_busy` | output | 1 | logic | <fill> | 39 |
| `i_clk_rd` | input | 1 | wire | <fill> | 39 |
| `i_rst_n_rd` | input | 1 | wire | <fill> | 39 |
| `i_rd_en` | input | 1 | wire | <fill> | 39 |
| `i_empty_thr` | input | [LPARA_OCC_W-1:0] | wire | <fill> | 39 |
| `o_rd_data` | output | [PARA_SFIFO_DATA_W-1:0] | logic | <fill> | 39 |
| `o_empty` | output | 1 | logic | <fill> | 39 |
| `o_empty_thr` | output | 1 | logic | <fill> | 39 |
| `o_underflow` | output | 1 | logic | <fill> | 39 |
| `o_rd_blk` | output | 1 | logic | <fill> | 39 |

#### `m_vlsit_sfifo_wr` (rtl/m_vlsit_sfifo_wr.sv:19)

| Parameter | Default | Kind |
| --- | --- | --- |
| `PARA_SFIFO_DEPTH` | `8` | parameter |
| `PARA_SFIFO_DATA_W` | `32` | parameter |
| `PARA_SFIFO_PTR_RETIME` | `0` | parameter |
| `LPARA_ADDR_W` | `$clog2(PARA_SFIFO_DEPTH)` | parameter |
| `LPARA_PTR_W` | `$clog2(2 * PARA_SFIFO_DEPTH)` | parameter |
| `LPARA_OCC_W` | `$clog2(PARA_SFIFO_DEPTH + 1)` | parameter |
| `LPARA_PTR_MOD` | `2 * PARA_SFIFO_DEPTH` | parameter |
| `LPARA_ARITH_W` | `32` | parameter |

| Port | Direction | Width | Type | Function (fill from the source) | Line |
| --- | --- | --- | --- | --- | --- |
| `i_clk_wr` | input | 1 | wire | <fill> | 37 |
| `i_rst_n_wr` | input | 1 | wire | <fill> | 37 |
| `i_wr_en` | input | 1 | wire | <fill> | 37 |
| `i_wr_data` | input | [PARA_SFIFO_DATA_W-1:0] | wire | <fill> | 37 |
| `i_full_thr` | input | [LPARA_OCC_W-1:0] | wire | <fill> | 37 |
| `o_full` | output | 1 | logic | <fill> | 37 |
| `o_full_thr` | output | 1 | logic | <fill> | 37 |
| `o_overflow` | output | 1 | logic | <fill> | 37 |
| `i_rst_n_sw` | input | 1 | wire | <fill> | 37 |
| `o_sw_rst_busy` | output | 1 | logic | <fill> | 37 |
| `o_req_wr` | output | 1 | logic | <fill> | 37 |
| `i_ack_rd` | input | 1 | wire | <fill> | 37 |
| `i_rd_ptr` | input | [LPARA_PTR_W-1:0] | wire | <fill> | 37 |
| `o_wr_ptr` | output | [LPARA_PTR_W-1:0] | logic | <fill> | 37 |
| `o_mem_wr_en` | output | 1 | logic | <fill> | 37 |
| `o_mem_wr_addr` | output | [LPARA_ADDR_W-1:0] | logic | <fill> | 37 |
| `o_mem_wr_data` | output | [PARA_SFIFO_DATA_W-1:0] | logic | <fill> | 37 |

## 6. CSR map

No software-visible registers.

## 7. Software sequence (basic configuration)

Software initialization is not applicable. Integration supplies the shared clock, asserts reset, releases it synchronously, then drives AHB transfers.

| Step | Action | Register / offset | Value | Wait or condition | Purpose | Evidence |
|---|---|---|---|---|---|---|
| 1 | Assert shared reset | N/A | 0 | Core clock running | Clear pending work | rtl/m_ahb2axi_ctrl.sv:748 |
| 2 | Release reset and issue selected AHB transfer | N/A | 1 | Release synchronized to the core clock | Begin normal operation | rtl/m_ahb2axi_ahb_if.sv:77 |

## 8. Requirement and modification analysis

### 8.1 Requirement

Add an active-high synchronous interconnect burst-end input. The pulse targets the data phase of an accepted, still-pending nonfinal beat of a buffered fixed write. It suppresses early OKAY, allows the accepted prefix to drain as singles, and reserves the aggregated response for the original beat.

### 8.2 Mapping to the RTL

Route the input through the structural top to the controller. Feed the existing termination guard and fallback path at rtl/m_ahb2axi_ctrl.sv:425 and :512. Carry write data through the existing FIFO capture and use the existing B aggregation at :895.

### 8.3 Strategies (at most three, ranked, one recommended)

| Strategy | Functional coverage | RTL change size | Software-flow impact | New module | Interface and compatibility | Risk |
|---|---|---|---|---|---|---|
| A (recommended) | Reports B status to the pending original beat | Two focused RTL files | None | None | One required input; ties low where preemption is disabled | Integrator must assert before the final completion edge |

### 8.4 Affected files

| File | Change |
|---|---|
| rtl/m_ahb2axi_top.sv | Expose the input and connect it to the controller. |
| rtl/m_ahb2axi_ctrl.sv | Qualify the indication against the outstanding write data phase, preserve a first-beat pulse across FIFO latency, and check the continuation only after the first descriptor starts capture. |
| rtl/m_ahb2axi_ahb_if.sv | Compute address validity after same-cycle response readiness so a preceding OKAY can complete on the same edge as the next address acceptance. |
| spec/AHB2AXI_Bridge_Design_Specification.md | Define the integration contract and consolidate the prior owner clarifications in v0.2. |
| verification/env/verificationtb_ahb2axi.sv | Tie the input low for legacy regression behavior. |
| sim tests and reports | Verify the changed path, establish the claim boundary and record evidence. |

### 8.5 Style profile

Follow existing one-module-per-file names, active-low asynchronous reset style, ENUM_ST states, two-space indentation and local signal prefixes. See rtl/m_ahb2axi_ctrl.sv:38, :408, :584 and :759. No format change requested.

### 8.6 Minimal-change rationale

Reuse the existing early response suppression, FIFO capture, fallback singles, B accumulator and two-cycle response. The interconnect pulse replaces address-phase guessing for preemption. A pipelined address could otherwise appear accepted while the old phase completed without being recorded, making it impossible to target that new data phase. The initial FIFO descriptor is NONSEQ by definition and cannot be tested as a continuation. The existing local-rejection branch and AXI pin adapter remain in their original paths.

### 8.7 CSR delta

No CSR change.

### 8.8 Software-sequence delta

Unchanged.

### 8.9 Pre-existing defects

| ID | RTL evidence | Observed behavior | Required behavior | Evidence | Status | Decision date |
|---|---|---|---|---|---|---|
| BUG-001 | rtl/m_ahb2axi_ctrl.sv:425 | Early termination inferred from ordinary AHB pins | Explicit advance indication | [Specification/standard analysis](sim/docs/bug_report.md) | CONFIRMED | 2026-12-16 |

### 8.10 Test plan

| Test | Kind | Expected baseline | Expected modified | Contract |
|---|---|---|---|---|
| Reset and unpreempted writes | basic | Pass | Pass | Shared reset, unchanged full capture and AXI B completion behavior |
| Pulse on pending write data phase | feature | Fail | Pass | Suppress early OKAY and drain prefix as singles |
| Error during prefix drain | feature | Fail | Pass | Report aggregate status to the original beat before the next transaction |

Validation: compare both RTL baselines with Verilator lint and run focused before/after simulation. Record coverage under the verification campaign, independently from this feature check.

### 8.11 Budget and approval

Three RTL files. No new modules or registers. The input contract follows option A selected and authorized by the user on 2026-12-16. The RTL repair includes burst capture defects exposed by the directed tests that prevent correct operation of the new input.

| Item | Value |
|---|---|
| Change budget | Up to 2.5% of baseline bridge RTL code, including relocation of the acceptance expression |
| Baseline RTL code lines | 1382 |
| New modules | None |

Gate wording on a revised scope: Reply APPROVE, REVISE, or STOP.

## 9. Implementation results

### 9.1 Traceability and changed files

| Requirement | Module / path | Change |
|---|---|---|
| REQ-IF-001 | `rtl/m_ahb2axi_top.sv:29` | Expose and forward the required pulse. |
| REQ-FUNC-009 | `rtl/m_ahb2axi_ctrl.sv:427` | Qualify the pulse on the pending data phase and retain the decision through FIFO capture. |
| REQ-FUNC-001/002 | `rtl/m_ahb2axi_ahb_if.sv:105` | Preserve address acceptance when the previous data phase completes on the same edge. |
| REQ-FUNC-005/006 | `rtl/m_ahb2axi_ctrl.sv:517`, `:641` | Validate continuations after the initial descriptor and wait for a WLAST handshake before entering the burst B state. |
| Integration | `spec/AHB2AXI_Bridge_Design_Specification.md:302` | Specify the pulse, sampling edge, tie-low behavior and AHB response ownership. |

### 9.2 Change metrics

| Metric | Value |
|---|---|
| Baseline RTL code lines | 1,382 |
| Added code lines | 18, including moved and re-expressed lines |
| Deleted code lines | 11, including moved and replaced lines |
| Change percentage | 2.10% |
| Changed RTL | `m_ahb2axi_top.sv`, `m_ahb2axi_ctrl.sv`, `m_ahb2axi_ahb_if.sv` |
| New modules | None |

The executable diff calculation is (18 + 11) / 1,382. The skill counter reports 1.52% because it treats relocated or re-expressed equivalent lines differently.

### 9.3 Checks

| Check | Result | Evidence |
|---|---|---|
| Lint, baseline and modified RTL | PASS. Both exit 0. 35 diagnostics per baseline, zero added. | [Lint comparison](sim/runs/rtl_burst_end_lint_03/lint_diff.json) |
| Tests, baseline and modified RTL | PASS. Verilator 5.050 reproduced the seven specific baseline failures and all eight modified cases passed. The reset case passed both. | [Comparison with exact commands and source hashes](sim/runs/rtl_burst_end_verilator_05/comparison.json) |
| Handoff waveform | Pulse followed by drain, old-beat ERROR and independent OKAY from the new Manager's transfer. | [VCD](sim/runs/rtl_burst_end_verilator_05/modified/manager_handoff/bridge_burst_end.vcd) |
| Full block campaign | NOT RUN. G0/G1 pending. | [Block plan](sim/docs/00_plan/verification_plan.md) |

The standalone simulator comparison used `sim/scripts/run_burst_end.py` to compile the differing interface revisions with identical stimulus and the appropriate legacy port define. An earlier Icarus build crashed during elaboration. The retained Verilator results are the executed feature evidence.

### 9.4 Remaining risks and completion

The bridge endpoint implements the new input. The deployed interconnect must generate it early enough and preserve old-Manager response ownership. The directed bench models this producer. Local rejected-beat recovery and the full configuration, proof, mutation and coverage campaign still require separate evidence. No software sequence changes were introduced.
