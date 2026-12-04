module lab1_ex4(SW, LEDG, LEDR);

    input  [17:0] SW;
    output [7:0]  LEDG;
    output [17:0] LEDR;

    assign LEDR = SW;

    // A = SW[3:0], B = SW[7:4], Cin = SW[8]  ->  Sum = LEDG[3:0], Cout = LEDG[4]
    four_bit_adder_STRU DUT(
        .cin(SW[8]),
        .a(SW[3:0]),
        .b(SW[7:4]),
        .s(LEDG[3:0]),
        .cout(LEDG[4])
    );

    // To test the other styles, comment out the block above and use one of these:
    // Four_bit_Adder_DF DUT(.A(SW[3:0]), .B(SW[7:4]), .Cin(SW[8]), .Sum(LEDG[3:0]), .Cout(LEDG[4]));
    // Four_bit_Adder_BH DUT(.A(SW[3:0]), .B(SW[7:4]), .Cin(SW[8]), .Sum(LEDG[3:0]), .Cout(LEDG[4]));

    assign LEDG[7:5] = 3'b000;

endmodule
