// SPDX-License-Identifier: Apache-2.0
`default_nettype none

module lecteur_psram (
    input  wire        clk,
    input  wire        rz,

    input  wire        actif,
    input  wire [12:0] tau,
    input  wire        debut,
    input  wire [7:0]  bif,
    input  wire        fpar,
    input  wire [7:0]  bif_n,
    input  wire        fpar_n,

    input  wire        spi_ok,
    input  wire [1:0]  spi_cmd,
    input  wire [6:0]  spi_k,
    input  wire [47:0] spi_d,

    input  wire [6:0]  k_lu,
    output wire [95:0] enr,
    output reg         pret,
    output reg         lect_ok,
    output wire        imp_frame,

    input  wire [3:0]  sd_i,
    output reg  [3:0]  sd_o,
    output reg  [3:0]  sd_oe,
    output reg         sck,
    output reg         cs_n
);

  assign imp_frame = actif && (bif == 8'd197);

  function [7:0] dec128(input [6:0] k);
    reg [14:0] t;
    begin
      t = ({8'd0, k} << 7) + ({8'd0, k} << 6) + ({8'd0, k} << 2) + ({8'd0, k} << 1);
      dec128 = t[14:7];
    end
  endfunction
  function [4:0] groupe(input [6:0] k);
    reg [12:0] t;
    begin
      t = ({6'd0, k} << 5) + ({6'd0, k} << 3) + ({6'd0, k} << 1) + {6'd0, k};
      groupe = t[12:8];
    end
  endfunction
  function [12:0] t_groupe(input [4:0] j);
    begin
      if (j == 5'd21)      t_groupe = 13'd7910;
      else if (j == 5'd0)  t_groupe = 13'd8046;
      else                 t_groupe = ({8'd0, j} << 8) + ({8'd0, j} << 7) - 13'd146;
    end
  endfunction
  function [11:0] fois12(input [6:0] k);  fois12 = ({5'd0, k} << 3) + ({5'd0, k} << 2);  endfunction
  function [11:0] fois6(input [6:0] k);   fois6  = ({5'd0, k} << 2) + ({5'd0, k} << 1);  endfunction

  reg [383:0] ent;
  reg [47:0]  oh;

  reg [95:0] enr_m;
  always @(*) begin
    case (k_lu[1:0])
      2'd0: enr_m = ent[95:0];
      2'd1: enr_m = ent[191:96];
      2'd2: enr_m = ent[287:192];
      default: enr_m = ent[383:288];
    endcase
  end
  assign enr = enr_m;

  localparam T_SPI8 = 2'd0, T_LEC = 2'd1, T_ECR = 2'd2, T_QCMD = 2'd3;
  localparam R_GROUPE = 2'd0, R_CPLEC = 2'd1, R_CPECR = 2'd2, R_SPI = 2'd3;
  reg        ph_actif;
  reg [1:0]  ph_type, ph_role;
  reg [8:0]  ph_c;
  reg [11:0] ph_adr;
  reg [6:0]  ph_nb;
  reg [7:0]  ph_cmd8;
  reg [1:0]  delai;
  reg [7:0]  cap_m;
  reg [3:0]  nib_hi;
  reg [3:0]  r_jb;
  integer    i_oh;
  reg [47:0] cp_d;

  wire [7:0] nsck   = (ph_type == T_SPI8) ? 8'd8 : (ph_type == T_QCMD) ? 8'd2
                    : (ph_type == T_LEC) ? 8'd14 + {ph_nb, 1'b0} : 8'd8 + {ph_nb, 1'b0};

  reg  [3:0] sd_r;
  always @(posedge clk) sd_r <= sd_i;
  wire [8:0] c_fin  = (ph_type == T_LEC) ? 9'd28 + {ph_nb, 2'b0} + {7'd0, delai} : {nsck, 1'b0} - 9'd1;
  wire [8:0] c_cap  = ph_c - 9'd2 - {7'd0, delai};
  wire       cap    = ph_actif && (ph_type == T_LEC) && (ph_c >= 9'd30 + {7'd0, delai}) && !c_cap[0]
                      && (cap_m < {ph_nb, 1'b0});

  function [8:0] sorties(input [8:0] n, input [1:0] typ, input [7:0] ns, input [11:0] adr,
                         input [47:0] wd, input [7:0] c8);
    reg [7:0] i;  reg [3:0] nib;  reg [3:0] oe;  reg [23:0] a24;  reg [6:0] bi;
    begin
      i = n[8:1];  a24 = {12'd0, adr};  oe = 4'b1111;  nib = 4'd0;
      if (typ == T_SPI8) begin
        oe = 4'b1101;  nib = {1'b1, 1'b1, 1'b0, c8[3'd7 - i[2:0]]};
      end else if (typ == T_QCMD) begin
        nib = i[0] ? c8[3:0] : c8[7:4];
      end else if (i < 8'd2) begin
        nib = (typ == T_LEC) ? (i[0] ? 4'hB : 4'hE) : (i[0] ? 4'h8 : 4'h3);
      end else if (i < 8'd8) begin
        nib = a24[5'd23 - {i[2:0] - 3'd2, 2'b0} -: 4];
      end else if (typ == T_LEC) begin
        oe = 4'b0000;
      end else begin
        bi = i[7:1] - 7'd4;
        nib = i[0] ? wd[{bi[2:0], 3'b0} +: 4] : wd[{bi[2:0], 3'b0} + 4 +: 4];
      end
      sorties = {n[0] && (i < ns), oe, nib};
    end
  endfunction

  reg [3:0]  init_etat;
  reg [12:0] init_cpt;
  reg [4:0]  gj;
  reg [4:0]  j_cur;
  reg        creneau_libre;
  reg        g0_vu;

  reg [1:0]  cp_etat;
  reg [6:0]  cp_k;  reg cp_par;  reg cp_passe;
  reg [6:0]  kp;

  reg        sp_pend;  reg [1:0] sp_cmd;  reg [6:0] sp_k;  reg [1:0] sp_sub;  reg sp_par;

  wire [12:0] t_suiv  = t_groupe(gj);
  wire [12:0] reste   = t_suiv - tau;
  wire        l_ok    = (reste >= 13'd58);
  wire        e_ok    = (reste >= 13'd44);
  wire [7:0]  b1      = (bif_n == 8'd197) ? 8'd0 : bif_n + 8'd1;

  wire [11:0] sp_adr = (sp_cmd == 2'd1) ? (sp_par ? 12'hC00 : 12'h800) + fois6(sp_k)
                     : (sp_sub == 2'd0) ? fois12(sp_k)
                     : (sp_sub == 2'd1) ? fois12(sp_k) + 12'd6
                     : (sp_sub == 2'd2) ? 12'h800 + fois6(sp_k) : 12'hC00 + fois6(sp_k);

  reg        dem;
  reg [1:0]  d_type, d_role;  reg [11:0] d_adr;  reg [6:0] d_nb;  reg [47:0] d_wd;  reg [7:0] d_c8;
  always @(*) begin
    dem = 1'b0;  d_type = T_LEC;  d_role = R_GROUPE;  d_adr = 12'd0;  d_nb = 7'd6;  d_wd = 48'd0;  d_c8 = 8'd0;
    if (!ph_actif) begin
      if (!pret) begin
        if (init_etat == 4'd1) begin
          dem = 1'b1;  d_type = T_QCMD;  d_c8 = 8'hF5;
        end else if (init_etat == 4'd3 || init_etat == 4'd5 || init_etat == 4'd7) begin
          dem = 1'b1;  d_type = T_SPI8;
          d_c8 = (init_etat == 4'd3) ? 8'h66 : (init_etat == 4'd5) ? 8'h99 : 8'h35;
        end
      end else if (actif && tau == t_suiv) begin
        dem = 1'b1;  d_type = T_LEC;  d_role = R_GROUPE;
        d_adr = (gj == 5'd21) ? 12'd1512 : fois12({gj[4:0], 2'b0} + {1'b0, gj[4:0], 1'b0});
        d_nb  = (gj == 5'd21) ? 7'd24 : 7'd72;
      end else if (actif && creneau_libre) begin
        if (cp_etat == 2'd2 && cp_passe && e_ok) begin
          dem = 1'b1;  d_type = T_ECR;  d_role = R_CPECR;  d_adr = fois12(cp_k) + (cp_par ? 12'd6 : 12'd0);  d_wd = cp_d;
        end else if (cp_etat == 2'd1 && l_ok) begin
          dem = 1'b1;  d_type = T_LEC;  d_role = R_CPLEC;  d_adr = (cp_par ? 12'hC00 : 12'h800) + fois6(cp_k);
        end else if (sp_pend && e_ok) begin
          dem = 1'b1;  d_type = T_ECR;  d_role = R_SPI;  d_adr = sp_adr;  d_wd = spi_d;
        end
      end
    end
  end

  wire [8:0] s0 = sorties(9'd0, d_type, 8'd0, d_adr, d_wd, d_c8);

  wire [47:0] ph_wd = (ph_type != T_ECR) ? 48'd0 : (ph_role == R_SPI) ? spi_d : cp_d;
  wire [8:0] sn = sorties(ph_c + 9'd1, ph_type, nsck, ph_adr, ph_wd, ph_cmd8);
  wire       fin = ph_actif && (ph_c == c_fin);
  wire [7:0] octet_lu = {nib_hi, sd_r};

  always @(posedge clk) begin
    if (rz) begin
      ph_actif <= 1'b0;  cs_n <= 1'b1;  sck <= 1'b0;  sd_oe <= 4'b0000;  sd_o <= 4'b0000;
      pret <= 1'b0;  lect_ok <= 1'b0;  init_etat <= 4'd0;  init_cpt <= 13'd0;  delai <= 2'd0;
      gj <= 5'd0;  j_cur <= 5'd0;  creneau_libre <= 1'b0;  g0_vu <= 1'b0;
      cp_etat <= 2'd0;  cp_passe <= 1'b0;  kp <= 7'd0;  sp_pend <= 1'b0;

      ph_c <= 9'd0;  ph_type <= T_SPI8;  ph_role <= R_GROUPE;  ph_adr <= 12'd0;  ph_nb <= 7'd0;
      ph_cmd8 <= 8'd0;  cap_m <= 8'd0;  nib_hi <= 4'd0;  r_jb <= 4'd0;  oh <= 48'd1;
      cp_k <= 7'd0;  cp_par <= 1'b0;  cp_d <= 48'd0;  sp_cmd <= 2'd0;  sp_k <= 7'd0;  sp_sub <= 2'd0;  sp_par <= 1'b0;
    end else begin

      if (!pret) begin
        case (init_etat)
          4'd0, 4'd2, 4'd4, 4'd6, 4'd8: begin
            init_cpt <= init_cpt + 13'd1;
            if ((init_etat == 4'd0) ? (init_cpt == 13'h1FFF) : (init_cpt[3:0] == 4'hF)) begin
              init_cpt <= 13'd0;
              if (init_etat == 4'd8) pret <= 1'b1;
              else init_etat <= init_etat + 4'd1;
            end
          end
          default: if (fin) init_etat <= init_etat + 4'd1;
        endcase
      end

      if (spi_ok) begin
        if (spi_cmd == 2'd3) delai <= spi_d[1:0];
        else begin
          sp_pend <= 1'b1;  sp_cmd <= spi_cmd;  sp_k <= spi_k;  sp_sub <= 2'd0;
          sp_par <= (bif == 8'd197) ? fpar : !fpar;
        end
      end

      if (debut && dec128(kp) == b1) begin
        cp_etat <= 2'd1;  cp_k <= kp;  cp_par <= (bif_n == 8'd197) ? !fpar_n : fpar_n;
        cp_passe <= (groupe(kp) == 5'd0);
        kp <= (kp == 7'd127) ? 7'd0 : kp + 7'd1;
      end

      if (dem) begin
        ph_actif <= 1'b1;  ph_c <= 9'd0;  ph_type <= d_type;  ph_role <= d_role;
        ph_adr <= d_adr;  ph_nb <= d_nb;  ph_cmd8 <= d_c8;  cap_m <= 8'd0;
        cs_n <= 1'b0;  {sck, sd_oe, sd_o} <= s0;
        if (d_role == R_GROUPE && d_type == T_LEC && pret) begin
          j_cur <= gj;  gj <= (gj == 5'd21) ? 5'd0 : gj + 5'd1;  creneau_libre <= 1'b0;
          r_jb <= 4'd0;
          oh <= (gj == 5'd21 || gj[0]) ? (48'd1 << 24) : 48'd1;
          if (gj == 5'd0) g0_vu <= 1'b1;
        end else if (pret) begin
          creneau_libre <= 1'b0;  r_jb <= 4'd0;
        end
      end else if (ph_actif) begin
        ph_c <= ph_c + 9'd1;
        {sck, sd_oe, sd_o} <= sn;
        if (fin) begin
          ph_actif <= 1'b0;  cs_n <= 1'b1;  sck <= 1'b0;  sd_oe <= 4'b0000;
          case (ph_role)
            R_GROUPE: if (pret) begin
              creneau_libre <= (j_cur != 5'd21);
              if (cp_etat != 2'd0 && groupe(cp_k) == j_cur) cp_passe <= 1'b1;
            end
            R_CPLEC: cp_etat <= 2'd2;
            R_CPECR: cp_etat <= 2'd0;
            default: begin
              sp_sub <= sp_sub + 2'd1;
              if (sp_cmd == 2'd1 || sp_sub == 2'd3) sp_pend <= 1'b0;
            end
          endcase
        end
      end

      if (g0_vu && tau == 13'd8160) lect_ok <= 1'b1;

      if (cap) begin
        cap_m <= cap_m + 8'd1;
        if (!cap_m[0]) nib_hi <= sd_r;
        else if (ph_role == R_GROUPE) begin
          for (i_oh = 0; i_oh < 48; i_oh = i_oh + 1)
            if (oh[i_oh]) ent[i_oh * 8 +: 8] <= octet_lu;
          oh <= {oh[46:0], oh[47]};
        end else begin
          cp_d[{r_jb[2:0], 3'b0} +: 8] <= octet_lu;
          r_jb <= r_jb + 4'd1;
        end
      end
    end
  end

endmodule
