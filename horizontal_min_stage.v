// horizontal_min_stage.v
// Column-direction half of the separable 15x15 minimum filter, with reflect
// padding at the left/right frame edges.
//
// A 15-deep shift register holds the 15 most recent input samples (newest at
// index 0). The output centre sits 7 samples behind the newest. For centre
// column c and tap offset d (-7..+7) the reflected column is rc, and the
// sample for it sits (c + 7 - rc) positions back from the newest, always in
// 0..14, so one 15:1 select per tap covers interior and edge cases alike.
// This works because the vertical stage delivers rows back to back, so the
// shift register naturally contains the right neighbours.
//
// After the last input sample the stage shifts 7 extra times on its own
// (flush) to emit the last 7 columns of the last row.

module horizontal_min_stage #(
    parameter IMG_WIDTH   = 1920,
    parameter IMG_HEIGHT  = 1080,
    parameter PIXEL_WIDTH = 12
)(
    input                         clk,
    input                         rst_n,
    input  [PIXEL_WIDTH-1:0]      din,
    input                         din_valid,
    output reg [PIXEL_WIDTH-1:0]  dout,
    output reg                    dout_valid,
    output reg [10:0]             dout_row,
    output reg [10:0]             dout_col
);

    localparam RADIUS = 7;
    localparam WIN    = 15;
    localparam TOTAL  = IMG_WIDTH * IMG_HEIGHT;

    reg [23:0]                n;          // shift steps within the frame
    reg [WIN*PIXEL_WIDTH-1:0] sr;         // sr[0 +: W] = newest
    reg                       sr_valid;
    reg [10:0]                ccol, crow; // centre position of data in sr

    wire flushing = (n >= TOTAL);
    wire step     = din_valid | flushing;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            n        <= 24'd0;
            sr       <= {(WIN*PIXEL_WIDTH){1'b0}};
            sr_valid <= 1'b0;
            ccol     <= 11'd0;
            crow     <= 11'd0;
        end else begin
            sr_valid <= 1'b0;
            if (step) begin
                sr <= {sr[(WIN-1)*PIXEL_WIDTH-1:0],
                       (flushing ? {PIXEL_WIDTH{1'b0}} : din)};
                if (n >= RADIUS) begin
                    sr_valid <= 1'b1;
                    if (n == RADIUS) begin
                        ccol <= 11'd0;
                        crow <= 11'd0;
                    end else if (ccol == IMG_WIDTH-1) begin
                        ccol <= 11'd0;
                        crow <= crow + 1'b1;
                    end else begin
                        ccol <= ccol + 1'b1;
                    end
                end
                if (n == TOTAL + RADIUS - 1) n <= 24'd0;
                else                         n <= n + 1'b1;
            end
        end
    end

    // ---------------- window taps with reflect ----------------
    wire [16*PIXEL_WIDTH-1:0] tree_in;

    genvar k;
    generate
        for (k = 0; k < WIN; k = k + 1) begin : HTAP
            wire signed [12:0] cs = $signed({2'b00, ccol}) + (k - RADIUS);
            wire        [12:0] rc;
            reflect_index #(.N(IMG_WIDTH), .IDX_WIDTH(13)) u_reflect (
                .idx_in  (cs),
                .idx_out (rc)
            );
            wire [3:0] back = ccol + RADIUS - rc;
            assign tree_in[(16-k)*PIXEL_WIDTH-1 -: PIXEL_WIDTH] =
                   sr[back*PIXEL_WIDTH +: PIXEL_WIDTH];
        end
    endgenerate
    assign tree_in[PIXEL_WIDTH-1:0] = {PIXEL_WIDTH{1'b1}};

    wire [PIXEL_WIDTH-1:0] tree_out;
    min_tree16 #(.WIDTH(PIXEL_WIDTH)) u_tree (
        .in_flat (tree_in),
        .min_out (tree_out)
    );

    // output register
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            dout       <= {PIXEL_WIDTH{1'b0}};
            dout_valid <= 1'b0;
            dout_row   <= 11'd0;
            dout_col   <= 11'd0;
        end else begin
            dout_valid <= sr_valid;
            if (sr_valid) begin
                dout     <= tree_out;
                dout_row <= crow;
                dout_col <= ccol;
            end
        end
    end

endmodule