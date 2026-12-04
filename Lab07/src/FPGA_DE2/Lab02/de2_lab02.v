// de2_lab02: Labs 0-4 on the DE10-Lite - set LAB below
//   SW[9:0] = inputs, LEDR[9:0] = outputs, HEX3..HEX0 = hex, KEY[0] = reset, KEY[1] = step
module de2_lab02 #(parameter LAB = 2)
                        (input        CLOCK_50,
                         input  [1:0] KEY,
                         input  [9:0] SW,
                         output [9:0] LEDR,
                         output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5);
  wire        rst, step;
  wire [15:0] hex;
  debounce #(19) d1 (CLOCK_50, ~KEY[0], rst);   // keys are active low
  debounce #(19) d2 (CLOCK_50, ~KEY[1], step);
  lab_demos #(LAB) demo (CLOCK_50, rst, step, SW, LEDR, hex);
  hex7seg h0 (hex[3:0],   HEX0);
  hex7seg h1 (hex[7:4],   HEX1);
  hex7seg h2 (hex[11:8],  HEX2);
  hex7seg h3 (hex[15:12], HEX3);
  assign HEX4 = 7'b1111111;                          // off
  assign HEX5 = 7'b1111111;
endmodule
