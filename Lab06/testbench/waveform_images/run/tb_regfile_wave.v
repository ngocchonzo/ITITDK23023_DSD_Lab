`timescale 1ns/1ps
module tb_regfile_wave;
 reg clk=0,we3=0; reg [4:0] ra1=0,ra2=0,wa3=0; reg [31:0] wd3=0; wire [31:0] rd1,rd2;
 regfile dut(clk,we3,ra1,ra2,wa3,wd3,rd1,rd2);
 always #5 clk=~clk;
 initial begin
  $dumpfile("regfile.vcd"); $dumpvars(0,tb_regfile_wave);
  #2; we3=1; wa3=5'd3; wd3=32'd21; #10; we3=0; ra1=5'd3; #2;
  #8; wd3=32'd9; wa3=5'd3; #10; ra1=5'd3; #2;
  #8; we3=1; wa3=0; wd3=32'hffff; #10; we3=0; ra1=0; #2; #8; $finish;
 end
endmodule
