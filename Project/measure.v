module measure (clk, reset, en, first, last, q, live, vmax, vmin, vavg, vnow);
	input clk, reset, en, first, last;
	input [11:0] q, live;
	output reg [11:0] vmax, vmin, vavg, vnow;

	reg [11:0] mx, mn;
	reg [21:0] sum;
	reg [2:0] f;
	wire [11:0] nmx, nmn;
	wire [21:0] nsum;
	wire [34:0] scaled;

	assign nmx = (first || (q > mx)) ? q : mx;
	assign nmn = (first || (q < mn)) ? q : mn;
	assign nsum = first ? q : sum + q;
	assign scaled = nsum * 13'd6554;

	always @(posedge clk)
	begin
		if (reset)
		begin
			mx <= 0;
			mn <= 0;
			sum <= 0;
			f <= 0;
			vmax <= 0;
			vmin <= 0;
			vavg <= 0;
			vnow <= 0;
		end
		else if (en)
		begin
			mx <= nmx;
			mn <= nmn;
			sum <= nsum;
			if (last)
			begin
				f <= f + 1;
				if (f == 0)
				begin
					vmax <= nmx;
					vmin <= nmn;
					vavg <= scaled[33:22];
					vnow <= live;
				end
			end
		end
	end
endmodule
