`timescale 1ns/1ps
module PE_tb;
    // === Testbench Signals ===
    reg Clk;
    reg reset;
    reg load_phase;
    reg signed[7:0] weight_in;
    reg signed[7:0] activ_in;
    reg signed[31:0] psum_in;

    // === Outputs from PE ===
    wire signed[7:0] weight_out;
    wire signed[7:0] activ_out;
    wire signed[31:0] psum_out;

    // === Error Count
    integer errors = 0;

    // === Instantiate DUT ===
    PE testPE(
        .Clk(Clk),
        .reset(reset),
        .load_phase(load_phase),
        .weight_in(weight_in),
        .activ_in(activ_in),
        .psum_in(psum_in),
        .weight_out(weight_out),
        .activ_out(activ_out),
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
    task load_weight(input signed[7:0] w);
        begin
            @(negedge Clk);
            load_phase = 1;
            weight_in = w;
            @(negedge Clk);
            load_phase = 0;
        end
    endtask

    // === Compute and Check ===
    task compute_and_check(
    input signed[7:0] a,
    input signed[31:0] p,
    input signed[31:0] expected
    );
        begin
            @(negedge Clk);
            activ_in = a;
            psum_in = p;
            @(negedge Clk);
            if(psum_out != expected) begin
                errors = errors+1;
                $display("FAIL: a=%0d p=%0d -> psum_out=%0d, expected %0d", a, p, psum_out, expected);
            end else begin
                $display("PASS: a=%0d p=%0d -> psum_out=%0d", a, p, psum_out);
            end
        end
    endtask

    // === Test Sequence ===
    initial begin
        Clk = 0;
        do_reset;

        //Test 1
        load_weight(3);
        compute_and_check(4, 10, 22); //3*4 + 10 

        //Test 2 (negative)
        load_weight(-5);
        compute_and_check(7, 100, 65); //-5 * 7 + 100

        //Test 3 (zero weight)
        load_weight(0);
        compute_and_check(50, -7, -7);

        //Test 4 (extremes)
        load_weight(127);
        compute_and_check(-128, 0, -16256);

        //Test 5 (keep weight test)
        load_weight(3);
        compute_and_check(4, 10, 22);
        compute_and_check(5, 10, 25); //3*5+10
        compute_and_check(6, 10, 28); //3*6+10

        //Test 6 (reset test)
        load_weight(3);
        compute_and_check(4, 10, 22);
        do_reset();
        compute_and_check(6, 0, 0);// 0*6 + 0

        if (errors == 0) $display("\nAll tests passed!");
        else             $display("\n%0d test(s) FAILED", errors);
        $finish;

        
    end
endmodule