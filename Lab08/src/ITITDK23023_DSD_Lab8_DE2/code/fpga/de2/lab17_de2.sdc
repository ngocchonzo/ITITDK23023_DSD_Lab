# Board oscillator: 50 MHz.
create_clock -name CLOCK_50 -period 20.000 [get_ports {CLOCK_50}]
# Conservative 1 MHz CPU/demo timing check, NOT the physical STEP/run frequency.
# Use the clock-only buffer output after fitting; pre-fit analysis uses its input net.
set de2_check [get_nets -nowarn {g_cpu.board|cpu_clk~clkctrl}]
if {[get_collection_size $de2_check] == 0} { set de2_check [get_nets -nowarn {g_cpu.board|cpu_clk}] }
if {[get_collection_size $de2_check] != 1} { error "CPU/demo clock net missing or ambiguous" }
create_clock -name CPU_CHECK_1MHZ -period 1000.000 $de2_check
# Actual LAB17 DIV=23: 50 MHz / 2^24 = 2.980232 Hz. RTL divider is unchanged.
derive_clock_uncertainty
# Buttons and switches are manually held asynchronous controls, not synchronous data buses.
# No blanket false-path exceptions or fabricated I/O delay values are applied.
# Review unconstrained I/O/reset/synchronizer paths and timing reports before making Fmax claims.
