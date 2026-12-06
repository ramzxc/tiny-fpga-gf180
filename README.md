# Tiny FPGA

**A 24-block FPGA on one Tiny Tapeout GF180 tile**

![Routed Tiny FPGA tile rendered from the final GF180 GDS in KLayout](docs/assets/tiny-fpga-layout.png)

Tiny FPGA is a small programmable logic fabric for experimenting with LUTs,
routing and feedback. It runs at **20 MHz** and loads its configuration through
the Tiny Tapeout GPIO pins. The same fabric can implement different circuits by
loading a new truth table and routing configuration for each block.

The end-to-end FPGA demo adds **two 4-bit operands** and stores the **full 5-bit
result** inside the fabric. The host reads the result after the last compute clock.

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
`ui[7:0]`. [Configuration format and pinout](docs/info.md)

## 4-bit end-to-end FPGA demo

The configuration uses 12 of the 24 logic blocks. The fabric computes the sum
and carry and keeps all five result bits in its flip-flops. RTL and final
gate-level functional simulations passed all **256 operand pairs**. The test
stopped the clock and changed the inputs before reading any result bits.

Give one clock with `rst_n` low, then release reset. With `uio[4]` high, load
this bitstream one hex digit per clock, left to right. Lower `uio[4]` to run.

```text
2c33670c970079803402000032000a0000d120000e8c0c080000ccccc6060000
```

1. In run mode, set `ui[1]` and `ui[7]` to zero for two clocks to seed the carry.
2. Put the corresponding bits of A and B on `ui[1]` and `ui[7]`, least significant
   pair first, and give two clocks per pair. Give one more clock while holding
   the last pair, then stop the clock.
3. Select each result bank on `uio[6:5]` and read the corresponding pins. For
   `0xF + 0x1`, the stored result is `0x10`.

| Result bit | Output bank | Pin |
| --- | ---: | --- |
| 0 | 1 | `uo[2]` |
| 1 | 1 | `uo[3]` |
| 2 | 2 | `uo[4]` |
| 3 | 0 | `uo[7]` |
| 4 (carry) | 2 | `uo[6]` |

## Run the serial-adder regression

With Icarus Verilog installed, run this from the repository root.

```sh
bash test/run_fpga.sh
```

This regression uses the 8-bit streaming configuration and checks the sum as
it emerges bit by bit. It covers all **131,072** combinations of two 8-bit
operands and a one-bit carry-in, plus three demonstration cases.

## Tapeout flow

The design targets a **1 × 1 tile** on the **TTGF26c** shuttle. Synopsys Design
Compiler mapped the RTL to the GF180 7-track standard-cell library, and
IC Compiler II placed and routed the full tile. The repository contains the
resulting GDS, its matching LEF and the gate-level Verilog netlist.

Tiny Tapeout Actions packages those files, runs Precheck and tests the exported
netlist with the streaming regression. [Custom GDS workflow](.github/workflows/gds.yaml)

## License

[Apache License 2.0](LICENSE)
