Save audit logs in:
`docs/logs/audit_logs/`

File Naming convention: `[YYYY-MM-DD]_AUDIT_[ModuleOrScope]_[ShortDescription].md`

# Audit Log: [Module / Scope] - [Short Description]

**Date and Time:** YYYY-MM-DD HH:MM  
**Auditor (Developer Agent):** [Current AI Model Name]  
**Moderator:** Alex  
**Audit Type:** [Code Quality / Architecture / Security & Firebase / Design Fidelity / Documentation / Full Phase Audit]  
**Status:** [Passed / Action Required / Blocked]

---

## 1. Scope & References

**Scope Audited:**

- [Directories, modules, or docs inspected]

**References Checked:**

- [Relevant plan section, if available (`docs/plans/<WEB_TO_FLUTTER_PLAN>.md`)]
- [Relevant logs in `docs/logs/`]
- [Read-only web designs in `ongoing-aquapasar-design/design/`]

---

## 2. Checks Summary

| Check | Result | Notes |
|---|---|---|
| Architecture & code boundaries | PASS / WARN / FAIL | |
| Design fidelity (Grower / Buyer flows) | PASS / WARN / FAIL | |
| Firebase Auth / Firestore security & ownership | PASS / WARN / FAIL / N/A | |
| Protected files untouched | PASS / FAIL | |
| Read-only design artifacts untouched | PASS / FAIL | |
| Documentation & logs foldering (`docs/` / `docs/logs/`) | PASS / WARN / FAIL | |

---

## 3. Findings

### [AUD-01] [Short Title]

- **Severity:** Critical / High / Medium / Low / Info
- **Category:** Architecture / Security / Data / UI / Performance / Documentation / Hygiene
- **Location:** [File path or folder]

**Observation:**

[What was found]

**Risk / Impact:**

[Why it matters]

**Recommended Action:**

[Concrete next step]

---

## 4. Summary & Next Steps

- **Overall Assessment:** [Concise summary]
- **Required Moderator Decisions:** [List any approvals/clarifications needed]
- **Follow-Up Action:** [None / Create fix log / Update docs / Re-audit after fixes]
