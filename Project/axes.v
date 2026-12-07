module axes (clk, reset, pix_en, hc, vc, probe, lrow, lvl_b, grid_px, line_px, lbl_px, tag_px, tag_box);
	input clk, reset, pix_en, probe;
	input [9:0] hc, vc;
	input [7:0] lrow;
	input [19:0] lvl_b;
	output reg grid_px, line_px, lbl_px, tag_px, tag_box;

	reg [639:0] line;
	reg [7:0] chr;
	reg [2:0] r, rsub, csub;
	reg [3:0] k;
	reg on, kind, box1;
	reg [31:0] ystr;
	wire [63:0] tstr;
	wire [9:0] vl, ttop;
	wire [6:0] col;
	wire [5:0] row;
	wire [4:0] bits;
	wire in_a, ylab, tlab, box;
	integer j;

	function [7:0] dg;
		input [3:0] d;
		dg = {4'h3, d};
	endfunction

	function [9:0] top;
		input [3:0] n;
		case (n)
			0: top = 461;
			1: top = 445;
			2: top = 424;
			3: top = 402;
			4: top = 381;
			5: top = 359;
			6: top = 338;
			7: top = 316;
			default: top = 295;
		endcase
	endfunction

	assign col = hc[9:3];
	assign row = vc[8:3];
	assign in_a = (vc >= 294) && (vc <= 469) && (hc >= 32) && (hc < 640);
	assign vl = 10'd469 - lrow;
	assign ttop = (lrow < 166) ? vl - 10'd9 : vl + 10'd2;
	assign box = (hc >= 574) && (hc < 640) && (vc >= ttop) && (vc <= ttop + 8);
	assign tlab = box && (hc >= 576) && (vc > ttop) && (vc < ttop + 8);
	assign ylab = on && (hc < 32);
	assign tstr = {"T", (lvl_b[19:16] == 0) ? " " : dg(lvl_b[19:16]), dg(lvl_b[15:12]), ".", dg(lvl_b[11:8]), dg(lvl_b[7:4]), dg(lvl_b[3:0]), "V"};

	font_rom F (chr, rsub, bits);

	always @(*)
	begin
		on = 0;
		k = 0;
		r = 0;
		for (j = 0; j < 9; j = j + 1)
		begin
			if ((vc >= top(j)) && (vc < top(j) + 7))
			begin
				on = 1;
				k = j;
				r = vc - top(j);
			end
		end

		if (probe)
			ystr = {" ", (k[3:1] == 0) ? " " : dg({1'b0, k[3:1]}), k[0] ? "5" : "0", "V"};
		else
			ystr = {dg({1'b0, k[3:1]}), ".", k[0] ? "5" : "0", "V"};

		if (row == 59)
			line = "US  -800    -640    -480    -320    -160    0       160     320     480     640 ";
		else
			line = 640'd0;
	end

	always @(posedge clk)
	begin
		if (reset)
		begin
			chr <= 0;
			rsub <= 0;
			csub <= 0;
			kind <= 0;
			box1 <= 0;
			grid_px <= 0;
			line_px <= 0;
			lbl_px <= 0;
			tag_px <= 0;
			tag_box <= 0;
		end
		else if (pix_en)
		begin
			if (ylab)
			begin
				chr <= ystr[8 * (3 - hc[4:3]) +: 8];
				rsub <= r;
			end
			else if (tlab)
			begin
				chr <= tstr[8 * (7 - hc[5:3]) +: 8];
				rsub <= vc - ttop - 10'd1;
			end
			else
			begin
				chr <= (col < 80) ? line[8 * (79 - col) +: 8] : 8'd0;
				rsub <= vc[2:0];
			end
			csub <= hc[2:0];
			kind <= tlab;
			box1 <= box;
			lbl_px <= (kind == 0) && (csub >= 1) && (csub <= 5) && bits[5 - csub];
			tag_px <= kind && (csub >= 1) && (csub <= 5) && bits[5 - csub];
			tag_box <= box1;
			grid_px <= (in_a && (hc[4:0] == 0) && (vc[1:0] == 0)) || (in_a && on && (k != 0) && (r == 3) && (hc[1:0] == 0));
			line_px <= (((hc == 31) && (vc >= 294) && (vc <= 469)) || ((vc == 469) && (hc >= 31) && (hc < 640)) || ((vc >= 470) && (vc <= 471) && (hc[5:0] == 32) && (hc < 640)));
		end
	end
endmodule
