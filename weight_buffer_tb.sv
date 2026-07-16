`timescale 1ns/1ps
module weight_buffer_tb;
    // === Testbench Signals ===
    reg Clk;
    reg reset;
    reg [1:0]cycle_count;
    reg [1:0]tile_row;
    reg [1:0]tile_col;
    reg signed [31:0]weight_in;
    reg [5:0]address;
    reg wri_en;

    // === Outputs from PE ===
    wire signed[3:0][7:0] weight_out;

    // === Error Count ===
    integer errors = 0;

    // === Waveform Dump ===
    initial begin
        $dumpfile("weight_buffer.vcd");
        $dumpvars(0, weight_buffer_tb);
    end

    // === Instantiate DUT ===
    weight_buffer testBuffer(
        .Clk(Clk),
        .reset(reset),
        .weight_out(weight_out),
        .cycle_count(cycle_count),
        .tile_row(tile_row),
        .tile_col(tile_col),
        .weight_in(weight_in),
        .address(address),
        .wri_en(wri_en)
    );

    // === Clock ===
    always begin
        #5 Clk = ~Clk;
    end

    //=== Write 4 matrix positions ===
    task write_matrix(
    input signed [31:0]w,
    input [5:0]a
    );
        begin
            @(negedge Clk);
            wri_en = 1;
            weight_in = w;
            address = a;
            @(negedge Clk);
            wri_en = 0;
        end
    endtask

    //=== Read matrix tile ===
    integer i,j;
    integer cycle_errors;
    task read_matrix(
    input [1:0]row,
    input [1:0]col,
    input signed[15:0][7:0] expected
    );
        begin
            @(negedge Clk);
            tile_row = row;
            tile_col = col;
            cycle_count = 0;
            for (i = 0; i < 4; i = i + 1) begin
                cycle_errors = 0;
                #1;
                for (j = 0; j < 4; j = j + 1) begin
                    if (weight_out[j] !== expected[cycle_count*4+j]) begin
                        errors        = errors + 1;
                        cycle_errors  = cycle_errors + 1;
                    end
                end
                if (cycle_errors == 0) begin
                    $display("PASS cyc %0d | weight_out = [%0d %0d %0d %0d]",
                            cycle_count, weight_out[0], weight_out[1], weight_out[2], weight_out[3]);
                end else begin
                    $display("FAIL cyc %0d | weight_out = [%0d %0d %0d %0d]  expected = [%0d %0d %0d %0d]",
                            cycle_count,
                            weight_out[0], weight_out[1], weight_out[2], weight_out[3],
                            expected[cycle_count*4], expected[cycle_count*4+1], expected[cycle_count*4+2], expected[cycle_count*4+3]);
                end
                cycle_count = cycle_count+1;
            end
        end
    endtask

    // === Test Sequence ===
    integer k;
    initial begin
        Clk = 0;
        for (k = 0; k < 64; k = k + 1) begin
            write_matrix({8'(k*4+3), 8'(k*4+2), 8'(k*4+1), 8'(k*4)},k);
        end
        read_matrix(0, 0, {8'sd48, 8'sd32, 8'sd16, 8'sd0, 8'sd49, 8'sd33, 8'sd17, 8'sd1, 8'sd50, 8'sd34, 8'sd18, 8'sd2, 8'sd51, 8'sd35, 8'sd19, 8'sd3});
        read_matrix(0, 1, {8'sd52, 8'sd36, 8'sd20, 8'sd4, 8'sd53, 8'sd37, 8'sd21, 8'sd5, 8'sd54, 8'sd38, 8'sd22, 8'sd6, 8'sd55, 8'sd39, 8'sd23, 8'sd7});
        read_matrix(1, 0, {8'sd112, 8'sd96, 8'sd80, 8'sd64, 8'sd113, 8'sd97, 8'sd81, 8'sd65, 8'sd114, 8'sd98, 8'sd82, 8'sd66, 8'sd115, 8'sd99, 8'sd83, 8'sd67});
        read_matrix(3, 3, {8'sd252, 8'sd236, 8'sd220, 8'sd204, 8'sd253, 8'sd237, 8'sd221, 8'sd205, 8'sd254, 8'sd238, 8'sd222, 8'sd206, 8'sd255, 8'sd239, 8'sd223, 8'sd207});
        if (errors == 0) $display("\nAll tests passed!");
        if (errors == 0) $display("\nAll tests passed!");
        else             $display("\n%0d test(s) FAILED", errors);
        $finish;
    end
endmodule