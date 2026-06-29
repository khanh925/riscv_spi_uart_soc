# RISC-V SPI UART SoC - OpenLane Design

This repository contains the OpenLane design files and selected implementation results for the `riscv_spi_uart_soc` project.

## Project Overview

The design is a RISC-V based SoC integrated with SPI and UART modules.
The project is prepared for physical implementation using the OpenLane flow with the SkyWater SKY130 PDK.

## Repository Structure

* `config.tcl`
  OpenLane configuration file for the design.

* `src/`
  RTL source files of the RISC-V SPI UART SoC.

* `sim/`
  Simulation-related files.

* `run/`
  Selected important OpenLane output files copied from the full `runs/` directory.

## Note About OpenLane Runs

The original OpenLane `runs/` directory is not fully included because it is very large.
Instead, this repository includes a lighter `run/` directory containing selected important results such as reports, final design files, and implementation outputs.

## Included Result Files

The `run/` directory may include:

* Final DEF files
* Final SPEF files
* Timing reports
* Area reports
* Power reports
* DRC/LVS reports
* Other selected OpenLane reports

## How to Use

Place this project inside the OpenLane `designs/` directory:

OpenLane/designs/riscv_spi_uart_soc

Then run OpenLane using the provided `config.tcl`.

## Author

Khanh Pham
