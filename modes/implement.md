# whl — IMPLEMENT mode

Goal: build the plan in `.whl/plan/` (or the user's direct request) using delegated
subagents, then automatically enter review mode.

## Steps

### 1. Load the plan / resume state
Read `.whl/plan/<slug>.md` and `.whl/plan/tasks.md`. **Then read every file in
`.whl/subagent/`** — these capture cross-session progress (status + progress log +
outcome per subagent). Use them to figure out what is already done, in progress, or
blocked so a fresh session resumes instead of redoing work. If no plan exists and
the user gave a direct request, treat the request as the spec (consider a quick
research pass first, per the shared rules). Sync tasks into `TaskCreate`/`TaskUpdate`
to match the subagent files.

### 2. Confirm latest package usage
Before coding anything that touches a library/framework/SDK/CLI, use **context7
MCP** (`resolve-library-id` → `query-docs`) to confirm current API/usage. Pass this
requirement to every implementing subagent.

### 3. Frontend prep (if UI involved)
Invoke `ui-ux-pro-max` and use the **magic MCP** to obtain component templates and
styling before writing UI code. Ensure frontend subagents do the same.

### 4. Delegate implementation (fan-out)
Use the `Agent` tool to assign tasks to subagents:

- Launch **independent** tasks concurrently (multiple `Agent` calls in one message).
- Respect task dependencies — don't start a task until its blockers are done.
- For tasks that edit overlapping files in parallel, isolate them
  (`isolation: "worktree"`) or serialize them to avoid conflicts.

**Per-subagent progress guide (required).** For every subagent you delegate, create
a markdown guide BEFORE launching it at `.whl/subagent/<NN>-<slug>.md` (zero-padded
order, e.g. `01-auth-api.md`). These files are the cross-session memory: a new
session reads all of `.whl/subagent/` to understand what is in progress, done, and
remaining. The file must contain:

```markdown
# Subagent <NN>: <task title>

- **Status:** pending | in_progress | done | blocked
- **Plan task:** <link/ref into .whl/plan/tasks.md>
- **Depends on:** <other subagent files, or none>

## Objective
<what this subagent must accomplish + success criteria>

## Scope / files
<files this agent may touch>

## Notes for libraries/frontend
<context7 findings; ui-ux-pro-max + magic MCP components if UI>

## Progress log
- <timestamp/step> <what was done>

## Outcome
<filled when done: what changed, how verified, follow-ups/residual risks>
```

The agent's prompt MUST include: the task spec, relevant files, the shared rules
(context7 for libraries, ui-ux-pro-max + magic MCP for frontend), explicit success
criteria, **and an instruction to keep its `.whl/subagent/<NN>-<slug>.md` file
updated** — set `Status` to `in_progress` at start, append to the `Progress log` as
it works, and fill `Outcome` + set `Status: done` (or `blocked` with the reason)
before returning.

Mark tasks `in_progress`/`completed` via `TaskUpdate` as agents finish. After each
agent returns, confirm its `.whl/subagent/` file reflects the real outcome (fix it
yourself if the agent left it stale). Integrate their output and resolve any merge
conflicts.

### 5. Sanity check
Build/typecheck/lint as applicable. Make sure the pieces fit together before
review. Report honestly what passed and what didn't.

### 6. Auto-enter review
When implementation is integrated, automatically proceed to **review mode** — read
`modes/review.md` and run it. Do not wait for the user to ask.
