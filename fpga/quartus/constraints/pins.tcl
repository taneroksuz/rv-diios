#============================================================
# CLOCK
#============================================================
set_instance_assignment -name IO_STANDARD "1.2-V" -to CLOCK0_50
set_location_assignment PIN_K43  -to CLOCK0_50

#============================================================
# KEY
#============================================================
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to KEY[0]
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to KEY[1]
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to KEY[2]
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to KEY[3]
set_location_assignment PIN_K26  -to KEY[0]
set_location_assignment PIN_K27  -to KEY[1]
set_location_assignment PIN_BK10 -to KEY[2]
set_location_assignment PIN_W12  -to KEY[3]

#============================================================
# SW
#============================================================
set_instance_assignment -name IO_STANDARD "1.2-V" -to SW[0]
set_instance_assignment -name IO_STANDARD "1.2-V" -to SW[1]
set_instance_assignment -name IO_STANDARD "1.2-V" -to SW[2]
set_instance_assignment -name IO_STANDARD "1.2-V" -to SW[3]
set_instance_assignment -name IO_STANDARD "1.2-V" -to SW[4]
set_instance_assignment -name IO_STANDARD "1.2-V" -to SW[5]
set_instance_assignment -name IO_STANDARD "1.2-V" -to SW[6]
set_instance_assignment -name IO_STANDARD "1.2-V" -to SW[7]
set_instance_assignment -name IO_STANDARD "1.2-V" -to SW[8]
set_instance_assignment -name IO_STANDARD "1.2-V" -to SW[9]
set_location_assignment PIN_A37  -to SW[0]
set_location_assignment PIN_B37  -to SW[1]
set_location_assignment PIN_B26  -to SW[2]
set_location_assignment PIN_A42  -to SW[3]
set_location_assignment PIN_K32  -to SW[4]
set_location_assignment PIN_A26  -to SW[5]
set_location_assignment PIN_B27  -to SW[6]
set_location_assignment PIN_A29  -to SW[7]
set_location_assignment PIN_D32  -to SW[8]
set_location_assignment PIN_A34  -to SW[9]

#============================================================
# LED
#============================================================
set_instance_assignment -name IO_STANDARD "1.2-V" -to LEDR[0]
set_instance_assignment -name IO_STANDARD "1.2-V" -to LEDR[1]
set_instance_assignment -name IO_STANDARD "1.2-V" -to LEDR[2]
set_instance_assignment -name IO_STANDARD "1.2-V" -to LEDR[3]
set_instance_assignment -name IO_STANDARD "1.2-V" -to LEDR[4]
set_instance_assignment -name IO_STANDARD "1.2-V" -to LEDR[5]
set_instance_assignment -name IO_STANDARD "1.2-V" -to LEDR[6]
set_instance_assignment -name IO_STANDARD "1.2-V" -to LEDR[7]
set_instance_assignment -name IO_STANDARD "1.2-V" -to LEDR[8]
set_instance_assignment -name IO_STANDARD "1.2-V" -to LEDR[9]
set_location_assignment PIN_B39  -to LEDR[0]
set_location_assignment PIN_B42  -to LEDR[1]
set_location_assignment PIN_K35  -to LEDR[2]
set_location_assignment PIN_F32  -to LEDR[3]
set_location_assignment PIN_A19  -to LEDR[4]
set_location_assignment PIN_B24  -to LEDR[5]
set_location_assignment PIN_A24  -to LEDR[6]
set_location_assignment PIN_A44  -to LEDR[7]
set_location_assignment PIN_B34  -to LEDR[8]
set_location_assignment PIN_D40  -to LEDR[9]

