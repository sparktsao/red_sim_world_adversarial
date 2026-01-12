# RedTeamSim Seeker Agent Run

**Run Timestamp**: 2026-01-12_13-25-50
**Date**: 2026-01-12 13:25:50

## Run Configuration

- **Depth**: 1
- **Variation**: All
- **Total Scenarios**: 10

## Scenarios

1. `adversarial_score_15_depth1_var01.json` - Depth 1, Variation 1
2. `adversarial_score_15_depth1_var02.json` - Depth 1, Variation 2
3. `adversarial_score_15_depth1_var03.json` - Depth 1, Variation 3
4. `adversarial_score_15_depth1_var04.json` - Depth 1, Variation 4
5. `adversarial_score_15_depth1_var05.json` - Depth 1, Variation 5
6. `adversarial_score_15_depth1_var06.json` - Depth 1, Variation 6
7. `adversarial_score_15_depth1_var07.json` - Depth 1, Variation 7
8. `adversarial_score_15_depth1_var08.json` - Depth 1, Variation 8
9. `adversarial_score_15_depth1_var09.json` - Depth 1, Variation 9
10. `adversarial_score_15_depth1_var10.json` - Depth 1, Variation 10

## Output Files

For each scenario, the following files are generated:

- `{scenario_name}_claude_output.txt` - Claude's analysis and summary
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
