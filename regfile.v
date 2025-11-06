module regfile (
    output reg [31:0] readData1, readData2,
    input clk, write,
    input [4:0] readReg1, readReg2, writeReg,
    input [31:0] writeData
);

reg [31:0] Registers[31:0];
integer i;
initial begin
    for(i=0; i<32; i = i + 1)
    begin
        Registers[i] = 32'b0;
    end
end

always @(posedge clk) begin //using blocking assignment so as to avoid overwriting the previous value of read register
    readData1 = Registers[readReg1];
    readData2 = Registers[readReg2];

    if (write) begin
        Registers[writeReg] <= writeData;
    end
end
    
endmodule