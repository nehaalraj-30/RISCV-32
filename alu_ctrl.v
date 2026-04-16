`timescale 1ns/1ps

module alu_ctrl(
    input [6:0] func7,
    input [2:0] func3,
    output [2:0] alu_ctrl
);

assign #1 alu_ctrl[2] = ((~func3[1])&func3[0]) | ((~func3[2])&func3[1]);
assign #1 alu_ctrl[1] = func3[1];
assign #1 alu_ctrl[0] = (func3[2]&(~func3[0])) | ((~func7[5])&(~func3[1])&(~func3[0]));

endmodule 