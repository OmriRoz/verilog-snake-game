`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company:         Tel Aviv University
// Engineer:        Mickey Wolf & Omri Rozenblum
// 
// Create Date: 12.05.2025 14:38:26
// Design Name: Snake
// Module Name: Control
// Project Name: Snake
// Target Devices: Xilinx BASYS3 Board, FPGA model XC7A35T-lcpg236C
// Tool Versions: Vivado 2023.2
// Description: 
//    Translates PS/2 keyboard input into movement directions.
//    - Synchronizes keyPressed pulse from PS2Clk domain to game clock domain
//    - Latches scancode and maps it to a direction
//    - Outputs direction value and sync_keyPressed pulse
//
// Dependencies: VGA_interface
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module Control(
    input ps2_clk,
    input game_clk,
    input keyPressed,
    input [7:0] scancode,
    input rstn,
    output reg [1:0] direction,
    output reg sync_keyPressed
    );
    
    // Direction toggle (PS2 domain)
    reg [1:0] next_direction;
    reg direction_toggle;
    reg direction_toggle_sync1, direction_toggle_sync2;

    // Rising edge detector in game_clk domain
    reg last_toggle;

    // PS2 Clock domain logic: latch scancode and toggle
    always @(posedge ps2_clk or negedge rstn) begin
        if (!rstn) begin
            direction_toggle <= 0;
            next_direction <= 2'b00;
        end else if (keyPressed) begin // press detected
            case (scancode)
                8'h74: next_direction <= 2'b00; // RIGHT
                8'h75: next_direction <= 2'b01; // UP
                8'h6B: next_direction <= 2'b10; // LEFT
                8'h72: next_direction <= 2'b11; // DOWN
                default: next_direction <= next_direction;
            endcase
            direction_toggle <= ~direction_toggle;
        end
    end

    // Synchronize toggle into game_clk domain
    always @(posedge game_clk or negedge rstn) begin
        if (!rstn) begin
            direction_toggle_sync1 <= 0;
            direction_toggle_sync2 <= 0;
        end else begin
            direction_toggle_sync1 <= direction_toggle;
            direction_toggle_sync2 <= direction_toggle_sync1;
        end
    end

    // On new toggle, update direction
    always @(posedge game_clk or negedge rstn) begin
        if (!rstn) begin
            direction <= 2'b00;
            sync_keyPressed <= 0;
            last_toggle <= 0;
        end else begin
            if (direction_toggle_sync2 != last_toggle) begin // Change in toggle means new direction pending
                direction <= next_direction;
                sync_keyPressed <= 1;
                last_toggle <= direction_toggle_sync2;
            end else begin
                sync_keyPressed <= 0;
            end
        end
    end

endmodule