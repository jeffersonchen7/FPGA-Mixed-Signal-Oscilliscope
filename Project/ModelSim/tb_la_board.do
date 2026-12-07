quit -sim
vlib work
vlog ../*.v
vlog ../partner/*.v
vlog *.v
vsim work.tb_la_board -Lf 220model -Lf altera_mf_ver -Lf verilog
configure wave -signalnamewidth 1
add wave /tb_la_board/KEY /tb_la_board/SW
add wave -radix unsigned /tb_la_board/DUT/C/u_cap_fsm/y_Q
add wave /tb_la_board/DUT/C/u_cap_fsm/wr_en
add wave -radix unsigned /tb_la_board/DUT/C/u_cap_fsm/wr_addr
add wave /tb_la_board/DUT/busy /tb_la_board/DUT/done
add wave -radix unsigned /tb_la_board/DUT/h_cnt /tb_la_board/DUT/v_cnt
add wave -radix unsigned /tb_la_board/DUT/rd_addr
add wave -radix binary /tb_la_board/DUT/rd_data
add wave -radix unsigned /tb_la_board/DUT/cursor_x
add wave -radix binary /tb_la_board/DUT/cursor_byte
add wave -radix unsigned /tb_la_board/G /tb_la_board/R
run -all
wave zoom full
