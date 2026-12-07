`timescale 1ns / 1ns
module tb_capture ();
	reg clk, reset, hold, slope, auto, force_trig, frame_start;
	reg [11:0] level;
	reg [9:0] rd_x;
	wire convst, sck, sdi, armed, triggered;
	wire [11:0] rd_sample, live;

	scope_core DUT (clk, reset, 1'b1, hold, slope, auto, force_trig, level, 21'd50000, convst, sck, sdi, 1'b0, rd_x, frame_start, rd_sample, live, armed, triggered);

	always #10 clk = ~clk;

	always @(posedge clk)
	begin
		if (rd_x == 639)
			rd_x <= 0;
		else
			rd_x <= rd_x + 1;
	end

	always
	begin
		#2000000 frame_start = 1;
		#20 frame_start = 0;
	end

	initial
	begin
		clk = 0;
		reset = 1;
		hold = 0;
		slope = 0;
		auto = 0;
		force_trig = 0;
		frame_start = 0;
		level = 2048;
		rd_x = 0;
		#100 reset = 0;
		#8000000 slope = 1;
		#4000000 level = 4090;
		#3000000 force_trig = 1;
		#20 force_trig = 0;
		#3000000 auto = 1;
		#4000000 $stop;
	end
endmodule
