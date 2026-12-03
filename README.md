# AI-SDLC

Describe an issue in Cursor. The manager agent creates a Linear ticket, chooses which agent and model take each stage, and updates the ticket after each stage.

The manager picks the agent for the stage, then a model from that stage's list. Before that specialist starts, it comments the model and why this ticket needs it on the stage sub-task. Planning and design use Grok 4.7, Gemini Flash, or Sonnet. Development uses Composer 2.5 or Grok 4.7, and Opus only when the change is complex. QA and deployment use Composer 2.5, Gemini Flash, or Grok 4.7. It may skip design when there is no UI, API, or data shape. It does not do the stage work itself.

Before planning, name five approvers: the PM for planning, and one person each for design, development, testing, and deployment. Deployment is an optional stage: a ticket either runs it or logs the deployment approver's skip. Every stage then stops until that person approves. The manager comments the roster and every approval or rejection on the Linear ticket before the next stage starts. A bare "approved" does not count; the comment has to name the profile owner.

## Setup

1. Connect the Linear MCP in Cursor and sign in there. This loop does not use GitKraken.
2. Copy the config and set your Linear team key or name:

```bash
cp .ai-sdlc/config.example.json .ai-sdlc/config.json
```

3. Describe the issue, or run the intake command. The manager asks for the four approvers if `profiles` names are empty. Intake stops after design approval. It does not write product code.

The manager creates the issue, comments on it, and sets its status through the Linear MCP. Opened and profiles are Todo. Awaiting approval, approved, and rejected are In Progress. Verified is Done.

If the parent chat uses your own Claude API key, Cursor keeps subagents on that parent model and ignores the model the manager selected. Use a Cursor-hosted model for the manager chat when that choice has to hold.

## What gets written

- `docs/sdlc/<ticket-id>.md` is the spec.
- `.ai-sdlc/active.json` is the open ticket and stage. It is gitignored.
- `.ai-sdlc/config.json` holds the team key and the approver names. It is gitignored. The chosen agent and model for a ticket are recorded on that ticket, not in this file.
