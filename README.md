# Tiny FPGA

**A 24-block FPGA on one Tiny Tapeout GF180 tile**

![Routed Tiny FPGA tile rendered from the final GF180 GDS in KLayout](docs/assets/tiny-fpga-layout.png)

Tiny FPGA is a small programmable logic fabric for experimenting with LUTs,
routing and feedback. It runs at **20 MHz** and loads its configuration through
the Tiny Tapeout GPIO pins. The same fabric can implement different circuits by
loading a new truth table and routing configuration for each block.

[Design and pinout](docs/info.md) · [Packaged tile](layout/final/) · [RTL testbench](test/tb_fpga_serial_adder.sv)

## How signals move

The fabric has **eight rows and three columns**. Each logic block contains a
two-input LUT and a flip-flop. Each LUT input picks from two horizontal tracks
in its row and two vertical tracks in its column. The flip-flop captures the
LUT result on each rising edge. Track multiplexers can route that result back
to the same block or onward to other blocks. An output bank selector exposes
eight registered outputs at a time on `uo[7:0]`.

Configuration takes **64 clock edges**. With `uio[4]` high, the host sends four
bits per edge on `uio[3:0]`. Lowering `uio[4]` holds the 256-bit configuration
and starts normal operation on the next rising edge. Runtime inputs arrive on
`ui[7:0]`. The project documentation includes the configuration fields and an
example bitstream for an 8-bit bit-serial adder. [Configuration and example](docs/info.md)

## Run the RTL test

With Icarus Verilog installed, run this from the repository root.

```sh
bash test/run_fpga.sh
```

The test loads one adder configuration and checks all **131,072** combinations
of two 8-bit operands and a one-bit carry-in, plus three demonstration cases.
It checks both the bit-by-bit sum and the final carry.

## Tapeout flow

The design targets a **1 × 1 tile** on the **TTGF26c** shuttle. Synopsys Design
Compiler mapped the RTL to the GF180 7-track standard-cell library, and
IC Compiler II placed and routed the full tile. The repository contains the
resulting GDS, its matching LEF and the gate-level Verilog netlist.

Tiny Tapeout Actions packages those files, runs Precheck and tests the exported
netlist with the same adder testbench. [Custom GDS workflow](.github/workflows/gds.yaml)

## License

[Apache License 2.0](LICENSE)
