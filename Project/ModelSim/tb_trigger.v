`timescale 1ns / 1ns
module tb_trigger ();
	reg clk, reset, v, slope, arm;
	reg [11:0] s, level;
	wire fire;
	integer k;

	analog_trigger DUT (clk, reset, s, v, level, slope, arm, fire);

	always #10 clk = ~clk;

	task put;
		input [11:0] x;
	begin
		@(negedge clk) s = x;
		v = 1;
		@(negedge clk) v = 0;
	end
	endtask

	initial
	begin
		clk = 0;
		reset = 1;
		v = 0;
		s = 0;
		level = 2000;
		slope = 0;
		arm = 1;
		#50 reset = 0;

		for (k = 1900; k <= 2100; k = k + 10)
			put(k);

		for (k = 0; k < 10; k = k + 1)
		begin
			put(1995);
			put(2005);
		end

		slope = 1;
		for (k = 2100; k >= 1900; k = k - 10)
			put(k);

		$stop;
	end
endmodule
