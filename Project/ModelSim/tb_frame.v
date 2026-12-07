`timescale 1ns / 1ns
module tb_frame ();
	reg clk;
	reg [3:0] KEY;
	reg [9:0] SW;
	wire [9:0] LEDR;
	wire [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;
	wire cs, din, sclk;
	wire [7:0] R, G, B;
	wire hs, vs, bl, sy, vck;
	wire [35:0] GPIO_1;
	integer f, x;
	reg [7:0] img [0:640*480*3-1];
	analyzer DUT (clk, KEY, SW, LEDR, HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, cs, din, 1'b0, sclk, R, G, B, hs, vs, bl, sy, vck, 36'd0, GPIO_1);
	always #10 clk = ~clk;
	always @(posedge clk)
		if (DUT.pix_en && DUT.hc < 640 && DUT.vc < 480) begin
			img[(DUT.vc*640+DUT.hc)*3] = R; img[(DUT.vc*640+DUT.hc)*3+1] = G; img[(DUT.vc*640+DUT.hc)*3+2] = B;
		end
	task dump; input [8*32-1:0] name; integer i; begin
		f = $fopen(name, "wb"); $fwrite(f, "P6\n640 480\n255\n");
		for (i = 0; i < 640*480*3; i = i + 1) $fwrite(f, "%c", img[i]);
		$fclose(f); end endtask
	task frames; input integer n; integer i; begin for (i = 0; i < n; i = i + 1) @(posedge DUT.frame_start); end endtask
	initial begin
		clk = 0; KEY = 4'b1110; SW = 0;
		#200 KEY = 4'b1111;
		#200 SW[0] = 1;
		#200 SW[3] = 1;
		#200 SW[9:8] = 3;
		#200 SW[1] = 1;
		#200 SW[9:8] = 2;
		#200 SW[7] = 1;
		#200 SW[9:8] = 0;
		frames(6);
		@(posedge DUT.frame_start); dump("g_main.ppm");
		SW[9:8] = 0; #200 SW[4] = 1;
		frames(2);
		@(posedge DUT.frame_start); dump("g_probe.ppm");
		$stop;
	end
endmodule
