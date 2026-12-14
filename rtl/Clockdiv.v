`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company:         Tel Aviv University
// Engineer:        Mickey Wolf & Omri Rozenblum
// 
// Create Date: 04/28/2025 03:05:51 PM
// Design Name: Snake
// Module Name: Clockdiv
// Project Name: Snake
// Target Devices: Xilinx BASYS3 Board, FPGA model XC7A35T-lcpg236C
// Tool Versions: Vivado 2023.2
// Description: Generate a clock with clock divider by 2.
// 
// Dependencies: None
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module Clockdiv(
    input clk,
    output reg clk_out
    );
    
// Generate pixel clock with clock divider. Assumes 100MHz input clock and 50MHz pixel clock
    always @(posedge clk) begin
        clk_out <= ~clk_out;
    end
    
endmodule
