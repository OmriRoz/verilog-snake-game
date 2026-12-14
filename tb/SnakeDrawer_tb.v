`timescale 1ns/1ps

module SnakeDrawer_tb;
    reg pixel_clk = 0;
    reg game_clk = 0;
    reg rstn = 1;
    reg [1:0] direction = 0;
    reg key_pressed = 0;
    reg [10:0] x = 0, y = 0;
    wire [11:0] color;
    wire ate_food, gameover;

    SnakeDrawer dut (.pixel_clk(pixel_clk), .game_clk(game_clk), .rstn(rstn),
                     .new_direction(direction), .key_pressed(key_pressed),
                     .XCoord(x), .YCoord(y), .pixel_color(color),
                     .ate_food(ate_food), .gameover(gameover));

    task tick_game;
        begin
            #5 game_clk = 1;
            #5 game_clk = 0;
        end
    endtask

    task check_cell;
        input integer col, row;
        input [11:0] expected;
        begin
            x = col * 8;
            y = row * 8;
            #5 pixel_clk = 1;
            #5 pixel_clk = 0;
            if (color !== expected)
                $fatal(1, "Cell (%0d,%0d) expected %h, got %h", col, row, expected, color);
        end
    endtask

    initial begin
        #1 rstn = 0;
        tick_game;
        rstn = 1;
        repeat (2) tick_game;
        check_cell(50, 37, 12'hF6F); // Pink head at center

        key_pressed = 1;
        direction = 2'b10; // Left is a reversal while travelling right
        tick_game;
        key_pressed = 0;
        tick_game;
        check_cell(52, 37, 12'hF6F);

        direction = 2'b01; // Turn up on the following move
        key_pressed = 1;
        tick_game;
        key_pressed = 0;
        tick_game;
        check_cell(53, 36, 12'hF6F);

        repeat (36) tick_game; // Reach row 1 and detect the wall
        check_cell(32, 26, 12'hFFF); // First white pixel in GAME OVER
        repeat (61) tick_game;
        if (gameover !== 1) $fatal(1, "Missing end-of-round pulse");
        tick_game;
        if (gameover !== 0) $fatal(1, "End-of-round pulse did not clear");
        check_cell(50, 37, 12'hF6F);
        $display("Test Passed - %m");
        $finish;
    end
endmodule
