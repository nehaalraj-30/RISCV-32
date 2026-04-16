`timescale 1ns/1ps

module alushift(
    input [31:0] A, B,
    input [2:0] alu_ctrl,
    output [31:0] Y
);

    wire [4:0] shift_amt;
    wire [31:0] Y_int;

    assign shift_amt = B[4:0];

    assign Y_int = (alu_ctrl == 3'b100) ? (A << shift_amt) :
                   (alu_ctrl == 3'b101) ? (A >> shift_amt) : 32'b0;

    assign #2 Y = Y_int;

endmodule