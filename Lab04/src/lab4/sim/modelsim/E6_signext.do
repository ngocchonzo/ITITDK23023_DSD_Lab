catch {quit -sim}
if {![file exists work]} {vlib work}
vmap work work
vlog rtl/signext.v rtl/sl2.v tb/tb_signext.v
vsim work.tb_signext
catch {delete wave *}
add wave sim:/tb_signext/*
run -all
wave zoomfull
