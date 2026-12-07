module bin2bcd (clk, reset, bin, bcd);
	input clk, reset;
	input [15:0] bin;
	output reg [19:0] bcd;

	reg [35:0] sh;
	reg [4:0] n;
	wire [3:0] d0, d1, d2, d3, d4;

	assign d0 = (sh[19:16] >= 5) ? sh[19:16] + 4'd3 : sh[19:16];
	assign d1 = (sh[23:20] >= 5) ? sh[23:20] + 4'd3 : sh[23:20];
	assign d2 = (sh[27:24] >= 5) ? sh[27:24] + 4'd3 : sh[27:24];
	assign d3 = (sh[31:28] >= 5) ? sh[31:28] + 4'd3 : sh[31:28];
	assign d4 = sh[35:32];

	always @(posedge clk)
	begin
		if (reset)
		begin
			sh <= 0;
			n <= 0;
			bcd <= 0;
		end
		else if (n == 0)
		begin
			sh <= {20'd0, bin};
			n <= 1;
		end
		else if (n == 17)
		begin
			bcd <= sh[35:16];
			n <= 0;
		end
		else
		begin
			sh <= {d4, d3, d2, d1, d0, sh[15:0]} << 1;
			n <= n + 1;
		end
	end
endmodule
