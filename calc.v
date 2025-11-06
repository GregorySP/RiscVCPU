`include "decoder.v"
`include "alu.v"

module calc (
    output wire [15:0] led,
    input [15:0] sw,
    input clk, btnc, btnl, btnu, btnr, btnd
);
    reg [15:0] accumulator;
    wire [31:0] accumulator_res; // connects the result of alu with accumulator
    wire [3:0] cntrl;
    reg [31:0] sw_op, accumulator_op; //sign extend
    integer i;
    
    
    // accumulator function
    always @(posedge clk, posedge btnu) 
    begin
        if (btnu) begin //reset if btnu is 1
            accumulator <= 16'b0;
        end
        else
        if (btnd) begin
            accumulator <= accumulator_res[15:0]; //if btnd is 1, pass the output of alu to the accumulator
        end  
    end
    always @(accumulator, sw) //sign-extend the vectors for the operants
    begin
        sw_op[15:0] = sw;
        accumulator_op[15:0] = accumulator;
    for ( i = 16; i < 32; i = i + 1) begin
        sw_op[i] = sw[15];
        accumulator_op[i] = accumulator[15];
    end
    end
    decoder alu_control (.r(btnr), .l(btnl), .c(btnc), .control(cntrl));
    alu a1(.result(accumulator_res), .op1(accumulator_op), .op2(sw_op), .alu_op(cntrl));

    assign led = accumulator;
    

endmodule