// ============================================================================
// timer_system.v  -  Board-independent system: program sequencer -> APB master -> apb_timer
// T5 APB timer/PWM/INTC  |  Step 6 : system
// ============================================================================
module timer_system #(
    parameter [31:0] TICK_PSC = 32'd49999,
    parameter [31:0] PWM_PSC  = 32'd49
) (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [7:0]  sw,               // duty of channel 1 (x 16)
    input  wire        sw_clear,         // clears interrupt source 5
    input  wire [2:0]  ext,              // buttons -> interrupt sources 5..7
    output wire [3:0]  pwm,
    output wire [1:0]  tout,
    output wire        irq,
    output wire [9:0]  duty0,
    output wire        bus_err
);
    wire        cmd_valid, cmd_ready, cmd_write, rsp_valid, rsp_err;
    wire [11:0] cmd_addr;  wire [31:0] cmd_wdata, rsp_rdata;  wire [3:0] cmd_strb;
    wire        PSEL, PENABLE, PWRITE, PREADY, PSLVERR;  wire [11:0] PADDR;
    wire [31:0] PWDATA, PRDATA;  wire [3:0] PSTRB;  wire [2:0] PPROT;
    wire [7:0]  pc;  wire [91:0] instr;  wire [255:0] slots;
    timer_demo_rom #(.TICK_PSC(TICK_PSC), .PWM_PSC(PWM_PSC)) u_rom (.pc(pc), .instr(instr));
    apb_prog_seq u_seq (.clk(clk), .rst_n(rst_n), .pc(pc), .instr(instr), .ext_in({20'd0, sw, 4'd0} | {26'd0, sw_clear, 5'd0}),
        .cmd_valid(cmd_valid), .cmd_write(cmd_write), .cmd_addr(cmd_addr), .cmd_wdata(cmd_wdata), .cmd_strb(cmd_strb),
        .rsp_valid(rsp_valid), .rsp_rdata(rsp_rdata), .rsp_err(rsp_err), .slots(slots), .bus_err(bus_err));
    apb_master u_mst (.clk(clk), .rst_n(rst_n), .cmd_valid(cmd_valid), .cmd_ready(cmd_ready), .cmd_write(cmd_write),
        .cmd_addr(cmd_addr), .cmd_wdata(cmd_wdata), .cmd_strb(cmd_strb), .rsp_valid(rsp_valid), .rsp_rdata(rsp_rdata), .rsp_err(rsp_err),
        .PSEL(PSEL), .PENABLE(PENABLE), .PWRITE(PWRITE), .PADDR(PADDR), .PWDATA(PWDATA), .PSTRB(PSTRB), .PPROT(PPROT),
        .PRDATA(PRDATA), .PREADY(PREADY), .PSLVERR(PSLVERR));
    apb_timer u_tim (.PCLK(clk), .PRESETn(rst_n), .PSEL(PSEL), .PENABLE(PENABLE), .PWRITE(PWRITE), .PADDR(PADDR), .PWDATA(PWDATA),
        .PSTRB(PSTRB), .PPROT(PPROT), .PRDATA(PRDATA), .PREADY(PREADY), .PSLVERR(PSLVERR), .ext(ext), .pwm(pwm), .tout(tout), .irq(irq));
    assign duty0 = slots[32 +: 10];
    wire unused = &{1'b0, cmd_ready, slots[255:42], slots[31:0]};
endmodule
