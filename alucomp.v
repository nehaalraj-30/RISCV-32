`timescale 1ns/1ps

module alucomp(
    input [31:0] A, B,
    input [2:0] alu_ctrl,
    output [31:0] Y 
);

    wire [31:0] Y_int;
    wire pos_ovf, neg_ovf; 
    wire carry_out;

 
    aluaddsub ALU(
        .A(A),
        .B(B),
        .alu_ctrl(3'b000), // Forces subtraction for comparison
        .Y(Y_int),
        .positive_overflow(pos_ovf),
        .negative_overflow(neg_ovf),
        .carry_out(carry_out)
    );


    wire slt_result;
    assign slt_result = Y_int[31] ^ (pos_ovf | neg_ovf);

    wire [31:0] out_wire;
    assign out_wire = (alu_ctrl == 3'b110) ? {31'b0, slt_result} : 32'b0;


    assign #1 Y = out_wire;

endmodule