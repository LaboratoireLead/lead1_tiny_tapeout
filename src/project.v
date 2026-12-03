// SPDX-License-Identifier: Apache-2.0
`default_nettype none

module tt_um_laboratoirelead_synth (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);

  reg [1:0] rs;
  always @(posedge clk) rs <= {rs[0], rst_n};
  wire rz = !rs[1];
  reg [1:0] sync_sonde, sync_sec;
  always @(posedge clk) begin
    if (rz) begin
      sync_sonde <= 2'b00;  sync_sec <= 2'b00;
    end else begin
      sync_sonde <= {sync_sonde[0], ui_in[4]};
      sync_sec   <= {sync_sec[0], ui_in[5]};
    end
  end
  wire secours = sync_sec[1];

  wire        spi_ok;  wire [1:0] spi_cmd;  wire [6:0] spi_k;  wire [47:0] spi_d;
  spi_esclave u_spi (
      .clk(clk), .rz(rz), .cs_n(ui_in[0]), .sck(ui_in[1]), .mosi(ui_in[2]),
      .ok(spi_ok), .cmd(spi_cmd), .k(spi_k), .d(spi_d)
  );

  wire               pas;
  wire signed [23:0] sonde_g, sonde_d;
  wire [95:0] enr;  wire [6:0] k_lu;  wire [12:0] tau;
  wire v_debut, v_actif, v_fpar, v_fpar_n, pret, lect_ok, imp_frame;
  wire [7:0] v_bif, v_bif_n;
  wire [3:0] sd_o, sd_oe;  wire sck, cs_ram;

  voix_d038 u_voix (
      .clk(clk), .rst_n(rst_n), .pas(pas), .gauche(sonde_g), .droite(sonde_d),
      .secours(secours), .pret(pret), .lect_ok(lect_ok), .enr(enr), .k_lu(k_lu), .tau(tau),
      .o_debut(v_debut), .o_actif(v_actif), .o_bif(v_bif), .o_fpar(v_fpar),
      .o_bif_n(v_bif_n), .o_fpar_n(v_fpar_n)
  );

  lecteur_psram u_psram (
      .clk(clk), .rz(rz), .actif(v_actif && !secours), .tau(tau), .debut(v_debut && !secours),
      .bif(v_bif), .fpar(v_fpar), .bif_n(v_bif_n), .fpar_n(v_fpar_n),
      .spi_ok(spi_ok), .spi_cmd(spi_cmd), .spi_k(spi_k), .spi_d(spi_d),
      .k_lu(k_lu), .enr(enr), .pret(pret), .lect_ok(lect_ok), .imp_frame(imp_frame),
      .sd_i({uio_in[5], uio_in[4], uio_in[2], uio_in[1]}), .sd_o(sd_o), .sd_oe(sd_oe),
      .sck(sck), .cs_n(cs_ram)
  );

  reg signed [23:0] gauche, droite;
  always @(posedge clk) begin
    gauche <= sync_sonde[1] ? sonde_g : 24'sd0;
    droite <= sync_sonde[1] ? sonde_d : 24'sd0;
  end

  wire bclk, lrclk, sd, mclk;

  i2s_tx #(.DIV_BCLK(16)) u_i2s (
      .clk   (clk),
      .rst_n (!rz),
      .gauche(gauche),
      .droite(droite),
      .pas   (pas),
      .bclk  (bclk),
      .lrclk (lrclk),
      .sd    (sd),
      .mclk  (mclk)
  );

  assign uo_out  = {1'b0, pret, imp_frame, 1'b0, sd, bclk, lrclk, mclk};
  assign uio_out = {1'b1, cs_ram, sd_o[3], sd_o[2], sck, sd_o[1], sd_o[0], 1'b1};

  assign uio_oe  = rz ? 8'h00 : {1'b1, 1'b1, sd_oe[3], sd_oe[2], 1'b1, sd_oe[1], sd_oe[0], 1'b1};

  wire _inutilise = &{ena, ui_in[7:6], ui_in[3], uio_in[7:6], uio_in[3], uio_in[0], 1'b0};

endmodule
