// SPDX-License-Identifier: Apache-2.0
`default_nettype none

module i2s_tx #(
    parameter integer DIV_BCLK = 16
) (
    input  wire               clk,
    input  wire               rst_n,
    input  wire signed [23:0] gauche,
    input  wire signed [23:0] droite,
    output reg                pas,
    output reg                bclk,
    output reg                lrclk,
    output reg                sd,
    output wire               mclk
);

  localparam integer LP = $clog2(DIV_BCLK);

  reg [LP-1:0] p;
  reg [5:0]    b;
  reg [31:0]   reg_dec;
  reg [23:0]   gauche_memo, droite_memo;
  reg [1:0]    div_mclk;

  wire [5:0] b_suiv = b + 6'd1;

  reg monte, descend;
  reg vers_0, vers_1, vers_33;
  always @(posedge clk) begin
    if (!rst_n) begin
      monte   <= 1'b0;
      descend <= 1'b0;
      vers_0  <= 1'b0;
      vers_1  <= 1'b0;
      vers_33 <= 1'b0;
    end else begin
      monte   <= (p == DIV_BCLK / 2 - 2);
      descend <= (p == DIV_BCLK - 2);

      vers_0  <= (b == 6'd63);
      vers_1  <= (b == 6'd0);
      vers_33 <= (b == 6'd32);
    end
  end

  always @(posedge clk) begin
    if (!rst_n) begin
      p           <= 0;
      b           <= 6'd63;
      bclk        <= 1'b0;
      lrclk       <= 1'b1;
      sd          <= 1'b0;
      reg_dec     <= 32'd0;
      gauche_memo <= 24'd0;
      droite_memo <= 24'd0;
      pas         <= 1'b0;
    end else begin
      pas <= 1'b0;
      if (monte) begin
        bclk <= 1'b1;
        p    <= p + 1'b1;
      end else if (descend) begin

        p     <= 0;
        b     <= b_suiv;
        bclk  <= 1'b0;
        lrclk <= b_suiv[5];
        if (vers_0) begin

          gauche_memo <= gauche;
          droite_memo <= droite;
          pas         <= 1'b1;
        end
        if (vers_1) begin
          sd      <= gauche_memo[23];
          reg_dec <= {gauche_memo[22:0], 9'd0};
        end else if (vers_33) begin
          sd      <= droite_memo[23];
          reg_dec <= {droite_memo[22:0], 9'd0};
        end else begin
          sd      <= reg_dec[31];
          reg_dec <= {reg_dec[30:0], 1'b0};
        end
      end else begin
        p <= p + 1'b1;
      end
    end
  end

  always @(posedge clk) begin
    if (!rst_n) div_mclk <= 2'd0;
    else        div_mclk <= div_mclk + 2'd1;
  end
  assign mclk = div_mclk[1];

endmodule
