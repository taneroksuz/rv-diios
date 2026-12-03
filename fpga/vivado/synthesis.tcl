source ../rtl_files.tcl

foreach file [rtl_files] {
    read_verilog -sv $file
}
read_verilog -sv ddr2.sv
read_verilog -sv top.sv

set_part xc7a100tcsg324-1
set_property board_part digilentinc.com:nexys4_ddr:part0:1.1 [current_project]

read_xdc top.xdc
read_xdc ddr2.xdc

read_ip ip/pll/pll.xci

generate_target all [get_ips pll]

set_property GENERATE_SYNTH_CHECKPOINT true [get_files ip/pll/pll.xci]

synth_ip [get_ips pll]

synth_design -top top

set_param pwropt.maxFaninFanoutToNetRatio 0
opt_design
place_design
route_design

report_utilization
report_timing
write_bitstream -force top.bit