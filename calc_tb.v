`include "calc.v"
`timescale 1ns/1ps
module calc_tb;
    
   wire [15:0] led_tb;
   reg [15:0] sw_tb; 
   reg clk_tb, btnc_tb, btnl_tb;
   reg btnu_tb, btnr_tb, btnd_tb;

    //connect calc
   calc calculator (.led(led_tb), .sw(sw_tb), 
                    .clk(clk_tb), .btnc(btnc_tb), 
                    .btnl(btnl_tb), .btnr(btnr_tb),
                    .btnd(btnd_tb), .btnu(btnu_tb));
    
    // initialize reset
    initial begin
        btnu_tb = 1'b1;
        #15 btnu_tb = 1'b0;
    end
    // init clock
    initial begin
        clk_tb = 1'b0;
    end
    //set clock to alternate values every 10ns
    always 
    begin
        #10 clk_tb = ~clk_tb; //posedge at 10, 30, 50, 70, ...
    end


    //input values
    initial begin
        
        $dumpfile("calc_tb.vcd"); // create a waveform file
        $dumpvars(0, calc_tb); // adds variables to be dumped
        #15 //Reset stops
        $display("Reset Result : %x", led_tb);
        btnl_tb = 1'b0; btnc_tb = 1'b1; btnr_tb = 1'b1;
        sw_tb = 16'h1234;
        #5 btnd_tb = 1'b1;
        #15 $display("Or Result: %x", led_tb); //OR 35s
        #5 //40s
        btnl_tb = 1'b0; btnc_tb = 1'b1; btnr_tb = 1'b0;
        sw_tb = 16'h0ff0;
        #15 $display("And Result: %x", led_tb); //AND
        #5
        btnl_tb = 1'b0; btnc_tb = 1'b0; btnr_tb = 1'b0;
        sw_tb = 16'h324f;
        #15 $display("Add Result: %x", led_tb); //ADD
        #5
        btnl_tb = 1'b0; btnc_tb = 1'b0; btnr_tb = 1'b1;
        sw_tb = 16'h2d31;
        #15 $display("Sub Result: %x", led_tb); //SUB
        #5
        btnl_tb = 1'b1; btnc_tb = 1'b0; btnr_tb = 1'b0;
        sw_tb = 16'hffff;
        #15 $display("Xor Result: %x", led_tb); // XOR
        #5
        btnl_tb = 1'b1; btnc_tb = 1'b0; btnr_tb = 1'b1;
        sw_tb = 16'h7346;
        #15 $display("1st Less than Result: %b \n Wanted result: %x", led_tb, led_tb < sw_tb); //Less Than
        #5
        btnl_tb = 1'b1; btnc_tb = 1'b1; btnr_tb = 1'b0;
        sw_tb = 16'h0004;
        #15 $display("Shift left Result: %x", led_tb); // Shift left log
        #5
        btnl_tb = 1'b1; btnc_tb = 1'b1; btnr_tb = 1'b1;
        sw_tb = 16'h0004;
        #15 $display("Shift right Result: %x", led_tb);// shift right arithm
        #5
        btnl_tb = 1'b1; btnc_tb = 1'b0; btnr_tb = 1'b1;
        sw_tb = 16'hffff;
        #15 $display("2nd less than Result: %x", led_tb); // less than

        #10 $finish;

    end 
endmodule