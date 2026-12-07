module test_wave (clk, reset, sample, valid);
	input clk, reset;
	output reg [11:0] sample;
	output reg valid;

	reg [6:0] cnt;
	reg down;

	always @(posedge clk)
	begin
		if (reset)
		begin
			cnt <= 0;
			down <= 0;
			sample <= 0;
			valid <= 0;
		end
		else
		begin
			valid <= 0;
			if (cnt == 124)
			begin
				cnt <= 0;
				valid <= 1;
				if (down == 0)
				begin
					if (sample >= 4064)
						down <= 1;
					else
						sample <= sample + 32;
				end
				else
				begin
					if (sample < 32)
						down <= 0;
					else
						sample <= sample - 32;
				end
			end
			else
				cnt <= cnt + 1;
		end
	end
endmodule
