`timescale 1ns/10ps
//////////////////////////////////////////////////////////////////////////////////
// Company:         Tel Aviv University
// Engineer:        Mickey Wolf & Omri Rozenblum
// 
// Create Date:     05/17/2025 01:00:07 PM
// Design Name:     Snake
// Module Name:     LFSR
// Project Name:    Snake
// Target Devices:  Xilinx BASYS3 Board, FPGA model XC7A35T-lcpg236C
// Tool versions:   Vivado 2023.2
// Description:
//    16-bit Linear Feedback Shift Register for pseudo-random number generation.
//    - Generates food coordinates for Snake game
//    - Updates every game_clk tick
//    - Outputs num1 and num2 in constrained screen bounds
//
// Dependencies:    None
//
// Revision:        1.0
// Additional Comments: 
//
//////////////////////////////////////////////////////////////////////////////////
module LFSR (
    input clk,
    input rstn,
    output [6:0] num1,
    output [6:0] num2
);
    // 16-bit LFSR (polynomial x^16 + x^14 + x^13 + x^11 + 1)
    reg [15:0] lfsr;
    reg [15:0] random_out;
    
    always @(posedge clk or negedge rstn) begin
        if (!rstn)
            lfsr <= 16'hACE1; // Initial seed value
        else
            lfsr <= {lfsr[14:0], lfsr[15] ^ lfsr[13] ^ lfsr[12] ^ lfsr[10]}; // LFSR shift and feedback
    end

    always @(posedge clk) begin
        random_out <= lfsr; // Latch stable random out
    end
    
    assign num1 = (random_out[7:0] % 97) + 1;   // Range: 1 to 97
    assign num2 = (random_out[15:8] % 72) + 2;  // Range: 2 to 73
endmodule
