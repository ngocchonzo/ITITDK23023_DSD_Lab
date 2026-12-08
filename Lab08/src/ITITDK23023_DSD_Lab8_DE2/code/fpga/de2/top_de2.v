`timescale 1ns/1ps
// Lab 8 DE2 port, student ITITDK22137.
// Terasic DE2, Cyclone II EP2C35F672C6, 50 MHz.
// LAB is set in each Quartus project's QSF: 0, 1, 2, 3, 5 or 17.
// KEY0 reset; KEY1 STEP; both physical buttons are active low.
// LAB17: SW9 run, SW7:5 selector, SW4:0 address, SW8 upper half.
// HEX3:0 value, HEX4 {ForwardAE,ForwardBE}, HEX5 selector.
// LEDR0 stall, LEDR1 FlushD, LEDR2 FlushE, LEDR7 CPU clock,
// LEDR8 MemWrite, LEDR9 done. Other red LEDs and all green LEDs off.
// HEX6/HEX7 are blank. Keep SW9 low during manual stepping.
module top_de2 #(
    parameter LAB = 0,
    parameter DIV = 23,
    parameter DB = 19,
    parameter MEMFILE = "riscvtest64.txt"
)(
    input CLOCK_50,
    input [3:0] KEY,
    input [17:0] SW,
    output [17:0] LEDR,
    output [8:0] LEDG,
    output [6:0] HEX0, HEX1, HEX2, HEX3,
    output [6:0] HEX4, HEX5, HEX6, HEX7
);
    wire [15:0] half;
    wire [3:0] d4, d5;
    wire [9:0] leds;

    generate
        if (LAB == 17) begin : g_cpu
            wire [31:0] value;
            wire [6:0] hz;
            wire mw, done, cclk;
            cpu_board #(.DIV(DIV), .DB(DB), .MEMFILE(MEMFILE)) board (
                .clk(CLOCK_50), .btn_reset(~KEY[0]), .btn_step(~KEY[1]),
                .run(SW[9]), .sel(SW[7:5]), .addr(SW[4:0]),
                .value(value), .hz(hz), .memwrite_led(mw),
                .done_led(done), .cpu_clk_led(cclk)
            );
            assign half = SW[8] ? value[31:16] : value[15:0];
            assign d4 = hz[6:3];
            assign d5 = {1'b0, SW[7:5]};
            assign leds = {done, mw, cclk, 4'b0000, hz[2:0]};
        end else begin : g_demo
            wire reset, step;
            debounce #(DB) dbr (CLOCK_50, ~KEY[0], reset);
            debounce #(DB) dbs (CLOCK_50, ~KEY[1], step);
            if (LAB == 0) begin : g_lab0
                lab0_demo d (SW[9:0], half, leds);
            end else if (LAB == 1) begin : g_lab1
                lab1_demo d (step, reset, SW[9:0], half, leds);
            end else if (LAB == 2) begin : g_lab2
                lab2_demo d (SW[9:0], half, leds);
            end else if (LAB == 3) begin : g_lab3
                lab3_demo d (SW[9:0], half, leds);
            end else if (LAB == 5) begin : g_lab5
                lab5_demo d (SW[9:0], half, leds);
            end else begin : g_invalid
                // Unsupported LAB value: blank numeric zero, LEDs off.
                assign half = 16'h0000;
                assign leds = 10'b0;
            end
            assign d4 = 4'h0;
            assign d5 = 4'h0;
        end
    endgenerate

    assign LEDR = {8'b0, leds};
    assign LEDG = 9'b0;
    hex7seg h0 (half[3:0], HEX0);
    hex7seg h1 (half[7:4], HEX1);
    hex7seg h2 (half[11:8], HEX2);
    hex7seg h3 (half[15:12], HEX3);
    hex7seg h4 (d4, HEX4);
    hex7seg h5 (d5, HEX5);
    assign HEX6 = 7'b1111111;
    assign HEX7 = 7'b1111111;
endmodule
