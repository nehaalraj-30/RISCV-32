`timescale 1ns/1ps

module BankedMEM(
    input clk,
    input writeEn,
    input [31:0] address,
    input [31:0] writeData,
    output [31:0] readData
);

reg [7:0] b0 [0:1023];
reg [7:0] b1 [0:1023];
reg [7:0] b2 [0:1023];
reg [7:0] b3 [0:1023];

wire [9:0] address_bank = address[11:2];

always @(posedge clk) begin
    if(writeEn) begin
        b3[address_bank] <= writeData[31:24];
        b2[address_bank] <= writeData[23:16];
        b1[address_bank] <= writeData[15:8];
        b0[address_bank] <= writeData[7:0];
    end
end

assign readData = {b3[address_bank],b2[address_bank],b1[address_bank],b0[address_bank]};
endmodule