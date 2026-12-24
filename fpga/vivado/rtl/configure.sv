package configure;
  timeunit 1ns;
  timeprecision 1ps;

  localparam HARDWARE = 1;

  localparam BUFFER_DEPTH = 4;

  localparam HAZARD_DEPTH = 4;

  localparam TIM_WIDTH = 32;
  localparam TIM_DEPTH = 1024;

  localparam RAM_DEPTH = 1;

  localparam BTAC_ENABLE = 1;
  localparam BTB_DEPTH   = 512;
  localparam BHT_DEPTH   = 1024;

  localparam SYS_FREQ = 100000000;  // 100MHz

  localparam CPU_FREQ = 25000000;  // 25MHz
  localparam PER_FREQ = 5000000;   // 5MHz
  localparam RTC_FREQ = 1000000;   // 1MHz
  localparam I2C_FREQ = 100000;    // 100kHz
  localparam BAUDRATE = 115200;

  localparam CLK_DIVIDER_CPU = SYS_FREQ / CPU_FREQ;
  localparam CLK_DIVIDER_PER = CPU_FREQ / (2 * PER_FREQ);
  localparam CLK_DIVIDER_I2C = CPU_FREQ / (4 * I2C_FREQ);
  localparam CLK_DIVIDER_RTC = CPU_FREQ / RTC_FREQ;
  localparam CLK_DIVIDER_BIT = CPU_FREQ / BAUDRATE;
  localparam WDT_TIMEOUT     = CPU_FREQ;

  localparam DDR2_REF_FREQ = 200000000;  // 200MHz
  localparam DDR2_MEM_FREQ = 125000000;  // 125MHz

  localparam DDR2_CLK_MULT   = 5;
  localparam DDR2_CLK_DIVIDE = 8;
  localparam DDR2_PHASE_STEP = 56;

endpackage
