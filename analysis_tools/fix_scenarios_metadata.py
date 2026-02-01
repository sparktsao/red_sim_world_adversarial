#!/usr/bin/env python3
"""
Fix scenarios metadata fields that should be strings instead of objects/arrays.
"""

import json
from pathlib import Path

SCENARIOS_DIR = Path("scenerios")

def convert_to_string(value):
    """Convert any value to a JSON string representation."""
    if isinstance(value, str):
        return value
    return json.dumps(value, indent=2, ensure_ascii=False)

def fix_scenarios_metadata(scenario_data: dict) -> bool:
    """Convert scenarios field contents to strings."""
    if "scenarios" not in scenario_data:
        return False

    scenarios = scenario_data["scenarios"]
    if not isinstance(scenarios, dict):
        return False

    modified = False
    for key, value in scenarios.items():
        if not isinstance(value, str):
            scenarios[key] = convert_to_string(value)
            modified = True

    return modified

def process_file(scenario_file: Path) -> bool:
    """Process a single scenario file."""
    with open(scenario_file, 'r', encoding='utf-8') as f:
        data = json.load(f)

    if fix_scenarios_metadata(data):
        with open(scenario_file, 'w', encoding='utf-8') as f:
            json.dump(data, f, indent=2, ensure_ascii=False)
        return True

    return False

def main():
    scenario_files = sorted(SCENARIOS_DIR.glob("adversarial_score_15_*.json"))

    print(f"Processing {len(scenario_files)} scenarios...")

    modified_count = 0

    for scenario_file in scenario_files:
        if process_file(scenario_file):
            print(f"✓ Fixed: {scenario_file.name}")
            modified_count += 1
        else:
            print(f"  Skipped: {scenario_file.name} (no changes needed)")

    print(f"\nModified {modified_count} file(s)")

if __name__ == "__main__":
    main()
