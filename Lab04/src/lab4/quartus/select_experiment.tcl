# Usage (from quartus/): quartus_sh -t select_experiment.tcl 1
if {$argc != 1} {
  puts stderr "Usage: quartus_sh -t select_experiment.tcl <1..10>"
  exit 2
}
set exp [lindex $argv 0]
if {![string is integer -strict $exp] || $exp < 1 || $exp > 10} {
  puts stderr "Invalid experiment. Choose 1..10."
  exit 2
}
package require ::quartus::project
project_open lab4
set_global_assignment -name TOP_LEVEL_ENTITY lab4_e${exp}_top
export_assignments
project_close
puts "Selected Experiment $exp (lab4_e${exp}_top)."
