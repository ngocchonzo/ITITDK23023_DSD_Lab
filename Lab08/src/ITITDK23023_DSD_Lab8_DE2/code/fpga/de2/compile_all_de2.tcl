# Run from code/fpga/de2/: quartus_sh -t compile_all_de2.tcl
package require ::quartus::project
package require ::quartus::flow
cd [file dirname [info script]]
foreach lab {0 1 2 3 5 17} {
    set name lab${lab}_de2
    project_open $name -force
    set failed [catch {execute_flow -compile} message]
    project_close
    if {$failed} { error "$name failed: $message" }
    puts "PASS build $name"
}
