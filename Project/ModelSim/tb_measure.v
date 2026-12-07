`timescale 1ns / 1ns
module tb_measure ();
	reg clk, reset, en;
	reg [9:0] x;
	reg [11:0] q, live;
	wire [11:0] vmax, vmin, vavg, vnow;

	measure DUT (clk, reset, en, x == 0, x == 639, q, live, vmax, vmin, vavg, vnow);

	always #10 clk = ~clk;

	initial
	begin
		clk = 0;
		reset = 1;
		en = 0;
		x = 0;
		q = 0;
		live = 1234;
		#100 reset = 0;
		repeat (640)
		begin
			q = 1000 + x;
			en = 1;
			#20 en = 0;
			#20 x = x + 1;
		end
		x = 0;
		live = 2000;
		repeat (8)
		begin
			repeat (640)
			begin
				q = (x < 320) ? 12'd500 : 12'd3500;
				en = 1;
				#20 en = 0;
				#20 x = (x == 639) ? 10'd0 : x + 1;
			end
		end
		#20000 $stop;
	end
endmodule
