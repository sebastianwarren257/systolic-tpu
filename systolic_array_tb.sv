`timescale 1ns/1ps
module systolic_array_tb;
    // === Testbench Signals ===
    reg Clk;
    reg reset;
    reg load_phase;
    reg signed[3:0][7:0] weight_in;
    reg signed[3:0][7:0] activ_in;
    reg signed[3:0][31:0] psum_in;

    // === Outputs from PE ===
    wire signed[3:0][31:0] psum_out;

    // === Error Count ===
    integer errors = 0;

    // === Waveform Dump ===
    initial begin
        $dumpfile("systolic.vcd");
        $dumpvars(0, systolic_array_tb);
    end

    // === Instantiate DUT ===
    systolic_array testArray(
        .Clk(Clk),
        .reset(reset),
        .load_phase(load_phase),
        .weight_in(weight_in),
        .activ_in(activ_in),
        .psum_in(psum_in),
        .psum_out(psum_out)
    );

    // === Clock ===
    always begin
        #5 Clk = ~Clk;
    end

    // === Reset Task ===
    task do_reset;
        begin
            reset = 1;
            load_phase = 0;
            weight_in = 0;
            activ_in = 0;
            psum_in = 0;
            @(posedge Clk);
            @(posedge Clk);
            reset = 0;
        end
    endtask

    // === Load Weight Task ===
    task load_weight(input signed[3:0][7:0] w);
        begin
            @(negedge Clk);
            load_phase = 1;
            weight_in = w;
        end
    endtask

    // === Push activation and Partial sum ===
    task compute(
    input signed[3:0][7:0] a,
    input signed[3:0][31:0] p
    );
        begin
            load_phase = 0;
            @(negedge Clk);
            activ_in = a;
            psum_in = p;
        end
    endtask

    integer k;
    // === Run through rest of array ===
    task run_to_end(
    input signed[3:0][31:0] expected
    );
        begin
            @(negedge Clk);
            @(negedge Clk);
            @(negedge Clk);
            @(negedge Clk);
            @(negedge Clk);
            @(negedge Clk);
            @(negedge Clk);
            for (k = 0; k < 4; k = k + 1) begin
            if (psum_out[k] !== expected[k]) begin
                errors = errors + 1;
                    $display("FAIL: col %0d -> psum_out=%0d, expected=%0d",
                            k, psum_out[k], expected[k]);
                end else begin
                    $display("PASS: col %0d -> psum_out=%0d", k, psum_out[k]);
                end
            end
        end
    endtask

    // === Test Sequence ===
    initial begin
        Clk = 0;
        do_reset;

        //Test 1 //Identity Matrix X Matrix 1-16
        load_weight({8'sd1, 8'sd0, 8'sd0, 8'sd0});
        load_weight({8'sd0, 8'sd1, 8'sd0, 8'sd0});
        load_weight({8'sd0, 8'sd0, 8'sd1, 8'sd0});
        load_weight({8'sd0, 8'sd0, 8'sd0, 8'sd1});
        compute({8'sd1, 8'sd2, 8'sd3, 8'sd4},{8'sd0, 8'sd0, 8'sd0, 8'sd0});
        compute({8'sd5, 8'sd6, 8'sd7, 8'sd8},{8'sd0, 8'sd0, 8'sd0, 8'sd0});
        compute({8'sd9, 8'sd10, 8'sd11, 8'sd12},{8'sd0, 8'sd0, 8'sd0, 8'sd0});
        compute({8'sd13, 8'sd14, 8'sd15, 8'sd16},{8'sd0, 8'sd0, 8'sd0, 8'sd0});
        run_to_end({8'sd13, 8'sd14, 8'sd15, 8'sd16});

        if (errors == 0) $display("\nAll tests passed!");
        else             $display("\n%0d test(s) FAILED", errors);
        $finish;
    end
endmodule;


