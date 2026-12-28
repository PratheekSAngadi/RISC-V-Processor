`timescale 1ns/1ps
module pc(
    input clk, reset,
    input [31:0] NextPC,
    output reg [31:0] PC
);
    always @(posedge clk) begin
        if (reset)
            PC <= 32'd0;
        else
            PC <= NextPC;
    end
endmodule

module data_memory(
    input clk, reset, MemRead, MemWrite,
    input [31:0] Address, WriteData,
    output [31:0] ReadData
);
    reg [31:0] memory [0:31];
    integer i;
    wire valid_address;
    assign valid_address = (Address[31:7] == 0) && (Address[1:0] == 0);
    assign ReadData = (MemRead && valid_address) ? memory[Address[6:2]] : 32'd0;

    always @(posedge clk) begin
        if (reset) begin
            for (i = 0; i < 32; i = i + 1)
                memory[i] <= 32'd0;
        end
        else if (MemWrite && valid_address)
            memory[Address[6:2]] <= WriteData;
    end
endmodule

module top_module(
    input clk, reset,
    output [31:0] PC, instruction, ALUResult
);
    wire [31:0] PCPlus4, BranchTarget, NextPC;
    wire [31:0] ReadData1, ReadData2, immediate;
    wire [31:0] ALUInputB, MemoryReadData, WriteBackData;
    wire RegWrite, ALUSrc, MemRead, MemWrite, MemtoReg, Branch;
    wire [1:0] ALUOp;
    wire [3:0] ALUControl;
    wire Zero, PCSrc;
    assign PCPlus4 = PC + 32'd4;
    assign BranchTarget = PC + immediate;
    assign PCSrc = Branch & Zero;
    assign NextPC = PCSrc ? BranchTarget : PCPlus4;

    pc PC_reg(
        .clk(clk),
        .reset(reset),
        .NextPC(NextPC),
        .PC(PC)
    );

    instruction_memory IM(
        .PC(PC),
        .instruction(instruction)
    );

    main_control_unit CU(
        .opcode(instruction[6:0]),
        .RegWrite(RegWrite),
        .ALUSrc(ALUSrc),
        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .MemtoReg(MemtoReg),
        .Branch(Branch),
        .ALUOp(ALUOp)
    );

    register_file RF(
        .clk(clk),
        .reset(reset),
        .RegWrite(RegWrite),
        .rs1(instruction[19:15]),
        .rs2(instruction[24:20]),
        .rd(instruction[11:7]),
        .WriteData(WriteBackData),
        .ReadData1(ReadData1),
        .ReadData2(ReadData2)
    );

    immediate_generator IG(
        .instruction(instruction),
        .immediate(immediate)
    );

    alu_control_unit AC(
        .ALUOp(ALUOp),
        .funct3(instruction[14:12]),
        .funct7(instruction[31:25]),
        .ALUControl(ALUControl)
    );
    assign ALUInputB = ALUSrc ? immediate : ReadData2;

    alu ALU(
        .A(ReadData1),
        .B(ALUInputB),
        .ALUControl(ALUControl),
        .Result(ALUResult),
        .Zero(Zero)
    );

    data_memory DM(
        .clk(clk),
        .MemRead(MemRead),
        .reset(reset),
        .MemWrite(MemWrite),
        .Address(ALUResult),
        .WriteData(ReadData2),
        .ReadData(MemoryReadData)
    );
    assign WriteBackData = MemtoReg ? MemoryReadData : ALUResult;
endmodule
