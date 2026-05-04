module pe(
input wire clk,
input wire rstn,
input wire weight_load,
input wire [7:0] activation,
input wire [7:0] weight_in,
input wire [31:0] psum_in,
output wire [7:0] weight_out,
output reg [31:0] psum_out,
output reg [7:0] activation_out
    );
wire [15:0] product;
reg [7:0] w_reg;
assign product = w_reg * activation;
assign weight_out = w_reg;

always @(posedge clk or negedge rstn) begin
	if (!rstn) begin
		w_reg <= 8'b0;
		activation_out <= 8'b0;
		psum_out <= 32'd0;
	end 
	else begin
		if(weight_load) begin
			w_reg <= weight_in;
		end
		activation_out <= activation;
		psum_out <= psum_in + product; 
	end
end

endmodule