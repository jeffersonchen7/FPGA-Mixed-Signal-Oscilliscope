quit -sim
vlib work
vlog ../*.v
vlog *.v
vsim work.tb_adc -Lf 220model -Lf altera_mf_ver -Lf verilog
configure wave -signalnamewidth 1
add wave -divider "Clock & Control"
add wave /tb_adc/clk /tb_adc/reset
add wave -radix unsigned /tb_adc/vin
add wave -divider "LTC2308 Pins"
add wave /tb_adc/L/adc_convst /tb_adc/L/adc_sck /tb_adc/L/adc_sdi /tb_adc/L/adc_sdo
add wave -divider "Controller"
add wave -radix unsigned /tb_adc/L/cnt /tb_adc/L/nbits
add wave -radix binary /tb_adc/L/shift /tb_adc/L/cfg
add wave /tb_adc/L/reading
add wave -divider "Result"
add wave -radix hex /tb_adc/s1
add wave /tb_adc/v1
run -all
wave zoom range 7600ns 10140ns
