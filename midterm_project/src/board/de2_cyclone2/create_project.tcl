# ============================================================================
# Create and compile the Quartus project for:
# Terasic DE2 - Cyclone II EP2C35F672C6
#
# Run:
# quartus_sh -t create_project.tcl
# ============================================================================

load_package flow

set project_name t5_apb_timer_de2_cyclone2
set script_dir [file dirname [file normalize [info script]]]
set rtl_dir    [file normalize [file join $script_dir .. .. rtl]]

cd $script_dir

project_new $project_name -overwrite

set_global_assignment -name FAMILY "Cyclone II"
set_global_assignment -name DEVICE EP2C35F672C6
set_global_assignment -name TOP_LEVEL_ENTITY de2_cyclone2_top

set_global_assignment -name PROJECT_OUTPUT_DIRECTORY output_files
set_global_assignment -name RESERVE_ALL_UNUSED_PINS "AS INPUT TRI-STATED"

# RTL source files.
foreach module_name {
    sync_2ff
    rst_sync
    hex7seg
    timer32
    pwm4
    intc8
    apb_timer
    apb_master
    apb_prog_seq
    timer_demo_rom
    timer_system
} {
    set source_file [file join $rtl_dir "${module_name}.v"]
    set_global_assignment -name VERILOG_FILE $source_file
}

# DE2 top-level and timing constraints.
set_global_assignment -name VERILOG_FILE \
    [file join $script_dir de2_cyclone2_top.v]

set_global_assignment -name SDC_FILE \
    [file join $script_dir de2_cyclone2.sdc]

# Import pin locations from the supplied DE2 CSV file.
source [file join $script_dir de2_cyclone2_pins.tcl]

export_assignments
execute_flow -compile

project_close