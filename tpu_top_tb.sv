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
            @(negedge Clk);
            @(negedge Clk);
            reset = 0;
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
                write_weight_word(k,{8'd1, 8'd1, 8'd1, 8'd1});
            end
        end
    endtask

    task load_activ_matrix;
        integer k;
        begin
            for (k = 0; k < 64; k = k + 1) begin
                    write_activ_word(k,{8'(k*4+3), 8'(k*4+2), 8'(k*4+1), 8'(k*4)});
            end
        end
    endtask

    task run_tpu;
        begin
            @(negedge Clk);
            start = 1;
            @(negedge Clk);
            start = 0;
            wait(done);
        end
    endtask
    
    task check_result(
        input signed [15:0][31:0]expected
    );
        integer r, c;
        begin
            for(r = 0; r < 16; r = r + 1)begin
                for(c = 0; c < 16; c = c + 1)begin
                    if (TPU.Accumulator_Buffer.accumulator_array[r*16+c] !== expected[r]) begin
                        errors = errors + 1;
                        $display("FAIL at (r=%0d, c=%0d): got %0d, expected %0d",r, c,TPU.Accumulator_Buffer.accumulator_array[r*16+c],expected[r]);
                    end
                end
            end
            if(errors == 0) begin
                $display("Tests Passed with no errors");
            end else begin
                $display("Tests Failed");
            end
        end
    endtask

    // === Test Sequence ===
    initial begin
        Clk = 0;
        do_reset;
        load_activ_matrix;
        load_weight_matrix;
        run_tpu;
        //check_result({32'shFFFFFFC6, 32'shFFFFFF86, 32'shFFFFFF46, 32'shFFFFFF06, 32'shFFFFFEC6, 32'shFFFFFE86, 32'shFFFFFE46, 32'shFFFFFE06, 32'sd454, 32'sd390, 32'sd326, 32'sd262, 32'sd198, 32'sd134, 32'sd70, 32'sd6});
        check_result({-32'sd136, -32'sd392, -32'sd648, -32'sd904, -32'sd1160, -32'sd1416, -32'sd1672, -32'sd1928, 32'sd1912, 32'sd1656, 32'sd1400, 32'sd1144, 32'sd888, 32'sd632, 32'sd376, 32'sd120});
        $finish;
    end
    // === Timeout Check ===
    initial begin
        #500000;   
        $display("TIMEOUT - done never asserted");
        $finish;
    end
endmodule
            
