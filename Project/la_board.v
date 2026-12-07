module la_board (CLOCK_50, KEY, SW, LEDR, GPIO_0, GPIO_1, VGA_R, VGA_G, VGA_B);
	input CLOCK_50;
	input [3:0] KEY;
	input [9:0] SW;
	output [9:0] LEDR;
	input [35:0] GPIO_0;
	output [35:0] GPIO_1;
	output [7:0] VGA_R, VGA_G, VGA_B;

	reg [7:0] probes;
	reg [2:0] rate_sel;
	reg arm_sig;
	wire [7:0] test_out, rd_data, cursor_byte;
	wire [12:0] rd_addr;
	wire [9:0] h_cnt, v_cnt, cursor_x;
	wire [1:0] state_dbg;
	wire live_refresh, trig_fire, busy, done, pix_en, visible, vclk, hs, vs, blank_n, sync_n;

	always @(*)
	begin
		if (SW[9])
			probes = test_out;
		else
			probes = GPIO_0[7:0];
		if (SW[8])
			rate_sel = 3'd2;
		else
			rate_sel = 3'd0;
		if (SW[7])
			arm_sig = live_refresh;
		else
			arm_sig = ~KEY[1];
	end

	test_gen G (CLOCK_50, KEY[0], test_out);
	live_timer T (CLOCK_50, KEY[0], SW[7], live_refresh);
	logic_analyzer_core C (CLOCK_50, KEY[0], probes, arm_sig, rate_sel, 2'd0, 3'd0, 8'd0, 8'd0, rd_addr, rd_data, trig_fire, busy, done, state_dbg);
	vga_timing V (CLOCK_50, KEY[0], pix_en, h_cnt, v_cnt, visible, vclk, hs, vs, blank_n, sync_n);
	vga_renderer R (CLOCK_50, KEY[0], pix_en, h_cnt, v_cnt, visible, rd_data, SW[6:2], SW[1:0], rate_sel, cursor_x, rd_addr, cursor_byte, VGA_R, VGA_G, VGA_B);
	cursor_ctl K (CLOCK_50, ~KEY[0], 1'b1, KEY[2], KEY[3], 21'd250000, cursor_x);

	assign GPIO_1 = {28'd0, test_out};
	assign LEDR[7:0] = cursor_byte;
	assign LEDR[8] = busy;
	assign LEDR[9] = done;
endmodule
