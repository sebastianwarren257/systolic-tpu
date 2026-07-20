`timescale 1ns/1ps
module skew_feeder_tb;
    // === Testbench Signals ===
    reg Clk;
    reg reset;
    reg signed [3:0][7:0] signal_in;

    // === Outputs ===
    wire signed[3:0][7:0] signal_out;

    // === Error Count ===
    integer errors = 0;

    // === Waveform Dump ===
    initial begin
        $dumpfile("skew_feeder.vcd");
        $dumpvars(0, skew_feeder_tb);
    end

    // === Instantiate DUT ===
    skew_feeder testFeeder(
        .Clk(Clk),
        .reset(reset),
        .signal_in(signal_in),
        .signal_out(signal_out)
    );

    // === Clock ===
    always begin
        #5 Clk = ~Clk;
    end

    // === Reset Task ===
    task do_reset;
        begin
            reset = 1;
            @(posedge Clk);
        end
    endtask

    // === Skew Enter and Check Task ===
    integer i;
    integer cycle_errors;
    task check_skew(
        input signed [3:0][7:0] in,
        input signed [3:0][7:0] expected
    );
        begin
            @(negedge Clk);
            reset = 0;
            signal_in = in;
            cycle_errors = 0;
            #1
            for(i=0; i<4; i++) begin
                if(signal_out[i] !== expected[i]) begin
                    errors = errors + 1;
                    cycle_errors  = cycle_errors + 1;
                end
            end
            if (cycle_errors == 0) begin
                    $display("PASS | signal_out = [%0d %0d %0d %0d]",
                            signal_out[0], signal_out[1], signal_out[2], signal_out[3]);
                end else begin
                    $display("FAIL | weight_out = [%0d %0d %0d %0d]  expected = [%0d %0d %0d %0d]",
                            signal_out[0], signal_out[1], signal_out[2], signal_out[3],
                            expected[0], expected[1], expected[2], expected[3]);
                end
            @(posedge Clk);
        end
    endtask

    // === Test Sequence ===
    initial begin
        Clk = 0;
        do_reset;
        check_skew({8'sd3, 8'sd2, 8'sd1, 8'sd0}, {8'sd0, 8'sd0, 8'sd0, 8'sd0});
        check_skew({8'sd8, 8'sd7, 8'sd6, 8'sd5}, {8'sd0, 8'sd0, 8'sd1, 8'sd5});
        check_skew({8'sd12, 8'sd11, 8'sd10, 8'sd9}, {8'sd0, 8'sd2, 8'sd6, 8'sd9});
        check_skew({8'sd16, 8'sd15, 8'sd14, 8'sd13}, {8'sd3, 8'sd7, 8'sd10, 8'sd13});
        check_skew({8'sd0, 8'sd0, 8'sd0, 8'sd0}, {8'sd8, 8'sd11, 8'sd14, 8'sd0});
        check_skew({8'sd0, 8'sd0, 8'sd0, 8'sd0}, {8'sd12, 8'sd15, 8'sd0, 8'sd0});
        check_skew({8'sd0, 8'sd0, 8'sd0, 8'sd0}, {8'sd16, 8'sd0, 8'sd0, 8'sd0});
        if (errors == 0) $display("\nAll tests passed!");
        else             $display("\n%0d test(s) FAILED", errors);
        $finish;
    end
endmodule