module analog_capture (clk, reset, s, v, hold, frame_start, rd_x, rd_data);
	input clk, reset;
	input [11:0] s;
	input v, hold, frame_start;
	input [9:0] rd_x;
	output [11:0] rd_data;

	reg [9:0] wptr;
	reg full, wr_half, disp_half;
	wire we;

	assign we = v && (full == 0);

	analog_ram R (clk, we, {wr_half, wptr}, s, {disp_half, rd_x}, rd_data);

	always @(posedge clk)
	begin
		if (reset)
		begin
			wptr <= 0;
			full <= 0;
			wr_half <= 0;
			disp_half <= 1;
		end
		else if (frame_start && full && (hold == 0))
		begin
			disp_half <= wr_half;
			wr_half <= ~wr_half;
			wptr <= 0;
			full <= 0;
		end
		else if (we)
		begin
			wptr <= wptr + 1;
			if (wptr == 639)
				full <= 1;
		end
	end
endmodule
