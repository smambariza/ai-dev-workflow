#!/bin/bash
# AI-Driven Development Loop
# Autonomous agent loop that implements stories from prd.json
# Usage: ./ai-dev-loop.sh [max_iterations]

set -e

MAX_ITERATIONS=${1:-10}
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PRD_FILE="$SCRIPT_DIR/prd.json"
PROGRESS_FILE="$SCRIPT_DIR/progress.txt"
PROMPT_FILE="$SCRIPT_DIR/agent-prompt.md"
ARCHIVE_DIR="$SCRIPT_DIR/archive"
LAST_BRANCH_FILE="$SCRIPT_DIR/.last-branch"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Check prerequisites
if [ ! -f "$PRD_FILE" ]; then
  echo -e "${RED}Error: prd.json not found in $SCRIPT_DIR${NC}"
  echo "Please create prd.json with your user stories"
  exit 1
fi

if [ ! -f "$PROMPT_FILE" ]; then
  echo -e "${RED}Error: agent-prompt.md not found in $SCRIPT_DIR${NC}"
  echo "Please create agent-prompt.md with instructions for the AI agent"
  exit 1
fi

# Check if jq is installed
if ! command -v jq &> /dev/null; then
  echo -e "${RED}Error: jq is not installed${NC}"
  echo "Install with: brew install jq (macOS) or apt-get install jq (Linux)"
  exit 1
fi

# Archive previous run if branch changed
if [ -f "$PRD_FILE" ] && [ -f "$LAST_BRANCH_FILE" ]; then
  CURRENT_BRANCH=$(jq -r '.branchName // empty' "$PRD_FILE" 2>/dev/null || echo "")
  LAST_BRANCH=$(cat "$LAST_BRANCH_FILE" 2>/dev/null || echo "")
  
  if [ -n "$CURRENT_BRANCH" ] && [ -n "$LAST_BRANCH" ] && [ "$CURRENT_BRANCH" != "$LAST_BRANCH" ]; then
    # Archive the previous run
    DATE=$(date +%Y-%m-%d-%H%M%S)
    FOLDER_NAME=$(echo "$LAST_BRANCH" | sed 's|/|-|g')
    ARCHIVE_FOLDER="$ARCHIVE_DIR/$DATE-$FOLDER_NAME"
    
    echo -e "${YELLOW}Archiving previous run: $LAST_BRANCH${NC}"
    mkdir -p "$ARCHIVE_FOLDER"
    [ -f "$PRD_FILE" ] && cp "$PRD_FILE" "$ARCHIVE_FOLDER/"
    [ -f "$PROGRESS_FILE" ] && cp "$PROGRESS_FILE" "$ARCHIVE_FOLDER/"
    echo -e "${GREEN}   Archived to: $ARCHIVE_FOLDER${NC}"
    
    # Reset progress file for new run
    echo "# AI Agent Progress Log" > "$PROGRESS_FILE"
    echo "Started: $(date)" >> "$PROGRESS_FILE"
    echo "Branch: $CURRENT_BRANCH" >> "$PROGRESS_FILE"
    echo "---" >> "$PROGRESS_FILE"
  fi
fi

# Track current branch
if [ -f "$PRD_FILE" ]; then
  CURRENT_BRANCH=$(jq -r '.branchName // empty' "$PRD_FILE" 2>/dev/null || echo "")
  if [ -n "$CURRENT_BRANCH" ]; then
    echo "$CURRENT_BRANCH" > "$LAST_BRANCH_FILE"
  fi
fi

# Initialize progress file if it doesn't exist
if [ ! -f "$PROGRESS_FILE" ]; then
  echo "# AI Agent Progress Log" > "$PROGRESS_FILE"
  echo "Started: $(date)" >> "$PROGRESS_FILE"
  CURRENT_BRANCH=$(jq -r '.branchName // empty' "$PRD_FILE" 2>/dev/null || echo "")
  if [ -n "$CURRENT_BRANCH" ]; then
    echo "Branch: $CURRENT_BRANCH" >> "$PROGRESS_FILE"
  fi
  echo "---" >> "$PROGRESS_FILE"
fi

echo -e "${BLUE}╔════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║       AI-Driven Development Loop Starting             ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════════╝${NC}"
echo -e "${GREEN}Max iterations: $MAX_ITERATIONS${NC}"
echo ""

