module trig_capture (clk, reset, s, v, fire, force_trig, auto, auto_limit, hold, frame_start, rd_x, rd_data, armed, triggered);
	input clk, reset;
	input [11:0] s;
	input v, fire, force_trig, auto, hold, frame_start;
	input [20:0] auto_limit;
	input [9:0] rd_x;
	output [11:0] rd_data;
	output armed;
	output reg triggered;

	reg [1:0] state;
	reg [9:0] wptr, n, tpos, start;
	reg [20:0] wait_cnt;
	reg forced, wr_half, disp_half;
	wire we, timeout;

	assign armed = (state == 1);
	assign we = v && (state != 3);
	assign timeout = auto && (wait_cnt == auto_limit);

	analog_ram R (clk, we, {wr_half, wptr}, s, {disp_half, start + rd_x}, rd_data);

	always @(posedge clk)
	begin
		if (reset)
		begin
			state <= 0;
			wptr <= 0;
			n <= 0;
			tpos <= 0;
			start <= 0;
			wait_cnt <= 0;
			forced <= 0;
			wr_half <= 0;
			disp_half <= 1;
			triggered <= 0;
		end
		else if (state == 0)
		begin
			wait_cnt <= 0;
			forced <= 0;
			if (v)
			begin
				wptr <= wptr + 1;
				if (n == 319)
				begin
					n <= 0;
					state <= 1;
				end
				else
					n <= n + 1;
			end
		end
		else if (state == 1)
		begin
			if (force_trig)
				forced <= 1;
			if (wait_cnt != auto_limit)
				wait_cnt <= wait_cnt + 1;
			if (v)
			begin
				wptr <= wptr + 1;
				if (fire || forced || timeout)
				begin
					tpos <= wptr;
					triggered <= fire;
					state <= 2;
				end
			end
		end
		else if (state == 2)
		begin
			if (v)
			begin
				wptr <= wptr + 1;
				if (n == 318)
				begin
					n <= 0;
					state <= 3;
				end
				else
					n <= n + 1;
			end
		end
		else
		begin
			if (frame_start && (hold == 0))
			begin
				disp_half <= wr_half;
				wr_half <= ~wr_half;
				start <= tpos - 320;
				state <= 0;
			end
		end
	end
endmodule
