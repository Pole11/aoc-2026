`timescale 1ns/1ps

module top (
    // Inputs
    input wire clk,
    input wire rst,

    input wire is_tree,
    input wire valid,
    input wire last,

    // Outputs
    output wire ready,
    output reg [31:0] count
);

// States
localparam S_RECEIVE    = 2'b00;
localparam S_GET_SIZE   = 2'b01;
localparam S_COMPUTE    = 2'b10;
localparam S_END        = 2'b11;

// Internal signals
integer i;

reg [1:0] state;
reg [15:0] idx;
reg [15:0] size;
reg forest [0:19999]; // 1 bit per cell (input is 141x141 = 19881)
reg compute_done;

// Compute: (r, c) = first corner, (a, b) = edge to the next corner
// (b rows down, a columns right). With a >= 1 and b >= 0 every square,
// rotated or not, is counted exactly once. b = 0 is the puzzle 1 square.
reg [15:0] r, c, a, b;

// Addresses of the four corners: the edge (a, b) turned by 90 degrees each time
wire [15:0] p0 = r * size + c;
wire [15:0] p1 = (r + b) * size + (c + a);
wire [15:0] p2 = (r + a + b) * size + (c + a - b);
wire [15:0] p3 = (r + a) * size + (c - b);

// The four corners are all trees
wire is_square = forest[p0] && forest[p1] && forest[p2] && forest[p3];

// Done with this a: a bigger b would go off the left (c - b) or bottom (r + a + b) edge
wire last_b = (b == c) || (r + a + b + 1 >= size);

// Done with this corner: it is not a tree, or a bigger a would go off the right or bottom edge
wire last_a = !forest[p0] || (c + a + 1 >= size) || (r + a + 1 >= size);

assign ready = !rst && (state == S_RECEIVE);

// A value is accepted when the module is ready and the input is valid
wire accept = ready && valid;

always @(posedge clk) begin
    if (rst) begin
        idx <= 16'd0;
    end else begin
        if (accept) begin
            // Scanning
            if (is_tree) begin
                forest[idx] <= 1;
            end else begin
                forest[idx] <= 0;
            end
            idx <= idx + 1;
        end else if (compute_done) begin
            idx <= 16'd0;
        end
    end
end

always @(posedge clk) begin
    if (rst) begin
        state <= S_RECEIVE;
        compute_done <= 1'b0;
        size <= 16'd0;
        r <= 16'd0;
        c <= 16'd0;
        a <= 16'd1;
        b <= 16'd0; // b=0 is the puzzle 1 square

    end else begin
        compute_done <= 1'b0; // it is a one cycle pulse

        case (state)
            S_RECEIVE: begin
                if (accept && last) begin
                    // Start a new compute from a clean state
                    state <= S_GET_SIZE;
                end
            end

            S_GET_SIZE: begin
                if (size * size >= idx) begin
                    // size now holds sqrt(idx): start from the top-left corner
                    state <= S_COMPUTE;
                    r <= 16'd0;
                    c <= 16'd0;
                    a <= 16'd1;
                    b <= 16'd0;
                end else begin
                    size <= size + 1;
                end
            end

            S_COMPUTE: begin
                if (!last_b && forest[p0]) begin
                    b <= b + 1; // tilt the edge one more step
                end else if (!last_a) begin
                    // longer edge: start again from b = 0
                    b <= 16'd0;
                    a <= a + 1;
                end else begin
                    // new corner: reset a to 1 and b to 0
                    a <= 16'd1;
                    b <= 16'd0;
                    if (c + 2 < size) begin // a square needs at least one free column to its right, so the last column that can be a corner is size - 2
                        c <= c + 1; // next column
                    end else begin
                        c <= 16'd0;
                        if (r + 2 < size)
                            r <= r + 1; // next row
                        else
                            state <= S_END; // whole grid checked
                    end
                end
            end

            S_END: begin
                state <= S_RECEIVE;
                size <= 16'd0;
                compute_done <= 1'b1;
            end
        endcase
    end
end

always @(posedge clk) begin
    if (rst) begin
        count <= 32'd0;
    end else begin
        if (state == S_GET_SIZE)
            count <= 32'd0;              // new stream: start counting from 0
        else if (state == S_COMPUTE && is_square)
            count <= count + 1;
    end
end


endmodule
