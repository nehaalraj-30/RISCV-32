`timescale 1ns/1ps

module decoder5to32(
    input [4:0] rd,
    input reg_write_enable,
    output [31:0] dec_out
);

assign #1 dec_out = (reg_write_enable) ? (32'b1 << rd) : 32'd0; // shift 1 to send decoder value according to the rd

endmodule