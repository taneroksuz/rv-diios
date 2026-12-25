import configure::*;
import wires::*;
import wishbone::*;
import memory_map::*;

module soc (
  input  logic              reset,
  input  logic              clear,
  input  logic              clock,
  input  logic              boot,
  input  logic              uart0_rx,
  output logic              uart0_tx,
  input  logic              uart1_rx,
  output logic              uart1_tx,
  output logic              spi_sclk,
  output logic              spi_mosi,
  input  logic              spi_miso,
  output logic              spi_ss,
  input  logic              i2c_scl_i,
  input  logic              i2c_sda_i,
  output logic              i2c_scl_oe,
  output logic              i2c_sda_oe,
  input  logic       [31:0] gpio_i,
  output logic       [31:0] gpio_o,
  output logic       [31:0] gpio_oe,
  output logic       [ 3:0] pwm_o,
  input  logic              jtag_tck,
  input  logic              jtag_tms,
  input  logic              jtag_tdi,
  output logic              jtag_tdo,
  output wb_in_type         ram_in,
  input  wb_out_type        ram_out
);
  timeunit 1ns;
  timeprecision 1ps;

  localparam ROM    = 0;
  localparam CLINT  = 1;
  localparam CLIC   = 2;
  localparam UART0  = 3;
  localparam UART1  = 4;
  localparam SPI    = 5;
  localparam I2C    = 6;
  localparam GPIO   = 7;
  localparam PWM    = 8;
  localparam WDT    = 9;
  localparam DMA    = 10;
  localparam RAM    = 11;
  localparam DEBUG  = 12;
  localparam SLAVES = 13;

  localparam logic [SLAVES-1:0][31:0] BASE = {
    DEBUG_BASE,
    RAM_BASE,
    DMA_BASE,
    WDT_BASE,
    PWM_BASE,
    GPIO_BASE,
    I2C_BASE,
    SPI_BASE,
    UART1_BASE,
    UART0_BASE,
    CLIC_BASE,
    CLINT_BASE,
    ROM_BASE
  };

  localparam logic [SLAVES-1:0][31:0] MASK = {
    DEBUG_MASK,
    RAM_MASK,
    IO_MASK,
    IO_MASK,
    IO_MASK,
    IO_MASK,
    IO_MASK,
    IO_MASK,
    IO_MASK,
    IO_MASK,
    CLIC_MASK,
    CLINT_MASK,
    ROM_MASK
  };

  logic [0:0] system_reset;
  logic [0:0] system_clear;
  logic [0:0] wdt_reset;
  logic [0:0] ndmreset;
  logic [0:0] haltreq;

  logic [ 0:0] dmi_valid;
  logic [ 0:0] dmi_write;
  logic [ 6:0] dmi_addr;
  logic [31:0] dmi_wdata;
  logic [31:0] dmi_rdata;

  mem_in_type imem0_in;
  mem_in_type imem1_in;
  mem_in_type dmem0_in;
  mem_in_type dmem1_in;

  mem_out_type imem0_out;
  mem_out_type imem1_out;
  mem_out_type dmem0_out;
  mem_out_type dmem1_out;

  mem_in_type itim0_in;
  mem_in_type itim1_in;
  mem_in_type dtim0_in;
  mem_in_type dtim1_in;

  mem_out_type itim0_out;
  mem_out_type itim1_out;
  mem_out_type dtim0_out;
  mem_out_type dtim1_out;

  wb_in_type  master_in [       0:2];
  wb_out_type master_out[       0:2];
  wb_in_type  bus_in;
  wb_out_type bus_out;
  wb_in_type  slave_in  [0:SLAVES-1];
  wb_out_type slave_out [0:SLAVES-1];

  logic [IRQ_COUNT-1:0] irq;
  logic [          0:0] meip;
  logic [          0:0] msip;
  logic [          0:0] mtip;
  logic [         63:0] mtime;
  logic [          2:0] dma_req;

  always_ff @(posedge clock) begin
    system_reset <= reset & ~wdt_reset & ~ndmreset;
    system_clear <= clear | wdt_reset | ndmreset;
  end

  cpu cpu_comp (
    .reset    (system_reset),
    .clear    (system_clear),
    .clock    (clock),
    .imem0_in (imem0_in),
    .imem1_in (imem1_in),
    .imem0_out(imem0_out),
    .imem1_out(imem1_out),
    .dmem0_in (dmem0_in),
    .dmem1_in (dmem1_in),
    .dmem0_out(dmem0_out),
    .dmem1_out(dmem1_out),
    .meip     (meip),
    .msip     (msip),
    .mtip     (mtip),
    .mtime    (mtime),
    .haltreq  (haltreq)
  );

  bus bus_comp (
    .reset    (system_reset),
    .clear    (system_clear),
    .clock    (clock),
    .imem0_in (imem0_in),
    .imem1_in (imem1_in),
    .imem0_out(imem0_out),
    .imem1_out(imem1_out),
    .dmem0_in (dmem0_in),
    .dmem1_in (dmem1_in),
    .dmem0_out(dmem0_out),
    .dmem1_out(dmem1_out),
    .itim0_in (itim0_in),
    .itim1_in (itim1_in),
    .dtim0_in (dtim0_in),
    .dtim1_in (dtim1_in),
    .itim0_out(itim0_out),
    .itim1_out(itim1_out),
    .dtim0_out(dtim0_out),
    .dtim1_out(dtim1_out),
    .wb_in    (master_in[0]),
    .wb_out   (master_out[0])
  );

  wb_arbiter #(
    .N(3)
  ) wb_arbiter_comp (
    .reset(system_reset),
    .clock(clock),
    .m_in (master_in),
    .m_out(master_out),
    .s_in (bus_in),
    .s_out(bus_out)
  );

  wb_decoder #(
    .N   (SLAVES),
    .BASE(BASE),
    .MASK(MASK)
  ) wb_decoder_comp (
    .reset(system_reset),
    .clock(clock),
    .m_in (bus_in),
    .m_out(bus_out),
    .s_in (slave_in),
    .s_out(slave_out)
  );

  rom rom_comp (
    .reset (system_reset),
    .clock (clock),
    .wb_in (slave_in[ROM]),
    .wb_out(slave_out[ROM])
  );

  clint #(
    .CLOCK_RATE(CLK_DIVIDER_RTC)
  ) clint_comp (
    .reset      (system_reset),
    .clock      (clock),
    .wb_in      (slave_in[CLINT]),
    .wb_out     (slave_out[CLINT]),
    .clint_mtime(mtime),
    .clint_msip (msip),
    .clint_mtip (mtip)
  );

  clic #(
    .SOURCES   (IRQ_COUNT),
    .LEVEL_BITS(3)
  ) clic_comp (
    .reset    (system_reset),
    .clock    (clock),
    .wb_in    (slave_in[CLIC]),
    .wb_out   (slave_out[CLIC]),
    .clic_irq (irq),
    .clic_meip(meip)
  );

  uart #(
    .CLOCK_RATE(CLK_DIVIDER_BIT)
  ) uart0_comp (
    .reset        (system_reset),
    .clock        (clock),
    .wb_in        (slave_in[UART0]),
    .wb_out       (slave_out[UART0]),
    .uart_irq     (irq[IRQ_UART0]),
    .uart_rx_valid(),
    .uart_tx_ready(),
    .rx           (uart0_rx),
    .tx           (uart0_tx)
  );

  uart #(
    .CLOCK_RATE(CLK_DIVIDER_BIT)
  ) uart1_comp (
    .reset        (system_reset),
    .clock        (clock),
    .wb_in        (slave_in[UART1]),
    .wb_out       (slave_out[UART1]),
    .uart_irq     (irq[IRQ_UART1]),
    .uart_rx_valid(dma_req[0]),
    .uart_tx_ready(dma_req[1]),
    .rx           (uart1_rx),
    .tx           (uart1_tx)
  );

  spi #(
    .CLOCK_RATE(CLK_DIVIDER_PER)
  ) spi_comp (
    .reset   (system_reset),
    .clock   (clock),
    .wb_in   (slave_in[SPI]),
    .wb_out  (slave_out[SPI]),
    .spi_irq (irq[IRQ_SPI]),
    .spi_idle(dma_req[2]),
    .sclk    (spi_sclk),
    .mosi    (spi_mosi),
    .miso    (spi_miso),
    .ss      (spi_ss)
  );

  i2c #(
    .CLOCK_RATE(CLK_DIVIDER_I2C)
  ) i2c_comp (
    .reset  (system_reset),
    .clock  (clock),
    .wb_in  (slave_in[I2C]),
    .wb_out (slave_out[I2C]),
    .i2c_irq(irq[IRQ_I2C]),
    .scl_i  (i2c_scl_i),
    .sda_i  (i2c_sda_i),
    .scl_oe (i2c_scl_oe),
    .sda_oe (i2c_sda_oe)
  );

  gpio #(
    .WIDTH(32)
  ) gpio_comp (
    .reset   (system_reset),
    .clock   (clock),
    .wb_in   (slave_in[GPIO]),
    .wb_out  (slave_out[GPIO]),
    .gpio_irq(irq[IRQ_GPIO]),
    .gpio_i  (gpio_i),
    .gpio_o  (gpio_o),
    .gpio_oe (gpio_oe)
  );

  pwm #(
    .CHANNELS(4)
  ) pwm_comp (
    .reset  (system_reset),
    .clock  (clock),
    .wb_in  (slave_in[PWM]),
    .wb_out (slave_out[PWM]),
    .pwm_irq(irq[IRQ_PWM]),
    .pwm_o  (pwm_o)
  );

  wdt #(
    .TIMEOUT(WDT_TIMEOUT)
  ) wdt_comp (
    .reset    (reset),
    .clock    (clock),
    .wb_in    (slave_in[WDT]),
    .wb_out   (slave_out[WDT]),
    .wdt_irq  (irq[IRQ_WDT]),
    .wdt_reset(wdt_reset),
    .boot     (boot)
  );

  dma dma_comp (
    .reset  (system_reset),
    .clock  (clock),
    .wb_in  (slave_in[DMA]),
    .wb_out (slave_out[DMA]),
    .dma_in (master_in[1]),
    .dma_out(master_out[1]),
    .dma_irq(irq[IRQ_DMA]),
    .dma_req(dma_req)
  );

  tim itim_comp (
    .reset   (system_reset),
    .clock   (clock),
    .tim0_in (itim0_in),
    .tim1_in (itim1_in),
    .tim0_out(itim0_out),
    .tim1_out(itim1_out)
  );

  tim dtim_comp (
    .reset   (system_reset),
    .clock   (clock),
    .tim0_in (dtim0_in),
    .tim1_in (dtim1_in),
    .tim0_out(dtim0_out),
    .tim1_out(dtim1_out)
  );

  dtm dtm_comp (
    .reset    (reset),
    .clock    (clock),
    .tck      (jtag_tck),
    .tms      (jtag_tms),
    .tdi      (jtag_tdi),
    .tdo      (jtag_tdo),
    .dmi_valid(dmi_valid),
    .dmi_write(dmi_write),
    .dmi_addr (dmi_addr),
    .dmi_wdata(dmi_wdata),
    .dmi_rdata(dmi_rdata)
  );

  dm dm_comp (
    .reset     (reset),
    .clock     (clock),
    .hart_reset(system_reset),
    .dmi_valid (dmi_valid),
    .dmi_write (dmi_write),
    .dmi_addr  (dmi_addr),
    .dmi_wdata (dmi_wdata),
    .dmi_rdata (dmi_rdata),
    .haltreq   (haltreq),
    .ndmreset  (ndmreset),
    .wb_in     (slave_in[DEBUG]),
    .wb_out    (slave_out[DEBUG]),
    .sba_in    (master_in[2]),
    .sba_out   (master_out[2])
  );

  assign ram_in         = slave_in[RAM];
  assign slave_out[RAM] = ram_out;

endmodule
