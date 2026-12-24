import configure::*;
import wishbone::*;

module top (
  input         CLK100MHZ,
  input         CPU_RESETN,
  input         UART_TXD_IN,
  output        UART_RXD_OUT,
  input  [15:0] SW,
  input         BTNC,
  input         BTNU,
  input         BTNL,
  input         BTNR,
  input         BTND,
  output        LED16_B,
  output [15:0] LED,
  inout  [ 4:1] JA,
  inout  [ 4:1] JB,
  inout  [ 4:1] JC,
  output [ 4:1] JD,
  output [12:0] ddr2_addr,
  output [ 2:0] ddr2_ba,
  output        ddr2_ras_n,
  output        ddr2_cas_n,
  output        ddr2_we_n,
  output        ddr2_ck_p,
  output        ddr2_ck_n,
  output        ddr2_cke,
  output        ddr2_cs_n,
  output [ 1:0] ddr2_dm,
  output        ddr2_odt,
  inout  [15:0] ddr2_dq,
  inout  [ 1:0] ddr2_dqs_p,
  inout  [ 1:0] ddr2_dqs_n
);

  timeunit 1ns;
  timeprecision 1ps;

  logic       CLOCK_DDR;
  logic       CLOCK_CPU;
  logic       LOCKED;
  logic       RESET;
  logic [1:0] CLEAR;

  logic        SPI_SCLK;
  logic        SPI_MOSI;
  logic        SPI_SS;
  logic        UART1_TX;
  logic        I2C_SCL_OE;
  logic        I2C_SDA_OE;
  logic [31:0] GPIO_I;
  logic [31:0] GPIO_O;

  wb_in_type  ram_in;
  wb_out_type ram_out;
  wb_in_type  dram_in;
  wb_out_type dram_out;

  assign GPIO_I = {11'b0, BTND, BTNR, BTNL, BTNU, BTNC, SW};
  assign LED    = GPIO_O[15:0];

  assign JA[1] = 1'bz;
  assign JA[2] = UART1_TX;
  assign JA[3] = 1'bz;
  assign JA[4] = 1'bz;

  assign JB[1] = SPI_SS;
  assign JB[2] = SPI_MOSI;
  assign JB[3] = 1'bz;
  assign JB[4] = SPI_SCLK;

  assign JC[1] = 1'bz;
  assign JC[2] = 1'bz;
  assign JC[3] = I2C_SCL_OE ? 1'b0 : 1'bz;
  assign JC[4] = I2C_SDA_OE ? 1'b0 : 1'bz;

  pll pll_cpu_comp (
    .clk_in1 (CLK100MHZ),
    .resetn  (CPU_RESETN),
    .clk_out1(CLOCK_CPU),
    .clk_out2(CLOCK_DDR),
    .locked  (LOCKED)
  );

  always_ff @(posedge CLOCK_CPU) begin
    if (RESET == 0) begin
      CLEAR <= 2'b11;
    end
    else begin
      CLEAR <= {1'b0, CLEAR[1]};
    end
  end

  assign RESET = LOCKED & CPU_RESETN;

  soc soc_comp (
    .reset     (RESET),
    .clear     (CLEAR[0]),
    .clock     (CLOCK_CPU),
    .boot      (1'b0),
    .uart0_rx  (UART_TXD_IN),
    .uart0_tx  (UART_RXD_OUT),
    .uart1_rx  (JA[3]),
    .uart1_tx  (UART1_TX),
    .spi_sclk  (SPI_SCLK),
    .spi_mosi  (SPI_MOSI),
    .spi_miso  (JB[3]),
    .spi_ss    (SPI_SS),
    .i2c_scl_i (JC[3]),
    .i2c_sda_i (JC[4]),
    .i2c_scl_oe(I2C_SCL_OE),
    .i2c_sda_oe(I2C_SDA_OE),
    .gpio_i    (GPIO_I),
    .gpio_o    (GPIO_O),
    .gpio_oe   (),
    .pwm_o     (JD),
    .ram_in    (ram_in),
    .ram_out   (ram_out)
  );

  always_ff @(posedge CLOCK_CPU) begin
    dram_in <= ram_in;
    ram_out <= dram_out;
  end

  ddr2 dram_comp (
    .reset_cpu    (RESET),
    .clock_cpu    (CLOCK_CPU),
    .clock_ddr    (CLOCK_DDR),
    .ddr2_in      (dram_in),
    .ddr2_out     (dram_out),
    .ddr2_addr    (ddr2_addr),
    .ddr2_ba      (ddr2_ba),
    .ddr2_ras_n   (ddr2_ras_n),
    .ddr2_cas_n   (ddr2_cas_n),
    .ddr2_we_n    (ddr2_we_n),
    .ddr2_ck_p    (ddr2_ck_p),
    .ddr2_ck_n    (ddr2_ck_n),
    .ddr2_cke     (ddr2_cke),
    .ddr2_cs_n    (ddr2_cs_n),
    .ddr2_dm      (ddr2_dm),
    .ddr2_odt     (ddr2_odt),
    .ddr2_dq      (ddr2_dq),
    .ddr2_dqs_p   (ddr2_dqs_p),
    .ddr2_dqs_n   (ddr2_dqs_n),
    .ddr2_complete(LED16_B)
  );

endmodule
