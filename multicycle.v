`include "datapath.v"
module multicycle (
    output wire [31:0] PC, dAddress, dWriteData, WriteBackData,
    output reg MemRead, MemWrite,
    input clk, rst,
    input [31:0] instr, dReadData
);

//setting variables
reg [3:0] AluOp;
wire [6:0] opcode, funct7;
wire [2:0] funct3;
reg branch, loadPC, PCSrc, RegWrite, MemToReg;
reg [3:0] current_state, next_state;
wire ALUtoSrc, Zero;
parameter IF = 4'b0000, 
          ID = 4'b0001, 
          EX = 4'b0010, 
          MEM = 4'b0100,
          WB = 4'b1000;
parameter ALUOP_AND = 4'b0000, ALUOP_OR = 4'b0001, ALUOP_ADD = 4'b0010,
                       ALUOP_SUB = 4'b0110, ALUOP_LESS= 4'b0111, ALUOP_LOGIC_SHIFT_RIGHT = 4'b1000,
                       ALUOP_LOGIC_SHIFT_LEFT = 4'b1001, ALUOP_ARITHM_SHIFT_RIGHT = 4'b1010, 
                       ALUOP_XOR = 4'b1101;
parameter INITIAL_PC = 32'h00400000,
                   BRANCH = 7'b1100011,
                   STORE = 7'b0100011,
                   LOAD = 7'b0000011,
                   IMMEDIATE = 7'b0010011,
                   REGISTER = 7'b0110011;
assign opcode = instr[6:0];
assign funct7 = instr[31:25];
assign funct3 = instr[14:12];

//datapath instance
datapath #(INITIAL_PC, BRANCH, LOAD, STORE, IMMEDIATE, REGISTER) datapathUnit(.PC(PC), .instr(instr),
 .dAddress(dAddress), .dReadData(dReadData), .dWriteData(dWriteData), .ALUCtrl(AluOp), .ALUSrc(ALUtoSrc),
  .Zero(Zero), .MemToReg(MemToReg), .clk(clk), .rst(rst), .PCSrc(PCSrc), .loadPC(loadPC), .RegWrite(RegWrite), .WriteBackData(WriteBackData));   


//creating the ALUCtrl signal
always @(posedge clk) 
begin: ALU_CTRL
    case (opcode)
        STORE : AluOp <= ALUOP_ADD;
        LOAD : AluOp <= ALUOP_ADD;
        BRANCH :  AluOp <= ALUOP_SUB;
        REGISTER : begin
            case (funct3)
                3'b000 : begin
                    case (funct7)
                        7'b0100000: AluOp <= ALUOP_SUB;
                        default: AluOp <= ALUOP_ADD;
                    endcase
                end 
                3'b001 : AluOp <= ALUOP_LOGIC_SHIFT_LEFT;
                3'B010 : AluOp <= ALUOP_LESS;
                3'b100 : AluOp <= ALUOP_XOR;
                3'b111 : AluOp <= ALUOP_AND;
                3'b110 : AluOp <= ALUOP_OR;
                default: begin
                    case (funct7)
                        7'b0100000: AluOp <= ALUOP_ARITHM_SHIFT_RIGHT; 
                        default: AluOp <= ALUOP_LOGIC_SHIFT_RIGHT;
                    endcase
                end
            endcase
        end  
        IMMEDIATE: begin //immediate
            case (funct3)
                3'b000 : AluOp <= ALUOP_ADD; 
                3'b001 : AluOp <= ALUOP_LOGIC_SHIFT_LEFT;
                3'B010 : AluOp <= ALUOP_LESS;
                3'b100 : AluOp <= ALUOP_XOR;
                3'b111 : AluOp <= ALUOP_AND;
                3'b110 : AluOp <= ALUOP_OR;
                default: begin
                    case (funct7)
                        7'b0100000: AluOp <= ALUOP_ARITHM_SHIFT_RIGHT; 
                        default: AluOp <= ALUOP_LOGIC_SHIFT_RIGHT;
                    endcase
                end
            endcase
        end
    endcase
end

//creating the ALUSrc signal
assign ALUtoSrc = (opcode == LOAD || opcode == STORE || opcode == IMMEDIATE) ? 1 :
                    0;

/* B_EX = 4'b0011, R_EX = 4'b0101, I_EX = 4'b1001, 
            SL_EX = 4'b0111, BRI_MEM = 4'b1111, S_MEM = 4'b0010, L_MEM = 4'b0100,
            B_WB = 4'b0100, RI_WB = 4'b1100, S_WB = 4'b0110, L_WB = 4'b1110; */


//Saving the state
initial begin
    current_state <= IF;
end


always @(posedge clk) 
begin: STATE_MEMORY
    if (rst) begin
        current_state <= IF;        
    end
    else begin
        current_state <= next_state;
    end
    
end

//handling next state logic

always @(current_state) 
begin : NEXT_STATE_LOGIC

    case (current_state)
        IF : next_state = ID;
        ID : next_state = EX;
        EX : next_state = MEM;
        MEM : next_state = WB; 
        default: next_state = IF;
    endcase
end

//handling outputs in each state

always @(current_state) 
begin: OUTPUT_LOGIC
    case (current_state)
        IF: begin
            MemToReg = 0;
            loadPC = 0;
            RegWrite = 0;
        end
        EX:     begin
            if (opcode == BRANCH) begin
                branch = 1;
            end
            else begin
                branch = 0;
            end
        end
        MEM: begin
            case (opcode)
                LOAD: begin
                    MemRead = 1;
                    MemWrite = 0;
                end
                STORE:begin
                    MemRead = 0;
                    MemWrite = 1;
                end  
                default: begin
                    MemRead = 0;
                    MemWrite = 0;
                end
            endcase
        end
        WB: begin
            MemRead = 0;
            MemWrite = 0;
            if (opcode == LOAD || opcode == REGISTER || opcode == IMMEDIATE) begin
                RegWrite = 1;                
            end
            else begin
                RegWrite = 0;
            end    
            if (opcode == LOAD) begin
                MemToReg = 1;
            end 
            else begin
                MemToReg = 0;
            end  
            loadPC = 1;
            if (branch == 1 && Zero == 1) begin
                PCSrc = 1;
            end
            else begin
                PCSrc = 0;
            end      
        end
    endcase
end

endmodule