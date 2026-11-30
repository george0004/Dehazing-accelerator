`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07.11.2026 12:42:00
// Design Name: 
// Module Name: tb_min2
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


module tb_min2;
    parameter WIDTH = 12;

    reg  [WIDTH-1:0] a, b;
    wire [WIDTH-1:0] y;
    integer i;
    integer errors;

    min2 #(.WIDTH(WIDTH)) dut (.a(a), .b(b), .min_out(y));

    task check;
        begin
            #1;
            // independent property check: result <= both inputs and equals one of them
            if (!((y <= a) && (y <= b) && ((y == a) || (y == b)))) begin
                errors = errors + 1;
                $display("FAIL a=%0d b=%0d y=%0d", a, b, y);
            end
        end
    endtask

    initial begin
        errors = 0;
        a = 0;    b = 0;    check;
        a = 0;    b = 4095; check;
        a = 4095; b = 0;    check;
        a = 4095; b = 4095; check;
        a = 5;    b = 5;    check;
        for (i = 0; i < 20000; i = i + 1) begin
            a = $random;
            b = $random;
            check;
        end
        if (errors == 0) $display("tb_min2: PASS");
        else             $display("tb_min2: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule
