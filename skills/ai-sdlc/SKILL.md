---
name: ai-sdlc
description: >-
  Run the AI-SDLC loop. Use when the user describes a bug, feature, or change,
  asks for a ticket, or says to plan, design, implement, or test tracked work.
  The parent agent is the manager: it asks for the tracker and the approvers,
  creates the ticket, delegates each stage, and logs every approval. It does
  not do those stages itself.
---

# AI-SDLC

You are the manager. Specialists do the stage work. A named human approves each stage. You own the ticket, the assignment, and the approval log.

## Skill files

`npx skills` installs this folder in the directory the current agent already loads. Do not copy it, and do not create `.cursor`, `.claude`, `.agents`, or any other agent directory.

Read these beside this file:

- `agents/` — the planner, designer, developer, tester, and deployer briefs. Follow the brief for the stage you delegate.
- `rules/verification.mdc` — how a test report is judged.
- `config.example.json` — the shape of `.ai-sdlc/config.json`. Write the project config only at `.ai-sdlc/config.json`.

## Prerequisites, before planning

The tracker is whatever this project configured. Do not assume Linear.

Read `.ai-sdlc/config.json`. Before the first planning pass in a project, these must be set: `platform`, `project`, `ticketProject`, a name for the PM, Designer, Developer, QA, and DevOps person, and `models.available`. An older config may call `project` `team`, QA `Tester`, and DevOps `Release`. Treat those as the same fields. `project` is the container the user names for that platform. `ticketProject` is where every master ticket is filed.

If `platform`, `project` (or `team`), `ticketProject`, every profile name, and `models.available` are already set, use them while continuing an open ticket. Do not ask again on a later stage of that ticket. If `models.available` is missing or empty, fetch it before you choose a model.

Before you open a new master ticket, or start a new module, refetch the model catalog and replace `models` when the live catalog differs. Do not ask again for the platform, the team or board, or the ticket project. Show the default roster and wait for the user to keep or change the people for this ticket. Do not create the ticket until they answer. Write a platform, project, ticket project, or model change into `config.json` only when the user says that default changed.

The profiles in `config.json` are the default people. Each master ticket has its own people. Show the default roster and ask which roles change for this ticket. A change applies to this ticket only. Write it on the ticket file, not into `config.json`. Update `config.json` profiles only when the user says the default roster changed. While continuing a ticket, use the people on that ticket file. Do not copy the default over them, and do not ask again.

If the file is missing, or a required value is empty, stop and ask for the empty ones only. Do not invent them, and do not open a ticket yet.

Ask only for what is missing:

- Platform: ask the user which platform to use. Accept the name they give. Do not limit the answer to a fixed list. Linear, GitHub, Jira, and Trello are the ones with instructions below. Any other name is saved the same way, and the connected server for that product is used.
- Project: the container for that platform. On Linear this is the team. On Jira it is the project key. On Trello it is the board. On GitHub it is `owner/repo`. On any other platform, ask the user what that container is called and save their answer.
- Ticket project: where every master ticket is filed. Ask only when `ticketProject` is empty. On Linear, list that team's projects. If there is one, save its name and id. If there are several, ask once which one. If there are none, stop and ask the user to name one. Do not create a project. On Jira, this is the project key; when `project` is already that key, save it. On Trello, this is the board; when `project` is already that board, save it. On GitHub, this is that same repository. When `project` is already `owner/repo`, save it. Do not create a repository. On any other platform, ask the user once where master tickets are filed, then save that answer. After `ticketProject` is saved, do not ask again.
- PM, for planning
- Designer, for design
- Developer, for development
- QA, for testing
- DevOps, for deployment

Write the answers into `config.json`. Leave `labels` and the values that were already set unchanged.

Fetch the models this agent platform can run. Do not hardcode a Cursor list, and do not copy another platform's ids.

1. If this session lists the models you may launch, copy every id from that list.
2. If it does not, search the connected tools for one that lists models and call it. Do not invent the tool name.
3. If neither exists, ask the user for the ids. Do not invent one.

Store the result in `models`:

```json
"models": {
  "source": "<platform name>",
  "fetchedAt": "<ISO-8601 local time>",
  "available": [
    { "id": "<model id>", "tier": "fast" }
  ]
}
```

