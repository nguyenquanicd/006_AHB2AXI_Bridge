"""Run directed AHB burst-end feature checks on the two bridge RTL revisions.

Usage: python sim/scripts/run_burst_end.py --tool-dir TOOL_DIR [--verilator] OUTPUT_DIR
Inputs: project filelist, task-start RTL snapshot, testbench and installed EDA tools.
Outputs: a fresh directory with versions, exact commands, source hashes and VCDs.
Exit 0 when both builds and all expected before/after outcomes are observed.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess

ROOT = Path(__file__).resolve().parents[2]
TOP = "tb_bridge_burst_end"
CASES = {0: "full_burst", 1: "prefix_okay", 2: "prefix_error",
         3: "first_beat_error", 4: "pulse_on_final_beat", 5: "device_single",
         6: "reset_idle", 7: "manager_handoff", 8: "edge_handoff"}
BASELINE_FAILURES = {
    0: "aw_length",
    1: "terminal_data_phase_held",
    2: "terminal_data_phase_held",
    3: "terminal_data_phase_held",
    4: "aw_length",
    5: "aw_address_order",
    7: "terminal_data_phase_held",
    8: "terminal_data_phase_held",
}


def run(argv, cwd, filename, timeout, env, records):
    command = [str(arg) for arg in argv]
    log = cwd / filename
    with log.open("w", encoding="utf-8") as handle:
        try:
            result = subprocess.run(command, cwd=cwd, env=env, stdout=handle,
                                    stderr=subprocess.STDOUT, timeout=timeout)
            status = result.returncode
        except subprocess.TimeoutExpired:
            status = "timeout"
    records.append({"argv": command, "cwd": str(cwd), "timeout_s": timeout,
                    "exit": status, "log": str(log)})
    return status, log.read_text(encoding="utf-8", errors="replace")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--tool-dir", type=Path, required=True)
    parser.add_argument("--verilator", action="store_true",
                        help="use Verilator with the installed native C++ compiler")
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    output = args.output.resolve()
    tool_dir = args.tool_dir.resolve()
    output.mkdir(parents=True, exist_ok=False)
    env = os.environ.copy()
    extra_paths = [str(tool_dir), str(tool_dir.parent / "lib"), env.get("PATH", "")]
    env["PATH"] = os.pathsep.join(extra_paths)
    suffix = ".exe" if os.name == "nt" else ""
    compiler = tool_dir / (("verilator_bin" if args.verilator else "iverilog") + suffix)
    cxx = tool_dir / ("g++" + suffix)
    simulator = tool_dir / ("vvp" + suffix)
    verilator_root = tool_dir.parent / "share/verilator"
    if args.verilator:
        env["VERILATOR_ROOT"] = str(verilator_root)
    filelist = ROOT / "rtl/filelist.f"
    sources = [Path(line.strip()) for line in filelist.read_text().splitlines()
               if line.strip() and not line.lstrip().startswith("#")]
    bench = ROOT / ("sim/tests/" + TOP + ".sv")
    base = ROOT / "sim/snapshots/pre_early_end_rtl"
    usage = {"disk_free_before_bytes": shutil.disk_usage(output).free,
             "peak_ram": "not measured", "concurrency": 1,
             "waveform_scope": "testbench top-level bus signals",
             "waveform_window": "reset through case completion or first failing check"}
    records = []
    inputs = {}
    results = {}
    try:
        run([compiler, "--version" if args.verilator else "-V"], output,
            "compiler-version.log", 15, env, records)
        tool = cxx if args.verilator else simulator
        run([tool, "--version" if args.verilator else "-V"], output,
            "backend-version.log", 15, env, records)
        for label, tree in (("baseline", base), ("modified", ROOT / "rtl")):
            group = output / label
            group.mkdir()
            build = group / "sim.vvp"
            paths = sorted(((ROOT / "rtl" / path).resolve() for path in sources
                            if len(path.parts) > 1))
            paths = sorted(tree / path for path in sources if len(path.parts) == 1) + paths
            inputs[label] = {str(path): hashlib.sha256(path.read_bytes()).hexdigest()
                             for path in (filelist, bench, *paths)}
            defines = ["-DAHB2AXI_LEGACY_PORTS"] if label == "baseline" else []
            if args.verilator:
                build = group / ("sim" + suffix)
                obj = group / "obj"
                status, _ = run([compiler, "--cc", "--main", "--timing", "--trace", "--trace-depth", "1",
                                 "-Wno-fatal", "--top-module", TOP, "--Mdir", obj,
                                 *defines, *paths, bench],
                                group, "elaboration.log", 60, env, records)
                if status == 0:
                    include = verilator_root / "include"
                    runtime = ["verilated.cpp", "verilated_timing.cpp",
                               "verilated_threads.cpp", "verilated_vcd_c.cpp"]
                    generated = sorted(obj.glob("*.cpp"))
                    combined = obj / "model.cpp"
                    combined.write_text("".join(f'#include "{f.name}"\n' for f in generated))
                    status, _ = run([cxx, "-std=c++20", "-pthread", "-O0",
                                     "-DVL_TIME_CONTEXT", "-DVM_TIMING=1",
                                     "-DVM_TRACE=1", "-DVM_TRACE_VCD=1",
                                     "-I", include, "-I", include / "vltstd", "-I", obj,
                                     combined, *(include / f for f in runtime), "-o", build],
                                    group, "compile.log", 180, env, records)
            else:
                status, _ = run([compiler, "-g2012", "-s", TOP, "-o", build,
                                 *defines, *paths, bench], group, "compile.log", 60, env, records)
            if status != 0:
                results[label] = {"compile": status}
                continue
            results[label] = {}
            for case_id, case_name in CASES.items():
                case = group / case_name
                case.mkdir()
                executable = [build] if args.verilator else [simulator, build]
                status, log = run([*executable, f"+CASE={case_id}", "+WAVE"],
                                  case, "run.log", 8, env, records)
                expected_failure = BASELINE_FAILURES.get(case_id) if label == "baseline" else None
                if expected_failure:
                    accepted = (status == 1 and
                                f"TB_RESULT: FAIL {expected_failure} " in log)
                else:
                    accepted = (status == 0 and f"TB_CASE_COMPLETE {case_id}" in log
                                and "TB_RESULT: FAIL" not in log)
                results[label][case_name] = {"exit": status, "met": accepted,
                                             "expected": expected_failure or "pass"}
    finally:
        usage["disk_free_after_bytes"] = shutil.disk_usage(output).free
        usage["output_bytes_before_metadata"] = sum(
            path.stat().st_size for path in output.rglob("*") if path.is_file())
        (output / "resource_usage.json").write_text(json.dumps(usage, indent=2) + "\n")
        report = {"seed": 0, "commands": records, "inputs_sha256": inputs, "cases": results}
        (output / "comparison.json").write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps(results, indent=2))
    return int(not all(
        len(results.get(label, {})) == len(CASES) and all(
            case["met"] for case in results[label].values())
        for label in ("baseline", "modified")
    ))


if __name__ == "__main__":
    raise SystemExit(main())
