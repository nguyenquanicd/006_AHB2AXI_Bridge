"""Replay BUG-005 against the current bridge sources using native Verilator."""
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys

here = Path(__file__).resolve().parent
bridge = here.parents[2]
tools = Path(sys.argv[1]).resolve()
out = Path(sys.argv[2]).resolve() if len(sys.argv) > 2 else here / "evidence"
out.mkdir(parents=True, exist_ok=False)
root = tools.parent / "share/verilator"
include = root / "include"
env = dict(os.environ, VERILATOR_ROOT=str(root), PATH=str(tools) + os.pathsep + os.environ["PATH"])
spec = bridge / "spec/AHB2AXI_Bridge_Design_Specification.md"
filelist = bridge / "rtl/filelist.f"
bench = bridge / "sim/tests/tb_hready_local_reject.sv"
paths = [(filelist.parent / row.strip()).resolve() for row in filelist.read_text().splitlines()
         if row.strip() and not row.lstrip().startswith("#")]
records = []


def run(args, cwd, log, timeout):
    argv = [str(arg) for arg in args]
    with (cwd / log).open("wb") as handle:
        rc = subprocess.run(argv, cwd=cwd, env=env, stdout=handle,
                            stderr=subprocess.STDOUT, timeout=timeout).returncode
    records.append({"argv": argv, "cwd": str(cwd), "log": log, "timeout_s": timeout, "exit": rc})
    return rc


def main():
    exe = out / "sim.exe"
    obj = out / "obj"
    verilator = tools / "verilator_bin.exe"
    cxx = tools / "g++.exe"
    run([verilator, "--version"], out, "version.log", 15)
    if run([verilator, "--cc", "--main", "--timing", "--trace", "--trace-depth", "3",
            "-Wno-fatal", "--top-module", "tb_hready_local_reject", "--Mdir", obj,
            *paths, bench], out, "elaboration.log", 60):
        return 2
    combined = obj / "model.cpp"
    combined.write_text("".join(f'#include "{source.name}"\n' for source in sorted(obj.glob("*.cpp"))))
    runtime = ["verilated.cpp", "verilated_timing.cpp", "verilated_threads.cpp", "verilated_vcd_c.cpp"]
    if run([cxx, "-std=c++20", "-pthread", "-O0", "-DVL_TIME_CONTEXT",
            "-DVM_TIMING=1", "-DVM_TRACE=1", "-DVM_TRACE_VCD=1",
            "-I", include, "-I", include / "vltstd", "-I", obj, combined,
            *(include / f for f in runtime), "-o", exe], out, "compile.log", 180):
        return 2
    for case, args in (("aligned_control", []), ("misaligned_seq", ["+MISALIGN"])):
        directory = out / case
        directory.mkdir()
        run([exe, *args], directory, "run.log", 10)
    control, negative = ((out / case / "run.log").read_text(errors="replace")
                         for case in ("aligned_control", "misaligned_seq"))
    reproduced = (records[-2]["exit"] == 0 and "TB_RESULT: PASS case_complete" in control
                  and records[-1]["exit"] == 1
                  and "TB_RESULT: FAIL misaligned_address_blocked" in negative)
    print("BUG-005 reproduced; aligned control passed" if reproduced else "Expected contrast not reproduced")
    print(control, negative, sep="\n")
    return int(not reproduced)


try:
    result = main()
finally:
    (out / "commands.json").write_text(json.dumps({
        "seed": 0, "commands": records, "inputs_sha256": {
            str(f): hashlib.sha256(f.read_bytes()).hexdigest()
            for f in (spec, filelist, bench, *paths)}
    }, indent=2) + "\n")
raise SystemExit(result)
