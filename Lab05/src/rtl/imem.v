`timescale 1ns/1ps
// imem: instruction memory (ROM), 64 words, loaded from a hex file
//   word address = byte address / 4  ->  a = pc[7:2]
//   FILE: the program; Quartus and the simulators both accept $readmemh
module imem #(parameter FILE = "memfile.dat")
            (input  [5:0]  a,
             output [31:0] rd);
  (* ramstyle = "logic", romstyle = "logic" *) reg [31:0] RAM [0:63];   // DE2 (Cyclone II): asynchronous read -> logic cells
  // the .dat file has exactly 64 words (unused words = 0 = nop)
`ifdef ALTERA_RESERVED_QIS
  // Quartus II 13.0 (DE2 / Cyclone II) only accepts a string LITERAL in $readmemh, not a parameter:
  // choose the literal with a generate-if on the parameter (same behaviour, same file for every tool)
  generate
    if      (FILE == "fib.dat")      begin : g_fib  initial $readmemh("fib.dat",      RAM); end
    else if (FILE == "test_ext.dat") begin : g_ext  initial $readmemh("test_ext.dat", RAM); end
    else                             begin : g_mem  initial $readmemh("memfile.dat",  RAM); end
  endgenerate
`else
  initial $readmemh(FILE, RAM);      // simulators (Icarus, ModelSim): any file name
`endif
  assign rd = RAM[a];
endmodule
