catch {quit -sim}
if {![file exists work]} {vlib work}
vmap work work
vlog rtl/flopr.v rtl/flopenr.v tb/tb_flopenr.v
vsim work.tb_flopenr
catch {delete wave *}
add wave sim:/tb_flopenr/clk
add wave sim:/tb_flopenr/reset
add wave sim:/tb_flopenr/en
add wave sim:/tb_flopenr/d
add wave sim:/tb_flopenr/q
add wave sim:/tb_flopenr/qe
run -all
wave zoomfull
