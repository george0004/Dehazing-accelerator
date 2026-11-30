`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07.11.2026 15:05:46
// Design Name: 
// Module Name: tb_rgb_min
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



module tb_rgb_min;
    parameter PIXEL_WIDTH = 12;

    reg clk = 1'b0;
    always #5 clk = ~clk;

    reg                    rst_n;
    reg  [PIXEL_WIDTH-1:0] r, g, b;
    reg                    valid_in;
    wire [PIXEL_WIDTH-1:0] min_out;
    wire                   valid_out;

    reg  [PIXEL_WIDTH-1:0] expected;
    reg                    sent_valid;
    integer i, errors;

    rgb_min #(.PIXEL_WIDTH(PIXEL_WIDTH)) dut (
        .clk(clk), .rst_n(rst_n), .r(r), .g(g), .b(b),
        .valid_in(valid_in), .min_out(min_out), .valid_out(valid_out)
    );

    initial begin
        errors = 0;
        rst_n = 1'b0; r = 0; g = 0; b = 0; valid_in = 1'b0;
        repeat (3) @(negedge clk);
        rst_n = 1'b1;

        for (i = 0; i < 20000; i = i + 1) begin
            @(negedge clk);
            r = $random; g = $random; b = $random;
            valid_in = $random;
            // directed corners every so often
            if (i % 500 == 0) begin r = 0;    g = 4095; b = 4095; valid_in = 1; end
            if (i % 500 == 1) begin r = 4095; g = 0;    b = 4095; valid_in = 1; end
            if (i % 500 == 2) begin r = 4095; g = 4095; b = 0;    valid_in = 1; end
            expected   = (r <= g && r <= b) ? r : ((g <= b) ? g : b);
            sent_valid = valid_in;
            @(posedge clk); #1;
            if (valid_out !== sent_valid) begin
                errors = errors + 1;
                $display("FAIL valid: sent %b got %b", sent_valid, valid_out);
            end
            if (sent_valid && (min_out !== expected)) begin
                errors = errors + 1;
                $display("FAIL r=%0d g=%0d b=%0d got=%0d expected=%0d", r, g, b, min_out, expected);
            end
        end

        if (errors == 0) $display("tb_rgb_min: PASS");
        else             $display("tb_rgb_min: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule
