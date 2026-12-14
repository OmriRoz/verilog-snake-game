`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company:         Tel Aviv University
// Engineer:        Mickey Wolf & Omri Rozenblum
// 
// Create Date: 04/21/2025 01:00:07 PM
// Design Name: PS2 Protocol
// Module Name: Ps2_Interface
// Project Name: Snake
// Target Devices: Xilinx BASYS3 Board, FPGA model XC7A35T-lcpg236C
// Tool Versions: Vivado 2023.2
// Description: PS/2 Keyboard interface receiver and decoder.
//     - Captures serial PS/2 data on falling edge of PS2Clk.
//     - Detects and parses valid scan codes.
//     - Filters out break codes (F0) and extended codes (E0).
//     - Generates a one-cycle keyPressed pulse only on valid key press.
// 
// Dependencies: None
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module Ps2_Interface(
    input wire PS2Clk,
    input wire rstn,
    input wire PS2Data,
    output reg [7:0] scancode,
    output reg keyPressed
    );
    
    reg [10:0] data;
    reg [3:0] data_count;
    reg [7:0] last_scancode;
    reg parity_error;
    reg release_check;
    reg key_qualifier_check;
    reg release_flag;
    reg [7:0] scancode_before_release;
    reg [7:0] scancode_after_release;
    reg release_mode;
    
   always @(negedge PS2Clk or negedge rstn) begin
        if (!rstn) begin
            scancode <= 8'b0;
            last_scancode <= 8'b1;
            keyPressed <= 0;
            data <= 11'b0;
            data_count <= 0; 
            release_flag <= 0;
            release_mode <= 0;
            scancode_before_release <= 8'b1;
            scancode_after_release <= 8'b1;
        end
        else begin
            // Always shift data
            data <= {PS2Data, data[10:1]};
            data_count <= data_count + 1;

            if (data_count == 10) begin //got full packet except stop bit
                data_count <= 0; // ready for next packet
                
                //check data
                parity_error = (~(^data[9:2]) ^ data[10] == 1) ? 1:0; 
                release_check = (data[9:2] == 8'hf0) ? 1:0;
                key_qualifier_check = (data[9:2] == 8'he0) ? 1:0;
                
                if (!parity_error) begin // parity OK
                    if (release_check ||  key_qualifier_check) begin
                        // F0 = break, E0 = extended code, don't generate keyPress pulse
                        scancode <= data[9:2];
                        if (release_check) begin
                            scancode_before_release <= scancode;
                            release_flag <= 1;
                            if (!release_mode) //if release_mode is already high, it means two keys are pressed.
                                release_mode <= 1;
                            else
                                release_mode <= 0;
                        end
                    end
                    
                    else begin
                        // Real scancode, accept it
                        scancode <= data[9:2]; // update scancode
                        if (scancode == 8'hf0) //capture key after release
                            scancode_after_release <= data[9:2];
                            
                        if (data[9:2] == scancode && release_flag == 1) begin //send keyPressed pulse on repeated presses
                            keyPressed <= 1;
                            release_flag <= 0;
                        end
                        
                        else if (data[9:2] != scancode && scancode != 8'hf0) begin //normal press
                            if (release_mode) begin
                                release_mode <= 0;
                                if  (scancode_after_release == data[9:2] || scancode_before_release != data[9:2]) //handle edge cases when two keys are pressed
                                    keyPressed <= 1;
                                else
                                    keyPressed <= 0;
                            end
                            else
                                keyPressed <= 1; //no release mode so valid scancode
                            release_flag <= 0;
                        end
                        else begin
                            keyPressed <= 0; //none match, no pulse
                        end
                    end
                end
                else begin
                    // Parity error, ignore
                end
            end
            else begin
                keyPressed <= 0; // one-cycle pulse only
            end
        end
    end

endmodule
