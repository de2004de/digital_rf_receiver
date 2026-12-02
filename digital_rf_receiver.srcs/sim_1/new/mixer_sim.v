`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/22/2026 07:55:17 PM
// Design Name: 
// Module Name: mixer_sim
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


module mixer_sim( );
    reg clk;
    reg  signed [11:0] adc_sample;
    reg  signed [11:0] nco_cos;
    reg  signed [11:0] nco_sin;
    wire signed [23:0] i_out;
    wire signed [23:0] q_out;
    
    mixer uut(.clk(clk),
              .adc_sample(adc_sample),
              .nco_cos(nco_cos),
              .nco_sin(nco_sin),
              .i_out(i_out),
              .q_out(q_out));
    
    always #5 clk = ~clk;
    
    initial begin
        // default values
        clk        <= 0;
        adc_sample <= -12'sd3;
        nco_cos    <= 0;
        nco_sin    <= -12'sd1;
    
        @(posedge clk);
        #1;
        
        if (i_out !== 24'sd0)
            $display("Unexpected I output: %0d", i_out);
            
        if (q_out !== -24'sd3)
            $display("Unexpected Q output: %0d", q_out);
        
        // input change on negative edge
        @(negedge clk);
        nco_cos    <= 1;
        nco_sin    <= 0;
        
        @(posedge clk);
        #1;
        
        if (i_out !== -24'sd3)
            $display("Unexpected I output: %0d", i_out);
    
        if (q_out !== 24'sd0)
            $display("Unexpected Q output: %0d", q_out);
            
        @(negedge clk);
        adc_sample <= -12'sd2048;
        nco_cos    <= 0;
        nco_sin    <= -12'sd2048;
        
        @(posedge clk);
        #1;
        
        if (i_out !== 24'sd0)
            $display("Unexpected I output: %0d", i_out);
    
        if (q_out !== -24'sd4194304)
            $display("Unexpected Q output: %0d", q_out);
            
        $display("the simulation finished");
        #50 $finish;
            
end endmodule
