catch {quit -sim}
if {![file exists work]} {vlib work}
vmap work work
vlog rtl/dmem.v tb/tb_dmem.v
vsim work.tb_dmem
catch {delete wave *}
add wave sim:/tb_dmem/clk
add wave sim:/tb_dmem/we
add wave sim:/tb_dmem/a
add wave sim:/tb_dmem/wd
add wave sim:/tb_dmem/rd
run -all
wave zoomfull
