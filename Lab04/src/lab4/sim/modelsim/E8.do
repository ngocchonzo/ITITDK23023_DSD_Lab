catch {quit -sim}
if {![file exists work]} {vlib work}
vmap work work
file copy -force tb/alu.tv alu.tv
vlog rtl/alu.v tb/tb_alu.v
vsim work.tb_alu
catch {delete wave *}
add wave sim:/tb_alu/alucontrol
add wave sim:/tb_alu/a
add wave sim:/tb_alu/b
add wave sim:/tb_alu/result
add wave sim:/tb_alu/zero
run -all
wave zoomfull
