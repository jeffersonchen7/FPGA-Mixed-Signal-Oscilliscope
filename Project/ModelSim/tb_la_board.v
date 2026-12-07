`timescale 1ns / 1ns
module tb_la_board ();
	reg clk;
	reg [3:0] KEY;
	reg [9:0] SW;
	wire [9:0] LEDR;
	wire [35:0] GPIO_1;
	wire [7:0] R, G, B;

	la_board DUT (clk, KEY, SW, LEDR, 36'd0, GPIO_1, R, G, B);

	always #10 clk = ~clk;

	initial
	begin
		clk = 0;
		KEY = 4'b1110;
		SW = 10'b1000000000;
		#200 KEY = 4'b1111;
		#200 KEY[1] = 0;
		#100 KEY[1] = 1;
		wait (LEDR[9] == 1);
		#40000 SW[1:0] = 2'b01;
		wait (DUT.v_cnt == 10'd40);
		wait (DUT.h_cnt == 10'd0);
		#33000 $stop;
	end
endmodule
