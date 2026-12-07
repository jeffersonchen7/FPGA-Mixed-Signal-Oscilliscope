module adc_ltc2308 (clk, reset, adc_convst, adc_sck, adc_sdi, adc_sdo, sample, valid);
	input clk, reset;
	output reg adc_convst, adc_sck, adc_sdi;
	input adc_sdo;
	output reg [11:0] sample;
	output reg valid;

	reg [6:0] cnt;
	reg [11:0] shift;
	reg [5:0] cfg;
	reg [3:0] nbits;
	reg reading;

	always @(posedge clk)
	begin
		if (reset)
		begin
			cnt <= 0;
			adc_convst <= 0;
			adc_sck <= 0;
			adc_sdi <= 0;
			shift <= 0;
			cfg <= 0;
			nbits <= 0;
			reading <= 0;
			sample <= 0;
			valid <= 0;
		end
		else
		begin
			valid <= 0;
			if (cnt == 124)
				cnt <= 0;
			else
				cnt <= cnt + 1;

			if (cnt == 0)
				adc_convst <= 1;
			if (cnt == 2)
				adc_convst <= 0;

			if (cnt == 82)
			begin
				cfg <= 6'b000100;
				adc_sdi <= 1;
				nbits <= 0;
				reading <= 1;
			end

			if (reading && cnt >= 84)
			begin
				if (adc_sck == 0)
					adc_sck <= 1;
				else
				begin
					adc_sck <= 0;
					shift <= {shift[10:0], adc_sdo};
					adc_sdi <= cfg[5];
					cfg <= {cfg[4:0], 1'b0};
					nbits <= nbits + 1;
					if (nbits == 11)
					begin
						reading <= 0;
						sample <= {shift[10:0], adc_sdo};
						valid <= 1;
					end
				end
			end
		end
	end
endmodule
