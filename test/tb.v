// SPDX-License-Identifier: Apache-2.0
`default_nettype none
`timescale 1ns / 1ps

module tb ();

`ifndef SANS_TRACE
  initial begin
    $dumpfile("tb.fst");
    $dumpvars(0, tb);
    #1;
  end
`endif

  reg clk;
  reg rst_n;
  reg ena;
  reg [7:0] ui_in;
  wire [7:0] uio_in;
  wire [7:0] uo_out;
  wire [7:0] uio_out;
  wire [7:0] uio_oe;
`ifdef GL_TEST
  wire VPWR = 1'b1;
  wire VGND = 1'b0;
`endif

  tt_um_laboratoirelead_synth user_project (

`ifdef GL_TEST
      .VPWR(VPWR),
      .VGND(VGND),
`endif

      .ui_in  (ui_in),
      .uo_out (uo_out),
      .uio_in (uio_in),
      .uio_out(uio_out),
      .uio_oe (uio_oe),
      .ena    (ena),
      .clk    (clk),
      .rst_n  (rst_n)
  );

  wire mclk  = uo_out[0];
  wire lrclk = uo_out[1];
  wire bclk  = uo_out[2];
  wire sd    = uo_out[3];

  wire [3:0] q_oe_puce = {uio_oe[5], uio_oe[4], uio_oe[2], uio_oe[1]};
  wire [3:0] q_o_puce  = {uio_out[5], uio_out[4], uio_out[2], uio_out[1]};
  wire [3:0] q_m;  wire q_m_oe;
  wire [3:0] bus_sd;
  genvar gi;
  generate for (gi = 0; gi < 4; gi = gi + 1) begin : g_sd
    assign bus_sd[gi] = q_oe_puce[gi] ? q_o_puce[gi] : (q_m_oe ? q_m[gi] : 1'b0);
  end endgenerate
  wire ram_cs_n = uio_oe[6] ? uio_out[6] : 1'b1;
  wire ram_sck  = uio_oe[3] ? uio_out[3] : 1'b0;
  psram_modele psram (.cs_n(ram_cs_n), .sck(ram_sck), .sd(bus_sd), .q(q_m), .q_oe(q_m_oe));
  assign uio_in = {uio_out[7] & uio_oe[7], 1'b1, bus_sd[3], bus_sd[2], ram_sck, bus_sd[1], bus_sd[0], 1'b1};
  wire trame_imp  = uo_out[5];
  wire psram_prete = uo_out[6];

endmodule
