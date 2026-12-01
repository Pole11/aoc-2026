`timescale 1ns/1ps

module tb_top;

// Testbench signals and variables

integer fd;
integer value;
integer result;

// Inputs
reg tb_clk;
reg tb_rst;
reg [9:0] tb_num;

// Outputs
wire [27:0] tb_mul;

// Device Under Test (DUT)
top uut (
    // Connect inputs
    .clk(tb_clk),
    .rst(tb_rst),

    .num(tb_num),

    // Connect outputs
    .mul(tb_mul)
);

// Clock generation: 100 MHz
initial tb_clk = 0;
always #5 tb_clk = ~tb_clk;

// Send a number for one clock cycle
task send_num(input [9:0] value);
begin
    @(negedge tb_clk);
    tb_num = value;
    @(negedge tb_clk);
end
endtask

// Simulation
initial begin
    // Initialize inputs
    tb_rst = 1;
    tb_num = 0;

    // Hold reset for 2 clock cycles
    repeat (2) @(negedge tb_clk);

    tb_rst = 0;    

    // Read numbers from input.txt and send them to the DUT
    fd = $fopen("input.txt", "r");

    if (fd == 0) begin
        $display("ERROR: Cannot open input.txt");
        $finish;
    end

    while (!$feof(fd)) begin
        result = $fscanf(fd, "%d\n", value);

        if (result == 1) begin
            send_num(value);
        end
    end

    $fclose(fd);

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