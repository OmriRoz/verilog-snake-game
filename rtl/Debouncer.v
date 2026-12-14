//////////////////////////////////////////////////////////////////////////////////
// Company:         Tel Aviv University
// Engineer:        Mickey Wolf & Omri Rozenblum
//
// Create Date:     05/05/2019 08:59:38 PM
// Design Name:     Debouncer
// Module Name:     Debouncer
// Project Name:    Snake
// Target Devices:  Xilinx BASYS3 Board, FPGA model XC7A35T-lcpg236C
// Tool versions:   Vivado 2023.2
// Description:     Debouncer for user inputs.
// Dependencies:    None
//
// Revision:              
// Additional Comments:
//
//////////////////////////////////////////////////////////////////////////////////
module Debouncer(clk, input_unstable, output_stable);

   input clk, input_unstable;
   output reg output_stable;
   
   parameter COUNTER_BITS = 2;
   reg prev_msb = 0;
   reg [COUNTER_BITS-1:0] counter; // Hysteresis counter
   reg stable_state;               // Holds the stable state
   
   wire counter_max = (counter == {COUNTER_BITS{1'b1}});
   wire counter_min = (counter == {COUNTER_BITS{1'b0}});

   // Simulation-only init block
   initial begin
      counter = 0;
      stable_state = 0;
   end

   always @(posedge clk) begin
      if (input_unstable == 1'b1) begin
         if (!counter_max)
            counter <= counter + 1;
      end else begin
         if (!counter_min)
            counter <= counter - 1;
      end

      // Update the stable state based on counter saturation  

   if (counter[COUNTER_BITS-1] & ~prev_msb)
      stable_state <= 1'b1;   // Pulse 1 cycle on MSB rising
   else
      stable_state <= 1'b0;   // Otherwise 0

   prev_msb <= counter[COUNTER_BITS-1];
   
   output_stable <= stable_state;
   end

endmodule
