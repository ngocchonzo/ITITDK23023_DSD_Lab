catch {quit -sim}
if {![file exists work]} {vlib work}
vmap work work
vlog rtl/regfile.v rtl/alu.v rtl/mux2.v rtl/rtype_dp.v tb/tb_rtype_dp.v
vsim work.tb_rtype_dp
catch {delete wave *}
add wave sim:/tb_rtype_dp/clk
add wave sim:/tb_rtype_dp/we
add wave sim:/tb_rtype_dp/load
add wave sim:/tb_rtype_dp/rs
add wave sim:/tb_rtype_dp/rt
add wave sim:/tb_rtype_dp/rd
add wave sim:/tb_rtype_dp/alucontrol
add wave sim:/tb_rtype_dp/imm
add wave sim:/tb_rtype_dp/srca
add wave sim:/tb_rtype_dp/srcb
add wave sim:/tb_rtype_dp/aluout
add wave sim:/tb_rtype_dp/rdval
add wave sim:/tb_rtype_dp/zero
run -all
wave zoomfull
