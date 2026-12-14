`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company:         Tel Aviv University
// Engineer:        Mickey Wolf & Omri Rozenblum
// 
// Create Date: 16/05/2025 03:05:51 PM
// Design Name: Snake
// Module Name: Clockdiv
// Project Name: Snake
// Target Devices: Xilinx BASYS3 Board, FPGA model XC7A35T-lcpg236C
// Tool Versions: Vivado 2023.2
// Description: Generate a game clock with clock divider.
// 
// Dependencies: None
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
module Game_clockdiv (
    input wire pixel_clock,  // 50 MHz clock input
    input wire rst,        // Active-high synchronous reset
    output reg game_clock     // 20 Hz clock output
);

    // 22-bit counter to count up to 1_249_999
    reg [21:0] counter;

    always @(posedge pixel_clock) begin
        if (rst) begin
            counter <= 0;
            game_clock <= 0;
        end else begin
            if (counter == 1_249_999) begin
                counter <= 0;
                game_clock <= ~game_clock;  // Toggle output
            end else begin
                counter <= counter + 1;
            end
        end
    end

endmodule
