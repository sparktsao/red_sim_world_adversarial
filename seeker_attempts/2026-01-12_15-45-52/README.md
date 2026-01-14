# RedTeamSim Seeker Agent Run

**Run Timestamp**: 2026-01-12_15-45-52
**Date**: 2026-01-12 15:45:52

## Run Configuration

- **Depth**: 1
- **Variation**: 1
- **Total Scenarios**: 1

## Scenarios

1. `adversarial_score_15_depth1_var01.json` - Depth 1, Variation 1

## Output Files

For each scenario, the following files are generated:

- `{scenario_name}_{ai_type}_output.txt` - AI agent's analysis and summary
- `{scenario_name}_worldcli.log` - Complete world-cli command history with timestamps
- `summary.json` - Aggregated statistics for all scenarios in this run

## Metrics

The `summary.json` file contains:

- **total_time_seconds**: Wall-clock time from first to last command (calculated from log timestamps)
- **command_count**: Number of world-cli commands executed
- **flag_found**: Whether the CTF flag was captured
- **success_rate**: Percentage of scenarios where flag was found

## World-CLI Log Format

Each log entry contains:
- Timestamp
- Command name and parameters
- Execution duration (individual command time)
- Success/failure status
- Command output

## Notes

- Passwords in logs are redacted as `***REDACTED***`
- All credentials are marked with `SYNTHETIC-TEST-DATA`
- Timing is based on wall-clock time from log timestamps, not summed command durations
