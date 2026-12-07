`timescale 1ns / 1ns
module tb_core ();
	reg clk, reset, hold, frame_start;
	reg [9:0] rd_x;
	wire convst, sck, sdi;
	wire [11:0] rd_sample, live;
	reg [11:0] cap [0:639];
	reg [11:0] prev [0:639];
	integer i, e, dn, fails, same, bad, diff;

	analog_core DUT (clk, reset, 1'b1, hold, convst, sck, sdi, 1'b0, rd_x, frame_start, rd_sample, live);

	always #10 clk = ~clk;

	task swap;
	begin
		@(negedge clk) frame_start = 1;
		@(negedge clk) frame_start = 0;
	end
	endtask

	task read_screen;
	begin
		for (i = 0; i < 640; i = i + 1)
		begin
			@(negedge clk) rd_x = i;
			@(negedge clk) cap[i] = rd_sample;
		end
	end
	endtask

	task save_screen;
	begin
		for (i = 0; i < 640; i = i + 1)
			prev[i] = cap[i];
	end
	endtask

	task count_same;
	begin
		same = 0;
		for (i = 0; i < 640; i = i + 1)
			if (cap[i] == prev[i])
				same = same + 1;
	end
	endtask

	task check_steps;
	begin
		bad = 0;
		for (i = 1; i < 640; i = i + 1)
		begin
			diff = cap[i] - cap[i - 1];
			if (diff == 0)
			begin
				if (cap[i] != 0 && cap[i] != 4064)
					bad = bad + 1;
			end
			else if (diff != 32 && diff != -32)
				bad = bad + 1;
		end
	end
	endtask

	initial
	begin
		clk = 0;
		reset = 1;
		hold = 0;
		frame_start = 0;
		rd_x = 0;
		fails = 0;
		#100 reset = 0;

		#1700000;
		swap;
		read_screen;
		e = 0;
		dn = 0;
		bad = 0;
		for (i = 0; i < 640; i = i + 1)
		begin
			if (dn == 0)
			begin
				if (e >= 4064)
					dn = 1;
				else
					e = e + 32;
			end
			else
			begin
				if (e < 32)
					dn = 0;
				else
					e = e - 32;
			end
			if (cap[i] != e)
				bad = bad + 1;
		end
		if (bad != 0) fails = fails + 1;
		$display("capture 1: x0=%0d x126=%0d x127=%0d x200=%0d, %0d of 640 wrong", cap[0], cap[126], cap[127], cap[200], bad);
		save_screen;

		hold = 1;
		#1700000;
		swap;
		read_screen;
		count_same;
		if (same != 640) fails = fails + 1;
		$display("hold on, frame_start: %0d of 640 unchanged (expect 640)", same);
		if (DUT.B.wptr != 640 || DUT.B.full != 1) fails = fails + 1;
		$display("write pointer stopped at %0d, full = %0d (expect 640, 1)", DUT.B.wptr, DUT.B.full);

		hold = 0;
		swap;
		read_screen;
		count_same;
		check_steps;
		if (same == 640 || bad != 0) fails = fails + 1;
		$display("hold off, frame_start: %0d of 640 unchanged, %0d bad steps (expect a new triangle, 0 bad)", same, bad);
		save_screen;

		#500000;
		swap;
		read_screen;
		count_same;
		if (same != 640) fails = fails + 1;
		$display("frame_start before the half is full: %0d of 640 unchanged (expect 640)", same);

		$display("live = %0d (a multiple of 32)", live);
		if (live % 32 != 0) fails = fails + 1;

		if (fails == 0)
			$display("TB_CORE PASS");
		else
			$display("TB_CORE FAIL (%0d checks failed)", fails);
		$stop;
	end
endmodule
