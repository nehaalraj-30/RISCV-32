`timescale 1ns/1ps

module mux2to1(
    input A,
    input B,
    input sel,
    output reg Y
);

assign #1 Y = sel? B:A;

endmodule