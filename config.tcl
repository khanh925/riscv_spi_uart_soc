# ============================================================
# OpenLane config
# Design: 5-stage pipelined RISC-V SoC with SPI and UART
# Top module: dummy_top
# ============================================================

set ::env(DESIGN_NAME) dummy_top

# ------------------------------------------------------------
# RTL source files
# ------------------------------------------------------------
set ::env(VERILOG_FILES) "\
    $::env(DESIGN_DIR)/src/alu.v \
    $::env(DESIGN_DIR)/src/alu_control.v \
    $::env(DESIGN_DIR)/src/imm_gen.v \
    $::env(DESIGN_DIR)/src/branch_unit.v \
    $::env(DESIGN_DIR)/src/control_unit.v \
    $::env(DESIGN_DIR)/src/pc.v \
    $::env(DESIGN_DIR)/src/regfile.v \
    $::env(DESIGN_DIR)/src/forwarding_unit.v \
    $::env(DESIGN_DIR)/src/hazard_unit.v \
    $::env(DESIGN_DIR)/src/if_id_reg.v \
    $::env(DESIGN_DIR)/src/id_ex_reg.v \
    $::env(DESIGN_DIR)/src/ex_mem_reg.v \
    $::env(DESIGN_DIR)/src/mem_wb_reg.v \
    $::env(DESIGN_DIR)/src/imem.v \
    $::env(DESIGN_DIR)/src/dmem.v \
    $::env(DESIGN_DIR)/src/if_stage.v \
    $::env(DESIGN_DIR)/src/id_stage.v \
    $::env(DESIGN_DIR)/src/ex_stage.v \
    $::env(DESIGN_DIR)/src/mem_stage.v \
    $::env(DESIGN_DIR)/src/wb_stage.v \
    $::env(DESIGN_DIR)/src/spi_master.v \
    $::env(DESIGN_DIR)/src/uart_tx.v \
    $::env(DESIGN_DIR)/src/uart_rx.v \
    $::env(DESIGN_DIR)/src/uart.v \
    $::env(DESIGN_DIR)/src/uart_mm.v \
    $::env(DESIGN_DIR)/src/dummy_top.v \
"

# ------------------------------------------------------------
# Clock configuration
# ------------------------------------------------------------
set ::env(CLOCK_PORT) clk
set ::env(CLOCK_NET) clk

set ::env(CLOCK_PERIOD) 20
set ::env(FP_SIZING) absolute

set ::env(DIE_AREA) "0 0 1600 1600"
set ::env(CORE_AREA) "150 150 1450 1450"

set ::env(FP_CORE_UTIL) 30
set ::env(PL_TARGET_DENSITY) 0.35

set ::env(SYNTH_STRATEGY) "AREA 1"
set ::env(SYNTH_BUFFERING) 1
set ::env(SYNTH_SIZING) 1

set ::env(PL_TIME_DRIVEN) 1
set ::env(PL_RESIZER_TIMING_OPTIMIZATIONS) 1
set ::env(PL_RESIZER_DESIGN_OPTIMIZATIONS) 1

set ::env(GLB_RESIZER_TIMING_OPTIMIZATIONS) 1
set ::env(GLB_RESIZER_DESIGN_OPTIMIZATIONS) 1

# ------------------------------------------------------------
# Signoff checks
# ------------------------------------------------------------
set ::env(RUN_MAGIC) 1
set ::env(RUN_KLAYOUT) 1
set ::env(RUN_LVS) 1
set ::env(RUN_DRC) 1
