module lab1_ex6(SW, LEDG, LEDR);

    input  [17:0] SW;
    output [7:0]  LEDG;
    output [17:0] LEDR;

    assign LEDR = SW;

    // i0..i3 = SW[0]..SW[3], s0 = SW[4], s1 = SW[5]  ->  LEDG[0] = y
    mux41_structural DUT(
        .i0(SW[0]),
        .i1(SW[1]),
        .i2(SW[2]),
        .i3(SW[3]),
        .s0(SW[4]),
        .s1(SW[5]),
        .y(LEDG[0])
    );

    // To test the other styles, comment out the block above and use one of these:
    // mux41_df    DUT(.i0(SW[0]), .i1(SW[1]), .i2(SW[2]), .i3(SW[3]), .s0(SW[4]), .s1(SW[5]), .y(LEDG[0]));
    // mux41beh_v1 DUT(.in(SW[3:0]), .s(SW[5:4]), .y(LEDG[0]));
    // mux41beh_v2 DUT(.in(SW[3:0]), .s(SW[5:4]), .y(LEDG[0]));

    assign LEDG[7:1] = 7'b0000000;

endmodule
