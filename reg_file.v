`timescale 1ns/1ps

module reg_file(
    input clk,reset,
    input  we,
    input [4:0] w_addr,
    input [4:0] r_addr1,r_addr2,
    input [31:0] rout,
    output [31:0] rs1,rs2
);

wire [31:0] int_we;

decoder5to32 DEC(
    .rd(w_addr),
    .dec_out(int_we),
    .reg_write_enable(we)
);

wire [31:0] reg_file [31:0];
genvar j;
generate for (j = 0; j<32; j = j+1) begin: reg_loop
    if(j == 0) begin
        assign reg_file[j] = 32'b0;
    end
    else begin
        reg32 #(.INIT(32'h0)) reg_int(.clk(clk),.reset(reset),.we(int_we[j]),.d(rout),.q(reg_file[j]));
    end
end
endgenerate
assign #1 rs1 = reg_file[r_addr1];
assign #1 rs2 = reg_file[r_addr2];

endmodule