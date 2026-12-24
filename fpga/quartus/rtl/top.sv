import configure::*;
import wishbone::*;

module top (
  input         CLOCK0_50,
  input  [ 3:0] KEY,
  input  [ 9:0] SW,
  output [ 9:0] LEDR,
  input         FPGA_UART_RX,
  output        FPGA_UART_TX,
  inout         FPGA_I2C_SCL,
  inout         FPGA_I2C_SDA,
  inout  [ 9:0] GPIO_D,
  output        DRAM_CLK,
  output        DRAM_CKE,
  output [ 1:0] DRAM_BA,
  output        DRAM_CS_n,
  output        DRAM_WE_n,
  output        DRAM_CAS_n,
  output        DRAM_RAS_n,
  output [12:0] DRAM_ADDR,
  output [ 3:0] DRAM_DQM,
  inout  [31:0] DRAM_DQ
);

  timeunit 1ns;
  timeprecision 1ps;

  logic       CLOCK_SDR;
  logic       CLOCK_CPU;
  logic       LOCKED;
  logic       RESET;
  logic [1:0] CLEAR;

  logic        UART1_TX;
  logic        SPI_SCLK;
  logic        SPI_MOSI;
  logic        SPI_SS;
  logic [ 3:0] PWM;
  logic        I2C_SCL_OE;
  logic        I2C_SDA_OE;
  logic [31:0] GPIO_I;
  logic [31:0] GPIO_O;

  wb_in_type  ram_in;
  wb_out_type ram_out;
  wb_in_type  sdram_in;
  wb_out_type sdram_out;

  assign GPIO_I = {19'b0, ~KEY[3:1], SW};

  assign GPIO_D[0]   = UART1_TX;
  assign GPIO_D[1]   = 1'bz;
  assign GPIO_D[2]   = SPI_SS;
  assign GPIO_D[3]   = SPI_MOSI;
  assign GPIO_D[4]   = 1'bz;
  assign GPIO_D[5]   = SPI_SCLK;
  assign GPIO_D[9:6] = PWM;

  assign FPGA_I2C_SCL = I2C_SCL_OE ? 1'b0 : 1'bz;
  assign FPGA_I2C_SDA = I2C_SDA_OE ? 1'b0 : 1'bz;

  pll pll_cpu_comp (
    .refclk  (CLOCK0_50),
    .rst     (~KEY[0]),
    .outclk_0(CLOCK_CPU),
    .outclk_1(CLOCK_SDR),
    .locked  (LOCKED)
  );

  assign RESET = LOCKED & KEY[0];

  always_ff @(posedge CLOCK_CPU) begin
    if (RESET == 0) begin
      CLEAR <= 2'b11;
    end
    else begin
      CLEAR <= {1'b0, CLEAR[1]};
    end
  end

  soc soc_comp (
    .reset     (RESET),
    .clear     (CLEAR[0]),
    .clock     (CLOCK_CPU),
    .boot      (1'b0),
    .uart0_rx  (FPGA_UART_RX),
    .uart0_tx  (FPGA_UART_TX),
    .uart1_rx  (GPIO_D[1]),
    .uart1_tx  (UART1_TX),
    .spi_sclk  (SPI_SCLK),
    .spi_mosi  (SPI_MOSI),
    .spi_miso  (GPIO_D[4]),
    .spi_ss    (SPI_SS),
    .i2c_scl_i (FPGA_I2C_SCL),
    .i2c_sda_i (FPGA_I2C_SDA),
    .i2c_scl_oe(I2C_SCL_OE),
    .i2c_sda_oe(I2C_SDA_OE),
    .gpio_i    (GPIO_I),
    .gpio_o    (GPIO_O),
    .gpio_oe   (),
    .pwm_o     (PWM),
    .ram_in    (ram_in),
    .ram_out   (ram_out)
  );

  always_ff @(posedge CLOCK_CPU) begin
    sdram_in <= ram_in;
    ram_out  <= sdram_out;
  end

  assign LEDR     = ~GPIO_O[9:0];
  assign DRAM_CLK = CLOCK_SDR;

  sdram sdram_comp (
    .reset      (RESET),
    .clock      (CLOCK_CPU),
    .sdram_in   (sdram_in),
    .sdram_out  (sdram_out),
    .sdram_clk  (CLOCK_SDR),
    .sdram_cke  (DRAM_CKE),
    .sdram_ba   (DRAM_BA),
    .sdram_cs_n (DRAM_CS_n),
    .sdram_we_n (DRAM_WE_n),
    .sdram_cas_n(DRAM_CAS_n),
    .sdram_ras_n(DRAM_RAS_n),
    .sdram_sa   (DRAM_ADDR),
    .sdram_dqm  (DRAM_DQM),
    .sdram_dq   (DRAM_DQ)
  );

endmodule
