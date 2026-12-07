module scope_final (CLOCK_50, KEY, SW, LEDR, HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, ADC_CS_N, ADC_DIN, ADC_DOUT, ADC_SCLK, VGA_R, VGA_G, VGA_B, VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK, GPIO_1);
	input CLOCK_50;
	input [3:0] KEY;
	input [9:0] SW;
	output [9:0] LEDR;
	output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;
	output ADC_CS_N, ADC_DIN, ADC_SCLK;
	input ADC_DOUT;
	output reg [7:0] VGA_R, VGA_G, VGA_B;
	output reg VGA_HS, VGA_VS, VGA_BLANK_N;
	output VGA_SYNC_N, VGA_CLK;
	output [35:0] GPIO_1;

	reg r1, reset, f1, f2, f3, lvl_px, mrk_px;
	wire pix_en, visible, hs, vs, frame_start, trace_px, in_area, armed, triggered, pwm, force_trig;
	wire grid_px, line_px, lbl_px, tag_px, tag_box;
	wire [9:0] hc, vc, ry;
	wire [15:0] qx, lx;
	wire [11:0] q, live, level, dac_val;
	wire [19:0] dac_prod, lvl_b, dac_b, bcd;
	wire [15:0] lvl_disp;

	always @(posedge CLOCK_50)
	begin
		r1 <= ~KEY[0];
		reset <= r1;
		f1 <= ~KEY[1];
		f2 <= f1;
		f3 <= f2;
	end

	assign force_trig = f2 && (f3 == 0);

	level_adjust LT (CLOCK_50, reset, SW[5] == 0, KEY[3], KEY[2], 21'd2000000, 12'd1024, level);
	level_adjust LD (CLOCK_50, reset, SW[5], KEY[3], KEY[2], 21'd2000000, 12'd2048, dac_val);

	scope_core U (CLOCK_50, reset, SW[0], SW[1], SW[2], SW[3] == 0, force_trig, level, 21'd2000000, ADC_CS_N, ADC_SCLK, ADC_DIN, ADC_DOUT, hc - 10'd32, frame_start, q, live, armed, triggered);

	pwm_dac P (CLOCK_50, reset, SW[7:6], dac_val[11:4], pwm);

	vga_sync V (CLOCK_50, reset, pix_en, hc, vc, visible, hs, vs, frame_start);

	assign ry = 469 - vc;
	assign in_area = visible && (vc >= 294) && (vc <= 469) && (hc >= 32);
	assign qx = {q, 3'b000} + {q, 1'b0} + q;
	assign lx = {level, 3'b000} + {level, 1'b0} + level;

	analog_trace D (CLOCK_50, reset, pix_en, hc == 32, in_area, ry[7:0], qx[15:8], trace_px);

	assign lvl_disp = SW[4] ? ({level, 3'b000} + {level, 1'b0}) : level;
	assign dac_prod = dac_val[11:4] * 12'd3300;

	bin2bcd B0 (CLOCK_50, reset, lvl_disp, lvl_b);
	bin2bcd B1 (CLOCK_50, reset, {4'd0, dac_prod[19:8]}, dac_b);

	axes AX (CLOCK_50, reset, pix_en, hc, vc, SW[4], lx[15:8], lvl_b, grid_px, line_px, lbl_px, tag_px, tag_box);

	always @(posedge CLOCK_50)
	begin
		if (pix_en)
		begin
			VGA_HS <= hs;
			VGA_VS <= vs;
			VGA_BLANK_N <= visible;
			lvl_px <= in_area && (ry[7:0] == lx[15:8]) && (hc[2] == 0);
			mrk_px <= in_area && (hc == 352) && (vc[2] == 0);
		end
	end

	always @(*)
	begin
		if (tag_px)
		begin
			VGA_R = 0;
			VGA_G = 255;
			VGA_B = 255;
		end
		else if (tag_box)
		begin
			VGA_R = 0;
			VGA_G = 0;
			VGA_B = 0;
		end
		else if (lbl_px)
		begin
			VGA_R = 200;
			VGA_G = 200;
			VGA_B = 200;
		end
		else if (trace_px)
		begin
			VGA_R = 255;
			VGA_G = 255;
			VGA_B = 0;
		end
		else if (lvl_px)
		begin
			VGA_R = 0;
			VGA_G = 200;
			VGA_B = 255;
		end
		else if (mrk_px)
		begin
			VGA_R = 255;
			VGA_G = 0;
			VGA_B = 255;
		end
		else if (line_px)
		begin
			VGA_R = 140;
			VGA_G = 140;
			VGA_B = 140;
		end
		else if (grid_px)
		begin
			VGA_R = 60;
			VGA_G = 60;
			VGA_B = 60;
		end
		else
		begin
			VGA_R = 0;
			VGA_G = 0;
			VGA_B = 0;
		end
	end

	assign VGA_SYNC_N = 1;
	assign VGA_CLK = pix_en;

	assign bcd = SW[5] ? dac_b : lvl_b;

	hex7seg H0 (bcd[3:0], HEX0);
	hex7seg H1 (bcd[7:4], HEX1);
	hex7seg H2 (bcd[11:8], HEX2);
	hex7seg H3 (bcd[15:12], HEX3);
	hex7seg H4 (bcd[19:16], HEX4);
	assign HEX5 = SW[5] ? 7'b0100001 : 7'b0000111;

	assign LEDR[0] = SW[0];
	assign LEDR[1] = SW[1];
	assign LEDR[2] = armed;
	assign LEDR[3] = triggered;
	assign LEDR[4] = SW[4];
	assign LEDR[5] = SW[5];
	assign LEDR[8:6] = 0;
	assign LEDR[9] = pwm;

	assign GPIO_1 = {pwm, 1'b0, SW[4], 33'd0};
endmodule
