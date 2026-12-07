`timescale 1ns / 1ns
module tb_scope ();
	reg CLOCK_50;
	reg [3:0] KEY;
	reg [9:0] SW;
	wire [9:0] LEDR;
	wire [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;
	wire ADC_CS_N, ADC_DIN, ADC_DOUT, ADC_SCLK;
	wire [7:0] VGA_R, VGA_G, VGA_B;
	wire VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK;
	wire [12:0] vin;
	reg [1:0] wave;
	integer f, npix, frames, grab;

	analog_scope DUT (CLOCK_50, KEY, SW, LEDR, HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, ADC_CS_N, ADC_DIN, ADC_DOUT, ADC_SCLK, VGA_R, VGA_G, VGA_B, VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK);
	ltc2308_model LM (ADC_CS_N, ADC_SCLK, ADC_DIN, ADC_DOUT, vin);
	afe_model F (ADC_CS_N, wave, vin);

	always #10 CLOCK_50 = ~CLOCK_50;

	always @(negedge VGA_VS)
		frames = frames + 1;

	always @(posedge VGA_CLK)
	begin
		if (frames == grab && VGA_BLANK_N && npix < 307200)
		begin
			$fwrite(f, "%0d %0d %0d\n", VGA_R, VGA_G, VGA_B);
			npix = npix + 1;
		end
	end

	initial
	begin
		CLOCK_50 = 0;
		KEY = 4'b1110;
		SW = 0;
		wave = 0;
		npix = 0;
		frames = 0;
		grab = 2;
		f = $fopen("frame_adc.ppm", "w");
		$fwrite(f, "P3\n640 480\n255\n");
		#200 KEY[0] = 1;
		wait (npix == 307200);
		$fclose(f);
		$display("ADC frame written to frame_adc.ppm, live value on HEX = %h", DUT.live);
		SW[0] = 1;
		npix = 0;
		grab = frames + 2;
		f = $fopen("frame_test.ppm", "w");
		$fwrite(f, "P3\n640 480\n255\n");
		wait (npix == 307200);
		$fclose(f);
		$display("test-wave frame written to frame_test.ppm");
		$display("TB_SCOPE DONE");
		$stop;
	end
endmodule
