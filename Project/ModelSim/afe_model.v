`timescale 1ns / 1ns
module afe_model (convst, wave, vin);
	input convst;
	input [1:0] wave;
	output reg [12:0] vin;

	real t, ph, sig;

	initial
		vin = 0;

	always @(posedge convst)
	begin
		t = $realtime;
		if (wave == 0)
			sig = 1500.0 + 1200.0 * $sin(6.283185307 * t / 400000.0);
		else if (wave == 1)
		begin
			ph = t - 1000000.0 * $floor(t / 1000000.0);
			if (ph < 500000.0)
				sig = 2500.0;
			else
				sig = 500.0;
		end
		else if (wave == 2)
		begin
			ph = (t - 800000.0 * $floor(t / 800000.0)) / 800000.0;
			if (ph < 0.5)
				sig = 300.0 + 4800.0 * ph;
			else
				sig = 300.0 + 4800.0 * (1.0 - ph);
		end
		else
			sig = 1000.0;
		if (sig < 0)
			sig = 0;
		vin = $rtoi(sig + 0.5);
	end
endmodule