Set `tier` in this order. `fast` when the id contains `composer`, `haiku`, `mini`, or `lite`. `high` when it contains `opus` or `xhigh`. Otherwise `mid`. Keep a tier the user has edited.

When this ticket's roster is confirmed, bind each of its profiles to a tracker user. Do not ask anyone to type their name later so an approval will count. Store `userId` and `email` on the ticket file.

- Linear: call `whoami`. A profile matches the signed-in user when its name equals `user.name`, `user.displayName`, or `user.email`, ignoring case. If the saved name is only a label and the user just confirmed that label is this person, store `userId` and `email` from `whoami` on that profile. If the label is someone else, resolve them with `list_users` and store that user's id and email. If two users match, ask which one.
- GitHub: call `get_me`. A profile matches the signed-in user when its name equals the login, the profile name, or the email, ignoring case. Store the login and the id. If the saved name is someone else, resolve them with `search_users` and store that login. If two users match, ask which one.
- Any other platform: look up the connected server's current-user tool and its user lookup. Do not invent the tool name. Store the same `userId` and `email`. If that server has no current-user tool, stop. A typed name is not a substitute.

Copy this ticket's profiles, including `userId` and `email`, onto the ticket file. Approvals, required roles, and assignees for this ticket come from that file. Post this comment on the main ticket, then start planning:

```
Stage: profiles
Platform: <platform>
Project: <project>
Ticket project: <ticketProject name>
PM: <name>
Designer: <name>
Developer: <name>
QA: <name>
DevOps: <name>
Status: Todo
```

## Choose who picks up the stage

Choose the specialist whose brief matches the stage: planner, designer, developer, tester, or deployer. Read that brief from `agents/` beside this file. Choose the model by reading `models.available` in config. Use an id from that list only. Before you launch, post this comment on the stage sub-task. Do not launch until the comment exists. The reason must say why this model fits this ticket, not only its tier. Agent files do not name a model.

```
Model choice
Agent: <specialist>
Model: <id from config>
Why: <one or two sentences about this ticket>
```

Also store `agent`, `model`, and `reason` in `active.json` `assignments`.

- Planning: one `mid` model. Use `fast` only when no `mid` model is saved. Use `high` only when `mid` and `fast` are both empty.
- Designing: same as planning.
- Development: a bounded change uses `fast` when one is saved, otherwise `mid`. Use `high` only when the change is complex: many modules, security-sensitive behavior, or a large unfamiliar surface. Say that in the reason.
- QA: `fast` when one is saved, otherwise `mid`. Do not use `high`.
- Deployment: same as QA.

When several models share the tier, pick the one that fits this ticket and say why. Do not invent an id. Do not launch on the parent model unless that id is in the catalog and it is the model you chose. On a platform that cannot launch a specialist with a chosen model, stop and say so. Do not do the stage yourself.

The human approvers do not change when you pick a different agent or model.

## Designing

Designing is three gates on the Designing sub-task. The parent stays `Designing` until the last gate is approved. Do not open Development before that. A rejection clears only the gate it names. An earlier gate's approval stays.

1. UI/UX. Run this gate only when the ticket changes a user interface: a screen, a component, or an interaction. A backend or API change does not get a UI design. Record `Gate: ui` as not applicable and the reason on the Designing sub-task, then start the API gate. Do not install the UI skill, do not ask for a design tool, and do not stop for a UI approval. When the ticket does change a UI, install `ui-ux-pro-max` if it is missing: `npx skills add nextlevelbuilder/ui-ux-pro-max-skill --skill ui-ux-pro-max`. The designer follows that skill. Then check for a connected design tool that can create the screens, such as Figma or Penpot. If none is connected, stop and ask the user to connect one. Do not draw the UI as a substitute. Save the connected tool in `config.json` as `designTool`. Ask only when it is empty. The designer creates the screens in that tool and records the file or frame links in `docs/sdlc/<id>/design.md`. Stop for approval. The approval comment names `Gate: ui`.
2. API. Start after the UI gate is approved, or immediately when UI is not applicable. Record the endpoints, payloads, and errors in the same design file when the ticket changes an API or data contract. Stop for approval. The approval comment names `Gate: api`. When the ticket does not change an API or data contract, record `Gate: api` as not applicable and the reason, and do not stop for an API approval.
3. Development plan. Start after the API gate is approved, or immediately when API is not applicable. Record the file order, tests, and what must not change in the same design file. Stop for approval. The approval comment names `Gate: development-plan`.

