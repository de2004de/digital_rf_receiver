`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/01/2026 09:29:00 PM
// Design Name: 
// Module Name: decimated_top_sim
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


module decimated_top_sim( );

    reg  clk;
    reg  rst;
    reg  [11:0] adc_sample;
    wire [23:0] i_out;
    wire [23:0] q_out;
    wire out_valid;

    reg [23:0] y [7:0];
    integer i = 0,j;
    
    
    mixer_decimated_top uut(
        .clk(clk),
        .rst(rst),
        .adc_sample(adc_sample),
        .i_out(i_out),
        .q_out(q_out),
        .out_valid(out_valid)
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
        y[4] = 8;
        y[5] = 8;
        y[6] = -8;
        y[7] = -8;
        
        for(j=0;j<3;j=j+1)
            @(negedge clk);
            
        rst <= 1'b0;
        adc_sample <= y[0];
        @(posedge clk);
        #1;
        if (out_valid == 1) begin
            $display("pair (%0d), sample (%0d)-> expected (%0d, %0d)", 
            i, $signed(adc_sample), $signed(i_out), $signed(q_out));
        end 
        
        for(i=1;i<8;i=i+1)
        begin
            @(negedge clk);
            adc_sample = y[i];
            @(posedge clk);
            #1;
            if (out_valid == 1) begin
                $display("pair (%0d), sample (%0d)-> expected (%0d, %0d)", 
                i, $signed(adc_sample), $signed(i_out), $signed(q_out));
            end 
        end
        
        #1 $finish;

end endmodule
