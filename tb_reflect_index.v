`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07.11.2026 14:48:51
// Design Name: 
// Module Name: tb_reflect_index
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



// Checks reflect_index against an independent model (periodic 2N mirror
// pattern), for a tiny frame (N=20) and the real height (N=1080).
module tb_reflect_index;

    reg signed [12:0] idx_a, idx_b;
    wire       [12:0] out_a, out_b;
    reg        [12:0] want;
    integer idx, errors;

    reflect_index #(.N(20),   .IDX_WIDTH(13)) dut_a (.idx_in(idx_a), .idx_out(out_a));
    reflect_index #(.N(1080), .IDX_WIDTH(13)) dut_b (.idx_in(idx_b), .idx_out(out_b));

    // independent formulation: fold the index onto a 2N-periodic mirror
    function integer model_reflect;
        input integer i;
        input integer n;
        integer m;
        begin
            m = i % (2*n);
            if (m < 0) m = m + 2*n;
            if (m < n) model_reflect = m;
            else       model_reflect = 2*n - 1 - m;
        end
    endfunction

    initial begin
        errors = 0;

        for (idx = -9; idx <= 28; idx = idx + 1) begin
            idx_a = idx; #1;
            want = model_reflect(idx, 20);
            if (out_a !== want) begin
                errors = errors + 1;
                $display("FAIL N=20 idx=%0d got=%0d want=%0d", idx, out_a, want);
            end
        end

        for (idx = -9; idx <= 1088; idx = idx + 1) begin
            idx_b = idx; #1;
            want = model_reflect(idx, 1080);
            if (out_b !== want) begin
                errors = errors + 1;
                $display("FAIL N=1080 idx=%0d got=%0d want=%0d", idx, out_b, want);
            end
        end

        // a few mappings, for reading
        idx_a = -1; #1; $display("N=20: idx -1 -> %0d", out_a);
        idx_a = -7; #1; $display("N=20: idx -7 -> %0d", out_a);
        idx_a = 20; #1; $display("N=20: idx 20 -> %0d", out_a);
        idx_a = 26; #1; $display("N=20: idx 26 -> %0d", out_a);

        if (errors == 0) $display("tb_reflect_index: PASS");
        else             $display("tb_reflect_index: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule