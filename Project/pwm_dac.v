module pwm_dac (clk, reset, mode, level, pwm);
	input clk, reset;
	input [1:0] mode;
	input [7:0] level;
	output reg pwm;

	reg [7:0] cnt, tri_v, duty;
	reg [14:0] sq_cnt;
	reg sq, down;

	always @(*)
	begin
		case (mode)
			0: duty = 0;
			1: duty = level;
			2: duty = sq ? level : 8'd0;
			default: duty = tri_v;
		endcase
	end

	always @(posedge clk)
	begin
		if (reset)
		begin
			cnt <= 0;
			tri_v <= 0;
			sq_cnt <= 0;
			sq <= 0;
			down <= 0;
			pwm <= 0;
		end
		else
		begin
			cnt <= cnt + 1;
			pwm <= (cnt < duty);

			if (sq_cnt == 24999)
			begin
				sq_cnt <= 0;
				sq <= ~sq;
			end
			else
				sq_cnt <= sq_cnt + 1;

			if (cnt == 255)
			begin
				if (down == 0)
				begin
					if (tri_v >= level)
						down <= 1;
					else
						tri_v <= tri_v + 1;
				end
				else
				begin
					if (tri_v == 0)
						down <= 0;
					else
						tri_v <= tri_v - 1;
				end
			end
		end
	end
endmodule
