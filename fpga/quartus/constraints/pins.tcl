#============================================================
# CLOCK AND RESET
#============================================================
set_instance_assignment -name IO_STANDARD "1.2-V" -to clock
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to reset
set_location_assignment PIN_K43  -to clock
set_location_assignment PIN_K26  -to reset

#============================================================
# UART0 (USB-UART, boot)
#============================================================
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to uart0_rx
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to uart0_tx
set_location_assignment PIN_BH10 -to uart0_rx
set_location_assignment PIN_J1   -to uart0_tx

#============================================================
# UART1 (GPIO_D[0..1])
#============================================================
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to uart1_tx
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to uart1_rx
set_location_assignment PIN_B3   -to uart1_tx
set_location_assignment PIN_C2   -to uart1_rx

#============================================================
# SPI (GPIO_D[2..5])
#============================================================
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to spi_ss
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to spi_mosi
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to spi_miso
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to spi_sclk
set_location_assignment PIN_D18  -to spi_ss
set_location_assignment PIN_F3   -to spi_mosi
set_location_assignment PIN_W9   -to spi_miso
set_location_assignment PIN_K7   -to spi_sclk

#============================================================
# I2C (GPIO_D[6..7])
#============================================================
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to i2c_scl
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to i2c_sda
set_location_assignment PIN_F7   -to i2c_scl
set_location_assignment PIN_H7   -to i2c_sda
set_instance_assignment -name WEAK_PULL_UP_RESISTOR ON -to i2c_scl
set_instance_assignment -name WEAK_PULL_UP_RESISTOR ON -to i2c_sda

#============================================================
# GPIO (GPIO_D[8..23])
#============================================================
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to gpio[0]
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to gpio[1]
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to gpio[2]
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to gpio[3]
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to gpio[4]
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to gpio[5]
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to gpio[6]
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to gpio[7]
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to gpio[8]
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to gpio[9]
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to gpio[10]
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to gpio[11]
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to gpio[12]
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to gpio[13]
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to gpio[14]
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to gpio[15]
set_location_assignment PIN_B8   -to gpio[0]
set_location_assignment PIN_B5   -to gpio[1]
set_location_assignment PIN_K10  -to gpio[2]
set_location_assignment PIN_F10  -to gpio[3]
set_location_assignment PIN_F13  -to gpio[4]
set_location_assignment PIN_D10  -to gpio[5]
set_location_assignment PIN_K13  -to gpio[6]
set_location_assignment PIN_H13  -to gpio[7]
set_location_assignment PIN_U9   -to gpio[8]
set_location_assignment PIN_D3   -to gpio[9]
set_location_assignment PIN_B11  -to gpio[10]
set_location_assignment PIN_A9   -to gpio[11]
set_location_assignment PIN_B14  -to gpio[12]
set_location_assignment PIN_A11  -to gpio[13]
set_location_assignment PIN_U12  -to gpio[14]
set_location_assignment PIN_A14  -to gpio[15]

#============================================================
# PWM (GPIO_D[24..27])
#============================================================
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to pwm_o[0]
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to pwm_o[1]
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to pwm_o[2]
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to pwm_o[3]
set_location_assignment PIN_B19  -to pwm_o[0]
set_location_assignment PIN_B16  -to pwm_o[1]
set_location_assignment PIN_F18  -to pwm_o[2]
set_location_assignment PIN_P9   -to pwm_o[3]

#============================================================
# JTAG (GPIO_D[28..31])
#============================================================
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to jtag_tck
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to jtag_tms
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to jtag_tdi
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to jtag_tdo
set_location_assignment PIN_F26  -to jtag_tck
set_location_assignment PIN_D26  -to jtag_tms
set_location_assignment PIN_K21  -to jtag_tdi
set_location_assignment PIN_F21  -to jtag_tdo
set_instance_assignment -name WEAK_PULL_UP_RESISTOR ON -to jtag_tck
set_instance_assignment -name WEAK_PULL_UP_RESISTOR ON -to jtag_tms
set_instance_assignment -name WEAK_PULL_UP_RESISTOR ON -to jtag_tdi

