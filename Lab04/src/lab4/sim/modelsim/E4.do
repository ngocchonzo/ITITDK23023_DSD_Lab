catch {quit -sim}
if {![file exists work]} {vlib work}
vmap work work
file copy -force prog/lab4_prog.dat lab4_prog.dat
vlog rtl/imem.v tb/tb_imem.v
vsim work.tb_imem
catch {delete wave *}
add wave sim:/tb_imem/a
add wave sim:/tb_imem/rd
run -all
wave zoomfull
