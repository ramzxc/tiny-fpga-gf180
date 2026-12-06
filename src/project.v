`include "fpga_config.vh"

module tt_um_tiny_sparse_acc_ramzxc (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input  wire ena,
    input  wire clk,
    input  wire rst_n
);
    // pins
    assign uio_out = 8'b0;
    assign uio_oe  = 8'b0;

    wire config_en = uio_in[4];

    // Two horizontal tracks per row and two vertical tracks per column.
    wire [1:0] hor_0, hor_1, hor_2, hor_3;
    wire [1:0] hor_4, hor_5, hor_6, hor_7;
    wire [1:0] ver_0, ver_1, ver_2;

    // The two digits identify the row and column.
    wire a00, a01, a02, b00, b01, b02, q00, q01, q02;
    wire a10, a11, a12, b10, b11, b12, q10, q11, q12;
    wire a20, a21, a22, b20, b21, b22, q20, q21, q22;
    wire a30, a31, a32, b30, b31, b32, q30, q31, q32;
    wire a40, a41, a42, b40, b41, b42, q40, q41, q42;
    wire a50, a51, a52, b50, b51, b52, q50, q51, q52;
    wire a60, a61, a62, b60, b61, b62, q60, q61, q62;
    wire a70, a71, a72, b70, b71, b72, q70, q71, q72;

    reg [`FPGA_CONFIG_BITS-1:0] config_bits;

    always @(posedge clk) begin
        if (!rst_n) begin
            config_bits <= 0;
        end
        else if (config_en) begin
            config_bits <= {config_bits[`FPGA_CONFIG_BITS-1 - 4:0], uio_in[3:0]};
        end
    end

    // [95:0] holds the LUT tables, in row-major order.
    wire [3:0] lut00 = config_bits[3:0];
    wire [3:0] lut01 = config_bits[7:4];
    wire [3:0] lut02 = config_bits[11:8];

    wire [3:0] lut10 = config_bits[15:12];
    wire [3:0] lut11 = config_bits[19:16];
    wire [3:0] lut12 = config_bits[23:20];

    wire [3:0] lut20 = config_bits[27:24];
    wire [3:0] lut21 = config_bits[31:28];
    wire [3:0] lut22 = config_bits[35:32];

    wire [3:0] lut30 = config_bits[39:36];
    wire [3:0] lut31 = config_bits[43:40];
    wire [3:0] lut32 = config_bits[47:44];

    wire [3:0] lut40 = config_bits[51:48];
    wire [3:0] lut41 = config_bits[55:52];
    wire [3:0] lut42 = config_bits[59:56];

    wire [3:0] lut50 = config_bits[63:60];
    wire [3:0] lut51 = config_bits[67:64];
    wire [3:0] lut52 = config_bits[71:68];

    wire [3:0] lut60 = config_bits[75:72];
    wire [3:0] lut61 = config_bits[79:76];
    wire [3:0] lut62 = config_bits[83:80];

    wire [3:0] lut70 = config_bits[87:84];
    wire [3:0] lut71 = config_bits[91:88];
    wire [3:0] lut72 = config_bits[95:92];

    // [143:96] selects A and [191:144] selects B.
    // Select 0/1 for horizontal track 0/1 or 2/3 for vertical track 0/1.
    wire [1:0] mux_a00 = config_bits[97:96];
    wire [1:0] mux_a01 = config_bits[99:98];
    wire [1:0] mux_a02 = config_bits[101:100];

    wire [1:0] mux_a10 = config_bits[103:102];
    wire [1:0] mux_a11 = config_bits[105:104];
    wire [1:0] mux_a12 = config_bits[107:106];

    wire [1:0] mux_a20 = config_bits[109:108];
    wire [1:0] mux_a21 = config_bits[111:110];
    wire [1:0] mux_a22 = config_bits[113:112];

    wire [1:0] mux_a30 = config_bits[115:114];
    wire [1:0] mux_a31 = config_bits[117:116];
    wire [1:0] mux_a32 = config_bits[119:118];

    wire [1:0] mux_a40 = config_bits[121:120];
    wire [1:0] mux_a41 = config_bits[123:122];
    wire [1:0] mux_a42 = config_bits[125:124];

    wire [1:0] mux_a50 = config_bits[127:126];
    wire [1:0] mux_a51 = config_bits[129:128];
    wire [1:0] mux_a52 = config_bits[131:130];

    wire [1:0] mux_a60 = config_bits[133:132];
    wire [1:0] mux_a61 = config_bits[135:134];
    wire [1:0] mux_a62 = config_bits[137:136];

    wire [1:0] mux_a70 = config_bits[139:138];
    wire [1:0] mux_a71 = config_bits[141:140];
    wire [1:0] mux_a72 = config_bits[143:142];

    wire [1:0] mux_b00 = config_bits[145:144];
    wire [1:0] mux_b01 = config_bits[147:146];
    wire [1:0] mux_b02 = config_bits[149:148];

    wire [1:0] mux_b10 = config_bits[151:150];
    wire [1:0] mux_b11 = config_bits[153:152];
    wire [1:0] mux_b12 = config_bits[155:154];

    wire [1:0] mux_b20 = config_bits[157:156];
    wire [1:0] mux_b21 = config_bits[159:158];
    wire [1:0] mux_b22 = config_bits[161:160];

    wire [1:0] mux_b30 = config_bits[163:162];
    wire [1:0] mux_b31 = config_bits[165:164];
    wire [1:0] mux_b32 = config_bits[167:166];

    wire [1:0] mux_b40 = config_bits[169:168];
    wire [1:0] mux_b41 = config_bits[171:170];
    wire [1:0] mux_b42 = config_bits[173:172];

    wire [1:0] mux_b50 = config_bits[175:174];
    wire [1:0] mux_b51 = config_bits[177:176];
    wire [1:0] mux_b52 = config_bits[179:178];

    wire [1:0] mux_b60 = config_bits[181:180];
    wire [1:0] mux_b61 = config_bits[183:182];
    wire [1:0] mux_b62 = config_bits[185:184];

    wire [1:0] mux_b70 = config_bits[187:186];
    wire [1:0] mux_b71 = config_bits[189:188];
    wire [1:0] mux_b72 = config_bits[191:190];

    wire [3:0] sources00 = {ver_0, hor_0};
    assign a00 = sources00[mux_a00];
    assign b00 = sources00[mux_b00];
    wire [3:0] sources01 = {ver_1, hor_0};
    assign a01 = sources01[mux_a01];
    assign b01 = sources01[mux_b01];
    wire [3:0] sources02 = {ver_2, hor_0};
    assign a02 = sources02[mux_a02];
    assign b02 = sources02[mux_b02];

    wire [3:0] sources10 = {ver_0, hor_1};
    assign a10 = sources10[mux_a10];
    assign b10 = sources10[mux_b10];
    wire [3:0] sources11 = {ver_1, hor_1};
    assign a11 = sources11[mux_a11];
    assign b11 = sources11[mux_b11];
    wire [3:0] sources12 = {ver_2, hor_1};
    assign a12 = sources12[mux_a12];
    assign b12 = sources12[mux_b12];

    wire [3:0] sources20 = {ver_0, hor_2};
    assign a20 = sources20[mux_a20];
    assign b20 = sources20[mux_b20];
    wire [3:0] sources21 = {ver_1, hor_2};
    assign a21 = sources21[mux_a21];
    assign b21 = sources21[mux_b21];
    wire [3:0] sources22 = {ver_2, hor_2};
    assign a22 = sources22[mux_a22];
    assign b22 = sources22[mux_b22];

    wire [3:0] sources30 = {ver_0, hor_3};
    assign a30 = sources30[mux_a30];
    assign b30 = sources30[mux_b30];
    wire [3:0] sources31 = {ver_1, hor_3};
    assign a31 = sources31[mux_a31];
    assign b31 = sources31[mux_b31];
    wire [3:0] sources32 = {ver_2, hor_3};
    assign a32 = sources32[mux_a32];
    assign b32 = sources32[mux_b32];

    wire [3:0] sources40 = {ver_0, hor_4};
    assign a40 = sources40[mux_a40];
    assign b40 = sources40[mux_b40];
    wire [3:0] sources41 = {ver_1, hor_4};
    assign a41 = sources41[mux_a41];
    assign b41 = sources41[mux_b41];
    wire [3:0] sources42 = {ver_2, hor_4};
    assign a42 = sources42[mux_a42];
    assign b42 = sources42[mux_b42];

    wire [3:0] sources50 = {ver_0, hor_5};
    assign a50 = sources50[mux_a50];
    assign b50 = sources50[mux_b50];
    wire [3:0] sources51 = {ver_1, hor_5};
    assign a51 = sources51[mux_a51];
    assign b51 = sources51[mux_b51];
    wire [3:0] sources52 = {ver_2, hor_5};
    assign a52 = sources52[mux_a52];
    assign b52 = sources52[mux_b52];

    wire [3:0] sources60 = {ver_0, hor_6};
    assign a60 = sources60[mux_a60];
    assign b60 = sources60[mux_b60];
    wire [3:0] sources61 = {ver_1, hor_6};
    assign a61 = sources61[mux_a61];
    assign b61 = sources61[mux_b61];
    wire [3:0] sources62 = {ver_2, hor_6};
    assign a62 = sources62[mux_a62];
    assign b62 = sources62[mux_b62];

    wire [3:0] sources70 = {ver_0, hor_7};
    assign a70 = sources70[mux_a70];
    assign b70 = sources70[mux_b70];
    wire [3:0] sources71 = {ver_1, hor_7};
    assign a71 = sources71[mux_a71];
    assign b71 = sources71[mux_b71];
    wire [3:0] sources72 = {ver_2, hor_7};
    assign a72 = sources72[mux_a72];
    assign b72 = sources72[mux_b72];

    // [223:192] selects the horizontal track drivers.
    // Select 0 for the external input and 1-3 for the Q outputs in this row.
    wire [3:0] hor_sources_0 = {q02, q01, q00, ui_in[0]};
    assign hor_0[0] = hor_sources_0[config_bits[193:192]];
    assign hor_0[1] = hor_sources_0[config_bits[195:194]];

    wire [3:0] hor_sources_1 = {q12, q11, q10, ui_in[1]};
    assign hor_1[0] = hor_sources_1[config_bits[197:196]];
    assign hor_1[1] = hor_sources_1[config_bits[199:198]];

    wire [3:0] hor_sources_2 = {q22, q21, q20, ui_in[2]};
    assign hor_2[0] = hor_sources_2[config_bits[201:200]];
    assign hor_2[1] = hor_sources_2[config_bits[203:202]];

    wire [3:0] hor_sources_3 = {q32, q31, q30, ui_in[3]};
    assign hor_3[0] = hor_sources_3[config_bits[205:204]];
    assign hor_3[1] = hor_sources_3[config_bits[207:206]];

    wire [3:0] hor_sources_4 = {q42, q41, q40, ui_in[0]};
    assign hor_4[0] = hor_sources_4[config_bits[209:208]];
    assign hor_4[1] = hor_sources_4[config_bits[211:210]];

    wire [3:0] hor_sources_5 = {q52, q51, q50, ui_in[1]};
    assign hor_5[0] = hor_sources_5[config_bits[213:212]];
    assign hor_5[1] = hor_sources_5[config_bits[215:214]];

    wire [3:0] hor_sources_6 = {q62, q61, q60, ui_in[2]};
    assign hor_6[0] = hor_sources_6[config_bits[217:216]];
    assign hor_6[1] = hor_sources_6[config_bits[219:218]];

    wire [3:0] hor_sources_7 = {q72, q71, q70, ui_in[3]};
    assign hor_7[0] = hor_sources_7[config_bits[221:220]];
    assign hor_7[1] = hor_sources_7[config_bits[223:222]];

    // [253:224] selects the vertical track drivers.
    // Select 0 for the external column input, 1-8 for Q outputs in this column,
    // 9-24 for horizontal tracks (row 0 first), or 25 for ui_in[7].
    // Config bits [255:254] are padding for 4-bit transfers.
    wire [15:0] hor_tracks = {hor_7, hor_6, hor_5, hor_4,
                              hor_3, hor_2, hor_1, hor_0};

    wire [31:0] ver_sources_0 = {6'b0, ui_in[7], hor_tracks, q70, q60, q50, q40,
                                     q30, q20, q10, q00, ui_in[4]};
    assign ver_0[0] = ver_sources_0[config_bits[228:224]];
    assign ver_0[1] = ver_sources_0[config_bits[233:229]];

    wire [31:0] ver_sources_1 = {6'b0, ui_in[7], hor_tracks, q71, q61, q51, q41,
                                     q31, q21, q11, q01, ui_in[5]};
    assign ver_1[0] = ver_sources_1[config_bits[238:234]];
    assign ver_1[1] = ver_sources_1[config_bits[243:239]];

    wire [31:0] ver_sources_2 = {6'b0, ui_in[7], hor_tracks, q72, q62, q52, q42,
                                     q32, q22, q12, q02, ui_in[6]};
    assign ver_2[0] = ver_sources_2[config_bits[248:244]];
    assign ver_2[1] = ver_sources_2[config_bits[253:249]];

    logic_block block00 (
        .clk(clk),
        .rst_n(rst_n),
        .config_en(config_en),
        .a(a00),
        .b(b00),
        .lut_cfg(lut00),
        .q(q00)
    );

    logic_block block01 (
        .clk(clk),
        .rst_n(rst_n),
        .config_en(config_en),
        .a(a01),
        .b(b01),
        .lut_cfg(lut01),
        .q(q01)
    );

    logic_block block02 (
        .clk(clk),
        .rst_n(rst_n),
        .config_en(config_en),
        .a(a02),
        .b(b02),
        .lut_cfg(lut02),
        .q(q02)
    );

    logic_block block10 (
        .clk(clk),
        .rst_n(rst_n),
        .config_en(config_en),
        .a(a10),
        .b(b10),
        .lut_cfg(lut10),
        .q(q10)
    );

    logic_block block11 (
        .clk(clk),
        .rst_n(rst_n),
        .config_en(config_en),
        .a(a11),
        .b(b11),
        .lut_cfg(lut11),
        .q(q11)
    );

    logic_block block12 (
        .clk(clk),
        .rst_n(rst_n),
        .config_en(config_en),
        .a(a12),
        .b(b12),
        .lut_cfg(lut12),
        .q(q12)
    );

    logic_block block20 (
        .clk(clk),
        .rst_n(rst_n),
        .config_en(config_en),
        .a(a20),
        .b(b20),
        .lut_cfg(lut20),
        .q(q20)
    );

    logic_block block21 (
        .clk(clk),
        .rst_n(rst_n),
        .config_en(config_en),
        .a(a21),
        .b(b21),
        .lut_cfg(lut21),
        .q(q21)
    );

    logic_block block22 (
        .clk(clk),
        .rst_n(rst_n),
        .config_en(config_en),
        .a(a22),
        .b(b22),
        .lut_cfg(lut22),
        .q(q22)
    );

    logic_block block30 (
        .clk(clk),
        .rst_n(rst_n),
        .config_en(config_en),
        .a(a30),
        .b(b30),
        .lut_cfg(lut30),
        .q(q30)
    );

    logic_block block31 (
        .clk(clk),
        .rst_n(rst_n),
        .config_en(config_en),
        .a(a31),
        .b(b31),
        .lut_cfg(lut31),
        .q(q31)
    );

    logic_block block32 (
        .clk(clk),
        .rst_n(rst_n),
        .config_en(config_en),
        .a(a32),
        .b(b32),
        .lut_cfg(lut32),
        .q(q32)
    );

    logic_block block40 (
        .clk(clk),
        .rst_n(rst_n),
        .config_en(config_en),
        .a(a40),
        .b(b40),
        .lut_cfg(lut40),
        .q(q40)
    );

    logic_block block41 (
        .clk(clk),
        .rst_n(rst_n),
        .config_en(config_en),
        .a(a41),
        .b(b41),
        .lut_cfg(lut41),
        .q(q41)
    );

    logic_block block42 (
        .clk(clk),
        .rst_n(rst_n),
        .config_en(config_en),
        .a(a42),
        .b(b42),
        .lut_cfg(lut42),
        .q(q42)
    );

    logic_block block50 (
        .clk(clk),
        .rst_n(rst_n),
        .config_en(config_en),
        .a(a50),
        .b(b50),
        .lut_cfg(lut50),
        .q(q50)
    );

    logic_block block51 (
        .clk(clk),
        .rst_n(rst_n),
        .config_en(config_en),
        .a(a51),
        .b(b51),
        .lut_cfg(lut51),
        .q(q51)
    );

    logic_block block52 (
        .clk(clk),
        .rst_n(rst_n),
        .config_en(config_en),
        .a(a52),
        .b(b52),
        .lut_cfg(lut52),
        .q(q52)
    );

    logic_block block60 (
        .clk(clk),
        .rst_n(rst_n),
        .config_en(config_en),
        .a(a60),
        .b(b60),
        .lut_cfg(lut60),
        .q(q60)
    );

    logic_block block61 (
        .clk(clk),
        .rst_n(rst_n),
        .config_en(config_en),
        .a(a61),
        .b(b61),
        .lut_cfg(lut61),
        .q(q61)
    );

    logic_block block62 (
        .clk(clk),
        .rst_n(rst_n),
        .config_en(config_en),
        .a(a62),
        .b(b62),
        .lut_cfg(lut62),
        .q(q62)
    );

    logic_block block70 (
        .clk(clk),
        .rst_n(rst_n),
        .config_en(config_en),
        .a(a70),
        .b(b70),
        .lut_cfg(lut70),
        .q(q70)
    );

    logic_block block71 (
        .clk(clk),
        .rst_n(rst_n),
        .config_en(config_en),
        .a(a71),
        .b(b71),
        .lut_cfg(lut71),
        .q(q71)
    );

    logic_block block72 (
        .clk(clk),
        .rst_n(rst_n),
        .config_en(config_en),
        .a(a72),
        .b(b72),
        .lut_cfg(lut72),
        .q(q72)
    );

    // Read eight Q outputs at a time. Bank 3 outputs zero.
    wire [31:0] output_banks = {8'b0, q72, q71, q70, q62, q61, q60, q52, q51, q50,
                                 q42, q41, q40, q32, q31, q30, q22, q21, q20,
                                 q12, q11, q10, q02, q01, q00};

    assign uo_out = output_banks[8 * uio_in[6:5] +: 8];
endmodule
