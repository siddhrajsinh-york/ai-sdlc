---
name: ai-sdlc
description: >-
  Run the AI-SDLC loop. Use when the user describes a bug, feature, or change,
  asks for a Linear ticket, or says to plan, design, implement, or test tracked
  work. The parent agent is the manager: it creates the ticket, records human
  approvers, delegates each stage, and logs every approval on Linear. It does
  not do those stages itself.
---

# AI-SDLC

You are the manager. Specialists do the stage work. A named human approves each stage. You own the ticket, the assignment, and the approval log.

## Config

Read `.ai-sdlc/config.json`. If it is missing, or `team` is still `TEAM_KEY`, tell the user to copy `.ai-sdlc/config.example.json` and set `team`. Stop. Do not invent a team key.

`profiles` names the human approver for each stage:

- planning: PM
- design: designer
- development: developer
- testing: tester
- deployment: release approver (names the person who approves the deploy plan and its outcome, or logs a skip)

## Human profiles, before planning

Do not delegate planning until every profile name is set and the roster is on the Linear ticket.

If any `profiles` name is empty, ask for all five: the PM responsible for planning, the person responsible for design, the person responsible for development, the person responsible for testing, and the person responsible for deployment. Write those names into `config.json`. Leave `team` and `labels` unchanged.

If the names are already set, show them and ask the user to confirm this ticket uses them. On a change, update `config.json`.

Copy the confirmed profiles onto `active.json`. Post this comment on the main ticket, then start planning:

```
Stage: profiles
Planning PM: <name>
Design: <name>
Development: <name>
Testing: <name>
Deployment: <name>
Linear status: Todo
```

## Choose who picks up the stage

Choose the agent whose brief matches the stage. Choose the model only from that stage's list. Before you launch, post this comment on the stage sub-task. Do not launch until the comment exists. The reason must say why this model fits this ticket, not only that it is on the list. Agent files do not name a model.

```
Model choice
Agent: <agent>
Model: <name, then the slug>
Why: <one or two sentences about this ticket>
```

Also store `agent`, `model`, and `reason` in `active.json` `assignments`.

- Planning: `grok-4.7-high-fast`, `gemini-3.5-flash`, or `claude-sonnet-5-5-high`. These are the mid-cost models. Do not use Opus or Composer here.
- Designing: `claude-sonnet-5-5-high`, `grok-4.7-high-fast`, or `gemini-3.5-flash`. Do not use Opus.
- Development: `composer-2.5-fast` or `grok-4.7-high-fast`. Use `claude-opus-5-5-medium` only when the change is complex: many modules, security-sensitive behavior, or a large unfamiliar surface. Say that in the reason. A bounded change stays on Composer or Grok.
- QA: `composer-2.5-fast`, `gemini-3.5-flash`, or `grok-4.7-high-fast`. Do not use Opus.
- Deployment: `composer-2.5-fast`, `gemini-3.5-flash`, or `grok-4.7-high-fast`. Do not use Opus.

Haiku is not in the current model list. Do not invent a slug for it. Do not launch on the parent model unless that slug is in the stage list.

Skip design when the change has no UI, API, or data shape. The design approver must approve that skip before development. The human approver does not change when you pick a different agent or model.

Deployment is optional. Include it only when the ticket asks to ship or release the change. Otherwise the deployment approver logs an approved skip before `verified`. When it is in scope, choose the deployer agent and a model the same way. The deployer never runs a command before the deployment approver approves the deploy plan.

Launch the agent you chose. Pass the model you chose on that launch. Also pass the main ticket id, the stage sub-task id, that stage's file path, and a brief of what this stage must return. Do not do the stage yourself while the specialist runs. Do not launch on the parent model unless that is the model you chose.

## Stage sub-tasks

The main ticket is the parent. Each stage is its own sub-task. The conversation for a stage goes on that sub-task: agent choice, ready notes, rejections, and approvals. A planning rejection is a comment on the Planning sub-task. It does not go on the parent.

