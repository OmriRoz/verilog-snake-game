# FPGA Snake

Snake in Verilog for the Digilent Basys 3. This design was developed by Mickey Wolf and Omri Rozenblum for Tel Aviv University's FPGA Lab 7.

Use the arrow keys to steer toward red food. The snake grows when it eats, and the board's seven-segment display shows the score. Hitting the border or the snake's body ends the round. The game restarts after the game-over screen. Press the center button to reset.

## RTL

All 13 Verilog source files are in [rtl/](rtl/). The main entry points are listed below.

| Module | Role |
| --- | --- |
| [Snake_Top](rtl/Snake_Top.v) | Wires together the keyboard, clocks, game logic, VGA output and score display. |
| [Ps2_Interface](rtl/Ps2_Interface.v) and [Control](rtl/Control.v) | Decode keyboard input and transfer direction changes into the game clock domain. |
| [SnakeDrawer](rtl/SnakeDrawer.v) | Updates the snake, detects collisions and chooses each pixel's color. |
| [LFSR](rtl/LFSR.v) | Generates pseudorandom values for food placement. |
| [VGA_interface](rtl/VGA_Interface.v) | Generates VGA timing and drives the monitor output. |
| [Score_Display](rtl/Score_Display.v) | Updates the score and drives the seven-segment display. |

## Use in Vivado

Add all files in `rtl/` as design sources and select `Snake_Top` as the top module. The original lab project used Vivado 2023.2, FPGA part `xc7a35tlcpg236-2L`, and a 100 MHz board clock. For hardware implementation, supply the Basys 3 pin and timing constraints from the original lab project.
