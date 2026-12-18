#!/bin/sh
# Usage: sh lint.sh <before|after>; run from the bridge root.
# Verilator --lint-only -Wall on rtl/filelist.f for the four ID-count corners.
TAG=$1
export VERILATOR_ROOT=C:/Users/PC/Tools/msys64/ucrt64/share/verilator
V=C:/Users/PC/Tools/msys64/ucrt64/bin/verilator_bin.exe
FILES=$(grep -v "^\s*#" rtl/filelist.f | tr -d "\r" | sed "/^\s*$/d" | sed "s|^|rtl/|")
for rd in 1 8; do for wr in 1 8; do
  "$V" --lint-only -Wall -Wno-fatal --top-module m_ahb2axi_top \
    -GPARA_RD_ID_COUNT=$rd -GPARA_WR_ID_COUNT=$wr $FILES \
    > sim/docs/bug_fix/BUG-007/lint_${TAG}_rd${rd}_wr${wr}.log 2>&1
  echo "rd${rd}_wr${wr} exit=$? warnings=$(grep -c '^%Warning' sim/docs/bug_fix/BUG-007/lint_${TAG}_rd${rd}_wr${wr}.log)"
done; done
