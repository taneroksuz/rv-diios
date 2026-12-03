# Returns the sources listed in rtl/files.f as paths relative to fpga/<tool>/.
# A file in fpga/<tool>/ with the same name replaces the RTL file, e.g. the
# board specific configure.sv and tim.sv.
proc rtl_files {} {
    set files {}
    set fh [open ../../rtl/files.f r]
    foreach line [split [read $fh] "\n"] {
        set line [string trim [lindex [split $line "#"] 0]]
        if {$line eq ""} {
            continue
        }
        set name [file tail $line]
        if {[file exists $name]} {
            lappend files $name
        } else {
            lappend files [file join ../.. $line]
        }
    }
    close $fh
    return $files
}
