`timescale 1ns/1ps

// TEST-11 negative path, REQ-FUNC-005/009 and REQ-ERR-002, seed 0.
// With +MISALIGN, accept the first two word beats of INCR4 and present a
// misaligned SEQ without asserting the interconnect burst-end input.
// Without +MISALIGN, issue the same burst with valid addresses as a control.
// Check address acceptance, no early AW, ordered AW and W, terminal status,
// drain counts, and no AXI request for the rejected address.
module tb_hready_local_reject;
  localparam logic [31:0] BASE = 32'h100;
  localparam logic [31:0] DATA = 32'hac00_1000;
  logic clk = 0;
  always #5 clk = ~clk;
  logic rst_n = 0;
  logic hsel = 0;
  logic [31:0] haddr = 0;
  logic [1:0] htrans = 0;
  logic [31:0] hwdata = 0;
  wire hready, hresp;
  wire awvalid, wvalid, wlast, bready;
  wire [31:0] awaddr, wdata;
  wire [3:0] wstrb;
  wire [7:0] awlen;
  logic bvalid = 0;
  bit misalign;
  int aw_count = 0, w_count = 0, last_count = 0, b_count = 0;

  m_ahb2axi_top dut (
    .i_clk_core(clk), .i_rst_n_core(rst_n),
    .i_ahb_hsel(hsel), .i_ahb_hready(hready), .i_ahb_burst_end(1'b0),
    .i_ahb_haddr(haddr), .i_ahb_htrans(htrans), .i_ahb_hwrite(1'b1),
    .i_ahb_hsize(3'd2), .i_ahb_hburst(3'b011), .i_ahb_hprot(7'b0011101),
    .i_ahb_hnonsec(1'b0), .i_ahb_hmastlock(1'b0),
    .i_ahb_hwdata(hwdata), .i_ahb_hwstrb(4'hf),
    .o_ahb_hreadyout(hready), .o_ahb_hresp(hresp), .o_ahb_hrdata(),
    .o_axi_awid(), .o_axi_awaddr(awaddr), .o_axi_awlen(awlen),
    .o_axi_awsize(), .o_axi_awburst(), .o_axi_awlock(),
    .o_axi_awcache(), .o_axi_awprot(), .o_axi_awvalid(awvalid),
    .i_axi_awready(1'b1), .o_axi_wdata(wdata), .o_axi_wstrb(wstrb),
    .o_axi_wlast(wlast), .o_axi_wvalid(wvalid), .i_axi_wready(1'b1),
    .i_axi_bid(3'b0), .i_axi_bresp(2'b0), .i_axi_bvalid(bvalid), .o_axi_bready(bready),
    .o_axi_arid(), .o_axi_araddr(), .o_axi_arlen(), .o_axi_arsize(), .o_axi_arburst(),
    .o_axi_arlock(), .o_axi_arcache(), .o_axi_arprot(), .o_axi_arvalid(),
    .i_axi_arready(1'b1), .i_axi_rid(3'b0), .i_axi_rdata(32'b0),
    .i_axi_rresp(2'b0), .i_axi_rlast(1'b0), .i_axi_rvalid(1'b0), .o_axi_rready()
  );

  task automatic require_check(input bit ok, input string name);
    if (!ok) begin
      $display("TB_RESULT: FAIL %s t=%0t HREADY=%b HRESP=%b AW=%0d W=%0d B=%0d",
               name, $time, hready, hresp, aw_count, w_count, b_count);
      $fatal(1, "check failed");
    end
  endtask

  task automatic await_ready(input string checkpoint);
    int stalls = 0;
    int error_cycles = 0;
    do begin
      @(posedge clk);
      if (!hready) begin
        stalls++;
        if (hresp)
          error_cycles++;
      end
      if (stalls == 32)
        $display("WATCHDOG %s stalls=%0d error_cycles=%0d address=%08h",
                 checkpoint, stalls, error_cycles, haddr);
      require_check(stalls < 32, checkpoint);
    end while (!hready);
    if (checkpoint == "rejected_data_phase")
      require_check(hresp && error_cycles == 1, "two_cycle_error_on_rejected_beat");
    else
      require_check(!hresp, checkpoint);
    $display("CHECKPOINT %s t=%0t HADDR=%08h stalls=%0d", checkpoint, $time, haddr, stalls);
  endtask

  always @(posedge clk) begin
    if (rst_n && awvalid) begin
      require_check(aw_count < (misalign ? 2 : 1), "aw_count_limit");
      require_check(awaddr == BASE + 4 * aw_count, "aw_address_order");
      require_check(awlen == (misalign ? 8'd0 : 8'd3), "aw_length");
      aw_count <= aw_count + 1;
    end
    if (rst_n && wvalid) begin
      require_check(w_count < (misalign ? 2 : 4), "w_count_limit");
      require_check(wdata == DATA + w_count && wstrb == 4'hf, "w_payload");
      require_check(wlast == (misalign || w_count == 3), "wlast_position");
      w_count <= w_count + 1;
      if (wlast)
        last_count <= last_count + 1;
    end
    if (rst_n && bvalid && bready)
      b_count <= b_count + 1;
  end

  always @(negedge clk)
    bvalid = rst_n && b_count < aw_count && b_count < last_count;

  initial begin
    misalign = $test$plusargs("MISALIGN");
    $timeformat(-9, 0, " ns", 0);
    $display("CASE=%s SEED=0", misalign ? "misaligned_seq" : "aligned_control");
    $dumpfile("hready_local_reject.vcd");
    $dumpvars(0, tb_hready_local_reject);
    repeat (3) @(negedge clk);
    require_check(hready && !hresp, "reset_outputs");
    rst_n = 1;
    @(negedge clk);
    hsel = 1;
    haddr = BASE;
    htrans = 2'b10;
    await_ready("first_address_accepted");

    @(negedge clk);
    htrans = 2'b11;
    haddr = BASE + 4;
    hwdata = DATA;
    await_ready("second_address_accepted");
    require_check(aw_count == 0, "no_aw_before_full_capture");

    @(negedge clk);
    haddr = BASE + (misalign ? 9 : 8);
    hwdata = DATA + 1;
    $display("DRIVE third_SEQ address=%08h t=%0t burst_end=0", haddr, $time);
    if (misalign) begin
      await_ready("misaligned_address_blocked");
      @(negedge clk);
      htrans = 2'b00;
      await_ready("rejected_data_phase");
      require_check(aw_count == 2 && w_count == 2 && b_count == 2, "prefix_drained");
    end else begin
      await_ready("third_address_accepted");
      @(negedge clk);
      haddr = BASE + 12;
      hwdata = DATA + 2;
      await_ready("fourth_address_accepted");
      @(negedge clk);
      htrans = 2'b00;
      hwdata = DATA + 3;
      await_ready("full_burst_completion");
      require_check(aw_count == 1 && w_count == 4 && b_count == 1, "full_burst_counts");
    end
    $display("TB_RESULT: PASS case_complete");
    $finish;
  end
endmodule
