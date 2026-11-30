`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07.11.2026 13:54:39
// Design Name: 
// Module Name: tb_min_tree16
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
// Checks min_tree16 against a simple loop-based minimum. Includes a test
// where each of the 16 input positions in turn holds the only minimum, so a
// wiring mistake in any slot of the tree is caught.



module tb_min_tree16;
    parameter WIDTH = 12;

    reg  [16*WIDTH-1:0] in_flat;
    wire [WIDTH-1:0]    y;
    reg  [WIDTH-1:0]    expected;
    reg  [WIDTH-1:0]    v;
    integer j, p, t, errors;

    min_tree16 #(.WIDTH(WIDTH)) dut (.in_flat(in_flat), .min_out(y));

    task check;
        integer k;
        begin
            expected = {WIDTH{1'b1}};
            for (k = 0; k < 16; k = k + 1) begin
                v = in_flat[(16-k)*WIDTH-1 -: WIDTH];
                if (v < expected) expected = v;
            end
            #1;
            if (y !== expected) begin
                errors = errors + 1;
                $display("FAIL in_flat=%h y=%h expected=%h", in_flat, y, expected);
            end
        end
    endtask

    initial begin
        errors = 0;

        in_flat = {16*WIDTH{1'b1}}; check;   // all ones
        in_flat = {16*WIDTH{1'b0}}; check;   // all zeros

        // each position holds the unique minimum (0), all others >= 1
        for (p = 0; p < 16; p = p + 1) begin
            for (j = 0; j < 16; j = j + 1)
                in_flat[(16-j)*WIDTH-1 -: WIDTH] = $random | 12'h001;
            in_flat[(16-p)*WIDTH-1 -: WIDTH] = {WIDTH{1'b0}};
            check;
        end

        // fully random
        for (t = 0; t < 20000; t = t + 1) begin
            for (j = 0; j < 16; j = j + 1)
                in_flat[(16-j)*WIDTH-1 -: WIDTH] = $random;
            check;
        end

        // 15 real inputs + pad slot (input 15) tied to all ones, as used in the design
        for (t = 0; t < 5000; t = t + 1) begin
            for (j = 0; j < 15; j = j + 1)
                in_flat[(16-j)*WIDTH-1 -: WIDTH] = $random;
            in_flat[WIDTH-1:0] = {WIDTH{1'b1}};
            check;
        end

        if (errors == 0) $display("tb_min_tree16: PASS");
        else             $display("tb_min_tree16: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule
