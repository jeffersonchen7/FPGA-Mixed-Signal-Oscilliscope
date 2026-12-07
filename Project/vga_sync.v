module vga_sync (clk, reset, pix_en, hc, vc, visible, hs, vs, frame_start);
	input clk, reset;
	output reg pix_en;
	output reg [9:0] hc, vc;
	output visible, hs, vs, frame_start;

	assign visible = (hc < 640) && (vc < 480);
	assign hs = ~((hc >= 656) && (hc < 752));
	assign vs = ~((vc >= 490) && (vc < 492));
	assign frame_start = pix_en && (hc == 0) && (vc == 480);

	always @(posedge clk)
	begin
		if (reset)
		begin
			pix_en <= 0;
			hc <= 0;
			vc <= 0;
		end
		else
		begin
			pix_en <= ~pix_en;
			if (pix_en)
			begin
				if (hc == 799)
				begin
					hc <= 0;
					if (vc == 524)
						vc <= 0;
					else
						vc <= vc + 1;
				end
				else
					hc <= hc + 1;
			end
		end
	end
endmodule
