// A3 - NOR is also universal
// NOT, OR, AND, NAND and XNOR using 2-input NOR gates only

module nor_universal (
    input a, b,
    output y_not, y_or, y_and, y_nand, y_xnor
    );

    wire n_ab, nb, x1, x2;

    // NOT
    nor g1 (y_not, a, a);

    // OR
    nor g2 (n_ab, a, b);
    nor g3 (y_or, n_ab, n_ab);

    // AND
    nor g4 (nb, b, b);
    nor g5 (y_and, y_not, nb);

    // NAND
    nor g6 (y_nand, y_and, y_and);

    // XNOR - four NOR gates
    nor g7 (x1, a, n_ab);
    nor g8 (x2, b, n_ab);
    nor g9 (y_xnor, x1, x2);

endmodule
