`timescale 1ns / 1ns
module tb_adc ();
	reg clk, reset;
	reg [12:0] vin;
	wire c1, k1, d1, o1, v1;
	wire [11:0] s1;
	integer i, fails, n;
	reg [12:0] tv [0:5];
	integer e1;

	adc_ltc2308 L (clk, reset, c1, k1, d1, o1, s1, v1);
	ltc2308_model LM (c1, k1, d1, o1, vin);

	always #10 clk = ~clk;

	initial
	begin
		tv[0] = 0; tv[1] = 1234; tv[2] = 4095; tv[3] = 5000; tv[4] = 2047; tv[5] = 2730;
		clk = 0;
		reset = 1;
		vin = 0;
		fails = 0;
		n = 0;
		#100 reset = 0;
		for (i = 0; i < 6; i = i + 1)
		begin
			vin = tv[i];
			@(posedge v1);
			@(posedge v1);
			@(posedge v1);
			e1 = (tv[i] > 4095) ? 4095 : tv[i];
			if (s1 != e1) fails = fails + 1;
			$display("vin=%0d mV  ltc2308=%0d (exp %0d)", vin, s1, e1);
		end
		@(posedge v1);
		n = 0;
		repeat (100) @(posedge v1) n = n + 1;
		$display("protocol errors=%0d  mismatches=%0d", LM.errors, fails);
		if (fails == 0 && LM.errors == 0)
			$display("TB_ADC PASS");
		else
			$display("TB_ADC FAIL");
		$stop;
	end

	time tp;
	initial
	begin
		@(negedge reset);
		@(posedge v1) tp = $time;
		@(posedge v1) $display("sample period = %0t ns", $time - tp);
	end
endmodule
