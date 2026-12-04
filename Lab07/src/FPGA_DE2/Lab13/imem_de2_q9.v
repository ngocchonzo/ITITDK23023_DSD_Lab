// DE2/Quartus 9 compatibility ROM. Fixed firmware: local mipstest.hex.
// MEMFILE remains for interface compatibility; this board ROM always uses mipstest.hex.
// The original parameterised simulation ROM in src/imem.v is unchanged.
module imem #(parameter MEMFILE = "memfile.dat")
             (input  [5:0]  a,
              output [31:0] rd);
  reg [31:0] RAM [0:63];
  integer i;
  initial begin
    for (i = 0; i < 64; i = i + 1) RAM[i] = 32'h00000000;   // nop (sll $0, $0, 0)
    $readmemh("mipstest.hex", RAM);
  end
  assign rd = RAM[a];
endmodule
