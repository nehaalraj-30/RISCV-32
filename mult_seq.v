module mult_seq (
    input        clk, reset,
    input  [6:0] opcode,
    input  [2:0] funct3,
    input  [6:0] funct7,
    input        zero, busy,
    input  [2:0] mBr,
    input  [6:0] nxt_addr,
    output reg [6:0] uPC
);
    localparam N  = 3'b000;
    localparam S  = 3'b001;
    localparam D  = 3'b010;
    localparam J  = 3'b011;
    localparam EZ = 3'b100;
    localparam NZ = 3'b101;
 
    localparam F0   = 7'd0;
    localparam ADD  = 7'd10;
    localparam ADDI = 7'd20;
    localparam SUB  = 7'd30;
    localparam XORI = 7'd40;
    localparam LW   = 7'd50;
    localparam SW   = 7'd60;
    localparam BNE  = 7'd70;
 
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            uPC <= 7'b0;
        end else begin
            case (mBr)
                N  : uPC <= uPC + 1;
                S  : uPC <= busy ? uPC : uPC + 1;
                D  : begin
                    case (opcode)
                        7'b0110011: begin   // R-type
                            if      (funct3 == 3'b000 && funct7 == 7'b0000000) uPC <= ADD;
                            else if (funct3 == 3'b000 && funct7 == 7'b0100000) uPC <= SUB;
                            else uPC <= F0;
                        end
                        7'b0010011: begin   // I-type arithmetic
                            if      (funct3 == 3'b000) uPC <= ADDI;
                            else if (funct3 == 3'b100) uPC <= XORI;
                            else uPC <= F0;
                        end
                        7'b0000011: uPC <= LW;
                        7'b0100011: uPC <= SW;
                        7'b1100011: uPC <= BNE;
                        default:    uPC <= F0;
                    endcase
                end
                J  : uPC <= nxt_addr;
                EZ : uPC <= zero  ? nxt_addr : uPC + 1;
                NZ : uPC <= zero  ? uPC + 1  : nxt_addr;
                default: uPC <= uPC + 1;
            endcase
        end
    end
endmodule