#============================================================
# SDRAM
#============================================================
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_clk
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_cke
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_ba[0]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_ba[1]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_cs_n
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_we_n
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_cas_n
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_ras_n
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_sa[0]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_sa[1]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_sa[2]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_sa[3]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_sa[4]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_sa[5]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_sa[6]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_sa[7]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_sa[8]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_sa[9]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_sa[10]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_sa[11]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_sa[12]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dqm[0]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dqm[1]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dqm[2]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dqm[3]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[0]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[1]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[2]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[3]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[4]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[5]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[6]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[7]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[8]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[9]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[10]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[11]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[12]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[13]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[14]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[15]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[16]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[17]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[18]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[19]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[20]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[21]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[22]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[23]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[24]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[25]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[26]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[27]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[28]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[29]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[30]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to sdram_dq[31]
set_location_assignment PIN_BK32 -to sdram_clk
set_location_assignment PIN_BH40 -to sdram_cke
set_location_assignment PIN_BH43 -to sdram_ba[0]
set_location_assignment PIN_BM29 -to sdram_ba[1]
set_location_assignment PIN_BN34 -to sdram_cs_n
set_location_assignment PIN_BM34 -to sdram_we_n
set_location_assignment PIN_BK40 -to sdram_cas_n
set_location_assignment PIN_BM31 -to sdram_ras_n
set_location_assignment PIN_BN26 -to sdram_sa[0]
set_location_assignment PIN_BH27 -to sdram_sa[1]
set_location_assignment PIN_BM26 -to sdram_sa[2]
set_location_assignment PIN_BH18 -to sdram_sa[3]
set_location_assignment PIN_BH26 -to sdram_sa[4]
set_location_assignment PIN_BK18 -to sdram_sa[5]
set_location_assignment PIN_BH21 -to sdram_sa[6]
set_location_assignment PIN_BH32 -to sdram_sa[7]
set_location_assignment PIN_BK26 -to sdram_sa[8]
set_location_assignment PIN_BH35 -to sdram_sa[9]
set_location_assignment PIN_BN27 -to sdram_sa[10]
set_location_assignment PIN_BN29 -to sdram_sa[11]
set_location_assignment PIN_BM24 -to sdram_sa[12]
set_location_assignment PIN_BE4  -to sdram_dqm[0]
set_location_assignment PIN_BA2  -to sdram_dqm[1]
set_location_assignment PIN_BE6  -to sdram_dqm[2]
set_location_assignment PIN_BD1  -to sdram_dqm[3]
set_location_assignment PIN_BM51 -to sdram_dq[0]
set_location_assignment PIN_BM50 -to sdram_dq[1]
set_location_assignment PIN_BK50 -to sdram_dq[2]
set_location_assignment PIN_BN47 -to sdram_dq[3]
set_location_assignment PIN_BM47 -to sdram_dq[4]
set_location_assignment PIN_BH50 -to sdram_dq[5]
set_location_assignment PIN_BL51 -to sdram_dq[6]
set_location_assignment PIN_BH46 -to sdram_dq[7]
set_location_assignment PIN_BN37 -to sdram_dq[8]
set_location_assignment PIN_BM37 -to sdram_dq[9]
set_location_assignment PIN_BN39 -to sdram_dq[10]
set_location_assignment PIN_BM44 -to sdram_dq[11]
set_location_assignment PIN_BM42 -to sdram_dq[12]
set_location_assignment PIN_BM45 -to sdram_dq[13]
set_location_assignment PIN_BN42 -to sdram_dq[14]
set_location_assignment PIN_BN45 -to sdram_dq[15]
set_location_assignment PIN_BM9  -to sdram_dq[16]
set_location_assignment PIN_BC1  -to sdram_dq[17]
set_location_assignment PIN_BN5  -to sdram_dq[18]
set_location_assignment PIN_BJ1  -to sdram_dq[19]
set_location_assignment PIN_BJ2  -to sdram_dq[20]
set_location_assignment PIN_BG2  -to sdram_dq[21]
set_location_assignment PIN_BC2  -to sdram_dq[22]
set_location_assignment PIN_BG1  -to sdram_dq[23]
set_location_assignment PIN_BN8  -to sdram_dq[24]
set_location_assignment PIN_BN11 -to sdram_dq[25]
set_location_assignment PIN_BM8  -to sdram_dq[26]
set_location_assignment PIN_BM14 -to sdram_dq[27]
set_location_assignment PIN_BM11 -to sdram_dq[28]
set_location_assignment PIN_BN16 -to sdram_dq[29]
set_location_assignment PIN_BN14 -to sdram_dq[30]
set_location_assignment PIN_BM19 -to sdram_dq[31]
