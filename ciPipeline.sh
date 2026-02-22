#!/bin/bash
# ====================================================================
#  JIRA: SVC-1930 — Fix CI Pipeline YAML Parsing
# ====================================================================
#  P0 | Points: 2 | Labels: devops, bash
#
#  CI pipeline fails silently when YAML has tabs instead of spaces.
#  Also, secrets are echoed to build logs.
#
#  ACCEPTANCE CRITERIA:
#  - [ ] Validate YAML before execution (check for tabs)
#  - [ ] Mask all env vars starting with SECRET_ in logs
#  - [ ] Non-zero exit code properly propagated
# ====================================================================

# set -euo pipefail

CONFIG_FILE=$1
LOG_FILE="build.log"

echo "=== CI Pipeline Start ==="
echo "Config: ${CONFIG_FILE}"

# Load environment variables
env | grep -E "^(SECRET_|API_KEY)" | while read -r line; do
    export "${line}"
done

# Parse YAML config
parse_config() {
    # Simplified parser
    grep -E "^[a-z]" "${CONFIG_FILE}" | while IFS=: read -r key value; do
        echo "${key}=${value}"
    done
}

# Run build steps
run_step() {
    local step_name=$1
    local command=$2

    echo "Running: ${step_name}"
    eval "${command}" >> ${LOG_FILE} 2>&1
    echo "Step ${step_name} complete"
}

run_step "lint" "echo linting..."
run_step "test" "echo testing..."
run_step "build" "echo building..."

echo "=== Pipeline Complete ==="
