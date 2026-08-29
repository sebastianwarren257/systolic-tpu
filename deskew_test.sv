module deskew_test #(parameter N = 4)(
    input Clk,
    input reset,
    input wire signed [N-1:0][31:0] psum_signal_out,
    output signed [N-1:0][31:0] accumulator_in
);
    wire signed [N-1:0][31:0] deskew_in;
        wire signed [N-1:0][31:0] accumulator_in_reordered;
    genvar g, g2;
    generate
        for(g = 0; g < N; g++) begin //reverses signal to allow for deskew to occur.
            assign deskew_in[g] = psum_signal_out[N-1-g];
        end
    endgenerate
    skew_feeder #(.N(N), .WIDTH(32)) Deskew(
        .Clk(Clk),
        .reset(reset),
        .signal_in(deskew_in),
        .signal_out(accumulator_in_reordered)
    );
    generate
        for(g2 = 0; g2 < N; g2++) begin
            assign accumulator_in[g2] = accumulator_in_reordered[N-1-g2];
        end
    endgenerate
endmodule