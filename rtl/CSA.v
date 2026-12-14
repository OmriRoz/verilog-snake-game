`timescale 1ns/10ps
//////////////////////////////////////////////////////////////////////////////////
// Company:         Tel Aviv University
// Engineer:        Mickey Wolf & Omri Rozenblum
// 
// Create Date:     11/10/2018 08:59:38 PM
// Design Name:     Snake
// Module Name:     CSA
// Project Name:    Snake
// Target Devices:  Xilinx BASYS3 Board, FPGA model XC7A35T-lcpg236C
// Tool Versions:   Vivado 2023.2
// Description:     Variable length binary adder. The parameter N determines
//                  the bit width of the operands. Implemented according to 
//                  Conditional Sum Adder.
// 
// Dependencies:    FA
// 
// Revision:        2.0
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
module CSA(a, b, ci, sum, co);

    parameter N=4;
    parameter K = N >> 1;
    
    input [N-1:0] a;
    input [N-1:0] b;
    input ci;
    output [N-1:0] sum;
    output co;
    
	
    // FILL HERE
    wire [N-K-1:0] sum1, sum2;
    wire co1, co2, co3;
    wire [K-1:0] sum3;
    
    generate
        if(N == 1) begin 
            // If N is 1, use a single full adder (FA) to compute the sum and carry
            FA fulladder(a, b, ci, sum, co);
        end else begin
            // Recursively apply the Conditional Sum Adder (CSA) principle
            // Compute sum and carry assuming carry-in is 1
            CSA #(N-K) CSAC1(a[N-1:K],b[N-1:K],1'b1, sum1, co1);
            
            // Compute sum and carry assuming carry-in is 0
            CSA #(N-K) CSAC0(a[N-1:K],b[N-1:K],1'b0, sum2, co2);
            
            // Compute the sum and carry for the lower K bits
            CSA #(K) CSASelect(a[K-1:0], b[K-1:0], ci, sum3, co3);
            
            // Select the appropriate carry and sum based on co3 (carry from lower bits)
            assign co = (co3) ? co1 : co2;
            assign sum[N-1:K] = (co3) ? sum1 : sum2;
            assign sum[K-1:0] = sum3;
        end
    endgenerate    
endmodule
