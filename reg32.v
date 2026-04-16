module reg32 #(parameter INIT = 32'h0)(
    input clk, reset, we,
    input [31:0] d,
    output reg [31:0] q
);
initial q = INIT;

always @(posedge clk) begin
    if (reset)    q <= #1 INIT;
    else if (we)  q <= #1 d;
end
endmodule