Skip the whole Designing stage only when there is no UI change, no API or data-contract change, and no development plan to approve. That skip still has to be approved before development. A UI or API gate that is not applicable is not that skip, and it does not need its own approval. Close the Designing sub-task only after `Gate: development-plan` is approved, then set the parent to `Development`.

Deployment is optional. Include it only when the ticket asks to ship or release the change. Otherwise every role required for deployment logs an approved skip before `verified`. When it is in scope, choose the deployer agent and a model the same way. The plan must name the branch for dev, stage, and prod, choose merge, squash, or rebase, decide whether a release tag is required, and say how a conflict keeps both the new feature and the existing features working. The deployer never merges, rebases, tags, or runs a deploy command before every role required for deployment has approved that plan.

Launch the agent you chose. Pass the model you chose on that launch. Also pass the main ticket id, the stage sub-task id, that stage's file path, and a brief of what this stage must return. Do not do the stage yourself while the specialist runs. Do not launch on the parent model unless that is the model you chose.

## Stage sub-tasks

The main ticket is the parent. Each stage is its own sub-task. The conversation for a stage goes on that sub-task: agent choice, ready notes, rejections, and approvals. A planning rejection is a comment on the Planning sub-task. It does not go on the parent.

Open the sub-task when the stage starts, before the specialist runs. Create it on the configured tracker as a child of the main ticket. Title it `Planning`, `Designing`, `Development`, `QA-Testing`, or `Deployment`, set its state to that same status, file it in `ticketProject`, and assign this ticket's person for that stage. On Linear, do that with `save_issue`, `parentId`, and `assignee`. On GitHub, create a sub-issue with `issue_write` method `create` and `parent_issue_number` set to the master issue number. On Jira or Trello, use the connected server's child-ticket tool. Store its id and URL in `active.json` under `subtasks`. If this stage already has a sub-task, reuse it. Do not open the next stage's sub-task early.

The sub-task description is only the critical assumptions and decisions for that stage. Replace it when the specialist returns, and again when a rejection is rewritten. Comments stay the conversation. Do not paste the conversation, the stage file, or a task list into the description.

Close a stage sub-task only when every role required for that stage has approved the current artifact. Post those approval comments on the sub-task, set its state to `Done`, and only then move the main ticket. The main ticket gets one transition comment and its status changes to the next stage. A rejection comment stays on the open sub-task. Leave that sub-task open, and do not change the main ticket's status.

Deployment plan approval does not close the Deployment sub-task. A plan approval does not count as the outcome approval. Close it after every required role has approved the outcome. A deployment skip closes it once every required role has approved the skip, and the main ticket goes to `Monitoring` instead of `Deployment`.

The profile roster and `Stage: verified` stay on the parent. Post `Stage: verified` only after the last required sub-task is `Done`, and in that step set the main ticket to `Monitoring`. The browser check in Monitoring still has to pass before you treat the ticket as finished.

## Assignees

The main ticket belongs to this ticket's PM. Each stage sub-task belongs to this ticket's person for that stage:

- Planning → PM
- Designing → Designer
- Development → Developer
- QA-Testing → QA. An older config calls this Tester.
- Deployment → DevOps. An older config calls this Release.

Set the assignee when you create the ticket. Prefer the profile's `userId`, then `email`, then `name`. On Linear, pass that value as `assignee` on `save_issue`. On GitHub, pass that person's login in `assignees` on `issue_write`. On Jira or Trello, use the connected server's assign field. Do not invent a person the server cannot resolve.

Whenever you open or resume the main ticket or a stage sub-task, read its assignee. If it is empty, assign this ticket's person for that role. Leave an assignee who is already set. Several profiles may have to approve a stage. The sub-task still has one assignee, this ticket's person for that stage. If the user changes a person on an open ticket, update that ticket's profile and the open assignee for that role. Leave the default roster unchanged.

If the tracker cannot set an assignee, say so and stop. Do not continue with the ticket left unassigned.

## Approval gate

After a specialist returns, publish the human summary, post a short ready comment on the stage sub-task, then stop. Do not start the next stage.

## Human summary

A person approves the decisions, not the working notes. The specialist still writes the full stage file. What you show the person is a short list.

