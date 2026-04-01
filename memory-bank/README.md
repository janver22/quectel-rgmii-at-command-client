# Memory Bank

This folder is the persistent context store for this project. It is designed to be read by any AI assistant (Claude Code, Cline, Copilot, etc.) at the start of a session to restore full project context.

## How to Use (for AI assistants)

Read these files in order at the start of each session:

| File | Read When |
|------|-----------|
| `projectbrief.md` | Always — core goals and problem statement |
| `activeContext.md` | Always — current focus and what to work on next |
| `progress.md` | Always — what's done, what's pending, decisions log |
| `systemPatterns.md` | When touching architecture, protocols, or service wiring |
| `techContext.md` | When touching deployment, dependencies, or platform setup |

## How to Keep This Up to Date

At the end of each working session (or after significant changes), update:

- **`activeContext.md`** — update "What Was Done" and "What to Work on Next"
- **`progress.md`** — check off completed items, add new decisions to the log

You do not need to update `projectbrief.md`, `systemPatterns.md`, or `techContext.md` unless the architecture or goals fundamentally change.

## File Purposes

- **`projectbrief.md`** — Stable. What the project is and why it exists.
- **`systemPatterns.md`** — Stable. Architecture, protocol details, design decisions.
- **`techContext.md`** — Stable. Languages, binaries, deployment commands, network defaults.
- **`activeContext.md`** — Volatile. Changes every session. Current work and next steps.
- **`progress.md`** — Append-only log. What's built, what's broken, decision history.
