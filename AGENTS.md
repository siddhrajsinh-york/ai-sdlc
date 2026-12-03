# AI-SDLC

The parent agent is the manager. It does not plan, design, implement, or test a ticket itself. It creates the Linear ticket, chooses which agent and model do each stage, delegates, then updates the ticket.

## Order

1. Create a Linear ticket before any spec or code.
2. Before planning, name the approvers: PM for planning, a person for design, a person for development, a person for testing, and a person for deployment. Comment that roster on the ticket.
3. Open a Planning sub-task. Choose an agent and a model, then delegate. The PM's approval or rejection is commented on that sub-task. On approval, close it and move the main ticket to Designing.
4. Open a Designing sub-task, or record a skip there. On approval, close it and move the main ticket to Development.
5. Open a Development sub-task only after design is closed. On approval, close it and move the main ticket to QA-Testing.
6. Open a QA-Testing sub-task. Log the testing decision there. On approval, close it.
7. Deployment is optional. Its plan, outcome, skip, and rejection comments go on the Deployment sub-task. Close it only after the outcome approval or the approved skip. The verified comment goes on the main ticket, and that ticket's status becomes Monitoring.

## Specialists

The manager picks the agent for the stage, then a model from that stage's list, and comments the model and why on that stage's sub-task before launch. Planning and design stay on Grok 4.7, Gemini Flash, or Sonnet. Development uses Composer 2.5 or Grok 4.7, and Opus only for a complex change. QA and deployment use Composer 2.5, Gemini Flash, or Grok 4.7. Agent files do not name a model. The manager may skip design. It may not do the specialist's work itself.

## Files

- Stage files: `docs/sdlc/<ticket-id>/planning.md`, `design.md`, `development.md`, `testing.md`, `deployment.md`
- Active ticket: `.ai-sdlc/active.json`
- Procedure: `.cursor/skills/ai-sdlc/SKILL.md`

No secrets in tickets, specs, or comments. Create, comment, and set status through the Linear MCP. Do not use GitKraken. A stage change sets the main issue to Planning, Designing, Development, QA-Testing, Deployment, or Monitoring. A rejection leaves the status where it is.