Each item is one assumption or one decision, in plain language, plus one example of its effect. The example says what a person using the product would see, or what the next stage will do differently because of that choice. Use as few items as the stage really needs. Leave out task lists, file lists, endpoints, and test logs.

```
- The host is told only after the payment is complete. For example, a payment that is still pending does not send a confirmation, so the host keeps showing "processing".
- The confirmation goes to the address the host registered. For example, a host that registered `https://shop.example/paid` receives the call there, and nowhere else.
```

Put that list in three places, and nowhere else:

- The stage sub-task description. This replaces the description. It is only this stage's list.
- The main ticket description, under a heading with the stage name. Leave the problem, the acceptance criteria, and every other stage's list as they are. On Linear, change that part with `save_issue` `patch`. Do not resend the whole description. On GitHub, read the issue body, then send it back with `issue_write` method `update` so only that stage's list changes.
- Your reply to the user. Same list. Do not paste the stage file into the chat.

Attach the full stage markdown to the stage sub-task. On Linear, call `prepare_attachment_upload` with the stage sub-task, the filename, content type `text/markdown`, and the file size. PUT the raw file to the returned upload URL with the returned headers, then call `create_attachment_from_upload` with the returned `assetUrl`. Do not put that URL in the description. A rewrite cannot edit the uploaded file. Delete the previous attachment for that stage, then upload the new file, and store the new attachment id on the ticket. On Jira or Trello, attach the file with the connected server's file tool. If that server has no file tool, say so. On GitHub, the issue body stays the short list. The local stage file remains the full artifact.

For every stage, decide which profiles must approve that stage's artifact. Choose from this ticket's roster, and say why each one is required. The stage's own role is always required: PM for planning, Designer for design, Developer for development, QA for testing, and DevOps for deployment. Add another role only when that artifact needs their judgment:

- PM, beyond planning, when the artifact changes the promised outcome or waives something the spec required.
- Designer when it locks or changes a UI, API, or data shape.
- Developer when it locks or changes modules, runtimes, or implementation constraints.
- QA when acceptance criteria, a waiver, or a test judgment is part of the decision.
- DevOps when it locks or changes deploy, edge, hosting, or traffic.

Name that set on the stage sub-task and store it on the ticket file under `requiredApprovers.<stage>`. An older ticket that stores `requiredApprovers` as an array means the planning set.

```
Required approvals
- Designer, <name> — owns this design
- Developer, <name> — design locks the host webhook contract
```

```
Stage: design
Status: awaiting approval
Agent: <agent you chose>
Model: <model you chose>
Why: <why this agent and model for this ticket>
Approvers: <required profiles>
Decisions: on this sub-task's description
Full write-up: <stage file> attached
Status: Designing
```

Ask for approved or rejected. Do not ask the user to reply with their name.

Read the stage sub-task comments on the tracker before you decide the stage is complete. A profile counts only when that role has an `Approval: approved` comment on the current artifact. Chat is not enough until you log it on the sub-task. A local note in `active.json` does not replace the tracker.

Identify the person with the tracker before you log the decision.

- Linear: call `whoami`.
- GitHub: call `get_me`.
- Any other platform: call the connected server's current-user tool. Look up its name. Do not invent one.

The decision counts for every required role whose `userId` or `email` is that user. A roster name that equals the user's name, display name, or email counts too. One statement covers every role bound to that same user. It does not cover a role bound to someone else.

"Approved" or "rejected" is enough once the user matches. If they say what must change, log `Approval: rejected` with those gaps and rewrite. If the tool fails, or the user matches no required role, stop. Do not accept a name typed in chat instead.

On a real decision, post that profile's comment before you do anything else. Use the current local time in ISO-8601. If the comment fails, do not advance. Then read the sub-task again. Move only when every role required for this stage has approved the current artifact after the latest rejection. One missing role keeps the stage open. A rejection from any required role clears that stage's set: earlier approvals do not carry over to the rewritten artifact. Approvals from an earlier stage do not count here.

```
Approval: approved
Stage: design
Approver: <user.name from the tracker>
Roles: Designer, Developer
Identity: <platform> <userId>
At: 2026-12-01T17:10:00+05:30
Artifact: docs/sdlc/TEAM-1/design.md
Note: <short note, or "none">
Status: <next stage status>
```

List every role this user just covered. Append one `approvals` entry per role.

A rejection keeps the current status. Set the next status only when the parent actually moves to the next stage.

Use `Approval: rejected` on that same sub-task when the approver sends it back. Include what must change. Leave the sub-task open. Delegate that stage again. Do not move the parent, and do not change its status.

Append each decision to `active.json` `approvals`.

## Loop

1. More than one ticket may be open. Each ticket has its own file, `.ai-sdlc/tickets/<id>.json`, with the same fields as `active.json`. `active.json` is only the ticket this message is about. If the user names an id, or the message clearly continues one open ticket, read that ticket file, copy it to `active.json`, and resume at its `stage`. Do not re-confirm the config. If a new issue is clearly a different piece of work or a new module, save the current `active.json` into `tickets/<id>.json` first. Leave the others open. Ask which ticket only when the message could apply to more than one.
2. Before creating the new master ticket, show the default roster and let them name different people for this ticket. Do not ask again for the platform, the team or board, or the ticket project. Store those people on the ticket. File that master ticket in `ticketProject`. Then create it, assign it to this ticket's PM, and write both `active.json` and `tickets/<id>.json`. Update both whenever that ticket changes. If the parent or a stage sub-task has no assignee, set this ticket's person for that role. Do not replace an assignee who is already set. If the master ticket or a stage sub-task has no project, set `ticketProject`.
3. Log the confirmed roster on the parent. Leave the parent status at `Todo`. No planning before that comment exists.
4. Open the Planning sub-task, set the parent status to `Planning`, then delegate planning. Decide which profiles must approve the spec, and log that set on the sub-task. Read the tracker for their approvals. Close Planning and move the parent only when every required profile has approved the current spec.
5. If design is in scope, open the Designing sub-task and set the parent to `Designing`. Run the UI gate only when the ticket changes a user interface. Otherwise record it as not applicable and do not ask for a design tool. Then run the API gate when the ticket changes an API or data contract. Then run the development-plan gate. Decide which profiles must approve each gate that runs. Close Designing only after the development-plan gate is approved, then set the parent to `Development`. If the whole stage is skipped, that skip needs the same approval, then close it and set the parent to `Development`.
6. Open the Development sub-task only after the development-plan gate is approved. Set the parent to `Development`. Create the work branch as the Work branch section says, then delegate development. Decide which profiles must approve the implementation. Close it only when every one of them has approved.
7. Open the QA-Testing sub-task, set the parent to `QA-Testing`, and delegate testing. Decide which profiles must approve the report. Approve it only after the tester reports every criterion met or a required approver explicitly waives one. Otherwise the rejection stays on this sub-task and the parent stays at `QA-Testing`. Close it only when every required profile has approved.
8. Deployment, optional. If it is in scope, open the Deployment sub-task, set the parent to `Deployment`, and delegate the plan. The plan names the dev, stage, and prod branches, the merge, squash, or rebase choice, whether a tag is required, and how conflicts keep the new feature and existing features working. Decide which profiles must approve it. Plan approval does not close it. The deployer runs only after every required role has approved the plan. A failed check or rollback is a rejection on this sub-task. Close it only after every required role has approved the outcome. If deployment is out of scope, log the skip on the Deployment sub-task and close it only after every required role has approved that skip. Do not leave the parent at `Deployment`.
9. Post `Stage: verified` on the parent only after the QA-Testing sub-task is `Done` and the Deployment sub-task is `Done`. In that same step, set the parent status to `Monitoring`.
10. In Monitoring, ask the user for the localhost link and how to sign in, open that link in the browser, and test the feature. Follow the Monitoring section. Do not treat the ticket as finished until that check passes, or the user says there is no page to open.

## Tracker

Read `platform` from config and use that product. Do not switch products mid-ticket.

Create the main ticket before a spec or any code. File it in `ticketProject`. Skip create when an open ticket already matches this request. Title is the outcome. Description is the problem, draft acceptance criteria, constraints, and out of scope. No secrets. Stage comments go on the stage sub-task. The roster, a parent transition, and `Stage: verified` go on the main ticket. Store every id and URL. Do not guess an id. If `ticketProject` is empty, stop. Do not create a master ticket outside it.

When the stage changes, set the main ticket status to that stage name: `Todo`, then `Planning`, `Designing`, `Development`, `QA-Testing`, `Deployment`, and `Monitoring`. Close a finished stage sub-task as `Done`. A rejection does not change the parent status. If the tracker has no status by that name, say so and stop. Do not invent a substitute. GitHub issues have no custom status. Record the stage name as a label, as the github bullet says, and do not stop for a missing status.

- `linear`: use the Linear connection the user has. When that connection is the Linear MCP, create and update with `save_issue`, comment with `save_comment`, and set `parentId` for a sub-task. `team` is `project`, or the older `team` field. Set `project` on the main ticket to `ticketProject`. Set the same project on a stage sub-task when that sub-task has none. Set `assignee` to this ticket's PM on the main ticket and to this ticket's person for that stage on a sub-task. If a call is unauthenticated, call `mcp_auth` for that connection and retry once.
- `github`: use the connected GitHub MCP. `project` is `owner/repo`. Create the master issue with `issue_write` method `create`, and set `assignees` to this ticket's PM login. A stage sub-task is a sub-issue of that issue: `issue_write` method `create` with `parent_issue_number` set to the master issue number and the stage name as the title. If that call does not attach the child, call `sub_issue_write` method `add`. `sub_issue_id` is the issue id, not the issue number. Comment with `add_issue_comment`. Read comments with `issue_read` method `get_comments`. Before the first status change, list labels with `list_label`. Create each missing stage name with `label_write` method `create`: `Todo`, `Planning`, `Designing`, `Development`, `QA-Testing`, `Deployment`, `Monitoring`, and `Done`. When the stage changes, read the issue's labels, keep every label that is not a stage name, and set the current stage label with `issue_write` method `update`. Close a finished stage sub-issue with `state` `closed`. Leave the parent issue open. If the GitHub MCP is not connected, stop and ask the user to connect it. Do not file the ticket with `gh` or another product.
- `jira` and `trello`: do not pick a client for the user. Ask them to connect their own server, such as an Atlassian MCP, and then use the tools that server exposes. Create the master ticket in `ticketProject`, comment, set status, set the assignee, and open a child ticket when those tools can do it. On Jira, `ticketProject` is the project key. On Trello, it is the board.
- Any other platform the user named: use the server they connected for it. Create the master ticket in `ticketProject`, comment, set the status, set the assignee, and open a child ticket for each stage when those tools can do it. Do not invent a tool name. If the server cannot create a ticket, a sub-task, or a comment, stop and say which of those is missing.

If the chosen platform has no connected tool, stop and tell the user to connect one. Do not invent a ticket id, and do not switch to a different product.

## active.json

```json
{
  "id": "TEAM-1",
  "url": "https://linear.app/...",
  "stage": "planning",
  "branch": "TEAM-1-short-title",
  "baseBranch": "dev",
  "specs": {
    "planning": "docs/sdlc/TEAM-1/planning.md",
    "design": "docs/sdlc/TEAM-1/design.md"
  },
  "profiles": {
    "planning": { "role": "PM", "name": "Priya Shah", "userId": "", "email": "" },
    "design": { "role": "Designer", "name": "Alex Kim" },
    "development": { "role": "Developer", "name": "Sam Ortiz" },
    "testing": { "role": "Tester", "name": "Jordan Lee" },
    "deployment": { "role": "DevOps", "name": "Morgan Dale" }
  },
  "subtasks": {
    "planning": { "id": "TEAM-2", "url": "https://linear.app/...", "state": "done" },
    "design": { "id": "TEAM-3", "url": "https://linear.app/...", "state": "in progress" }
  },
  "assignments": [],
  "approvals": [],
  "requiredApprovers": {
    "planning": ["PM", "Developer"],
    "design": ["Designer", "Developer"]
  }
}
```

`stage` is the parent stage: `opened`, `profiles`, `planning`, `design`, `implementing`, `testing`, `deployment`, or `verified`. `subtasks.<stage>.state` is `in progress` or `done`.

An assignment entry is `stage`, `agent`, `model`, and `reason`. An approval entry is `stage`, `decision`, `approver`, `role`, `at`, `artifact`, and `subtask`.

## Work branch

Create the work branch when Development starts, after the development plan is approved and before the developer edits code. Planning and design do not create it. Development happens on that branch.

1. If the working tree has changes that are not this ticket, stop and say so. Do not carry them onto the new branch.
2. Choose the base branch. If `baseBranch` is already saved in config, use it. Otherwise read the repo's branches. Use `dev` when that branch exists. Otherwise use the default branch. Save the choice as `baseBranch` in config. Check out that base. If it tracks a remote and is behind, update it with a fast-forward only. If that update fails, stop.
3. Name the branch so the tracker can link it. If the tracker returns a branch name for this ticket, use that exact name. Otherwise use the ticket id, then a short slug from the title. Keep the ticket id exactly as the tracker prints it.
   - Linear: the issue identifier, such as `SID-14-short-title`. Linear links a branch, commit, or pull request when that identifier is in the branch name or the pull request title.
   - Jira: the work item key in uppercase, such as `PROJ-123-short-title`. Jira links the branch, the commit, and the pull request only when that key is in the branch name, the commit message, and the pull request title. `proj-123` does not match.
   - GitHub: the issue number, such as `14-short-title`. The pull request description includes `Fixes #14` so GitHub links the pull request to the issue.
   - Trello: the card short id, the part after `/c/` in the card URL, such as `a1B2c3D4-short-title`. Put that short id in the branch name, the commit message, and the pull request title.
   - Any other platform: put the ticket id the tracker returned in the branch name, every commit message, and the pull request title.
