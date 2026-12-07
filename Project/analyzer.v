module analyzer (CLOCK_50, KEY, SW, LEDR, HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, ADC_CS_N, ADC_DIN, ADC_DOUT, ADC_SCLK, VGA_R, VGA_G, VGA_B, VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK, GPIO_0, GPIO_1);
	input CLOCK_50;
	input [3:0] KEY;
	input [9:0] SW;
	output [9:0] LEDR;
	output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;
	output ADC_CS_N, ADC_DIN, ADC_SCLK;
	input ADC_DOUT;
	output [7:0] VGA_R, VGA_G, VGA_B;
	output VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK;
	input [35:0] GPIO_0;
	output [35:0] GPIO_1;

	reg r1, reset, la_on, mine_d, kok;
	reg [1:0] boot;
	reg [9:0] s1, s2, s3;
	reg [7:0] mset, dset;
	reg [1:0] eset;
	wire mine;
	wire [7:0] sw_edge, sr, sg, sb, lr, lg, lb;
	wire [6:0] sh0, sh1, sh2, sh3, sh4, sh5, lh0, lh1;
	wire [9:0] ssw, lsw, sled, lled, hc, vc;
	wire [3:0] skey, lkey;
	wire [35:0] sgpio, lgpio;
	wire pix_en, visible, hs, vs, frame_start;

	assign mine = s2[9] == 0;
	assign sw_edge = s2[7:0] ^ s3[7:0];

	always @(posedge CLOCK_50)
	begin
		r1 <= ~KEY[0];
		reset <= r1;
		s1 <= SW;
		s2 <= s1;
		s3 <= s2;
		mine_d <= mine;
		if (mine != mine_d)
			kok <= 0;
		else if (KEY[3:1] == 3'b111)
			kok <= 1;
		if (reset || (boot != 3))
		begin
			mset <= 0;
			dset <= 0;
			eset <= 0;
			if (boot != 3)
				boot <= boot + 2'd1;
		end
		else
		begin
			if (mine)
				mset <= (mset & ~sw_edge) | (s2[7:0] & sw_edge);
			if (s2[9:8] == 2'b10)
				dset <= (dset & ~sw_edge) | (s2[7:0] & sw_edge);
			if (s2[9:8] == 2'b11)
				eset <= (eset & ~sw_edge[1:0]) | (s2[1:0] & sw_edge[1:0]);
		end
	end

	assign ssw = {2'b00, mset};
	assign skey = {(mine && kok) ? KEY[3:1] : 3'b111, (boot != 3) ? 1'b0 : KEY[0]};
	assign lsw = {eset, dset};
	assign lkey = {(mine || (kok == 0)) ? 3'b111 : KEY[3:1], ~(reset || (boot != 3))};

	scope_final S (CLOCK_50, skey, ssw, sled, sh0, sh1, sh2, sh3, sh4, sh5, ADC_CS_N, ADC_DIN, ADC_DOUT, ADC_SCLK, sr, sg, sb, VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK, sgpio);

	la_board L (CLOCK_50, lkey, lsw, lled, GPIO_0, lgpio, lr, lg, lb);

	hex7seg LH1 (lled[7:4], lh1);
	hex7seg LH0 (lled[3:0], lh0);

	vga_sync V (CLOCK_50, reset, pix_en, hc, vc, visible, hs, vs, frame_start);

	always @(posedge CLOCK_50)
		if (pix_en)
			la_on <= vc < 288;

	assign VGA_R = la_on ? lr : sr;
	assign VGA_G = la_on ? lg : sg;
	assign VGA_B = la_on ? lb : sb;

	assign LEDR = mine ? sled : lled;

	assign HEX0 = mine ? sh0 : lh0;
	assign HEX1 = mine ? sh1 : lh1;
	assign HEX2 = mine ? sh2 : 7'b1111111;
	assign HEX3 = mine ? sh3 : 7'b1111111;
	assign HEX4 = mine ? sh4 : 7'b1111111;
	assign HEX5 = mine ? sh5 : 7'b1111111;

	assign GPIO_1 = {sgpio[35:8], lgpio[7:0]};
endmodule
