// SPDX-License-Identifier: Apache-2.0
`default_nettype none

module mult_2etages #(
    parameter integer LA = 17,
    parameter integer LB = 17
) (
    input  wire                      clk,
    input  wire signed [LA-1:0]      a,
    input  wire signed [LB-1:0]      b,
    output reg  signed [LA+LB-1:0]   p
);
  localparam integer LBB = LB / 2;
  wire signed [LBB:0]      b_bas  = {1'b0, b[LBB-1:0]};
  wire signed [LB-LBB-1:0] b_haut = b[LB-1:LBB];
  reg  signed [LA+LBB:0]      p_bas;
  reg  signed [LA+LB-LBB-1:0] p_haut;
  always @(posedge clk) begin
    p_bas  <= a * b_bas;
    p_haut <= a * b_haut;
    p      <= (p_haut <<< LBB) + p_bas;
  end
endmodule

module mult_3etages #(
    parameter integer LA = 19,
    parameter integer LB = 19
) (
    input  wire                      clk,
    input  wire signed [LA-1:0]      a,
    input  wire signed [LB-1:0]      b,
    output reg  signed [LA+LB-1:0]   p
);
  localparam integer L1 = LB / 3;
  localparam integer L3 = LB - 2 * L1;
  wire signed [L1:0]   b1 = {1'b0, b[L1-1:0]};
  wire signed [L1:0]   b2 = {1'b0, b[2*L1-1:L1]};
  wire signed [L3-1:0] b3 = b[LB-1:2*L1];
  reg  signed [LA+L1:0]   q1, q2;
  reg  signed [LA+L3-1:0] q3, q3r;
  reg  signed [LA+LB-1:0] s12;
  always @(posedge clk) begin
    q1  <= a * b1;
    q2  <= a * b2;
    q3  <= a * b3;
    s12 <= q1 + (q2 <<< L1);
    q3r <= q3;
    p   <= s12 + (q3r <<< (2 * L1));
  end
endmodule
