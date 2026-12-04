module lab1_ex3(SW, LEDG, LEDR);

    input  [17:0] SW;
    output [7:0]  LEDG;
    output [17:0] LEDR;

    assign LEDR = SW;

    // a = SW[0], b = SW[1], cin = SW[2]  ->  LEDG[0] = Sum, LEDG[1] = Cout
    // To test the other styles, change the module name below to
    // full_adder_BH_case, full_adder_BH_if, full_adder_BH or full_adder_STRU
     full_adder_STRU DUT(
        .a(SW[0]),
        .b(SW[1]),
        .cin(SW[2]),
        .s(LEDG[0]),
        .cout(LEDG[1])
    );

    assign LEDG[7:2] = 6'b000000;

endmodule