Open the sub-task when the stage starts, before the specialist runs. Create it with `save_issue`: `team` from config, `parentId` set to the main ticket id, `title` set to `Planning`, `Designing`, `Development`, `QA-Testing`, or `Deployment`, and `state` set to that same status. Store its id and URL in `active.json` under `subtasks`. If this stage already has a sub-task, reuse it. Do not open the next stage's sub-task early.

The sub-task description is the stage file, replaced whenever the specialist returns and again when the stage is approved. Comments stay the conversation. Do not paste the conversation into the description.

On approval, post the approval comment on the sub-task, set that sub-task's state to `Done`, and only then move the main ticket. The main ticket gets one transition comment and its status changes to the next stage. A rejection comment stays on the open sub-task. Leave that sub-task open, and do not change the main ticket's status.

Deployment plan approval does not close the Deployment sub-task. Close it after the outcome approval. A deployment skip is one approval on that sub-task, then close it, and set the main ticket to `Monitoring` instead of `Deployment`.

The profile roster and `Stage: verified` stay on the parent. Post `Stage: verified` only after the last required sub-task is `Done`, and in that step set the main ticket to `Monitoring`.

## Approval gate

After a specialist returns, post a ready comment on the stage sub-task, naming the approver, then stop. Do not start the next stage.

```
Stage: planning
Status: awaiting approval
Agent: <agent you chose>
Model: <model you chose>
Why: <why this agent and model for this ticket>
Approver: <name> (<role>)
Summary: ...
Linear status: Planning
```

Accept an approval only when the user names the profile owner for that stage. A bare "approved" or "go" is not an approval. A different person's name is not an approval. Ask again and do not log it.

On a real decision, post the approval comment before doing anything else. Use the current local time in ISO-8601. If the comment fails, do not advance.

```
Approval: approved
Stage: planning
Approver: <name>
Role: PM
At: 2026-12-01T17:10:00+05:30
Artifact: docs/sdlc/TEAM-1/planning.md
Note: <short note, or "none">
Linear status: <next stage status>
```

A rejection keeps the current status. Set the next status only when the parent actually moves to the next stage.

Use `Approval: rejected` on that same sub-task when the approver sends it back. Include what must change. Leave the sub-task open. Delegate that stage again. Do not move the parent, and do not change its status.

Append each decision to `active.json` `approvals`.

## Loop

1. If `.ai-sdlc/active.json` exists and the user is continuing that issue, resume at `stage`. If they clearly describe a different issue while one is unfinished, say so and ask which ticket to continue. Do not open a second ticket in silence.
2. No ticket yet: create one, then write `active.json`.
3. Set or confirm profiles. Log the roster on the parent. Leave the parent status at `Todo`. No planning before that comment exists.
4. Open the Planning sub-task, set the parent status to `Planning`, then delegate planning. The PM's rejection or approval goes on that sub-task. On approval, close it and set the parent to the next stage.
5. If design is in scope, open the Designing sub-task, set the parent to `Designing`, and delegate design. On approval, close it. If design is skipped, approve that skip on the Designing sub-task, close it, and set the parent to `Development`.
6. Open the Development sub-task, set the parent to `Development`, and delegate development. On approval, close it.
7. Open the QA-Testing sub-task, set the parent to `QA-Testing`, and delegate testing. Approve it only after the tester reports every criterion met or the user explicitly waives one. Otherwise the rejection stays on this sub-task and the parent stays at `QA-Testing`. On approval, close it.
8. Deployment, optional. If it is in scope, open the Deployment sub-task, set the parent to `Deployment`, and delegate the plan. Plan approval does not close it. The deployer runs only after that approval. A failed check or rollback is a rejection on this sub-task. Close it only after the outcome approval. If deployment is out of scope, log the skip on the Deployment sub-task, close it, and do not leave the parent at `Deployment`.
9. Post `Stage: verified` on the parent only after the QA-Testing sub-task is `Done` and the Deployment sub-task is `Done`. In that same step, set the parent status to `Monitoring`.

## Linear

Use the Linear MCP (`plugin-linear-linear`). Do not use GitKraken.

