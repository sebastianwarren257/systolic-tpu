`timescale 1ns/1ps
module tpu_top_tb;
    // === Testbench Signals ===
    reg Clk;
    reg reset;
    reg start;
    reg signed [31:0] weight_data; 
    reg [5:0] weight_addr; 
    reg weight_en;
    reg signed [31:0] activ_data;
    reg [5:0] activ_addr;
    reg activ_en;
    reg [5:0] result_addr;

    // === Outputs ===
    wire done;
    wire signed [31:0] result_data;

    // === Error Count ===
    integer errors = 0;

    // === Waveform Dump ===
    initial begin
        $dumpfile("tpu_top.vcd");
        $dumpvars(0, tpu_top_tb);
    end

    // === Instantiate DUT ===
    tpu_top TPU(
        .Clk(Clk),
        .reset(reset),
        .start(start),
        .done(done),
        .weight_data(weight_data),
        .weight_addr(weight_addr),
        .weight_en(weight_en),
        .activ_data(activ_data),
        .activ_addr(activ_addr),
        .activ_en(activ_en),
        .result_addr(result_addr),
        .result_data(result_data)
    );

    // === Clock ===
    always begin
        #5 Clk = ~Clk;
    end

    task do_reset;
        begin
            reset = 1;
            start = 0;
            weight_data = 0;
            weight_addr = 0;
            weight_en = 0;
            activ_data = 0;
            activ_addr = 0;
            activ_en = 0;
            result_addr = 0;
        end
    endtask

    task write_weight_word(
        input [5:0]addr,
        input [31:0]data
    );
        begin
            @(negedge Clk);
            weight_addr = addr;
            weight_data = data;
            weight_en = 1;
            @(negedge Clk);
            weight_en = 0;
        end
    endtask

    task write_activ_word(
        input [5:0]addr,
        input [31:0]data
    );
        begin
            @(negedge Clk);
            activ_addr = addr;
            activ_data = data;
            activ_en = 1;
            @(negedge Clk);
            activ_en = 0;
        end
    endtask

    task load_weight_matrix;
        integer k;
        begin
            for (k = 0; k < 64; k = k + 1) begin
                write_matrix_word({8'd1, 8'd1, 8'd1, 8'd1},k);
            end
        end
    endtask

    task load_activ_matrix;
        integer k;
        begin
            for (k = 0; k < 64; k = k + 1) begin
                write_activ_word({8'(k*4+3), 8'(k*4+2), 8'(k*4+1), 8'(k*4)},k);
            end
        end
    endtask

    task run_tpu;
        begin
            @(negedge Clk);
            start = 1;
            @(negedge Clk);
            start = 0;
        end
    endtask
    
    task check_result;
        begin

        end
    endtask
endmodule
            
