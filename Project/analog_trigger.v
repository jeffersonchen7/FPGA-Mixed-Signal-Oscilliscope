module analog_trigger (clk, reset, s, v, level, slope, arm, fire);
	input clk, reset;
	input [11:0] s, level;
	input v, slope, arm;
	output fire;

	reg ready_r, ready_f;
	wire below, above, rise, fall;

	assign below = ({1'b0, s} + 13'd32) < {1'b0, level};
	assign above = {1'b0, s} > ({1'b0, level} + 13'd32);
	assign rise = ready_r && (s >= level);
	assign fall = ready_f && (s <= level);
	assign fire = v && arm && ((slope == 0) ? rise : fall);

	always @(posedge clk)
	begin
		if (reset || (arm == 0))
		begin
			ready_r <= 0;
			ready_f <= 0;
		end
		else if (v)
		begin
			if (below)
				ready_r <= 1;
			else if (s >= level)
				ready_r <= 0;

			if (above)
				ready_f <= 1;
			else if (s <= level)
				ready_f <= 0;
		end
	end
endmodule