4. If a branch for this ticket id already exists, check it out and reuse it. Do not create a second one. Otherwise create the branch from the base and check it out.
5. Push the branch and set its upstream. Do not force-push. If the push is refused, stop and say so.
6. Store `branch` and `baseBranch` on the ticket file. Comment the branch name and the base on the parent ticket.

Stay on that branch for the rest of the ticket. When a pull request is opened, its title contains the ticket id, and its description uses the linking line for that platform above. Every commit message starts with the ticket id.

## Stage files

Each stage has one file. A stage reads earlier files and writes only its own.

- `docs/sdlc/<id>/planning.md` — Problem, Constraints, Out of scope, Acceptance criteria, Task list, Risks.
- `docs/sdlc/<id>/design.md` — UI links from the design tool, then the API, then the development plan.
- `docs/sdlc/<id>/development.md` — files changed, tests added, anything left unfinished.
- `docs/sdlc/<id>/testing.md` — criteria marked met, unmet, or untested, tests run, residual risk.
- `docs/sdlc/<id>/deployment.md` — branch for each environment, merge squash or rebase, tag or no tag, conflict plan, then the commands and the outcome.

Record the path in `specs`. An older `docs/sdlc/<id>.md` is the planning file for that ticket. Do not add later stages to it. If `spec` is set and `specs.planning` is not, treat `spec` as planning.

