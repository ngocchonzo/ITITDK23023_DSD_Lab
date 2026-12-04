module lab1_ex2(SW, LEDG, LEDR);

    input  [17:0] SW;
    output [7:0]  LEDG;
    output [17:0] LEDR;

    assign LEDR = SW;

    // a = SW[0], b = SW[1]  ->  LEDG[0] = Sum, LEDG[1] = Carry
    // To test the other styles, change the module name below to
    // half_adder_behavior or half_adder_structural
   half_adder_structural DUT(
        .a(SW[0]),
        .b(SW[1]),
        .s(LEDG[0]),
        .Cout(LEDG[1])
    );

    assign LEDG[7:2] = 6'b000000;

endmodule
