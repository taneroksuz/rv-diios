create_clock -period "50MHz" [get_ports clock]
derive_clock_uncertainty
set_false_path -to [get_registers {sdram_comp|sdram_reset[0]}]
