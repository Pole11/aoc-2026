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
    output wire [31:0] res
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
reg forest [0:4999]; // 5000 entries of 1 bit
reg compute_done;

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

    end else begin
        case (state)
            S_RECEIVE: begin
                if (accept && last) begin
                    // Start a new compute from a clean state
                    state <= S_GET_SIZE;
                end
            end

            S_GET_SIZE: begin
                if (size * size >= idx)
                    state <= S_COMPUTE;      // size now holds sqrt(idx)
                else
                    size <= size + 1;
            end

            S_COMPUTE: begin
                
            end

            S_END: begin
                state <= S_RECEIVE;
                size <= 16'd0;
                compute_done <= 1'b1;
            end
        endcase
    end
end


endmodule
