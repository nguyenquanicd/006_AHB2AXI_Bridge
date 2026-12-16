`timescale 1ns/1ps

// Test plan: TEST-03 and TEST-11, REQ-FUNC-005/006/009, REQ-ERR-001, REQ-PERF-002.
// Seed: directed, 0. Replay with +CASE=0..8 and the retained run manifest.
// Case 0 sends a complete INCR4. Cases 1 and 2 terminate after two accepted
// beats with OKAY and SLVERR respectively. Case 3 terminates on the first beat.
// Case 4 pulses at the final beat, outside the valid early termination window.
// Case 5 exercises the unchanged Device-nE SINGLE write.
// Case 6 checks reset and post-reset idle. Case 7 starts a new Manager's
// Device-nE SINGLE after an errored prefix drain and checks the new response.
// Case 8 repeats case 7 but drives the new Manager's NONSEQ with the pulse and
// holds it, so it is sampled on the completion edge of the original beat.
// Software flow: N/A. The bridge has no software-visible registers.
// Observe reset, response ownership, AW length/address/size, WDATA/WSTRB/WLAST,
// B count, no early OKAY on a signaled beat, and the two-cycle ERROR.
// Oracle is pin-only. Waveform: per-case bridge_burst_end.vcd when +WAVE is set.
module tb_bridge_burst_end;
  localparam logic [31:0] BASE_ADDR = 32'h0000_0100;
  localparam logic [31:0] BASE_DATA = 32'habe0_1200;
  localparam logic [31:0] NEXT_ADDR = 32'h0000_0200;
  localparam logic [31:0] NEXT_DATA = 32'h581b_3f43;

  logic clk = 1'b0;
  always #5 clk = ~clk;

  logic rst_n = 1'b0;
  logic hsel = 1'b0;
  logic [31:0] haddr = '0;
  logic [1:0] htrans = '0;
  logic burst_end = 1'b0;
  logic [31:0] hwdata = '0;
  wire hready;
  wire hresp;

  wire [2:0] awid;
  wire [31:0] awaddr;
  wire [7:0] awlen;
  wire [2:0] awsize;
  wire [1:0] awburst;
  wire awvalid;
  wire [31:0] wdata;
  wire [3:0] wstrb;
  wire wlast, wvalid;
  logic [2:0] bid = '0;
  logic [1:0] bresp = '0;
  logic bvalid = 1'b0;
  wire bready, arvalid;

  int case_id;
  int beat_count;
  bit terminate;
  bit inject_error;
  bit next_manager = 1'b0;
  bit edge_handoff;
  int old_aw_count;
  int aw_count = 0;
  int w_count = 0;
  int wlast_count = 0;
  int b_count = 0;
  int response_count = 0;
  int error_cycles = 0;
  time pulse_time;

  m_ahb2axi_top dut (
    .i_clk_core(clk), .i_rst_n_core(rst_n),
    .i_ahb_hsel(hsel), .i_ahb_hready(hready),
`ifndef AHB2AXI_LEGACY_PORTS
    .i_ahb_burst_end(burst_end),
