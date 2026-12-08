`timescale 1ns/1ps
// DE2 integration test: physical button polarity, ports, displays and all modes.
// Run from code/: iverilog -g2005 -s tb_top_de2 -o sim/tb_top_de2
//                 -f tb/de2_sources.f tb/tb_top_de2.v
//                vvp sim/tb_top_de2
module tb_top_de2;
    reg clk = 0;
    reg [3:0] keys [0:5];
    reg [17:0] sw [0:5];
    wire [17:0] red [0:5];
    wire [8:0] green [0:5];
    wire [55:0] digits [0:5];
    integer errors=0, checks=0;
    integer i,j,k,op,aa,bb,a,b,y,immtype;
    reg [31:0] instr[0:15];
    reg [31:0] imm;
    reg [9:0] leds_expected;
    integer control_expected;
    always #10 clk=~clk;
    genvar g;
    generate for(g=0;g<6;g=g+1) begin : units
        localparam L=(g<4)?g:((g==4)?5:17);
        top_de2 #(.LAB(L),.DB(2),.DIV(3)) dut (
            .CLOCK_50(clk),.KEY(keys[g]),.SW(sw[g]),
            .LEDR(red[g]),.LEDG(green[g]),
            .HEX0(digits[g][6:0]),.HEX1(digits[g][13:7]),
            .HEX2(digits[g][20:14]),.HEX3(digits[g][27:21]),
            .HEX4(digits[g][34:28]),.HEX5(digits[g][41:35]),
            .HEX6(digits[g][48:42]),.HEX7(digits[g][55:49])
        );
    end endgenerate

    function [6:0] glyph;
        input [3:0] n;
        begin
            case(n)
                0:glyph=7'h40;1:glyph=7'h79;2:glyph=7'h24;3:glyph=7'h30;
                4:glyph=7'h19;5:glyph=7'h12;6:glyph=7'h02;7:glyph=7'h78;
                8:glyph=7'h00;9:glyph=7'h10;10:glyph=7'h08;11:glyph=7'h03;
                12:glyph=7'h46;13:glyph=7'h21;14:glyph=7'h06;15:glyph=7'h0e;
                default:glyph=7'h7f;
            endcase
        end
    endfunction
    task check;
        input ok;
        input [511:0] description;
        begin
            checks=checks+1;
            if(ok!==1'b1) begin
                errors=errors+1;
                $display("ERROR check %0d: %0s",checks,description);
            end
        end
    endtask
    task display_value;
        input integer unitno;
        input [15:0] value;
        begin
            check(digits[unitno][27:0] === {glyph(value[15:12]),glyph(value[11:8]),glyph(value[7:4]),glyph(value[3:0])},"HEX3..0 glyphs and digit order");
        end
    endtask
    task press;
        input integer unitno,button;
        begin
            @(negedge clk);keys[unitno][button]=0;
            repeat(12) @(posedge clk);
            @(negedge clk);keys[unitno][button]=1;
            repeat(12) @(posedge clk);
            @(negedge clk);#1;
        end
    endtask
    task cpu_show;
        input [2:0] selector;
        input [4:0] address;
        input [31:0] expected;
        begin
            sw[5][7:5]=selector;sw[5][4:0]=address;sw[5][8]=0;#2;
            display_value(5,expected[15:0]);
            check(digits[5][41:35]===glyph({1'b0,selector}),"HEX5 display selector");
            sw[5][8]=1;#2;display_value(5,expected[31:16]);sw[5][8]=0;#2;
        end
    endtask
    initial begin
        for(i=0;i<6;i=i+1)begin keys[i]=4'hf;sw[i]=0;end
        instr[0]=32'h00500113;instr[1]=32'hff718393;instr[2]=32'h06002103;instr[3]=32'h0471aa23;
        instr[4]=32'h0221a023;instr[5]=32'h02728863;instr[6]=32'h00020463;instr[7]=32'hfe210ee3;
        instr[8]=32'h008001ef;instr[9]=32'hff9ff0ef;instr[10]=32'h00c00193;instr[11]=32'h00100113;
        instr[12]=32'h80000013;instr[13]=32'h7ff00013;instr[14]=32'h80000063;instr[15]=32'h800000ef;
        repeat(15) @(posedge clk);#1;
        for(i=0;i<6;i=i+1)begin
            check(green[i]===9'b0,"nine DE2 green LEDs driven off");
            check(red[i][17:10]===8'b0,"extra DE2 red LEDs driven off");
            check(digits[i][55:42]===14'h3fff,"HEX6/HEX7 driven blank");
        end
        // All 1,024 switch values; unused upper DE2 switches cannot affect demo.
        for(i=0;i<1024;i=i+1)begin
            sw[0]={8'ha5,i[9:0]};#1;display_value(0,i);
            check(red[0][9:0]===i[9:0],"LAB0 red switch monitor");
        end
        $display("PASS DE2 LAB0: 1024 switch combinations");
        press(1,0);display_value(1,0);
        sw[1]=18'h100|18'h2a;press(1,1);display_value(1,16'h2a2a);
        sw[1]=18'h15;press(1,1);display_value(1,16'h152a);
        check(red[1][7:0]===8'h15,"LAB1 floprc loads while flopenrc holds");
        sw[1]=18'h200|18'h33;press(1,1);display_value(1,16'h3300);
        check(red[1][7:0]===8'h00,"LAB1 synchronous clear with enable low");
        press(1,0);display_value(1,16'h3300);
        $display("PASS DE2 LAB1: active-low reset/STEP, load, hold, clear priority");
        for(i=0;i<16;i=i+1)for(immtype=0;immtype<4;immtype=immtype+1)begin
            case(immtype)
                0:imm={{20{instr[i][31]}},instr[i][31:20]};
                1:imm={{20{instr[i][31]}},instr[i][31:25],instr[i][11:7]};
                2:imm={{19{instr[i][31]}},instr[i][31],instr[i][7],instr[i][30:25],instr[i][11:8],1'b0};
                3:imm={{11{instr[i][31]}},instr[i][31],instr[i][19:12],instr[i][20],instr[i][30:21],1'b0};
            endcase
            sw[2]=(i<<2)|immtype;#1;display_value(2,imm[15:0]);
            check(red[2][9:0]==={imm[31],9'b0},"LAB2 immediate sign indicator");
        end
        $display("PASS DE2 LAB2: 64 selector/format combinations");
        for(aa=0;aa<8;aa=aa+1)for(bb=0;bb<8;bb=bb+1)for(op=0;op<6;op=op+1)begin
            if(op!=4)begin
                a=(aa>=4)?aa-8:aa;b=(bb>=4)?bb-8:bb;
                case(op)0:y=a+b;1:y=a-b;2:y=a&b;3:y=a|b;5:y=(a<b);endcase
                sw[3]=(op<<6)|(bb<<3)|aa;#1;display_value(3,y[15:0]);
                check(red[3][9:0]==={(y==0),6'b0,y[2:0]},"LAB3 zero and result LEDs");
            end
        end
        $display("PASS DE2 LAB3: 320 signed calculator cases");
        for(i=0;i<16;i=i+1)begin
            control_expected=0;leds_expected=0;
            case(i)
                0:leds_expected=10'b1_00_1_0_01_0_0_0;
                1:leds_expected=10'b0_01_1_1_00_0_0_0;
                2,3,4,5,6:leds_expected=10'b1_00_0_0_00_0_0_0;
                7:leds_expected=10'b0_10_0_0_00_1_0_0;
                8,9,10,11:leds_expected=10'b1_00_1_0_00_0_0_0;
                12:leds_expected=10'b1_11_0_0_10_0_1_0;
            endcase
            case(i)3,7:control_expected=1;4,9:control_expected=2;5,10:control_expected=3;6,11:control_expected=5;endcase
            sw[4]=i;#1;display_value(4,(i<<12)|control_expected);
            check(red[4][9:0]===leds_expected,"LAB5 decoder control LED mapping");
        end
        $display("PASS DE2 LAB5: 16 instruction selectors");
        press(5,0);cpu_show(0,0,0);cpu_show(5,0,0);
        for(k=1;k<=27;k=k+1)begin
            press(5,1);cpu_show(5,0,k);
            if(k==1)cpu_show(1,0,32'h00500113);
            if(k==4)check(red[5][2:0]===3'b000 && digits[5][34:28]===glyph(4'h8),"LAB17 Memory forwarding at press 4");
            if(k==7)check(digits[5][34:28]===glyph(4'h9),"LAB17 simultaneous M/W forwarding at press 7");
            if(k==10 || k==20 || k==25)check(red[5][2:0]===3'b110,"LAB17 branch/jump flush LEDs");
            if(k==17)begin
                check(red[5][2:0]===3'b101 && red[5][8]===1'b1,"LAB17 load-use stall, bubble and memory write");
                cpu_show(0,0,32'h40);
            end
            if(k<26)check(red[5][9]===1'b0,"done must remain low before final store");
            if(k>=26)check(red[5][9]===1'b1,"done rises after final store and remains asserted");
        end
        cpu_show(3,2,32'h19);cpu_show(3,9,32'h12);
        cpu_show(4,25,32'h19);cpu_show(4,24,32'h07);
        sw[5][7:5]=0;sw[5][8]=0;sw[5][9]=1;
        repeat(200)@(posedge clk);#1;
        check(digits[5][27:0]==={glyph(0),glyph(0),glyph(5),glyph(0)} ||
              digits[5][27:0]==={glyph(0),glyph(0),glyph(5),glyph(4)} ||
              digits[5][27:0]==={glyph(0),glyph(0),glyph(5),glyph(8)},"LAB17 automatic run stays in final loop");
        check(red[5][9]===1'b1,"LAB17 done persists in run mode");
        sw[5][9]=0;#1;press(5,0);cpu_show(0,0,0);
        check(red[5][9]===1'b0,"LAB17 active-low reset clears done");
        $display("PASS DE2 LAB17: STEP count, forwarding, stalls, flushes, both display halves, registers, memory, run, reset");
        if(errors==0)$display("PASS tb_top_de2: %0d checks",checks);
        else $display("FAIL tb_top_de2: %0d errors in %0d checks",errors,checks);
        $finish;
    end
    initial begin #2000000;$display("FAIL tb_top_de2 timeout");$finish;end
endmodule
