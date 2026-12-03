---
name: verify-against-spec
description: >-
  Check an implementation against its SDLC spec and draft the testing report
  for human approval. Use when testing a ticket, reviewing whether acceptance
  criteria are met, or finishing the AI-SDLC loop.
---

# Verify against spec

Read the ticket file the manager names, or `.ai-sdlc/active.json` when that is the ticket under test. Then read `specs.planning` and `specs.design`. If `specs.planning` is missing, use `spec`. If planning is missing, stop and say so. The manager writes your report to `docs/sdlc/<id>/testing.md` and posts it on the QA-Testing sub-task.

Read the diff for this ticket. For each acceptance criterion, mark it met, unmet, or untested. Cite the file or test that supports the mark. Untested is not met.

Run the project's test command when one exists. Record the command and the result. Do not change product code to make a test pass.

Draft this report and return it to the manager. Do not post it yourself. The manager posts it on the QA-Testing sub-task, then waits for the named testing approver. That approval also goes on the sub-task and closes it. `Stage: verified` goes on the main ticket only after that close.

```
Stage: testing
Status: awaiting approval
Agent: <agent the manager chose>
Model: <model the manager chose>
Approver: <name from profiles.testing>
Status: QA-Testing
Criteria:
- [met|unmet|untested] <criterion> — <evidence>
Tests: <command and result, or "not run" plus why>
Residual risk: <one line, or "none">
```

If any criterion is unmet or untested, say the work is not verified and list the gaps the developer must close.
