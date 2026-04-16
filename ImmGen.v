`timescale 1ns/1ps

module Immgen(
    input [31:0] instruction,
    input [1:0] immSel,
    output [31:0] immOut
);

// 00 = imm_i
// 01 = imm_j
// 10 = imm_b
// 11 = imm_s

wire [31:0]imm_i;
wire [31:0]imm_b;
wire [31:0]imm_s;
wire [31:0]imm_j;
wire [31:0]int_imm1;
wire [31:0]int_imm2;

assign imm_i = {{20{instruction[31]}},instruction[31:20]};
assign imm_s = {{20{instruction[31]}},instruction[31:25],instruction[11:7]};
assign imm_b = {{19{instruction[31]}},instruction[31],instruction[7],instruction[30:25],instruction[11:8],1'b0};
assign imm_j = {{11{instruction[31]}}, instruction[31], instruction[19:12],instruction[20], instruction[30:21], 1'b0};

genvar j;
generate 
    for (j = 0; j<32;j++) begin: mux_loop
    mux2to1 m1(.A(imm_i[j]),.B(imm_j[j]),.sel(immSel[0]),.Y(int_imm1[j]));
end
endgenerate

genvar z;
generate 
    for (z = 0; z<32;z++) begin: mux_loop_2
    mux2to1 m1(.A(imm_b[z]),.B(imm_s[z]),.sel(immSel[0]),.Y(int_imm2[z]));
end
endgenerate

genvar k;
generate 
    for (k = 0; k < 32; k++) begin: mux_loop3
        mux2to1 m3(.A(int_imm1[k]), .B(int_imm2[k]), .sel(immSel[1]), .Y(immOut[k]));
    end
endgenerate

endmodule 