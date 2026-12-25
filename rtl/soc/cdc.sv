import wishbone::*;

module cdc (
  input  logic       src_clk,
  input  logic       src_rstn,
  input  wb_in_type  src_wb_in,
  output wb_out_type src_wb_out,

  input  logic       dst_clk,
  input  logic       dst_rstn,
  output wb_in_type  dst_wb_in,
  input  wb_out_type dst_wb_out
);
  timeunit 1ns;
  timeprecision 1ps;

  typedef enum logic [1:0] {
    IDLE,
    WAIT
  } state;

  wb_in_type wb_in_reg = '0;

  logic request;
  logic outstanding = 0;

  logic req_in_valid = 0;
  logic ack_in_valid = 0;
  logic req_in_valid_sync = 0;
  logic ack_in_valid_sync = 0;
  logic req_in_valid_meta = 0;
  logic ack_in_valid_meta = 0;

  state current_in_state = IDLE;
  state next_in_state = IDLE;

  wb_out_type wb_out_reg = '0;
  wb_out_type response = '0;

  logic req_out_ready = 0;
  logic ack_out_ready = 0;
  logic req_out_ready_sync = 0;
  logic ack_out_ready_sync = 0;
  logic req_out_ready_meta = 0;
  logic ack_out_ready_meta = 0;

  state current_out_state = IDLE;
  state next_out_state = IDLE;

  assign request = src_wb_in.cyc & src_wb_in.stb & ~outstanding & (current_in_state == IDLE);

  always_ff @(posedge src_clk) begin
    if (!src_rstn) begin
      current_in_state <= IDLE;
    end
    else begin
      current_in_state <= next_in_state;
    end
  end

  always_comb begin
    case (current_in_state)
      IDLE: begin
        if (request) begin
          next_in_state = WAIT;
        end
        else begin
          next_in_state = IDLE;
        end
      end
      WAIT: begin
        if (!(req_in_valid ^ ack_in_valid_sync)) begin
          next_in_state = IDLE;
        end
        else begin
          next_in_state = WAIT;
        end
      end
      default: next_in_state = IDLE;
    endcase
  end

  always_ff @(posedge src_clk) begin
    if (!src_rstn) begin
      req_in_valid <= 1'b0;
      wb_in_reg    <= '0;
    end
    else if (request) begin
      req_in_valid <= ~req_in_valid;
      wb_in_reg    <= src_wb_in;
    end
  end

  always_ff @(posedge src_clk) begin
    if (!src_rstn) begin
      outstanding <= 1'b0;
    end
    else if (request) begin
      outstanding <= 1'b1;
    end
    else if (req_out_ready_sync ^ ack_out_ready) begin
      outstanding <= 1'b0;
    end
  end

  always_ff @(posedge dst_clk) begin
    if (!dst_rstn) begin
      req_in_valid_meta <= 1'b0;
      req_in_valid_sync <= 1'b0;
    end
    else begin
      req_in_valid_meta <= req_in_valid;
      req_in_valid_sync <= req_in_valid_meta;
    end
  end

  always_ff @(posedge src_clk) begin
    if (!src_rstn) begin
      ack_in_valid_meta <= 1'b0;
      ack_in_valid_sync <= 1'b0;
    end
    else begin
      ack_in_valid_meta <= ack_in_valid;
      ack_in_valid_sync <= ack_in_valid_meta;
    end
  end

  always_ff @(posedge dst_clk) begin
    if (!dst_rstn) begin
      ack_in_valid <= 1'b0;
      dst_wb_in    <= '0;
    end
    else if (req_in_valid_sync ^ ack_in_valid) begin
      ack_in_valid <= ~ack_in_valid;
      dst_wb_in    <= wb_in_reg;
    end
    else begin
      dst_wb_in <= '0;
    end
  end

  always_ff @(posedge dst_clk) begin
    if (!dst_rstn) begin
      current_out_state <= IDLE;
    end
    else begin
      current_out_state <= next_out_state;
    end
  end

  always_comb begin
    case (current_out_state)
      IDLE: begin
        if (dst_wb_out.ack | dst_wb_out.err) begin
          next_out_state = WAIT;
        end
        else begin
          next_out_state = IDLE;
        end
      end
      WAIT: begin
        if (!(req_out_ready ^ ack_out_ready_sync)) begin
          next_out_state = IDLE;
        end
        else begin
          next_out_state = WAIT;
        end
      end
      default: next_out_state = IDLE;
    endcase
  end

  always_ff @(posedge dst_clk) begin
    if (!dst_rstn) begin
      req_out_ready <= 1'b0;
      wb_out_reg    <= '0;
    end
    else if (current_out_state == IDLE && (dst_wb_out.ack | dst_wb_out.err)) begin
      req_out_ready <= ~req_out_ready;
      wb_out_reg    <= dst_wb_out;
    end
  end

  always_ff @(posedge src_clk) begin
    if (!src_rstn) begin
      req_out_ready_meta <= 1'b0;
      req_out_ready_sync <= 1'b0;
    end
    else begin
      req_out_ready_meta <= req_out_ready;
      req_out_ready_sync <= req_out_ready_meta;
    end
  end

  always_ff @(posedge dst_clk) begin
    if (!dst_rstn) begin
      ack_out_ready_meta <= 1'b0;
      ack_out_ready_sync <= 1'b0;
    end
    else begin
      ack_out_ready_meta <= ack_out_ready;
      ack_out_ready_sync <= ack_out_ready_meta;
    end
  end

  always_ff @(posedge src_clk) begin
    if (!src_rstn) begin
      ack_out_ready <= 1'b0;
      response      <= '0;
    end
    else if (req_out_ready_sync ^ ack_out_ready) begin
      ack_out_ready <= ~ack_out_ready;
      response      <= wb_out_reg;
    end
    else begin
      response <= '0;
    end
  end

  always_comb begin
    src_wb_out       = response;
    src_wb_out.stall = outstanding | (current_in_state != IDLE);
  end

endmodule
