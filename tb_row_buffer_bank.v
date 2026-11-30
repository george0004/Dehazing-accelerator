`timescale 1ns/1ps
// Checks row_buffer_bank: 15 banks, per-tap bank select, 1-clock latency,
// write-first on collision. Small width (16) keeps it fast.
module tb_row_buffer_bank;
    parameter IMG_WIDTH   = 16;
    parameter PIXEL_WIDTH = 12;
    parameter ADDR_W      = 4;
    parameter NUM_BANKS   = 15;
    parameter SEL_W       = 4;

    reg clk = 1'b0;
    always #5 clk = ~clk;

    reg                           wr_en;
    reg  [SEL_W-1:0]              wr_bank;
    reg  [ADDR_W-1:0]             wr_col;
    reg  [PIXEL_WIDTH-1:0]        wr_data;
    reg  [ADDR_W-1:0]             rd_col;
    reg  [NUM_BANKS*SEL_W-1:0]    rd_bank_sel_flat;
    wire [NUM_BANKS*PIXEL_WIDTH-1:0] tap_out_flat;

    reg [PIXEL_WIDTH-1:0] model   [0:NUM_BANKS*IMG_WIDTH-1];
    reg [PIXEL_WIDTH-1:0] exp_tap [0:NUM_BANKS-1];
    reg [SEL_W-1:0]       sel;
    integer t, bk, c, cyc, errors;

    row_buffer_bank #(
        .IMG_WIDTH(IMG_WIDTH), .PIXEL_WIDTH(PIXEL_WIDTH), .ADDR_W(ADDR_W),
        .NUM_BANKS(NUM_BANKS), .SEL_W(SEL_W)
    ) dut (
        .clk(clk), .wr_en(wr_en), .wr_bank(wr_bank), .wr_col(wr_col),
        .wr_data(wr_data), .rd_col(rd_col),
        .rd_bank_sel_flat(rd_bank_sel_flat), .tap_out_flat(tap_out_flat)
    );

    task do_cycle;
        begin
            for (t = 0; t < NUM_BANKS; t = t + 1) begin
                sel = rd_bank_sel_flat[t*SEL_W +: SEL_W];
                if (wr_en && (wr_bank == sel) && (wr_col == rd_col))
                    exp_tap[t] = wr_data;                       // write-first
                else
                    exp_tap[t] = model[sel*IMG_WIDTH + rd_col];
            end
            if (wr_en) model[wr_bank*IMG_WIDTH + wr_col] = wr_data;
            @(posedge clk); #1;
            // In the real design the select inputs change right after the clock
            // edge (counters update). Scramble them here so a select that is not
            // registered to line up with the RAM read data shows up as a failure.
            rd_col = $random;
            for (t = 0; t < NUM_BANKS; t = t + 1)
                rd_bank_sel_flat[t*SEL_W +: SEL_W] = {$random} % NUM_BANKS;
            #1;
            for (t = 0; t < NUM_BANKS; t = t + 1) begin
                if (tap_out_flat[t*PIXEL_WIDTH +: PIXEL_WIDTH] !== exp_tap[t]) begin
                    errors = errors + 1;
                    if (errors <= 10)
                        $display("FAIL tap %0d: got %h expected %h",
                                 t, tap_out_flat[t*PIXEL_WIDTH +: PIXEL_WIDTH], exp_tap[t]);
                end
            end
            @(negedge clk);
        end
    endtask

    initial begin
        errors = 0;
        wr_en = 0; wr_bank = 0; wr_col = 0; wr_data = 0; rd_col = 0;
        rd_bank_sel_flat = {(NUM_BANKS*SEL_W){1'b0}};
        @(negedge clk);

        // phase 1: write every bank/column; all taps read the bank being written
        for (bk = 0; bk < NUM_BANKS; bk = bk + 1) begin
            for (c = 0; c < IMG_WIDTH; c = c + 1) begin
                wr_en = 1; wr_bank = bk; wr_col = c; wr_data = $random;
                rd_col = c;
                for (t = 0; t < NUM_BANKS; t = t + 1)
                    rd_bank_sel_flat[t*SEL_W +: SEL_W] = bk;
                do_cycle;
            end
        end

        // phase 2: each tap t reads bank (t + shift) mod 15, no writes
        for (cyc = 0; cyc < NUM_BANKS; cyc = cyc + 1) begin
            for (c = 0; c < IMG_WIDTH; c = c + 1) begin
                wr_en = 0; rd_col = c;
                for (t = 0; t < NUM_BANKS; t = t + 1)
                    rd_bank_sel_flat[t*SEL_W +: SEL_W] = (t + cyc) % NUM_BANKS;
                do_cycle;
            end
        end

        // phase 3: random reads with random concurrent writes
        for (cyc = 0; cyc < 30000; cyc = cyc + 1) begin
            wr_en   = $random;
            wr_bank = {$random} % NUM_BANKS;
            wr_col  = $random;
            wr_data = $random;
            rd_col  = $random;
            for (t = 0; t < NUM_BANKS; t = t + 1)
                rd_bank_sel_flat[t*SEL_W +: SEL_W] = {$random} % NUM_BANKS;
            if (cyc % 4 == 0) begin               // force a collision on tap 0
                wr_en = 1;
                rd_col = wr_col;
                rd_bank_sel_flat[0 +: SEL_W] = wr_bank;
            end
            do_cycle;
        end

        if (errors == 0) $display("tb_row_buffer_bank: PASS");
        else             $display("tb_row_buffer_bank: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule