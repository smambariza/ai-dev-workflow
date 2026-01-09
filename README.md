# AI-Driven Development Workflow

An autonomous AI agent loop system for implementing software projects incrementally, based on the [Ralph pattern](https://ghuntley.com/ralph/) by Geoffrey Huntley.

## Overview

This system enables **autonomous, iterative development** where an AI agent:
1. Picks the next story from `prd.json`
2. Implements it following best practices
3. Runs typecheck and tests
4. Commits if all checks pass
5. Marks the story as done
6. Logs learnings for future iterations
7. Repeats until all stories are complete

**Memory persists only through:**
- **Git commits** - Code changes and history
- **progress.txt** - Learnings and patterns discovered
- **prd.json** - Task status tracking

Each iteration runs in a **fresh context**, ensuring the agent relies on documented knowledge rather than ephemeral memory.

## Philosophy

### Why This Approach Works

**Fresh Context Per Iteration**: Each iteration is a new AI instance with clean context. This forces the system to rely on explicit documentation (git history, progress.txt, prd.json) rather than implicit memory, making the process more reliable and reproducible.

**Small, Focused Stories**: Each user story should be completable in one iteration. This prevents context overflow and ensures consistent quality.

**Quality Gates**: Every commit must pass typecheck and tests. This prevents broken code from compounding across iterations.

**Documented Learnings**: The agent documents patterns and gotchas in `progress.txt`, creating a knowledge base that improves over time.

### Inspired by Ralph

This implementation is based on the Ralph pattern, which demonstrates how to build large projects by breaking them into small, autonomous iterations. See [Geoffrey Huntley's article](https://ghuntley.com/ralph/) and the [original Ralph repository](https://github.com/snarktank/ralph).

## Prerequisites

- **AI Agent CLI** - Any AI agent that can:
  - Accept prompts via stdin
  - Execute commands in a development environment
  - Read and write files
  - Run git commands
- **jq** - JSON processor for parsing prd.json
  - macOS: `brew install jq`
  - Linux: `apt-get install jq`
- **Git repository** - Your project should be in a git repository

## Setup

### 1. Copy Files to Your Project

```bash
# From your project root
mkdir -p scripts/ai-dev
cp ai-dev-loop.sh scripts/ai-dev/
cp agent-prompt.md scripts/ai-dev/
chmod +x scripts/ai-dev/ai-dev-loop.sh
```

### 2. Create Your PRD

Create `scripts/ai-dev/prd.json` with your user stories:

```json
{
  "project": "YourProject",
  "branchName": "feature/your-feature",
  "description": "Brief description of what you're building",
  "userStories": [
    {
      "id": "US-001",
      "title": "Story title",
      "description": "As a [user], I want [goal] so that [benefit]",
      "acceptanceCriteria": [
        "Criterion 1",
        "Criterion 2",
        "Typecheck passes"
      ],
      "priority": 1,
      "passes": false,
      "notes": ""
    }
  ]
}
```

**Story Writing Tips:**
- Keep stories **small and focused** (completable in one iteration)
- Include **specific acceptance criteria**
- Always include "Typecheck passes" and "Tests pass" in criteria
- For UI changes, include "Verify in browser"
- Use `priority` field to control execution order (lower = higher priority)

### 3. Customize agent-prompt.md

Edit `agent-prompt.md` to match your project:

```markdown
### Quality Check Commands
```bash
npm run typecheck
npm test
npm run lint
```

### Development Server
```bash
npm run dev
# Server runs on: http://localhost:3000
```

### Codebase Conventions
- Use TypeScript strict mode
- All components in src/components/
- API routes in src/app/api/
```

### 4. Configure Your AI Agent

The bash script needs to pipe the prompt to your AI agent. Edit `ai-dev-loop.sh` around line 125:

```bash
# Replace this placeholder with your actual AI agent command
# Examples:
#   - cat "$PROMPT_FILE" | amp --dangerously-allow-all
#   - cat "$PROMPT_FILE" | manus-cli
#   - cat "$PROMPT_FILE" | aider --yes
#   - python ai_agent.py --prompt "$PROMPT_FILE"

OUTPUT=$(cat "$PROMPT_FILE" | your-ai-agent-cli)
```

**For Amp CLI:**
```bash
OUTPUT=$(cat "$PROMPT_FILE" | amp --dangerously-allow-all 2>&1 | tee /dev/stderr)
```

**For Aider:**
```bash
OUTPUT=$(cat "$PROMPT_FILE" | aider --yes --auto-commits 2>&1 | tee /dev/stderr)
```

**For Custom Agent:**
```bash
OUTPUT=$(python3 your_agent.py --prompt-file "$PROMPT_FILE" 2>&1 | tee /dev/stderr)
```

### 5. Configure Completion Detection

Update the completion check in `ai-dev-loop.sh` to match your agent's output:

```bash
# Check for completion signal
if echo "$OUTPUT" | grep -q "<promise>COMPLETE</promise>"; then
  echo -e "${GREEN}AI agent completed all tasks!${NC}"
  exit 0
fi
```

Customize the completion signal based on how your agent indicates completion.

## Usage

### Run the Loop

```bash
cd scripts/ai-dev
./ai-dev-loop.sh [max_iterations]
```

Default is 10 iterations. The loop will:
1. Check if all stories are complete (exit if yes)
2. Show the next story to be worked on
3. Run the AI agent with `agent-prompt.md`
4. Check for completion signal
5. Repeat until done or max iterations reached

### Monitor Progress

**Check story status:**
```bash
cat prd.json | jq '.userStories[] | {id, title, passes}'
```

**View learnings:**
```bash
cat progress.txt
```

**Check git history:**
```bash
git log --oneline -10
```

**See remaining work:**
```bash
cat prd.json | jq '[.userStories[] | select(.passes == false)] | length'
```

### Resume After Interruption

The loop is designed to be resumable. Just run it again:
```bash
./ai-dev-loop.sh
```

It will:
- Read `prd.json` to see which stories are complete
- Continue from the next incomplete story
- Use learnings from `progress.txt`

## File Structure

```
your-project/
├── scripts/
│   └── ai-dev/
│       ├── ai-dev-loop.sh      # Main bash loop
│       ├── agent-prompt.md     # Instructions for AI agent
│       ├── prd.json            # User stories and status
│       ├── progress.txt        # Learnings log
│       ├── .last-branch        # Branch tracking (auto-generated)
│       └── archive/            # Previous runs (auto-generated)
│           └── 2026-01-09-feature-name/
│               ├── prd.json
│               └── progress.txt
└── [your project files]
```

## Key Files Explained

### ai-dev-loop.sh
The bash script that orchestrates the loop:
- Manages iterations
- Archives previous runs when branch changes
- Tracks progress
- Pipes prompts to AI agent
- Checks for completion

### agent-prompt.md
Instructions given to each AI agent instance:
- Workflow steps
- Quality requirements
- Documentation guidelines
- Project-specific configuration

**Customize this file** to match your project's needs.

### prd.json
Product Requirements Document in JSON format:
- `project`: Project name
- `branchName`: Git branch for this feature
- `description`: Feature description
- `userStories`: Array of stories with:
  - `id`: Unique identifier (e.g., "US-001")
  - `title`: Short title
  - `description`: Full description
  - `acceptanceCriteria`: Array of requirements
  - `priority`: Execution order (lower = sooner)
  - `passes`: Boolean status (false = todo, true = done)
  - `notes`: Optional notes from agent

### progress.txt
Append-only log of learnings:
- **Codebase Patterns**: Reusable patterns (top of file)
- **Iteration logs**: What was done, files changed, learnings
- **Gotchas**: Mistakes to avoid
- **Context**: Useful information for future iterations

## Best Practices

### Writing Good User Stories

**✅ Good Stories (Right-Sized):**
- "Add priority field to database with migration"
- "Display priority badge on task cards"
- "Add priority filter dropdown to task list"

**❌ Too Big (Split These):**
- "Build the entire dashboard"
- "Implement authentication system"
- "Refactor the entire API"

**Story Template:**
```json
{
  "id": "US-XXX",
  "title": "Short, action-oriented title",
  "description": "As a [user type], I want [goal] so that [benefit]",
  "acceptanceCriteria": [
    "Specific, testable criterion 1",
    "Specific, testable criterion 2",
    "Typecheck passes",
    "All tests pass",
    "Verify in browser (for UI changes)"
  ],
  "priority": 1,
  "passes": false,
  "notes": ""
}
```

### Quality Gates

**Always include these in acceptance criteria:**
- "Typecheck passes" (for TypeScript/typed languages)
- "All tests pass"
- "Verify in browser" (for frontend changes)
- "API returns expected response" (for backend changes)

**Never commit broken code.** The agent should fix all issues before committing.

### Documentation

**Codebase Patterns (progress.txt):**
- General, reusable patterns
- Applies across the entire codebase
- Updated when discovering new patterns

**AGENTS.md files (if using):**
- Module-specific patterns
- Located in relevant directories
- Read automatically by some AI agents (like Amp)

**Git Commit Messages:**
- Format: `feat: [Story ID] - [Story Title]`
- Example: `feat: US-001 - Add priority field to database`

### Debugging

**Agent not progressing?**
- Check `progress.txt` for errors
- Review git log to see what was committed
- Check if quality checks are failing
- Verify `prd.json` has stories with `passes: false`

**Agent repeating the same story?**
- Verify the agent is updating `prd.json` correctly
- Check that `passes` is being set to `true`
- Review agent output for errors

**Quality checks failing?**
- Review acceptance criteria - are they too strict?
- Check if the agent has access to run the commands
- Verify the development environment is set up correctly

## Archiving

When you start a new feature (different `branchName` in prd.json), the previous run is automatically archived to:

```
archive/YYYY-MM-DD-HH-MM-SS-branch-name/
├── prd.json
└── progress.txt
```

This allows you to:
- Reference previous work
- Compare approaches
- Restore if needed

## Advanced Usage

### Multiple Features in Parallel

Run separate instances in different directories:

```bash
# Feature 1
cd scripts/ai-dev-feature1
./ai-dev-loop.sh

# Feature 2 (in another terminal)
cd scripts/ai-dev-feature2
./ai-dev-loop.sh
```

Each instance maintains its own state.

### Integration with CI/CD

Add a step to your CI pipeline:

```yaml
- name: Run AI Dev Loop
  run: |
    cd scripts/ai-dev
    ./ai-dev-loop.sh 5
  env:
    AI_AGENT_API_KEY: ${{ secrets.AI_AGENT_API_KEY }}
```

### Custom Quality Checks

Edit `agent-prompt.md` to add project-specific checks:

```markdown
### Quality Check Commands
```bash
npm run typecheck
npm test
npm run lint
npm run e2e  # Add E2E tests
npm run security-scan  # Add security scanning
./custom-validator.sh  # Custom validation
```
```

## Troubleshooting

### "jq: command not found"
Install jq:
- macOS: `brew install jq`
- Ubuntu/Debian: `sudo apt-get install jq`
- Other: See https://stedolan.github.io/jq/download/

### "prd.json not found"
Create `prd.json` in the same directory as `ai-dev-loop.sh`.

### Agent not making progress
1. Check if the agent has the necessary permissions
2. Verify the agent can run git commands
3. Review `progress.txt` for error messages
4. Check if acceptance criteria are achievable

### Loop exits immediately
1. Check if all stories already have `passes: true`
2. Verify `prd.json` is valid JSON
3. Check agent output for errors

## Examples

See the included `prd.json` for an example task priority system with 6 user stories.

## Contributing

This is a template system. Customize it for your needs:
- Modify `agent-prompt.md` for your project
- Adjust quality checks
- Add project-specific conventions
- Extend the bash script with additional features

## License

This implementation is provided as-is for use in your projects. Based on the Ralph pattern by Geoffrey Huntley.

## References

- [Ralph Pattern by Geoffrey Huntley](https://ghuntley.com/ralph/)
- [Original Ralph Repository](https://github.com/snarktank/ralph)
- [Amp CLI Documentation](https://ampcode.com/manual)
- [Aider Documentation](https://aider.chat/)

## Support

For issues with:
- **The bash loop**: Check this README and troubleshooting section
- **Your AI agent**: Refer to your agent's documentation
- **The Ralph pattern**: See Geoffrey Huntley's article

---

**Ready to start?** Customize `agent-prompt.md` and `prd.json`, then run `./ai-dev-loop.sh`!
