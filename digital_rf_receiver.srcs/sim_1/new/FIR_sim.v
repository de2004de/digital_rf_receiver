`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/29/2026 07:31:16 PM
// Design Name: 
// Module Name: FIR_sim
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


module FIR_sim( );
    reg  clk;
    reg  rst;
    reg  [23:0] sample;
    wire [23:0] filtered;
    
    reg [23:0] y [3:0];
    integer i;
    
    
    FIR uut(
        .clk(clk),
        .rst(rst),
        .sample(sample),
        .filtered(filtered)
    );
    
    always #5 clk = ~clk;
    
    initial begin
        clk <= 1'b0;
        rst <= 1'b1;
        y[0] = 8;
        y[1] = 0;
        y[2] = 6;
        y[3] = -9;
        
        @(posedge clk);
        rst <= 1'b0;
        
        for(i=0;i<4;i=i+1)
        begin
            @(negedge clk);
            sample = y[i];
        end
        
        #10 $finish;
end endmodule
