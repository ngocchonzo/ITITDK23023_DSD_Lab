// A2 - NAND is a universal gate
// NOT, AND, OR, NOR and XOR using only 2-input NAND gates

module nand_universal (
    input a, b,
    output y_not, y_and, y_or, y_nor, y_xor
    );

    wire n_ab, nb, x1, x2;

    // NOT
    nand g1 (y_not, a, a);

    // AND
    nand g3 (n_ab, a, b);
    nand g4 (y_and, n_ab, n_ab);

    // OR
    nand g5 (nb, b, b);
    nand g6 (y_or, y_not, nb);

    // NOR
    nand g7 (y_nor, y_or, y_or);

    // XOR - four NAND gates
    nand g8 (x1, a, n_ab);
    nand g9 (x2, b, n_ab);
    nand g10 (y_xor, x1, x2);

endmodule
