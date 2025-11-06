`include "alu.v"
`include "regfile.v"
module datapath #(parameter INITIAL_PC = 32'h00400000,
                   BRANCH = 7'b1100011,
                   STORE = 7'b0100011,
                   LOAD = 7'b0000011,
                   IMMEDIATE = 7'b0010011,
                   REGISTER = 7'b0110011)(
    input clk, rst, PCSrc, ALUSrc, RegWrite, MemToReg, loadPC,
    input [31:0] instr, dReadData, 
    input [3:0] ALUCtrl,
    output reg [31:0] PC,
    output wire [31:0] dAddress, dWriteData,  WriteBackData,
    output wire Zero
);

wire [31:0] reg_data_1, reg_data_2;
wire [31:0] op_immediate_gen;
wire [31:0] mux_op_2;
//wire [31:0] writeBackWire;
wire [31:0] aluOuttoReg;
wire [6:0] opcode, funct7;
wire [3:0] funct3;


assign opcode = instr[6:0];
assign funct7 = instr[31:25];
assign funct3 = instr[14:12];

/* PC code */
initial begin
    PC <= INITIAL_PC;
end

always @(posedge clk) begin
    if (rst) begin
        PC <= INITIAL_PC;
    end
    else begin
        if(loadPC) begin
            if (PCSrc) begin
                PC <= PC + op_immediate_gen;
            end
            else begin
                PC <= PC + 4;
            end
        end
    end
end

assign WriteBackData = (MemToReg == 1) ? dReadData : aluOuttoReg;

/* regfile code*/

regfile Regfile1(.clk(clk), .readReg1(instr[19:15]), .readReg2(instr[24:20]),
                 .writeReg(instr[11:7]), .write(RegWrite), .readData1(reg_data_1),
                  .readData2(reg_data_2), .writeData(WriteBackData));

/* immed gen*/

assign op_immediate_gen = (opcode == IMMEDIATE && (funct3 == 3'b001 || funct3 == 3'b101)) ? { {28{instr[24]}}, instr[23:20]} :
                    (opcode == IMMEDIATE) ? { {20{instr[31]}}, instr[31:20]} :
                    (opcode == LOAD) ? { {20{instr[31]}}, instr[31:20]} :
                    (opcode == BRANCH) ? { {21{instr[31]}}, instr[7], instr[30:25], instr[11:8]} << 1:
                    (opcode == STORE) ? { {21{instr[31]}}, instr[30:25], instr[11:7]} :
                    0;


assign mux_op_2 = (ALUSrc == 1) ? op_immediate_gen : reg_data_2;
                

alu ALU(.op1(reg_data_1), .op2(mux_op_2), .alu_op(ALUCtrl), .zero(Zero), .result(aluOuttoReg));


assign dAddress = aluOuttoReg;
assign dWriteData = reg_data_2;

endmodule