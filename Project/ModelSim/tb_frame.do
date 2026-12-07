quit -sim
vlib work
vlog ../*.v
vlog ../partner/*.v
vlog *.v
vsim work.tb_frame -Lf 220model -Lf altera_mf_ver -Lf verilog
run -all
