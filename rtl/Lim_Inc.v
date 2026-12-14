`timescale 1ns/10ps
//////////////////////////////////////////////////////////////////////////////////
// Company:         Tel Aviv University
// Engineer:        Mickey Wolf & Omri Rozenblum
// 
// Create Date:     11/12/2018 08:59:38 PM
// Design Name:     Snake
// Module Name:     Lim_Inc
// Project Name:    Snake
// Target Devices:  Xilinx BASYS3 Board, FPGA model XC7A35T-lcpg236C
// Tool Versions:   Vivado 2023.2
// Description:     Incrementor modulo L, where the input a is *saturated* at L 
//                  If a+ci>L, then the output will be s=0,co=1 anyway.
// 
// Dependencies:    CSA
// 
// Revision:        2.0
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
module Lim_Inc(a, ci, sum, co);
    
    parameter L = 10;
    parameter N = $clog2(L);
    
    input [N-1:0] a;
    input ci;
    output [N-1:0] sum;
    output co;

    // FILL HERE
    wire [N-1:0] t_sum;
    wire t_co;
    CSA #(N) CSA0(a, {N{1'b0}}, ci, t_sum, t_co);
    
    assign co = ({t_co, t_sum} > L - 1) ? 1'b1 : 1'b0;
    assign sum = ({t_co, t_sum} > L - 1) ? {N{1'b0}} : t_sum;

endmodule
