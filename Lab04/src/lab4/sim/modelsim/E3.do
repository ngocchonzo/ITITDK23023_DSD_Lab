catch {quit -sim}
if {![file exists work]} {vlib work}
vmap work work
vlog rtl/flopenr.v rtl/adder.v rtl/pc_inc.v tb/tb_pc_inc.v
vsim work.tb_pc_inc
catch {delete wave *}
add wave sim:/tb_pc_inc/clk
add wave sim:/tb_pc_inc/reset
add wave sim:/tb_pc_inc/en
add wave sim:/tb_pc_inc/pc
add wave sim:/tb_pc_inc/pcplus4
add wave sim:/tb_pc_inc/exp_pc
run -all
wave zoomfull
