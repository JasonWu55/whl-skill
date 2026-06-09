# whl Skill

`whl` is a three-mode agentic workflow skill for Codex-style coding agents. It
turns larger engineering requests into a structured flow:

1. Plan the work with research and task splitting.
2. Implement the plan with delegated subagents.
3. Review, test, fix issues, and re-review until clean.

The runtime instructions live in [`SKILL.md`](SKILL.md). The mode-specific
playbooks live under [`modes/`](modes/).

## What It Does

- Detects whether the user wants `plan`, `implement`, or `review` mode.
- Uses `.whl/` as the project-local workspace for plans, subagent notes, and
  review reports.
- Requires current package/API usage checks through Context7 before planning or
  writing code that touches libraries, frameworks, SDKs, CLIs, or cloud services.
- Requires frontend work to use UI/design guidance and component inspiration
  before hand-rolling interface code.
- Pushes implementation through an independent review and test loop instead of
  stopping after code changes.

## Modes

### Plan

Use for fresh or ambiguous goals:

```text
/whl plan <goal>
```

Plan mode researches the codebase and relevant APIs, asks only necessary
clarifying questions, then writes:

- `.whl/plan/<slug>.md`
- `.whl/plan/tasks.md`

It stops after the plan is ready and directs the user to implementation mode.

### Implement

Use when a plan exists or when the user directly asks for implementation:

```text
/whl implement
```

Implement mode loads the plan, resumes any existing `.whl/subagent/` progress,
delegates scoped work to subagents, runs sanity checks, and then automatically
enters review mode.

### Review

Use for independent validation of an implementation:

```text
/whl review
```

Review mode delegates an independent review, runs tests/build/lint as applicable,
uses browser tooling for frontend changes, fixes discovered issues, and writes a
review report under `.whl/review/`.

## Repository Layout

```text
.
+-- SKILL.md
`-- modes
    |-- implement.md
    |-- plan.md
    `-- review.md
```

## Installation

### With `npx skills add`

This repository is compatible with the
[open agent skills CLI](https://github.com/vercel-labs/skills).

Verify that the package is discoverable:

```bash
npx --yes skills add JasonWu55/whl-skill --list
```

Install globally for Codex:

```bash
npx --yes skills add JasonWu55/whl-skill -g -a codex -s whl -y --copy
```

Install globally for Claude Code:

```bash
npx --yes skills add JasonWu55/whl-skill -g -a claude-code -s whl -y --copy
```

To opt out of the skills CLI telemetry, prefix the command with
`DISABLE_TELEMETRY=1`.

### Manual Install

Clone this repository into the local skills directory used by your agent, then
reload or restart the agent so it can discover `SKILL.md`.

```bash
git clone git@github.com:JasonWu55/whl-skill.git whl
```

## Notes

- This skill expects MCP/tooling support for subagents, Context7, frontend
  component inspiration, and browser review when those capabilities are relevant.
- It is designed for multi-step engineering work. For simple one-off edits, a
  direct Codex request is usually enough.
