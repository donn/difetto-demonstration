# Adapted from gf180mcu-chess
#
# SPDX-FileCopyrightText: © 2025 Hannah Ravensloft, gf180mcu Project Template Contributors
# SPDX-License-Identifier: Apache-2.0

import os
from pathlib import Path

from typing import BinaryIO
from bitarray import bitarray
from bitarray.util import vl_decode

import cocotb
from cocotb.types import LogicArray, Range
from cocotb.clock import Clock
from cocotb.triggers import Timer, ClockCycles
from cocotb_tools.runner import get_runner

__file_dir__ = Path(os.path.dirname(__file__)).resolve()
prj_root = __file_dir__.parent

sim = os.getenv("SIM", "icarus")
pdk_root = os.getenv("PDK_ROOT", prj_root / "gf180mcu")
pdk = os.getenv("PDK", "gf180mcuD")
scl = os.getenv("SCL", "gf180mcu_fd_sc_mcu7t5v0")
gl = os.getenv("GL", False)
slot = os.getenv("SLOT", "1x1")

hdl_toplevel = "chip_top"

def read_patterns_bin(wrapper: BinaryIO):
    def iter_bytes(wrapper):
        for b in iter(lambda: wrapper.read(1), b""):
            yield b[0]

    stream = iter_bytes(wrapper)
    while True:
        try:
            yield vl_decode(stream)
        except (StopIteration, ValueError):
            return

def set_packed_field(dut, updates):
    for key, value in updates.items():
        dut[f"bidir_PAD[{key}]"].value = value

async def set_defaults(dut):
    dut.input_PAD.value = 0

async def enable_power(dut):
    dut.VDD.value = 1
    dut.VSS.value = 0

async def start_clock(clock, freq=40):
    """Start the clock @ freq MHz"""
    c = Clock(clock, 1 / freq * 1000, "ns")
    cocotb.start_soon(c.start())


async def reset(reset, active_low=True, time_ns=9000):
    """Reset dut"""
    cocotb.log.info("Reset asserted...")

    reset.value = not active_low
    await Timer(time_ns, "ns")
    reset.value = active_low

    cocotb.log.info("Reset deasserted.")


async def start_up(dut):
    """Startup sequence"""
    await set_defaults(dut)
    await start_clock(dut.clk_PAD)
    if hasattr(dut, "VDD"):
        await enable_power(dut)
    await reset(dut.rst_n_PAD)

