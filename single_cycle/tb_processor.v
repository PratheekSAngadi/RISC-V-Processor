`timescale 1ns/1ps
module tb_processor;
    reg clk, reset;
    wire [31:0] PC, instruction, ALUResult;
    reg [31:0] expected_regs [0:31];
    reg [31:0] expected_data [0:31];
    reg [63:0] expected_trace [0:255];
    reg [31:0] config_data [0:2];
    integer i, cycle, errors, steps;

    top_module DUT(
        .clk(clk), .reset(reset), .PC(PC),
        .instruction(instruction), .ALUResult(ALUResult)
    );

    always #5 clk = ~clk;

    initial begin
        $readmemh("run_config.mem", config_data);
        steps = config_data[0];
        $readmemh("expected_regs.mem", expected_regs);
        $readmemh("expected_data.mem", expected_data);
        $readmemh("expected_trace.mem", expected_trace, 0, steps-1);
        $dumpfile("processor.vcd");
        $dumpvars(0, tb_processor);

        clk = 0;
        reset = 1;
        errors = 0;
        #10;
        if (PC !== 0) $fatal(1, "PC reset failed");
        for (i = 0; i < 32; i = i + 1) begin
            if (DUT.RF.registers[i] !== 0 || DUT.DM.memory[i] !== 0)
                $fatal(1, "Reset failed at index %0d", i);
        end
        reset = 0;

        for (cycle = 0; cycle < steps; cycle = cycle + 1) begin
            @(posedge clk);
            $display("Cycle %0d PC=%08h Instruction=%08h ALU=%08h WriteData=%08h", cycle+1, PC, instruction, ALUResult, DUT.WriteBackData);
            if ({PC, instruction} !== expected_trace[cycle]) begin
                $display("FAIL: PC or instruction mismatch");
                errors = errors + 1;
            end
            #1;
        end

        $display("Registers: RTL | RARS");
        for (i = 0; i < 32; i = i + 1) begin
            $display("x%0d %08h %08h", i, DUT.RF.registers[i], expected_regs[i]);
            if (i == config_data[2]) begin
                if (DUT.RF.registers[i] !== 0 || expected_regs[i] !== 32'h00001800)
                    errors = errors + 1;
                else
                    $display("RESET DIFFERENCE: x3 is not written by this program");
            end
            else if (DUT.RF.registers[i] !== expected_regs[i])
                errors = errors + 1;
        end

        $display("Data memory: byte address | RTL | RARS");
        for (i = 0; i < 32; i = i + 1) begin
            $display("%08h %08h %08h", i*4, DUT.DM.memory[i], expected_data[i]);
            if (DUT.DM.memory[i] !== expected_data[i])
                errors = errors + 1;
        end

        $display("FINAL PC=%08h Expected=%08h", PC, config_data[1]);
        if (PC !== config_data[1])
            errors = errors + 1;
        if (errors == 0)
            $display("PASS: %0d cycles", steps);
        else
            $fatal(1, "FAIL: %0d errors", errors);
        $finish;
    end
endmodule
