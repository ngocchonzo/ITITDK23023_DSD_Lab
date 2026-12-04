# Timing constraints (generated). Board clock 50 MHz.
create_clock -name CLK50 -period 20.000 [get_ports {MAX10_CLK1_50}]
derive_pll_clocks
derive_clock_uncertainty
# switches, buttons, UART RX and header inputs are asynchronous (synchronized in the design);
# LEDs, displays and serial outputs are slow compared with the clock
set_false_path -from [remove_from_collection [all_inputs] [get_ports {MAX10_CLK1_50}]]
set_false_path -to [all_outputs]