@cocotb.test()
async def test_scan_chains(dut):
    # Create a logger for this testbench
    TCK = 8
    TMS = 9
    TDI = 10
    TDO = 11

    def bidir_update(updates):
        nonlocal dut
        for key, value in updates.items():
            dut[f"bidir_PAD[{key}]"].value = value

    def bidir_get(key):
        nonlocal dut
        return dut[f"bidir_PAD[{key}]"].value

    cocotb.log.info("Initiating startup sequence…")

    # Start up
    bidir_update({TCK: 0, TMS: 0, TDI: 0})
    await start_up(dut)

    cocotb.log.info("Starting…")

    async def jtag_tck(tms=None, tdi=None):
        tms = tms or 0
        tdi = tdi or 0
        
        bidir_update({TCK: 0, TMS: tms, TDI: tdi})
        await ClockCycles(dut.clk_PAD, 32)
        bidir_update({TCK: 1})
        
        tdo = bidir_get(TDO)
        await ClockCycles(dut.clk_PAD, 32)

        set_packed_field(dut, {TCK: 0})

        return tdo

    async def transfer_jtag_ir(ir: int):
        await jtag_tck(tms=0)

        # Run-Test/Idle -> Select-DR-Scan: TMS = 1
        await jtag_tck(tms=1)

        # Select-DR-Scan -> Select-IR-Scan: TMS = 1
        await jtag_tck(tms=1)

        # Select-IR-Scan -> Capture-IR: TMS = 0
        await jtag_tck(tms=0)

        # Capture-IR -> Shift-IR: TMS = 0
        await jtag_tck(tms=0)

        # Shift-IR (x7):        TMS = 0
        # Shift-IR -> Exit1-IR: TMS = 1
        value_out = LogicArray(0, range=Range(7, 'downto', 0))
        for x in range(8):
            bit = await jtag_tck(tms=0 if x != 7 else 1, tdi=ir & 1)
            ir >>= 1
            value_out[x] = bit

        # Exit1-IR -> Update-IR: TMS = 1
        await jtag_tck(tms=1)

        # Update-IR -> Run-Test/Idle
        await jtag_tck(tms=0)

        return value_out

    async def transfer_jtag_dr(dr: LogicArray):
        # Test-Logic-Reset -> Run-Test/Idle: TMS = 0
        await jtag_tck(tms=0)

        # Run-Test/Idle -> Select-DR-Scan: TMS = 1
        await jtag_tck(tms=1)

        # Select-DR-Scan -> Capture-DR: TMS = 0
        await jtag_tck(tms=0)

        # Capture-DR -> Shift-DR: TMS = 0
        await jtag_tck(tms=0)

        # Shift-DR: TMS = 0
        # Shift-DR -> Exit1-DR: TMS = 1
        cycles = len(dr)
        value_out = LogicArray(0, range=Range(cycles-1, 'downto', 0))
        for x in range(cycles):
            bit = await jtag_tck(tms=0 if x != cycles - 1 else 1, tdi=dr[x])
            value_out[x] = bit

        # Exit1-DR -> Update-DR: TMS = 1
        await jtag_tck(tms=1)

        # Update-DR -> Run-Test/Idle: TMS = 0
        await jtag_tck(tms=0)

        return value_out

    # hold TMS high for five TCKs to reset TAP
    for _ in range(5):
        await jtag_tck(tms=1)

    # Run-Test/Idle for the TAP to take control
    await jtag_tck(tms=0)

    # Ensure JTAG works
    await transfer_jtag_ir(0xFE)  # IDCODE
    idcode = await transfer_jtag_dr(LogicArray(0, range=Range(32, 'downto', 0)))
    print(idcode)
    assert idcode == 0x1392001D, hex(idcode)
    
    cocotb.log.info("TAP validated. Proceeding…")

    
    for macro, jtag_address in [
        ("picorv32", 72),
        ("spimemio", 73),
        ("simpleuart", 74)
    ]:
        bad_values = 0
        macro_final_dir = prj_root / "final" / macro
        cocotb.log.info(f"Selecting macro {macro} at JTAG address {jtag_address}…")
        await transfer_jtag_ir(jtag_address)
        with open(macro_final_dir / "mask" / f"{macro}.mask.bin", "rb") as f:
            mask = next(read_patterns_bin(f))
        with (
            open(macro_final_dir / "tvs" / f"{macro}.tvs.bin", "rb") as tvs_f,
            open(macro_final_dir / "au" / f"{macro}.au.bin", "rb") as au_f,
        ):
            for i, (tv, au) in enumerate(
                zip(read_patterns_bin(tvs_f), read_patterns_bin(au_f))
            ):
                cocotb.log.info(f"Running test vector {i}…")
                chain_length = len(tv)
                tv_la = LogicArray(tv.to01(), chain_length)
                await transfer_jtag_dr(tv_la)
                
                out_la = await transfer_jtag_dr(tv_la)
                out = bitarray(str(out_la)) & mask
                diff = out ^ au
                if diff.count(1) != 0:
                    bad_values += 1
                    cocotb.log.error(f"Test vector {i} failed.")
                else:
                    cocotb.log.info(f"Test vector {i} succeeded.")
                # only test one TV per
                break
        assert bad_values == 0, "One or more test vectors failed"



def chip_top_runner():

    sources = []
    defines = {f"SLOT_{slot.upper()}": True}
    includes = [prj_root / "src"]

    if gl:
        # SCL models
        sources.append(Path(pdk_root) / pdk / "libs.ref" / scl / "verilog" / f"{scl}.v")
        sources.append(Path(pdk_root) / pdk / "libs.ref" / scl / "verilog" / "primitives.v")

        # We use the powered netlist
        sources += list(prj_root.glob("final/**/**/*.logical_nl.v"))
        defines = {"FUNCTIONAL": True}
    else:
        sources += list(prj_root.glob("src/*.sv"))

    sources += [
        # IO pad models
        Path(pdk_root) / pdk / "libs.ref/gf180mcu_fd_io/verilog/gf180mcu_fd_io.v",
        Path(pdk_root) / pdk / "libs.ref/gf180mcu_fd_io/verilog/gf180mcu_ws_io.v",
        
        # SRAM macros
        Path(pdk_root) / pdk / "libs.ref/gf180mcu_fd_ip_sram/verilog/gf180mcu_fd_ip_sram__sram512x8m8wm1.v",
        
        # Custom IP
        prj_root / "ip/gf180mcu_ws_ip__id/vh/gf180mcu_ws_ip__id.v",
        prj_root / "ip/gf180mcu_ws_ip__logo/vh/gf180mcu_ws_ip__logo.v",
    ]

    build_args = []

    if sim == "icarus":
        # For debugging
        # build_args = ["-Winfloop", "-pfileline=1"]
        pass

    if sim == "verilator":
        build_args = ["--timing", "--trace", "--trace-fst", "--trace-structs"]

    runner = get_runner(sim)
    runner.build(
        sources=sources,
        hdl_toplevel=hdl_toplevel,
        defines=defines,
        always=True,
        includes=includes,
        build_args=build_args,
        waves=True,
    )

    plusargs = []

    runner.test(
        hdl_toplevel=hdl_toplevel,
        test_module="chip_top_scan,",
        plusargs=plusargs,
        waves=True,
    )


if __name__ == "__main__":
    chip_top_runner()
