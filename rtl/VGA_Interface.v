`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company:         Tel Aviv University
// Engineer:        Mickey Wolf & Omri Rozenblum
// 
// Create Date: 04/28/2025 12:52:31 PM
// Design Name: VGA Protocol
// Module Name: VGA_interface
// Project Name: Snake
// Target Devices: Xilinx BASYS3 Board, FPGA model XC7A35T-lcpg236C
// Tool Versions: Vivado 2023.2
// Description: 
// Generates VGA synchronization signals (Hsync, Vsync) and (X, Y) pixel
// coordinates for 800x600 resolution using a 50 MHz
// pixel clock. Receives pixel color from Drawer and outputs it as VGA RGB
// signals, blanking colors outside the visible area.
// Inputs:
//   - clk: pixel clock (50 MHz)
//   - rstn: active-low reset
//   - pixel_color[11:0]: pixel color from Drawer
// Outputs:
//   - vgaRed[3:0], vgaGreen[3:0], vgaBlue[3:0]: VGA color signals
//   - Hsync, Vsync: VGA synchronization signals
//   - XCoord[10:0], YCoord[10:0]: current pixel coordinates

// Dependencies: Drawer
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module VGA_interface(
    input clk,
    input rstn,
    input [11:0] pixel_color,
    output reg [3:0] vgaRed,
    output reg [3:0] vgaGreen,
    output reg [3:0] vgaBlue,
    output reg Hsync,
    output reg Vsync,
    output reg [10:0] XCoord,
    output reg [10:0] YCoord
    );
    
    reg [10:0] hcount;
    reg [10:0] vcount;
    
//  Increment hcount
    always @(posedge clk or negedge rstn) begin
        if (!rstn) hcount <= 0;
        else begin
            if (hcount == 11'd1039) hcount <= 0;
            else hcount <= hcount + 1;
        end 
    end
    
// Toggle Hsync
    always @(*) begin
        if (hcount >= 11'd856 && hcount < 11'd976)
            Hsync = 0;
        else
            Hsync = 1;
    end
   
// Increment vcount
    always @(posedge clk or negedge rstn) begin
        if (!rstn) vcount <= 0;
        else begin
            if (vcount == 11'd665 && hcount == 11'd1039) vcount <= 0;
            else if (hcount == 11'd1039) vcount <= vcount + 1;
        end 
    end
    
// Toggle Vsync
    always @(*) begin
        if (vcount >= 11'd637 && vcount < 11'd643)
            Vsync = 0;
        else
            Vsync = 1;
    end


// Take care of register resets and connections
    always @(posedge clk or negedge rstn) begin 
        if (!rstn) begin 
            vgaRed <= 4'b0;
            vgaGreen <= 4'b0;
            vgaBlue <= 4'b0;
            XCoord <= 0;
            YCoord <= 0;
         end 
         else begin
            XCoord <= hcount;
            YCoord <= vcount;
            if ((hcount <= 799) && (vcount <= 599)) begin
                vgaRed <= pixel_color[11:8];
                vgaGreen <= pixel_color[7:4];
                vgaBlue <= pixel_color[3:0];
            end else begin
                //Set colors to 0 outside of visible zone.
                vgaRed <= 4'b0;
                vgaGreen <= 4'b0;
                vgaBlue <= 4'b0;
            end
         end
     end
     
endmodule

