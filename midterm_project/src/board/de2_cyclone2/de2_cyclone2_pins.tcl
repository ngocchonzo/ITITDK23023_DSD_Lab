# ============================================================================
# Import the required DE2 Cyclone II pin locations from:
# de2_cyclone2_pins.csv
# ============================================================================

set pins_file [file join \
    [file dirname [file normalize [info script]]] \
    de2_cyclone2_pins.csv]

if {![file exists $pins_file]} {
    error "Cannot find pin file: $pins_file"
}

set fp [open $pins_file r]

while {[gets $fp line] >= 0} {
    set line [string trim $line]

    # Import only the ports used by de2_cyclone2_top.
    if {[regexp {^(CLOCK_50|KEY\[[0-3]\]|SW\[[0-9]+\]|LEDR\[[0-9]+\]|LEDG\[[0-9]+\]|HEX[0-7]\[[0-6]\]),(PIN_[A-Za-z0-9]+)} \
        $line match port_name pin_name]} {

        set_location_assignment $pin_name -to $port_name

        set_instance_assignment \
            -name IO_STANDARD \
            "3.3-V LVTTL" \
            -to $port_name
    }
}

close $fp