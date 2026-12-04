`timescale 1ns/1ps
module tb_mux4_wave;
 reg [3:0] d0,d1,d2,d3; reg [1:0] s; wire [3:0] y;
 mux4 #(4) dut(d0,d1,d2,d3,s,y);
 initial begin
  $dumpfile("mux4.vcd"); $dumpvars(0,tb_mux4_wave);
  d0=0; d1=1; d2=2; d3=3; s=0; #10;
  s=1; #10; s=2; #10; s=3; #10;
  d0=4; d1=5; d2=6; d3=7; #10;
  $finish;
 end
endmodule
