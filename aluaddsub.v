`timescale 1ns/1ps

module aluaddsub(
    input [31:0] A, B,
    input [2:0] alu_ctrl,
    output signed [31:0] Y,
    output negative_overflow, positive_overflow, carry_out
);

    wire [31:0] bop;
    assign bop = (alu_ctrl == 3'b000) ? ~B : B;
    
    // Subtraction requires an extra +1 (the 'carry in' to the LSB)
    wire sub_en;
    assign sub_en = (alu_ctrl == 3'b000);

    wire [31:0] sum_lower;
    assign sum_lower = A[30:0] + bop[30:0] + sub_en;
    wire carry1_wire;
    assign carry1_wire = sum_lower[31];

    // Calculate result and carry out of the sign bit (carry2)
    wire [1:0] sum_msb;
    assign sum_msb = A[31] + bop[31] + carry1_wire;
    
    // Concatenate bits for the final output 'out'
    wire [31:0] out_wire;
    assign out_wire = {sum_msb[0], sum_lower[30:0]};
    wire carry2_wire;
    assign carry2_wire = sum_msb[1];


    wire pos_ovf_wire, neg_ovf_wire;
    assign pos_ovf_wire = (carry1_wire == 1'b1 && carry2_wire == 1'b0);
    assign neg_ovf_wire = (carry1_wire == 1'b0 && carry2_wire == 1'b1);


    assign #3 Y = out_wire;
    assign #3 positive_overflow = pos_ovf_wire;
    assign #3 negative_overflow = neg_ovf_wire;
    assign #3 carry_out = carry2_wire;

endmodule