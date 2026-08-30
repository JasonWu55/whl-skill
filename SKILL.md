---
name: whl
description: "Three-mode agentic workflow (plan → implement → review) that orchestrates multiple subagents. Use when the user invokes /whl or asks to plan/implement/review a feature with deep research and multi-agent delegation. plan mode: deep-research via subagents, ask clarifying questions, write a plan to .whl/plan/ and split tasks. implement mode: delegate subagents to build the plan, then auto-enter review. review mode: delegate codex (codex plugin) or a review subagent for full test+review, fix bugs and re-review, use chrome devtools for frontend. Always reads/initializes the codegraph MCP index for code intelligence, uses context7 MCP for latest package usage, and ui-ux-pro-max + heroui-react MCP + magicuidesign-mcp for frontend."
---

# whl — Plan / Implement / Review workflow

A staged, multi-agent workflow. The user runs it in one of three modes. Always
run **Session start** first, then detect the mode and follow that mode's reference
file.

## Session start (run FIRST, every session, every mode)

A session may be a brand-new start OR a continuation of earlier work. Before doing
anything else, reconstruct context:

1. **Codegraph — read first; initialize if missing.** Codegraph is a SQLite
   knowledge graph of every symbol/edge/file in the workspace, queried via the
   codegraph MCP. Use it to understand the codebase before planning or editing.
   - Check it's available: call `codegraph_status` (pass
     `projectPath: <project root>` if the server can't detect the workspace).
   - **If there is no `.codegraph/` index**, initialize it before proceeding — run
     `codegraph init -i` in the project root (the `-i`/`--index` flag also builds
     the initial graph). If the `codegraph` CLI isn't installed, tell the user to
     install it (`npm i -g @colbymchenry/codegraph`, then `codegraph install` to
     wire up the MCP server) and offer to run init once it's available.
   - Once indexed, orient yourself with `codegraph_explore` (the primary tool — one
     call returns the verbatim source of relevant symbols). The file watcher
     auto-syncs edits, so the index stays current as you work.

2. **Read `.whl/` state to learn what's done vs undone.** Read `.whl/plan/`,
   every file in `.whl/subagent/`, and `.whl/review/`. These tell you which tasks
   are pending / in_progress / done / blocked so you resume instead of redoing
   work. Sync the picture into the task tools (`TaskCreate`/`TaskUpdate`).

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

1. **Codegraph for code intelligence (main agent AND subagents).** Whenever you —
   or any subagent — need to understand existing code (how something works, where a
   symbol is, callers/callees, blast radius of a change), query the codegraph MCP
   instead of grepping/reading blindly:
   - `codegraph_explore` — primary; almost any "how/where/what" question in one call
   - `codegraph_search` — locate a symbol by name
   - `codegraph_callers` / `codegraph_callees` / `codegraph_impact` — call flow and
     change impact (use `codegraph_impact` before refactors)
   - `codegraph_node` — one symbol's full source / all overloads
   - `codegraph_files` — indexed file structure
   Pass `projectPath` when the server can't auto-detect the workspace. **Every
   subagent prompt must tell the agent it can (and should) read the codegraph when
   it doesn't know something.** If the index is missing, initialize it first (see
   Session start).

2. **Latest package usage via context7.** Before writing or planning any code that
   touches a library, framework, SDK, or CLI tool, call the context7 MCP
   (`resolve-library-id` then `query-docs`) to confirm current API/usage. Do not
   rely on memory for library specifics. Pass this instruction down to every
   subagent you delegate.

3. **Frontend work — HARD GATE, not a suggestion.** No UI code may be written
   (by you or any subagent) until ALL of these have actually been called in
   that agent's session:
   - the `ui-ux-pro-max` skill (design intelligence: styles, palettes,
     typography, UX guidelines, stack-specific guidance), and
   - the **heroui-react MCP** for base UI components (forms, buttons, modals,
     tables, …): `list_components` first to confirm what exists in v3, then
     `get_component_docs` for each component used (HeroUI v3 Beta — compound
     patterns like `Card.Header`, Tailwind v4, no Provider), and
   - the **magicuidesign-mcp** for animated/marketing/visual-flair components:
     `searchRegistryItems` (or `listRegistryItems`) to find candidates, then
     `getRegistryItem` with `includeSource`/`includeExamples` for the actual
     code — before hand-rolling any such component.

   Enforcement:
   - Every frontend subagent prompt must list these calls as explicit
     numbered first steps and require the agent to state in its report which
     HeroUI components / Magic UI registry items / ui-ux-pro-max guidance it
     used (or why none applied).
   - When a frontend subagent returns without evidence of these calls, treat the
     task as not done — re-delegate with the requirement restated.

4. **Workspace.** All workflow artifacts live under `.whl/` in the project root:
   - `.whl/plan/` — plan documents and the task breakdown
   - `.whl/subagent/` — one markdown guide+progress file per delegated subagent
     (cross-session memory; a new session reads these to resume)
   - `.whl/review/` — review reports and findings
   Create these directories as needed.

5. **Unique, resumable task names.** A new session or subagent must be able to read
   `.whl/` and instantly tell what is done vs undone. So every task gets a **unique,
   stable name** — a kebab-case slug that never collides with another task (e.g.
   `02-auth-jwt-refresh`, not just `auth`). Use the same unique name everywhere it
   appears: the `.whl/subagent/<NN>-<slug>.md` filename, the `tasks.md` entry, and
   the `TaskCreate` subject. Each task carries an explicit **Status**
   (pending | in_progress | done | blocked) so progress is unambiguous across
   sessions. Never reuse a completed task's name for new work.

6. **Multi-agent delegation — maximize fan-out.** Use the `Agent` tool to fan out
   work; parallel delegation is the default, serial work the exception. Rules:
   - **Never do serially what can be split.** If a task has independent pieces,
     split it and delegate each piece as its own subagent.
   - **Launch every currently-unblocked agent in ONE message** (multiple `Agent`
     calls per message) so they all run concurrently. As agents finish and unblock
     dependents, immediately launch the next wave — again all at once.
   - **Do research/reading via subagents too**, not just implementation: anything
     that is "go find out X" and doesn't need your full context is a delegation
     candidate. Keep only synthesis, user interaction, and integration in the main
     agent.
   - Give each agent a tightly-scoped prompt, the relevant files, and the shared
     rules above (codegraph access, context7, frontend skills). When agents mutate
     files in parallel, isolate them (distinct files or `isolation: "worktree"`).

7. **Faithful reporting.** Report what actually happened — failing tests, skipped
   steps, unverified assumptions. Don't claim done until verified.
