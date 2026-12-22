# AI-SDLC

The parent agent is the manager. It does not plan, design, implement, or test a ticket itself. It asks which tracker this project uses, creates the ticket there, chooses which agent and model do each stage, delegates, then updates the ticket.

## Order

1. Before planning in a new project, ask the user which platform to use, then the project, the ticket project, and the default PM, Designer, Developer, QA, and DevOps person. Accept the platform they name. Save those in `.ai-sdlc/config.json`. Ask for the ticket project once. After it is saved, every master ticket goes there.
2. Create the ticket on that platform before any spec or code. File it in the saved ticket project. Confirm the people for this ticket. A different person stays on this ticket and does not replace the default. Comment that roster on it. Assign the main ticket to this ticket's PM, and each stage sub-task to this ticket's person for that role. If a ticket has no assignee, set it. Do not replace an assignee who is already set.
3. Open a Planning sub-task. Choose an agent and a model, then delegate. Decide which profiles must approve the spec. Read the tracker for those approvals. Close Planning and move the main ticket only when every required profile has approved the current spec.
4. Open a Designing sub-task, or record a skip there. UI design runs only when the ticket changes a user interface. A backend or API change does not get a UI. Then the API, when an API or data contract changes. Then the development plan. Close it only when the development plan is approved, then move the main ticket to Development.
5. Open a Development sub-task only after that development plan is approved. Check out the development base branch and create a work branch whose name contains the ticket id, then delegate development. Decide which profiles must approve the implementation. Close it only when every one of them has approved, then move the main ticket to QA-Testing.
6. Open a QA-Testing sub-task. Decide which profiles must approve the report. Log that decision there. Close it only when every required profile has approved.
7. Deployment is optional. Its plan decides the branch for dev, stage, and prod, whether the change is merged, squashed, or rebased, whether a tag is required, and how conflicts keep the new feature and existing features working. The plan, outcome, skip, and rejection comments go on the Deployment sub-task. Close it only after every required role has approved the outcome or the skip. The verified comment goes on the main ticket, and that ticket's status becomes Monitoring.

## Specialists

The manager picks the specialist for the stage, then a model from `models.available` in config, and comments the model and why on that stage's sub-task before launch. Setup fetches that catalog from the agent platform. Planning and design use a mid-tier model. Development uses a fast model, or a high-tier model only for a complex change. QA and deployment use a fast model, otherwise mid. Agent files do not name a model. The manager may skip design. It may not do the specialist's work itself.

## Files

- Stage files: `docs/sdlc/<ticket-id>/planning.md`, `design.md`, `development.md`, `testing.md`, `deployment.md`
- Open tickets: `.ai-sdlc/tickets/<ticket-id>.json`. `active.json` is the one this message is about.
- Procedure: `.cursor/skills/ai-sdlc/SKILL.md`

No secrets in tickets, specs, or comments. In Monitoring, ask for the localhost link and how to sign in, open that link in the browser, and test the feature. Do not save the sign-in secret. Create, comment, and set status through the tool for the configured platform. When a stage returns, the ticket description gets only that stage's assumptions and decisions, each with one example of its effect. The full stage markdown is attached to the stage sub-task. A stage change sets the main ticket to Planning, Designing, Development, QA-Testing, Deployment, or Monitoring. A rejection leaves the status where it is.
