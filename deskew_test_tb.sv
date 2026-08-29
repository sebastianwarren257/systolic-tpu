`timescale 1ns/1ps
module deskew_test_tb;
    // === Testbench Signals ===
    reg Clk;
    reg reset;
    reg signed [3:0][31:0] psum_signal_out;

    // === Outputs ===
    wire signed [3:0][31:0] accumulator_in; 

    // === Error Count ===
    integer errors = 0;

    wire signed [31:0] out0, out1, out2, out3;
    assign out0 = accumulator_in[0];
    assign out1 = accumulator_in[1];
    assign out2 = accumulator_in[2];
    assign out3 = accumulator_in[3];

    // === Waveform Dump ===
    initial begin
        $dumpfile("deskew_test.vcd");
        $dumpvars(0, deskew_test_tb);
    end

    // === Instantiate DUT ===
    deskew_test deskew(
        .Clk(Clk),
        .reset(reset),
        .psum_signal_out(psum_signal_out),
        .accumulator_in(accumulator_in)
    );

    // === Clock ===
    always begin
        #5 Clk = ~Clk;
    end

    task feed(input signed [3:0][31:0] in);
        @(negedge Clk);
        psum_signal_out = in;
    endtask

     // === Test Sequence ===
    initial begin
        Clk = 0;
        $monitor("t=%0t out=[%0d %0d %0d %0d]", $time, out0, out1, out2, out3);
        reset = 1;
        @(negedge Clk);
        @(negedge Clk);
        reset = 0;
        feed({32'sd0,32'sd0,32'sd0,32'sd100});
        feed({32'sd0,32'sd0,32'sd200,32'sd100});
        feed({32'sd0,32'sd300,32'sd200,32'sd100});
        feed({32'sd400,32'sd300,32'sd200,32'sd100});
        @(negedge Clk);
        @(negedge Clk);
        @(negedge Clk);
        @(negedge Clk);
        $finish;
    end

    // === Timeout Check ===
    initial begin
        #500000;   
        $display("TIMEOUT - done never asserted");
        $finish;
    end
endmodule