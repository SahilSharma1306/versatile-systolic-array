module versa_core(
	input wire clk,
	input wire rstn,
	input wire weight_load,
	input wire [7:0] activation_row0,
	input wire [7:0] activation_row1,
	input wire [7:0] activation_row2,
	input wire [7:0] activation_row3,
	input wire [31:0] weight_in_top,
	input wire mode_select,
	output wire [127:0] psum_out,
	output wire [127:0] psum_out_top,
   output wire [127:0] psum_out_bot
    );
wire [127:0] zero_psum = 128'd0;
wire [127:0] psum_o;
wire [127:0] psum_buf_o;
wire [31:0] weight_mid;

wire [15:0] top_acts = {activation_row1, activation_row0};
wire [15:0] bot_acts = {activation_row3, activation_row2};


subarray substart (
	.clk(clk),
	.rstn(rstn),
	.weight_load(weight_load),
	.activation(top_acts),
	.psum_in(zero_psum),
	.weight_in(weight_in_top),
	.weight_out(weight_mid),
	.psum_out(psum_o)
);

assign psum_out_top = psum_o;

genvar j;
generate
	for (j=0; j<4; j=j+1) begin : buffer_connection
		ipb buff (
			.clk(clk),
			.rstn(rstn),
			.mode_select(mode_select),
			.psum_in(psum_o[j*32 +: 32]),
         .psum_out(psum_buf_o[j*32 +: 32])
		);
	end
endgenerate
subarray subend (
			.clk(clk),
			.rstn(rstn),
			.weight_load(weight_load),
			.activation(bot_acts),
			.psum_in(psum_buf_o),
			.weight_in(weight_mid),
			.weight_out(),
			.psum_out(psum_out_bot)
		);
			
endmodule