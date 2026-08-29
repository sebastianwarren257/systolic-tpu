module tpu_top #(parameter N = 4)(
    input Clk,
    input reset,
    input start,
    input signed [31:0] weight_data, //If implementing from actual cpu will only have one 32 bit bus 
    input [5:0] weight_addr,  //for data, addr, and en and only one bus for both weight and activation
    input weight_en,
    input signed [31:0] activ_data,
    input [5:0] activ_addr,
    input activ_en,
    input signed [5:0] result_addr,
    output done,
    output signed [31:0] result_data
);
    //FSM wires
    wire load_phase, acc_wri_en, feedback_en;
    wire [1:0] cycle_count, i, j, k;
    //Weight/Activation/accumulator buffer wires
    wire signed[N-1:0][7:0] weight_out;
    wire signed[N-1:0][7:0] activ_out;
    wire signed[N-1:0][31:0] accumulator_out;
    wire signed[N-1:0][31:0] accumulator_in;
    wire signed [N-1:0][31:0] accumulator_in_reordered;
    //Accumulator/Activation Skew Wires
    wire signed [N-1:0][7:0] activ_signal_out;
    wire signed [N-1:0][31:0] accumulator_signal_out;
    //Psum output from array wire
    wire signed [N-1:0][31:0] psum_signal_out;
    //deskew wire
    wire signed [N-1:0][31:0] deskew_in;

    //Module Instantiations
    tpu_control TPUControl(
        .Clk(Clk),
        .reset(reset),
        .start(start),
        .done(done),
        .load_phase(load_phase),
        .acc_wri_en(acc_wri_en),
        .cycle_count(cycle_count),
        .i(i),
        .j(j),
        .k(k),
        .feedback_en(feedback_en)
    );
    weight_buffer Weight_Buffer(
        .Clk(Clk),
        .reset(reset),
        .weight_out(weight_out),
        .cycle_count(cycle_count),
        .tile_row(k),
        .tile_col(j),
        .weight_in(weight_data),
        .address(weight_addr),
        .wri_en(weight_en)
    );
    activation_buffer Activ_Buffer(
        .Clk(Clk),
        .reset(reset),
        .activ_out(activ_out),
        .cycle_count(cycle_count),
        .tile_row(i),
        .tile_col(k),
        .activ_in(activ_data),
        .address(activ_addr),
        .wri_en(activ_en)
    );
    skew_feeder #(.N(N), .WIDTH(8)) Activ_Skew_Feeder(
        .Clk(Clk),
        .reset(reset),
        .signal_in(activ_out),
        .signal_out(activ_signal_out)
    );
    accumulator_buffer Accumulator_Buffer(
        .Clk(Clk),
        .reset(reset),
        .psum_in(accumulator_in_reordered),
        .tile_row(i),
        .tile_col(j),
        .cycle_count(cycle_count),
        .accumulator_out(accumulator_out),
        .wri_en(acc_wri_en)
    );
    skew_feeder #(.N(N), .WIDTH(32)) PSUM_Skew_Feeder(
        .Clk(Clk),
        .reset(reset),
        .signal_in(accumulator_out),
        .signal_out(accumulator_signal_out)
    );
    systolic_array Array(
        .Clk(Clk),
        .reset(reset),
        .load_phase(load_phase),
        .weight_in(weight_out),
        .activ_in(activ_signal_out),
        .psum_in(feedback_en ? accumulator_signal_out : '0),
        .psum_out(psum_signal_out)
    );
    genvar g, x;
    generate
        for(g = 0; g < N; g++) begin //reverses signal to allow for deskew to occur.
            assign deskew_in[g] = psum_signal_out[N-g-1];
        end
    endgenerate
    skew_feeder #(.N(N), .WIDTH(32)) Deskew(
        .Clk(Clk),
        .reset(reset),
        .signal_in(deskew_in),
        .signal_out(accumulator_in)
    );
    generate
        for(x = 0; x < N; x++) begin
            assign accumulator_in_reordered[x] = accumulator_in[N-1-x];
        end
    endgenerate
endmodule