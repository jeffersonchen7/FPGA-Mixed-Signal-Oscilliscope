module level_adjust (clk, reset, en, up_n, down_n, rate, init, value);
	input clk, reset, en, up_n, down_n;
	input [20:0] rate;
	input [11:0] init;
	output reg [11:0] value;

	localparam [11:0] STEP = 12'd64;
	localparam [11:0] MAX_VAL = 12'd4032;

	reg u1, u2, d1, d2;
	reg u_db, d_db, u_prev, d_prev;
	reg [16:0] u_db_cnt, d_db_cnt;
	reg [22:0] rep_cnt;

	wire [16:0] db_limit = rate[20:4];
	wire u_edge = u_db && !u_prev;
	wire d_edge = d_db && !d_prev;

	always @(posedge clk)
	begin
		u1 <= ~up_n;
		u2 <= u1;
		d1 <= ~down_n;
		d2 <= d1;

		if (reset)
		begin
			value <= init;
			u_db <= 1'b0;
			d_db <= 1'b0;
			u_prev <= 1'b0;
			d_prev <= 1'b0;
			u_db_cnt <= 17'd0;
			d_db_cnt <= 17'd0;
			rep_cnt <= 23'd0;
		end
		else
		begin
			if (u2 == u_db)
				u_db_cnt <= 17'd0;
			else if (u_db_cnt >= db_limit)
			begin
				u_db <= u2;
				u_db_cnt <= 17'd0;
			end
			else
				u_db_cnt <= u_db_cnt + 17'd1;

			if (d2 == d_db)
				d_db_cnt <= 17'd0;
			else if (d_db_cnt >= db_limit)
			begin
				d_db <= d2;
				d_db_cnt <= 17'd0;
			end
			else
				d_db_cnt <= d_db_cnt + 17'd1;

			u_prev <= u_db;
			d_prev <= d_db;

			if (en && (u_db != d_db))
			begin
				if (u_edge || d_edge)
				begin
					if (u_edge && (value < MAX_VAL))
						value <= value + STEP;
					else if (d_edge && (value >= STEP))
						value <= value - STEP;
					rep_cnt <= {rate, 2'b00};
				end
				else if (rep_cnt == 23'd0)
				begin
					if (u_db && (value < MAX_VAL))
						value <= value + STEP;
					else if (d_db && (value >= STEP))
						value <= value - STEP;
					rep_cnt <= {2'b00, rate};
				end
				else
					rep_cnt <= rep_cnt - 23'd1;
			end
			else
				rep_cnt <= 23'd0;
		end
	end
endmodule
