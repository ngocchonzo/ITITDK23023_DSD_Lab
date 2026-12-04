catch {quit -sim}
if {![file exists work]} {vlib work}
vmap work work
file copy -force prog/lab4_prog.dat lab4_prog.dat
vlog rtl/flopenr.v rtl/adder.v rtl/pc_inc.v rtl/imem.v rtl/fetch.v tb/tb_fetch.v
vsim work.tb_fetch
catch {delete wave *}
add wave sim:/tb_fetch/clk
add wave sim:/tb_fetch/reset
add wave sim:/tb_fetch/en
add wave sim:/tb_fetch/pc
add wave sim:/tb_fetch/instr
add wave sim:/tb_fetch/cycle
run -all
wave zoomfull
