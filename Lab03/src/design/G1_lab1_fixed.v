// G1: corrected copies of the Lab 1 modules. The original buggy file is retained separately.
module full_adder_STRU(input A,B,Cin,output Sum,Carry);
    wire x,y,z;
    xor g1 (x, A, B);
    xor g2 (Sum, x, Cin);
    and g3 (y, x, Cin);
    and g4 (z, A, B);
    or g5 (Carry, y, z);
endmodule
module full_adder_BH1(input wire A,B,Cin,output reg S,Cout);
    always @(*) begin
    case ({A,B,Cin})
        3'b000:begin S=0;
        Cout=0;
    end
    3'b001:begin S=1;
    Cout=0;
end
3'b010:begin S=1;
Cout=0;
end
3'b011:begin S=0;
Cout=1;
end
3'b100:begin S=1;
Cout=0;
end
3'b101:begin S=0;
Cout=1;
end
3'b110:begin S=0;
Cout=1;
end
3'b111:begin S=1;
Cout=1;
end
default:begin S=0;
Cout=0;
end
endcase
end
endmodule
module mux41beh_v1(input [3:0] in,input [1:0] s,output reg y);
    always @(*) begin
    case(s)
        2'b00:y=in[0];
        2'b01:y=in[1];
        2'b10:y=in[2];
        default:y=in[3];
    endcase
end
endmodule
module allgate_BH(input a,b,output reg yand,yor,ynot,ynand,ynor,yxor,yxnor);
    always @(*) begin
    yand=a&b;
    yor=a|b;
    ynot=~a;
    ynand=~(a&b);
    ynor=~(a|b);
    yxor=a^b;
    yxnor=~(a^b);
end
endmodule
module lab1_ex1(input [17:0] SW,output [7:0] LEDG,output [17:0] LEDR);
    assign LEDR=SW;
    assign LEDG[7]=1'b0;
    allgate_BH DUT(.a(SW[1]),.b(SW[2]),.yand(LEDG[6]),.yor(LEDG[5]),.ynot(LEDG[4]),.ynand(LEDG[3]),.ynor(LEDG[2]),.yxor(LEDG[1]),.yxnor(LEDG[0]));
endmodule
