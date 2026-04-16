`timescale 1ns/1ps

module PCInc(
    input clk,
    input [31:0] oldPC,
    output reg [31:0] newPC
);


rv32ialu ALU(
    .A(oldPC),
    .B(32'd4),
    .alu_ctrl(3'b001),
    .Y(newPC)
);

endmodule 