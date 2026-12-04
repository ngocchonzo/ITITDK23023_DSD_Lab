# de2_115.sdc - timing constraints for the Terasic DE2-115
create_clock -name CLOCK_50 -period 20.000 [get_ports {CLOCK_50}]
derive_clock_uncertainty
