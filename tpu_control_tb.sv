`timescale 1ns/1ps
module tpu_control_tb;
//not using pass fail for this testbench just checking signals through waveform.
    // === Testbench Signals ===
    reg Clk;
    reg reset;
    reg start;

    // === Outputs ===
    wire done, load_phase, acc_wri_en, feedback_en;
    wire [1:0] cycle_count, i, j, k;

    // === Error Count ===
    integer errors = 0;

    // === Waveform Dump ===
    initial begin
        $dumpfile("tpu_control.vcd");
        $dumpvars(0, tpu_control_tb);
    end

    // === Instantiate DUT ===
    tpu_control testTPUControl(
        .Clk(Clk),
        .reset(reset),
        .start(start),
        .done(done),
        .load_phase(load_phase),
        .acc_wri_en(acc_wri_en),
        .feedback_en(feedback_en),
        .cycle_count(cycle_count),
        .i(i),
        .j(j),
        .k(k)
    );

    // === Clock ===
    always begin
        #5 Clk = ~Clk;
    end

    // === Start task ===
    task start_tpu;
        begin
            @(negedge Clk);
            reset = 1;
            @(posedge Clk);
            @(posedge Clk);
            @(posedge Clk);
            @(posedge Clk);
            @(negedge Clk);
            reset = 0;
            start = 1;
        end
    endtask

    // === Sequence ===
    initial begin
        Clk = 0;
        start_tpu;
        #20000;
        $finish;
    end
endmodule