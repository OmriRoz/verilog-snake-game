`timescale 1ns/10ps
//////////////////////////////////////////////////////////////////////////////////
// Company:         Tel Aviv University
// Engineer:        Mickey Wolf & Omri Rozenblum
// 
// Create Date:     11/12/2018 08:59:38 PM
// Design Name:     Snake
// Module Name:     Score_Display
// Project Name:    Snake
// Target Devices:  Xilinx BASYS3 Board, FPGA model XC7A35T-lcpg236C
// Tool versions:   Vivado 2023.2
// Description:
//    Displays the player's score using 4-digit 7-segment display.
//    - Updates score via chained Lim_Inc modules
//    - Converts binary score to 7-segment format
//    - Implements digit multiplexing
//    - Uses ate_food pulse (synchronized) to increment score
//
// Dependencies:    SnakeDrawer
//
// Revision:        5.0
// Additional Comments: 
//
//////////////////////////////////////////////////////////////////////////////////

module Score_Display(
    input clk,
    input rst, //active high
    input ate_food, //pulse
    input gameover, //for score reset
    output reg [6:0] a_to_g,
    output reg [3:0] an,
    output wire dp 
	 );
    
    // outputs to the display
    reg [3:0] score1; 
    reg [3:0] score2;
    reg [3:0] score3;
    reg [3:0] score4; 
    
    //intermediate wires for calculations
    wire [3:0] f_score1; 
    wire [3:0] f_score2;
    wire [3:0] f_score3;
    wire [3:0] f_score4; 
    
    wire [1:0] s;
    wire co1, co2, co3, co4;	 
    reg [3:0] digit;
    
    // ate_food pulse sync to pixel clock
    reg [1:0] ate_sync;
    always @(posedge clk) begin
        ate_sync <= {ate_sync[0], ate_food};  // sync to clk domain
    end
    wire ate_pulse = (ate_sync == 2'b01);  // rising edge pulse     
    
    // Lim inc instances to calculate score
    Lim_Inc #(10) Inc1 (.a(score1), .ci(ate_pulse), .sum(f_score1), .co(co1));
    Lim_Inc #(10) Inc2 (.a(score2), .ci(ate_pulse && co1), .sum(f_score2), .co(co2));
    Lim_Inc #(10) Inc3 (.a(score3), .ci(ate_pulse && co2), .sum(f_score3), .co(co3));
    Lim_Inc #(10) Inc4 (.a(score4), .ci(ate_pulse && co3), .sum(f_score4), .co(co4));
    
    // For 50MHz clock
    reg [19:0] clkdiv = 19'b0;
    assign s = clkdiv[19:18]; // this effectively generates the frequency division, since these bits are toggled every 2^18 clock cycles 
                            
    assign dp = 1'b1;           // dot indicator always 1 - not relevant in this design
      
    // Update score    
    always @(posedge clk)
    begin
        if (rst || gameover) begin
            score1 <= 4'b0;
            score2 <= 4'b0;
            score3 <= 4'b0;
            score4 <= 4'b0;
        end else begin
            score1 <= f_score1;
            score2 <= f_score2;
            score3 <= f_score3;
            score4 <= f_score4;
        end
    end
    
    // Refresh display
    always @(posedge clk)
        case(s)
            0:digit = score1; // s is 00 -->0
            1:digit = score2; // s is 01 -->1
            2:digit = score3; // s is 10 -->2
            3:digit = score4; // s is 11 -->3           
            default:digit = f_score1;
        endcase
       
   //decoder or truth-table for 7a_to_g display values
   always @(*)
       case(digit)
           //////////<---MSB-LSB<---/////
           //////////////gfedcba/////////                                                       a
           0:a_to_g = 7'b1000000;////0000                                                      __                    
           1:a_to_g = 7'b1111001;////0001                                                   f/   /b
           2:a_to_g = 7'b0100100;////0010                                                    g
           //                                                                              __    
           3:a_to_g = 7'b0110000;////0011                                              e /   /c
           4:a_to_g = 7'b0011001;////0100                                               __
           5:a_to_g = 7'b0010010;////0101                                             d  
           6:a_to_g = 7'b0000010;////0110
           7:a_to_g = 7'b1111000;////0111
           8:a_to_g = 7'b0000000;////1000
           9:a_to_g = 7'b0010000;////1001
           'hA:a_to_g = 7'b0111111; // dash-(g)
           'hB:a_to_g = 7'b1111111; // all turned off
           'hC:a_to_g = 7'b1110111;
           
           default: a_to_g = 7'b0000000; // U
   endcase
   
   // only one anode is lowered to 0 (active low) to choose the digit
   always @(*)begin
       an=4'b1111;
       an[s] = 0;
   end
   
   //clkdiv counter ticking
   always @(posedge clk or posedge rst) begin
       if (rst)
           clkdiv <= 0;
       else
           clkdiv <= clkdiv+1;
   end


endmodule