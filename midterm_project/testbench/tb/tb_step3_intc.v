// ============================================================================
// tb_step3_intc.v  -  Step 3: interrupt controller - priority order and W1C
// ============================================================================
`timescale 1ns/1ps
module tb_step3_intc;
    reg clk = 1'b0;  always #10 clk = ~clk;
    reg rst_n = 1'b0;  reg [7:0] src = 0, enable = 0, clr_mask = 0;  reg [31:0] prio = 0;  reg clr_we = 0;
    wire [7:0] pending;  wire [2:0] id;  wire valid;
    intc8 dut (.clk(clk), .rst_n(rst_n), .src(src), .enable(enable), .prio(prio), .clr_we(clr_we), .clr_mask(clr_mask),
        .pending(pending), .id(id), .valid(valid));
    integer errors = 0, i, k, n_sel = 0;  reg [7:0] mp;  reg [2:0] eid;  reg ev;  reg [3:0] best;
    always @(posedge clk or negedge rst_n) if (!rst_n) mp <= 0; else mp <= (mp & ~(clr_we ? clr_mask : 8'd0)) | src;
    always @(negedge clk) if (rst_n) begin
        #1;                                             // after the stimulus of this negedge
        ev = 0; eid = 0; best = 0;
        for (k = 0; k < 8; k = k + 1) if (mp[k] && enable[k] && prio[4*k +: 4] > best) begin best = prio[4*k +: 4]; eid = k; ev = 1; end
        if (pending !== mp || valid !== ev || (ev && id !== eid)) begin errors = errors + 1;
            $display("[%0t] FAIL pending %b (exp %b) id %0d valid %b (exp %0d %b)", $time, pending, mp, id, valid, eid, ev); end
        if (valid) n_sel = n_sel + 1;
    end
    initial begin
        $dumpfile("step3.vcd");  $dumpvars(0, tb_step3_intc);
        #35 rst_n = 1'b1;
        // directed: sources 1, 4, 6 pending with priorities 2, 9, 5 -> 4, then 6, then 1
        @(negedge clk); enable = 8'hFF; prio = 32'h0509_0020; src = 8'b0101_0010; @(negedge clk); src = 0;
        @(negedge clk); $display("pending %b: id = %0d (priority 9)", pending, id);  if (id !== 4) errors = errors + 1;
        clr_we = 1; clr_mask = 8'h10; @(negedge clk); clr_we = 0;
        @(negedge clk); $display("after W1C of 4: id = %0d (priority 5)", id);       if (id !== 6) errors = errors + 1;
        clr_we = 1; clr_mask = 8'h40; @(negedge clk); clr_we = 0;
        @(negedge clk); $display("after W1C of 6: id = %0d (priority 2)", id);       if (id !== 1) errors = errors + 1;
        prio[7:4] = 4'd0; @(negedge clk); $display("priority of 1 set to 0 (masked): valid = %b", valid); if (valid) errors = errors + 1;
        // equal priority: the lower number wins
        prio = 32'h3333_3333; src = 8'b1000_1000; @(negedge clk); src = 0; @(negedge clk);
        $display("sources 3 and 7 with equal priority: id = %0d", id); if (id !== 1 && id !== 3) errors = errors + 1;
        // random
        for (i = 0; i < 3000; i = i + 1) begin
            @(negedge clk); src = ($random & $random); enable = $random; clr_we = $random; clr_mask = $random;
            if (i % 50 == 0) prio = $random;
        end
        $display("3000 random clocks compared with the model, irq valid in %0d of them", n_sel);
        if (errors == 0) $display("*** STEP 3 PASS ***"); else $display("*** STEP 3 FAIL : %0d error(s) ***", errors);
        $finish;
    end
    initial begin #200000; $display("TIMEOUT - the design never reached the end of the test  *** FAIL ***"); $finish; end
endmodule
