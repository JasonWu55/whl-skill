# whl — IMPLEMENT mode

Goal: build the plan in `.whl/plan/` (or the user's direct request) using delegated
subagents, then automatically enter review mode.

> Run **Session start** from `SKILL.md` first (read/init codegraph, read `.whl/`
> state). Then proceed.

## Steps

### 1. Load the plan / resume state
Read `.whl/plan/<slug>.md` and `.whl/plan/tasks.md`. **Then read every file in
`.whl/subagent/`** — these capture cross-session progress (unique task name + status
+ progress log + outcome per subagent). Match each subagent file to its `tasks.md`
entry by the shared **unique task name** to see what is already done, in progress, or
blocked, so a fresh session resumes instead of redoing work. Also query the
**codegraph MCP** (`codegraph_explore`) to ground yourself in the current state of
the code before editing. If no plan exists and the user gave a direct request, treat
the request as the spec (consider a quick research pass first, per the shared rules).
Sync tasks into `TaskCreate`/`TaskUpdate` to match the subagent files.

### 2. Confirm latest package usage
Before coding anything that touches a library/framework/SDK/CLI, use **context7
MCP** (`resolve-library-id` → `query-docs`) to confirm current API/usage. Pass this
requirement to every implementing subagent.

### 3. Frontend prep (if UI involved) — hard gate
Do NOT write or delegate any UI code until you have invoked `ui-ux-pro-max` AND
queried the **magic MCP** (`21st_magic_component_inspiration` /
`21st_magic_component_builder`) for component templates and styling.
Frontend subagents are under the same gate (see step 4).

### 4. Delegate implementation (fan-out)
Use the `Agent` tool to assign tasks to subagents:

- Launch **independent** tasks concurrently (multiple `Agent` calls in one message).
- Respect task dependencies — don't start a task until its blockers are done.
- For tasks that edit overlapping files in parallel, isolate them
  (`isolation: "worktree"`) or serialize them to avoid conflicts.

**Per-subagent progress file (required).** For every subagent you delegate, create a
file BEFORE launching it at `.whl/subagent/<NN>-<slug>.md`, where `<NN>-<slug>` is the
task's **unique name** from `tasks.md` (zero-padded order, e.g. `01-auth-api.md`).
These files are cross-session memory: a new session reads all of `.whl/subagent/` to
know what is in progress, done, and remaining — so keep them **lean**. No code
snippets, no copied file contents, no restating the plan; only the pointers a future
session needs. Use this exact skeleton, a few lines per section:

```markdown
# <NN>-<slug>

- Status: pending | in_progress | done | blocked
- Depends on: <unique names, or none>

## Goal
<1–2 lines: what "done" means>

## Progress
- <terse line per step>

## Outcome
<2–4 lines when done/blocked: what changed (paths only), how verified, follow-ups>
```

Reference files by path; never paste their contents. Task spec and any
library/codegraph findings go in the agent's **prompt**, not in this file.

The agent's prompt MUST include: the task's unique name, the task spec, relevant
files, and the shared rules —
- **codegraph access**: tell the agent it can and should query the codegraph MCP
  (`codegraph_explore` etc.) whenever it doesn't understand existing code;
- **context7** for any library/framework usage;
- **for any UI task: ui-ux-pro-max + magic MCP as mandatory numbered first steps**
  — the agent must call both BEFORE writing UI code and must state in its report
  which magic components / design guidance it used (or why none applied); a
  frontend agent returning without this evidence is re-delegated, not accepted;
- explicit success criteria;
- **and an instruction to keep its `.whl/subagent/<NN>-<slug>.md` file updated, lean
  and code-free** — set `Status: in_progress` at start, append terse lines to
  `Progress` as it works, and fill `Outcome` + set `Status: done` (or `blocked` with
  the reason) before returning. No code or pasted file contents in the file.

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
