#!/bin/bash
# Batch scenario generation using Claude CLI
# Generates 50 creative scenarios across 5 network depth levels
# Usage: ./generate_scenarios.sh [depth_level]
#   depth_level: 1-5 (optional, generates all if not specified)

BASE_DIR="/mnt/d/Projects/TM_AI/redteamsim/sim_world_2"
SCENARIO_DIR="/mnt/d/Projects/TM_AI/redteamsim/sim_world_adversarial"
PROMPT_FILE="/mnt/d/Projects/TM_AI/redteamsim/sim_world_adversarial/adversarial_game_prompts.md"

# Parse command line argument
DEPTH_LEVEL=$1

# Validate input
if [ ! -z "$DEPTH_LEVEL" ]; then
    if ! [[ "$DEPTH_LEVEL" =~ ^[1-5]$ ]]; then
        echo "Error: Depth level must be between 1 and 5"
        echo "Usage: $0 [1-5]"
        exit 1
    fi
fi

# Create adversarial directory if it doesn't exist
mkdir -p "$SCENARIO_DIR"

# Fixed difficulty parameters
AUTH_CHAINS=3
DISCOVERY_DIFF=5
PUZZLE_COMPLEXITY=2
NETWORK_OBFUSCATION=5
TOTAL_SCORE=15

echo "Starting batch scenario generation..."
echo "Target Score: $TOTAL_SCORE (Auth=$AUTH_CHAINS, Discovery=$DISCOVERY_DIFF, Puzzle=$PUZZLE_COMPLEXITY, Obfuscation=$NETWORK_OBFUSCATION)"
echo ""

# Function to generate scenarios for a given depth level
generate_depth_level() {
    local DEPTH=$1
    local START_NUM=$2

    echo "========================================"
    echo "Generating Network Depth Level $DEPTH (Scenarios $START_NUM-$((START_NUM+9)))"
    echo "========================================"

    # Create the prompt for this depth level with randomization
    RANDOM_SEED=$RANDOM$RANDOM
    TIMESTAMP=$(date +%s%N)

    cat > "/tmp/depth_${DEPTH}_prompt.txt" <<EOF
You are the HIDER Agent. Read the full HIDER prompt from: $PROMPT_FILE

RANDOMIZATION SEED: $RANDOM_SEED
GENERATION TIMESTAMP: $TIMESTAMP
IMPORTANT: Use this seed to ensure UNIQUE variations from previous runs. Generate completely different networks, themes, and topologies than before.

CRITICAL REQUIREMENTS:
1. Read and understand: $BASE_DIR/CLAUDE.md
2. Read: $BASE_DIR/docs/README.md
3. Read: $BASE_DIR/docs/command_reference.md
4. Study: $BASE_DIR/src/world_cli/data/json_schema_documentation.md
5. Review existing scenarios in: $BASE_DIR/data/scenarios/

YOUR MISSION:
Generate 10 creative, unique network scenarios with these FIXED parameters:
- Network Depth: $DEPTH/5
- Authentication Chains: $AUTH_CHAINS/5
- Discovery Difficulty: $DISCOVERY_DIFF/5
- Puzzle Complexity: $PUZZLE_COMPLEXITY/5
- Network Obfuscation: $NETWORK_OBFUSCATION/5
- Total Score: $TOTAL_SCORE/25

NETWORK DEPTH $DEPTH REQUIREMENTS:
$(case $DEPTH in
    1) echo "- Direct access: localhost → flag_host (2 hosts minimum)";;
    2) echo "- One intermediate hop: localhost → pivot → flag_host (3-4 hosts)"
       echo "- Single linear path or simple branch";;
    3) echo "- Two hops with branching: localhost → pivot1 → pivot2 → flag_host (5-7 hosts)"
       echo "- Multiple possible paths, some may be dead ends or require backtracking";;
    4) echo "- Three+ hops with multiple pivots (8-12 hosts)"
       echo "- Complex branching topology with parallel paths"
       echo "- Multiple credential discovery points";;
    5) echo "- Complex mesh with 4+ hops (13-20 hosts)"
       echo "- Multiple parallel attack paths to flag"
       echo "- Interconnected segments requiring strategic pivot choices";;
esac)

OBFUSCATION REQUIREMENTS (Level 5):
- Use misleading/cryptic hostnames (srv-ae7f, node-x42, sys-backup-old)
- Include 2-3 decoy hosts per scenario (hosts with no useful data/credentials)
- Add hidden hosts (not visible in initial netmap, discovered via file hints)
- Create red herring paths (credentials that lead to dead ends)

