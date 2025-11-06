`ifndef ALU_HEADER
`define ALU_HEADER

module alu #(parameter ALUOP_AND = 4'b0000, ALUOP_OR = 4'b0001, ALUOP_ADD = 4'b0010,
                       ALUOP_SUB = 4'b0110, ALUOP_LESS= 4'b0111, ALUOP_LOGIC_SHIFT_RIGHT = 4'b1000,
                       ALUOP_LOGIC_SHIFT_LEFT = 4'b1001, ALUOP_ARITHM_SHIFT_RIGHT = 4'b1010, 
                       ALUOP_XOR = 4'b1101)(
    output wire zero,
    output wire [31:0] result,
    input [31:0] op1, op2, 
    input [3:0] alu_op
);
    assign result = (alu_op == ALUOP_AND) ? op1 & op2 :
                  (alu_op == ALUOP_OR) ? op1 | op2 :
                  (alu_op == ALUOP_ADD) ? op1 + op2 :
                  (alu_op == ALUOP_SUB) ? op1 - op2 :
                  (alu_op == ALUOP_LOGIC_SHIFT_RIGHT) ? op1 >> op2[4:0] :
                  (alu_op == ALUOP_LOGIC_SHIFT_LEFT) ? op1 << op2[4:0] :
                  (alu_op == ALUOP_ARITHM_SHIFT_RIGHT) ? $unsigned($signed(op1) >>> op2[4:0]) :
                  (alu_op == ALUOP_XOR) ? op1 ^ op2 :
                  (alu_op == ALUOP_LESS) ? ($signed(op1) < $signed(op2)) :
                  32'b0;
    assign zero =(result == 32'b0) ? 1'b1 :
                  1'b0;
endmodule
`endif