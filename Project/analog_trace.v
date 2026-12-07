module analog_trace (clk, reset, pix_en, first_col, in_area, ty, sy, trace_px);
	input clk, reset, pix_en, first_col, in_area;
	input [7:0] ty, sy;
	output reg trace_px;

	reg [7:0] last;
	wire [7:0] py, lo, hi;

	assign py = first_col ? sy : last;
	assign lo = (sy < py) ? sy : py;
	assign hi = (sy < py) ? py : sy;

	always @(posedge clk)
	begin
		if (reset)
		begin
			last <= 0;
			trace_px <= 0;
		end
		else if (pix_en)
		begin
			last <= sy;
			trace_px <= in_area && (ty >= lo) && (ty <= hi);
		end
	end
endmodule
