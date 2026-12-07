module vga_timing (
    clk, reset_n, pix_en, h_cnt, v_cnt, visible,
    vga_clk, vga_hs, vga_vs, vga_blank_n, vga_sync_n
);
    input clk, reset_n;
    output pix_en;
    output [9:0] h_cnt, v_cnt;
    output visible;
    output vga_clk, vga_hs, vga_vs, vga_blank_n, vga_sync_n;

    reg vga_clk;
    reg [9:0] h_cnt, v_cnt;
    reg vga_hs, vga_vs, vga_blank_n;

    // 640x480 @ 60 Hz constants
    parameter H_VIS   = 10'd640,
              H_FRONT = 10'd16,
              H_SYNC  = 10'd96,
              H_TOTAL = 10'd800;

    parameter V_VIS   = 10'd480,
              V_FRONT = 10'd10,
              V_SYNC  = 10'd2,
              V_TOTAL = 10'd525;

    // step on falling edge of 25 MHz clk
    assign pix_en = vga_clk;
    assign visible = (h_cnt < H_VIS) && (v_cnt < V_VIS);
    assign vga_sync_n = 1'b0;

    always @(posedge clk) begin
        if (!reset_n) begin
            vga_clk <= 1'b0;
            h_cnt <= 10'd0;
            v_cnt <= 10'd0;
            vga_hs <= 1'b1;
            vga_vs <= 1'b1;
            vga_blank_n <= 1'b0;
        end else begin
            vga_clk <= ~vga_clk;

            if (pix_en) begin
                if ((h_cnt >= H_VIS + H_FRONT) && (h_cnt < H_VIS + H_FRONT + H_SYNC))
                    vga_hs <= 1'b0;
                else
                    vga_hs <= 1'b1;

                if ((v_cnt >= V_VIS + V_FRONT) && (v_cnt < V_VIS + V_FRONT + V_SYNC))
                    vga_vs <= 1'b0;
                else
                    vga_vs <= 1'b1;

                vga_blank_n <= visible;

                if (h_cnt == H_TOTAL - 10'd1) begin
                    h_cnt <= 10'd0;
                    if (v_cnt == V_TOTAL - 10'd1)
                        v_cnt <= 10'd0;
                    else
                        v_cnt <= v_cnt + 10'd1;
                end else begin
                    h_cnt <= h_cnt + 10'd1;
                end
            end
        end
    end
endmodule


module vga_renderer (
    clk, reset_n, pix_en, h_cnt, v_cnt, visible,
    rd_data, pan_sel, zoom_sel, rate_sel, cursor_x,
    rd_addr, cursor_byte, vga_r, vga_g, vga_b
);
    parameter ENABLE_TIME_AXIS = 1'b1; // Set to 1'b0 to disable the time axis overlay

    input clk, reset_n, pix_en, visible;
    input [9:0] h_cnt, v_cnt;
    input [7:0] rd_data;
    input [4:0] pan_sel;
    input [1:0] zoom_sel;
    input [2:0] rate_sel;
    input [9:0] cursor_x;

    output [12:0] rd_addr;
    output [7:0] cursor_byte;
    output [7:0] vga_r, vga_g, vga_b;

    reg [12:0] rd_addr;
    reg [7:0] cursor_byte;
    reg [7:0] vga_r, vga_g, vga_b;
    reg [7:0] prev_sample;

    wire [12:0] pan_offset = {1'b0, pan_sel, 7'd0};
    reg [9:0] x_scaled;
    reg [12:0] x_ext;

    reg in_digital;
    reg [9:0] y_dig;
    reg [2:0] ch;
    reg [4:0] ly;
    reg curr_bit, prev_bit;
    reg wave_hit;
    reg cursor_hit;

    wire grid_hit, axis_hit, label_hit;
    reg [7:0] next_r, next_g, next_b;

    time_axis_overlay u_time_axis (
        clk, reset_n, pix_en, h_cnt, v_cnt,
        pan_offset, zoom_sel, rate_sel,
        grid_hit, axis_hit, label_hit
    );

    always @(*) begin
        // zoom horizontal coordinate
		  case (zoom_sel)
			 2'd0: x_scaled = h_cnt;
			 2'd1: x_scaled = h_cnt / 10'd2;
			 2'd2: x_scaled = h_cnt / 10'd4;
			 2'd3: x_scaled = h_cnt / 10'd8;
			 default: x_scaled = h_cnt;
			endcase

        x_ext = 13'd0;
        x_ext[9:0] = x_scaled;

        if (h_cnt < 10'd640)
            rd_addr = pan_offset + x_ext;
        else
            rd_addr = pan_offset;

        // 8 digital lanes in top half (y = 16..271)
        if ((v_cnt >= 10'd16) && (v_cnt < 10'd272)) begin
            in_digital = 1'b1;
            y_dig = v_cnt - 10'd16;
        end else begin
            in_digital = 1'b0;
            y_dig = 10'd0;
        end

        ch = y_dig[7:5];
        ly = y_dig[4:0];
        curr_bit = rd_data[ch];
        prev_bit = prev_sample[ch];

        // high, low, or vertical edge
        wave_hit = 1'b0;
        if (in_digital) begin
            if (curr_bit && ((ly == 5'd6) || (ly == 5'd7))) // top line
                wave_hit = 1'b1;
            else if (!curr_bit && ((ly == 5'd24) || (ly == 5'd25))) // bottom line
                wave_hit = 1'b1;
            else if ((h_cnt > 10'd0) && (curr_bit != prev_bit) && (ly >= 5'd6) && (ly <= 5'd25))
                wave_hit = 1'b1; // vertical line
        end

        // vertical cursor spanning all 8 digital lanes (+ 4 px pointer above ch0)
        cursor_hit = (h_cnt == cursor_x) && (v_cnt >= 10'd12) && (v_cnt < 10'd272);

        if (visible && wave_hit) begin // waveform (highest priority)
            next_r = 8'd0;
            next_g = 8'd255;
            next_b = 8'd0;
        end else if (visible && cursor_hit) begin // yellow vertical cursor line
            next_r = 8'd255;
            next_g = 8'd220;
            next_b = 8'd0;
        end else if (visible && ENABLE_TIME_AXIS && label_hit) begin // timestamp text
            next_r = 8'd220;
            next_g = 8'd220;
            next_b = 8'd220;
        end else if (visible && ENABLE_TIME_AXIS && axis_hit) begin // axis line & ticks
            next_r = 8'd160;
            next_g = 8'd160;
            next_b = 8'd160;
        end else if (visible && ENABLE_TIME_AXIS && grid_hit) begin // dim vertical gridlines
            next_r = 8'd40;
            next_g = 8'd40;
            next_b = 8'd40;
        end else begin
            next_r = 8'd0;
            next_g = 8'd0;
            next_b = 8'd0;
        end
    end

    always @(posedge clk) begin 
        if (!reset_n) begin 
            prev_sample <= 8'd0;
            cursor_byte <= 8'd0;
            vga_r <= 8'd0;
            vga_g <= 8'd0;
            vga_b <= 8'd0;
        end else if (pix_en) begin
            prev_sample <= rd_data; // Save sample to compare for vertical edges
            if (visible && (h_cnt == cursor_x))
                cursor_byte <= rd_data; // Latch 8-bit parallel slice under cursor
            vga_r <= next_r;
            vga_g <= next_g;
            vga_b <= next_b;
        end
    end
endmodule


module time_axis_overlay (
    clk, reset_n, pix_en, h_cnt, v_cnt,
    pan_offset, zoom_sel, rate_sel,
    grid_hit, axis_hit, label_hit
);
    input clk, reset_n, pix_en;
    input [9:0] h_cnt, v_cnt;
    input [12:0] pan_offset;
    input [1:0] zoom_sel;
    input [2:0] rate_sel;

    output grid_hit, axis_hit, label_hit;

    reg [6:0] div_x;          // 0..79 pixel offset inside each 80 px division
    reg [12:0] tick_sample;   // sample index at start of current 80 px division
    reg [12:0] samples_per_div;

    wire is_10msps = (rate_sel == 3'd2);
    wire [13:0] time_val = is_10msps ? {1'b0, tick_sample} : {tick_sample, 1'b0};
    wire [3:0] d3, d2, d1, d0;

    reg [3:0] char_code;
    reg [2:0] char_col;
    reg [2:0] char_row;
    reg in_char;
    wire [4:0] glyph_row;

    reg grid_hit, axis_hit;

    localparam [3:0] CHAR_DOT   = 4'd10,
                     CHAR_U     = 4'd11,
                     CHAR_SPACE = 4'd12;

    bin14_to_bcd4 u_bcd (time_val, d3, d2, d1, d0);
    font_5x7 u_font (char_code, char_row, glyph_row);
    assign label_hit = in_char && glyph_row[3'd4 - char_col];

    // Samples spanned by one 80-pixel division for each zoom level
    always @(*) begin
        case (zoom_sel)
            2'd0: samples_per_div = 13'd80;
            2'd1: samples_per_div = 13'd40;
            2'd2: samples_per_div = 13'd20;
            2'd3: samples_per_div = 13'd10;
            default: samples_per_div = 13'd80;
        endcase
    end

    // Track 80-pixel divisions across each scanline without hardware dividers
    always @(posedge clk) begin
        if (!reset_n) begin
            div_x <= 7'd0;
            tick_sample <= 13'd0;
        end else if (pix_en) begin
            if (h_cnt >= 10'd639) begin
                div_x <= 7'd0;
                tick_sample <= pan_offset;
            end else if (div_x == 7'd79) begin
                div_x <= 7'd0;
                tick_sample <= tick_sample + samples_per_div;
            end else begin
                div_x <= div_x + 7'd1;
            end
        end
    end

    // Select character & pixel inside the 6-char label at div_x = 2..36, y = 281..287
    always @(*) begin
        char_code = CHAR_SPACE;
        char_col  = 3'd0;
        char_row  = 3'd0;
        in_char   = 1'b0;

        if ((v_cnt >= 10'd281) && (v_cnt <= 10'd287) && (h_cnt < 10'd640)) begin
            char_row = v_cnt - 10'd281;

            if ((div_x >= 7'd2) && (div_x <= 7'd6)) begin
                in_char   = 1'b1;
                char_col  = div_x - 7'd2;
                char_code = (d3 == 4'd0) ? CHAR_SPACE : d3;
            end else if ((div_x >= 7'd8) && (div_x <= 7'd12)) begin
                in_char   = 1'b1;
                char_col  = div_x - 7'd8;
                char_code = (is_10msps && (d3 == 4'd0) && (d2 == 4'd0)) ? CHAR_SPACE : d2;
            end else if ((div_x >= 7'd14) && (div_x <= 7'd18)) begin
                in_char   = 1'b1;
                char_col  = div_x - 7'd14;
                char_code = is_10msps ? d1 : CHAR_DOT;
            end else if ((div_x >= 7'd20) && (div_x <= 7'd24)) begin
                in_char   = 1'b1;
                char_col  = div_x - 7'd20;
                char_code = is_10msps ? CHAR_DOT : d1;
            end else if ((div_x >= 7'd26) && (div_x <= 7'd30)) begin
                in_char   = 1'b1;
                char_col  = div_x - 7'd26;
                char_code = d0;
            end else if ((div_x >= 7'd32) && (div_x <= 7'd36)) begin
                in_char   = 1'b1;
                char_col  = div_x - 7'd32;
                char_code = CHAR_U;
            end
        end

        // Dim vertical gridlines across the 8 digital lanes (y = 16..271)
        grid_hit = (h_cnt < 10'd640) && (v_cnt >= 10'd16) && (v_cnt < 10'd272) && (div_x == 7'd0);

        // Horizontal axis bar (y = 274), major ticks (div_x == 0), minor half-ticks (div_x == 40)
        axis_hit = 1'b0;
        if (h_cnt < 10'd640) begin
            if (v_cnt == 10'd274)
                axis_hit = 1'b1;
            else if ((div_x == 7'd0) && (v_cnt >= 10'd272) && (v_cnt <= 10'd278))
                axis_hit = 1'b1;
            else if ((div_x == 7'd40) && (v_cnt >= 10'd274) && (v_cnt <= 10'd276))
                axis_hit = 1'b1;
        end
    end
endmodule


// converts a 14-bit binary value (0..9999) into 4 decimal (BCD) digits via double-dabble
module bin14_to_bcd4 (bin, d3, d2, d1, d0);
    input [13:0] bin;
    output [3:0] d3, d2, d1, d0;

    reg [3:0] d3, d2, d1, d0;
    integer i;

    always @(*) begin
        d3 = 4'd0;
        d2 = 4'd0;
        d1 = 4'd0;
        d0 = 4'd0;

        for (i = 13; i >= 0; i = i - 1) begin
            if (d3 >= 4'd5) d3 = d3 + 4'd3;
            if (d2 >= 4'd5) d2 = d2 + 4'd3;
            if (d1 >= 4'd5) d1 = d1 + 4'd3;
            if (d0 >= 4'd5) d0 = d0 + 4'd3;

            {d3, d2, d1, d0} = {d3[2:0], d2, d1, d0, bin[i]};
        end
    end
endmodule


// Minimal 5x7 bitmap font ROM for digits 0-9, '.', 'u', and space
module font_5x7 (char_code, row, bits);
    input [3:0] char_code;
    input [2:0] row;
    output [4:0] bits;

    reg [4:0] bits;

    always @(*) begin
        bits = 5'b00000;
        case (char_code)
            4'd0: case (row)
                3'd0: bits = 5'b01110;
                3'd1: bits = 5'b10001;
                3'd2: bits = 5'b10011;
                3'd3: bits = 5'b10101;
                3'd4: bits = 5'b11001;
                3'd5: bits = 5'b10001;
                3'd6: bits = 5'b01110;
                default: bits = 5'b00000;
            endcase
            4'd1: case (row)
                3'd0: bits = 5'b00100;
                3'd1: bits = 5'b01100;
                3'd2: bits = 5'b00100;
                3'd3: bits = 5'b00100;
                3'd4: bits = 5'b00100;
                3'd5: bits = 5'b00100;
                3'd6: bits = 5'b01110;
                default: bits = 5'b00000;
            endcase
            4'd2: case (row)
                3'd0: bits = 5'b01110;
                3'd1: bits = 5'b10001;
                3'd2: bits = 5'b00001;
                3'd3: bits = 5'b00110;
                3'd4: bits = 5'b01000;
                3'd5: bits = 5'b10000;
                3'd6: bits = 5'b11111;
                default: bits = 5'b00000;
            endcase
            4'd3: case (row)
                3'd0: bits = 5'b01110;
                3'd1: bits = 5'b10001;
                3'd2: bits = 5'b00001;
                3'd3: bits = 5'b00110;
                3'd4: bits = 5'b00001;
                3'd5: bits = 5'b10001;
                3'd6: bits = 5'b01110;
                default: bits = 5'b00000;
            endcase
            4'd4: case (row)
                3'd0: bits = 5'b00010;
                3'd1: bits = 5'b00110;
                3'd2: bits = 5'b01010;
                3'd3: bits = 5'b10010;
                3'd4: bits = 5'b11111;
                3'd5: bits = 5'b00010;
                3'd6: bits = 5'b00010;
                default: bits = 5'b00000;
            endcase
            4'd5: case (row)
                3'd0: bits = 5'b11111;
                3'd1: bits = 5'b10000;
                3'd2: bits = 5'b11110;
                3'd3: bits = 5'b00001;
                3'd4: bits = 5'b00001;
                3'd5: bits = 5'b10001;
                3'd6: bits = 5'b01110;
                default: bits = 5'b00000;
            endcase
            4'd6: case (row)
                3'd0: bits = 5'b01110;
                3'd1: bits = 5'b10000;
                3'd2: bits = 5'b11110;
                3'd3: bits = 5'b10001;
                3'd4: bits = 5'b10001;
                3'd5: bits = 5'b10001;
                3'd6: bits = 5'b01110;
                default: bits = 5'b00000;
            endcase
            4'd7: case (row)
                3'd0: bits = 5'b11111;
                3'd1: bits = 5'b00001;
                3'd2: bits = 5'b00010;
                3'd3: bits = 5'b00100;
                3'd4: bits = 5'b01000;
                3'd5: bits = 5'b01000;
                3'd6: bits = 5'b01000;
                default: bits = 5'b00000;
            endcase
            4'd8: case (row)
                3'd0: bits = 5'b01110;
                3'd1: bits = 5'b10001;
                3'd2: bits = 5'b10001;
                3'd3: bits = 5'b01110;
                3'd4: bits = 5'b10001;
                3'd5: bits = 5'b10001;
                3'd6: bits = 5'b01110;
                default: bits = 5'b00000;
            endcase
            4'd9: case (row)
                3'd0: bits = 5'b01110;
                3'd1: bits = 5'b10001;
                3'd2: bits = 5'b10001;
                3'd3: bits = 5'b01111;
                3'd4: bits = 5'b00001;
                3'd5: bits = 5'b00010;
                3'd6: bits = 5'b01100;
                default: bits = 5'b00000;
            endcase
            4'd10: case (row) // '.'
                3'd5: bits = 5'b01100;
                3'd6: bits = 5'b01100;
                default: bits = 5'b00000;
            endcase
            4'd11: case (row) // 'u'
                3'd2: bits = 5'b10001;
                3'd3: bits = 5'b10001;
                3'd4: bits = 5'b10001;
                3'd5: bits = 5'b10011;
                3'd6: bits = 5'b01101;
                default: bits = 5'b00000;
            endcase
            default: bits = 5'b00000; // space
        endcase
    end
endmodule
