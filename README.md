# verilog-spi-master

Synthesizable, parameterized **SPI Master (Mode 0)** IP core in Verilog-2001 with configurable data width and clock divider.

## Modules
- `rtl/spi_master.v` — Parameterized SPI Master (`DATA_WIDTH`, `CLK_DIV`)
- `tb/tb_spi_master.v` — Self-checking loopback testbench

## Simulation (Icarus Verilog)

```bash
iverilog -g2012 -Wall -o sim.vvp rtl/spi_master.v tb/tb_spi_master.v
vvp sim.vvp
```

## License
MIT
