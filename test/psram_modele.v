// SPDX-License-Identifier: Apache-2.0
`default_nettype none
`timescale 1ns / 1ps

module psram_modele (
    input  wire       cs_n,
    input  wire       sck,
    input  wire [3:0] sd,
    output reg  [3:0] q,
    output reg        q_oe
);
  reg [7:0] mem [0:4095];
  reg       qpi, rsten, charger;
  integer   n, erreurs, nb_lect, nb_ecr, retard;
  reg [7:0] cmd;
  reg [23:0] adr;
  reg [3:0] hi;
  realtime  t_bas, duree_max;

  initial begin
    qpi = 0; rsten = 0; charger = 0; n = 0; erreurs = 0; nb_lect = 0; nb_ecr = 0; retard = 8;
    q = 0; q_oe = 0; duree_max = 0;
  end
  always @(posedge charger) begin
    $readmemh("psram_init.hex", mem);  erreurs = 0;  duree_max = 0;
  end

  always @(negedge cs_n) begin
    n = 0; cmd = 0; t_bas = $realtime; q_oe = 0;
  end
  always @(posedge cs_n) begin
    q_oe = 0;
    if ($realtime - t_bas > duree_max) duree_max = $realtime - t_bas;
    if ($realtime - t_bas > 8000.0) begin
      erreurs = erreurs + 1;
      $display("psram_modele : CS bas pendant %0.1f ns (> tCEM = 8 µs)", $realtime - t_bas);
    end
    if (qpi && n == 2) begin
      if (cmd == 8'hF5) qpi = 0;
      else if (cmd == 8'h66) rsten = 1;
      else if (cmd == 8'h99 && rsten) begin qpi = 0; rsten = 0; end
      else begin erreurs = erreurs + 1; $display("psram_modele : commande QPI seule %h inconnue", cmd); end
    end else if (!qpi && n == 2) begin

    end else if (!qpi && n == 8) begin
      if (cmd == 8'h66) rsten = 1;
      else if (cmd == 8'h99 && rsten) begin qpi = 0; rsten = 0; end
      else if (cmd == 8'h35) begin qpi = 1; rsten = 0; end
      else begin erreurs = erreurs + 1; $display("psram_modele : commande SPI %h inconnue", cmd); end
    end
  end

  always @(posedge sck) if (!cs_n) begin
    if (!qpi) begin
      if (n < 8) cmd = {cmd[6:0], sd[0]};
      n = n + 1;
    end else begin
      if (n < 2) cmd = {cmd[3:0], sd};
      else if (n < 8) adr = {adr[19:0], sd};
      else if ((cmd == 8'h38 || cmd == 8'h02)) begin
        if (n[0] == 0) hi = sd;
        else begin mem[adr[11:0]] = {hi, sd}; adr = adr + 1; nb_ecr = nb_ecr + 1; end
      end
      if (n == 7 && !(cmd == 8'hEB || cmd == 8'h38 || cmd == 8'h02)) begin
        erreurs = erreurs + 1; $display("psram_modele : commande QPI %h inconnue", cmd);
      end
      n = n + 1;
    end
  end

  always @(negedge sck) if (!cs_n && qpi && cmd == 8'hEB && n >= 14) begin : sortie
    integer m;  reg [7:0] o;
    m = n - 14;
    o = mem[(adr + m / 2) & 12'hFFF];
    if (m[0] == 0) nb_lect = nb_lect + 1;
    #(retard) begin q = m[0] ? o[3:0] : o[7:4]; q_oe = 1; end
  end
endmodule
