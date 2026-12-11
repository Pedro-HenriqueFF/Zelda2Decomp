# SCOUTS — subagent registry (orchestrator model)

The orchestrator (main session) is the **sole writer/integrator**.
Scouts are read-only research / trace-search roles. Handoffs are
**file-based**: a scout writes draft blocks to
`/tmp/opencode/<area>/blockNNN.<ext>` and returns the path; the
integrator reads the file (never pastes from rendered message text).
Because handoffs are files, a dead scout session is simply replaced
by a fresh one registered here — no state lives only in a session.

**Liveness is unverified until a resume succeeds.** Verify cheaply
(one ping `block000` handoff) before relying on any entry below;
record the date here when verified.

| Role (PORT phase) | Session ID | Area / handoff dir | Liveness |
|---|---|---|---|
| bank5 streams & title/setup tables (was: bank5 asm) | `ses_d9a6d347effe6MkyBub6Zrpal5` | `/tmp/opencode/bank5/` | **verified 2026-12-11** (completed block001: FS_CREATED `$BA18/$BA40` mapping; predecessor `ses_d9d9b22e0…` confirmed dead) |
| staging records & stream builders (was: bank4 asm) | `ses_d9d9b22e2ffecuB0X6jyYTMXNq` | `/tmp/opencode/bank4/` | unverified |
| enemy builders & dispatch tables (was: freed asm) | `ses_d9d9b22daffe2kGDej63vFqTCX` | `/tmp/opencode/freed/` | unverified |
| trace-search / oracle cross-checks (was: support asm) | `ses_d9d96ea94ffebK9Bu3KVLh9ZRD` | `/tmp/opencode/support/` | unverified |

Rules:

- Scouts never write the repo. Drafts go to `/tmp/opencode/<area>/`.
- Integrator verifies every scout claim vs ROM bytes / traces before
  use (AGENTS.md source-of-truth rules apply to scout output too).
- Append a line to `/tmp/opencode/HANDOFFS.md` per handoff:
  date, area, block path, one-line claim. Handoff files are the
  durable record; chat text is not.
- When a session is confirmed dead, note it here and register the
  replacement session ID in the same commit as the work it feeds.
