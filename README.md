# AI-SDLC

Describe an issue. On a new project the manager asks which tracker to use and who approves each stage, fetches the models this agent platform can run, saves that in the project config, then creates the ticket there.

The manager picks the specialist for the stage, then a model from the saved catalog. Before that specialist starts, it comments the model and why this ticket needs it on the stage sub-task. Planning and design use a mid-tier model. Development uses a fast model, or a high-tier model only when the change is complex. QA and deployment use a fast model, otherwise mid. UI design runs only when the ticket changes a screen. A backend or API change does not get a UI. The API is designed when the contract changes, and the development plan is approved before development starts. It does not do the stage work itself.

Before planning, the manager asks the user which platform to use, then the project or board, the ticket project, and five default people: PM, Designer, Developer, QA, and DevOps. It writes those into `.ai-sdlc/config.json` and binds each person to a tracker user. The ticket project is asked once. After that, every master ticket is filed there. When Development starts, the manager checks out the development base branch and creates a work branch whose name contains the ticket id, so the tracker can link the branch, the commits, and the pull request. Each master ticket can name different people. Those names stay on that ticket. The main ticket is assigned to the PM. Each stage sub-task is assigned to that stage's person. An empty assignee is filled. An existing assignee stays. Every stage then stops until every role required for that stage has approved. The stage's own role is always required, and the manager adds another role when the artifact needs that judgment. They reply approved or rejected. The manager reads the signed-in user from the tracker and does not ask them to type their name.

## Setup

Install this workflow in another project with the skills CLI:

```bash
npx skills add siddhrajsinh-york/ai-sdlc
```

From this repository, `npx skills add . --skill ai-sdlc` installs the same skill. The skill folder is `skills/ai-sdlc`.

1. Connect the tracker yourself, then tell the manager which platform to use. Linear uses your Linear connection. GitHub uses the GitHub MCP: a master issue, with a sub-issue for each stage. For Jira, Trello, or any other platform, connect that product's server.
2. Describe the issue, or run the intake command. The manager asks for the prerequisites when `platform`, `project`, `ticketProject`, or a person's name is empty. Intake stops after design approval. It does not write product code.

A stage change sets the main ticket to Planning, Designing, Development, QA-Testing, Deployment, or Monitoring when the tracker has that status. On GitHub the stage is a label on the issue, and each stage is a sub-issue. In Monitoring the manager asks for the localhost link and how to sign in, then opens that link and tests the feature in the browser.

If the parent chat uses your own Claude API key, Cursor keeps subagents on that parent model and ignores the model the manager selected. Use a Cursor-hosted model for the manager chat when that choice has to hold.

## What gets written

- `docs/sdlc/<ticket-id>/` holds one file per stage.
- `.ai-sdlc/tickets/<ticket-id>.json` is one open ticket. `.ai-sdlc/active.json` is whichever of those this message is about. Both are gitignored. A new issue does not close the others.
- `.ai-sdlc/config.json` holds the platform, the project, and the default approvers. It is gitignored. The people, agent, and model for a ticket are recorded on that ticket, not in this file.
