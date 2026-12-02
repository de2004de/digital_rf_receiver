`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/27/2026 06:27:38 PM
// Design Name: 
// Module Name: mixer_top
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


module mixer_top_sim( );
    reg  clk;
    reg  rst;
    reg  [11:0]adc_sample;
    wire [23:0]i_out;
    wire [23:0]q_out;
    integer errors;
    
    mixer_top uut (
        .clk(clk),
        .rst(rst),
        .adc_sample(adc_sample),
        .i_out(i_out),
        .q_out(q_out)
    );

    always #5 clk = ~clk;
    
    task check_next_pair;
        input signed [23:0] expected_i;
        input signed [23:0] expected_q;
        begin
            @(negedge clk);
            #1;
            if ((i_out !== expected_i) || (q_out !== expected_q)) begin
                errors = errors + 1;
                $display("Mismatch at %0t: expected (%0d, %0d), got (%0d, %0d)",
                         $time, expected_i, expected_q, i_out, q_out);
            end
        end
    endtask
    
    initial begin
        clk = 1'b0;
        rst = 1'b1;
        adc_sample = 12'h001;
        errors = 0;

        // Release reset and check one full turn.
        @(negedge clk);
        rst = 1'b0;
        
        @(posedge clk);
        check_next_pair(24'sd1, 24'sd0);
        
        @(posedge clk);
        check_next_pair(24'sd0, -24'sd1);
        
        @(posedge clk);
        check_next_pair(-24'sd1, 24'sd0);
        
        @(posedge clk);
        check_next_pair(24'sd0, 24'sd1);

        if (errors == 0)
            $display("PASS: all NCO checks passed");
        else
            $display("FAIL: %0d NCO checks failed", errors);
        
        #1 $finish;
end endmodule
