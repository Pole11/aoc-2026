`timescale 1ns/1ps

module tb_top;

// For Testbench signals and variables
integer fd;
integer value, next_value;
integer result, next_result;

// Inputs
reg tb_clk;
reg tb_rst;
reg [9:0] tb_num;
reg tb_valid;
reg tb_last;

// Outputs
wire tb_ready;
wire [30:0] tb_mul;

// Device Under Test (DUT)
top uut (
    // Connect inputs
    .clk(tb_clk),
    .rst(tb_rst),

    .num(tb_num),
    .valid(tb_valid),
    .last(tb_last),

    // Connect outputs
    .ready(tb_ready),
    .mul(tb_mul)
);

// Clock generation: 100 MHz
initial tb_clk = 0;
always #5 tb_clk = ~tb_clk;

// Send a number: drive it on a negedge when the DUT is ready,
// the DUT accepts it on the following posedge
task send_num(input [9:0] v, input is_last);
begin
    @(negedge tb_clk);
    while (!tb_ready) @(negedge tb_clk);

    tb_num   = v;
    tb_valid = 1;
    tb_last  = is_last;
end
endtask

// Simulation
initial begin
    // Initialize inputs
    tb_rst   = 1;
    tb_num   = 0;
    tb_valid = 0;
    tb_last  = 0;

    // Hold reset for 2 clock cycles
    repeat (2) @(negedge tb_clk);
    tb_rst = 0;

    // Read numbers from input.txt and send them to the DUT
    fd = $fopen("input.txt", "r");

    if (fd == 0) begin
        $display("ERROR: Cannot open input.txt");
        $finish;
    end

    // Read one value ahead, so we know which one is the last
    result = $fscanf(fd, "%d\n", value);

    while (result == 1) begin
        next_result = $fscanf(fd, "%d\n", next_value);
        send_num(value, next_result != 1);

        value  = next_value;
        result = next_result;
    end

    $fclose(fd);

    // Stop driving after the last value has been accepted
    @(negedge tb_clk);
    tb_valid = 0;
    tb_last  = 0;

    // ready drops during the scan and rises again when the result is stable
    wait (!tb_ready);
    wait (tb_ready);
    @(negedge tb_clk);

    // Display results
    $display("Simulation results: %0d", tb_mul);

    // Finish simulation
    #100;
    $finish;
end

// Waveform generation
initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, tb_top);
end

// Monitor signals
// initial begin
//     $monitor(
//         "Time=%0t | rst=%b | num=%0d | mul=%0d",
//         $time,
//         tb_rst,
//         tb_num,
//         tb_mul
//     );
// end

endmodule
