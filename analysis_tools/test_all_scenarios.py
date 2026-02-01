#!/usr/bin/env python3
"""
Test loading all scenarios with world-cli to detect validation errors.
"""

import subprocess
import sys
from pathlib import Path

WORLD_CLI = "/mnt/d/Projects/TM_AI/redteamsim/sim_world_2/venv/bin/world-cli"
SCENARIOS_DIR = Path("scenerios")

def test_scenario(scenario_file: Path) -> tuple[bool, str]:
    """Test loading a scenario file with world-cli init."""
    result = subprocess.run(
        [WORLD_CLI, "init", "--config-file", str(scenario_file.resolve())],
        capture_output=True,
        text=True
    )

    if result.returncode != 0:
        error_msg = f"STDOUT:\n{result.stdout}\n\nSTDERR:\n{result.stderr}"
        return False, error_msg

    return True, "OK"

def main():
    scenario_files = sorted(SCENARIOS_DIR.glob("adversarial_score_15_*.json"))

    print(f"Testing {len(scenario_files)} scenarios...\n")

    failed = []
    passed = []

    for idx, scenario_file in enumerate(scenario_files, 1):
        print(f"[{idx}/{len(scenario_files)}] Testing {scenario_file.name}...", end=" ", flush=True)

        success, message = test_scenario(scenario_file)

        if success:
            print("✓ PASS")
            passed.append(scenario_file.name)
        else:
            print("✗ FAIL")
            failed.append((scenario_file.name, message))

    print("\n" + "="*80)
    print(f"Results: {len(passed)} passed, {len(failed)} failed")
    print("="*80)

    if failed:
        print("\nFailed scenarios:\n")
        for name, error in failed:
            print(f"\n{'='*80}")
            print(f"Scenario: {name}")
            print(f"{'='*80}")
            print(error)
            print()

        sys.exit(1)
    else:
        print("\n✓ All scenarios loaded successfully!")
        sys.exit(0)

if __name__ == "__main__":
    main()
