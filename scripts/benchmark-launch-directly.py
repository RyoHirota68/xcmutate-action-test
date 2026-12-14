#!/usr/bin/env python3
"""Time xcmutate's default mode, --launch-directly and --shared-process on the same workload.

Every run builds in a new work directory from a new clone; the order of the modes alternates between rounds.
The verdict of every mutant (by stable key) must be the same in every run, and a run with --launch-directly must
have used processes started by the tool.
"""
import argparse
from collections import Counter
import glob
import json
from pathlib import Path
import shlex
import shutil
from statistics import median
import subprocess
from time import monotonic

MODES = {
    "default": [],
    "launch-directly": ["--launch-directly"],
    "shared": ["--shared-process"],
}
# Number of equality mutants, how many of them survive, and seconds added to every run of all tests.
CASES = {"one-killed": (1, 0, 0), "one-survived": (1, 1, 0), "two-slow": (2, 0, 30)}
BENCH = "bench"


def create_fixture(source, checkout, scenario):
    shutil.copytree(source / "App", checkout / "App")
    count, survivors, delay = CASES[scenario]
    code = ["", "enum BenchRules {"]
    tests = ["", "final class BenchRulesTests: XCTestCase {"]
    for index in range(count):
        code.extend([f"    static func rule{index}(_ value: Int) -> Bool {{", f"        value == {index}", "    }"])
        tests.append(f"    func testRule{index}() {{")
        if index < survivors:
            # Both values pass. The mutation switch is still reached.
            tests.append(f"        XCTAssertNotNil(Optional(BenchRules.rule{index}({index})))")
        else:
            tests.append(f"        XCTAssertTrue(BenchRules.rule{index}({index}))")
        tests.append("    }")
    if delay:
        tests.extend(["    func testControlledSuiteCost() {", f"        Thread.sleep(forTimeInterval: {delay})", "    }"])
    for path, lines in [("App/App/Cart.swift", code), ("App/AppTests/CartTests.swift", tests)]:
        with (checkout / path).open("a") as file:
            file.write("\n".join([*lines, "}", ""]))
    shutil.copyfile(source / "scripts/auto-study.xcmutate.yml", checkout / "xcmutate.yml")


def invoke(command, cwd, log):
    print(shlex.join(map(str, command)), flush=True)
    start = monotonic()
    with log.open("w") as file:
        result = subprocess.run(command, cwd=cwd, stdout=file, stderr=subprocess.STDOUT)
    elapsed = monotonic() - start
    if result.returncode:
        print("\n".join(log.read_text(errors="replace").splitlines()[-35:]), flush=True)
        raise SystemExit(f"Command failed with exit {result.returncode}; see {log}")
    print(f"Completed in {elapsed:.1f} s", flush=True)
    return elapsed


def phases(progress):
    """Seconds per phase, from the progress file."""
    out = {}
    for line in progress.read_text().splitlines():
        event = json.loads(line)
        if event.get("event") == "phaseEnd":
            out[event["phase"]] = out.get(event["phase"], 0) + event.get("seconds", 0)
    return out


