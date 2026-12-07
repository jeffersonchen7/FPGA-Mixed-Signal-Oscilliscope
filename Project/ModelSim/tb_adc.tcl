quit -sim
vlib work
vlog ../*.v
vlog *.v
vsim work.tb_adc -Lf 220model -Lf altera_mf_ver -Lf verilog
add wave clk reset vin L/adc_convst L/adc_sck L/adc_sdi L/adc_sdo s1 v1
run -all