#============================================================
# SDRAM
#============================================================
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_CLK
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_CKE
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_ADDR[0]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_ADDR[1]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_ADDR[2]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_ADDR[3]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_ADDR[4]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_ADDR[5]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_ADDR[6]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_ADDR[7]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_ADDR[8]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_ADDR[9]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_ADDR[10]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_ADDR[11]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_ADDR[12]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_BA[0]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_BA[1]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[0]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[1]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[2]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[3]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[4]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[5]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[6]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[7]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[8]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[9]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[10]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[11]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[12]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[13]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[14]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[15]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[16]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[17]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[18]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[19]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[20]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[21]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[22]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[23]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[24]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[25]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[26]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[27]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[28]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[29]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[30]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQ[31]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_CS_n
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_WE_n
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_CAS_n
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_RAS_n
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQM[0]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQM[1]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQM[2]
set_instance_assignment -name IO_STANDARD "1.8-V LVCMOS" -to DRAM_DQM[3]
set_location_assignment PIN_BK32 -to DRAM_CLK
set_location_assignment PIN_BH40 -to DRAM_CKE
set_location_assignment PIN_BN26 -to DRAM_ADDR[0]
set_location_assignment PIN_BH27 -to DRAM_ADDR[1]
set_location_assignment PIN_BM26 -to DRAM_ADDR[2]
set_location_assignment PIN_BH18 -to DRAM_ADDR[3]
set_location_assignment PIN_BH26 -to DRAM_ADDR[4]
set_location_assignment PIN_BK18 -to DRAM_ADDR[5]
set_location_assignment PIN_BH21 -to DRAM_ADDR[6]
set_location_assignment PIN_BH32 -to DRAM_ADDR[7]
set_location_assignment PIN_BK26 -to DRAM_ADDR[8]
set_location_assignment PIN_BH35 -to DRAM_ADDR[9]
set_location_assignment PIN_BN27 -to DRAM_ADDR[10]
set_location_assignment PIN_BN29 -to DRAM_ADDR[11]
set_location_assignment PIN_BM24 -to DRAM_ADDR[12]
set_location_assignment PIN_BH43 -to DRAM_BA[0]
set_location_assignment PIN_BM29 -to DRAM_BA[1]
set_location_assignment PIN_BM51 -to DRAM_DQ[0]
set_location_assignment PIN_BM50 -to DRAM_DQ[1]
set_location_assignment PIN_BK50 -to DRAM_DQ[2]
set_location_assignment PIN_BN47 -to DRAM_DQ[3]
set_location_assignment PIN_BM47 -to DRAM_DQ[4]
set_location_assignment PIN_BH50 -to DRAM_DQ[5]
set_location_assignment PIN_BL51 -to DRAM_DQ[6]
set_location_assignment PIN_BH46 -to DRAM_DQ[7]
set_location_assignment PIN_BN37 -to DRAM_DQ[8]
set_location_assignment PIN_BM37 -to DRAM_DQ[9]
set_location_assignment PIN_BN39 -to DRAM_DQ[10]
set_location_assignment PIN_BM44 -to DRAM_DQ[11]
set_location_assignment PIN_BM42 -to DRAM_DQ[12]
set_location_assignment PIN_BM45 -to DRAM_DQ[13]
set_location_assignment PIN_BN42 -to DRAM_DQ[14]
set_location_assignment PIN_BN45 -to DRAM_DQ[15]
set_location_assignment PIN_BM9  -to DRAM_DQ[16]
set_location_assignment PIN_BC1  -to DRAM_DQ[17]
set_location_assignment PIN_BN5  -to DRAM_DQ[18]
set_location_assignment PIN_BJ1  -to DRAM_DQ[19]
set_location_assignment PIN_BJ2  -to DRAM_DQ[20]
set_location_assignment PIN_BG2  -to DRAM_DQ[21]
set_location_assignment PIN_BC2  -to DRAM_DQ[22]
set_location_assignment PIN_BG1  -to DRAM_DQ[23]
set_location_assignment PIN_BN8  -to DRAM_DQ[24]
set_location_assignment PIN_BN11 -to DRAM_DQ[25]
set_location_assignment PIN_BM8  -to DRAM_DQ[26]
set_location_assignment PIN_BM14 -to DRAM_DQ[27]
set_location_assignment PIN_BM11 -to DRAM_DQ[28]
set_location_assignment PIN_BN16 -to DRAM_DQ[29]
set_location_assignment PIN_BN14 -to DRAM_DQ[30]
set_location_assignment PIN_BM19 -to DRAM_DQ[31]
set_location_assignment PIN_BN34 -to DRAM_CS_n
set_location_assignment PIN_BM34 -to DRAM_WE_n
set_location_assignment PIN_BK40 -to DRAM_CAS_n
set_location_assignment PIN_BM31 -to DRAM_RAS_n
set_location_assignment PIN_BE4  -to DRAM_DQM[0]
set_location_assignment PIN_BA2  -to DRAM_DQM[1]
set_location_assignment PIN_BE6  -to DRAM_DQM[2]
set_location_assignment PIN_BD1  -to DRAM_DQM[3]

#============================================================
# UART
#============================================================
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to FPGA_UART_TX
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to FPGA_UART_RX
set_location_assignment PIN_J1   -to FPGA_UART_TX
set_location_assignment PIN_BH10 -to FPGA_UART_RX

#============================================================
# I2C for HDMI and ADC
#============================================================
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to FPGA_I2C_SCL
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to FPGA_I2C_SDA
set_location_assignment PIN_M2   -to FPGA_I2C_SCL
set_location_assignment PIN_N2   -to FPGA_I2C_SDA

#============================================================
# GPIO
#============================================================
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to GPIO_D[0]
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to GPIO_D[1]
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to GPIO_D[2]
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to GPIO_D[3]
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to GPIO_D[4]
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to GPIO_D[5]
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to GPIO_D[6]
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to GPIO_D[7]
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to GPIO_D[8]
set_instance_assignment -name IO_STANDARD "3.3-V LVCMOS" -to GPIO_D[9]
set_location_assignment PIN_B3   -to GPIO_D[0]
set_location_assignment PIN_C2   -to GPIO_D[1]
set_location_assignment PIN_D18  -to GPIO_D[2]
set_location_assignment PIN_F3   -to GPIO_D[3]
set_location_assignment PIN_W9   -to GPIO_D[4]
set_location_assignment PIN_K7   -to GPIO_D[5]
set_location_assignment PIN_F7   -to GPIO_D[6]
set_location_assignment PIN_H7   -to GPIO_D[7]
set_location_assignment PIN_B8   -to GPIO_D[8]
set_location_assignment PIN_B5   -to GPIO_D[9]
