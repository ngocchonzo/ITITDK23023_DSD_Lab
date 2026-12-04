// Six-instruction testbench for Exercise G2
`timescale 1ns/1ps

module tb_G2_six;

    reg  [3:0] din;
    reg  [1:0] op;
    reg        en;
    reg        clk;
    reg        clrn;

    wire [3:0] acc;
    wire       cout;
    wire       v;
    wire       zero;

    integer errors;

    // Device under test
    acc4_gl dut (
        .din  (din),
        .op   (op),
        .en   (en),
        .clk  (clk),
        .clrn (clrn),
        .acc  (acc),
        .cout (cout),
        .v    (v),
        .zero (zero)
    );

    // Clock period = 20 ns
    always #10 clk = ~clk;

    // Execute one accumulator instruction
    task instr;
        input [1:0] op_value;
        input [3:0] din_value;
        input       en_value;
        input [3:0] expected_acc;
        input [8*12-1:0] instruction_name;

        begin
            op  = op_value;
            din = din_value;
            en  = en_value;

            // Instruction is executed at the next rising edge.
            // Read the stable result at the following falling edge.
            @(negedge clk);

            $display(
                "%6t  %0s  op=%b din=%b en=%b | acc=%b (%0d)",
                $time,
                instruction_name,
                op,
                din,
                en,
                acc,
                acc
            );

            if (acc !== expected_acc) begin
                errors = errors + 1;
                $display(
                    "        FAIL: expected acc=%b, simulated acc=%b",
                    expected_acc,
                    acc
                );
            end
            else begin
                $display(
                    "        PASS: expected acc=%b, simulated acc=%b",
                    expected_acc,
                    acc
                );
            end
        end
    endtask

    initial begin
        $dumpfile("tb_G2_six.vcd");
        $dumpvars(0, tb_G2_six);
        $timeformat(-9, 0, " ns", 7);

        errors = 0;
        clk    = 0;
        clrn   = 0;
        en     = 0;
        op     = 2'b00;
        din    = 4'b0000;

        $display("Exercise G2 - Six-instruction program");
        $display("Student: Le Doan Minh Ngoc, ID: ITITDK23023");
        $display("Initial accumulator value: acc = 0000");

        // Release the asynchronous reset.
        #15 clrn = 1;

        // Move to a falling edge before applying instruction 1.
        @(negedge clk);

        // Step 1: 0000 OR 0101 = 0101
        instr(
            2'b01,
            4'b0101,
            1'b1,
            4'b0101,
            "OR 5"
        );

        // Step 2: 0101 + 0011 = 1000
        instr(
            2'b10,
            4'b0011,
            1'b1,
            4'b1000,
            "ADD 3"
        );

        // Step 3: 1000 - 0001 = 0111
        instr(
            2'b11,
            4'b0001,
            1'b1,
            4'b0111,
            "SUB 1"
        );

        // Step 4: 0111 AND 0110 = 0110
        instr(
            2'b00,
            4'b0110,
            1'b1,
            4'b0110,
            "AND 6"
        );

        // Step 5: en=0, so acc must hold 0110
        instr(
            2'b10,
            4'b1001,
            1'b0,
            4'b0110,
            "ADD 9 HOLD"
        );

        // Step 6: 0110 - 0110 = 0000
        instr(
            2'b11,
            4'b0110,
            1'b1,
            4'b0000,
            "SUB 6"
        );

        $display("----------------------------------------");
        $display("Total errors = %0d", errors);

        if (errors == 0)
            $display("G2 SIX-INSTRUCTION PROGRAM: PASS");
        else
            $display("G2 SIX-INSTRUCTION PROGRAM: FAIL");

        $finish;
    end

endmodule