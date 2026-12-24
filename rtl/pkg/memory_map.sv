package memory_map;
  timeunit 1ns;
  timeprecision 1ps;

  localparam logic [31:0] ROM_BASE = 32'h00000000;
  localparam logic [31:0] ROM_MASK = 32'hFFFFF000;

  localparam logic [31:0] CLINT_BASE = 32'h02000000;
  localparam logic [31:0] CLINT_MASK = 32'hFFFF0000;

  localparam logic [31:0] CLIC_BASE = 32'h02010000;
  localparam logic [31:0] CLIC_MASK = 32'hFFFF0000;

  localparam logic [31:0] UART0_BASE = 32'h03000000;
  localparam logic [31:0] UART1_BASE = 32'h03001000;
  localparam logic [31:0] SPI_BASE   = 32'h03002000;
  localparam logic [31:0] I2C_BASE   = 32'h03003000;
  localparam logic [31:0] GPIO_BASE  = 32'h03004000;
  localparam logic [31:0] PWM_BASE   = 32'h03005000;
  localparam logic [31:0] WDT_BASE   = 32'h03006000;
  localparam logic [31:0] DMA_BASE   = 32'h03007000;
  localparam logic [31:0] IO_MASK    = 32'hFFFFF000;

  localparam logic [31:0] TIM_BASE = 32'h10000000;
  localparam logic [31:0] TIM_MASK = 32'hFFF00000;

  localparam logic [31:0] ITIM_BASE = 32'h10000000;
  localparam logic [31:0] ITIM_MASK = 32'hFFF00000;

  localparam logic [31:0] DTIM_BASE = 32'h20000000;
  localparam logic [31:0] DTIM_MASK = 32'hFFF00000;

  localparam logic [31:0] RAM_BASE = 32'h80000000;
  localparam logic [31:0] RAM_MASK = 32'hFFF00000;

  localparam logic [31:0] DEBUG_BASE = 32'hFFFFF800;
  localparam logic [31:0] DEBUG_MASK = 32'hFFFFF800;

  localparam logic [31:0] DEBUG_HALT      = 32'hFFFFF900;
  localparam logic [31:0] DEBUG_EXCEPTION = 32'hFFFFF904;

  localparam IRQ_UART0 = 0;
  localparam IRQ_UART1 = 1;
  localparam IRQ_SPI   = 2;
  localparam IRQ_I2C   = 3;
  localparam IRQ_GPIO  = 4;
  localparam IRQ_DMA   = 5;
  localparam IRQ_WDT   = 6;
  localparam IRQ_PWM   = 7;
  localparam IRQ_COUNT = 8;

endpackage
