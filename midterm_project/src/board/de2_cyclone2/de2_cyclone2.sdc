# ============================================================================
# Timing constraints for Terasic DE2 Cyclone II
# CLOCK_50 = 50 MHz, period = 20 ns
# ============================================================================

create_clock -name CLOCK_50 -period 20.000 [get_ports {CLOCK_50}]

derive_pll_clocks
derive_clock_uncertainty

# Push buttons and switches are asynchronous to CLOCK_50.
set_false_path -from [remove_from_collection [all_inputs] \
    [get_ports {CLOCK_50}]]

# LEDs and seven-segment displays are slow board outputs.
set_false_path -to [all_outputs]