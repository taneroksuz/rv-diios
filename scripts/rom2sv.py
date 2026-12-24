#!/usr/bin/env python3

import os
import sys

HEADER = """import wishbone::*;

module rom (
  input  logic       reset,
  input  logic       clock,
  input  wb_in_type  wb_in,
  output wb_out_type wb_out
);
  timeunit 1ns;
  timeprecision 1ps;

  logic [{msb:>2}:0] raddr;
  logic [31:0] rdata;
  logic [ 0:0] ack;

  assign raddr = wb_in.adr[{top}:2];

  always_ff @(posedge clock) begin
    case (raddr)
"""

FOOTER = """    endcase
  end

  always_ff @(posedge clock) begin
    if (reset == 0) begin
      ack <= 0;
    end
    else begin
      ack <= wb_in.cyc & wb_in.stb;
    end
  end

  assign wb_out.ack   = ack;
  assign wb_out.err   = 0;
  assign wb_out.stall = 0;
  assign wb_out.dat   = rdata;

endmodule
"""


def main():
    root = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
    source = sys.argv[1] if len(sys.argv) > 1 else os.path.join(root, 'build', 'bin', 'rom.bin')
    target = sys.argv[2] if len(sys.argv) > 2 else os.path.join(root, 'rtl', 'soc', 'rom.sv')

    with open(source, 'rb') as f:
        data = f.read()
    data += b'\x00' * ((4 - len(data) % 4) % 4)
    words = [int.from_bytes(data[i:i + 4], 'little') for i in range(0, len(data), 4)]
    if len(words) > 1024:
        sys.exit(f"{source} has {len(words)} words, the ROM holds at most 1024")

    width = max(1, (len(words) - 1).bit_length())
    lines = [HEADER.format(msb=width - 1, top=width + 1)]
    for i in range(2 ** width):
        word = words[i] if i < len(words) else 0
        label = f"{width}'d{i}:"
        lines.append(f"      {label:<{len(str(2 ** width - 1)) + 4}} rdata <= 32'h{word:08X};\n")
    lines.append(FOOTER)

    with open(target, 'w') as f:
        f.write(''.join(lines))
    print(f"{target}: {len(words)} words")


if __name__ == '__main__':
    main()
