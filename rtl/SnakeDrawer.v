`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company:         Tel Aviv University
// Engineer:        Mickey Wolf & Omri Rozenblum
// 
// Create Date: 12.05.2025 14:39:22
// Design Name: Snake
// Module Name: SnakeDrawer
// Project Name: Snake
// Target Devices: Xilinx BASYS3 Board, FPGA model XC7A35T-lcpg236C
// Tool Versions: Vivado 2023.2
// Description: 
//    Handles snake game logic and VGA rendering.
//    - Maintains snake body as arrays of X/Y coordinates
//    - Detects food collisions and snake growth
//    - Detects collisions with walls or self (game over)
//    - Outputs RGB pixel values based on VGA coordinates
//    - Sends ate_food pulse to score display when food is consumed
//
// Dependencies: LFSR, Control
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module SnakeDrawer(
    input pixel_clk,
    input game_clk,
    input rstn,
    input [1:0] new_direction,
    input key_pressed,
    input [10:0] XCoord,
    input [10:0] YCoord,
    output reg [11:0] pixel_color,
    output reg ate_food, // pulse
    output reg gameover
);

    // Direction encodings
    localparam UP    = 2'b01;
    localparam DOWN  = 2'b11;
    localparam RIGHT = 2'b00;
    localparam LEFT  = 2'b10;
    
    // VGA colors
    localparam VGA_BLACK = 12'b000000000000;
    localparam VGA_GREEN = 12'b000011110000;
    localparam VGA_RED   = 12'b111100000000;
    localparam VGA_PINK  = 12'b111101101111;
    localparam VGA_BLUE  = 12'b000000001111;
    localparam VGA_WHITE  = 12'b111111111111;

    // Display dimensions
    localparam SCREEN_WIDTH = 100;
    localparam SCREEN_HEIGHT = 75;

    localparam CENTER_X = SCREEN_WIDTH / 2;
    localparam CENTER_Y = SCREEN_HEIGHT / 2;

    // Snake buffer
    reg [6:0] snake_x [0:99];
    reg [6:0] snake_y [0:99];
    reg [7:0] snake_len;

    // Direction, food
    reg [1:0] snake_direction;
    reg [6:0] food_xcoord;
    reg [6:0] food_ycoord;
    
    // game over registers
    reg gameover_state;
    reg [5:0] gameover_cnt;
    reg [6:0] gameover_screen_x [383:0];
    reg [6:0] gameover_screen_y [383:0];
    reg [6:0] gameover_border1_x [89:0];
    reg [6:0] gameover_border1_y [89:0];
    reg [6:0] gameover_border2_x [89:0];
    reg [6:0] gameover_border2_y [89:0];
    
    initial begin // Coordinates for game over screen
        gameover_screen_x[0] = 7'd32;	    gameover_screen_y[0] = 7'd26; 
        gameover_screen_x[1] = 7'd33;	    gameover_screen_y[1] = 7'd26;
        gameover_screen_x[2] = 7'd34;	    gameover_screen_y[2] = 7'd26;
        gameover_screen_x[3] = 7'd35;	    gameover_screen_y[3] = 7'd26;
        gameover_screen_x[4] = 7'd42;	    gameover_screen_y[4] = 7'd26;
        gameover_screen_x[5] = 7'd43;	    gameover_screen_y[5] = 7'd26;
        gameover_screen_x[6] = 7'd44;	    gameover_screen_y[6] = 7'd26;
        gameover_screen_x[7] = 7'd45;	    gameover_screen_y[7] = 7'd26;
        gameover_screen_x[8] = 7'd50;	    gameover_screen_y[8] = 7'd26;
        gameover_screen_x[9] = 7'd51;	    gameover_screen_y[9] = 7'd26;
        gameover_screen_x[10] = 7'd58;	    gameover_screen_y[10] = 7'd26;
        gameover_screen_x[11] = 7'd59;	    gameover_screen_y[11] = 7'd26;
        gameover_screen_x[12] = 7'd62;	    gameover_screen_y[12] = 7'd26;
        gameover_screen_x[13] = 7'd63;	    gameover_screen_y[13] = 7'd26;
        gameover_screen_x[14] = 7'd64;	    gameover_screen_y[14] = 7'd26;
        gameover_screen_x[15] = 7'd65;	    gameover_screen_y[15] = 7'd26;
        gameover_screen_x[16] = 7'd66;	    gameover_screen_y[16] = 7'd26;
        gameover_screen_x[17] = 7'd67;	    gameover_screen_y[17] = 7'd26;
        gameover_screen_x[18] = 7'd68;	    gameover_screen_y[18] = 7'd26;
        gameover_screen_x[19] = 7'd69;	    gameover_screen_y[19] = 7'd26;
        gameover_screen_x[20] = 7'd32;	    gameover_screen_y[20] = 7'd27;
        gameover_screen_x[21] = 7'd33;	    gameover_screen_y[21] = 7'd27;
        gameover_screen_x[22] = 7'd34;	    gameover_screen_y[22] = 7'd27;
        gameover_screen_x[23] = 7'd35;	    gameover_screen_y[23] = 7'd27;
        gameover_screen_x[24] = 7'd42;	    gameover_screen_y[24] = 7'd27;
        gameover_screen_x[25] = 7'd43;	    gameover_screen_y[25] = 7'd27;
        gameover_screen_x[26] = 7'd44;	    gameover_screen_y[26] = 7'd27;
        gameover_screen_x[27] = 7'd45;	    gameover_screen_y[27] = 7'd27;
        gameover_screen_x[28] = 7'd50;	    gameover_screen_y[28] = 7'd27;
        gameover_screen_x[29] = 7'd51;	    gameover_screen_y[29] = 7'd27;
        gameover_screen_x[30] = 7'd58;	    gameover_screen_y[30] = 7'd27;
        gameover_screen_x[31] = 7'd59;	    gameover_screen_y[31] = 7'd27;
        gameover_screen_x[32] = 7'd62;	    gameover_screen_y[32] = 7'd27;
        gameover_screen_x[33] = 7'd63;	    gameover_screen_y[33] = 7'd27;
        gameover_screen_x[34] = 7'd64;	    gameover_screen_y[34] = 7'd27;
        gameover_screen_x[35] = 7'd65;	    gameover_screen_y[35] = 7'd27;
        gameover_screen_x[36] = 7'd66;	    gameover_screen_y[36] = 7'd27;
        gameover_screen_x[37] = 7'd67;	    gameover_screen_y[37] = 7'd27;
        gameover_screen_x[38] = 7'd68;	    gameover_screen_y[38] = 7'd27;
        gameover_screen_x[39] = 7'd69;	    gameover_screen_y[39] = 7'd27;
        gameover_screen_x[40] = 7'd30;	    gameover_screen_y[40] = 7'd28;
        gameover_screen_x[41] = 7'd31;	    gameover_screen_y[41] = 7'd28;
        gameover_screen_x[42] = 7'd40;	    gameover_screen_y[42] = 7'd28;
        gameover_screen_x[43] = 7'd41;	    gameover_screen_y[43] = 7'd28;
        gameover_screen_x[44] = 7'd46;	    gameover_screen_y[44] = 7'd28;
        gameover_screen_x[45] = 7'd47;	    gameover_screen_y[45] = 7'd28;
        gameover_screen_x[46] = 7'd50;	    gameover_screen_y[46] = 7'd28;
        gameover_screen_x[47] = 7'd51;	    gameover_screen_y[47] = 7'd28;
        gameover_screen_x[48] = 7'd52;	    gameover_screen_y[48] = 7'd28;
        gameover_screen_x[49] = 7'd53;	    gameover_screen_y[49] = 7'd28;
        gameover_screen_x[50] = 7'd56;	    gameover_screen_y[50] = 7'd28;
        gameover_screen_x[51] = 7'd57;	    gameover_screen_y[51] = 7'd28;
        gameover_screen_x[52] = 7'd58;	    gameover_screen_y[52] = 7'd28;
        gameover_screen_x[53] = 7'd59;	    gameover_screen_y[53] = 7'd28;
        gameover_screen_x[54] = 7'd62;	    gameover_screen_y[54] = 7'd28;
        gameover_screen_x[55] = 7'd63;	    gameover_screen_y[55] = 7'd28;
        gameover_screen_x[56] = 7'd30;	    gameover_screen_y[56] = 7'd29;
        gameover_screen_x[57] = 7'd31;	    gameover_screen_y[57] = 7'd29;
        gameover_screen_x[58] = 7'd40;	    gameover_screen_y[58] = 7'd29;
        gameover_screen_x[59] = 7'd41;	    gameover_screen_y[59] = 7'd29;
        gameover_screen_x[60] = 7'd46;	    gameover_screen_y[60] = 7'd29;
        gameover_screen_x[61] = 7'd47;	    gameover_screen_y[61] = 7'd29;
        gameover_screen_x[62] = 7'd50;	    gameover_screen_y[62] = 7'd29;
        gameover_screen_x[63] = 7'd51;	    gameover_screen_y[63] = 7'd29;
        gameover_screen_x[64] = 7'd52;	    gameover_screen_y[64] = 7'd29;
        gameover_screen_x[65] = 7'd53;	    gameover_screen_y[65] = 7'd29;
        gameover_screen_x[66] = 7'd56;	    gameover_screen_y[66] = 7'd29;
        gameover_screen_x[67] = 7'd57;	    gameover_screen_y[67] = 7'd29;
        gameover_screen_x[68] = 7'd58;	    gameover_screen_y[68] = 7'd29;
        gameover_screen_x[69] = 7'd59;	    gameover_screen_y[69] = 7'd29;
        gameover_screen_x[70] = 7'd62;	    gameover_screen_y[70] = 7'd29;
        gameover_screen_x[71] = 7'd63;	    gameover_screen_y[71] = 7'd29;
        gameover_screen_x[72] = 7'd30;	    gameover_screen_y[72] = 7'd30;
        gameover_screen_x[73] = 7'd31;	    gameover_screen_y[73] = 7'd30;
        gameover_screen_x[74] = 7'd34;	    gameover_screen_y[74] = 7'd30;
        gameover_screen_x[75] = 7'd35;	    gameover_screen_y[75] = 7'd30;
        gameover_screen_x[76] = 7'd36;	    gameover_screen_y[76] = 7'd30;
        gameover_screen_x[77] = 7'd37;	    gameover_screen_y[77] = 7'd30;
        gameover_screen_x[78] = 7'd40;	    gameover_screen_y[78] = 7'd30;
        gameover_screen_x[79] = 7'd41;	    gameover_screen_y[79] = 7'd30;
        gameover_screen_x[80] = 7'd42;	    gameover_screen_y[80] = 7'd30;
        gameover_screen_x[81] = 7'd43;	    gameover_screen_y[81] = 7'd30;
        gameover_screen_x[82] = 7'd44;	    gameover_screen_y[82] = 7'd30;
        gameover_screen_x[83] = 7'd45;	    gameover_screen_y[83] = 7'd30;
        gameover_screen_x[84] = 7'd46;	    gameover_screen_y[84] = 7'd30;
        gameover_screen_x[85] = 7'd47;	    gameover_screen_y[85] = 7'd30;
        gameover_screen_x[86] = 7'd50;	    gameover_screen_y[86] = 7'd30;
        gameover_screen_x[87] = 7'd51;	    gameover_screen_y[87] = 7'd30;
        gameover_screen_x[88] = 7'd54;	    gameover_screen_y[88] = 7'd30;
        gameover_screen_x[89] = 7'd55;	    gameover_screen_y[89] = 7'd30;
        gameover_screen_x[90] = 7'd58;	    gameover_screen_y[90] = 7'd30;
        gameover_screen_x[91] = 7'd59;	    gameover_screen_y[91] = 7'd30;
        gameover_screen_x[92] = 7'd62;	    gameover_screen_y[92] = 7'd30;
        gameover_screen_x[93] = 7'd63;	    gameover_screen_y[93] = 7'd30;
        gameover_screen_x[94] = 7'd64;	    gameover_screen_y[94] = 7'd30;
        gameover_screen_x[95] = 7'd65;	    gameover_screen_y[95] = 7'd30;
        gameover_screen_x[96] = 7'd66;	    gameover_screen_y[96] = 7'd30;
        gameover_screen_x[97] = 7'd67;	    gameover_screen_y[97] = 7'd30;
        gameover_screen_x[98] = 7'd30;	    gameover_screen_y[98] = 7'd31;
        gameover_screen_x[99] = 7'd31;	    gameover_screen_y[99] = 7'd31;
        gameover_screen_x[100] = 7'd34;	    gameover_screen_y[100] = 7'd31;
        gameover_screen_x[101] = 7'd35;	    gameover_screen_y[101] = 7'd31;
        gameover_screen_x[102] = 7'd36;	    gameover_screen_y[102] = 7'd31;
        gameover_screen_x[103] = 7'd37;	    gameover_screen_y[103] = 7'd31;
        gameover_screen_x[104] = 7'd40;	    gameover_screen_y[104] = 7'd31;
        gameover_screen_x[105] = 7'd41;	    gameover_screen_y[105] = 7'd31;
        gameover_screen_x[106] = 7'd42;	    gameover_screen_y[106] = 7'd31;
        gameover_screen_x[107] = 7'd43;	    gameover_screen_y[107] = 7'd31;
        gameover_screen_x[108] = 7'd44;	    gameover_screen_y[108] = 7'd31;
        gameover_screen_x[109] = 7'd45;	    gameover_screen_y[109] = 7'd31;
        gameover_screen_x[110] = 7'd46;	    gameover_screen_y[110] = 7'd31;
        gameover_screen_x[111] = 7'd47;	    gameover_screen_y[111] = 7'd31;
        gameover_screen_x[112] = 7'd50;	    gameover_screen_y[112] = 7'd31;
        gameover_screen_x[113] = 7'd51;	    gameover_screen_y[113] = 7'd31;
        gameover_screen_x[114] = 7'd54;	    gameover_screen_y[114] = 7'd31;
        gameover_screen_x[115] = 7'd55;	    gameover_screen_y[115] = 7'd31;
        gameover_screen_x[116] = 7'd58;	    gameover_screen_y[116] = 7'd31;
        gameover_screen_x[117] = 7'd59;	    gameover_screen_y[117] = 7'd31;
        gameover_screen_x[118] = 7'd62;	    gameover_screen_y[118] = 7'd31;
        gameover_screen_x[119] = 7'd63;	    gameover_screen_y[119] = 7'd31;
        gameover_screen_x[120] = 7'd64;	    gameover_screen_y[120] = 7'd31;
        gameover_screen_x[121] = 7'd65;	    gameover_screen_y[121] = 7'd31;
        gameover_screen_x[122] = 7'd66;	    gameover_screen_y[122] = 7'd31;
        gameover_screen_x[123] = 7'd67;	    gameover_screen_y[123] = 7'd31;
        gameover_screen_x[124] = 7'd30;	    gameover_screen_y[124] = 7'd32;
        gameover_screen_x[125] = 7'd31;	    gameover_screen_y[125] = 7'd32;
        gameover_screen_x[126] = 7'd36;	    gameover_screen_y[126] = 7'd32;
        gameover_screen_x[127] = 7'd37;	    gameover_screen_y[127] = 7'd32;
        gameover_screen_x[128] = 7'd40;	    gameover_screen_y[128] = 7'd32;
        gameover_screen_x[129] = 7'd41;	    gameover_screen_y[129] = 7'd32;
        gameover_screen_x[130] = 7'd46;	    gameover_screen_y[130] = 7'd32;
        gameover_screen_x[131] = 7'd47;	    gameover_screen_y[131] = 7'd32;
        gameover_screen_x[132] = 7'd50;	    gameover_screen_y[132] = 7'd32;
        gameover_screen_x[133] = 7'd51;	    gameover_screen_y[133] = 7'd32;
        gameover_screen_x[134] = 7'd58;	    gameover_screen_y[134] = 7'd32;
        gameover_screen_x[135] = 7'd59;	    gameover_screen_y[135] = 7'd32;
        gameover_screen_x[136] = 7'd62;	    gameover_screen_y[136] = 7'd32;
        gameover_screen_x[137] = 7'd63;	    gameover_screen_y[137] = 7'd32;
        gameover_screen_x[138] = 7'd30;	    gameover_screen_y[138] = 7'd33;
        gameover_screen_x[139] = 7'd31;	    gameover_screen_y[139] = 7'd33;
        gameover_screen_x[140] = 7'd36;	    gameover_screen_y[140] = 7'd33;
        gameover_screen_x[141] = 7'd37;	    gameover_screen_y[141] = 7'd33;
        gameover_screen_x[142] = 7'd40;	    gameover_screen_y[142] = 7'd33;
        gameover_screen_x[143] = 7'd41;	    gameover_screen_y[143] = 7'd33;
        gameover_screen_x[144] = 7'd46;	    gameover_screen_y[144] = 7'd33;
        gameover_screen_x[145] = 7'd47;	    gameover_screen_y[145] = 7'd33;
        gameover_screen_x[146] = 7'd50;	    gameover_screen_y[146] = 7'd33;
        gameover_screen_x[147] = 7'd51;	    gameover_screen_y[147] = 7'd33;
        gameover_screen_x[148] = 7'd58;	    gameover_screen_y[148] = 7'd33;
        gameover_screen_x[149] = 7'd59;	    gameover_screen_y[149] = 7'd33;
        gameover_screen_x[150] = 7'd62;	    gameover_screen_y[150] = 7'd33;
        gameover_screen_x[151] = 7'd63;	    gameover_screen_y[151] = 7'd33;
        gameover_screen_x[152] = 7'd32;	    gameover_screen_y[152] = 7'd34;
        gameover_screen_x[153] = 7'd33;	    gameover_screen_y[153] = 7'd34;
        gameover_screen_x[154] = 7'd34;	    gameover_screen_y[154] = 7'd34;
        gameover_screen_x[155] = 7'd35;	    gameover_screen_y[155] = 7'd34;
        gameover_screen_x[156] = 7'd40;	    gameover_screen_y[156] = 7'd34;
        gameover_screen_x[157] = 7'd41;	    gameover_screen_y[157] = 7'd34;
        gameover_screen_x[158] = 7'd46;	    gameover_screen_y[158] = 7'd34;
        gameover_screen_x[159] = 7'd47;	    gameover_screen_y[159] = 7'd34;
        gameover_screen_x[160] = 7'd50;	    gameover_screen_y[160] = 7'd34;
        gameover_screen_x[161] = 7'd51;	    gameover_screen_y[161] = 7'd34;
        gameover_screen_x[162] = 7'd58;	    gameover_screen_y[162] = 7'd34;
        gameover_screen_x[163] = 7'd59;	    gameover_screen_y[163] = 7'd34;
        gameover_screen_x[164] = 7'd62;	    gameover_screen_y[164] = 7'd34;
        gameover_screen_x[165] = 7'd63;	    gameover_screen_y[165] = 7'd34;
        gameover_screen_x[166] = 7'd64;	    gameover_screen_y[166] = 7'd34;
        gameover_screen_x[167] = 7'd65;	    gameover_screen_y[167] = 7'd34;
        gameover_screen_x[168] = 7'd66;	    gameover_screen_y[168] = 7'd34;
        gameover_screen_x[169] = 7'd67;	    gameover_screen_y[169] = 7'd34;
        gameover_screen_x[170] = 7'd68;	    gameover_screen_y[170] = 7'd34;
        gameover_screen_x[171] = 7'd69;	    gameover_screen_y[171] = 7'd34;
        gameover_screen_x[172] = 7'd32;	    gameover_screen_y[172] = 7'd35;
        gameover_screen_x[173] = 7'd33;	    gameover_screen_y[173] = 7'd35;
        gameover_screen_x[174] = 7'd34;	    gameover_screen_y[174] = 7'd35;
        gameover_screen_x[175] = 7'd35;	    gameover_screen_y[175] = 7'd35;
        gameover_screen_x[176] = 7'd40;	    gameover_screen_y[176] = 7'd35;
        gameover_screen_x[177] = 7'd41;	    gameover_screen_y[177] = 7'd35;
        gameover_screen_x[178] = 7'd46;	    gameover_screen_y[178] = 7'd35;
        gameover_screen_x[179] = 7'd47;	    gameover_screen_y[179] = 7'd35;
        gameover_screen_x[180] = 7'd50;	    gameover_screen_y[180] = 7'd35;
        gameover_screen_x[181] = 7'd51;	    gameover_screen_y[181] = 7'd35;
        gameover_screen_x[182] = 7'd58;	    gameover_screen_y[182] = 7'd35;
        gameover_screen_x[183] = 7'd59;	    gameover_screen_y[183] = 7'd35;
        gameover_screen_x[184] = 7'd62;	    gameover_screen_y[184] = 7'd35;
        gameover_screen_x[185] = 7'd63;	    gameover_screen_y[185] = 7'd35;
        gameover_screen_x[186] = 7'd64;	    gameover_screen_y[186] = 7'd35;
        gameover_screen_x[187] = 7'd65;	    gameover_screen_y[187] = 7'd35;
        gameover_screen_x[188] = 7'd66;	    gameover_screen_y[188] = 7'd35;
        gameover_screen_x[189] = 7'd67;	    gameover_screen_y[189] = 7'd35;
        gameover_screen_x[190] = 7'd68;	    gameover_screen_y[190] = 7'd35;
        gameover_screen_x[191] = 7'd69;	    gameover_screen_y[191] = 7'd35;
        gameover_screen_x[192] = 7'd32;	    gameover_screen_y[192] = 7'd38;
        gameover_screen_x[193] = 7'd33;	    gameover_screen_y[193] = 7'd38;
        gameover_screen_x[194] = 7'd34;	    gameover_screen_y[194] = 7'd38;
        gameover_screen_x[195] = 7'd35;	    gameover_screen_y[195] = 7'd38;
        gameover_screen_x[196] = 7'd40;	    gameover_screen_y[196] = 7'd38;
        gameover_screen_x[197] = 7'd41;	    gameover_screen_y[197] = 7'd38;
        gameover_screen_x[198] = 7'd48;	    gameover_screen_y[198] = 7'd38;
        gameover_screen_x[199] = 7'd49;	    gameover_screen_y[199] = 7'd38;
        gameover_screen_x[200] = 7'd52;	    gameover_screen_y[200] = 7'd38;
        gameover_screen_x[201] = 7'd53;	    gameover_screen_y[201] = 7'd38;
        gameover_screen_x[202] = 7'd54;	    gameover_screen_y[202] = 7'd38;
        gameover_screen_x[203] = 7'd55;	    gameover_screen_y[203] = 7'd38;
        gameover_screen_x[204] = 7'd56;	    gameover_screen_y[204] = 7'd38;
        gameover_screen_x[205] = 7'd57;	    gameover_screen_y[205] = 7'd38;
        gameover_screen_x[206] = 7'd58;	    gameover_screen_y[206] = 7'd38;
        gameover_screen_x[207] = 7'd59;	    gameover_screen_y[207] = 7'd38;
        gameover_screen_x[208] = 7'd62;	    gameover_screen_y[208] = 7'd38;
        gameover_screen_x[209] = 7'd63;	    gameover_screen_y[209] = 7'd38;
        gameover_screen_x[210] = 7'd64;	    gameover_screen_y[210] = 7'd38;
        gameover_screen_x[211] = 7'd65;	    gameover_screen_y[211] = 7'd38;
        gameover_screen_x[212] = 7'd66;	    gameover_screen_y[212] = 7'd38;
        gameover_screen_x[213] = 7'd67;	    gameover_screen_y[213] = 7'd38;
        gameover_screen_x[214] = 7'd74;	    gameover_screen_y[214] = 7'd38;
        gameover_screen_x[215] = 7'd75;	    gameover_screen_y[215] = 7'd38;
        gameover_screen_x[216] = 7'd32;	    gameover_screen_y[216] = 7'd39;
        gameover_screen_x[217] = 7'd33;	    gameover_screen_y[217] = 7'd39;
        gameover_screen_x[218] = 7'd34;	    gameover_screen_y[218] = 7'd39;
        gameover_screen_x[219] = 7'd35;	    gameover_screen_y[219] = 7'd39;
        gameover_screen_x[220] = 7'd40;	    gameover_screen_y[220] = 7'd39;
        gameover_screen_x[221] = 7'd41;	    gameover_screen_y[221] = 7'd39;
        gameover_screen_x[222] = 7'd48;	    gameover_screen_y[222] = 7'd39;
        gameover_screen_x[223] = 7'd49;	    gameover_screen_y[223] = 7'd39;
        gameover_screen_x[224] = 7'd52;	    gameover_screen_y[224] = 7'd39;
        gameover_screen_x[225] = 7'd53;	    gameover_screen_y[225] = 7'd39;
        gameover_screen_x[226] = 7'd54;	    gameover_screen_y[226] = 7'd39;
        gameover_screen_x[227] = 7'd55;	    gameover_screen_y[227] = 7'd39;
        gameover_screen_x[228] = 7'd56;	    gameover_screen_y[228] = 7'd39;
        gameover_screen_x[229] = 7'd57;	    gameover_screen_y[229] = 7'd39;
        gameover_screen_x[230] = 7'd58;	    gameover_screen_y[230] = 7'd39;
        gameover_screen_x[231] = 7'd59;	    gameover_screen_y[231] = 7'd39;
        gameover_screen_x[232] = 7'd62;	    gameover_screen_y[232] = 7'd39;
        gameover_screen_x[233] = 7'd63;	    gameover_screen_y[233] = 7'd39;
        gameover_screen_x[234] = 7'd64;	    gameover_screen_y[234] = 7'd39;
        gameover_screen_x[235] = 7'd65;	    gameover_screen_y[235] = 7'd39;
        gameover_screen_x[236] = 7'd66;	    gameover_screen_y[236] = 7'd39;
        gameover_screen_x[237] = 7'd67;	    gameover_screen_y[237] = 7'd39;
        gameover_screen_x[238] = 7'd74;	    gameover_screen_y[238] = 7'd39;
        gameover_screen_x[239] = 7'd75;	    gameover_screen_y[239] = 7'd39;
        gameover_screen_x[240] = 7'd30;	    gameover_screen_y[240] = 7'd40;
        gameover_screen_x[241] = 7'd31;	    gameover_screen_y[241] = 7'd40;
        gameover_screen_x[242] = 7'd36;	    gameover_screen_y[242] = 7'd40;
        gameover_screen_x[243] = 7'd37;	    gameover_screen_y[243] = 7'd40;
        gameover_screen_x[244] = 7'd40;	    gameover_screen_y[244] = 7'd40;
        gameover_screen_x[245] = 7'd41;	    gameover_screen_y[245] = 7'd40;
        gameover_screen_x[246] = 7'd48;	    gameover_screen_y[246] = 7'd40;
        gameover_screen_x[247] = 7'd49;	    gameover_screen_y[247] = 7'd40;
        gameover_screen_x[248] = 7'd52;	    gameover_screen_y[248] = 7'd40;
        gameover_screen_x[249] = 7'd53;	    gameover_screen_y[249] = 7'd40;
        gameover_screen_x[250] = 7'd62;	    gameover_screen_y[250] = 7'd40;
        gameover_screen_x[251] = 7'd63;	    gameover_screen_y[251] = 7'd40;
        gameover_screen_x[252] = 7'd68;	    gameover_screen_y[252] = 7'd40;
        gameover_screen_x[253] = 7'd69;	    gameover_screen_y[253] = 7'd40;
        gameover_screen_x[254] = 7'd74;	    gameover_screen_y[254] = 7'd40;
        gameover_screen_x[255] = 7'd75;	    gameover_screen_y[255] = 7'd40;
        gameover_screen_x[256] = 7'd30;	    gameover_screen_y[256] = 7'd41;
        gameover_screen_x[257] = 7'd31;	    gameover_screen_y[257] = 7'd41;
        gameover_screen_x[258] = 7'd36;	    gameover_screen_y[258] = 7'd41;
        gameover_screen_x[259] = 7'd37;	    gameover_screen_y[259] = 7'd41;
        gameover_screen_x[260] = 7'd40;	    gameover_screen_y[260] = 7'd41;
        gameover_screen_x[261] = 7'd41;	    gameover_screen_y[261] = 7'd41;
        gameover_screen_x[262] = 7'd48;	    gameover_screen_y[262] = 7'd41;
        gameover_screen_x[263] = 7'd49;	    gameover_screen_y[263] = 7'd41;
        gameover_screen_x[264] = 7'd52;	    gameover_screen_y[264] = 7'd41;
        gameover_screen_x[265] = 7'd53;	    gameover_screen_y[265] = 7'd41;
        gameover_screen_x[266] = 7'd62;	    gameover_screen_y[266] = 7'd41;
        gameover_screen_x[267] = 7'd63;	    gameover_screen_y[267] = 7'd41;
        gameover_screen_x[268] = 7'd68;	    gameover_screen_y[268] = 7'd41;
        gameover_screen_x[269] = 7'd69;	    gameover_screen_y[269] = 7'd41;
        gameover_screen_x[270] = 7'd74;	    gameover_screen_y[270] = 7'd41;
        gameover_screen_x[271] = 7'd75;	    gameover_screen_y[271] = 7'd41;
        gameover_screen_x[272] = 7'd30;	    gameover_screen_y[272] = 7'd42;
        gameover_screen_x[273] = 7'd31;	    gameover_screen_y[273] = 7'd42;
        gameover_screen_x[274] = 7'd36;	    gameover_screen_y[274] = 7'd42;
        gameover_screen_x[275] = 7'd37;	    gameover_screen_y[275] = 7'd42;
        gameover_screen_x[276] = 7'd42;	    gameover_screen_y[276] = 7'd42;
        gameover_screen_x[277] = 7'd43;	    gameover_screen_y[277] = 7'd42;
        gameover_screen_x[278] = 7'd46;	    gameover_screen_y[278] = 7'd42;
        gameover_screen_x[279] = 7'd47;	    gameover_screen_y[279] = 7'd42;
        gameover_screen_x[280] = 7'd52;	    gameover_screen_y[280] = 7'd42;
        gameover_screen_x[281] = 7'd53;	    gameover_screen_y[281] = 7'd42;
        gameover_screen_x[282] = 7'd54;	    gameover_screen_y[282] = 7'd42;
        gameover_screen_x[283] = 7'd55;	    gameover_screen_y[283] = 7'd42;
        gameover_screen_x[284] = 7'd56;	    gameover_screen_y[284] = 7'd42;
        gameover_screen_x[285] = 7'd57;	    gameover_screen_y[285] = 7'd42;
        gameover_screen_x[286] = 7'd62;	    gameover_screen_y[286] = 7'd42;
        gameover_screen_x[287] = 7'd63;	    gameover_screen_y[287] = 7'd42;
        gameover_screen_x[288] = 7'd64;	    gameover_screen_y[288] = 7'd42;
        gameover_screen_x[289] = 7'd65;	    gameover_screen_y[289] = 7'd42;
        gameover_screen_x[290] = 7'd66;	    gameover_screen_y[290] = 7'd42;
        gameover_screen_x[291] = 7'd67;	    gameover_screen_y[291] = 7'd42;
        gameover_screen_x[292] = 7'd74;	    gameover_screen_y[292] = 7'd42;
        gameover_screen_x[293] = 7'd75;	    gameover_screen_y[293] = 7'd42;
        gameover_screen_x[294] = 7'd30;	    gameover_screen_y[294] = 7'd43;
        gameover_screen_x[295] = 7'd31;	    gameover_screen_y[295] = 7'd43;
        gameover_screen_x[296] = 7'd36;	    gameover_screen_y[296] = 7'd43;
        gameover_screen_x[297] = 7'd37;	    gameover_screen_y[297] = 7'd43;
        gameover_screen_x[298] = 7'd42;	    gameover_screen_y[298] = 7'd43;
        gameover_screen_x[299] = 7'd43;	    gameover_screen_y[299] = 7'd43;
        gameover_screen_x[300] = 7'd46;	    gameover_screen_y[300] = 7'd43;
        gameover_screen_x[301] = 7'd47;	    gameover_screen_y[301] = 7'd43;
        gameover_screen_x[302] = 7'd52;	    gameover_screen_y[302] = 7'd43;
        gameover_screen_x[303] = 7'd53;	    gameover_screen_y[303] = 7'd43;
        gameover_screen_x[304] = 7'd54;	    gameover_screen_y[304] = 7'd43;
        gameover_screen_x[305] = 7'd55;	    gameover_screen_y[305] = 7'd43;
        gameover_screen_x[306] = 7'd56;	    gameover_screen_y[306] = 7'd43;
        gameover_screen_x[307] = 7'd57;	    gameover_screen_y[307] = 7'd43;
        gameover_screen_x[308] = 7'd62;	    gameover_screen_y[308] = 7'd43;
        gameover_screen_x[309] = 7'd63;	    gameover_screen_y[309] = 7'd43;
        gameover_screen_x[310] = 7'd64;	    gameover_screen_y[310] = 7'd43;
        gameover_screen_x[311] = 7'd65;	    gameover_screen_y[311] = 7'd43;
        gameover_screen_x[312] = 7'd66;	    gameover_screen_y[312] = 7'd43;
        gameover_screen_x[313] = 7'd67;	    gameover_screen_y[313] = 7'd43;
        gameover_screen_x[314] = 7'd74;	    gameover_screen_y[314] = 7'd43;
        gameover_screen_x[315] = 7'd75;	    gameover_screen_y[315] = 7'd43;
        gameover_screen_x[316] = 7'd30;	    gameover_screen_y[316] = 7'd44;
        gameover_screen_x[317] = 7'd31;	    gameover_screen_y[317] = 7'd44;
        gameover_screen_x[318] = 7'd36;	    gameover_screen_y[318] = 7'd44;
        gameover_screen_x[319] = 7'd37;	    gameover_screen_y[319] = 7'd44;
        gameover_screen_x[320] = 7'd42;	    gameover_screen_y[320] = 7'd44;
        gameover_screen_x[321] = 7'd43;	    gameover_screen_y[321] = 7'd44;
        gameover_screen_x[322] = 7'd46;	    gameover_screen_y[322] = 7'd44;
        gameover_screen_x[323] = 7'd47;	    gameover_screen_y[323] = 7'd44;
        gameover_screen_x[324] = 7'd52;	    gameover_screen_y[324] = 7'd44;
        gameover_screen_x[325] = 7'd53;	    gameover_screen_y[325] = 7'd44;
        gameover_screen_x[326] = 7'd62;	    gameover_screen_y[326] = 7'd44;
        gameover_screen_x[327] = 7'd63;	    gameover_screen_y[327] = 7'd44;
        gameover_screen_x[328] = 7'd66;	    gameover_screen_y[328] = 7'd44;
        gameover_screen_x[329] = 7'd67;	    gameover_screen_y[329] = 7'd44;
        gameover_screen_x[330] = 7'd30;	    gameover_screen_y[330] = 7'd45;
        gameover_screen_x[331] = 7'd31;	    gameover_screen_y[331] = 7'd45;
        gameover_screen_x[332] = 7'd36;	    gameover_screen_y[332] = 7'd45;
        gameover_screen_x[333] = 7'd37;	    gameover_screen_y[333] = 7'd45;
        gameover_screen_x[334] = 7'd42;	    gameover_screen_y[334] = 7'd45;
        gameover_screen_x[335] = 7'd43;	    gameover_screen_y[335] = 7'd45;
        gameover_screen_x[336] = 7'd46;	    gameover_screen_y[336] = 7'd45;
        gameover_screen_x[337] = 7'd47;	    gameover_screen_y[337] = 7'd45;
        gameover_screen_x[338] = 7'd52;	    gameover_screen_y[338] = 7'd45;
        gameover_screen_x[339] = 7'd53;	    gameover_screen_y[339] = 7'd45;
        gameover_screen_x[340] = 7'd62;	    gameover_screen_y[340] = 7'd45;
        gameover_screen_x[341] = 7'd63;	    gameover_screen_y[341] = 7'd45;
        gameover_screen_x[342] = 7'd66;	    gameover_screen_y[342] = 7'd45;
        gameover_screen_x[343] = 7'd67;	    gameover_screen_y[343] = 7'd45;
        gameover_screen_x[344] = 7'd32;	    gameover_screen_y[344] = 7'd46;
        gameover_screen_x[345] = 7'd33;	    gameover_screen_y[345] = 7'd46;
        gameover_screen_x[346] = 7'd34;	    gameover_screen_y[346] = 7'd46;
        gameover_screen_x[347] = 7'd35;	    gameover_screen_y[347] = 7'd46;
        gameover_screen_x[348] = 7'd44;	    gameover_screen_y[348] = 7'd46;
        gameover_screen_x[349] = 7'd45;	    gameover_screen_y[349] = 7'd46;
        gameover_screen_x[350] = 7'd52;	    gameover_screen_y[350] = 7'd46;
        gameover_screen_x[351] = 7'd53;	    gameover_screen_y[351] = 7'd46;
        gameover_screen_x[352] = 7'd54;	    gameover_screen_y[352] = 7'd46;
        gameover_screen_x[353] = 7'd55;	    gameover_screen_y[353] = 7'd46;
        gameover_screen_x[354] = 7'd56;	    gameover_screen_y[354] = 7'd46;
        gameover_screen_x[355] = 7'd57;	    gameover_screen_y[355] = 7'd46;
        gameover_screen_x[356] = 7'd58;	    gameover_screen_y[356] = 7'd46;
        gameover_screen_x[357] = 7'd59;	    gameover_screen_y[357] = 7'd46;
        gameover_screen_x[358] = 7'd62;	    gameover_screen_y[358] = 7'd46;
        gameover_screen_x[359] = 7'd63;	    gameover_screen_y[359] = 7'd46;
        gameover_screen_x[360] = 7'd68;	    gameover_screen_y[360] = 7'd46;
        gameover_screen_x[361] = 7'd69;	    gameover_screen_y[361] = 7'd46;
        gameover_screen_x[362] = 7'd74;	    gameover_screen_y[362] = 7'd46;
        gameover_screen_x[363] = 7'd75;	    gameover_screen_y[363] = 7'd46;
        gameover_screen_x[364] = 7'd32;	    gameover_screen_y[364] = 7'd47;
        gameover_screen_x[365] = 7'd33;	    gameover_screen_y[365] = 7'd47;
        gameover_screen_x[366] = 7'd34;	    gameover_screen_y[366] = 7'd47;
        gameover_screen_x[367] = 7'd35;	    gameover_screen_y[367] = 7'd47;
        gameover_screen_x[368] = 7'd44;	    gameover_screen_y[368] = 7'd47;
        gameover_screen_x[369] = 7'd45;	    gameover_screen_y[369] = 7'd47;
        gameover_screen_x[370] = 7'd52;	    gameover_screen_y[370] = 7'd47;
        gameover_screen_x[371] = 7'd53;	    gameover_screen_y[371] = 7'd47;
        gameover_screen_x[372] = 7'd54;	    gameover_screen_y[372] = 7'd47;
        gameover_screen_x[373] = 7'd55;	    gameover_screen_y[373] = 7'd47;
        gameover_screen_x[374] = 7'd56;	    gameover_screen_y[374] = 7'd47;
        gameover_screen_x[375] = 7'd57;	    gameover_screen_y[375] = 7'd47;
        gameover_screen_x[376] = 7'd58;	    gameover_screen_y[376] = 7'd47;
        gameover_screen_x[377] = 7'd59;	    gameover_screen_y[377] = 7'd47;
        gameover_screen_x[378] = 7'd62;	    gameover_screen_y[378] = 7'd47;
        gameover_screen_x[379] = 7'd63;	    gameover_screen_y[379] = 7'd47;
        gameover_screen_x[380] = 7'd68;	    gameover_screen_y[380] = 7'd47;
        gameover_screen_x[381] = 7'd69;	    gameover_screen_y[381] = 7'd47;
        gameover_screen_x[382] = 7'd74;	    gameover_screen_y[382] = 7'd47;
        gameover_screen_x[383] = 7'd75;	    gameover_screen_y[383] = 7'd47;
        
        gameover_border1_x[0] = 7'd23;	    gameover_border1_y[0] = 7'd19; 
        gameover_border1_x[1] = 7'd25;	    gameover_border1_y[1] = 7'd19;
        gameover_border1_x[2] = 7'd27;	    gameover_border1_y[2] = 7'd19;
        gameover_border1_x[3] = 7'd29;	    gameover_border1_y[3] = 7'd19;
        gameover_border1_x[4] = 7'd31;	    gameover_border1_y[4] = 7'd19;
        gameover_border1_x[5] = 7'd33;	    gameover_border1_y[5] = 7'd19;
        gameover_border1_x[6] = 7'd35;	    gameover_border1_y[6] = 7'd19;
        gameover_border1_x[7] = 7'd37;	    gameover_border1_y[7] = 7'd19;
        gameover_border1_x[8] = 7'd39;	    gameover_border1_y[8] = 7'd19;
        gameover_border1_x[9] = 7'd41;	    gameover_border1_y[9] = 7'd19;
        gameover_border1_x[10] = 7'd43;	    gameover_border1_y[10] = 7'd19;
        gameover_border1_x[11] = 7'd45;	    gameover_border1_y[11] = 7'd19;
        gameover_border1_x[12] = 7'd47;	    gameover_border1_y[12] = 7'd19;
        gameover_border1_x[13] = 7'd49;	    gameover_border1_y[13] = 7'd19;
        gameover_border1_x[14] = 7'd51;	    gameover_border1_y[14] = 7'd19;
        gameover_border1_x[15] = 7'd53;	    gameover_border1_y[15] = 7'd19;
        gameover_border1_x[16] = 7'd55;	    gameover_border1_y[16] = 7'd19;
        gameover_border1_x[17] = 7'd57;	    gameover_border1_y[17] = 7'd19;
        gameover_border1_x[18] = 7'd59;	    gameover_border1_y[18] = 7'd19;
        gameover_border1_x[19] = 7'd61;	    gameover_border1_y[19] = 7'd19;
        gameover_border1_x[20] = 7'd63;	    gameover_border1_y[20] = 7'd19;
        gameover_border1_x[21] = 7'd65;	    gameover_border1_y[21] = 7'd19;
        gameover_border1_x[22] = 7'd67;	    gameover_border1_y[22] = 7'd19;
        gameover_border1_x[23] = 7'd69;	    gameover_border1_y[23] = 7'd19;
        gameover_border1_x[24] = 7'd71;	    gameover_border1_y[24] = 7'd19;
        gameover_border1_x[25] = 7'd73;	    gameover_border1_y[25] = 7'd19;
        gameover_border1_x[26] = 7'd75;	    gameover_border1_y[26] = 7'd19;
        gameover_border1_x[27] = 7'd77;	    gameover_border1_y[27] = 7'd19;
        gameover_border1_x[28] = 7'd78;	    gameover_border1_y[28] = 7'd20;
        gameover_border1_x[29] = 7'd78;	    gameover_border1_y[29] = 7'd22;
        gameover_border1_x[30] = 7'd78;	    gameover_border1_y[30] = 7'd24;
        gameover_border1_x[31] = 7'd78;	    gameover_border1_y[31] = 7'd26;
        gameover_border1_x[32] = 7'd78;	    gameover_border1_y[32] = 7'd28;
        gameover_border1_x[33] = 7'd78;	    gameover_border1_y[33] = 7'd30;
        gameover_border1_x[34] = 7'd78;	    gameover_border1_y[34] = 7'd32;
        gameover_border1_x[35] = 7'd78;	    gameover_border1_y[35] = 7'd34;
        gameover_border1_x[36] = 7'd78;	    gameover_border1_y[36] = 7'd36;
        gameover_border1_x[37] = 7'd78;	    gameover_border1_y[37] = 7'd38;
        gameover_border1_x[38] = 7'd78;	    gameover_border1_y[38] = 7'd40;
        gameover_border1_x[39] = 7'd78;	    gameover_border1_y[39] = 7'd42;
        gameover_border1_x[40] = 7'd78;	    gameover_border1_y[40] = 7'd44;
        gameover_border1_x[41] = 7'd78;	    gameover_border1_y[41] = 7'd46;
        gameover_border1_x[42] = 7'd78;	    gameover_border1_y[42] = 7'd48;
        gameover_border1_x[43] = 7'd78;	    gameover_border1_y[43] = 7'd50;
        gameover_border1_x[44] = 7'd78;	    gameover_border1_y[44] = 7'd52;
        gameover_border1_x[45] = 7'd78;	    gameover_border1_y[45] = 7'd54;
        gameover_border1_x[46] = 7'd24;	    gameover_border1_y[46] = 7'd54;
        gameover_border1_x[47] = 7'd26;	    gameover_border1_y[47] = 7'd54;
        gameover_border1_x[48] = 7'd28;	    gameover_border1_y[48] = 7'd54;
        gameover_border1_x[49] = 7'd30;	    gameover_border1_y[49] = 7'd54;
        gameover_border1_x[50] = 7'd32;	    gameover_border1_y[50] = 7'd54;
        gameover_border1_x[51] = 7'd34;	    gameover_border1_y[51] = 7'd54;
        gameover_border1_x[52] = 7'd36;	    gameover_border1_y[52] = 7'd54;
        gameover_border1_x[53] = 7'd38;	    gameover_border1_y[53] = 7'd54;
        gameover_border1_x[54] = 7'd40;	    gameover_border1_y[54] = 7'd54;
        gameover_border1_x[55] = 7'd42;	    gameover_border1_y[55] = 7'd54;
        gameover_border1_x[56] = 7'd44;	    gameover_border1_y[56] = 7'd54;
        gameover_border1_x[57] = 7'd46;	    gameover_border1_y[57] = 7'd54;
        gameover_border1_x[58] = 7'd48;	    gameover_border1_y[58] = 7'd54;
        gameover_border1_x[59] = 7'd50;	    gameover_border1_y[59] = 7'd54;
        gameover_border1_x[60] = 7'd52;	    gameover_border1_y[60] = 7'd54;
        gameover_border1_x[61] = 7'd54;	    gameover_border1_y[61] = 7'd54;
        gameover_border1_x[62] = 7'd56;	    gameover_border1_y[62] = 7'd54;
        gameover_border1_x[63] = 7'd58;	    gameover_border1_y[63] = 7'd54;
        gameover_border1_x[64] = 7'd60;	    gameover_border1_y[64] = 7'd54;
        gameover_border1_x[65] = 7'd62;	    gameover_border1_y[65] = 7'd54;
        gameover_border1_x[66] = 7'd64;	    gameover_border1_y[66] = 7'd54;
        gameover_border1_x[67] = 7'd66;	    gameover_border1_y[67] = 7'd54;
        gameover_border1_x[68] = 7'd68;	    gameover_border1_y[68] = 7'd54;
        gameover_border1_x[69] = 7'd70;	    gameover_border1_y[69] = 7'd54;
        gameover_border1_x[70] = 7'd72;	    gameover_border1_y[70] = 7'd54;
        gameover_border1_x[71] = 7'd74;	    gameover_border1_y[71] = 7'd54;
        gameover_border1_x[72] = 7'd76;	    gameover_border1_y[72] = 7'd54;
        gameover_border1_x[73] = 7'd23;	    gameover_border1_y[73] = 7'd21;
        gameover_border1_x[74] = 7'd23;	    gameover_border1_y[74] = 7'd23;
        gameover_border1_x[75] = 7'd23;	    gameover_border1_y[75] = 7'd25;
        gameover_border1_x[76] = 7'd23;	    gameover_border1_y[76] = 7'd27;
        gameover_border1_x[77] = 7'd23;	    gameover_border1_y[77] = 7'd29;
        gameover_border1_x[78] = 7'd23;	    gameover_border1_y[78] = 7'd31;
        gameover_border1_x[79] = 7'd23;	    gameover_border1_y[79] = 7'd33;
        gameover_border1_x[80] = 7'd23;	    gameover_border1_y[80] = 7'd35;
        gameover_border1_x[81] = 7'd23;	    gameover_border1_y[81] = 7'd37;
        gameover_border1_x[82] = 7'd23;	    gameover_border1_y[82] = 7'd39;
        gameover_border1_x[83] = 7'd23;	    gameover_border1_y[83] = 7'd41;
        gameover_border1_x[84] = 7'd23;	    gameover_border1_y[84] = 7'd43;
        gameover_border1_x[85] = 7'd23;	    gameover_border1_y[85] = 7'd45;
        gameover_border1_x[86] = 7'd23;	    gameover_border1_y[86] = 7'd47;
        gameover_border1_x[87] = 7'd23;	    gameover_border1_y[87] = 7'd49;
        gameover_border1_x[88] = 7'd23;	    gameover_border1_y[88] = 7'd51;
        gameover_border1_x[89] = 7'd23;	    gameover_border1_y[89] = 7'd53;
        
        gameover_border2_x[0] = 7'd24;	    gameover_border2_y[0] = 7'd19; 
        gameover_border2_x[1] = 7'd26;	    gameover_border2_y[1] = 7'd19;
        gameover_border2_x[2] = 7'd28;	    gameover_border2_y[2] = 7'd19;
        gameover_border2_x[3] = 7'd30;	    gameover_border2_y[3] = 7'd19;
        gameover_border2_x[4] = 7'd32;	    gameover_border2_y[4] = 7'd19;
        gameover_border2_x[5] = 7'd34;	    gameover_border2_y[5] = 7'd19;
        gameover_border2_x[6] = 7'd36;	    gameover_border2_y[6] = 7'd19;
        gameover_border2_x[7] = 7'd38;	    gameover_border2_y[7] = 7'd19;
        gameover_border2_x[8] = 7'd40;	    gameover_border2_y[8] = 7'd19;
        gameover_border2_x[9] = 7'd42;	    gameover_border2_y[9] = 7'd19;
        gameover_border2_x[10] = 7'd44;	    gameover_border2_y[10] = 7'd19;
        gameover_border2_x[11] = 7'd46;	    gameover_border2_y[11] = 7'd19;
        gameover_border2_x[12] = 7'd48;	    gameover_border2_y[12] = 7'd19;
        gameover_border2_x[13] = 7'd50;	    gameover_border2_y[13] = 7'd19;
        gameover_border2_x[14] = 7'd52;	    gameover_border2_y[14] = 7'd19;
        gameover_border2_x[15] = 7'd54;	    gameover_border2_y[15] = 7'd19;
        gameover_border2_x[16] = 7'd56;	    gameover_border2_y[16] = 7'd19;
        gameover_border2_x[17] = 7'd58;	    gameover_border2_y[17] = 7'd19;
        gameover_border2_x[18] = 7'd60;	    gameover_border2_y[18] = 7'd19;
        gameover_border2_x[19] = 7'd62;	    gameover_border2_y[19] = 7'd19;
        gameover_border2_x[20] = 7'd64;	    gameover_border2_y[20] = 7'd19;
        gameover_border2_x[21] = 7'd66;	    gameover_border2_y[21] = 7'd19;
        gameover_border2_x[22] = 7'd68;	    gameover_border2_y[22] = 7'd19;
        gameover_border2_x[23] = 7'd70;	    gameover_border2_y[23] = 7'd19;
        gameover_border2_x[24] = 7'd72;	    gameover_border2_y[24] = 7'd19;
        gameover_border2_x[25] = 7'd74;	    gameover_border2_y[25] = 7'd19;
        gameover_border2_x[26] = 7'd76;	    gameover_border2_y[26] = 7'd19;
        gameover_border2_x[27] = 7'd78;	    gameover_border2_y[27] = 7'd19;
        gameover_border2_x[28] = 7'd78;	    gameover_border2_y[28] = 7'd21;
        gameover_border2_x[29] = 7'd78;	    gameover_border2_y[29] = 7'd23;
        gameover_border2_x[30] = 7'd78;	    gameover_border2_y[30] = 7'd25;
        gameover_border2_x[31] = 7'd78;	    gameover_border2_y[31] = 7'd27;
        gameover_border2_x[32] = 7'd78;	    gameover_border2_y[32] = 7'd29;
        gameover_border2_x[33] = 7'd78;	    gameover_border2_y[33] = 7'd31;
        gameover_border2_x[34] = 7'd78;	    gameover_border2_y[34] = 7'd33;
        gameover_border2_x[35] = 7'd78;	    gameover_border2_y[35] = 7'd35;
        gameover_border2_x[36] = 7'd78;	    gameover_border2_y[36] = 7'd37;
        gameover_border2_x[37] = 7'd78;	    gameover_border2_y[37] = 7'd39;
        gameover_border2_x[38] = 7'd78;	    gameover_border2_y[38] = 7'd41;
        gameover_border2_x[39] = 7'd78;	    gameover_border2_y[39] = 7'd43;
        gameover_border2_x[40] = 7'd78;	    gameover_border2_y[40] = 7'd45;
        gameover_border2_x[41] = 7'd78;	    gameover_border2_y[41] = 7'd47;
        gameover_border2_x[42] = 7'd78;	    gameover_border2_y[42] = 7'd49;
        gameover_border2_x[43] = 7'd78;	    gameover_border2_y[43] = 7'd51;
        gameover_border2_x[44] = 7'd78;	    gameover_border2_y[44] = 7'd53;
        gameover_border2_x[45] = 7'd23;	    gameover_border2_y[45] = 7'd54;
        gameover_border2_x[46] = 7'd25;	    gameover_border2_y[46] = 7'd54;
        gameover_border2_x[47] = 7'd27;	    gameover_border2_y[47] = 7'd54;
        gameover_border2_x[48] = 7'd29;	    gameover_border2_y[48] = 7'd54;
        gameover_border2_x[49] = 7'd31;	    gameover_border2_y[49] = 7'd54;
        gameover_border2_x[50] = 7'd33;	    gameover_border2_y[50] = 7'd54;
        gameover_border2_x[51] = 7'd35;	    gameover_border2_y[51] = 7'd54;
        gameover_border2_x[52] = 7'd37;	    gameover_border2_y[52] = 7'd54;
        gameover_border2_x[53] = 7'd39;	    gameover_border2_y[53] = 7'd54;
        gameover_border2_x[54] = 7'd41;	    gameover_border2_y[54] = 7'd54;
        gameover_border2_x[55] = 7'd43;	    gameover_border2_y[55] = 7'd54;
        gameover_border2_x[56] = 7'd45;	    gameover_border2_y[56] = 7'd54;
        gameover_border2_x[57] = 7'd47;	    gameover_border2_y[57] = 7'd54;
        gameover_border2_x[58] = 7'd49;	    gameover_border2_y[58] = 7'd54;
        gameover_border2_x[59] = 7'd51;	    gameover_border2_y[59] = 7'd54;
        gameover_border2_x[60] = 7'd53;	    gameover_border2_y[60] = 7'd54;
        gameover_border2_x[61] = 7'd55;	    gameover_border2_y[61] = 7'd54;
        gameover_border2_x[62] = 7'd57;	    gameover_border2_y[62] = 7'd54;
        gameover_border2_x[63] = 7'd59;	    gameover_border2_y[63] = 7'd54;
        gameover_border2_x[64] = 7'd61;	    gameover_border2_y[64] = 7'd54;
        gameover_border2_x[65] = 7'd63;	    gameover_border2_y[65] = 7'd54;
        gameover_border2_x[66] = 7'd65;	    gameover_border2_y[66] = 7'd54;
        gameover_border2_x[67] = 7'd67;	    gameover_border2_y[67] = 7'd54;
        gameover_border2_x[68] = 7'd69;	    gameover_border2_y[68] = 7'd54;
        gameover_border2_x[69] = 7'd71;	    gameover_border2_y[69] = 7'd54;
        gameover_border2_x[70] = 7'd73;	    gameover_border2_y[70] = 7'd54;
        gameover_border2_x[71] = 7'd75;	    gameover_border2_y[71] = 7'd54;
        gameover_border2_x[72] = 7'd77;	    gameover_border2_y[72] = 7'd54;
        gameover_border2_x[73] = 7'd23;	    gameover_border2_y[73] = 7'd20;
        gameover_border2_x[74] = 7'd23;	    gameover_border2_y[74] = 7'd22;
        gameover_border2_x[75] = 7'd23;	    gameover_border2_y[75] = 7'd24;
        gameover_border2_x[76] = 7'd23;	    gameover_border2_y[76] = 7'd26;
        gameover_border2_x[77] = 7'd23;	    gameover_border2_y[77] = 7'd28;
        gameover_border2_x[78] = 7'd23;	    gameover_border2_y[78] = 7'd30;
        gameover_border2_x[79] = 7'd23;	    gameover_border2_y[79] = 7'd32;
        gameover_border2_x[80] = 7'd23;	    gameover_border2_y[80] = 7'd34;
        gameover_border2_x[81] = 7'd23;	    gameover_border2_y[81] = 7'd36;
        gameover_border2_x[82] = 7'd23;	    gameover_border2_y[82] = 7'd38;
        gameover_border2_x[83] = 7'd23;	    gameover_border2_y[83] = 7'd40;
        gameover_border2_x[84] = 7'd23;	    gameover_border2_y[84] = 7'd42;
        gameover_border2_x[85] = 7'd23;	    gameover_border2_y[85] = 7'd44;
        gameover_border2_x[86] = 7'd23;	    gameover_border2_y[86] = 7'd46;
        gameover_border2_x[87] = 7'd23;	    gameover_border2_y[87] = 7'd48;
        gameover_border2_x[88] = 7'd23;	    gameover_border2_y[88] = 7'd50;
        gameover_border2_x[89] = 7'd23;	    gameover_border2_y[89] = 7'd52;

    end
    
    // LFSR instantiation for random numbers
    wire [6:0] random_number1;
    wire [6:0] random_number2;
    LFSR lfsr_inst (
        .clk(game_clk),
        .rstn(rstn),
        .num1(random_number1),
        .num2(random_number2)
    );
    
    integer i;
    reg [1:0] just_reset; //buffer upon reset

    // Game logic
    always @(posedge game_clk or negedge rstn) begin
        if (!rstn || gameover) begin
            just_reset <= 0;
            gameover <= 0;
            gameover_state <= 0;
            gameover_cnt <= 0;
            snake_direction <= RIGHT;
            for (i = 1; i < 100; i = i + 1) begin
                snake_x[i] <= 0;
                snake_y[i] <= 0;
            end
            snake_len <= 0;
            snake_x[0] <= CENTER_X; // Snake head is always stored in index 0
            snake_y[0] <= CENTER_Y;
        
         // Handle game over state
         end else if (gameover_state) begin
            gameover_cnt <= gameover_cnt + 1;
            if (gameover_cnt == 6'd60) begin
                gameover_cnt <= 0;
                gameover_state <= 0;
                gameover <= 1;
            end
                       
         // One-cycle hold after reset to avoid corruption           
        end else if (just_reset < 2) begin
            just_reset <=just_reset+ 1;
            if (just_reset == 1) begin
                food_xcoord <= random_number1;
                food_ycoord <= random_number2;
            end
            
        end else begin
            // Direction update
            if (key_pressed) begin
                case (new_direction)
                    UP:    if (snake_direction != DOWN)  snake_direction <= UP;
                    DOWN:  if (snake_direction != UP)    snake_direction <= DOWN;
                    LEFT:  if (snake_direction != RIGHT) snake_direction <= LEFT;
                    RIGHT: if (snake_direction != LEFT)  snake_direction <= RIGHT;
                endcase
            end
                  
            // Shift segments down to update snake position
            for (i = 99; i > 0; i = i - 1) begin
                if (i < snake_len + 1) begin
                        snake_x[i] <= snake_x[i - 1];
                        snake_y[i] <= snake_y[i - 1];
                end
            end
            // Move head based on direction
            case (snake_direction)
                UP:    snake_y[0] <= snake_y[0] - 1;
                DOWN:  snake_y[0] <= snake_y[0] + 1;
                LEFT:  snake_x[0] <= snake_x[0] - 1;
                RIGHT: snake_x[0] <= snake_x[0] + 1;
            endcase
            
            // Check for eaten food
            if (snake_x[0] == food_xcoord && snake_y[0] == food_ycoord) begin
                food_xcoord <= random_number1;
                food_ycoord <= random_number2;
                snake_len = snake_len + 1;
                ate_food <= 1;
            end
            if (ate_food == 1)
                ate_food <= 0;    
                       
            // Gameover checks
            //wall collision
            if (snake_x[0] == 0 || snake_x[0] == 99 || snake_y[0] == 1 || snake_y[0] == 74)
                gameover_state <= 1;
                
            // maximum snake length
            if (snake_len == 100)
                gameover_state <= 1;
               
            // snake collision
            for (i = 99; i > 0; i = i - 1) begin
                if (i < snake_len + 1) begin
                        if (snake_x[0] == snake_x[i] && snake_y[0] == snake_y[i])
                            gameover_state <= 1;
                end
            end
        end
    end
    
    // Output color to VGA
    always @(posedge pixel_clk or negedge rstn) begin
        if (!rstn) begin
            pixel_color <= VGA_BLACK;
            
        end else if (gameover_state) begin
            pixel_color <= VGA_BLACK;
            for (i = 0; i < 384; i = i + 1) begin
                if (XCoord[10:3] == gameover_screen_x[i] && YCoord[10:3] == gameover_screen_y[i]) // 'GAME OVER' text
                    pixel_color <= VGA_WHITE;  
            end  
            for (i = 0; i < 90; i = i + 1) begin // Blinking border around the text
                if (gameover_cnt % 2) begin  
                    if (XCoord[10:3] == gameover_border1_x[i] && YCoord[10:3] == gameover_border1_y[i])
                        pixel_color <= VGA_RED;
                    if (XCoord[10:3] == gameover_border2_x[i] && YCoord[10:3] == gameover_border2_y[i])
                        pixel_color <= VGA_GREEN;
                end else if (!(gameover_cnt % 2)) begin
                    if (XCoord[10:3] == gameover_border1_x[i] && YCoord[10:3] == gameover_border1_y[i])
                        pixel_color <= VGA_GREEN;
                    if (XCoord[10:3] == gameover_border2_x[i] && YCoord[10:3] == gameover_border2_y[i])
                        pixel_color <= VGA_RED;   
                end           
            end
            
        end else begin
            if (XCoord[10:3] == 0 || XCoord[10:3] == 99 || YCoord[10:3] == 1 || YCoord[10:3] == 74) // Border
                pixel_color <= VGA_BLUE;
            else if (XCoord[10:3] == snake_x[0] && YCoord[10:3] == snake_y[0]) // Snake head
                pixel_color <= VGA_PINK;  
            else if ((XCoord[10:3] == food_xcoord) && (YCoord[10:3] == food_ycoord)) // Food
                pixel_color <= VGA_RED;              
            else
                pixel_color <= VGA_BLACK;              
            for (i = 1; i < 100; i = i + 1) begin
                if (i <= snake_len) begin
                    if (XCoord[10:3] == snake_x[i] && YCoord[10:3] == snake_y[i]) // Snake body
                    pixel_color <= VGA_GREEN;
                end
            end
        end
    end

endmodule
