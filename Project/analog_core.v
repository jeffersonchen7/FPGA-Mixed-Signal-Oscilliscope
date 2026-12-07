module analog_core (clk, reset, use_test, hold, adc_convst, adc_sck, adc_sdi, adc_sdo, rd_x, frame_start, rd_sample, live);
	input clk, reset, use_test, hold;
	output adc_convst, adc_sck, adc_sdi;
	input adc_sdo;
	input [9:0] rd_x;
	input frame_start;
	output [11:0] rd_sample;
	output reg [11:0] live;

	wire [11:0] adc_s, tw_s, s;
	wire adc_v, tw_v, v;

	adc_ltc2308 A (clk, reset, adc_convst, adc_sck, adc_sdi, adc_sdo, adc_s, adc_v);
	test_wave W (clk, reset, tw_s, tw_v);

	assign s = use_test ? tw_s : adc_s;
	assign v = use_test ? tw_v : adc_v;

	analog_capture B (clk, reset, s, v, hold, frame_start, rd_x, rd_sample);

	always @(posedge clk)
	begin
		if (reset)
			live <= 0;
		else if (v)
			live <= s;
	end
endmodule
