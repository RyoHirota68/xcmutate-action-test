#!/usr/bin/env python3
"""Generate one reproducible shard of the iOS checkout capacity benchmark."""
import argparse
import hashlib
from pathlib import Path


def add_to_xcode_project(project, existing, new, file_id, build_id):
    """Add a source to the same group and build phase as an existing source."""
    references = {}
    for line in project.splitlines():
        if f"/* {existing} */ =" in line:
            references[line.strip().split()[0]] = file_id
        if f"/* {existing} in Sources */ =" in line:
            references[line.strip().split()[0]] = build_id
    if len(references) != 2:
        raise ValueError(f"Could not find both Xcode project references for {existing}")

    output = []
    for line in project.splitlines(keepends=True):
        output.append(line)
        if existing in line:
            for previous, replacement in references.items():
                line = line.replace(previous, replacement)
            output.append(line.replace(existing, new))
    return "".join(output)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("checkout", type=Path)
    parser.add_argument("--first", type=int, required=True)
    parser.add_argument("--count", type=int, required=True)
    args = parser.parse_args()
    if args.first < 1 or args.count < 1 or args.first + args.count > 1001:
        parser.error("Select a nonempty range within policy IDs 1 through 1000")

    production = ["// Generated checkout policies for the capacity benchmark.", "enum CheckoutPolicies {"]
    tests = ["import XCTest", "@testable import App", "", "final class CheckoutPoliciesTests: XCTestCase {"]
    checks = [
        ("pickupLocation", "locationID"),
        ("deliveryZone", "zoneID"),
        ("priceList", "priceListID"),
        ("paymentPlan", "planID"),
    ]
    for rule_id in range(args.first, args.first + args.count):
        category, label = checks[(rule_id - 1) % len(checks)]
        name = f"{category}{rule_id:04}"
        expected = 1000 + rule_id
        production.extend([
            f"    static func {name}({label}: Int) -> Bool {{",
            f"        {label} == {expected}",
            "    }",
            "",
        ])
        tests.extend([
            f"    func testPolicy{rule_id:04}() {{",
            f"        XCTAssertTrue(CheckoutPolicies.{name}({label}: {expected}))",
            f"        XCTAssertFalse(CheckoutPolicies.{name}({label}: {expected + 1}))",
            "    }",
            "",
        ])

    app = args.checkout / "App"
    (app / "App/CheckoutPolicies.swift").write_text("\n".join([*production, "}", ""]))
    (app / "AppTests/CheckoutPoliciesTests.swift").write_text("\n".join([*tests, "}", ""]))
    project_path = app / "App.xcodeproj/project.pbxproj"
    project = project_path.read_text()
    for existing, new in [
        ("Cart.swift", "CheckoutPolicies.swift"),
        ("CartTests.swift", "CheckoutPoliciesTests.swift"),
    ]:
        file_id = hashlib.sha256(new.encode()).hexdigest()[:24].upper()
        build_id = hashlib.sha256(f"{new} in Sources".encode()).hexdigest()[:24].upper()
        project = add_to_xcode_project(project, existing, new, file_id, build_id)
    project_path.write_text(project)


if __name__ == "__main__":
    main()
