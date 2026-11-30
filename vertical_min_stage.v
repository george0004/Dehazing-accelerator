// vertical_min_stage.v
// Row-direction half of the separable 15x15 minimum filter, with reflect
// padding at the top/bottom frame edges.
//
// Streaming contract:
//   * pixel_in_valid high for each pixel of a frame, raster order (gaps are
//     allowed, e.g. horizontal blanking; order is what matters).
//   * After the last pixel, the module free-runs RADIUS (=7) extra row-times
//     (drain) to emit the last 7 output rows. Upstream must stay idle
//     during the drain: 7 x IMG_WIDTH clocks. 1080p video has 45 blanking
//     lines, so this fits. The counters return to 0 at the end of the drain.
//   * col_min_valid marks valid output samples (same raster order).

module vertical_min_stage #(
    parameter IMG_WIDTH   = 1920,
    parameter IMG_HEIGHT  = 1080,
    parameter PIXEL_WIDTH = 12
)(
    input                    clk,
    input                    rst_n,
    input  [PIXEL_WIDTH-1:0] pixel_in,
    input                    pixel_in_valid,
    output [PIXEL_WIDTH-1:0] col_min_out,
    output                   col_min_valid
);

    localparam RADIUS     = 7;
    localparam NUM_BANKS  = 15;
    localparam CNT_W      = 11;            // counts to 2047 max
    localparam TOTAL_ROWS = IMG_HEIGHT + RADIUS;

    reg [CNT_W-1:0] row_cnt;
    reg [CNT_W-1:0] col_cnt;

    wire draining  = (row_cnt >= IMG_HEIGHT);
    wire advance   = pixel_in_valid | draining;
    wire col_end   = (col_cnt == IMG_WIDTH-1);
    wire last_step = col_end && (row_cnt == TOTAL_ROWS-1);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            row_cnt <= {CNT_W{1'b0}};
            col_cnt <= {CNT_W{1'b0}};
        end else if (advance) begin
            if (col_end) begin
                col_cnt <= {CNT_W{1'b0}};
                if (last_step) row_cnt <= {CNT_W{1'b0}};
                else           row_cnt <= row_cnt + 1'b1;
            end else begin
                col_cnt <= col_cnt + 1'b1;
            end
        end
    end

    // ---------------- write side ----------------
    wire       wr_en   = pixel_in_valid && (row_cnt < IMG_HEIGHT);
    wire [3:0] wr_bank = row_cnt % NUM_BANKS;

    // ---------------- read side ----------------
    wire             out_valid_c = advance && (row_cnt >= RADIUS);
    wire [CNT_W-1:0] out_row_c   = row_cnt - RADIUS;

    wire [NUM_BANKS*4-1:0] rd_bank_sel_flat;

    genvar g;
    generate
        for (g = 0; g < NUM_BANKS; g = g + 1) begin : TAPS
            wire signed [12:0] global_row = $signed({2'b00, out_row_c}) - RADIUS + g;
            wire        [12:0] refl;
            reflect_index #(.N(IMG_HEIGHT), .IDX_WIDTH(13)) u_reflect (
                .idx_in  (global_row),
                .idx_out (refl)
            );
            assign rd_bank_sel_flat[g*4 +: 4] = refl % NUM_BANKS;
        end
    endgenerate

    wire [NUM_BANKS*PIXEL_WIDTH-1:0] tap_out_flat;

    row_buffer_bank #(
        .IMG_WIDTH   (IMG_WIDTH),
        .PIXEL_WIDTH (PIXEL_WIDTH),
        .ADDR_W      (CNT_W),
        .NUM_BANKS   (NUM_BANKS),
        .SEL_W       (4)
    ) u_bank (
        .clk              (clk),
        .wr_en            (wr_en),
        .wr_bank          (wr_bank),
        .wr_col           (col_cnt),
        .wr_data          (pixel_in),
        .rd_col           (col_cnt),
        .rd_bank_sel_flat (rd_bank_sel_flat),
        .tap_out_flat     (tap_out_flat)
    );

    // valid flag delayed 1 clock to match the RAM read latency
    reg out_valid_d1;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) out_valid_d1 <= 1'b0;
        else        out_valid_d1 <= out_valid_c;
    end

    // 15 taps + 1 pad (all ones) into the 16-input min tree
    wire [16*PIXEL_WIDTH-1:0] tree_in;
    genvar p;
    generate
        for (p = 0; p < NUM_BANKS; p = p + 1) begin : PACK
            assign tree_in[(16-p)*PIXEL_WIDTH-1 -: PIXEL_WIDTH] =
                   tap_out_flat[p*PIXEL_WIDTH +: PIXEL_WIDTH];
        end
    endgenerate
    assign tree_in[PIXEL_WIDTH-1:0] = {PIXEL_WIDTH{1'b1}};

    min_tree16 #(.WIDTH(PIXEL_WIDTH)) u_tree (
        .in_flat (tree_in),
        .min_out (col_min_out)
    );

    assign col_min_valid = out_valid_d1;

endmodule