# Display PRD summary
PROJECT_NAME=$(jq -r '.project // "Unknown"' "$PRD_FILE")
BRANCH_NAME=$(jq -r '.branchName // "main"' "$PRD_FILE")
TOTAL_STORIES=$(jq '.userStories | length' "$PRD_FILE")
COMPLETED_STORIES=$(jq '[.userStories[] | select(.passes == true)] | length' "$PRD_FILE")

echo -e "${BLUE}Project:${NC} $PROJECT_NAME"
echo -e "${BLUE}Branch:${NC} $BRANCH_NAME"
echo -e "${BLUE}Stories:${NC} $COMPLETED_STORIES/$TOTAL_STORIES completed"
echo ""

for i in $(seq 1 $MAX_ITERATIONS); do
  echo ""
  echo -e "${BLUE}═══════════════════════════════════════════════════════${NC}"
  echo -e "${BLUE}  Iteration $i of $MAX_ITERATIONS${NC}"
  echo -e "${BLUE}═══════════════════════════════════════════════════════${NC}"
  
  # Check if all stories are complete before running
  INCOMPLETE_COUNT=$(jq '[.userStories[] | select(.passes == false)] | length' "$PRD_FILE")
  if [ "$INCOMPLETE_COUNT" -eq 0 ]; then
    echo -e "${GREEN}All stories are complete!${NC}"
    echo -e "${GREEN}Completed at iteration $i of $MAX_ITERATIONS${NC}"
    exit 0
  fi
  
  # Show next story to be worked on
  NEXT_STORY=$(jq -r '[.userStories[] | select(.passes == false)] | sort_by(.priority) | .[0] | "\(.id): \(.title)"' "$PRD_FILE")
  echo -e "${YELLOW}Next story: $NEXT_STORY${NC}"
  echo ""
  
  # Run AI agent with the prompt
  # NOTE: Replace this with your actual AI agent command
  # Examples:
  #   - cat "$PROMPT_FILE" | amp --dangerously-allow-all
  #   - cat "$PROMPT_FILE" | manus-cli
  #   - python ai_agent.py --prompt "$PROMPT_FILE"
  
  # For demonstration, we'll use a placeholder that reads the prompt
  echo -e "${YELLOW}[PLACEHOLDER] In a real implementation, pipe agent-prompt.md to your AI agent${NC}"
  echo -e "${YELLOW}Example: cat \"$PROMPT_FILE\" | your-ai-agent-cli${NC}"
  
  # Simulate AI agent output (in real usage, capture actual agent output)
  OUTPUT=$(cat "$PROMPT_FILE")
  
  # In real usage, you would check for completion signal from your AI agent
  # Example:
  # if echo "$OUTPUT" | grep -q "<promise>COMPLETE</promise>"; then
  #   echo -e "${GREEN}AI agent completed all tasks!${NC}"
  #   echo -e "${GREEN}Completed at iteration $i of $MAX_ITERATIONS${NC}"
  #   exit 0
  # fi
  
  echo -e "${GREEN}Iteration $i complete. Continuing...${NC}"
  sleep 2
done

echo ""
echo -e "${YELLOW}═══════════════════════════════════════════════════════${NC}"
echo -e "${YELLOW}Reached max iterations ($MAX_ITERATIONS)${NC}"
echo -e "${YELLOW}═══════════════════════════════════════════════════════${NC}"

# Final status
INCOMPLETE_COUNT=$(jq '[.userStories[] | select(.passes == false)] | length' "$PRD_FILE")
COMPLETED_COUNT=$(jq '[.userStories[] | select(.passes == true)] | length' "$PRD_FILE")

echo -e "${BLUE}Final Status:${NC}"
echo -e "  ${GREEN}Completed: $COMPLETED_COUNT${NC}"
echo -e "  ${YELLOW}Remaining: $INCOMPLETE_COUNT${NC}"
echo ""
echo -e "Check ${BLUE}$PROGRESS_FILE${NC} for detailed progress"
echo -e "Check ${BLUE}$PRD_FILE${NC} for story status"

if [ "$INCOMPLETE_COUNT" -gt 0 ]; then
  exit 1
else
  exit 0
fi
