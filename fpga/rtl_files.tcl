# Returns the sources listed in rtl/files.f as absolute paths. A file in
# fpga/<tool>/rtl/ with the same name replaces the RTL file, e.g. the board
# specific configure.sv and tim.sv.
proc rtl_files {basedir tooldir} {
    set files {}
    set fh [open [file join $basedir rtl files.f] r]
    foreach line [split [read $fh] "\n"] {
        set line [string trim [lindex [split $line "#"] 0]]
        if {$line eq ""} {
            continue
        }
        set board [file join $tooldir rtl [file tail $line]]
        if {[file exists $board]} {
            lappend files $board
        } else {
            lappend files [file join $basedir $line]
        }
    }
    close $fh
    return $files
}
