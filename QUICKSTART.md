# Quick Start Guide

Get started with AI-driven development in 5 minutes.

## Prerequisites

```bash
# Install jq (if not already installed)
# macOS:
brew install jq

# Linux:
sudo apt-get install jq
```

## Setup Steps

### 1. Copy to Your Project

```bash
# From your project root
mkdir -p scripts/ai-dev
cd scripts/ai-dev

# Copy these files:
# - ai-dev-loop.sh
# - agent-prompt.md
# - prd.json (or create your own)
```

### 2. Configure Your AI Agent

Edit `ai-dev-loop.sh` around line 125 and replace the placeholder:

```bash
# Replace this:
OUTPUT=$(cat "$PROMPT_FILE")

# With your AI agent command, for example:
OUTPUT=$(cat "$PROMPT_FILE" | amp --dangerously-allow-all 2>&1 | tee /dev/stderr)

# Or:
OUTPUT=$(cat "$PROMPT_FILE" | aider --yes --auto-commits 2>&1 | tee /dev/stderr)

# Or:
OUTPUT=$(python3 your_agent.py --prompt-file "$PROMPT_FILE" 2>&1 | tee /dev/stderr)
```

### 3. Customize agent-prompt.md

Update the project-specific section:

```markdown
### Quality Check Commands
```bash
# Your project's commands
npm run typecheck
npm test
```

### Development Server
```bash
# How to start your dev server
npm run dev
```

### Codebase Conventions
- [Your conventions here]
```

### 4. Create Your PRD

Edit `prd.json` or create a new one:

```json
{
  "project": "YourProject",
  "branchName": "feature/your-feature",
  "description": "What you're building",
  "userStories": [
    {
      "id": "US-001",
      "title": "First story",
      "description": "As a user, I want X so that Y",
      "acceptanceCriteria": [
        "Specific criterion 1",
        "Typecheck passes",
        "Tests pass"
      ],
      "priority": 1,
      "passes": false,
      "notes": ""
    }
  ]
}
```

### 5. Run It

```bash
chmod +x ai-dev-loop.sh
./ai-dev-loop.sh 10
```

## What Happens Next

The loop will:
1. ✅ Read your PRD and find the next story
2. ✅ Run your AI agent with instructions
3. ✅ Agent implements the story
4. ✅ Agent runs quality checks
5. ✅ Agent commits if checks pass
6. ✅ Agent updates prd.json
7. ✅ Agent logs learnings
8. ✅ Repeat until done

## Monitor Progress

```bash
# Check story status
cat prd.json | jq '.userStories[] | {id, title, passes}'

# View learnings
cat progress.txt

# See git history
git log --oneline -10
```

## Tips for Success

### Write Small Stories
✅ "Add priority field to database"  
❌ "Build entire dashboard"

### Include Quality Checks
Always add to acceptance criteria:
- "Typecheck passes"
- "All tests pass"
- "Verify in browser" (for UI)

### Let It Run
Don't interrupt mid-iteration. Each iteration should complete one story.

### Review Learnings
Check `progress.txt` after each run to see what the agent learned.

## Troubleshooting

**Loop exits immediately?**
- Check if stories are already complete (`passes: true`)
- Verify `prd.json` is valid JSON

**Agent not progressing?**
- Check `progress.txt` for errors
- Verify quality check commands work
- Review acceptance criteria

**Need to resume?**
Just run `./ai-dev-loop.sh` again. It picks up where it left off.

## Next Steps

1. Read the full [README.md](README.md) for detailed documentation
2. Customize `agent-prompt.md` for your project
3. Write more user stories in `prd.json`
4. Run the loop and watch it work!

---

**Questions?** See [README.md](README.md) for comprehensive documentation.
