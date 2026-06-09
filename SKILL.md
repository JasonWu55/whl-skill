---
name: whl
description: "Three-mode agentic workflow (plan → implement → review) that orchestrates multiple subagents. Use when the user invokes /whl or asks to plan/implement/review a feature with deep research and multi-agent delegation. plan mode: deep-research via subagents, ask clarifying questions, write a plan to .whl/plan/ and split tasks. implement mode: delegate subagents to build the plan, then auto-enter review. review mode: delegate codex (codex plugin) or a review subagent for full test+review, fix bugs and re-review, use chrome devtools for frontend. Always uses context7 MCP for latest package usage, and ui-ux-pro-max + magic MCP for frontend."
---

# whl — Plan / Implement / Review workflow

A staged, multi-agent workflow. The user runs it in one of three modes. Always
detect the mode first, then follow that mode's reference file.

## Mode detection

Pick the mode from how the skill was invoked:

- `/whl plan <goal>` or "plan ..." / no mode given with a fresh goal → **plan**
- `/whl implement` or "implement ..." / a plan already exists in `.whl/plan/` → **implement**
- `/whl review` or "review ..." → **review**

If the mode is ambiguous, ask the user which mode they want before proceeding.
The natural progression is **plan → implement → review**, and each mode hands off
to the next automatically (implement auto-enters review; plan guides the user to
implement).

## Reference files — read the one for the active mode

- **plan** → read `modes/plan.md`
- **implement** → read `modes/implement.md`
- **review** → read `modes/review.md`

Read shared rules below in every mode.

## Shared rules (all modes)

1. **Latest package usage via context7.** Before writing or planning any code that
   touches a library, framework, SDK, or CLI tool, call the context7 MCP
   (`resolve-library-id` then `query-docs`) to confirm current API/usage. Do not
   rely on memory for library specifics. Pass this instruction down to every
   subagent you delegate.

2. **Frontend work.** If the task involves any frontend/UI, you (and your
   subagents) must:
   - Invoke the `ui-ux-pro-max` skill for design intelligence (styles, palettes,
     typography, UX guidelines, stack-specific guidance).
   - Use the **magic MCP** (`21st_magic_component_builder` /
     `21st_magic_component_inspiration` / `logo_search`) to find component
     templates and styling before hand-rolling components.

3. **Workspace.** All workflow artifacts live under `.whl/` in the project root:
   - `.whl/plan/` — plan documents and the task breakdown
   - `.whl/subagent/` — one markdown guide+progress file per delegated subagent
     (cross-session memory; a new session reads these to resume)
   - `.whl/review/` — review reports and findings
   Create these directories as needed.

4. **Multi-agent delegation.** Use the `Agent` tool to fan out work. Launch
   independent agents in a single message so they run concurrently. Give each
   agent a tightly-scoped prompt, the relevant files, and the shared rules above.
   When agents mutate files in parallel, isolate them (e.g. distinct files or
   `isolation: "worktree"`).

5. **Faithful reporting.** Report what actually happened — failing tests, skipped
   steps, unverified assumptions. Don't claim done until verified.
