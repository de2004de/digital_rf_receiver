`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/01/2026 07:12:58 PM
// Design Name: 
// Module Name: decimator_sim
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


module decimator_sim( );
    reg  clk;
    reg  rst;
    reg  [23:0]i_sample;
    reg  [23:0]q_sample;
    wire [23:0]i_out;
    wire [23:0]q_out;
    wire out_valid;
    
    reg [23:0] y [3:0][1:0];
    integer i,j;
    
    decimator uut(
        .clk(clk),
        .rst(rst),
        .i_sample(i_sample),
        .q_sample(q_sample),
        .i_out(i_out),
        .q_out(q_out),
        .out_valid(out_valid)
    );
    
    always #5 clk = ~clk;
    
    initial begin
        clk = 1'b0;
        rst = 1'b1;
        i_sample = 0;
        q_sample = 0;
        y[0][0] = 1;
        y[0][1] = 1;
        y[1][0] = 2;
        y[1][1] = 2;
        y[2][0] = 3;
        y[2][1] = 3;
        y[3][0] = 4;
        y[3][1] = 4;
        
        for(i=0;i<2;i=i+1)
        begin
            @(negedge clk);
        end
        
        rst = 1'b0;
        i_sample <= y[0][0];
        q_sample <= y[0][1];
        
        for(j=1;j<4;j=j+1)
        begin
            @(negedge clk);
            i_sample <= y[j][0];
            q_sample <= y[j][1];
        end
        
        #10 $finish;
end endmodule
