#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
out="$(mktemp -d)"
trap 'rm -f -- "$out/sim.vvp"; rmdir -- "$out"' EXIT

defines=()
if [[ $# == 0 ]]; then
    sources=("$ROOT/src/logic_block.v" "$ROOT/src/project.v")
elif [[ $# == 1 ]]; then
    defines=(-DFUNCTIONAL -DUSE_POWER_PINS)
    models="${PDK_ROOT:?Set PDK_ROOT to your Ciel PDK directory}/gf180mcuD/libs.ref/gf180mcu_fd_sc_mcu7t5v0/verilog"
    sources=("$models/primitives.v" "$models/gf180mcu_fd_sc_mcu7t5v0.v" "$1")
else
    echo "Usage: bash test/run_fpga.sh [gate_netlist.v]" >&2
    exit 2
fi

iverilog -g2012 "${defines[@]}" -I "$ROOT/src" -s tb_serial_adder -o "$out/sim.vvp" \
    "${sources[@]}" "$ROOT/test/tb_fpga_serial_adder.sv"
vvp "$out/sim.vvp"
