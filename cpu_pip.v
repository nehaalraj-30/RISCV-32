module cpu_pip(
    input clk, reset
);

// IF
reg [31:0] PC;
wire [31:0] nextPC;
wire [31:0] PC_4;
wire [31:0] instruction;

BankedMEM IMEM(
    .writeEn(1'b0),
    .clk(clk),
    .address(PC),
    .writeData(32'b0),
    .readData(instruction)
);

PCInc pcinc(
    .clk(clk),
    .oldPC(PC),
    .newPC(PC_4)
);

// PC Register
always @(posedge clk) begin
    if(reset) begin 
        PC <= 0;
    end else begin
        PC <= nextPC;
    end
end

//  IF/ID Pipeline Register

reg [31:0] if_id_PC;
reg [31:0] if_id_instruction;
reg [31:0] if_id_PC_4; // Carried down for jal operations

//  MEM/WB Pipeline Register

reg [31:0] mem_wb_MemData, mem_wb_ALUout, mem_wb_PC_4;
reg [4:0]  mem_wb_rd;
reg mem_wb_RegWrite, mem_wb_MemRead, mem_wb_jal_sel;

always @(posedge clk) begin
    if (reset) begin
        if_id_PC          <= 32'b0;
        if_id_instruction <= 32'b0;
        if_id_PC_4        <= 32'b0;
    end else begin
        if_id_PC          <= PC;
        if_id_instruction <= instruction;
        if_id_PC_4        <= PC_4;
    end
end


// ID

wire RegWrite, MemRead, MemWrite, ALUSrc, bne, beq, PCSrc, jal_sel;
wire [2:0] ALUOp;
wire [1:0] ImmSel;
wire [31:0] immOut;
wire [31:0] read_data1, read_data2;

ControlUnit ctrlunit(
    .instruction(if_id_instruction),
    .bne(bne),
    .beq(beq),
    .RegWrite(RegWrite),
    .MemRead(MemRead),
    .MemWrite(MemWrite),
    .ALUOp(ALUOp),
    .ALUSrc(ALUSrc),
    .ImmSel(ImmSel),
    .PCSrc(PCSrc),
    .jal_sel(jal_sel)
);

Immgen immgen(
    .instruction(if_id_instruction),
    .immSel(ImmSel),
    .immOut(immOut)
);

// Note: Write operations use MEM/WB pipeline registers!
wire [31:0] writeBack; 
reg_file regfie(
    .clk(clk),
    .reset(reset),
    .we(mem_wb_RegWrite),               // Sourced from WB stage
    .w_addr(mem_wb_rd),                 // Sourced from WB stage
    .r_addr1(if_id_instruction[19:15]),
    .r_addr2(if_id_instruction[24:20]),
    .rout(writeBack),                   // Sourced from WB stage
    .rs1(read_data1),
    .rs2(read_data2)
);

branch_comp bc(
    .rs1(read_data1),
    .rs2(read_data2),
    .bne(bne),
    .beq(beq)
);


//  ID/EX Pipeline Register

reg [31:0] id_ex_PC, id_ex_PC_4, id_ex_rs1_val, id_ex_rs2_val, id_ex_imm;
reg [4:0]  id_ex_rd;
reg [2:0]  id_ex_ALUOp;
reg id_ex_ALUSrc, id_ex_MemRead, id_ex_MemWrite, id_ex_RegWrite, id_ex_jal_sel, id_ex_PCSrc;

always @(posedge clk) begin
    if (reset) begin
        id_ex_PC       <= 0; id_ex_PC_4     <= 0;
        id_ex_rs1_val  <= 0; id_ex_rs2_val  <= 0;
        id_ex_imm      <= 0; id_ex_rd       <= 0;
        id_ex_ALUOp    <= 0; id_ex_ALUSrc   <= 0;
        id_ex_MemRead  <= 0; id_ex_MemWrite <= 0;
        id_ex_RegWrite <= 0; id_ex_jal_sel  <= 0;
        id_ex_PCSrc    <= 0;
    end else begin
        id_ex_PC       <= if_id_PC;
        id_ex_PC_4     <= if_id_PC_4;
        id_ex_rs1_val  <= read_data1;
        id_ex_rs2_val  <= read_data2;
        id_ex_imm      <= immOut;
        id_ex_rd       <= if_id_instruction[11:7];
        
        // Control Signals
        id_ex_ALUOp    <= ALUOp;
        id_ex_ALUSrc   <= ALUSrc;
        id_ex_MemRead  <= MemRead;
        id_ex_MemWrite <= MemWrite;
        id_ex_RegWrite <= RegWrite;
        id_ex_jal_sel  <= jal_sel;
        id_ex_PCSrc    <= PCSrc;
    end
end


// EX

wire [31:0] ALUin, ALUin_1, ALUout;

genvar j;
generate for(j = 0; j < 32; j++) begin : ALU_inLoop1
    mux2to1 MUX_IMM(
        .A(id_ex_rs2_val[j]),
        .B(id_ex_imm[j]),
        .sel(id_ex_ALUSrc),
        .Y(ALUin[j])
    );
end
endgenerate

genvar t;
generate for(t = 0; t < 32; t++) begin : ALU_inLoop
    mux2to1 MUX_PC(
        .A(id_ex_rs1_val[t]),
        .B(id_ex_PC[t]),
        .sel(id_ex_PCSrc),
        .Y(ALUin_1[t])
    );
end
endgenerate

rv32ialu ALU(
    .A(ALUin_1),
    .B(ALUin),
    .alu_ctrl(id_ex_ALUOp),
    .Y(ALUout)
);

genvar l;
generate for (l = 0; l < 32; l++) begin: mux_loop
    mux2to1 m1(
        .A(PC_4[l]),         // Fetch next sequential instruction by default
        .B(ALUout[l]),       // Branch target
        .sel(id_ex_PCSrc),
        .Y(nextPC[l])
    );
end
endgenerate


// EX/MEM Pipeline Register

reg [31:0] ex_mem_ALUout, ex_mem_rs2_val, ex_mem_PC_4;
reg [4:0]  ex_mem_rd;
reg ex_mem_MemRead, ex_mem_MemWrite, ex_mem_RegWrite, ex_mem_jal_sel;

always @(posedge clk) begin
    if (reset) begin
        ex_mem_ALUout   <= 0; ex_mem_rs2_val  <= 0;
        ex_mem_PC_4     <= 0; ex_mem_rd       <= 0;
        ex_mem_MemRead  <= 0; ex_mem_MemWrite <= 0;
        ex_mem_RegWrite <= 0; ex_mem_jal_sel  <= 0;
    end else begin
        ex_mem_ALUout   <= ALUout;
        ex_mem_rs2_val  <= id_ex_rs2_val;  // Pass store data forward
        ex_mem_PC_4     <= id_ex_PC_4;
        ex_mem_rd       <= id_ex_rd;
        
        // Control Signals
        ex_mem_MemRead  <= id_ex_MemRead;
        ex_mem_MemWrite <= id_ex_MemWrite;
        ex_mem_RegWrite <= id_ex_RegWrite;
        ex_mem_jal_sel  <= id_ex_jal_sel;
    end
end


// MEM

wire [31:0] readDataMem;

BankedMEM DMEM(
    .writeEn(ex_mem_MemWrite),
    .clk(clk),
    .address(ex_mem_ALUout),
    .writeData(ex_mem_rs2_val),
    .readData(readDataMem)
);




always @(posedge clk) begin
    if (reset) begin
        mem_wb_MemData  <= 0; mem_wb_ALUout  <= 0;
        mem_wb_PC_4     <= 0; mem_wb_rd      <= 0;
        mem_wb_RegWrite <= 0; mem_wb_MemRead <= 0;
        mem_wb_jal_sel  <= 0;
    end else begin
        mem_wb_MemData  <= readDataMem;
        mem_wb_ALUout   <= ex_mem_ALUout;
        mem_wb_PC_4     <= ex_mem_PC_4;
        mem_wb_rd       <= ex_mem_rd;
        
        // Control Signals (MemRead acts as MemToReg here)
        mem_wb_RegWrite <= ex_mem_RegWrite;
        mem_wb_MemRead  <= ex_mem_MemRead; 
        mem_wb_jal_sel  <= ex_mem_jal_sel;
    end
end


// WB

wire [31:0] writeBack_1;

genvar k;
generate for(k = 0; k < 32; k++) begin : Write_back_loop1
    mux2to1 MUX_MEM(
        .B(mem_wb_MemData[k]),
        .A(mem_wb_ALUout[k]),
        .sel(mem_wb_MemRead), // Using mem_wb_MemRead as MemToReg
        .Y(writeBack_1[k])
    );
end
endgenerate

genvar z;
generate for(z = 0; z < 32; z++) begin : Write_back_loop
    mux2to1 MUX_WB(
        .B(mem_wb_PC_4[z]),
        .A(writeBack_1[z]),
        .sel(mem_wb_jal_sel),
        .Y(writeBack[z])
    );
end
endgenerate

endmodule