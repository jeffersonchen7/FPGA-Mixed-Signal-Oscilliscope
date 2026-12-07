module analog_ram (clk, we, waddr, wdata, raddr, rdata);
	input clk, we;
	input [10:0] waddr, raddr;
	input [11:0] wdata;
	output reg [11:0] rdata;

	reg [11:0] mem [0:2047];

	always @(posedge clk)
	begin
		if (we)
			mem[waddr] <= wdata;
		rdata <= mem[raddr];
	end
endmodule
