// SPDX-License-Identifier: Apache-2.0
`default_nettype none

module spi_esclave (
    input  wire        clk,
    input  wire        rz,
    input  wire        cs_n,
    input  wire        sck,
    input  wire        mosi,
    output reg         ok,
    output reg  [1:0]  cmd,
    output reg  [6:0]  k,
    output reg  [47:0] d
);

  reg [2:0] s_cs, s_sck, s_mosi;
  always @(posedge clk) begin
    s_cs <= {s_cs[1:0], cs_n};  s_sck <= {s_sck[1:0], sck};  s_mosi <= {s_mosi[1:0], mosi};
  end
  wire cs_actif = !s_cs[2];
  wire front    = s_sck[1] && !s_sck[2];

  reg [2:0] nbit;
  reg [3:0] noct;
  reg [6:0] sr;
  reg [7:0] c_cmd;
  wire [7:0] octet = {sr, s_mosi[2]};

  always @(posedge clk) begin
    ok <= 1'b0;
    if (rz) begin
      nbit <= 3'd0;  noct <= 4'd0;  sr <= 7'd0;  c_cmd <= 8'd0;  cmd <= 2'd0;  k <= 7'd0;  d <= 48'd0;
    end else if (!cs_actif) begin
      nbit <= 3'd0;  noct <= 4'd0;
    end else if (front) begin
      nbit <= nbit + 3'd1;
      sr   <= octet[6:0];
      if (nbit == 3'd7) begin
        noct <= (noct == 4'd15) ? noct : noct + 4'd1;
        case (noct)
          4'd0: c_cmd <= octet;
          4'd1: begin
            k <= octet[6:0];
            d[7:0] <= octet;
            if (c_cmd == 8'h03) begin ok <= 1'b1;  cmd <= 2'd3; end
          end
          4'd2: d[7:0]   <= octet;
          4'd3: d[15:8]  <= octet;
          4'd4: d[23:16] <= octet;
          4'd5: d[31:24] <= octet;
          4'd6: d[39:32] <= octet;
          4'd7: begin
            d[47:40] <= octet;
            if (c_cmd == 8'h01 || c_cmd == 8'h02) begin ok <= 1'b1;  cmd <= c_cmd[1:0]; end
          end
          default: ;
        endcase
      end
    end
  end

endmodule
