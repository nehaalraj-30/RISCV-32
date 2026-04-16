`timescale 1ns/1ps

module rv32ialu(
    input  signed [31:0] A,
    input  signed [31:0] B,
    input  [2:0] alu_ctrl,
    output reg signed [31:0] Y
);

wire pos_ovf,neg_ovf;

wire [31:0] Y_addsub,Y_comp,Y_logic,Y_shift;

aluaddsub ALU_addsub(
        .A(A),
        .B(B),
        .alu_ctrl(alu_ctrl), 
        .Y(Y_addsub),
        .positive_overflow(pos_ovf),
        .negative_overflow(neg_ovf)
);

alulogic ALU_logic(
    .A(A),
    .B(B),
    .alu_ctrl(alu_ctrl),
    .Y(Y_logic)
);

alucomp ALU_comp(
    .A(A),
    .B(B),
    .alu_ctrl(alu_ctrl),
    .Y(Y_comp)
);

 alushift ALU_shift(
    .A(A),
    .B(B),
    .alu_ctrl(alu_ctrl),
    .Y(Y_shift)
);  

always@(*) begin
    case(alu_ctrl)
    3'b000: Y = Y_addsub; // sub
    3'b001: Y = Y_addsub; // add
    3'b010: Y = Y_logic; // and 
    3'b011: Y = Y_logic; // or
    3'b100: Y = Y_shift; // left shift
    3'b101: Y = Y_shift; // right shift
    3'b110: Y = Y_comp; //Set less than
    3'b111: Y = 32'b0;
    endcase
end
endmodule 