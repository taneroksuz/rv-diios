# Synthesizes, implements and writes build/fpga/vivado/top.bit.
set tooldir [file dirname [file normalize [info script]]]
set basedir [file dirname [file dirname $tooldir]]
set build   [file join $basedir build fpga vivado]

file mkdir $build
cd $build

source [file join $basedir fpga rtl_files.tcl]

foreach file [rtl_files $basedir $tooldir] {
    read_verilog -sv $file
}
read_verilog -sv [file join $tooldir rtl ddr2.sv]
read_verilog -sv [file join $tooldir rtl top.sv]

set_part xc7a100tcsg324-1
set_property board_part digilentinc.com:nexys4_ddr:part0:1.1 [current_project]

read_xdc [file join $tooldir constraints top.xdc]
read_xdc [file join $tooldir constraints ddr2.xdc]

# Vivado generates the IP output next to the .xci, so work on a copy in build/.
file mkdir [file join $build ip pll]
file copy -force [file join $tooldir ip pll pll.xci] [file join $build ip pll pll.xci]
read_ip [file join $build ip pll pll.xci]

generate_target all [get_ips pll]

set_property GENERATE_SYNTH_CHECKPOINT true [get_files [file join $build ip pll pll.xci]]

synth_ip [get_ips pll]

synth_design -top top

set_param pwropt.maxFaninFanoutToNetRatio 0
opt_design
place_design
route_design

report_utilization
report_timing
write_bitstream -force [file join $build top.bit]
