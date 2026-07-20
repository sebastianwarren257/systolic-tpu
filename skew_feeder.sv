module skew_feeder #(parameter N = 4, parameter WIDTH = 8)(
    input Clk,
    input reset,
    input signed [N-1:0][WIDTH-1:0] signal_in,
    output wire signed [N-1:0][WIDTH-1:0] signal_out
);
    reg signed[WIDTH-1:0] skew_array [N-1][N-1];
    integer i,j;
    assign signal_out[0] = signal_in[0];
    genvar k;
    generate
        for(k=0;k<N-1; k++) begin
            assign signal_out[k+1] = skew_array[k][k];
        end
    endgenerate
    always_ff @(posedge Clk) begin
        if(reset) begin
            for(i=0; i<N-1; i++) begin
                for(j=0; j<N-1; j++) begin
                    skew_array[i][j] <= 0;
                end
            end
        end else begin
            for(i =1; i<N-1; i++) begin
                for(j=0; j<N-1; j++) begin
                    skew_array[j][i] <= skew_array[j][i-1];
                end

            end
            for(i=0; i<N-1; i++) begin
                skew_array[i][0] <= signal_in[i+1];
            end
        end
    end

endmodule