# Implementation Guide: AI-Driven Development Workflow

This guide explains how to integrate the AI-driven development workflow into your projects and customize it for different AI agents.

## Core Concepts

The workflow is based on three key principles from the Ralph pattern:

### 1. Fresh Context Per Iteration
Each iteration runs with a clean context. The AI agent has no memory of previous iterations except what's documented in:
- **Git history**: All code changes and commit messages
- **progress.txt**: Learnings, patterns, and context
- **prd.json**: Task status (which stories are complete)

This approach forces explicit documentation and prevents context drift.

### 2. Small, Atomic Stories
Each user story should be completable in a single iteration. This prevents:
- Context overflow (running out of token limits)
- Incomplete implementations
- Compounding errors across iterations

### 3. Quality Gates
Every commit must pass quality checks (typecheck, tests, lint). This ensures:
- Broken code doesn't compound
- CI stays green
- Each iteration builds on solid foundation

## Integration with Different AI Agents

The workflow is designed to be **agent-agnostic**. Here's how to integrate with popular AI agents:

### Amp CLI

[Amp](https://ampcode.com) is a CLI tool that spawns AI coding agents.

**Setup:**
```bash
# Install Amp
npm install -g @amp/cli

# Authenticate
amp login
```

**Configure in ai-dev-loop.sh:**
```bash
# Around line 125, replace the placeholder:
OUTPUT=$(cat "$PROMPT_FILE" | amp --dangerously-allow-all 2>&1 | tee /dev/stderr)

# Check for completion signal
if echo "$OUTPUT" | grep -q "<promise>COMPLETE</promise>"; then
  echo -e "${GREEN}AI agent completed all tasks!${NC}"
  exit 0
fi
```

**Enable auto-handoff** in `~/.config/amp/settings.json`:
```json
{
  "amp.experimental.autoHandoff": { "context": 90 }
}
```

This allows Amp to handle large stories that exceed a single context window.

### Aider

[Aider](https://aider.chat) is an AI pair programming tool.

**Setup:**
```bash
# Install Aider
pip install aider-chat

# Set API key
export OPENAI_API_KEY=your_key_here
```

**Configure in ai-dev-loop.sh:**
```bash
# Around line 125:
OUTPUT=$(cat "$PROMPT_FILE" | aider --yes --auto-commits 2>&1 | tee /dev/stderr)

# Check for completion signal
if echo "$OUTPUT" | grep -q "COMPLETE"; then
  echo -e "${GREEN}AI agent completed all tasks!${NC}"
  exit 0
fi
```

**Aider-specific tips:**
- Use `--yes` flag to auto-accept changes
- Use `--auto-commits` to enable automatic commits
- Aider automatically runs tests if configured

### Cursor / Claude / ChatGPT with API

For API-based agents, create a Python wrapper:

**Create `ai_agent.py`:**
```python
#!/usr/bin/env python3
import sys
import os
from openai import OpenAI

def main():
    # Read prompt from file
    prompt_file = sys.argv[1] if len(sys.argv) > 1 else "agent-prompt.md"
    with open(prompt_file, 'r') as f:
        prompt = f.read()
    
    # Initialize client
    client = OpenAI(api_key=os.environ.get("OPENAI_API_KEY"))
    
    # Call API
    response = client.chat.completions.create(
        model="gpt-4",
        messages=[
            {"role": "system", "content": "You are an autonomous coding agent."},
            {"role": "user", "content": prompt}
        ]
    )
    
    # Output response
    output = response.choices[0].message.content
    print(output)
    
    # Check for completion
    if "<promise>COMPLETE</promise>" in output:
        sys.exit(0)

if __name__ == "__main__":
    main()
```

**Configure in ai-dev-loop.sh:**
```bash
# Around line 125:
OUTPUT=$(python3 ai_agent.py "$PROMPT_FILE" 2>&1 | tee /dev/stderr)

# Check for completion signal
if echo "$OUTPUT" | grep -q "<promise>COMPLETE</promise>"; then
  echo -e "${GREEN}AI agent completed all tasks!${NC}"
  exit 0
fi
```

### Custom Agent

For a custom agent, implement this interface:

**Input:**
- Read prompt from stdin or file
- Access to filesystem (read/write files)
- Access to shell (run commands, git)

**Output:**
- Print progress to stdout
- Print `<promise>COMPLETE</promise>` when all stories are done

**Responsibilities:**
1. Read `prd.json` and `progress.txt`
2. Pick next story where `passes: false`
3. Implement the story
4. Run quality checks
5. Commit if checks pass
6. Update `prd.json` (set `passes: true`)
7. Append to `progress.txt`
8. Output completion signal if done

## Customization Guide

### Adapting agent-prompt.md

The prompt file is the instruction manual for your AI agent. Customize these sections:

**Quality Check Commands:**
```markdown
### Quality Check Commands
```bash
# TypeScript project
npm run typecheck
npm test
npm run lint

# Python project
mypy .
pytest
flake8

# Go project
go test ./...
go vet ./...
golint ./...
```
```

**Development Server:**
```markdown
### Development Server
```bash
# Next.js
npm run dev  # http://localhost:3000

# Django
python manage.py runserver  # http://localhost:8000

# Flask
flask run  # http://localhost:5000
```
```

**Codebase Conventions:**
```markdown
### Codebase Conventions
- Use TypeScript strict mode
- Components in `src/components/`
- API routes in `src/app/api/`
- Database schema in `src/db/schema.ts`
- All queries use Drizzle ORM
- Use Tailwind for styling
```

**Project-Specific Gotchas:**
```markdown
### Common Gotchas
- Run migrations after schema changes: `npm run db:migrate`
- Server actions need 'use server' directive
- Client components need 'use client' directive
- Don't import server-only code in client components
```

### Customizing prd.json Structure

The basic structure is flexible. You can add custom fields:

```json
{
  "project": "YourProject",
  "branchName": "feature/your-feature",
  "description": "Feature description",
  "metadata": {
    "created": "2026-01-09",
    "owner": "team-name",
    "deadline": "2026-01-31"
  },
  "userStories": [
    {
      "id": "US-001",
      "title": "Story title",
      "description": "Story description",
      "acceptanceCriteria": ["Criterion 1", "Criterion 2"],
      "priority": 1,
      "passes": false,
      "notes": "",
      "estimatedHours": 2,
      "assignedTo": "ai-agent",
      "tags": ["backend", "database"]
    }
  ]
}
```

The agent will ignore extra fields, but they can be useful for tracking.

### Adding Custom Hooks

You can extend the bash script with hooks for custom behavior:

**Before iteration hook:**
```bash
# Add after line 100 in ai-dev-loop.sh
if [ -f "$SCRIPT_DIR/hooks/before-iteration.sh" ]; then
  source "$SCRIPT_DIR/hooks/before-iteration.sh"
fi
```

**After iteration hook:**
```bash
# Add after line 150 in ai-dev-loop.sh
if [ -f "$SCRIPT_DIR/hooks/after-iteration.sh" ]; then
  source "$SCRIPT_DIR/hooks/after-iteration.sh"
fi
```

**Example hooks:**

`hooks/before-iteration.sh`:
```bash
#!/bin/bash
# Pull latest changes before each iteration
git pull origin $(git branch --show-current)

# Notify team
curl -X POST https://slack.com/api/chat.postMessage \
  -H "Authorization: Bearer $SLACK_TOKEN" \
  -d "text=Starting iteration $i"
```

`hooks/after-iteration.sh`:
```bash
#!/bin/bash
# Push changes after each iteration
git push origin $(git branch --show-current)

# Update project management tool
curl -X POST https://api.linear.app/graphql \
  -H "Authorization: $LINEAR_API_KEY" \
  -d '{"query": "mutation { updateIssue(...) }"}'
```

## Advanced Patterns

### Multi-Agent Collaboration

Run multiple agents on different parts of the codebase:

```bash
# Terminal 1: Frontend agent
cd scripts/ai-dev-frontend
./ai-dev-loop.sh

# Terminal 2: Backend agent
cd scripts/ai-dev-backend
./ai-dev-loop.sh
```

Each agent has its own `prd.json` and `progress.txt`.

**Coordination:**
- Use git branches to isolate work
- Merge branches when both complete
- Use shared AGENTS.md files for cross-cutting concerns

### Continuous Integration

Integrate with CI/CD pipelines:

**GitHub Actions example:**
```yaml
name: AI Development Loop

on:
  schedule:
    - cron: '0 */4 * * *'  # Every 4 hours
  workflow_dispatch:  # Manual trigger

jobs:
  ai-dev:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Setup Node.js
        uses: actions/setup-node@v3
        with:
          node-version: '18'
      
      - name: Install dependencies
        run: npm install
      
      - name: Run AI Dev Loop
        run: |
          cd scripts/ai-dev
          ./ai-dev-loop.sh 5
        env:
          OPENAI_API_KEY: ${{ secrets.OPENAI_API_KEY }}
      
      - name: Create Pull Request
        if: success()
        uses: peter-evans/create-pull-request@v5
        with:
          title: "AI Agent: Completed stories"
          body: "See progress.txt for details"
          branch: ai-dev-${{ github.run_number }}
```

### Human-in-the-Loop

Add approval gates for critical changes:

**Modify ai-dev-loop.sh:**
```bash
# After agent completes a story
STORY_ID=$(jq -r '[.userStories[] | select(.passes == false)] | sort_by(.priority) | .[0].id' "$PRD_FILE")

# Check if story requires approval
REQUIRES_APPROVAL=$(jq -r ".userStories[] | select(.id == \"$STORY_ID\") | .requiresApproval // false" "$PRD_FILE")

if [ "$REQUIRES_APPROVAL" = "true" ]; then
  echo "Story $STORY_ID requires human approval"
  echo "Review changes and press Enter to continue, or Ctrl+C to abort"
  read
fi
```

**Add to prd.json:**
```json
{
  "id": "US-005",
  "title": "Deploy to production",
  "requiresApproval": true,
  ...
}
```

### Parallel Story Execution

For independent stories, run multiple agents in parallel:

```bash
#!/bin/bash
# parallel-dev.sh

# Start multiple agents
./ai-dev-loop.sh 1 > agent1.log 2>&1 &
PID1=$!

./ai-dev-loop.sh 1 > agent2.log 2>&1 &
PID2=$!

./ai-dev-loop.sh 1 > agent3.log 2>&1 &
PID3=$!

# Wait for all to complete
wait $PID1 $PID2 $PID3

echo "All agents completed"
```

**Note:** Requires careful story selection to avoid conflicts.

## Monitoring and Observability

### Progress Dashboard

Create a simple dashboard to monitor progress:

**dashboard.sh:**
```bash
#!/bin/bash
# Display current status

echo "=== AI Development Dashboard ==="
echo ""

# Project info
PROJECT=$(jq -r '.project' prd.json)
BRANCH=$(jq -r '.branchName' prd.json)
echo "Project: $PROJECT"
echo "Branch: $BRANCH"
echo ""

# Story status
TOTAL=$(jq '.userStories | length' prd.json)
COMPLETE=$(jq '[.userStories[] | select(.passes == true)] | length' prd.json)
REMAINING=$((TOTAL - COMPLETE))
PERCENT=$((COMPLETE * 100 / TOTAL))

echo "Progress: $COMPLETE/$TOTAL ($PERCENT%)"
echo ""

# List incomplete stories
echo "Remaining Stories:"
jq -r '.userStories[] | select(.passes == false) | "  [\(.priority)] \(.id): \(.title)"' prd.json
echo ""

# Recent commits
echo "Recent Commits:"
git log --oneline -5
```

### Logging and Metrics

Add structured logging:

**Modify ai-dev-loop.sh:**
```bash
# Add at the start
LOG_FILE="$SCRIPT_DIR/loop.log"

log() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# Use throughout
log "Starting iteration $i"
log "Completed story: $STORY_ID"
log "All stories complete!"
```

**Collect metrics:**
```bash
# metrics.sh
#!/bin/bash

echo "=== Metrics ==="
echo "Total iterations: $(grep 'Starting iteration' loop.log | wc -l)"
echo "Stories completed: $(jq '[.userStories[] | select(.passes == true)] | length' prd.json)"
echo "Average time per story: ..."
echo "Success rate: ..."
```

## Troubleshooting Common Issues

### Agent Not Making Progress

**Symptoms:**
- Same story attempted multiple times
- No commits being made
- Quality checks failing repeatedly

**Solutions:**
1. Check if acceptance criteria are achievable
2. Verify quality check commands work manually
3. Review `progress.txt` for error patterns
4. Simplify the story or split it into smaller pieces
5. Add more context to `agent-prompt.md`

### Context Overflow

**Symptoms:**
- Agent produces incomplete code
- Quality checks fail with syntax errors
- Agent seems to "forget" earlier parts of the story

**Solutions:**
1. Split the story into smaller pieces
2. Enable auto-handoff (if using Amp)
3. Add more specific acceptance criteria
4. Document patterns in AGENTS.md to reduce context needed

### Quality Checks Always Failing

**Symptoms:**
- Agent can't pass typecheck/tests
- Same errors repeated across iterations

**Solutions:**
1. Verify quality check commands are correct
2. Check if existing code already has issues
3. Add specific patterns to `progress.txt` Codebase Patterns section
4. Simplify acceptance criteria
5. Fix foundational issues manually first

### Git Conflicts

**Symptoms:**
- Agent can't commit due to conflicts
- Branch is out of sync with main

**Solutions:**
1. Add git pull to before-iteration hook
2. Rebase feature branch on main regularly
3. Use separate branches for parallel agents
4. Add conflict resolution to agent prompt

## Best Practices Summary

### Story Writing
- Keep stories small (1-2 hours of work)
- Include specific, testable acceptance criteria
- Always include quality checks in criteria
- Add browser verification for UI changes
- Use priority field to control order

### Agent Configuration
- Customize `agent-prompt.md` for your project
- Add project-specific conventions and gotchas
- Include exact quality check commands
- Document common patterns

### Monitoring
- Review `progress.txt` after each run
- Check git history regularly
- Monitor quality check pass rates
- Track time per story

### Maintenance
- Update AGENTS.md files as patterns emerge
- Refine acceptance criteria based on results
- Archive completed runs
- Keep `progress.txt` Codebase Patterns section up-to-date

## Next Steps

1. **Start small**: Begin with a simple feature (3-5 stories)
2. **Iterate**: Refine your prompt and PRD based on results
3. **Scale up**: Gradually increase story complexity
4. **Automate**: Add CI/CD integration when confident
5. **Share**: Document your learnings for the team

---

**Questions or issues?** See the main [README.md](README.md) or check the [Ralph repository](https://github.com/snarktank/ralph) for more examples.