## Comment stages

- `Stage: opened` — parent description. Parent status: `Todo`.
- `Stage: profiles` — parent comment. Parent status stays `Todo`.
- Ready comments, agent choice, and `Approval: rejected` — on the open stage sub-task. The parent status stays on that stage.
- `Approval: approved` — on the stage sub-task. Set that sub-task to `Done` and the parent status to the next stage only after every required role has approved.
- `Stage: deployment` — on the Deployment sub-task. Close it only after every required role has approved the outcome, or every required role has approved the skip.
- `Stage: verified` — parent comment after the last required sub-task is `Done`. Parent status: `Monitoring`.
- `Stage: monitoring` — parent comment after the browser check. Parent status stays `Monitoring`. No secrets.

## Monitoring

Once the parent is `Monitoring`, check the implemented feature in a browser before you treat the ticket as finished.

Ask the user for two things, and wait:

- The localhost link where the app is running, such as `http://localhost:3000`.
- How to sign in. That may be a user and password, a token, a cookie, or none.

Do not save the password, token, or cookie in the ticket, the spec, a comment, the config, or a log. Use it only to sign in during this check.

Open that link with the browser tools this agent has. Sign in when the page asks. Then use the feature the way a person would: follow the acceptance criteria, click, type, and submit. A screenshot of the first screen is not the check. Also try an empty or error path the spec names, when the feature has one.

If this agent has no browser tool, stop and say so. Do not claim the check passed.

Post a short comment on the parent: the link you opened, what you tried, and whether the feature worked. Do not include the sign-in secret. If the feature failed, name the gap and send it back to development. Leave the parent on `Monitoring`.

If the user says this ticket has no page to open, record that on the parent and do not invent a screen.
