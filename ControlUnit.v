module ControlUnit(
    input [31:0] instruction,
    input bne,beq,
    output reg RegWrite,
    output reg MemWrite,
    output reg MemRead,
    output reg [2:0] ALUOp,
    output reg [1:0] ImmSel,
    output reg ALUSrc,       // 0: rs2, 1: Immediate
    output reg PCSrc,
    output reg jal_sel
);

wire [6:0] opcode = instruction[6:0];
wire [2:0] func3  = instruction[14:12];
wire [6:0] func7  = instruction[31:25];

always @(*) begin
    // Default values to prevent unwanted latches
    RegWrite = 0; MemWrite = 0; MemRead = 0; 
    ALUOp = 3'b000; ImmSel = 2'b00; ALUSrc = 0;PCSrc = 0;
    jal_sel = 0;

    case(opcode)
        // R-type: Register-Register operations
        7'b0110011: begin 
            RegWrite = 1;
            ALUSrc   = 0; 
            PCSrc = 0;
            jal_sel = 0;
            case(func3)
                3'b000: ALUOp = (func7[5]) ? 3'b000 : 3'b001; // SUB : ADD
                3'b001: ALUOp = 3'b100; // SLL
                3'b010: ALUOp = 3'b110; // SLT
                3'b101: ALUOp = 3'b101; // SRL
                3'b110: ALUOp = 3'b011; // OR
                3'b111: ALUOp = 3'b010; // AND
            endcase
        end

        // I-type: Load 
        7'b0000011: begin
            RegWrite = 1;
            MemRead  = 1;
            ALUSrc   = 1;
            ImmSel   = 2'b00; // Selects imm_i
            ALUOp    = 3'b001; // ALU performs ADD for address calculation
            PCSrc = 0;
            jal_sel = 0;
        end

        // I-type: Immediate Arithmetic 
        7'b0010011: begin
            RegWrite = 1;
            ALUSrc   = 1;
            ImmSel   = 2'b00; // Selects imm_i
            PCSrc = 0;
            jal_sel = 0;
            case(func3)
                3'b000: ALUOp = 3'b001; // ADDI
                3'b110: ALUOp = 3'b011; // ORI
                3'b111: ALUOp = 3'b010; // ANDI
                default: ALUOp = 3'b001;
            endcase
        end

        // S-type: Store 
        7'b0100011: begin
            RegWrite = 0;
            MemWrite = 1;
            ALUSrc   = 1;
            PCSrc = 0;
            jal_sel = 0;
            ImmSel   = 2'b11; // Selects imm_s
            ALUOp    = 3'b001; // ALU performs ADD for address calculation
        end

        // B-type: Branch 
        7'b1100011: begin
            RegWrite = 0;
            ALUSrc   = 1;     // select imm
            ImmSel   = 2'b10; // Selects imm_b
            ALUOp    = 3'b001; // ADD
            jal_sel = 0; 
            case(func3)
                3'b000: PCSrc = beq;
                3'b001: PCSrc = bne;
                default: PCSrc = 1'b0;
            endcase
        end

        // J - type
        7'b1101111 : begin
            RegWrite = 1;
            ALUSrc = 1;
            ImmSel = 2'b01;
            ALUOp = 3'b001;
            PCSrc = 1;
            jal_sel = 1;
        end

        default: begin
            // Handle unknown opcodes
            RegWrite = 0;
        end
    endcase
end
endmodule