`endif
    .i_ahb_haddr(haddr), .i_ahb_htrans(htrans), .i_ahb_hwrite(1'b1),
    .i_ahb_hsize(3'd2), .i_ahb_hburst((case_id == 5 || next_manager) ? 3'b000 : 3'b011),
    .i_ahb_hprot((case_id == 5 || next_manager) ? 7'b0000001 : 7'b0011101),
    .i_ahb_hnonsec(1'b0), .i_ahb_hmastlock(1'b0),
    .i_ahb_hwdata(hwdata), .i_ahb_hwstrb(4'b1011),
    .o_ahb_hreadyout(hready), .o_ahb_hresp(hresp), .o_ahb_hrdata(),
    .o_axi_awid(awid), .o_axi_awaddr(awaddr), .o_axi_awlen(awlen),
    .o_axi_awsize(awsize), .o_axi_awburst(awburst), .o_axi_awlock(),
    .o_axi_awcache(), .o_axi_awprot(), .o_axi_awvalid(awvalid),
    .i_axi_awready(1'b1), .o_axi_wdata(wdata), .o_axi_wstrb(wstrb),
    .o_axi_wlast(wlast), .o_axi_wvalid(wvalid), .i_axi_wready(1'b1),
    .i_axi_bid(bid), .i_axi_bresp(bresp), .i_axi_bvalid(bvalid), .o_axi_bready(bready),
    .o_axi_arid(), .o_axi_araddr(), .o_axi_arlen(), .o_axi_arsize(), .o_axi_arburst(),
    .o_axi_arlock(), .o_axi_arcache(), .o_axi_arprot(),
    .o_axi_arvalid(arvalid), .i_axi_arready(1'b1),
    .i_axi_rid(3'b0), .i_axi_rdata(32'b0), .i_axi_rresp(2'b0),
    .i_axi_rlast(1'b0), .i_axi_rvalid(1'b0), .o_axi_rready()
  );

  task automatic verify(input logic condition, input string description);
    if (condition !== 1'b1) begin
      $display("TB_RESULT: FAIL %s at %0t", description, $time);
      $fatal(1, "case %0d", case_id);
    end
    $display("TB_RESULT: PASS %s", description);
  endtask

  task automatic await_ready(input string description);
    int cycles;
    cycles = 0;
    do begin
      @(posedge clk);
      cycles++;
      if (cycles == 80)
        verify(1'b0, description);
    end while (!hready);
  endtask

  always @(posedge clk) begin
    if (rst_n) begin
      if (arvalid)
        verify(1'b0, "write_only_no_ar");
      if (awvalid) begin
        verify(aw_count < old_aw_count + int'(next_manager), "aw_no_extra_issue");
        verify(awaddr == ((next_manager && aw_count >= old_aw_count) ?
                          NEXT_ADDR : BASE_ADDR + 4 * aw_count),
               "aw_address_order");
        verify(awsize == 3'd2 && awburst == 2'b01, "aw_preserves_size_and_type");
        verify(awlen == ((terminate || case_id == 5) ? 8'd0 : 8'd3), "aw_length");
        if (terminate && aw_count == 0)
          verify($time - pulse_time <= 60, "first_drain_aw_within_six_cycles");
        aw_count <= aw_count + 1;
      end
      if (wvalid) begin
        verify(w_count < beat_count + int'(next_manager), "w_no_extra_issue");
        verify(wdata == ((next_manager && w_count >= beat_count) ?
                         NEXT_DATA : BASE_DATA + w_count) &&
               wstrb == 4'b1011, "w_payload");
        verify(wlast == (terminate || w_count == beat_count - 1), "wlast_position");
        w_count <= w_count + 1;
        if (wlast)
          wlast_count <= wlast_count + 1;
      end
      if (bvalid && bready)
        b_count <= b_count + 1;
    end
  end

  always @(negedge clk) begin
    bvalid = rst_n && b_count < aw_count && b_count < wlast_count;
    bresp = inject_error && b_count == 0 ? 2'b10 : 2'b00;
    bid = awid;
  end

  initial begin
    if (!$value$plusargs("CASE=%d", case_id))
      case_id = 0;
    if (case_id < 0 || case_id > 8)
      $fatal(1, "unknown case %0d", case_id);
    edge_handoff = case_id == 8;
    terminate = (case_id >= 1 && case_id <= 3) || case_id == 7 || edge_handoff;
    inject_error = case_id == 2 || case_id == 3 || case_id == 7 || edge_handoff;
    beat_count = (case_id == 3 || case_id == 5) ? 1 : terminate ? 2 : 4;
    old_aw_count = terminate ? beat_count : 1;
    $display("CASE=%0d SEED=0", case_id);
    if ($test$plusargs("WAVE")) begin
      $dumpfile("bridge_burst_end.vcd");
      $dumpvars(1, tb_bridge_burst_end);
    end

    repeat (3) @(negedge clk);
    verify(hready && !hresp && !awvalid && !wvalid, "reset_outputs");
    rst_n = 1'b1;
    if (case_id == 6) begin
      repeat (3) @(negedge clk);
      verify(hready && !hresp && !awvalid && !wvalid, "post_reset_idle");
      $display("TB_CASE_COMPLETE %0d", case_id);
      $finish;
    end
    @(negedge clk);
    hsel = 1'b1;
    haddr = BASE_ADDR;
    htrans = 2'b10;
    await_ready("first_address_accepted");

    for (int beat = 0; beat < beat_count; beat++) begin
      @(negedge clk);
      hwdata = BASE_DATA + beat;
      haddr = BASE_ADDR + 4 * (beat + 1);
      if (beat != beat_count - 1) begin
        htrans = 2'b11;
        await_ready("next_address_accepted");
        verify(!hresp && aw_count == 0, "nonterminal_early_okay_without_aw");
      end else begin
        // BUSY is a non-transfer. The separate interconnect pulse supplies
        // termination, so no replacement address or HSEL transition signals it.
        htrans = terminate ? 2'b01 : 2'b00;
        if (edge_handoff) begin
          // The new Manager's address phase overlaps the held data phase. It is
          // sampled only on the edge where HREADY completes the original beat.
          next_manager = 1'b1;
          haddr = NEXT_ADDR;
          htrans = 2'b10;
        end
        burst_end = terminate || case_id == 4;
        @(posedge clk);
        pulse_time = $time;
        verify(!hready && !hresp, "terminal_data_phase_held");
        @(negedge clk);
        burst_end = 1'b0;
        for (int cycle = 0; cycle < 80; cycle++) begin
          @(posedge clk);
          if (hresp) begin
            error_cycles++;
            verify(b_count == (terminate ? beat_count : 1), "error_after_all_b");
            verify(hready == (error_cycles == 2), "two_cycle_error_shape");
          end
          if (hready) begin
            response_count++;
            verify(hresp == inject_error, "terminal_status_on_original_beat");
            verify(b_count == (terminate ? beat_count : 1), "completion_after_all_b");
            if (edge_handoff)
              verify(aw_count == beat_count, "no_new_aw_before_completion_edge");
            break;
          end
        end
      end
    end

    if (edge_handoff) begin
      // The NONSEQ held through the stall was accepted on the completion edge.
      @(negedge clk);
      hwdata = NEXT_DATA;
      htrans = 2'b00;
      await_ready("edge_handoff_data_completed");
      verify(!hresp, "edge_handoff_independent_okay");
    end
    @(negedge clk);
    htrans = 2'b00;
    hsel = 1'b0;
    repeat (3) @(negedge clk);
    verify(response_count == 1, "one_terminal_response");
    verify(error_cycles == (inject_error ? 2 : 0), "exact_error_cycles");
    verify(aw_count == old_aw_count + int'(edge_handoff), "all_aw_seen");
    verify(w_count == beat_count + int'(edge_handoff), "all_data_seen");
    verify(b_count == aw_count, "all_b_seen");
    if (edge_handoff)
      verify(b_count == beat_count + 1, "edge_handoff_one_axi_single");
    if (case_id == 7) begin
      next_manager = 1'b1;
      hsel = 1'b1;
      haddr = NEXT_ADDR;
      htrans = 2'b10;
      await_ready("new_manager_address_accepted");
      @(negedge clk);
      hwdata = NEXT_DATA;
      htrans = 2'b00;
      await_ready("new_manager_data_completed");
      verify(!hresp && b_count == beat_count + 1, "new_manager_independent_okay");
      @(negedge clk);
      hsel = 1'b0;
      verify(aw_count == beat_count + 1 && w_count == beat_count + 1,
             "new_manager_one_axi_single");
    end
    $display("TB_CASE_COMPLETE %0d", case_id);
    $finish;
  end

  initial begin
    #4000;
    verify(1'b0, "test_timeout");
  end
endmodule
