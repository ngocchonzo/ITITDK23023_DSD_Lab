catch {quit -sim}
if {![file exists work]} {vlib work}
vmap work work
vlog rtl/adder.v tb/tb_adder.v
vsim work.tb_adder
catch {delete wave *}
add wave sim:/tb_adder/*
run -all
wave zoomfull
