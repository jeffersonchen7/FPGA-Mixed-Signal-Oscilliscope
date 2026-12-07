module cursor_ctl (clk, reset, en, up_n, down_n, rate, value);
	input clk, reset, en, up_n, down_n;
	input [20:0] rate;
	output reg [9:0] value;

	reg u1, u2, d1, d2;
	reg [20:0] cnt;

	always @(posedge clk)
	begin
		u1 <= ~up_n;
		u2 <= u1;
		d1 <= ~down_n;
		d2 <= d1;
		if (reset)
		begin
			value <= 320;
			cnt <= 0;
		end
		else if (en && (u2 != d2))
		begin
			if (cnt == rate)
				cnt <= 0;
			else
				cnt <= cnt + 21'd1;
			if (cnt == 0)
			begin
				if (u2 && (value < 639))
					value <= value + 10'd1;
				if (d2 && (value > 0))
					value <= value - 10'd1;
			end
		end
		else
			cnt <= 0;
	end
endmodule
