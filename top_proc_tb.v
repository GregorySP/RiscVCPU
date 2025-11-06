`include "multicycle.v"
`include "rom.v"
`include "ram.v"
`timescale 1ns/1ps

module top_proc_tb;
    
    reg clk, rst;
    wire [31:0] PC, dAddress, dWriteData, WriteBackData;
    wire MemRead, MemWrite;
    wire [31:0] instr, dReadData;

    multicycle processor(.clk(clk), .rst(rst), .PC(PC), 
                          .dAddress(dAddress), .dWriteData(dWriteData), .WriteBackData(WriteBackData),
                          .MemRead(MemRead), .MemWrite(MemWrite), .instr(instr), .dReadData(dReadData));

    INSTRUCTION_MEMORY ROMUnit(.clk(clk), .addr(PC[8:0]), .dout(instr));
    DATA_MEMORY RAMUnit(.clk(clk), .addr(dAddress[8:0]), .din(dWriteData),
                        .dout(dReadData), .we(MemWrite));

    //rst setup

    initial begin
        rst = 1'b1;
        #5 rst = 1'b0;
    end

    //clk setup with posedge starting at 10ns and then every 20ns.
    initial begin
        clk = 1'b1;
    end
    always begin
        #10 clk = ~clk; 
    end

    initial begin
        $dumpfile("top_proc_tb.vcd");
        $dumpvars(0, top_proc_tb);

        # 2400 // it should run 10 instructions
        $finish;
    end

endmodule