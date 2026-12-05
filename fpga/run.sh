#!/bin/bash
#
# Programs the FPGA board, synthesizes first with --synthesis. Runs from any
# directory; all generated files go to build/fpga/<tool>/, or to FPGA_BUILD
# when the environment sets it.
#
#   fpga/run.sh vivado|quartus [--synthesis]
#
# Environment: VIVADO, QUARTUS and JTAGCONFIG override the tool commands,
# VIVADO_HW_TARGET selects the Vivado hardware target.

set -e

usage() {
  echo "usage: $0 vivado|quartus [--synthesis]" >&2
  exit 2
}

TOOL=$1
case "$TOOL" in
  vivado|quartus) ;;
  *) usage ;;
esac
shift

SYNTHESIS=0
for ARG in "$@"; do
  case "$ARG" in
    --synthesis) SYNTHESIS=1 ;;
    *) usage ;;
  esac
done

VIVADO=${VIVADO:-vivado}
QUARTUS=${QUARTUS:-quartus}
JTAGCONFIG=${JTAGCONFIG:-jtagconfig}

FPGA=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
BUILD=${FPGA_BUILD:-$(dirname "$FPGA")/build/fpga/$TOOL}
export FPGA_BUILD=$BUILD

mkdir -p "$BUILD"
cd "$BUILD"

case "$TOOL" in
  vivado)
    if [ "$SYNTHESIS" = "1" ]; then
      "$VIVADO" -nojournal -mode batch -source "$FPGA/vivado/synthesis.tcl"
    fi
    "$VIVADO" -nojournal -mode batch -source "$FPGA/vivado/program.tcl"
    ;;
  quartus)
    if [ "$SYNTHESIS" = "1" ]; then
      "${QUARTUS}_sh" -t "$FPGA/quartus/synthesis.tcl"
    fi
    if [ ! -f "$BUILD/top.sof" ]; then
      echo "$BUILD/top.sof does not exist, run with --synthesis first" >&2
      exit 1
    fi
    if pgrep -x jtagd > /dev/null; then
      killall jtagd
    fi
    "$JTAGCONFIG"
    "${QUARTUS}_pgm" -m jtag -o "p;$BUILD/top.sof"
    ;;
esac
