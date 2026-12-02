`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/30/2026 06:38:39 PM
// Design Name: 
// Module Name: top_filtered_sim
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module top_filtered_sim( );
    reg  clk;
    reg  rst;
    reg  [11:0] adc_sample;
    wire [23:0] i_out;
    wire [23:0] q_out;
    
    reg [23:0] y [3:0];
    integer i = 0,j;
    
    
    mixer_filtered_top uut(
        .clk(clk),
        .rst(rst),
        .adc_sample(adc_sample),
        .i_out(i_out),
        .q_out(q_out)
    );
    
    always #5 clk = ~clk;
    
    initial begin
        clk <= 1'b0;
        rst <= 1'b1;
        adc_sample <= 0;
        y[0] = 8;
        y[1] = 8;
        y[2] = -8;
        y[3] = -8;
        
        for(j=0;j<4;j=j+1)
            @(negedge clk);
            
        rst <= 1'b0;
        adc_sample <= y[0];
        @(posedge clk);
        #1;
        $display("pair (%0d), sample (%0d)-> expected (%0d, %0d)", 
        i, $signed(adc_sample), $signed(i_out), $signed(q_out));
        
        for(i=1;i<4;i=i+1)
        begin
            @(negedge clk);
            adc_sample = y[i];
            @(posedge clk);
            #1;
            $display("pair (%0d), sample (%0d)-> expected (%0d, %0d)", 
            i, $signed(adc_sample), $signed(i_out), $signed(q_out));
        end
        
        #10 $finish;

end endmodule
