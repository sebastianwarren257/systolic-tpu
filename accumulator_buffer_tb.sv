`timescale 1ns/1ps
module accumulator_buffer_tb;
    // === Testbench Signals ===
    reg Clk;
    reg reset;
    reg [1:0]cycle_count;
    reg [1:0]tile_row;
    reg [1:0]tile_col;
    reg signed [3:0][31:0] psum_in;
    reg wri_en;

    // === Outputs ===
    wire signed [3:0][31:0] accumulator_out;

    // === Error Count ===
    integer errors = 0;

    // === Waveform Dump ===
    initial begin
        $dumpfile("accumulator_buffer.vcd");
        $dumpvars(0, accumulator_buffer_tb);
    end

    // === Instantiate DUT ===
    accumulator_buffer testAccBuffer(
        .Clk(Clk),
        .reset(reset),
        .psum_in(psum_in),
        .tile_row(tile_row),
        .tile_col(tile_col),
        .cycle_count(cycle_count),
        .accumulator_out(accumulator_out),
        .wri_en(wri_en)
    );

    // === Clock ===
    always begin
        #5 Clk = ~Clk;
    end

    //=== Write tile positions ===
    integer i,j;
    task write_tile(
    input [1:0]row,
    input [1:0]col,
    input signed [15:0][31:0]w
    );
        begin
            @(negedge Clk);
            wri_en = 1;
            tile_row = row;
            tile_col = col;
            for (i = 0; i < 4; i = i + 1) begin
                @(negedge Clk);
                cycle_count = i;
                for(j = 0; j < 4; j = j + 1) begin
                    psum_in[j] = w[j+i*4];
                end
                @(posedge Clk);
            end
            @(negedge Clk);
            wri_en = 0;
        end
    endtask

    //=== Read matrix tile ===
    integer cycle_errors;
    task read_matrix(
    input [1:0]row,
    input [1:0]col,
    input signed[15:0][31:0] expected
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
                    if (accumulator_out[j] !== expected[cycle_count*4+j]) begin
                        errors        = errors + 1;
                        cycle_errors  = cycle_errors + 1;
                    end
                end
                if (cycle_errors == 0) begin
                    $display("PASS cyc %0d | weight_out = [%0d %0d %0d %0d]",
                            cycle_count, accumulator_out[0], accumulator_out[1], accumulator_out[2], accumulator_out[3]);
                end else begin
                    $display("FAIL cyc %0d | weight_out = [%0d %0d %0d %0d]  expected = [%0d %0d %0d %0d]",
                            cycle_count,
                            accumulator_out[0], accumulator_out[1], accumulator_out[2], accumulator_out[3],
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
        write_tile(0,0,{32'(15), 32'(14), 32'(13), 32'(12), 32'(11), 32'(10), 32'(9), 32'(8), 32'(7), 32'(6), 32'(5), 32'(4), 32'(3), 32'(2), 32'(1), 32'(0)});
        read_matrix(0, 0, {32'(15), 32'(14), 32'(13), 32'(12), 32'(11), 32'(10), 32'(9), 32'(8), 32'(7), 32'(6), 32'(5), 32'(4), 32'(3), 32'(2), 32'(1), 32'(0)});
        write_tile(0, 1, {32'(-24), 32'(66), 32'(981), 32'(3765), 32'(-987), 32'(10), 32'(0), 32'(12), 32'(55), 32'(43), 32'(98766), 32'(-129834), 32'(98), 32'(22222), 32'(11111), 32'(0)});
        read_matrix(0, 1, {32'(-24), 32'(66), 32'(981), 32'(3765), 32'(-987), 32'(10), 32'(0), 32'(12), 32'(55), 32'(43), 32'(98766), 32'(-129834), 32'(98), 32'(22222), 32'(11111), 32'(0)});
        write_tile(1, 0, {32'(115), 32'(114), 32'(113), 32'(112), 32'(99), 32'(98), 32'(97), 32'(96), 32'(83), 32'(82), 32'(81), 32'(80), 32'(67), 32'(66), 32'(65), 32'(64)});
        read_matrix(1, 0, {32'(115), 32'(114), 32'(113), 32'(112), 32'(99), 32'(98), 32'(97), 32'(96), 32'(83), 32'(82), 32'(81), 32'(80), 32'(67), 32'(66), 32'(65), 32'(64)});
        if (errors == 0) $display("\nAll tests passed!");
        else             $display("\n%0d test(s) FAILED", errors);
        $finish;
    end
endmodule   