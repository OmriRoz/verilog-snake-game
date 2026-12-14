`timescale 1ns/1ps

// E6 active-video, blanking and sync checks, aligned to the E7 output registers.
module VGA_Interface_tb;
    reg clk = 0;
    reg rstn = 0;
    reg [11:0] pixel_color = 12'h96B;
    wire [3:0] red, green, blue;
    wire Hsync, Vsync;
    wire [10:0] XCoord, YCoord;
    integer x, y, next_x, next_y;
    reg [11:0] expected_color;

    VGA_interface dut (.clk(clk), .rstn(rstn), .pixel_color(pixel_color),
                       .vgaRed(red), .vgaGreen(green), .vgaBlue(blue),
                       .Hsync(Hsync), .Vsync(Vsync), .XCoord(XCoord), .YCoord(YCoord));

    always #10 clk = ~clk;

    initial begin
        @(negedge clk);
        rstn = 1;
        for (y = 0; y < 666; y = y + 1) begin
            for (x = 0; x < 1040; x = x + 1) begin
                @(negedge clk);
                expected_color = (x < 800 && y < 600) ? pixel_color : 12'h000;
                if (XCoord !== x[10:0] || YCoord !== y[10:0] ||
                    {red, green, blue} !== expected_color)
                    $fatal(1, "Raster or RGB mismatch at (%0d, %0d)", x, y);

                // Coordinates and RGB are registered. Sync uses the live counters.
                next_x = (x == 1039) ? 0 : x + 1;
                next_y = (x == 1039) ? (y + 1) % 666 : y;
                if (Hsync !== !(next_x >= 856 && next_x < 976) ||
                    Vsync !== !(next_y >= 637 && next_y < 643))
                    $fatal(1, "Sync mismatch at (%0d, %0d)", next_x, next_y);
            end
        end
        @(negedge clk);
        if (XCoord !== 0 || YCoord !== 0) $fatal(1, "Frame did not wrap");
        $display("Test Passed - %m");
        $finish;
    end
endmodule
