`timescale 1ns/10ps
//////////////////////////////////////////////////////////////////////////////////
// Company:         Tel Aviv University
// Engineer:        Mickey Wolf & Omri Rozenblum
// 
// Create Date:     11/12/2018 08:59:38 PM
// Design Name:     Snake
// Module Name:     FA
// Project Name:    Snake
// Target Devices:  Xilinx BASYS3 Board, FPGA model XC7A35T-lcpg236C
// Tool Versions:   Vivado 2023.2
// Description:     Well known full adder
// 
// Dependencies:    None
// 
// Revision:        2.0
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
module FA(a, b, ci, sum, co);

  input   a, b, ci;
  output  sum, co;
  wire axb;
  
  // FILL HERE
 assign axb = a^b;
 assign sum = axb^ci;
 assign co = (ci & axb) | (a & b);

endmodule
