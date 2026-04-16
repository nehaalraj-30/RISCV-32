module mult_cpu(
    input clk,reset
);

wire [6:0] opcode;
wire [2:0] funct3;
wire [6:0] funct7;
wire zero,busy;

wire IRLd;
wire [2:0] RegSel;
wire RegWr;
wire RegEn;
wire ALd;
wire BLd;
wire [2:0] ALUOp;
wire ALUEn;
wire MALd;
wire MemWr;
wire MemEn;
wire [2:0] ImmSel;
wire ImmEn;

wire [2:0] mBr;
wire [6:0] nxt_addr;
wire [6:0] uPC;

mult_seq SEQ (
    .clk(clk),
    .reset(reset),
    .opcode(opcode),
    .funct3(funct3),
    .funct7(funct7),
    .zero(zero),
    .busy(busy),
    .mBr(mBr),
    .nxt_addr(nxt_addr),
    .uPC(uPC)
);

mult_ctrl CTRL (
    .uPC(uPC),
    .IRLd(IRLd),
    .RegSel(RegSel),
    .RegWr(RegWr),
    .RegEn(RegEn),
    .ALd(ALd),
    .BLd(BLd),
    .ALUOp(ALUOp),
    .ALUEn(ALUEn),
    .MALd(MALd),
    .MemWr(MemWr),
    .MemEn(MemEn),
    .ImmSel(ImmSel),
    .ImmEn(ImmEn),
    .mBr(mBr),
    .nxt_addr(nxt_addr)
);

mult_datapath DP (
    .clk(clk),
    .rst(reset),
    .IRLd(IRLd),
    .RegSel(RegSel),
    .RegWr(RegWr),
    .RegEn(RegEn),
    .ALd(ALd),
    .BLd(BLd),
    .ALUOp(ALUOp),
    .ALUEn(ALUEn),
    .MALd(MALd),
    .MemWr(MemWr),
    .MemEn(MemEn),
    .ImmSel(ImmSel),
    .ImmEn(ImmEn),
    .opcode(opcode),
    .funct3(funct3),
    .funct7(funct7),
    .zero(zero),
    .busy(busy)
);

endmodule 