#!/usr/bin/env python3
"""Measure the shared-process decision against two explicit modes."""
import argparse
from collections import Counter
import json
from pathlib import Path
import shlex
import shutil
from statistics import median
import subprocess
from time import monotonic

MODES = {"default": [], "shared": ["--shared-process"], "auto": ["--shared-process", "auto"]}
# Number of matched equality mutants, number expected to survive, and
# an optional controlled cost added to every complete test-suite run.
CASES = {"few": (2, 0, 0), "mixed": (16, 8, 0), "survivors": (16, 16, 0), "slow-few": (2, 0, 4)}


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
    return {"Killed": count - survivors, "Survived": survivors}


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


def setup_checkout(checkout):
    subprocess.run(["git", "init", "-q"], cwd=checkout, check=True)
    subprocess.run(["git", "add", "."], cwd=checkout, check=True)
    subprocess.run(
        ["git", "-c", "user.name=benchmark", "-c", "user.email=benchmark@example.invalid",
         "commit", "-qm", "Record benchmark sources"], cwd=checkout, check=True,
    )


def summarize(records, output, scenario):
    lines = [
        f"## Shared-process benchmark: {scenario}", "",
        "Wall times include a fresh build for every invocation and exclude simulator boot. "
        "Each round uses the same simulator, with the app uninstalled between modes.", "",
        "| Mode | Round 1 | Round 2 | Median | Baseline tests | Mutant verdicts | Auto decision |",
        "|---|---:|---:|---:|---:|---|---|",
    ]
    for mode in MODES:
        rows = [row for row in records if row["mode"] == mode]
        times = [row["wallSeconds"] for row in rows]
        time_cells = [f"{value:.1f} s" for value in times]
        verdicts = ", ".join(f"{name} {count}" for name, count in sorted(rows[0]["counts"].items()))
        choices = [("shared" if row["choice"]["used"] else "default") for row in rows if row["choice"]]
        lines.append(f"| {mode} | {' | '.join(time_cells)} | {median(times):.1f} s | "
                     f"{rows[0]['baselineTests']} | {verdicts} | {', '.join(choices) or '—'} |")
    for row in records:
        if row["choice"]:
            lines.append(f"\nRound {row['round']} auto: {row['choice']['reason']}")
    (output / "summary.md").write_text("\n".join(lines) + "\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("scenario", choices=[*CASES, "multi-unit"])
    parser.add_argument("tool", type=Path)
    parser.add_argument("tool_sources", type=Path)
    parser.add_argument("simulator")
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    source = Path(__file__).resolve().parent.parent
    output = args.output.resolve()
    output.mkdir(parents=True)
    fixture = output / "fixture"
    multi = args.scenario == "multi-unit"
    if multi:
        shutil.copytree(args.tool_sources / "Fixtures/SampleApp", fixture)
        setup = ["--project", "SampleApp.xcodeproj", "--scheme", "SampleAppUnits", "--test-plan", "Units",
                 "--prepare", "xcodegen generate --quiet"]
        target = "SampleApp/Units/UnitCases.swift"
        app = "dev.xcmutate.SampleApp"
        expected = None
    else:
        expected = create_fixture(source, fixture, args.scenario)
        shutil.copyfile(source / "scripts/auto-study.xcmutate.yml", fixture / "xcmutate.yml")
        setup = ["--project", "App/App.xcodeproj", "--scheme", "App", "--only-testing", "AppTests"]
        target = "App/App/Cart.swift"
        app = "dev.example.App"
    setup_checkout(fixture)

    records = []
    reference = baseline_tests = None
    for round_number, modes in enumerate((tuple(MODES), tuple(reversed(MODES))), start=1):
        for mode in modes:
            run = output / f"round-{round_number}-{mode}"
            run.mkdir()
            checkout = run / "checkout"
            subprocess.run(["git", "clone", "-q", str(fixture), str(checkout)], check=True)
            subprocess.run(["xcrun", "simctl", "uninstall", args.simulator, app],
                           stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            report_path = run / "mutation.json"
            command = [args.tool.resolve(), "run", *setup, "--destination", f"id={args.simulator}",
                       "--report", f"json:{report_path}", "--work-dir", run / "work", "--no-caffeinate",
                       *MODES[mode], target]
            seconds = invoke(command, checkout, run / "run.log")
            report = json.loads(report_path.read_text())
            verdicts = {item["mutant"]["key"]: item["status"] for item in report["results"]}
            counts = Counter(verdicts.values())
            if not verdicts or report["interrupted"] or counts.keys() & {"CompileError", "NotActivated", "RunnerError"}:
                raise SystemExit(f"{run.name} produced an incomplete result: {counts}")
            if expected is not None and counts != Counter(expected):
                raise SystemExit(f"{run.name}: expected {expected}, got {counts}")
            tests = report["baseline"]["testCount"]
            if reference is None:
                reference, baseline_tests = verdicts, tests
            durations = report["durations"]
            choice = durations.get("sharedProcessChoice")
            equivalent = verdicts == reference and tests == baseline_tests
            records.append({"round": round_number, "mode": mode, "wallSeconds": seconds, "baselineTests": tests,
                            "counts": counts, "choice": choice, "durations": durations, "warnings": report["warnings"],
                            "matchesBaselineVerdicts": equivalent})
            (output / "timings.json").write_text(json.dumps(records, indent=2) + "\n")
            if mode == "auto" and choice is None:
                raise SystemExit(f"{run.name} did not record an auto decision")
            if not equivalent:
                raise SystemExit(f"{run.name} disagrees on tests or per-mutant verdicts")
            shutil.rmtree(checkout)
            shutil.rmtree(run / "work", ignore_errors=True)
    summarize(records, output, args.scenario)


if __name__ == "__main__":
    main()
