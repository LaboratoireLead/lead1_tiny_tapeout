// SPDX-License-Identifier: Apache-2.0
`default_nettype none

module voix_d038 (
    input  wire               clk,
    input  wire               rst_n,
    input  wire               pas,
    output reg  signed [23:0] gauche,
    output reg  signed [23:0] droite,

    input  wire               secours,
    input  wire               pret,
    input  wire               lect_ok,
    input  wire [95:0]        enr,
    output wire [6:0]         k_lu,
    output wire [12:0]        tau,
    output wire               o_debut,
    output wire               o_actif,
    output wire [7:0]         o_bif,
    output wire               o_fpar,
    output wire [7:0]         o_bif_n,
    output wire               o_fpar_n
);

  reg  [1:0] rs;
  always @(posedge clk) rs <= {rs[0], rst_n};
  wire rz = !rs[1];

  reg  [2:0]  trame;
  reg  [12:0] cyc;
  reg         en_route;
  reg  [12:0] blk;
  reg  [7:0]  bif;
  reg  [1:0]  nf;
  reg         fpar;
  wire        debut = pas && (trame == 3'd7);
  wire [8:0]  creneau = cyc[12:4];
  wire [3:0]  ech     = cyc[3:0];

  wire [12:0] blk_n = blk + 13'd1;
  wire        fin_frame = (bif == 8'd197);
  wire [7:0]  bif_n = fin_frame ? 8'd0 : bif + 8'd1;
  wire [1:0]  nf_n  = (fin_frame && nf != 2'd3) ? nf + 2'd1 : nf;
  wire        fpar_n = fin_frame ? !fpar : fpar;
  assign tau = cyc;  assign o_debut = debut && (en_route || secours || pret);  assign o_actif = en_route;
  assign o_bif = bif;  assign o_fpar = fpar;  assign o_bif_n = bif_n;  assign o_fpar_n = fpar_n;

  always @(posedge clk) begin
    if (rz) begin
      trame <= 3'd0;  cyc <= 13'h1FFF;  en_route <= 1'b0;
      blk <= 13'h1FFF;  bif <= 8'd196;  nf <= 2'd0;  fpar <= 1'b1;
    end else begin
      if (pas) trame <= trame + 3'd1;
      if (debut && (en_route || secours || pret)) begin
        cyc <= 13'd0;  en_route <= 1'b1;
        blk <= blk_n;  bif <= bif_n;  nf <= nf_n;  fpar <= fpar_n;
      end else if (en_route) begin
        cyc <= cyc + 13'd1;
      end
    end
  end

  reg  signed [18:0] m_a, m_b;
  wire signed [37:0] m_p;
  mult_3etages #(.LA(19), .LB(19)) u_m (.clk(clk), .a(m_a), .b(m_b), .p(m_p));

  reg  [8:0] cs_n;
  reg        pour_suivant_n;
  always @(posedge clk) begin
    cs_n <= creneau + 9'd2;
    pour_suivant_n <= (creneau[8:1] == 8'hFF);
  end
  wire [15:0] e_f16;  wire [7:0] e_att, e_p8;  wire signed [7:0] e_ild2, e_tau2;
  wire [1:0]  e_timbre;  wire [7:0] e_dec;
  voix_pixels_essai u_px (.k(cs_n[3:2]), .f16(e_f16), .att(e_att), .ild2(e_ild2), .tau2(e_tau2),
                          .p8(e_p8), .timbre(e_timbre), .dec(e_dec));

  assign k_lu = cs_n[8:2];
  function [7:0] dec128(input [6:0] k);
    reg [14:0] t;
    begin
      t = ({8'd0, k} << 7) + ({8'd0, k} << 6) + ({8'd0, k} << 2) + ({8'd0, k} << 1);
      dec128 = t[14:7];
    end
  endfunction
  wire [7:0]  m_dec   = dec128(k_lu);
  wire [7:0]  m_bif   = pour_suivant_n ? bif_n : bif;
  wire        m_fpar  = pour_suivant_n ? fpar_n : fpar;
  wire        m_par   = ((m_bif >= m_dec) ? m_fpar : !m_fpar) ^ cs_n[1];

  reg  [47:0] m_r;
  always @(posedge clk) m_r <= m_par ? enr[95:48] : enr[47:0];
  wire        m_v     = lect_ok;
  wire [15:0] y_f16   = secours ? e_f16 : m_v ? m_r[15:0] : 16'd0;
  wire [7:0]  y_att   = secours ? e_att : m_v ? m_r[23:16] : 8'd255;
  wire signed [7:0] y_ild2 = secours ? e_ild2 : m_v ? m_r[31:24] : 8'sd0;
  wire signed [7:0] y_tau2 = secours ? e_tau2 : m_v ? m_r[39:32] : 8'sd0;
  wire [7:0]  y_p8    = secours ? e_p8 : m_v ? {m_r[45:40], m_r[45:44]} : 8'd0;
  wire [1:0]  y_timbre = secours ? e_timbre : m_v ? m_r[47:46] : 2'd0;
  wire [7:0]  y_dec   = secours ? e_dec : m_dec;
  wire        y_lok   = secours || lect_ok;
  reg         x_lok;
  reg  [8:0]  cs;
  reg  [12:0] pb_blk;  reg [7:0] pb_bif;  reg [1:0] pb_nf;
  reg  [15:0] x_f16;  reg [7:0] x_att, x_p8;  reg signed [7:0] x_ild2, x_tau2;
  reg  [1:0]  x_timbre;  reg [7:0] x_dec;
  always @(posedge clk) begin
    cs <= cs_n;
    pb_blk <= pour_suivant_n ? blk_n : blk;
    pb_bif <= pour_suivant_n ? bif_n : bif;
    pb_nf  <= pour_suivant_n ? nf_n  : nf;
    x_f16 <= y_f16;  x_att <= y_att;  x_p8 <= y_p8;  x_ild2 <= y_ild2;  x_tau2 <= y_tau2;
    x_timbre <= y_timbre;  x_dec <= y_dec;  x_lok <= y_lok;
  end

  wire        apres  = (pb_bif >= x_dec);
  wire [8:0]  age_a  = apres ? {1'b0, pb_bif} - {1'b0, x_dec} : {1'b0, pb_bif} + 9'd198 - {1'b0, x_dec};
  wire        ok_a   = apres ? (pb_nf >= 2'd1) : (pb_nf >= 2'd2);
  wire        ok_b   = apres ? (pb_nf >= 2'd2) : (pb_nf == 2'd3);
  wire [8:0]  x_age  = cs[1] ? age_a + 9'd198 : age_a;
  wire        x_ok   = (secours ? (cs[8:4] == 5'd0) : x_lok) && (cs[1] ? ok_b : ok_a);

  wire signed [8:0] x_tau_o = cs[0] ? (x_tau2 > 0 ? x_tau2 : 8'sd0) : (x_tau2 < 0 ? -x_tau2 : 8'sd0);
  wire signed [9:0] x_att_o = cs[0] ? $signed({2'b0, x_att}) + x_ild2 : $signed({2'b0, x_att}) - x_ild2;

  wire signed [13:0] x_a0 = $signed({2'b0, x_age, 3'b0}) - $signed({6'b0, x_tau_o[8:1]});
  reg  [15:0] q_f16;  reg [8:0] q_tau;  reg [7:0] q_att;  reg [8:0] q_p9;  reg [1:0] q_timbre;
  reg         q_ok, q_ear, q_premier;  reg signed [13:0] q_a0;  reg [16:0] q_x;
  always @(posedge clk) begin
    q_f16 <= x_f16;  q_tau <= x_tau_o;  q_att <= borne8(x_att_o);
    q_p9 <= {1'b0, x_p8} + {8'd0, x_p8[7]};
    q_timbre <= x_timbre;  q_ok <= x_ok;  q_ear <= cs[0];  q_premier <= (cs[8:1] == 8'd0);
    q_a0 <= x_a0;  q_x <= {pb_blk, 4'b0} - {8'd0, x_tau_o};
  end
  reg  [15:0] p_f16;  reg [8:0] p_tau;  reg [7:0] p_att;  reg [8:0] p_p9;  reg [1:0] p_timbre;
  reg         p_ok, p_ear, p_premier;
  reg  signed [13:0] p_a0;
  reg  [16:0] p_x;
  reg  [10:0] p_m0, p_m1;
  reg         p_z0, p_z1;
  reg  [15:0] p_r0, p_r1;
  reg  [23:0] p_theta;
  reg  [15:0] p_tri0, p_tri1, p_e0, p_e1, p_lin, p_amp0;
  reg  signed [16:0] p_d;
  reg  [7:0]  perc_adr;
  wire [15:0] perc_v;
  voix_rom_perc u_perc (.a(perc_adr), .v(perc_v));
  wire [15:0] lin_v;
  reg  [4:0]  lin_adr;
  voix_rom_lin u_lin (.a(lin_adr), .v(lin_v));

  wire [3:0]  fr4 = p_a0[3:0];
  wire [3:0]  fr4b = {~p_a0[3], p_a0[2:0]};

  reg  signed [16:0] p_dp0, p_dp1;
  wire [15:0] rb1 = p_a0[3] ? p_r1 : p_r0;
  wire signed [21:0] ip0 = p_dp0 * $signed({1'b0, fr4});
  wire signed [21:0] ip1 = p_dp1 * $signed({1'b0, fr4b});

  reg  signed [17:0] p_b0, p_b1, p_ip0, p_ip1;

  function [7:0] borne8(input signed [9:0] x);
    borne8 = x < 0 ? 8'd0 : (x > 255 ? 8'd255 : x[7:0]);
  endfunction
  reg  [3:0] p_sh, p_q;
  wire signed [13:0] a1 = p_a0 + 14'sd8;
  wire signed [13:0] lmoins0 = 14'sd3168 - p_a0, lmoins1 = 14'sd3160 - p_a0;
  wire [37:0] m_pu = m_p;

  function [15:0] triangle(input [10:0] m);
    reg [19:0] t;
    begin
      t = ({9'd0, m} << 8) + ({9'd0, m} << 6) + ({9'd0, m} << 3) + ({9'd0, m} << 1) + {9'd0, m};
      triangle = (t[19:3] > 17'd65535) ? 16'd65535 : t[18:3];
    end
  endfunction
  wire [15:0] q24 = {8'd0, p_att} * 16'd171;

  always @(posedge clk) begin
    if (rz) begin
      p_f16 <= 0; p_tau <= 0; p_att <= 0; p_p9 <= 0; p_timbre <= 0; p_ok <= 0; p_ear <= 0; p_premier <= 1;

      p_a0 <= 0; p_x <= 0; p_m0 <= 0; p_m1 <= 0; p_z0 <= 1; p_z1 <= 1; p_r0 <= 0; p_r1 <= 0; p_b0 <= 0; p_b1 <= 0; p_ip0 <= 0; p_ip1 <= 0; p_dp0 <= 0; p_dp1 <= 0;
      p_theta <= 0; p_tri0 <= 0; p_tri1 <= 0; p_e0 <= 0; p_e1 <= 0; p_lin <= 0; p_amp0 <= 0; p_d <= 0;
      perc_adr <= 0; lin_adr <= 0; p_sh <= 0; p_q <= 0; m_a <= 0; m_b <= 0;
    end else begin
      case (ech)
        4'd0: begin
          p_f16 <= q_f16;  p_tau <= q_tau;  p_att <= q_att;  p_p9 <= q_p9;
          p_timbre <= q_timbre;  p_ok <= q_ok;  p_ear <= q_ear;  p_premier <= q_premier;
          p_a0 <= q_a0;
          perc_adr <= q_a0[11:4];
          p_x  <= q_x;
        end
        4'd1: begin
          m_a <= {3'b0, p_f16};  m_b <= {2'b0, p_x};

          p_z0 <= (p_a0 <= 0) || (p_a0 >= 14'sd3168);
          p_z1 <= (p_a0 <= -14'sd8) || (p_a0 >= 14'sd3160);
          p_m0 <= (p_a0 < 14'sd1584) ? p_a0[10:0] : lmoins0[10:0];
          p_m1 <= (p_a0 < 14'sd1576) ? a1[10:0]   : lmoins1[10:0];
          p_r0 <= perc_v;  perc_adr <= perc_adr + 8'd1;
          p_q <= q24[15:12];
        end
        4'd2: begin
          p_r1 <= perc_v;  perc_adr <= perc_adr + 8'd1;
          p_dp0 <= $signed({1'b0, perc_v}) - $signed({1'b0, p_r0});
          p_tri0 <= triangle(p_m0);
          lin_adr <= p_att - {p_q, 4'd0} - {1'b0, p_q, 3'd0};
          p_sh <= p_q;
        end
        4'd3: begin
          p_dp1 <= p_a0[3] ? $signed({1'b0, perc_v}) - $signed({1'b0, p_r1}) : p_dp0;
          p_tri1 <= triangle(p_m1);
          p_lin <= lin_v >> p_sh;
          p_ip0 <= ip0 >>> 4;  p_b0 <= $signed({2'b0, p_r0}) - $signed({2'b0, p_tri0});
        end
        4'd4: begin
          m_a <= p_b0 + p_ip0;  m_b <= {10'b0, p_p9};
          p_ip1 <= ip1 >>> 4;  p_b1 <= $signed({2'b0, rb1}) - $signed({2'b0, p_tri1});
        end
        4'd5: begin
          p_theta <= {m_pu[16:0], 7'b0};
          m_a <= p_b1 + p_ip1;  m_b <= {10'b0, p_p9};
        end
        4'd8:  p_e0 <= p_z0 ? 16'd0 : p_tri0 + m_p[23:8];
        4'd9: begin
          p_e1 <= p_z1 ? 16'd0 : p_tri1 + m_p[23:8];
          m_a <= {3'b0, p_lin};  m_b <= {3'b0, p_e0};
        end
        4'd10: begin m_a <= {3'b0, p_lin};  m_b <= {3'b0, p_e1}; end
        4'd13: p_amp0 <= p_ok ? m_pu[31:16] : 16'd0;
        4'd14: p_d <= $signed({1'b0, (p_ok ? m_pu[31:16] : 16'd0)}) - $signed({1'b0, p_amp0});
        default: ;
      endcase
    end
  end

  reg  [23:0] th, c_inc;
  reg  [15:0] c_amp0;
  reg  signed [16:0] c_d;
  reg  signed [20:0] c_dacc;
  reg  [1:0]  c_timbre;  reg c_ear, c_premier;
  wire signed [17:0] amp_j = $signed({2'b0, c_amp0}) + (c_dacc >>> 3);

  always @(posedge clk) begin
    if (rz) begin
      th <= 0; c_inc <= 0; c_amp0 <= 0; c_d <= 0; c_dacc <= 0; c_timbre <= 0; c_ear <= 0; c_premier <= 0;
    end else if (ech == 4'd15) begin
      th <= p_theta;  c_inc <= {p_f16, 8'b0};  c_amp0 <= p_amp0;  c_d <= p_d;  c_dacc <= 0;
      c_timbre <= p_timbre;  c_ear <= p_ear;  c_premier <= p_premier;
    end else begin
      th <= th + c_inc;
      c_dacc <= c_dacc + c_d;
    end
  end

  wire [5:0] etiq0 = {~ech[3], c_premier, c_ear, ech[2:0]};

  reg [5:0] e1_i;  reg [7:0] e1_fr;  reg [15:0] e1_amp;  reg [1:0] e1_tb;  reg [5:0] e1_t;
  always @(posedge clk) begin
    e1_i <= th[23:18];  e1_fr <= th[17:10];  e1_amp <= amp_j[15:0];  e1_tb <= c_timbre;  e1_t <= etiq0;
  end

  wire signed [13:0] t0, t1, t2, t3;  wire signed [12:0] s0, s1, s2, s3;
  voix_rom_sinus    u_t0 (.a(e1_i), .t(t0), .s(s0));
  voix_rom_triangle u_t1 (.a(e1_i), .t(t1), .s(s1));
  voix_rom_scie2    u_t2 (.a(e1_i), .t(t2), .s(s2));
  voix_rom_verre    u_t3 (.a(e1_i), .t(t3), .s(s3));
  reg signed [13:0] e2_t;  reg signed [12:0] e2_s;  reg [7:0] e2_fr;  reg [15:0] e2_amp;  reg [5:0] e2_t6;
  always @(posedge clk) begin
    case (e1_tb)
      2'd0: begin e2_t <= t0; e2_s <= s0; end
      2'd1: begin e2_t <= t1; e2_s <= s1; end
      2'd2: begin e2_t <= t2; e2_s <= s2; end
      default: begin e2_t <= t3; e2_s <= s3; end
    endcase
    e2_fr <= e1_fr;  e2_amp <= e1_amp;  e2_t6 <= e1_t;
  end

  reg signed [20:0] e3_pi;  reg signed [13:0] e3_t;  reg [15:0] e3_amp;  reg [5:0] e3_t6;
  always @(posedge clk) begin
    e3_pi <= e2_s * $signed({1'b0, e2_fr});
    e3_t <= e2_t;  e3_amp <= e2_amp;  e3_t6 <= e2_t6;
  end

  reg signed [14:0] e4_v;  reg [15:0] e4_amp;  reg [5:0] e4_t6;
  always @(posedge clk) begin
    e4_v <= e3_t + (e3_pi >>> 8);
    e4_amp <= e3_amp;  e4_t6 <= e3_t6;
  end

  wire signed [31:0] prod;
  mult_2etages #(.LA(17), .LB(15)) u_mp (.clk(clk), .a({1'b0, e4_amp}), .b(e4_v), .p(prod));
  reg [5:0] e5_t6, e6_t6;
  always @(posedge clk) begin
    e5_t6 <= e4_t6;  e6_t6 <= e5_t6;
  end

  reg signed [31:0] acc [0:15];
  reg signed [23:0] e7_c;  reg signed [31:0] e7_acc;  reg [5:0] e7_t6;
  always @(posedge clk) begin
    e7_c   <= prod >>> 8;
    e7_acc <= acc[e6_t6[3:0]];
    e7_t6  <= e6_t6;
  end

  reg signed [23:0] sortie [0:15];
  function signed [23:0] sature(input signed [31:0] x);
    if (x > 32'sd8388607)       sature = 24'sd8388607;
    else if (x < -32'sd8388608) sature = -24'sd8388608;
    else                        sature = x[23:0];
  endfunction

  reg sortie_ok;
  always @(posedge clk) begin
    if (rz) sortie_ok <= 1'b0;
    else if (debut && en_route) sortie_ok <= 1'b1;
  end
  always @(posedge clk) begin
    if (e7_t6[5]) begin
      if (e7_t6[4]) acc[e7_t6[3:0]] <= {{8{e7_c[23]}}, e7_c};
      else          acc[e7_t6[3:0]] <= e7_acc + {{8{e7_c[23]}}, e7_c};
    end
  end

  reg sortie_pleine;
  always @(posedge clk) begin
    if (e7_t6[5] && e7_t6[4] && sortie_ok)
      sortie[e7_t6[3:0]] <= sature(e7_acc >>> 3);
  end
  always @(posedge clk) begin
    if (rz) sortie_pleine <= 1'b0;
    else if (e7_t6[5] && e7_t6[4] && sortie_ok && e7_t6[3:0] == 4'd15) sortie_pleine <= 1'b1;
  end

  always @(posedge clk) begin
    if (rz) begin
      gauche <= 24'sd0;
      droite <= 24'sd0;
    end else begin
      gauche <= sortie_pleine ? sortie[{1'b0, trame}] : 24'sd0;
      droite <= sortie_pleine ? sortie[{1'b1, trame}] : 24'sd0;
    end
  end

endmodule
