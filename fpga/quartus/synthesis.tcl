# Compiles the project in build/fpga/quartus/, or in FPGA_BUILD when the
# environment sets it, and writes top.sof there.
package require ::quartus::project
package require ::quartus::flow

set tooldir [file dirname [file normalize [info script]]]
set basedir [file dirname [file dirname $tooldir]]
if {[info exists ::env(FPGA_BUILD)]} {
    set build [file normalize $::env(FPGA_BUILD)]
} else {
    set build [file join $basedir build fpga quartus]
}

file mkdir $build
cd $build

set proj [file tail $basedir]
set rev  "top"

if {[project_exists $proj]} {
    project_open $proj -revision $rev
} else {
    project_new $proj -revision $rev
}

# Quartus generates the IP output next to the .ip file, so use a copy in build/.
file copy -force [file join $tooldir ip pll.ip] [file join $build pll.ip]

set_global_assignment -name TOP_LEVEL_ENTITY top
set_global_assignment -name IP_FILE pll.ip
source [file join $basedir fpga rtl_files.tcl]

remove_all_global_assignments -name SYSTEMVERILOG_FILE
set_global_assignment -name SYSTEMVERILOG_FILE [file join $tooldir rtl top.sv]
set_global_assignment -name SYSTEMVERILOG_FILE [file join $tooldir rtl sdram.sv]
foreach file [rtl_files $basedir $tooldir] {
    set_global_assignment -name SYSTEMVERILOG_FILE $file
}
remove_all_global_assignments -name SDC_FILE
set_global_assignment -name SDC_FILE [file join $tooldir constraints top.sdc]

set_global_assignment -name FAMILY "Agilex 3"
set_global_assignment -name DEVICE A3CZ135BB18AE7S
set_global_assignment -name NUM_PARALLEL_PROCESSORS ALL
set_global_assignment -name DEVICE_FILTER_PACKAGE VPBGA

source [file join $tooldir constraints pins.tcl]

if {[catch {execute_flow -compile} err]} {
    post_message -type error "Compile failed: $err"
    project_close
    qexit -error
}

project_close
qexit -success
