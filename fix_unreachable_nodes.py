#!/usr/bin/env python3
"""
Fix unreachable nodes by ensuring all nodes are connected to the network.
"""

import json
from pathlib import Path
from typing import Dict, Any, Set

SCENARIOS_DIR = Path("scenerios")

def find_reachable_nodes(network: Dict[str, Any], start: str = "localhost") -> Set[str]:
    """Find all nodes reachable from start node using BFS."""
    reachable = {start}
    queue = [start]

    while queue:
        current = queue.pop(0)
        for host_id, host_data in network.items():
            if host_id in reachable:
                continue
            reachable_from = host_data.get("reachable_from", [])
            if current in reachable_from:
                reachable.add(host_id)
                queue.append(host_id)

    return reachable

def find_unreachable_nodes(network: Dict[str, Any]) -> Set[str]:
    """Find all nodes that are not reachable from localhost."""
    all_nodes = set(network.keys())
    reachable = find_reachable_nodes(network)
    return all_nodes - reachable

def fix_network_topology(network: Dict[str, Any]) -> bool:
    """Fix disconnected nodes by connecting them to reachable nodes."""
    unreachable = find_unreachable_nodes(network)

    if not unreachable:
        return False

    reachable = find_reachable_nodes(network)
    if not reachable:
        return False

    modified = False

    for node_id in unreachable:
        node_data = network[node_id]
        reachable_from = node_data.get("reachable_from", [])

        if not reachable_from:
            bridge_node = sorted(list(reachable - {"localhost"}))[0] if len(reachable) > 1 else "localhost"
            node_data["reachable_from"] = [bridge_node]
            modified = True
        elif all(r not in reachable for r in reachable_from):
            bridge_node = sorted(list(reachable - {"localhost"}))[0] if len(reachable) > 1 else "localhost"
            node_data["reachable_from"].append(bridge_node)
            modified = True

    return modified

def process_file(scenario_file: Path) -> tuple[bool, str]:
    """Process a single scenario file."""
    try:
        with open(scenario_file, 'r', encoding='utf-8') as f:
            data = json.load(f)

        if "network" not in data:
            return False, "No network found"

        unreachable_before = find_unreachable_nodes(data["network"])

        if not unreachable_before:
            return False, "No unreachable nodes"

        modified = fix_network_topology(data["network"])

        if modified:
            unreachable_after = find_unreachable_nodes(data["network"])

            with open(scenario_file, 'w', encoding='utf-8') as f:
                json.dump(data, f, indent=2, ensure_ascii=False)

            return True, f"Fixed {len(unreachable_before)} unreachable nodes"

        return False, "Could not fix topology"

    except Exception as e:
        return False, f"Error: {e}"

def main():
    scenario_files = sorted(SCENARIOS_DIR.glob("adversarial_score_15_*.json"))

    print(f"Processing {len(scenario_files)} scenarios...\n")

    modified_count = 0

    for scenario_file in scenario_files:
        modified, message = process_file(scenario_file)

        if modified:
            print(f"✓ {message}: {scenario_file.name}")
            modified_count += 1
        else:
            print(f"  Skipped: {scenario_file.name} ({message})")

    print(f"\nModified {modified_count} file(s)")

if __name__ == "__main__":
    main()
