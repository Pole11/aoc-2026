`timescale 1ns/1ps

module top (
    // Inputs
    input wire clk,
    input wire rst,

    input wire [9:0] num,  // inputs are from 0 to 999
    input wire valid,      // num holds a value to be counted
    input wire last,       // num is the last value of the stream

    // Outputs
    output wire ready,      // module accepts new values (and mul is stable)
    output wire [30:0] mul  // product of the three least frequent numbers
);

// States
localparam S_RECEIVE = 1'b0; // counting incoming numbers
localparam S_SCAN    = 1'b1; // scanning the counts to find the minimum

// Internal signals
reg state;
reg [9:0] idx; // scan index over count[]

// Array of registers to count occurrences of each number
reg [31:0] count [0:999]; // 1000 entries of 32 bits numbers
reg [31:0] min_count_1, min_count_2, min_count_3;
reg [9:0] less_frequent_num_1; // smallest frequency number
reg [9:0] less_frequent_num_2; // second smallest frequency number
reg [9:0] less_frequent_num_3; // third smallest frequency number
integer i;

assign ready = !rst && (state == S_RECEIVE);

// A value is accepted when the module is ready and the input is valid
wire accept = ready && valid;

// Count the occurrences of each received number
always @(posedge clk) begin
    if (rst) begin
        for (i = 0; i < 1000; i = i + 1)
            count[i] <= 0;
    end else if (accept) begin
        count[num] <= count[num] + 1;
    end else if (state == S_SCAN && idx == 10'd999) begin
        // Scan finished: clear the counts for the next stream
        for (i = 0; i < 1000; i = i + 1)
            count[i] <= 0;
    end
end

// Control and scan: after the last value, check one count per clock cycle
always @(posedge clk) begin
    if (rst) begin
        state <= S_RECEIVE;
        idx   <= 10'd0;

        less_frequent_num_1 <= 10'd0;
        less_frequent_num_2 <= 10'd0;
        less_frequent_num_3 <= 10'd0;
        min_count_1 <= {32{1'b1}};
        min_count_2 <= {32{1'b1}};
        min_count_3 <= {32{1'b1}};
    end else begin
        case (state)
            S_RECEIVE: begin
                if (accept && last) begin
                    // Start a new scan from a clean state
                    state <= S_SCAN;
                    idx   <= 10'd0;

                    min_count_1 <m= {32{1'b1}};
                    min_count_2 <= {32{1'b1}};
                    min_count_3 <= {32{1'b1}};
                end
            end

            S_SCAN: begin
                // Numbers that never appeared are not candidates
                if (count[idx] != 0) begin
                    if (count[idx] < min_count_1) begin
                        min_count_3 <= min_count_2;
                        min_count_2 <= min_count_1;
                        min_count_1 <= count[idx];

                        less_frequent_num_3 <= less_frequent_num_2;
                        less_frequent_num_2 <= less_frequent_num_1;
                        less_frequent_num_1 <= idx;
                    end else if (count[idx] < min_count_2) begin
                        min_count_3 <= min_count_2;
                        min_count_2 <= count[idx];

                        less_frequent_num_3 <= less_frequent_num_2;
                        less_frequent_num_2 <= idx;
                    end else if (count[idx] < min_count_3) begin
                        min_count_3 <= count[idx];
                        less_frequent_num_3 <= idx;
                    end
                end

                if (idx == 10'd999)
                    state <= S_RECEIVE;
                else
                    idx <= idx + 10'd1;
            end
        endcase
    end
end

assign mul = less_frequent_num_1 * less_frequent_num_2 * less_frequent_num_3;

endmodule
