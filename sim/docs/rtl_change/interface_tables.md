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

### Module interfaces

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

