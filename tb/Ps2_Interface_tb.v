`timescale 1ns/1ps

// E5 keyboard stimulus, with data set up before each falling clock edge.
module Ps2_Interface_tb;
    reg PS2Clk = 1;
    reg PS2Data = 1;
    reg rstn = 1;
    wire [7:0] scancode;
    wire keyPressed;

    Ps2_Interface dut (.PS2Clk(PS2Clk), .rstn(rstn), .PS2Data(PS2Data),
                       .scancode(scancode), .keyPressed(keyPressed));

    task send_byte;
        input [7:0] code;
        input corrupt_parity;
        reg [10:0] frame;
        integer bit_index;
        begin
            frame = {1'b1, (~^code) ^ corrupt_parity, code, 1'b0};
            for (bit_index = 0; bit_index < 11; bit_index = bit_index + 1) begin
                PS2Data = frame[bit_index];
                #5 PS2Clk = 0;
                #5 PS2Clk = 1;
            end
            PS2Data = 1;
        end
    endtask

    task check_byte;
        input [7:0] code;
        begin
            send_byte(code, 1'b0);
            if (scancode !== code)
                $fatal(1, "Sent %h, decoded %h", code, scancode);
        end
    endtask

    initial begin
        #1 rstn = 0;
        #5 rstn = 1;
        check_byte(8'h1A);
        if (keyPressed !== 1'b1) $fatal(1, "Missing first key press");
        check_byte(8'hF0);
        if (keyPressed !== 1'b0) $fatal(1, "Break prefix generated a press");
        check_byte(8'h1A);
        if (keyPressed !== 1'b0) $fatal(1, "Released key generated a press");

        check_byte(8'h1D);
        check_byte(8'h1D);
        if (keyPressed !== 1'b0) $fatal(1, "Typematic repeat generated a press");
        check_byte(8'h1D);
        check_byte(8'hF0);
        check_byte(8'h1D);
        check_byte(8'h1D);
        check_byte(8'hF0);
        check_byte(8'h1D);
        check_byte(8'hE0);
        check_byte(8'h4A);
        check_byte(8'hE0);
        check_byte(8'hF0);
        check_byte(8'h4A);

        send_byte(8'h75, 1'b1);
        if (scancode !== 8'h4A || keyPressed !== 1'b0)
            $fatal(1, "Bad parity changed the decoder output");
        $display("Test Passed - %m");
        $finish;
    end
endmodule
