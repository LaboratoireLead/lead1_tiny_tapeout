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

  localparam integer L1 = (LB + 2) / 3;
  localparam integer L3 = LB - 2 * L1;
  wire signed [L1:0]   b1 = {1'b0, b[L1-1:0]};
  wire signed [L1:0]   b2 = {1'b0, b[2*L1-1:L1]};
  wire signed [L3-1:0] b3 = b[LB-1:2*L1];
  reg  signed [LA+L1:0]   q1, q2;
  reg  signed [LA+L3-1:0] q3;
  always @(posedge clk) begin
    q1 <= a * b1;
    q2 <= a * b2;
    q3 <= a * b3;
    p  <= q1 + (q2 <<< L1) + (q3 <<< (2 * L1));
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

  localparam integer L1 = (LB + 3) / 4;
  localparam integer L4 = LB - 3 * L1;
  wire signed [L1:0]   b1 = {1'b0, b[L1-1:0]};
  wire signed [L1:0]   b2 = {1'b0, b[2*L1-1:L1]};
  wire signed [L1:0]   b3 = {1'b0, b[3*L1-1:2*L1]};
  wire signed [L4-1:0] b4 = b[LB-1:3*L1];
  reg  signed [LA+L1:0]   q1, q2, q3;
  reg  signed [LA+L4-1:0] q4;
  reg  signed [LA+LB-1:0] s12, s34;
  always @(posedge clk) begin
    q1  <= a * b1;
    q2  <= a * b2;
    q3  <= a * b3;
    q4  <= a * b4;
    s12 <= q1 + (q2 <<< L1);
    s34 <= q3 + (q4 <<< L1);
    p   <= s12 + (s34 <<< (2 * L1));
  end
endmodule
