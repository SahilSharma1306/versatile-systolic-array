module subarray(
input wire clk,
input wire rstn,
input wire weight_load,
input wire [15:0] activation,
input wire [127:0] psum_in,
input wire [31:0] weight_in,
output wire [31:0] weight_out,
output wire [127:0] psum_out
    );
wire [7:0] act [0:1][0:4];
wire [31:0] psum [0:2][0:3];
wire [7:0] weight [0:2][0:3];
genvar i;
generate
	for (i=0; i<2; i=i+1) begin : map_act_inputs
		assign act[i][0] = activation[i*8 +: 8];
	end
	for (i=0; i<4; i=i+1) begin : map_psum_inputs
		assign psum[0][i] = psum_in[i*32 +: 32];
		assign psum_out[i*32 +: 32] = psum[2][i];
		assign weight[0][i] = weight_in[i*8 +:8]; 
		assign weight_out[i*8 +: 8] = weight[2][i];
	end
endgenerate
genvar row, col;
generate
	for (row=0; row<2; row=row+1) begin : pe_rows
		for (col=0; col<4; col=col+1) begin : pe_cols
			pe mac (
				.clk(clk),
				.rstn(rstn),
				.weight_load(weight_load),
				.activation(act[row][col]),
				.weight_in(weight[row][col]),
				.psum_in(psum[row][col]),
				.weight_out(weight[row+1][col]),
				.psum_out(psum[row+1][col]),
				.activation_out(act[row][col+1])
			);
		end
	end
endgenerate

endmodule