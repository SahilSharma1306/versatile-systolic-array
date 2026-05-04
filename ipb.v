module ipb(
	input wire clk,
	input wire rstn,
	input wire mode_select,
	input wire [31:0] psum_in,
	output reg [31:0] psum_out
    );
	 reg [31:0] q_out;
	 always @(posedge clk or negedge rstn) begin
		if (!rstn) begin
			q_out <= 32'd0;
		end
		else begin
			q_out <= psum_in;
		end
	 end
	 
	 always @(*) begin
		case (mode_select)
			1'b0: psum_out = q_out;
			1'b1: psum_out = 32'd0;
			default: psum_out = 32'd0;
		endcase
	 end
	 
	 // assign psum_out = (mode_select == 1'b0) ? q_out : 16'b0;
	

endmodule