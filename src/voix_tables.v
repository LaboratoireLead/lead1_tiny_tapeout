// SPDX-License-Identifier: Apache-2.0
`default_nettype none

module voix_rom_sinus (
    input  wire [5:0] a,
    output reg  signed [13:0] t,
    output reg  signed [12:0] s
);
  always @(*) begin
    case (a)
      6'd0: begin t = 14'sd0; s = 13'sd618; end
      6'd1: begin t = 14'sd618; s = 13'sd611; end
      6'd2: begin t = 14'sd1229; s = 13'sd600; end
      6'd3: begin t = 14'sd1829; s = 13'sd582; end
      6'd4: begin t = 14'sd2411; s = 13'sd559; end
      6'd5: begin t = 14'sd2970; s = 13'sd531; end
      6'd6: begin t = 14'sd3501; s = 13'sd496; end
      6'd7: begin t = 14'sd3997; s = 13'sd458; end
      6'd8: begin t = 14'sd4455; s = 13'sd416; end
      6'd9: begin t = 14'sd4871; s = 13'sd368; end
      6'd10: begin t = 14'sd5239; s = 13'sd318; end
      6'd11: begin t = 14'sd5557; s = 13'sd264; end
      6'd12: begin t = 14'sd5821; s = 13'sd208; end
      6'd13: begin t = 14'sd6029; s = 13'sd151; end
      6'd14: begin t = 14'sd6180; s = 13'sd90; end
      6'd15: begin t = 14'sd6270; s = 13'sd31; end
      6'd16: begin t = 14'sd6301; s = -13'sd31; end
      6'd17: begin t = 14'sd6270; s = -13'sd90; end
      6'd18: begin t = 14'sd6180; s = -13'sd151; end
      6'd19: begin t = 14'sd6029; s = -13'sd208; end
      6'd20: begin t = 14'sd5821; s = -13'sd264; end
      6'd21: begin t = 14'sd5557; s = -13'sd318; end
      6'd22: begin t = 14'sd5239; s = -13'sd368; end
      6'd23: begin t = 14'sd4871; s = -13'sd416; end
      6'd24: begin t = 14'sd4455; s = -13'sd458; end
      6'd25: begin t = 14'sd3997; s = -13'sd496; end
      6'd26: begin t = 14'sd3501; s = -13'sd531; end
      6'd27: begin t = 14'sd2970; s = -13'sd559; end
      6'd28: begin t = 14'sd2411; s = -13'sd582; end
      6'd29: begin t = 14'sd1829; s = -13'sd600; end
      6'd30: begin t = 14'sd1229; s = -13'sd611; end
      6'd31: begin t = 14'sd618; s = -13'sd618; end
      6'd32: begin t = 14'sd0; s = -13'sd618; end
      6'd33: begin t = -14'sd618; s = -13'sd611; end
      6'd34: begin t = -14'sd1229; s = -13'sd600; end
      6'd35: begin t = -14'sd1829; s = -13'sd582; end
      6'd36: begin t = -14'sd2411; s = -13'sd559; end
      6'd37: begin t = -14'sd2970; s = -13'sd531; end
      6'd38: begin t = -14'sd3501; s = -13'sd496; end
      6'd39: begin t = -14'sd3997; s = -13'sd458; end
      6'd40: begin t = -14'sd4455; s = -13'sd416; end
      6'd41: begin t = -14'sd4871; s = -13'sd368; end
      6'd42: begin t = -14'sd5239; s = -13'sd318; end
      6'd43: begin t = -14'sd5557; s = -13'sd264; end
      6'd44: begin t = -14'sd5821; s = -13'sd208; end
      6'd45: begin t = -14'sd6029; s = -13'sd151; end
      6'd46: begin t = -14'sd6180; s = -13'sd90; end
      6'd47: begin t = -14'sd6270; s = -13'sd31; end
      6'd48: begin t = -14'sd6301; s = 13'sd31; end
      6'd49: begin t = -14'sd6270; s = 13'sd90; end
      6'd50: begin t = -14'sd6180; s = 13'sd151; end
      6'd51: begin t = -14'sd6029; s = 13'sd208; end
      6'd52: begin t = -14'sd5821; s = 13'sd264; end
      6'd53: begin t = -14'sd5557; s = 13'sd318; end
      6'd54: begin t = -14'sd5239; s = 13'sd368; end
      6'd55: begin t = -14'sd4871; s = 13'sd416; end
      6'd56: begin t = -14'sd4455; s = 13'sd458; end
      6'd57: begin t = -14'sd3997; s = 13'sd496; end
      6'd58: begin t = -14'sd3501; s = 13'sd531; end
      6'd59: begin t = -14'sd2970; s = 13'sd559; end
      6'd60: begin t = -14'sd2411; s = 13'sd582; end
      6'd61: begin t = -14'sd1829; s = 13'sd600; end
      6'd62: begin t = -14'sd1229; s = 13'sd611; end
      6'd63: begin t = -14'sd618; s = 13'sd618; end
      default: begin t = 14'sd0; s = 13'sd0; end
    endcase
  end
endmodule

module voix_rom_triangle (
    input  wire [5:0] a,
    output reg  signed [13:0] t,
    output reg  signed [12:0] s
);
  always @(*) begin
    case (a)
      6'd0: begin t = 14'sd0; s = 13'sd512; end
      6'd1: begin t = 14'sd512; s = 13'sd488; end
      6'd2: begin t = 14'sd1000; s = 13'sd462; end
      6'd3: begin t = 14'sd1462; s = 13'sd456; end
      6'd4: begin t = 14'sd1918; s = 13'sd478; end
      6'd5: begin t = 14'sd2396; s = 13'sd509; end
      6'd6: begin t = 14'sd2905; s = 13'sd522; end
      6'd7: begin t = 14'sd3427; s = 13'sd501; end
      6'd8: begin t = 14'sd3928; s = 13'sd461; end
      6'd9: begin t = 14'sd4389; s = 13'sd438; end
      6'd10: begin t = 14'sd4827; s = 13'sd458; end
      6'd11: begin t = 14'sd5285; s = 13'sd517; end
      6'd12: begin t = 14'sd5802; s = 13'sd567; end
      6'd13: begin t = 14'sd6369; s = 13'sd543; end
      6'd14: begin t = 14'sd6912; s = 13'sd399; end
      6'd15: begin t = 14'sd7311; s = 13'sd148; end
      6'd16: begin t = 14'sd7459; s = -13'sd148; end
      6'd17: begin t = 14'sd7311; s = -13'sd399; end
      6'd18: begin t = 14'sd6912; s = -13'sd543; end
      6'd19: begin t = 14'sd6369; s = -13'sd567; end
      6'd20: begin t = 14'sd5802; s = -13'sd517; end
      6'd21: begin t = 14'sd5285; s = -13'sd458; end
      6'd22: begin t = 14'sd4827; s = -13'sd438; end
      6'd23: begin t = 14'sd4389; s = -13'sd461; end
      6'd24: begin t = 14'sd3928; s = -13'sd501; end
      6'd25: begin t = 14'sd3427; s = -13'sd522; end
      6'd26: begin t = 14'sd2905; s = -13'sd509; end
      6'd27: begin t = 14'sd2396; s = -13'sd478; end
      6'd28: begin t = 14'sd1918; s = -13'sd456; end
      6'd29: begin t = 14'sd1462; s = -13'sd462; end
      6'd30: begin t = 14'sd1000; s = -13'sd488; end
      6'd31: begin t = 14'sd512; s = -13'sd512; end
      6'd32: begin t = 14'sd0; s = -13'sd512; end
      6'd33: begin t = -14'sd512; s = -13'sd488; end
      6'd34: begin t = -14'sd1000; s = -13'sd462; end
      6'd35: begin t = -14'sd1462; s = -13'sd456; end
      6'd36: begin t = -14'sd1918; s = -13'sd478; end
      6'd37: begin t = -14'sd2396; s = -13'sd509; end
      6'd38: begin t = -14'sd2905; s = -13'sd522; end
      6'd39: begin t = -14'sd3427; s = -13'sd501; end
      6'd40: begin t = -14'sd3928; s = -13'sd461; end
      6'd41: begin t = -14'sd4389; s = -13'sd438; end
      6'd42: begin t = -14'sd4827; s = -13'sd458; end
      6'd43: begin t = -14'sd5285; s = -13'sd517; end
      6'd44: begin t = -14'sd5802; s = -13'sd567; end
      6'd45: begin t = -14'sd6369; s = -13'sd543; end
      6'd46: begin t = -14'sd6912; s = -13'sd399; end
      6'd47: begin t = -14'sd7311; s = -13'sd148; end
      6'd48: begin t = -14'sd7459; s = 13'sd148; end
      6'd49: begin t = -14'sd7311; s = 13'sd399; end
      6'd50: begin t = -14'sd6912; s = 13'sd543; end
      6'd51: begin t = -14'sd6369; s = 13'sd567; end
      6'd52: begin t = -14'sd5802; s = 13'sd517; end
      6'd53: begin t = -14'sd5285; s = 13'sd458; end
      6'd54: begin t = -14'sd4827; s = 13'sd438; end
      6'd55: begin t = -14'sd4389; s = 13'sd461; end
      6'd56: begin t = -14'sd3928; s = 13'sd501; end
      6'd57: begin t = -14'sd3427; s = 13'sd522; end
      6'd58: begin t = -14'sd2905; s = 13'sd509; end
      6'd59: begin t = -14'sd2396; s = 13'sd478; end
      6'd60: begin t = -14'sd1918; s = 13'sd456; end
      6'd61: begin t = -14'sd1462; s = 13'sd462; end
      6'd62: begin t = -14'sd1000; s = 13'sd488; end
      6'd63: begin t = -14'sd512; s = 13'sd512; end
      default: begin t = 14'sd0; s = 13'sd0; end
    endcase
  end
endmodule

module voix_rom_scie2 (
    input  wire [5:0] a,
    output reg  signed [13:0] t,
    output reg  signed [12:0] s
);
  always @(*) begin
    case (a)
      6'd0: begin t = 14'sd0; s = 13'sd1759; end
      6'd1: begin t = 14'sd1759; s = 13'sd1471; end
      6'd2: begin t = 14'sd3230; s = 13'sd1034; end
      6'd3: begin t = 14'sd4264; s = 13'sd633; end
      6'd4: begin t = 14'sd4897; s = 13'sd394; end
      6'd5: begin t = 14'sd5291; s = 13'sd318; end
      6'd6: begin t = 14'sd5609; s = 13'sd312; end
      6'd7: begin t = 14'sd5921; s = 13'sd278; end
      6'd8: begin t = 14'sd6199; s = 13'sd179; end
      6'd9: begin t = 14'sd6378; s = 13'sd49; end
      6'd10: begin t = 14'sd6427; s = -13'sd45; end
      6'd11: begin t = 14'sd6382; s = -13'sd79; end
      6'd12: begin t = 14'sd6303; s = -13'sd75; end
      6'd13: begin t = 14'sd6228; s = -13'sd85; end
      6'd14: begin t = 14'sd6143; s = -13'sd134; end
      6'd15: begin t = 14'sd6009; s = -13'sd207; end
      6'd16: begin t = 14'sd5802; s = -13'sd266; end
      6'd17: begin t = 14'sd5536; s = -13'sd284; end
      6'd18: begin t = 14'sd5252; s = -13'sd276; end
      6'd19: begin t = 14'sd4976; s = -13'sd272; end
      6'd20: begin t = 14'sd4704; s = -13'sd298; end
      6'd21: begin t = 14'sd4406; s = -13'sd347; end
      6'd22: begin t = 14'sd4059; s = -13'sd388; end
      6'd23: begin t = 14'sd3671; s = -13'sd398; end
      6'd24: begin t = 14'sd3273; s = -13'sd383; end
      6'd25: begin t = 14'sd2890; s = -13'sd369; end
      6'd26: begin t = 14'sd2521; s = -13'sd382; end
      6'd27: begin t = 14'sd2139; s = -13'sd416; end
      6'd28: begin t = 14'sd1723; s = -13'sd444; end
      6'd29: begin t = 14'sd1279; s = -13'sd448; end
      6'd30: begin t = 14'sd831; s = -13'sd427; end
      6'd31: begin t = 14'sd404; s = -13'sd404; end
      6'd32: begin t = 14'sd0; s = -13'sd404; end
      6'd33: begin t = -14'sd404; s = -13'sd427; end
      6'd34: begin t = -14'sd831; s = -13'sd448; end
      6'd35: begin t = -14'sd1279; s = -13'sd444; end
      6'd36: begin t = -14'sd1723; s = -13'sd416; end
      6'd37: begin t = -14'sd2139; s = -13'sd382; end
      6'd38: begin t = -14'sd2521; s = -13'sd369; end
      6'd39: begin t = -14'sd2890; s = -13'sd383; end
      6'd40: begin t = -14'sd3273; s = -13'sd398; end
      6'd41: begin t = -14'sd3671; s = -13'sd388; end
      6'd42: begin t = -14'sd4059; s = -13'sd347; end
      6'd43: begin t = -14'sd4406; s = -13'sd298; end
      6'd44: begin t = -14'sd4704; s = -13'sd272; end
      6'd45: begin t = -14'sd4976; s = -13'sd276; end
      6'd46: begin t = -14'sd5252; s = -13'sd284; end
      6'd47: begin t = -14'sd5536; s = -13'sd266; end
      6'd48: begin t = -14'sd5802; s = -13'sd207; end
      6'd49: begin t = -14'sd6009; s = -13'sd134; end
      6'd50: begin t = -14'sd6143; s = -13'sd85; end
      6'd51: begin t = -14'sd6228; s = -13'sd75; end
      6'd52: begin t = -14'sd6303; s = -13'sd79; end
      6'd53: begin t = -14'sd6382; s = -13'sd45; end
      6'd54: begin t = -14'sd6427; s = 13'sd49; end
      6'd55: begin t = -14'sd6378; s = 13'sd179; end
      6'd56: begin t = -14'sd6199; s = 13'sd278; end
      6'd57: begin t = -14'sd5921; s = 13'sd312; end
      6'd58: begin t = -14'sd5609; s = 13'sd318; end
      6'd59: begin t = -14'sd5291; s = 13'sd394; end
      6'd60: begin t = -14'sd4897; s = 13'sd633; end
      6'd61: begin t = -14'sd4264; s = 13'sd1034; end
      6'd62: begin t = -14'sd3230; s = 13'sd1471; end
      6'd63: begin t = -14'sd1759; s = 13'sd1759; end
      default: begin t = 14'sd0; s = 13'sd0; end
    endcase
  end
endmodule

module voix_rom_verre (
    input  wire [5:0] a,
    output reg  signed [13:0] t,
    output reg  signed [12:0] s
);
  always @(*) begin
    case (a)
      6'd0: begin t = 14'sd0; s = 13'sd3979; end
      6'd1: begin t = 14'sd3979; s = 13'sd2436; end
      6'd2: begin t = 14'sd6415; s = 13'sd183; end
      6'd3: begin t = 14'sd6598; s = -13'sd1617; end
      6'd4: begin t = 14'sd4981; s = -13'sd2167; end
      6'd5: begin t = 14'sd2814; s = -13'sd1441; end
      6'd6: begin t = 14'sd1373; s = -13'sd112; end
      6'd7: begin t = 14'sd1261; s = 13'sd967; end
      6'd8: begin t = 14'sd2228; s = 13'sd1300; end
      6'd9: begin t = 14'sd3528; s = 13'sd989; end
      6'd10: begin t = 14'sd4517; s = 13'sd535; end
      6'd11: begin t = 14'sd5052; s = 13'sd387; end
      6'd12: begin t = 14'sd5439; s = 13'sd617; end
      6'd13: begin t = 14'sd6056; s = 13'sd909; end
      6'd14: begin t = 14'sd6965; s = 13'sd866; end
      6'd15: begin t = 14'sd7831; s = 13'sd360; end
      6'd16: begin t = 14'sd8191; s = -13'sd360; end
      6'd17: begin t = 14'sd7831; s = -13'sd866; end
      6'd18: begin t = 14'sd6965; s = -13'sd909; end
      6'd19: begin t = 14'sd6056; s = -13'sd617; end
      6'd20: begin t = 14'sd5439; s = -13'sd387; end
      6'd21: begin t = 14'sd5052; s = -13'sd535; end
      6'd22: begin t = 14'sd4517; s = -13'sd989; end
      6'd23: begin t = 14'sd3528; s = -13'sd1300; end
      6'd24: begin t = 14'sd2228; s = -13'sd967; end
      6'd25: begin t = 14'sd1261; s = 13'sd112; end
      6'd26: begin t = 14'sd1373; s = 13'sd1441; end
      6'd27: begin t = 14'sd2814; s = 13'sd2167; end
      6'd28: begin t = 14'sd4981; s = 13'sd1617; end
      6'd29: begin t = 14'sd6598; s = -13'sd183; end
      6'd30: begin t = 14'sd6415; s = -13'sd2436; end
      6'd31: begin t = 14'sd3979; s = -13'sd3979; end
      6'd32: begin t = 14'sd0; s = -13'sd3979; end
      6'd33: begin t = -14'sd3979; s = -13'sd2436; end
      6'd34: begin t = -14'sd6415; s = -13'sd183; end
      6'd35: begin t = -14'sd6598; s = 13'sd1617; end
      6'd36: begin t = -14'sd4981; s = 13'sd2167; end
      6'd37: begin t = -14'sd2814; s = 13'sd1441; end
      6'd38: begin t = -14'sd1373; s = 13'sd112; end
      6'd39: begin t = -14'sd1261; s = -13'sd967; end
      6'd40: begin t = -14'sd2228; s = -13'sd1300; end
      6'd41: begin t = -14'sd3528; s = -13'sd989; end
      6'd42: begin t = -14'sd4517; s = -13'sd535; end
      6'd43: begin t = -14'sd5052; s = -13'sd387; end
      6'd44: begin t = -14'sd5439; s = -13'sd617; end
      6'd45: begin t = -14'sd6056; s = -13'sd909; end
      6'd46: begin t = -14'sd6965; s = -13'sd866; end
      6'd47: begin t = -14'sd7831; s = -13'sd360; end
      6'd48: begin t = -14'sd8191; s = 13'sd360; end
      6'd49: begin t = -14'sd7831; s = 13'sd866; end
      6'd50: begin t = -14'sd6965; s = 13'sd909; end
      6'd51: begin t = -14'sd6056; s = 13'sd617; end
      6'd52: begin t = -14'sd5439; s = 13'sd387; end
      6'd53: begin t = -14'sd5052; s = 13'sd535; end
      6'd54: begin t = -14'sd4517; s = 13'sd989; end
      6'd55: begin t = -14'sd3528; s = 13'sd1300; end
      6'd56: begin t = -14'sd2228; s = 13'sd967; end
      6'd57: begin t = -14'sd1261; s = -13'sd112; end
      6'd58: begin t = -14'sd1373; s = -13'sd1441; end
      6'd59: begin t = -14'sd2814; s = -13'sd2167; end
      6'd60: begin t = -14'sd4981; s = -13'sd1617; end
      6'd61: begin t = -14'sd6598; s = 13'sd183; end
      6'd62: begin t = -14'sd6415; s = 13'sd2436; end
      6'd63: begin t = -14'sd3979; s = 13'sd3979; end
      default: begin t = 14'sd0; s = 13'sd0; end
    endcase
  end
endmodule

module voix_rom_perc (
    input  wire [7:0] a,
    output reg  [15:0] v
);
  always @(*) begin
    case (a)
      8'd0: v = 16'd0;
      8'd1: v = 16'd361;
      8'd2: v = 16'd1434;
      8'd3: v = 16'd3186;
      8'd4: v = 16'd5563;
      8'd5: v = 16'd8493;
      8'd6: v = 16'd11888;
      8'd7: v = 16'd15645;
      8'd8: v = 16'd19648;
      8'd9: v = 16'd23777;
      8'd10: v = 16'd27906;
      8'd11: v = 16'd31909;
      8'd12: v = 16'd35665;
      8'd13: v = 16'd39060;
      8'd14: v = 16'd41991;
      8'd15: v = 16'd44368;
      8'd16: v = 16'd46120;
      8'd17: v = 16'd47193;
      8'd18: v = 16'd47554;
      8'd19: v = 16'd46221;
      8'd20: v = 16'd44926;
      8'd21: v = 16'd43667;
      8'd22: v = 16'd42443;
      8'd23: v = 16'd41253;
      8'd24: v = 16'd40097;
      8'd25: v = 16'd38973;
      8'd26: v = 16'd37881;
      8'd27: v = 16'd36819;
      8'd28: v = 16'd35787;
      8'd29: v = 16'd34784;
      8'd30: v = 16'd33809;
      8'd31: v = 16'd32862;
      8'd32: v = 16'd31941;
      8'd33: v = 16'd31046;
      8'd34: v = 16'd30176;
      8'd35: v = 16'd29330;
      8'd36: v = 16'd28508;
      8'd37: v = 16'd27709;
      8'd38: v = 16'd26932;
      8'd39: v = 16'd26177;
      8'd40: v = 16'd25444;
      8'd41: v = 16'd24731;
      8'd42: v = 16'd24038;
      8'd43: v = 16'd23364;
      8'd44: v = 16'd22709;
      8'd45: v = 16'd22073;
      8'd46: v = 16'd21454;
      8'd47: v = 16'd20853;
      8'd48: v = 16'd20268;
      8'd49: v = 16'd19700;
      8'd50: v = 16'd19148;
      8'd51: v = 16'd18611;
      8'd52: v = 16'd18090;
      8'd53: v = 16'd17583;
      8'd54: v = 16'd17090;
      8'd55: v = 16'd16611;
      8'd56: v = 16'd16145;
      8'd57: v = 16'd15693;
      8'd58: v = 16'd15253;
      8'd59: v = 16'd14826;
      8'd60: v = 16'd14410;
      8'd61: v = 16'd14006;
      8'd62: v = 16'd13614;
      8'd63: v = 16'd13232;
      8'd64: v = 16'd12861;
      8'd65: v = 16'd12501;
      8'd66: v = 16'd12150;
      8'd67: v = 16'd11810;
      8'd68: v = 16'd11479;
      8'd69: v = 16'd11157;
      8'd70: v = 16'd10845;
      8'd71: v = 16'd10541;
      8'd72: v = 16'd10245;
      8'd73: v = 16'd9958;
      8'd74: v = 16'd9679;
      8'd75: v = 16'd9408;
      8'd76: v = 16'd9144;
      8'd77: v = 16'd8888;
      8'd78: v = 16'd8639;
      8'd79: v = 16'd8397;
      8'd80: v = 16'd8161;
      8'd81: v = 16'd7932;
      8'd82: v = 16'd7710;
      8'd83: v = 16'd7494;
      8'd84: v = 16'd7284;
      8'd85: v = 16'd7080;
      8'd86: v = 16'd6881;
      8'd87: v = 16'd6689;
      8'd88: v = 16'd6501;
      8'd89: v = 16'd6319;
      8'd90: v = 16'd6142;
      8'd91: v = 16'd5970;
      8'd92: v = 16'd5802;
      8'd93: v = 16'd5640;
      8'd94: v = 16'd5482;
      8'd95: v = 16'd5328;
      8'd96: v = 16'd5179;
      8'd97: v = 16'd5034;
      8'd98: v = 16'd4893;
      8'd99: v = 16'd4755;
      8'd100: v = 16'd4622;
      8'd101: v = 16'd4493;
      8'd102: v = 16'd4367;
      8'd103: v = 16'd4244;
      8'd104: v = 16'd4125;
      8'd105: v = 16'd4010;
      8'd106: v = 16'd3897;
      8'd107: v = 16'd3788;
      8'd108: v = 16'd3682;
      8'd109: v = 16'd3579;
      8'd110: v = 16'd3478;
      8'd111: v = 16'd3381;
      8'd112: v = 16'd3286;
      8'd113: v = 16'd3194;
      8'd114: v = 16'd3105;
      8'd115: v = 16'd3018;
      8'd116: v = 16'd2933;
      8'd117: v = 16'd2851;
      8'd118: v = 16'd2771;
      8'd119: v = 16'd2693;
      8'd120: v = 16'd2618;
      8'd121: v = 16'd2544;
      8'd122: v = 16'd2473;
      8'd123: v = 16'd2404;
      8'd124: v = 16'd2336;
      8'd125: v = 16'd2271;
      8'd126: v = 16'd2207;
      8'd127: v = 16'd2145;
      8'd128: v = 16'd2085;
      8'd129: v = 16'd2027;
      8'd130: v = 16'd1970;
      8'd131: v = 16'd1915;
      8'd132: v = 16'd1861;
      8'd133: v = 16'd1809;
      8'd134: v = 16'd1758;
      8'd135: v = 16'd1709;
      8'd136: v = 16'd1661;
      8'd137: v = 16'd1615;
      8'd138: v = 16'd1569;
      8'd139: v = 16'd1525;
      8'd140: v = 16'd1483;
      8'd141: v = 16'd1441;
      8'd142: v = 16'd1401;
      8'd143: v = 16'd1361;
      8'd144: v = 16'd1323;
      8'd145: v = 16'd1286;
      8'd146: v = 16'd1250;
      8'd147: v = 16'd1215;
      8'd148: v = 16'd1181;
      8'd149: v = 16'd1148;
      8'd150: v = 16'd1116;
      8'd151: v = 16'd1084;
      8'd152: v = 16'd1054;
      8'd153: v = 16'd1025;
      8'd154: v = 16'd996;
      8'd155: v = 16'd968;
      8'd156: v = 16'd941;
      8'd157: v = 16'd914;
      8'd158: v = 16'd889;
      8'd159: v = 16'd864;
      8'd160: v = 16'd840;
      8'd161: v = 16'd816;
      8'd162: v = 16'd793;
      8'd163: v = 16'd771;
      8'd164: v = 16'd749;
      8'd165: v = 16'd728;
      8'd166: v = 16'd708;
      8'd167: v = 16'd688;
      8'd168: v = 16'd669;
      8'd169: v = 16'd650;
      8'd170: v = 16'd632;
      8'd171: v = 16'd614;
      8'd172: v = 16'd597;
      8'd173: v = 16'd580;
      8'd174: v = 16'd564;
      8'd175: v = 16'd548;
      8'd176: v = 16'd533;
      8'd177: v = 16'd518;
      8'd178: v = 16'd503;
      8'd179: v = 16'd489;
      8'd180: v = 16'd476;
      8'd181: v = 16'd451;
      8'd182: v = 16'd406;
      8'd183: v = 16'd347;
      8'd184: v = 16'd278;
      8'd185: v = 16'd206;
      8'd186: v = 16'd139;
      8'd187: v = 16'd80;
      8'd188: v = 16'd36;
      8'd189: v = 16'd9;
      8'd190: v = 16'd0;
      8'd191: v = 16'd0;
      8'd192: v = 16'd0;
      8'd193: v = 16'd0;
      8'd194: v = 16'd0;
      8'd195: v = 16'd0;
      8'd196: v = 16'd0;
      8'd197: v = 16'd0;
      8'd198: v = 16'd0;
      default: v = 16'd0;
    endcase
  end
endmodule

module voix_rom_lin (
    input  wire [4:0] a,
    output reg  [15:0] v
);
  always @(*) begin
    case (a)
      5'd0: v = 16'd65535;
      5'd1: v = 16'd63669;
      5'd2: v = 16'd61857;
      5'd3: v = 16'd60096;
      5'd4: v = 16'd58385;
      5'd5: v = 16'd56723;
      5'd6: v = 16'd55108;
      5'd7: v = 16'd53539;
      5'd8: v = 16'd52015;
      5'd9: v = 16'd50534;
      5'd10: v = 16'd49096;
      5'd11: v = 16'd47698;
      5'd12: v = 16'd46340;
      5'd13: v = 16'd45021;
      5'd14: v = 16'd43739;
      5'd15: v = 16'd42494;
      5'd16: v = 16'd41284;
      5'd17: v = 16'd40109;
      5'd18: v = 16'd38967;
      5'd19: v = 16'd37858;
      5'd20: v = 16'd36780;
      5'd21: v = 16'd35733;
      5'd22: v = 16'd34716;
      5'd23: v = 16'd33728;
      default: v = 16'd0;
    endcase
  end
endmodule

module voix_pixels_essai (
    input  wire [1:0] k,
    output reg  [15:0] f16,
    output reg  [7:0]  att,
    output reg  signed [7:0] ild2,
    output reg  signed [7:0] tau2,
    output reg  [7:0]  p8,
    output reg  [1:0]  timbre,
    output reg  [7:0]  dec
);
  always @(*) begin
    case (k)
      2'd0: begin f16 = 16'd601; att = 8'd24; ild2 = 8'sd12; tau2 = 8'sd29; p8 = 8'd0; timbre = 2'd0; dec = 8'd0; end
      2'd1: begin f16 = 16'd751; att = 8'd24; ild2 = -8'sd8; tau2 = -8'sd19; p8 = 8'd101; timbre = 2'd1; dec = 8'd49; end
      2'd2: begin f16 = 16'd901; att = 8'd24; ild2 = 8'sd0; tau2 = 8'sd0; p8 = 8'd255; timbre = 2'd2; dec = 8'd99; end
      2'd3: begin f16 = 16'd1201; att = 8'd24; ild2 = 8'sd20; tau2 = 8'sd48; p8 = 8'd178; timbre = 2'd3; dec = 8'd148; end
      default: begin f16 = 16'd0; att = 8'd255; ild2 = 8'sd0; tau2 = 8'sd0; p8 = 8'd0; timbre = 2'd0; dec = 8'd0; end
    endcase
  end
endmodule
