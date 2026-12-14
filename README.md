# FPGA Snake

A hardware implementation of Snake for the Digilent Basys 3. Steer with the keyboard arrow keys, collect red food, and read the score on the board’s four-digit display. The pink head and green body move on a 100 × 75 grid. A collision with the blue border or the snake’s body shows **GAME OVER** before the next round starts. The center button resets the game.

## Block design

![Snake_Top block diagram showing the keyboard receiver, clock dividers, game logic, VGA interface and score display](docs/diagrams/snake-top.png)

Follow one turn through the diagram. The PS/2 receiver decodes the arrow key. `Control` transfers the direction request into the 20 Hz game clock domain. `SnakeDrawer` applies the turn, advances the snake and chooses a color for each pixel requested by the VGA interface. Eating food sends a separate pulse to the score display.

[Editable block diagram (PowerPoint)](docs/diagrams/snake-top.pptx) · [Vivado elaborated schematic](docs/diagrams/snake-elaborated.png)

## Module guide

### Clocks, reset and keyboard

| Module | Behavior |
| --- | --- |
| [Snake_Top](rtl/Snake_Top.v) | Connects the 100 MHz oscillator, center button and PS/2 pins to the game. Routes the renderer’s RGB values to VGA and its food and game-over events to the score display. |
| [Clockdiv](rtl/Clockdiv.v) | Toggles its output on each rising board-clock edge to produce the 50 MHz pixel clock. This clock also runs the reset filter and score display. |
| [Game_clockdiv](rtl/Game_clockdiv.v) | Toggles after 1,250,000 pixel-clock cycles. A complete output period takes 2,500,000 cycles, giving the game 20 movement ticks per second. |
| [Debouncer](rtl/Debouncer.v) | Samples the reset button into a saturating up/down counter. A rising transition of the counter’s most significant bit produces a single reset pulse, even if the button stays down. |
| [Ps2_Interface](rtl/Ps2_Interface.v) | Samples 11-bit frames on falling PS/2 clock edges and checks odd parity. Tracks the extended-key prefix (`E0`), release prefix (`F0`) and previous scan code to qualify key presses. |
| [Control](rtl/Control.v) | Maps scan codes `74`, `75`, `6B` and `72` to right, up, left and down. A key event toggles a bit in the PS/2 domain. Two registers sample that toggle in the game domain, where a change latches the direction and produces a one-tick strobe. |

### Game state and video

| Module | Behavior |
| --- | --- |
| [SnakeDrawer](rtl/SnakeDrawer.v) | Stores up to 100 coordinate pairs for the head and body. Each movement tick shifts the body along the previous path. A direct reversal is ignored. Eating grows the snake and requests a new food position. A collision starts a timed game-over message with a flashing border. The pixel logic maps each 8 × 8 pixel cell to a grid position. |
| [LFSR](rtl/LFSR.v) | Advances a 16-bit feedback shift register from seed `ACE1`. Maps its low byte to food columns 1–97 and its high byte to rows 2–73, placing food inside the border. |
| [VGA_interface](rtl/VGA_Interface.v) | Scans 1,040 pixel periods per line and 666 lines per frame. The visible area is 800 × 600. It registers the coordinates and four bits per RGB channel, blanks the output outside the visible area and generates active-low horizontal and vertical sync. |

### Score and arithmetic

The score path begins with the rising edge of `ate_food`. A carry from the units digit can propagate through tens, hundreds and thousands in the same update.

| Module | Behavior |
| --- | --- |
| [Score_Display](rtl/Score_Display.v) | Samples the food event in the pixel clock domain and increments four decimal digits. A scan counter selects one active-low anode at a time and a decoder drives the seven segments. Reset or the end-of-round signal clears all digits. |
| [Lim_Inc](rtl/Lim_Inc.v) | Adds a one-bit carry-in to the current value. If the result reaches the configured limit, it returns zero and raises carry-out. The score uses four instances with limit 10. |
| [CSA](rtl/CSA.v) | Recursively splits a conditional-sum adder into lower and upper halves. The upper half computes both carry-in possibilities in parallel, and the lower half’s carry selects the result. [Conditional-sum block diagram](docs/diagrams/conditional-sum-adder.png) |
| [FA](rtl/FA.v) | Implements the one-bit base case of the recursive adder. XOR gates produce the sum, while the input pair and carry-in determine carry-out. [Full-adder gate diagram](docs/diagrams/full-adder.png) |

## Simulation

Add [rtl/](rtl/) as **Design Sources** and [tb/](tb/) as **Simulation Sources** in Vivado. Select one bench as the simulation top, choose **Run Behavioral Simulation**, then **Run All**. Each bench prints `Test Passed` on success.

| Simulation top | Origin | What it checks |
| --- | --- | --- |
| [FA_tb](tb/FA_tb.v) | Lab 1 | All eight input combinations, including carry-in and carry-out. |
| [CSA_tb](tb/CSA_tb.v) | Lab 1 | All 128 combinations of two three-bit operands and a carry-in, compared with arithmetic addition. |
| [Lim_Inc_tb](tb/Lim_Inc_tb.v) | Lab 2 | All 16 four-bit inputs with carry-in clear and set, including decimal rollover and above-limit inputs. |
| [Ps2_Interface_tb](tb/Ps2_Interface_tb.v) | Adapted from Lab 5 | Sends the original 16-byte keyboard sequence with data stable before sampling. Checks scan codes, press and release behavior, repeat suppression and rejection of a bad-parity frame. |
| [VGA_Interface_tb](tb/VGA_Interface_tb.v) | Adapted from Lab 6 | Checks coordinates, RGB, blanking and both sync pulses at every pixel of a full frame, including line boundaries and frame wrap. Accounts for the one-clock offset between registered coordinates and live sync counters. |
| [SnakeDrawer_tb](tb/SnakeDrawer_tb.v) | Added for Lab 7 | Observes rendered cells to verify the starting head position, forward movement, reversal rejection and an upward turn. Drives into a wall, checks the game-over graphic and pulse, then verifies the next round starts at the center. |

All six benches pass with Icarus Verilog 12. The game bench exercises the renderer and game logic together. Keyboard decoding, VGA timing and score arithmetic are checked separately.

## Board setup

The original design used Vivado 2023.2 and FPGA part `xc7a35tlcpg236-2L`. Select `Snake_Top` as the synthesis top and add [the board constraints](constraints/fpga_lab_constraints.xdc) as a constraints source. Connect a VGA monitor and a keyboard to the board’s USB host port, generate the bitstream, and program the board through Vivado Hardware Manager.
