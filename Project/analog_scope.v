module analog_scope (CLOCK_50, KEY, SW, LEDR, HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, ADC_CS_N, ADC_DIN, ADC_DOUT, ADC_SCLK, VGA_R, VGA_G, VGA_B, VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK);
	input CLOCK_50;
	input [3:0] KEY;
	input [9:0] SW;
	output [9:0] LEDR;
	output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;
	output ADC_CS_N, ADC_DIN, ADC_SCLK;
	input ADC_DOUT;
	output [7:0] VGA_R, VGA_G, VGA_B;
	output reg VGA_HS, VGA_VS, VGA_BLANK_N;
	output VGA_SYNC_N, VGA_CLK;

	reg r1, reset;
	wire pix_en, visible, hs, vs, frame_start, trace_px;
	wire [9:0] hc, vc, ry;
	wire [11:0] q, live;

	always @(posedge CLOCK_50)
	begin
		r1 <= ~KEY[0];
		reset <= r1;
	end

	analog_core U (CLOCK_50, reset, SW[0], SW[1], ADC_CS_N, ADC_SCLK, ADC_DIN, ADC_DOUT, hc, frame_start, q, live);

	vga_sync V (CLOCK_50, reset, pix_en, hc, vc, visible, hs, vs, frame_start);

	assign ry = 479 - vc;

	analog_trace D (CLOCK_50, reset, pix_en, hc == 0, visible && (vc >= 224), ry[7:0], q[11:4], trace_px);

	always @(posedge CLOCK_50)
	begin
		if (pix_en)
		begin
			VGA_HS <= hs;
			VGA_VS <= vs;
			VGA_BLANK_N <= visible;
		end
	end

	assign VGA_R = trace_px ? 8'd255 : 8'd0;
	assign VGA_G = trace_px ? 8'd255 : 8'd0;
	assign VGA_B = 8'd0;
	assign VGA_SYNC_N = 1;
	assign VGA_CLK = pix_en;

	hex7seg H0 (live[3:0], HEX0);
	hex7seg H1 (live[7:4], HEX1);
	hex7seg H2 (live[11:8], HEX2);
	assign HEX3 = 7'b1111111;
	assign HEX4 = 7'b1111111;
	assign HEX5 = 7'b1111111;
	assign LEDR[0] = SW[0];
	assign LEDR[1] = SW[1];
	assign LEDR[9:2] = 0;
endmodule
