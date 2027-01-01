# AquaPasar Agent Entry Point

At the start of every session, load and act according to the appropriate custom agent profile in `.github/agents/`, and follow its detailed role guidance:

- **Developer role (default for implementation):** `.github/agents/developer.agent.md` and `.github/agent/developer/agent.md`
- **Tester / QA role (for checkpoints, testing, and audits):** `.github/agents/tester.agent.md` and `.github/agent/tester/agent.md`

## Skills & Templates

- **Skills:** When acting as the tester (or running verification/QA), read and follow the relevant skill files in `.github/agent/tester/skills/`.
- **Documentation templates:** Always use the templates in `.github/agent/templates/` when creating or updating logs (`dev_log_template.md`, `test_log_template.md`, `fix_log_template.md`, `audit_log_template.md`).
- **Active plan:** Follow `docs/plans/WEB_TO_FLUTTER_PLAN.md` (which overrides any Firebase instructions in `.github/agent/developer/agent.md` during the mock-data UI phases).
