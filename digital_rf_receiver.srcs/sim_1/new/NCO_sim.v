`timescale 1ns / 1ps

module NCO_sim;
    reg clk;
    reg rst;
    wire signed [11:0] nco_cos;
    wire signed [11:0] nco_sin;
    integer errors;

    NCO uut (
        .clk(clk),
        .rst(rst),
        .nco_cos(nco_cos),
        .nco_sin(nco_sin)
    );

    always #5 clk = ~clk;

    task check_next_pair;
        input signed [11:0] expected_cos;
        input signed [11:0] expected_sin;
        begin
            @(posedge clk);
            #1;
            if ((nco_cos !== expected_cos) || (nco_sin !== expected_sin)) begin
                errors = errors + 1;
                $display("Mismatch at %0t: expected (%0d, %0d), got (%0d, %0d)",
                         $time, expected_cos, expected_sin, nco_cos, nco_sin);
            end
        end
    endtask

    initial begin
        clk = 1'b0;
        rst = 1'b1;
        errors = 0;

        // Check the first pair while reset is active.
        check_next_pair(12'sd1, 12'sd0);

        // Release reset and check a full turn.
        @(negedge clk);
        rst = 1'b0;
        check_next_pair(12'sd0,  12'sd1);
        check_next_pair(-12'sd1, 12'sd0);
        check_next_pair(12'sd0, -12'sd1);
        check_next_pair(12'sd1,  12'sd0);

        // Advance to phase 1, then verify reset returns to phase 0.
        check_next_pair(12'sd0, 12'sd1);
        @(negedge clk);
        rst = 1'b1;
        check_next_pair(12'sd1, 12'sd0);

        if (errors == 0)
            $display("PASS: all NCO checks passed");
        else
            $display("FAIL: %0d NCO checks failed", errors);

        $finish;
    end
endmodule