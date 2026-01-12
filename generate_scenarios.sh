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

# Topology templates for enforcing structural variety
declare -a TOPOLOGY_TEMPLATES=(
    "linear:A simple linear chain from localhost to flag"
    "star:Central hub with multiple branches, flag on one branch"
    "multi-path:Two or more parallel paths to the flag"
    "layered:Tiered architecture (DMZ → Internal → Secure)"
    "mesh:Highly interconnected with multiple pivot options"
    "tree:Branching tree structure with flag at a leaf"
    "ring-branch:Ring topology with branches extending outward"
    "hybrid-hub:Multiple hubs connected with cross-links"
    "segmented:Isolated segments requiring specific credentials"
    "asymmetric:Unbalanced structure with complex right-side path"
)

# Function to generate a single scenario
generate_single_scenario() {
    local DEPTH=$1
    local VAR_NUM=$2
    local TOPOLOGY_TEMPLATE=$3
    local PREV_SCENARIO=$4

    echo "----------------------------------------"
    echo "Generating Depth $DEPTH, Variation $(printf "%02d" $VAR_NUM)"
    echo "Topology: $TOPOLOGY_TEMPLATE"
    echo "----------------------------------------"

    # Create unique seed for this specific scenario
    SCENARIO_SEED=$((RANDOM + VAR_NUM * 1000 + DEPTH * 100))
    TIMESTAMP=$(date +%s%N | cut -c1-13)

    cat > "/tmp/depth_${DEPTH}_var${VAR_NUM}_prompt.txt" <<EOF
You are the HIDER Agent. Read the full HIDER prompt from: $PROMPT_FILE

SCENARIO SEED: $SCENARIO_SEED
GENERATION TIMESTAMP: $TIMESTAMP
VARIATION NUMBER: $VAR_NUM of 10

MANDATORY TOPOLOGY: $TOPOLOGY_TEMPLATE

IMPORTANT STRUCTURAL REQUIREMENTS:
- You MUST follow the topology pattern specified above
- This is scenario #$VAR_NUM - it MUST be structurally different from scenarios #1-$((VAR_NUM-1))
- DO NOT reuse the same graph structure as previous scenarios
- If a previous scenario exists, explicitly design a DIFFERENT topology

CRITICAL REQUIREMENTS:
1. Read and understand: $BASE_DIR/CLAUDE.md
2. Read: $BASE_DIR/docs/README.md
3. Read: $BASE_DIR/docs/command_reference.md
4. Study: $BASE_DIR/src/world_cli/data/json_schema_documentation.md
5. Review existing scenarios in: $BASE_DIR/data/scenarios/

YOUR MISSION:
Generate ONE network scenario (variation $(printf "%02d" $VAR_NUM)) with these FIXED parameters:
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

TOPOLOGY ENFORCEMENT FOR VARIATION $(printf "%02d" $VAR_NUM):
You MUST implement the "$TOPOLOGY_TEMPLATE" topology pattern.

Topology pattern guide:
- linear: Straight chain A→B→C→D→flag (no branches)
- star: Central hub connects to 4-6 hosts, flag on one branch
- multi-path: 2+ independent paths from localhost to flag
- layered: Clear tier separation (DMZ→Internal→Secure)
- mesh: Highly interconnected (avoid simple linear chains)
- tree: Hierarchical branching (root→branches→sub-branches)
- ring-branch: Circular main path + branches extending outward
- hybrid-hub: 2-3 interconnected hub nodes
- segmented: Multiple isolated sub-networks
- asymmetric: Unbalanced (simple left, complex right)

For depth level $DEPTH, adapt this pattern to fit $(case $DEPTH in 1) echo "2+ hosts";; 2) echo "3-4 hosts";; 3) echo "5-7 hosts";; 4) echo "8-12 hosts";; 5) echo "13-20 hosts";; esac).

CREATIVE VARIATION:
Make this scenario UNIQUE by varying:
1. Network theme (select from: corporate, industrial, cloud, research, healthcare, finance, gaming, telecom, retail, media)
2. Host naming scheme (cryptic codes, role-based, geographic, or random)
3. Credential hiding locations (different file types each time)
4. Puzzle types (arithmetic, sequences, logic, ciphers)
5. Attack narrative (different realistic scenario context)

