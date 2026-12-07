`timescale 1ns / 1ns
module tb_pwm ();
	reg clk, reset;
	reg [1:0] mode;
	reg [7:0] level;
	wire pwm;

	pwm_dac DUT (clk, reset, mode, level, pwm);

	always #10 clk = ~clk;

	initial
	begin
		clk = 0;
		reset = 1;
		mode = 1;
		level = 64;
		#100 reset = 0;
		#20000 level = 128;
		#20000 level = 192;
		#20000 mode = 2;
		#2000000 mode = 3;
		level = 160;
		#3500000 $stop;
	end
endmodule
