# Clock and reset
set_property -dict { PACKAGE_PIN E3   IOSTANDARD LVCMOS33 } [get_ports { clock }]
set_property -dict { PACKAGE_PIN C12  IOSTANDARD LVCMOS33 } [get_ports { reset }]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports { clock }]

# UART0 (USB-UART, boot)
set_property -dict { PACKAGE_PIN C4   IOSTANDARD LVCMOS33 } [get_ports { uart0_rx }]
set_property -dict { PACKAGE_PIN D4   IOSTANDARD LVCMOS33 } [get_ports { uart0_tx }]

# UART1 (Pmod JA 2-3, console)
set_property -dict { PACKAGE_PIN D18  IOSTANDARD LVCMOS33 } [get_ports { uart1_tx }]
set_property -dict { PACKAGE_PIN E18  IOSTANDARD LVCMOS33 } [get_ports { uart1_rx }]

# SPI (Pmod JB 1-4)
set_property -dict { PACKAGE_PIN D14  IOSTANDARD LVCMOS33 } [get_ports { spi_ss }]
set_property -dict { PACKAGE_PIN F16  IOSTANDARD LVCMOS33 } [get_ports { spi_mosi }]
set_property -dict { PACKAGE_PIN G16  IOSTANDARD LVCMOS33 } [get_ports { spi_miso }]
set_property -dict { PACKAGE_PIN H14  IOSTANDARD LVCMOS33 } [get_ports { spi_sclk }]

# I2C (Pmod JC 3-4)
set_property -dict { PACKAGE_PIN J2   IOSTANDARD LVCMOS33 } [get_ports { i2c_scl }]
set_property -dict { PACKAGE_PIN G6   IOSTANDARD LVCMOS33 } [get_ports { i2c_sda }]
set_property PULLUP true [get_ports { i2c_scl i2c_sda }]

# PWM (Pmod JD 1-4)
set_property -dict { PACKAGE_PIN H4   IOSTANDARD LVCMOS33 } [get_ports { pwm_o[0] }]
set_property -dict { PACKAGE_PIN H1   IOSTANDARD LVCMOS33 } [get_ports { pwm_o[1] }]
set_property -dict { PACKAGE_PIN G1   IOSTANDARD LVCMOS33 } [get_ports { pwm_o[2] }]
set_property -dict { PACKAGE_PIN G3   IOSTANDARD LVCMOS33 } [get_ports { pwm_o[3] }]

# JTAG (Pmod JA 7-10)
set_property -dict { PACKAGE_PIN D17  IOSTANDARD LVCMOS33 } [get_ports { jtag_tck }]
set_property -dict { PACKAGE_PIN E17  IOSTANDARD LVCMOS33 } [get_ports { jtag_tms }]
set_property -dict { PACKAGE_PIN F18  IOSTANDARD LVCMOS33 } [get_ports { jtag_tdi }]
set_property -dict { PACKAGE_PIN G18  IOSTANDARD LVCMOS33 } [get_ports { jtag_tdo }]
set_property PULLUP true [get_ports { jtag_tck jtag_tms jtag_tdi }]

# GPIO (Pmod JB 7-10, JC 7-10, JD 7-10, JXADC 1-4)
set_property -dict { PACKAGE_PIN E16  IOSTANDARD LVCMOS33 } [get_ports { gpio[0] }]
set_property -dict { PACKAGE_PIN F13  IOSTANDARD LVCMOS33 } [get_ports { gpio[1] }]
set_property -dict { PACKAGE_PIN G13  IOSTANDARD LVCMOS33 } [get_ports { gpio[2] }]
set_property -dict { PACKAGE_PIN H16  IOSTANDARD LVCMOS33 } [get_ports { gpio[3] }]
set_property -dict { PACKAGE_PIN E7   IOSTANDARD LVCMOS33 } [get_ports { gpio[4] }]
set_property -dict { PACKAGE_PIN J3   IOSTANDARD LVCMOS33 } [get_ports { gpio[5] }]
set_property -dict { PACKAGE_PIN J4   IOSTANDARD LVCMOS33 } [get_ports { gpio[6] }]
set_property -dict { PACKAGE_PIN E6   IOSTANDARD LVCMOS33 } [get_ports { gpio[7] }]
set_property -dict { PACKAGE_PIN H2   IOSTANDARD LVCMOS33 } [get_ports { gpio[8] }]
set_property -dict { PACKAGE_PIN G4   IOSTANDARD LVCMOS33 } [get_ports { gpio[9] }]
set_property -dict { PACKAGE_PIN G2   IOSTANDARD LVCMOS33 } [get_ports { gpio[10] }]
set_property -dict { PACKAGE_PIN F3   IOSTANDARD LVCMOS33 } [get_ports { gpio[11] }]
set_property -dict { PACKAGE_PIN A13  IOSTANDARD LVCMOS33 } [get_ports { gpio[12] }]
set_property -dict { PACKAGE_PIN A15  IOSTANDARD LVCMOS33 } [get_ports { gpio[13] }]
set_property -dict { PACKAGE_PIN B16  IOSTANDARD LVCMOS33 } [get_ports { gpio[14] }]
set_property -dict { PACKAGE_PIN B18  IOSTANDARD LVCMOS33 } [get_ports { gpio[15] }]

# DDR2 calibration done (LED16 blue)
set_property -dict { PACKAGE_PIN R12  IOSTANDARD LVCMOS33 } [get_ports { ddr2_complete }]
