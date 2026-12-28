`timescale 1ns/1ps
module instruction_memory(
    input [31:0] PC,
    output [31:0] instruction
);
    reg [31:0] memory [0:255];
    integer i;
    initial begin
        for (i = 0; i < 256; i = i + 1)
            memory[i] = 32'b0;
        $readmemh("prog.mem", memory);
    end
    assign instruction = (PC >= 1024 || PC[1:0] != 0) ? 32'b0 : memory[PC[9:2]];
endmodule

module register_file(
    input clk, reset,
    input RegWrite,
    input [4:0] rs1, rs2, rd,
    input [31:0] WriteData,
    output [31:0] ReadData1, ReadData2
);
reg [31:0] registers [0:31];
integer i;
assign ReadData1 = (rs1 == 0) ? 32'd0 : registers[rs1];
assign ReadData2 = (rs2 == 0) ? 32'd0 : registers[rs2];
always @(posedge clk) begin
    if (reset) begin
        for (i = 0; i < 32; i = i + 1)
            registers[i] <= 32'd0;
    end
    else if (RegWrite && rd != 0)
        registers[rd] <= WriteData;
end
endmodule

module immediate_generator(
    input [31:0] instruction,
    output reg [31:0] immediate
);
always @(*) begin
    case (instruction[6:0])
        7'b0010011: begin
            if (instruction[14:12] == 3'b001 || instruction[14:12] == 3'b101)
                immediate = {27'b0, instruction[24:20]};
            else
                immediate = {{20{instruction[31]}}, instruction[31:20]};
        end
        7'b0000011: immediate = {{20{instruction[31]}}, instruction[31:20]};
        7'b0100011: immediate = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]};
        7'b1100011: immediate = {{19{instruction[31]}}, instruction[31], instruction[7], instruction[30:25], instruction[11:8], 1'b0};
        default: immediate = 32'd0;
    endcase
end
endmodule

module main_control_unit(
    input [6:0] opcode,
    output reg RegWrite, ALUSrc, MemRead, MemWrite, MemtoReg, Branch,
    output reg [1:0] ALUOp
);
always @(*) begin
    RegWrite = 0;
    ALUSrc = 0;
    MemRead = 0;
    MemWrite = 0;
    MemtoReg = 0;
    Branch = 0;
    ALUOp = 2'b00;
    case (opcode)
        7'b0110011: begin
            RegWrite = 1;
            ALUOp = 2'b10;
        end
        7'b0010011: begin
            RegWrite = 1;
            ALUSrc = 1;
            ALUOp = 2'b11;
        end
        7'b0000011: begin
            RegWrite = 1;
            ALUSrc = 1;
            MemRead = 1;
            MemtoReg = 1;
            ALUOp = 2'b00;
        end
        7'b0100011: begin
            ALUSrc = 1;
            MemWrite = 1;
            ALUOp = 2'b00;
        end
        7'b1100011: begin
            Branch = 1;
            ALUOp = 2'b01;
        end
    endcase
end
endmodule

module alu_control_unit(
    input [1:0] ALUOp,
    input [2:0] funct3,
    input [6:0] funct7,
    output reg [3:0] ALUControl
);
always @(*) begin
    ALUControl = 4'b0010;
    case (ALUOp)
        2'b00: ALUControl = 4'b0010;
        2'b01: ALUControl = 4'b0110;
        2'b10: begin
            case (funct3)
                3'b000: begin
                    if (funct7 == 7'b0100000)
                        ALUControl = 4'b0110;
                    else
                        ALUControl = 4'b0010;
                end
                3'b001: ALUControl = 4'b0100;
                3'b010: ALUControl = 4'b0111;
                3'b011: ALUControl = 4'b1001;
                3'b100: ALUControl = 4'b0011;
                3'b101: begin
                    if (funct7 == 7'b0100000)
                        ALUControl = 4'b1000;
                    else
                        ALUControl = 4'b0101;
                end
                3'b110: ALUControl = 4'b0001;
                3'b111: ALUControl = 4'b0000;
            endcase
        end
        2'b11: begin
            case (funct3)
                3'b000: ALUControl = 4'b0010;
                3'b001: ALUControl = 4'b0100;
                3'b010: ALUControl = 4'b0111;
                3'b011: ALUControl = 4'b1001;
                3'b100: ALUControl = 4'b0011;
                3'b101: begin
                    if (funct7 == 7'b0100000)
                        ALUControl = 4'b1000;
                    else
                        ALUControl = 4'b0101;
                end
                3'b110: ALUControl = 4'b0001;
                3'b111: ALUControl = 4'b0000;
            endcase
        end
    endcase
end
endmodule

module alu(
    input [31:0] A, B,
    input [3:0] ALUControl,
    output reg [31:0] Result,
    output Zero
);
always @(*) begin
    case (ALUControl)
        4'b0000: Result = A & B;
        4'b0001: Result = A | B;
        4'b0010: Result = A + B;
        4'b0011: Result = A ^ B;
        4'b0100: Result = A << B[4:0];
        4'b0101: Result = A >> B[4:0];
        4'b0110: Result = A - B;
        4'b0111: Result = ($signed(A) < $signed(B)) ? 32'd1 : 32'd0;
        4'b1000: Result = $signed(A) >>> B[4:0];
        4'b1001: Result = (A < B) ? 32'd1 : 32'd0;
        default: Result = 32'd0;
    endcase
end
assign Zero = (Result == 32'd0);
endmodule
