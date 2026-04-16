`timescale 1ns/1ps

module alulogic(
    input [31:0] A, B,
    input [2:0] alu_ctrl,
    output [31:0] Y
);

    wire [31:0] Y_int;

    assign Y_int = (alu_ctrl == 3'b010) ? (A & B) :
                   (alu_ctrl == 3'b011) ? (A | B) : 32'b0;

    assign #1 Y = Y_int;

endmodule