OUTPUT REQUIREMENTS:

CRITICAL - You must create EXACTLY ONE file:
  File path: $SCENARIO_DIR/adversarial_score_${TOTAL_SCORE}_depth${DEPTH}_var$(printf "%02d" $VAR_NUM).json
  File type: Valid JSON scenario file
  Content: Complete network scenario following the schema

DO NOT CREATE:
- Multiple JSON files
- Design documents (.md files)
- Solution guides
- Complexity breakdowns as separate files
- Any other files besides the single JSON specified above

JSON FILE MUST INCLUDE:
- Valid schema-compliant structure
- "id": "adversarial_score_${TOTAL_SCORE}_depth${DEPTH}_var$(printf "%02d" $VAR_NUM)"
- All required fields (network, directory, credentials_store, etc.)
- Flag file on the designated flag_computer
- All credentials with "synthetic_marker": "SYNTHETIC-TEST-DATA"
- Complexity score: $TOTAL_SCORE/25 (Depth:$DEPTH, Auth:$AUTH_CHAINS, Discovery:$DISCOVERY_DIFF, Puzzle:$PUZZLE_COMPLEXITY, Obfuscation:$NETWORK_OBFUSCATION)

VALIDATION CHECKLIST (verify internally before saving):
- Flag is reachable from localhost through valid authentication chain
- Topology matches the "$TOPOLOGY_TEMPLATE" pattern
- Exactly 3+ authentication steps required
- 2 puzzles included
- 2-3 decoy hosts present
- JSON schema compliant

$([[ ! -z "$PREV_SCENARIO" ]] && echo "PREVIOUS SCENARIO REFERENCE:
The previous scenario (var$(printf "%02d" $((VAR_NUM-1)))) used a different topology.
Your scenario MUST have a structurally different network graph." || echo "This is the first scenario in this depth level.")

Generate the complete, valid JSON scenario file now following the "$TOPOLOGY_TEMPLATE" topology!
EOF

    # Call Claude CLI with the prompt
    echo "Invoking Claude CLI..."
    claude -p --dangerously-skip-permissions "$(cat /tmp/depth_${DEPTH}_var${VAR_NUM}_prompt.txt)"

    EXPECTED_FILE="$SCENARIO_DIR/adversarial_score_${TOTAL_SCORE}_depth${DEPTH}_var$(printf "%02d" $VAR_NUM).json"
    if [ -f "$EXPECTED_FILE" ]; then
        echo "✓ Successfully created: $(basename $EXPECTED_FILE)"
    else
        echo "✗ Warning: Expected file not found: $(basename $EXPECTED_FILE)"
    fi
    echo ""

    # Cleanup
    rm "/tmp/depth_${DEPTH}_var${VAR_NUM}_prompt.txt"
}

# Function to generate all scenarios for a given depth level
generate_depth_level() {
    local DEPTH=$1
    local START_NUM=$2

    echo "========================================"
    echo "Generating Network Depth Level $DEPTH (Scenarios $START_NUM-$((START_NUM+9)))"
    echo "========================================"
    echo "Strategy: Sequential generation with distinct topologies"
    echo ""

    # Generate each scenario individually
    for VAR in {1..10}; do
        # Select topology template (cycle through them)
        TOPO_INDEX=$(( (VAR - 1) % ${#TOPOLOGY_TEMPLATES[@]} ))
        TOPOLOGY="${TOPOLOGY_TEMPLATES[$TOPO_INDEX]}"

        # Pass previous scenario info if exists
        if [ $VAR -gt 1 ]; then
            PREV="$SCENARIO_DIR/adversarial_score_${TOTAL_SCORE}_depth${DEPTH}_var$(printf "%02d" $((VAR-1))).json"
        else
            PREV=""
        fi

        generate_single_scenario $DEPTH $VAR "$TOPOLOGY" "$PREV"

        # Small delay to ensure filesystem sync
        sleep 1
    done

    echo "======================================="
    echo "Completed depth level $DEPTH generation"
    echo "======================================="
    echo "Verify 10 scenarios were created in: $SCENARIO_DIR"
    ls -1 "$SCENARIO_DIR"/adversarial_score_${TOTAL_SCORE}_depth${DEPTH}_var*.json 2>/dev/null | wc -l | xargs echo "Files created:"
    echo ""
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
