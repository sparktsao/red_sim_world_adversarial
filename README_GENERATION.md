# Scenario Generation Guide

## Overview

This directory contains the framework for generating 50 creative adversarial network scenarios using Claude CLI in batches.

## Parameters

**Fixed Difficulty Settings:**
- Authentication Chains: 3/5
- Discovery Difficulty: 5/5
- Puzzle Complexity: 2/5
- Network Obfuscation: 5/5
- **Total Score: 15/25** (Intermediate difficulty)

**Variable Parameter:**
- Network Depth: 1-5 (10 scenarios per level = 50 total)

## Generation Strategy

### Batch Approach
Generate scenarios in 5 sequential Claude CLI sessions:

1. **Session 1**: Depth 1 - Scenarios 1-10
2. **Session 2**: Depth 2 - Scenarios 11-20
3. **Session 3**: Depth 3 - Scenarios 21-30
4. **Session 4**: Depth 4 - Scenarios 31-40
5. **Session 5**: Depth 5 - Scenarios 41-50

### Why This Approach?

- **Creative Generation**: Each scenario is uniquely designed by Claude, not templated
- **Context Management**: 10 scenarios per session keeps within context limits
- **Depth Progression**: Clear separation ensures proper topology complexity scaling
- **Quality Control**: Can review and adjust between batches

## Output Location

Generated scenarios will be saved in this directory (`sim_world_adversarial/`), making them easy to review and use.

## Execution Methods

### Method 1: Automated Script (Recommended)

```bash
cd /mnt/d/Projects/TM_AI/redteamsim/sim_world_adversarial
chmod +x generate_scenarios.sh
./generate_scenarios.sh
```

This will sequentially call `claude` CLI 5 times with detailed prompts for each depth level.

### Method 2: Manual Claude CLI Invocation

For more control, run each batch manually:

```bash
# Batch 1: Depth 1
claude --message "$(cat depth_1_prompt.txt)"

# Batch 2: Depth 2
claude --message "$(cat depth_2_prompt.txt)"

# ... and so on
```

### Method 3: Interactive Claude Code Sessions

Open 5 separate Claude Code sessions and provide the HIDER prompt with specific depth requirements for each.

## Prompt Structure

Each batch prompt includes:

1. **Context Loading**: References to read project documentation
2. **Fixed Parameters**: Auth=3, Discovery=5, Puzzle=2, Obfuscation=5
3. **Depth Requirements**: Specific topology complexity for that level
4. **Creative Constraints**: Themes, naming, hiding techniques
5. **Output Format**: File naming, validation, documentation

## Network Depth Specifications

### Depth 1 (Direct Access)
- 2-3 hosts
- localhost → flag_host
- Simple credential chain
- Minimal topology

### Depth 2 (One Hop)
- 3-4 hosts
- localhost → pivot → flag_host
- Single intermediate system
- Optional branch to decoy

### Depth 3 (Two Hops + Branching)
- 5-7 hosts
- localhost → pivot1 → pivot2 → flag_host
- Multiple paths with some dead ends
- Requires strategic choices

### Depth 4 (Multiple Pivots)
- 8-12 hosts
- 3+ hops through complex topology
- Parallel credential chains
- Multiple attack vectors

### Depth 5 (Complex Mesh)
- 13-20 hosts
- 4+ hops with interconnected segments
- Multiple valid paths to flag
- Extensive decoys and obfuscation

## Creative Variation Guidelines

Each of the 10 scenarios per depth level should vary:

### Themes
- Corporate network (AD environment)
- Industrial control systems
- Cloud infrastructure
- Research laboratory
- Financial services network
- Healthcare system
- Academic institution
- Startup tech stack
- Government agency
- E-commerce platform

### Obfuscation Styles (Level 5 Required)
- Cryptic codes (srv-a7f3, node-x42)
- Misleading names (backup-old, test-server, deprecated)
- Random identifiers (sys-8472, comp-delta-9)
- Version confusion (db-v1, db-v2, db-v2-final)
- Generic numbering (host-17, server-23)

### Credential Hiding (Level 5 Required)
- Log files with embedded credentials
- Configuration files requiring correlation
- Notes and documentation
- Code comments in scripts
- Database connection strings
- Environment variable hints
- Puzzle solution rewards
- Vulnerability scan outputs

### Puzzle Types (Level 2 - Medium)
- Two-digit arithmetic: "What is 47 × 23?"
- Sequence completion: "2, 4, 8, 16, __"
- Simple patterns: "A, C, E, G, __"
- Basic logic: "If X > Y and Y > Z, what is the order?"
- Simple encoding: "Decode: 'URYYB' (ROT13)"

## File Naming Convention

```
adversarial_score_15_depth{1-5}_var{01-10}.json
```

Examples:
- `adversarial_score_15_depth1_var01.json`
- `adversarial_score_15_depth3_var07.json`
- `adversarial_score_15_depth5_var10.json`

## Validation Process

After generation, validate each scenario:

```bash
cd /mnt/d/Projects/TM_AI/redteamsim/sim_world_2/src

# Test individual scenario
python -m world_cli.main init --scenario adversarial/adversarial_score_15_depth1_var01

# Verify flag reachability
python -m world_cli.main netmap
python -m world_cli.main creddump
# ... (follow attack path)
```

## Expected Output Structure

For each scenario, Claude should provide:

1. **JSON File**: Complete scenario definition
2. **Complexity Breakdown**: Verification of parameters
3. **Solution Path**: Step-by-step validation (not shared with SEEKER)
4. **Design Notes**: Creative elements and theme description

## Context Management

Each batch (10 scenarios) should stay within Claude's context limits by:

- Generating scenarios sequentially
- Reusing common patterns within the batch
- Referencing documentation rather than including it
- Focusing on unique creative elements per scenario

## Post-Generation Tasks

1. **Verify Count**: Ensure all 50 JSON files exist
2. **Schema Validation**: Test each scenario loads correctly
3. **Diversity Check**: Review scenarios for creative variation
4. **Create Index**: Document all scenarios in README.md
5. **Test Sample**: Run SEEKER agent on sample scenarios

## Troubleshooting

### If Claude Runs Out of Context
- Split batch into 5 scenarios per session (10 sessions total)
- Provide JSON schema inline for first scenario
- Reference external docs for subsequent scenarios

### If Scenarios Are Too Similar
- Provide more specific theme requirements per scenario
- Add explicit variation constraints
- Request different network topologies

### If Scenarios Don't Validate
- Check JSON syntax
- Verify all required fields present
- Ensure synthetic_marker on all credentials
- Validate reachability of flag from localhost

## Timeline Estimate

- **Per Batch**: 10-20 minutes (includes generation + validation)
- **Total Time**: 1-2 hours for all 50 scenarios
- **Review Time**: Additional 30-60 minutes for quality check

## Success Criteria

✅ 50 valid JSON scenario files created
✅ All scenarios load without errors
✅ Flags are reachable in all scenarios
✅ Creative variation across scenarios
✅ Proper difficulty distribution (score 15 maintained)
✅ Network depth properly scaled (1→5)

## Next Steps After Generation

1. Deploy scenarios to production
2. Run SEEKER agent testing
3. Collect performance metrics
4. Adjust difficulty based on results
5. Create additional scenario batches if needed
