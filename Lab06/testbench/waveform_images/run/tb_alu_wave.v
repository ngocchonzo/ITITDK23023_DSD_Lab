`timescale 1ns/1ps
module tb_alu_wave;
 reg [31:0] a,b; reg [2:0] alucontrol; wire [31:0] result; wire zero;
 alu dut(a,b,alucontrol,result,zero);
 initial begin
  $dumpfile("alu_slt.vcd"); $dumpvars(0,tb_alu_wave);
  alucontrol=3'b111; a=32'h80000000; b=32'h00000001; #10;
  a=32'h7fffffff; b=32'hffffffff; #10;
  a=32'h00000003; b=32'h00000005; #10; $finish;
 end
endmodule
