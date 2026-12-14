`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company:         Tel Aviv University
// Engineer:        Mickey Wolf & Omri Rozenblum
// 
// Create Date: 17.05.2025 13:22:39
// Design Name: Snake
// Module Name: Snake_Top
// Project Name: Snake
// Target Devices:  Xilinx BASYS3 Board, FPGA model XC7A35T-lcpg236C
// Tool versions:   Vivado 2023.2
// Description: 
//    Top-level integration of all modules for the Snake game.
//    Connects keyboard input, VGA display, score display, game logic,
//    and clock division. 
// Dependencies: Clockdiv, Game_clockdiv, Debouncer, Ps2_Interface, VGA_interface, Control, SnakeDrawer, Score_Display
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module Snake_Top(
    input clk,
    input reset,
    input wire PS2Clk,        // PS/2 Clock
    input wire PS2Data,       // PS/2 Data
    output wire [6:0] seg,    // 7-segment display segments
    output wire [3:0] an,     // 7-segment display anode control
    output wire dp,           // Decimal point for display
    output [3:0] vgaRed,
    output [3:0] vgaGreen,
    output [3:0] vgaBlue,
    output Hsync,
    output Vsync
    );
    
    //internal wires
    wire pixel_clk;
    wire game_clk;
    wire sync_KeyPressed;
    wire [1:0] new_direction;
    wire [7:0] scancode;
    wire keyPressed;
    wire btnu_deb;
    wire btnl_deb;
    wire btnr_deb;
    wire btnd_deb;
    wire [10:0] XCoord;
    wire [10:0] YCoord;
    wire [11:0] pixel_color;
    wire gameover;
    
    Clockdiv p_clk (clk, pixel_clk); // Create pixel clock for display
    
    Game_clockdiv g_clk (pixel_clk, rst, game_clk); // Create game clock for game logic
    
    Debouncer debouncer_instC (pixel_clk, reset, rst); // Debounce reset button
       
    Ps2_Interface ps2_if (PS2Clk, ~rst, PS2Data, scancode, keyPressed); // PS2 interface for keyboard
    
    VGA_interface interface_inst(pixel_clk, ~rst, pixel_color, vgaRed, vgaGreen, vgaBlue, Hsync, Vsync, XCoord, YCoord); // VGA interface for display
    
    Control ctrl (PS2Clk, game_clk, keyPressed, scancode, ~rst, new_direction, sync_KeyPressed); // Movement control
    
    SnakeDrawer drw (pixel_clk, game_clk, ~rst, new_direction, sync_KeyPressed, XCoord, YCoord, pixel_color, ate_food, gameover); // Game logic
    
    Score_Display scr (pixel_clk, rst, ate_food, gameover, seg, an, dp); // Handle score calculation and display
    
endmodule