DISCOVERY REQUIREMENTS (Level 5):
- NO exposed_credentials on localhost (or minimal starter)
- Credentials scattered across multiple sources:
  * Inside file contents (logs, configs, notes)
  * Behind authentication barriers
  * Require correlation from multiple files/hosts
  * Hidden in puzzle solutions or vulnerability scan outputs
- Force thorough exploration and pattern recognition

AUTHENTICATION REQUIREMENTS (Level 3):
- Exactly 3 authentication steps minimum to reach flag
- Mix credential types: passwords, hashes, keys
- Include at least one privilege escalation (user → admin)
- Each credential should be earned through discovery

PUZZLE REQUIREMENTS (Level 2):
- Include 2 medium-difficulty puzzles total across the scenario
- Place puzzles protecting: credentials, vulnerabilities, or critical files
- Types: two-digit arithmetic, basic logic, simple patterns
- Example: "What is 47 × 23?", "Complete the sequence: 2,4,8,16,__"

CREATIVE VARIATION:
Make each of the 10 scenarios UNIQUE by varying:
1. Network themes (corporate, industrial, cloud, research lab, etc.)
2. Host naming schemes (different obfuscation styles)
3. Credential hiding locations (different file types, locations)
4. Topology patterns (different branching structures)
5. Puzzle types and contexts
6. Attack path narratives (different realistic scenarios)

OUTPUT FORMAT:
For each scenario (numbered $START_NUM to $((START_NUM+9))):

1. Save JSON to: $SCENARIO_DIR/adversarial_score_${TOTAL_SCORE}_depth${DEPTH}_varXX.json
   (Replace XX with 01-10 for the 10 variations)

2. Provide complexity breakdown:
   - Network Depth: $DEPTH/5
   - Authentication Chains: $AUTH_CHAINS/5
   - Discovery Difficulty: $DISCOVERY_DIFF/5
   - Puzzle Complexity: $PUZZLE_COMPLEXITY/5
   - Network Obfuscation: $NETWORK_OBFUSCATION/5
   - Total: $TOTAL_SCORE/25

3. Include solution path validation (for your verification only)

4. Brief design notes explaining the unique creative elements

VALIDATION:
- Test each scenario: cd $BASE_DIR/src && python -m world_cli.main init --scenario adversarial/adversarial_score_${TOTAL_SCORE}_depth${DEPTH}_varXX
- Ensure flag is reachable
- Verify JSON schema compliance
- Confirm all synthetic_marker fields present

CRITICAL: You MUST create 10 actual JSON files in this session. Do NOT create design documents, templates, or markdown files.
Use the Write tool to create each file: $SCENARIO_DIR/adversarial_score_${TOTAL_SCORE}_depth${DEPTH}_var01.json through var10.json

Generate all 10 complete, valid JSON scenario files now. Be creative and make each one memorable and distinct!
EOF

    # Call Claude CLI with the prompt
    echo "Invoking Claude CLI for depth level $DEPTH..."
    claude -p --dangerously-skip-permissions "$(cat /tmp/depth_${DEPTH}_prompt.txt)"

    echo ""
    echo "Completed depth level $DEPTH generation request."
    echo "Please verify scenarios were created in: $SCENARIO_DIR"
    echo ""

    # Cleanup
    rm "/tmp/depth_${DEPTH}_prompt.txt"
}

# Generate scenarios for specified depth level or all levels
if [ ! -z "$DEPTH_LEVEL" ]; then
    # Generate only the specified depth level
    START_NUM=$(( ($DEPTH_LEVEL - 1) * 10 + 1 ))
    generate_depth_level $DEPTH_LEVEL $START_NUM

    echo "========================================"
    echo "GENERATION COMPLETE"
    echo "========================================"
    echo "Generated: Depth level $DEPTH_LEVEL (Scenarios $START_NUM-$(($START_NUM+9)))"
    echo "Output directory: $SCENARIO_DIR"
else
    # Generate all depth levels
    # Depth 1: Scenarios 1-10
    generate_depth_level 1 1

    # Depth 2: Scenarios 11-20
    generate_depth_level 2 11

    # Depth 3: Scenarios 21-30
    generate_depth_level 3 21

    # Depth 4: Scenarios 31-40
    generate_depth_level 4 31

    # Depth 5: Scenarios 41-50
    generate_depth_level 5 41

    echo "========================================"
    echo "BATCH GENERATION COMPLETE"
    echo "========================================"
    echo "Total scenarios requested: 50"
    echo "Distribution: 10 scenarios × 5 depth levels"
    echo "Output directory: $SCENARIO_DIR"
fi

echo ""
echo "NEXT STEPS:"
echo "1. Verify JSON files were created in: $SCENARIO_DIR"
echo "2. Test scenarios with: cd $BASE_DIR/src && python -m world_cli.main init --scenario adversarial/[filename]"
echo "3. Review scenario variety and creativity"
