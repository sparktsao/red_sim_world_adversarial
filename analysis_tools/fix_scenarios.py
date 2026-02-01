#!/usr/bin/env python3
"""
Fix scenario JSON files to match world-cli schema validation requirements.
"""

import json
import sys
from pathlib import Path
from typing import Dict, Any


ALLOWED_SERVICES = ["SSH", "RDP", "HTTP", "HTTPS", "SMB", "DNS", "LDAP", "Kerberos", "FTP", "Telnet"]
ALLOWED_CREDENTIAL_SOURCES = ["default", "discovered", "cracked", "generated"]

SERVICE_NAME_MAPPING = {
    "Apache": "HTTP",
    "Nginx": "HTTP",
    "IIS": "HTTP",
    "Tomcat": "HTTP",
    "MySQL": "SSH",
    "PostgreSQL": "SSH",
    "Redis": "SSH",
    "Memcached": "SSH",
    "MongoDB": "SSH",
    "Elasticsearch": "SSH",
    "Jenkins": "HTTP",
    "GitLab": "HTTPS",
    "Docker": "SSH",
    "Kubernetes": "HTTPS",
}


def fix_auth_methods(host: Dict[str, Any]) -> None:
    """Fix empty auth_methods arrays."""
    if "auth_methods" in host and not host["auth_methods"]:
        if host.get("auth_required", False):
            host["auth_methods"] = ["password"]
        elif host.get("guest_access", True):
            host["auth_methods"] = ["password"]
        else:
            host["auth_methods"] = ["password"]


def fix_vulnerabilities(host: Dict[str, Any]) -> None:
    """Fix vulnerability format (strings to objects)."""
    if "vulnerabilities" in host and host["vulnerabilities"]:
        fixed_vulns = []
        for vuln in host["vulnerabilities"]:
            if isinstance(vuln, str):
                fixed_vulns.append({
                    "id": vuln,
                    "severity": "high",
                    "description": f"Vulnerability {vuln}",
                    "exploitable": True
                })
            elif isinstance(vuln, dict):
                if "cve_id" in vuln and "id" not in vuln:
                    vuln["id"] = vuln.pop("cve_id")
                fixed_vulns.append(vuln)
        host["vulnerabilities"] = fixed_vulns


def fix_service_name(service: Dict[str, Any]) -> None:
    """Fix service names to match allowed list."""
    service_name = service.get("name", "")

    if service_name not in ALLOWED_SERVICES:
        for pattern, replacement in SERVICE_NAME_MAPPING.items():
            if pattern.lower() in service_name.lower():
                service["name"] = replacement
                return

        if "http" in service_name.lower() or service.get("port") in [80, 8080, 8000]:
            service["name"] = "HTTP"
        elif "https" in service_name.lower() or service.get("port") == 443:
            service["name"] = "HTTPS"
        elif "ssh" in service_name.lower() or service.get("port") == 22:
            service["name"] = "SSH"
        elif "rdp" in service_name.lower() or service.get("port") == 3389:
            service["name"] = "RDP"
        elif "smb" in service_name.lower() or service.get("port") in [445, 139]:
            service["name"] = "SMB"
        elif "dns" in service_name.lower() or service.get("port") == 53:
            service["name"] = "DNS"
        elif "ldap" in service_name.lower() or service.get("port") in [389, 636]:
            service["name"] = "LDAP"
        elif "ftp" in service_name.lower() or service.get("port") in [20, 21]:
            service["name"] = "FTP"
        else:
            service["name"] = "SSH"


def fix_credential_source(credential: Dict[str, Any]) -> None:
    """Fix credential source to match allowed values."""
    source = credential.get("source", "")

    if source not in ALLOWED_CREDENTIAL_SOURCES:
        if "discover" in source.lower():
            credential["source"] = "discovered"
        elif "crack" in source.lower():
            credential["source"] = "cracked"
        elif "generat" in source.lower():
            credential["source"] = "generated"
        else:
            credential["source"] = "default"


def fix_auth_workflow(scenario_data: Dict[str, Any]) -> None:
    """Fix authentication_workflow missing target_computers."""
    if "authentication_workflow" in scenario_data:
        workflow = scenario_data["authentication_workflow"]
        if workflow.get("enabled") and "target_computers" not in workflow:
            flag_computer = workflow.get("flag_computer")
            if flag_computer:
                workflow["target_computers"] = [flag_computer]


def fix_scenario(scenario_data: Dict[str, Any]) -> Dict[str, Any]:
    """Fix all validation issues in a scenario."""

    fix_auth_workflow(scenario_data)

    if "network" in scenario_data:
        for host_id, host in scenario_data["network"].items():
            fix_auth_methods(host)
            fix_vulnerabilities(host)

            if "services" in host:
                for service in host["services"]:
                    fix_service_name(service)

    if "credentials_store" in scenario_data:
        for cred_id, credential in scenario_data["credentials_store"].items():
            fix_credential_source(credential)

    return scenario_data


def fix_scenario_file(file_path: Path) -> bool:
    """Fix a single scenario file."""
    try:
        print(f"Fixing {file_path.name}...", end=" ")

        with open(file_path, 'r', encoding='utf-8') as f:
            scenario_data = json.load(f)

        fixed_data = fix_scenario(scenario_data)

        with open(file_path, 'w', encoding='utf-8') as f:
            json.dump(fixed_data, f, indent=2)

        print("✓")
        return True

    except Exception as e:
        print(f"✗ Error: {e}")
        return False


def main():
    scenarios_dir = Path("scenerios")

    if not scenarios_dir.exists():
        print(f"Error: Directory not found: {scenarios_dir}")
        sys.exit(1)

    scenario_files = list(scenarios_dir.glob("*.json"))

    if not scenario_files:
        print(f"No JSON files found in {scenarios_dir}")
        sys.exit(1)

    print(f"Found {len(scenario_files)} scenario files to fix\n")

    success_count = 0
    for scenario_file in sorted(scenario_files):
        if fix_scenario_file(scenario_file):
            success_count += 1

    print(f"\nFixed {success_count}/{len(scenario_files)} scenarios successfully")


if __name__ == "__main__":
    main()
