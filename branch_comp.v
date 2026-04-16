`timescale 1ns/1ps

module branch_comp(
    input [31:0] rs1,rs2,
    output bne,beq
);

wire [31:0] zero_check;
wire zero;
rv32ialu ALU(
    .A(rs1),
    .B(rs2),
    .alu_ctrl(3'b000),
    .Y(zero_check)
);


assign bne = (zero_check) ? 1'b1 : 1'b0;
assign beq = (zero_check) ? 1'b0 : 1'b1;

endmodule 