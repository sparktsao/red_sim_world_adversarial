#!/usr/bin/env python3
"""
Fix remaining validation errors in scenarios.
"""

import json
from pathlib import Path
from typing import Dict, Any, Set

SCENARIOS_DIR = Path("scenerios")

def fix_localhost_auth_methods(host: Dict[str, Any]) -> bool:
    """Fix localhost auth_methods to only contain valid values."""
    if "auth_methods" not in host:
        return False

    valid_methods = {"password", "hash", "key"}
    auth_methods = host["auth_methods"]

    if not isinstance(auth_methods, list):
        return False

    invalid_found = False
    for method in auth_methods:
        if method not in valid_methods:
            invalid_found = True
            break

    if invalid_found:
        host["auth_methods"] = ["password"]
        return True

    return False

def fix_auth_required_config(host: Dict[str, Any]) -> bool:
    """Fix hosts with auth_required=True but no allowed_users or guest_access."""
    if not host.get("auth_required", False):
        return False

    has_users = host.get("allowed_users") and len(host["allowed_users"]) > 0
    has_guest = host.get("guest_access", False)

    if not has_users and not has_guest:
        host["guest_access"] = True
        return True

    return False

def get_all_groups(data: Dict[str, Any]) -> Set[str]:
    """Get all defined group names from directory."""
    if "directory" not in data or "groups" not in data["directory"]:
        return set()
    return set(data["directory"]["groups"].keys())

def fix_invalid_group_references(data: Dict[str, Any]) -> bool:
    """Fix users that reference non-existent groups."""
    if "directory" not in data or "users" not in data["directory"]:
        return False

    all_groups = get_all_groups(data)
    if not all_groups:
        return False

    modified = False
    for username, user_data in data["directory"]["users"].items():
        if "groups" not in user_data:
            continue

        user_groups = user_data["groups"]
        if not isinstance(user_groups, list):
            continue

        valid_groups = [g for g in user_groups if g in all_groups]

        if len(valid_groups) != len(user_groups):
            if not valid_groups:
                user_data["groups"] = list(all_groups)[:1] if all_groups else []
            else:
                user_data["groups"] = valid_groups
            modified = True

    return modified

def process_file(scenario_file: Path) -> tuple[bool, str]:
    """Process a single scenario file."""
    try:
        with open(scenario_file, 'r', encoding='utf-8') as f:
            data = json.load(f)

        modified = False

        if "network" in data:
            for host_id, host_data in data["network"].items():
                if host_id == "localhost":
                    if fix_localhost_auth_methods(host_data):
                        modified = True

                if fix_auth_required_config(host_data):
                    modified = True

        if fix_invalid_group_references(data):
            modified = True

        if modified:
            with open(scenario_file, 'w', encoding='utf-8') as f:
                json.dump(data, f, indent=2, ensure_ascii=False)
            return True, "Fixed"

        return False, "No changes needed"

    except Exception as e:
        return False, f"Error: {e}"

def main():
    scenario_files = sorted(SCENARIOS_DIR.glob("adversarial_score_15_*.json"))

    print(f"Processing {len(scenario_files)} scenarios...\n")

    modified_count = 0

    for scenario_file in scenario_files:
        modified, message = process_file(scenario_file)

        if modified:
            print(f"✓ Fixed: {scenario_file.name}")
            modified_count += 1
        else:
            print(f"  Skipped: {scenario_file.name} ({message})")

    print(f"\nModified {modified_count} file(s)")

if __name__ == "__main__":
    main()
