`timescale 1ns / 1ns
module ltc2308_model (convst, sck, sdi, sdo, vin);
	input convst, sck, sdi;
	output reg sdo;
	input [12:0] vin;

	reg [11:0] data;
	reg [5:0] cfg;
	integer nb, ns, errors;
	time t0;

	initial
	begin
		sdo = 0;
		data = 0;
		cfg = 0;
		nb = 0;
		ns = 0;
		errors = 0;
		t0 = 0;
	end

	always @(posedge convst)
	begin
		t0 = $time;
		#5;
		if (vin > 4095)
			data = 4095;
		else
			data = vin[11:0];
		nb = 0;
		ns = 0;
		#1595;
		sdo = data[11];
	end

	always @(negedge sck)
	begin
		nb = nb + 1;
		#13;
		if (nb < 12)
			sdo = data[11 - nb];
		else
			sdo = 0;
	end

	always @(posedge sck)
	begin
		if ($time - t0 < 1600)
			errors = errors + 1;
		if (ns < 6)
			cfg = {cfg[4:0], sdi};
		ns = ns + 1;
		if (ns == 6 && cfg != 6'b100010)
			errors = errors + 1;
	end
endmodule
