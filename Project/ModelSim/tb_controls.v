`timescale 1ns / 1ns
module tb_controls ();
	reg clk, reset, en, up_n, down_n;
	reg [15:0] bin;
	wire [11:0] value;
	wire [19:0] bcd;

	level_adjust L (clk, reset, en, up_n, down_n, 21'd99, 12'd2048, value);
	bin2bcd B (clk, reset, bin, bcd);

	always #10 clk = ~clk;

	initial
	begin
		clk = 0;
		reset = 1;
		en = 1;
		up_n = 1;
		down_n = 1;
		bin = 0;
		#100 reset = 0;
		#200 up_n = 0;
		#200 up_n = 1;
		#1000 up_n = 0;
		#200000 up_n = 1;
		#1000 down_n = 0;
		#300000 down_n = 1;
		#1000 bin = 1234;
		#2000 bin = 4095;
		#2000 bin = 40950;
		#2000 $stop;
	end
endmodule