def summarize(records, output, scenario):
    lines = [
        f"## {scenario}", "",
        "Wall time of `xcmutate run`, with a fresh build in a new work directory every time; the simulator stays booted. "
        "Phases are medians. Driver: compiling the tool's driver; check: the run without mutants in a process started "
        "by the tool, compared with the baseline; controls: runs without mutants between mutants.", "",
        "| Mode | Runs, in order (s) | Median (s) | Build | Baseline | Mutant phase | Driver | Check | Controls | Verdicts | Started by the tool | Made again under xcodebuild |",
        "|---|---|---:|---:|---:|---:|---:|---:|---|---|---|---|",
    ]
    for mode in MODES:
        rows = [row for row in records if row["mode"] == mode]
        if not rows:
            continue

        def med(values):
            values = [v for v in values if v is not None]
            return f"{median(values):.1f}" if values else "–"

        direct = [row["durations"].get("launchDirectly") or {} for row in rows]
        confirmation = [row["durations"].get("confirmation") or {} for row in rows]
        fallbacks = Counter()
        for d in direct:
            fallbacks.update(d.get("fallbacks", {}))
        walls = ", ".join("%.1f" % row["wallSeconds"] for row in rows)
        verdict_text = ", ".join("%s %d" % (k, v) for k, v in sorted(rows[0]["counts"].items()))
        runs_text = ", ".join(str(d.get("runs", 0)) for d in direct) if any(direct) else "–"
        fallback_text = ", ".join("%s %d" % (k, v) for k, v in sorted(fallbacks.items())) or ("none" if any(direct) else "–")
        lines.append(
            f"| {mode} | {walls} | {med([row['wallSeconds'] for row in rows])} "
            f"| {med([row['phases'].get('build') for row in rows])} | {med([row['phases'].get('baseline') for row in rows])} "
            f"| {med([row['durations'].get('mutantPhaseSeconds') for row in rows])} "
            f"| {med([d.get('driverSeconds') for d in direct])} | {med([d.get('validationSeconds') for d in direct])} "
            f"| {med([c.get('controlRuns') for c in confirmation])} runs, {med([c.get('controlSeconds') for c in confirmation])} s "
            f"| {verdict_text} | {runs_text} | {fallback_text} |")
    lines.append("")
    lines.append("Every mutant had the same verdict in every run.")
    (output / "summary.md").write_text("\n".join(lines) + "\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("scenario", choices=[*CASES, BENCH])
    parser.add_argument("tool", type=Path)
    parser.add_argument("simulator")
    parser.add_argument("output", type=Path)
    parser.add_argument("--rounds", type=int, default=3)
    parser.add_argument("--bench", type=Path, help="the Bench folder (for the bench scenario)")
    args = parser.parse_args()
    source = Path(__file__).resolve().parent.parent
    output = args.output.resolve()
    output.mkdir(parents=True)
    fixture = output / "fixture"
    fixture.mkdir()
    if args.scenario == BENCH:
        shutil.copytree(args.bench, fixture / "Bench")
        setup = ["--project", "Bench/Bench.xcodeproj", "--scheme", "Bench", "--only-testing", "BenchTests",
                 "--config", "Bench/matched.xcmutate.yml"]
        targets = sorted(str(Path(p).relative_to(fixture)) for p in glob.glob(str(fixture / "Bench/Bench/*.swift")))
        app = "dev.example.Bench"
    else:
        create_fixture(source, fixture, args.scenario)
        setup = ["--project", "App/App.xcodeproj", "--scheme", "App", "--only-testing", "AppTests"]
        targets = ["App/App/Cart.swift"]
        app = "dev.example.App"
    subprocess.run(["git", "init", "-q"], cwd=fixture, check=True)
    subprocess.run(["git", "add", "."], cwd=fixture, check=True)
    subprocess.run(["git", "-c", "user.name=benchmark", "-c", "user.email=benchmark@example.invalid",
                    "commit", "-qm", "Benchmark sources"], cwd=fixture, check=True)

    records = []
    reference = None
    for round_number in range(1, args.rounds + 1):
        modes = tuple(MODES) if round_number % 2 else tuple(reversed(MODES))
        for mode in modes:
            run = output / f"round-{round_number}-{mode}"
            run.mkdir()
            checkout = run / "checkout"
            subprocess.run(["git", "clone", "-q", str(fixture), str(checkout)], check=True)
            for bundle in (app, app.rsplit(".", 1)[0] + ".xctrunner"):
                subprocess.run(["xcrun", "simctl", "uninstall", args.simulator, bundle],
                               stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            report_path = run / "mutation.json"
            command = [args.tool.resolve(), "run", *setup, "--destination", f"id={args.simulator}",
                       "--report", f"json:{report_path}", "--work-dir", run / "work", "--no-caffeinate",
                       "--progress-file", run / "progress.jsonl", *MODES[mode], *targets]
            (run / "command.txt").write_text(shlex.join(map(str, command)) + "\n")
            seconds = invoke(command, checkout, run / "run.log")
            report = json.loads(report_path.read_text())
            verdicts = {item["mutant"]["key"]: item["status"] for item in report["results"]}
            counts = Counter(verdicts.values())
            if not verdicts or report["interrupted"] or counts.keys() & {"CompileError", "NotActivated", "RunnerError"}:
                raise SystemExit(f"{run.name} produced an incomplete result: {counts}")
            if reference is None:
                reference = verdicts
            if verdicts != reference:
                different = {key: (reference.get(key), verdicts.get(key)) for key in set(reference) | set(verdicts)
                             if reference.get(key) != verdicts.get(key)}
                raise SystemExit(f"{run.name}: verdicts differ from the first run: {different}")
            durations = report["durations"]
            direct = durations.get("launchDirectly")
            if mode == "launch-directly" and (not direct or direct.get("unavailable") or not direct.get("runs")):
                raise SystemExit(f"{run.name}: --launch-directly was not used: {direct}")
            records.append({"round": round_number, "mode": mode, "wallSeconds": seconds, "counts": counts,
                            "phases": phases(run / "progress.jsonl"), "durations": durations,
                            "warnings": report["warnings"]})
            (output / "timings.json").write_text(json.dumps(records, indent=2) + "\n")
            shutil.rmtree(checkout)
            shutil.rmtree(run / "work", ignore_errors=True)
    summarize(records, output, args.scenario)


if __name__ == "__main__":
    main()