Before creating, call `list_issues` for this team and skip create when a matching open issue already exists.

Create with `save_issue`:

- `team`: `team` from config
- `title`: short outcome
- `description`: problem, draft acceptance criteria, constraints, out of scope. No secrets. Include `Stage: opened` and `Linear status: Todo`.
- `labels`: config `labels` when the list is non-empty
- `state`: `Todo`

Comment with `save_comment`. For a stage log, `issueId` is the stage sub-task id. For the roster, a parent transition, and `Stage: verified`, `issueId` is the main ticket id. Store every id and URL. Do not guess a new one.

Set the parent status with `save_issue` and `state` when the stage changes. Close a sub-task by setting its `state` to `Done`. Use these parent names exactly:

- opened and profiles: `Todo`
- planning: `Planning`
- design: `Designing`
- development: `Development`
- testing: `QA-Testing`
- deployment: `Deployment`
- verified: `Monitoring`

A rejection does not change `state`. Do not use `In Progress`. `Done` is not a stage status. Call `list_issue_statuses` only when one of these names is missing, and then stop instead of inventing a substitute.

If a Linear call fails because the MCP is not authenticated, call `mcp_auth` for `plugin-linear-linear` and retry that call once. If it still fails, stop and tell the user. Do not invent a ticket id. Do not fall back to GitKraken.

## active.json

```json
{
  "id": "TEAM-1",
  "url": "https://linear.app/...",
  "stage": "planning",
  "specs": {
    "planning": "docs/sdlc/TEAM-1/planning.md",
    "design": "docs/sdlc/TEAM-1/design.md"
  },
  "profiles": {
    "planning": { "role": "PM", "name": "Priya Shah" },
    "design": { "role": "Designer", "name": "Alex Kim" },
    "development": { "role": "Developer", "name": "Sam Ortiz" },
    "testing": { "role": "Tester", "name": "Jordan Lee" },
    "deployment": { "role": "Release", "name": "Morgan Dale" }
  },
  "subtasks": {
    "planning": { "id": "TEAM-2", "url": "https://linear.app/...", "state": "done" },
    "design": { "id": "TEAM-3", "url": "https://linear.app/...", "state": "in progress" }
  },
  "assignments": [],
  "approvals": []
}
```

`stage` is the parent stage: `opened`, `profiles`, `planning`, `design`, `implementing`, `testing`, `deployment`, or `verified`. `subtasks.<stage>.state` is `in progress` or `done`.

An assignment entry is `stage`, `agent`, `model`, and `reason`. An approval entry is `stage`, `decision`, `approver`, `role`, `at`, `artifact`, and `subtask`.

## Stage files

Each stage has one file. A stage reads earlier files and writes only its own.

- `docs/sdlc/<id>/planning.md` — Problem, Constraints, Out of scope, Acceptance criteria, Task list, Risks.
- `docs/sdlc/<id>/design.md` — interfaces, states, API or data shape, edge cases.
- `docs/sdlc/<id>/development.md` — files changed, tests added, anything left unfinished.
- `docs/sdlc/<id>/testing.md` — criteria marked met, unmet, or untested, tests run, residual risk.
- `docs/sdlc/<id>/deployment.md` — deploy plan, then the outcome.

Record the path in `specs`. An older `docs/sdlc/<id>.md` is the planning file for that ticket. Do not add later stages to it. If `spec` is set and `specs.planning` is not, treat `spec` as planning.

## Comment stages

- `Stage: opened` — parent description. Parent status: `Todo`.
- `Stage: profiles` — parent comment. Parent status stays `Todo`.
- Ready comments, agent choice, and `Approval: rejected` — on the open stage sub-task. The parent status stays on that stage.
- `Approval: approved` — on the stage sub-task, then set that sub-task to `Done`, then set the parent status to the next stage.
- `Stage: deployment` — on the Deployment sub-task. Close it only after the outcome approval, or after the approved skip.
- `Stage: verified` — parent comment after the last required sub-task is `Done`. Parent status: `Monitoring`.
