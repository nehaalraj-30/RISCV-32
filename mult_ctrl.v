module mult_ctrl (
    input  [6:0] uPC,
    output reg        IRLd,
    output reg [2:0]  RegSel,
    output reg        RegWr, RegEn,
    output reg        ALd, BLd,
    output reg [2:0]  ALUOp,
    output reg        ALUEn,
    output reg        MALd,
    output reg        MemWr, MemEn,
    output reg [2:0]  ImmSel,
    output reg        ImmEn,
    output reg [2:0]  mBr,
    output reg [6:0]  nxt_addr
);
    // 19 control bits + 3 mBr + 7 nxt = 29 bits
    reg [28:0] micro_rom [0:127];
 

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
 
    always @(*) begin
        {IRLd, RegSel, RegWr, RegEn, ALd, BLd,
         ALUOp, ALUEn, MALd, MemWr, MemEn,
         ImmSel, ImmEn, mBr, nxt_addr} = micro_rom[uPC];
    end
 
    initial begin

        for (integer i = 0; i < 128; i = i + 1)
            micro_rom[i] = {1'b0, 3'b000, 1'b0, 1'b0, 1'b0, 1'b0,
                            3'b000, 1'b0, 1'b0, 1'b0, 1'b0,
                            3'b000, 1'b0, J, F0};
 
        // FETCH  (addr 0-2)
        micro_rom[0]  = {1'b0, 3'b000, 1'b0, 1'b1, 1'b1, 1'b0,
                         3'b110, 1'b0, 1'b1, 1'b0, 1'b0,
                         3'b000, 1'b0, N, 7'd1};
 

        micro_rom[1]  = {1'b1, 3'b000, 1'b0, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b0, 1'b0, 1'b0, 1'b1,
                         3'b000, 1'b0, S, 7'd2};
 
        // Step 2: PC <- A + 4, 
        micro_rom[2]  = {1'b0, 3'b000, 1'b1, 1'b0, 1'b0, 1'b0,
                         3'b101, 1'b1, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b0, D, 7'd0};
 
        // ADD  (addr 10-12)   rd <- rs1 + rs2
        // Step 10: A <- rs1
        micro_rom[10] = {1'b0, 3'b011, 1'b0, 1'b1, 1'b1, 1'b0,
                         3'b000, 1'b0, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b0, N, 7'd11};
 
        // Step 11: B <- rs2
        micro_rom[11] = {1'b0, 3'b100, 1'b0, 1'b1, 1'b0, 1'b1,
                         3'b000, 1'b0, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b0, N, 7'd12};
 
        // Step 12: rd <- A + B
        micro_rom[12] = {1'b0, 3'b010, 1'b1, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b1, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b0, J, F0};
 
        // ADDI  (addr 20-22)  rd <- rs1 + I-imm
        // Step 20: A <- rs1
        micro_rom[20] = {1'b0, 3'b011, 1'b0, 1'b1, 1'b1, 1'b0,
                         3'b000, 1'b0, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b0, N, 7'd21};
 
        // Step 21: B <- I-imm  (ImmSel=I=000)
        micro_rom[21] = {1'b0, 3'b000, 1'b0, 1'b0, 1'b0, 1'b1,
                         3'b000, 1'b0, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b1, N, 7'd22};
 
        // Step 22: rd <- A + B
        micro_rom[22] = {1'b0, 3'b010, 1'b1, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b1, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b0, J, F0};
 
        // SUB  (addr 30-32)   rd <- rs1 - rs2
        // Step 30: A <- rs1
        micro_rom[30] = {1'b0, 3'b011, 1'b0, 1'b1, 1'b1, 1'b0,
                         3'b000, 1'b0, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b0, N, 7'd31};
 
        // Step 31: B <- rs2
        micro_rom[31] = {1'b0, 3'b100, 1'b0, 1'b1, 1'b0, 1'b1,
                         3'b000, 1'b0, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b0, N, 7'd32};
 
        // Step 32: rd <- A - B
        micro_rom[32] = {1'b0, 3'b010, 1'b1, 1'b0, 1'b0, 1'b0,
                         3'b001, 1'b1, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b0, J, F0};
 
        // XORI  (addr 40-42)  rd <- rs1 ^ I-imm
        // Step 40: A <- rs1
        micro_rom[40] = {1'b0, 3'b011, 1'b0, 1'b1, 1'b1, 1'b0,
                         3'b000, 1'b0, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b0, N, 7'd41};
 
        // Step 41: B <- I-imm  (ImmSel=I=000)
        micro_rom[41] = {1'b0, 3'b000, 1'b0, 1'b0, 1'b0, 1'b1,
                         3'b000, 1'b0, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b1, N, 7'd42};
 
        // Step 42: rd <- A ^ B
        micro_rom[42] = {1'b0, 3'b010, 1'b1, 1'b0, 1'b0, 1'b0,
                         3'b100, 1'b1, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b0, J, F0};
 
        // LW  (addr 50-53)   rd <- Mem[rs1 + I-imm]
        // Step 50: A <- rs1
        micro_rom[50] = {1'b0, 3'b011, 1'b0, 1'b1, 1'b1, 1'b0,
                         3'b000, 1'b0, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b0, N, 7'd51};
 
        // Step 51: B <- I-imm  (ImmSel=I=000)
        micro_rom[51] = {1'b0, 3'b000, 1'b0, 1'b0, 1'b0, 1'b1,
                         3'b000, 1'b0, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b1, N, 7'd52};
 
        // Step 52: MAR <- A + B  (effective address)
        micro_rom[52] = {1'b0, 3'b000, 1'b0, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b1, 1'b1, 1'b0, 1'b0,
                         3'b000, 1'b0, N, 7'd53};
 
        // Step 53: rd <- Mem[MAR]
        micro_rom[53] = {1'b0, 3'b010, 1'b1, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b0, 1'b0, 1'b0, 1'b1,
                         3'b000, 1'b0, J, F0};
 
        // SW  (addr 60-63)   Mem[rs1 + S-imm] <- rs2
        // Step 60: A <- rs1
        micro_rom[60] = {1'b0, 3'b011, 1'b0, 1'b1, 1'b1, 1'b0,
                         3'b000, 1'b0, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b0, N, 7'd61};
 
        // Step 61: B <- S-imm  (ImmSel=S=001)
        micro_rom[61] = {1'b0, 3'b000, 1'b0, 1'b0, 1'b0, 1'b1,
                         3'b000, 1'b0, 1'b0, 1'b0, 1'b0,
                         3'b001, 1'b1, N, 7'd62};
 
        // Step 62: MAR <- A + B  (effective address)
        micro_rom[62] = {1'b0, 3'b000, 1'b0, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b1, 1'b1, 1'b0, 1'b0,
                         3'b000, 1'b0, N, 7'd63};

        micro_rom[63] = {1'b0, 3'b100, 1'b0, 1'b1, 1'b0, 1'b0,
                         3'b000, 1'b0, 1'b0, 1'b1, 1'b0,
                         3'b000, 1'b0, J, F0};
 
        // BNE  (addr 70-77)  if rs1 != rs2: PC <- PC + B-imm
        // Step 70: A <- rs1
        micro_rom[70] = {1'b0, 3'b011, 1'b0, 1'b1, 1'b1, 1'b0,
                         3'b000, 1'b0, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b0, N, 7'd71};
 
        // Step 71: B <- rs2
        micro_rom[71] = {1'b0, 3'b100, 1'b0, 1'b1, 1'b0, 1'b1,
                         3'b000, 1'b0, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b0, N, 7'd72};
 
        // Step 72: B <- A - B  (= rs1 - rs2)
        micro_rom[72] = {1'b0, 3'b000, 1'b0, 1'b0, 1'b0, 1'b1,
                         3'b001, 1'b1, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b0, N, 7'd73};
 
        // Step 73: conditional branch
        micro_rom[73] = {1'b0, 3'b000, 1'b0, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b0, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b0, NZ, 7'd75};
 
        // Step 74: branch NOT taken -> restart fetch
        micro_rom[74] = {1'b0, 3'b000, 1'b0, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b0, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b0, J, F0};
 
        // Step 75: branch taken – A <- PC
        micro_rom[75] = {1'b0, 3'b000, 1'b0, 1'b1, 1'b1, 1'b0,
                         3'b000, 1'b0, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b0, N, 7'd76};
 
        // Step 76: B <- B-type immediate  (ImmSel=B=010)
        micro_rom[76] = {1'b0, 3'b000, 1'b0, 1'b0, 1'b0, 1'b1,
                         3'b000, 1'b0, 1'b0, 1'b0, 1'b0,
                         3'b010, 1'b1, N, 7'd77};
 
        // Step 77: PC <- A + B  (= old-PC + branch-offset)
        micro_rom[77] = {1'b0, 3'b000, 1'b1, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b1, 1'b0, 1'b0, 1'b0,
                         3'b000, 1'b0, J, F0};
    end
endmodule