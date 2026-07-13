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
            cyc = 1;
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
    integer k;
    integer cyc = 1;
    integer cycle_errors;
    task compute(
    input signed[3:0][7:0] a,
    input signed[3:0][31:0] p,
    input signed[3:0][31:0] expected
    );
        begin
            @(negedge Clk);
            load_phase = 0;
            activ_in = a;
            psum_in = p;
            cycle_errors = 0;
            for (k = 0; k < 4; k = k + 1) begin
                if (psum_out[k] !== expected[k]) begin
                    errors        = errors + 1;
                    cycle_errors  = cycle_errors + 1;
                end
            end

            if (cycle_errors == 0) begin
                $display("PASS  cyc %0d | psum_out = [%0d %0d %0d %0d]",
                        cyc, psum_out[0], psum_out[1], psum_out[2], psum_out[3]);
            end else begin
                $display("FAIL  cyc %0d | psum_out = [%0d %0d %0d %0d]  expected = [%0d %0d %0d %0d]",
                        cyc,
                        psum_out[0], psum_out[1], psum_out[2], psum_out[3],
                        expected[0], expected[1], expected[2], expected[3]);
            end
            cyc = cyc + 1;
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
        compute({8'sd0, 8'sd0, 8'sd0, 8'sd1},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd0, 32'sd0, 32'sd0, 32'sd0});
        compute({8'sd0, 8'sd0, 8'sd5, 8'sd2},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd0, 32'sd0, 32'sd0, 32'sd0});
        compute({8'sd0, 8'sd9, 8'sd6, 8'sd3},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd0, 32'sd0, 32'sd0, 32'sd0});
        compute({8'sd13, 8'sd10, 8'sd7, 8'sd4},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd0, 32'sd0, 32'sd0, 32'sd0});
        compute({8'sd14, 8'sd11, 8'sd8, 8'sd0},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd0, 32'sd0, 32'sd0, 32'sd1});
        compute({8'sd15, 8'sd12, 8'sd0, 8'sd0},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd0, 32'sd0, 32'sd5, 32'sd2});
        compute({8'sd16, 8'sd0, 8'sd0, 8'sd0},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd0, 32'sd9, 32'sd6, 32'sd3});
        compute({8'sd0, 8'sd0, 8'sd0, 8'sd0},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd13, 32'sd10, 32'sd7, 32'sd4});
        compute({8'sd0, 8'sd0, 8'sd0, 8'sd0},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd14, 32'sd11, 32'sd8, 32'sd0});
        compute({8'sd0, 8'sd0, 8'sd0, 8'sd0},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd15, 32'sd12, 32'sd0, 32'sd0});
        compute({8'sd0, 8'sd0, 8'sd0, 8'sd0},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd16, 32'sd0, 32'sd0, 32'sd0});

        do_reset;
        //Test 2 //1-16 * 1-16
        load_weight({8'sd16, 8'sd12, 8'sd8, 8'sd4});
        load_weight({8'sd15, 8'sd11, 8'sd7, 8'sd3});
        load_weight({8'sd14, 8'sd10, 8'sd6, 8'sd2});
        load_weight({8'sd13, 8'sd9, 8'sd5, 8'sd1});
        compute({8'sd0, 8'sd0, 8'sd0, 8'sd1},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd0, 32'sd0, 32'sd0, 32'sd0});
        compute({8'sd0, 8'sd0, 8'sd2, 8'sd5},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd0, 32'sd0, 32'sd0, 32'sd0});
        compute({8'sd0, 8'sd3, 8'sd6, 8'sd9},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd0, 32'sd0, 32'sd0, 32'sd0});
        compute({8'sd4, 8'sd7, 8'sd10, 8'sd13},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd0, 32'sd0, 32'sd0, 32'sd0});
        compute({8'sd8, 8'sd11, 8'sd14, 8'sd0},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd0, 32'sd0, 32'sd0, 32'sd90});
        compute({8'sd12, 8'sd15, 8'sd0, 8'sd0},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd0, 32'sd0, 32'sd100, 32'sd202});
        compute({8'sd16, 8'sd0, 8'sd0, 8'sd0},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd0, 32'sd110, 32'sd228, 32'sd314});
        compute({8'sd0, 8'sd0, 8'sd0, 8'sd0},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd120, 32'sd254, 32'sd356, 32'sd426});
        compute({8'sd0, 8'sd0, 8'sd0, 8'sd0},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd280, 32'sd398, 32'sd484, 32'sd0});
        compute({8'sd0, 8'sd0, 8'sd0, 8'sd0},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd440, 32'sd542, 32'sd0, 32'sd0});
        compute({8'sd0, 8'sd0, 8'sd0, 8'sd0},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd600, 32'sd0, 32'sd0, 32'sd0});

        do_reset;
        //Test 3 // 1-16 (2 6 10 14 all negative)  1-16(1 6 11 16 all negative)
        load_weight({8'sd16, 8'sd12, 8'sd8, 8'sd4});
        load_weight({8'sd15, 8'sd11, 8'sd7, 8'sd3});
        load_weight({-8'sd14, -8'sd10, -8'sd6, -8'sd2});
        load_weight({8'sd13, 8'sd9, 8'sd5, 8'sd1});
        compute({8'sd0, 8'sd0, 8'sd0, -8'sd1},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd0, 32'sd0, 32'sd0, 32'sd0});
        compute({8'sd0, 8'sd0, 8'sd2, 8'sd5},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd0, 32'sd0, 32'sd0, 32'sd0});
        compute({8'sd0, 8'sd3, -8'sd6, 8'sd9},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd0, 32'sd0, 32'sd0, 32'sd0});
        compute({8'sd4, 8'sd7, 8'sd10, 8'sd13},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd0, 32'sd0, 32'sd0, 32'sd0});
        compute({8'sd8, -8'sd11, 8'sd14, 8'sd0},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd0, 32'sd0, 32'sd0, 32'sd88});
        compute({8'sd12, 8'sd15, 8'sd0, 8'sd0},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd0, 32'sd0, -32'sd96, 32'sd142});
        compute({-8'sd16, 8'sd0, 8'sd0, 8'sd0},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd0, 32'sd104, -32'sd156, 32'sd116});
        compute({8'sd0, 8'sd0, 8'sd0, 8'sd0},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd112, 32'sd170, -32'sd136, 32'sd10});
        compute({8'sd0, 8'sd0, 8'sd0, 8'sd0},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd184, 32'sd156, -32'sd36, 32'sd0});
        compute({8'sd0, 8'sd0, 8'sd0, 8'sd0},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd176, 32'sd62, 32'sd0, 32'sd0});
        compute({8'sd0, 8'sd0, 8'sd0, 8'sd0},{32'sd0, 32'sd0, 32'sd0, 32'sd0}, {32'sd88, 32'sd0, 32'sd0, 32'sd0});

        if (errors == 0) $display("\nAll tests passed!");
        else             $display("\n%0d test(s) FAILED", errors);
        $finish;
    end
endmodule


