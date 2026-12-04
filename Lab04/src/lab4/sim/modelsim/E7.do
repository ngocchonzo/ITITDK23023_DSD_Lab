catch {quit -sim}
if {![file exists work]} {vlib work}
vmap work work
vlog rtl/regfile.v tb/tb_regfile.v
vsim work.tb_regfile
catch {delete wave *}
add wave sim:/tb_regfile/clk
add wave sim:/tb_regfile/we3
add wave sim:/tb_regfile/ra1
add wave sim:/tb_regfile/ra2
add wave sim:/tb_regfile/wa3
add wave sim:/tb_regfile/wd3
add wave sim:/tb_regfile/rd1
add wave sim:/tb_regfile/rd2
add wave sim:/tb_regfile/rd3
run -all
wave zoomfull
