catch {quit -sim}
if {![file exists work]} {vlib work}
vmap work work
vlog rtl/mux2.v tb/tb_mux2.v
vsim work.tb_mux2
catch {delete wave *}
add wave sim:/tb_mux2/*
run -all
wave zoomfull
