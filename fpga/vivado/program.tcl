# Programs top.bit of build/fpga/vivado/, or of FPGA_BUILD when the
# environment sets it, into the first device of the JTAG chain.
# VIVADO_HW_TARGET selects the hardware target when more than one is present.
set tooldir [file dirname [file normalize [info script]]]
set basedir [file dirname [file dirname $tooldir]]
if {[info exists ::env(FPGA_BUILD)]} {
    set bitfile [file join [file normalize $::env(FPGA_BUILD)] top.bit]
} else {
    set bitfile [file join $basedir build fpga vivado top.bit]
}

if {![file exists $bitfile]} {
    puts "ERROR: $bitfile does not exist, run the synthesis first"
    exit 1
}

open_hw_manager

if { [catch {connect_hw_server} ] } {
    disconnect_hw_server
    connect_hw_server
}

if { [info exists ::env(VIVADO_HW_TARGET) ] } {
    set Target $::env(VIVADO_HW_TARGET)
    open_hw_target [get_hw_targets $Target]
} else {
    open_hw_target
}

set Device [lindex [get_hw_devices] 0]
current_hw_device $Device
refresh_hw_device -update_hw_probes false $Device
set_property PROGRAM.FILE $bitfile $Device
program_hw_devices $Device
refresh_hw_device $Device
disconnect_hw_server
