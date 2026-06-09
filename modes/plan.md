# whl — PLAN mode

Goal: turn a user request into a researched, validated, task-split plan written to
`.whl/plan/`, then hand off to implement mode.

## Steps

### 1. Capture the goal
Restate what the user wants in one or two sentences so scope is explicit.

### 2. Deep research via subagents (fan-out)
Delegate **multiple** subagents in parallel (one `Agent` message, several calls) to
research the problem from independent angles. Typical splits:

- **Codebase agent(s)** (`Explore` or `general-purpose`): map relevant files,
  existing patterns, conventions, integration points, constraints.
- **Library/API agent(s)**: use **context7 MCP** to pull current usage for every
  library/framework the task will touch. (`resolve-library-id` → `query-docs`.)
- **Approach/research agent(s)**: compare viable implementation approaches and
  trade-offs; for open factual questions use web search or the `deep-research`
  skill.
- **Frontend agent (if UI involved)**: have it invoke `ui-ux-pro-max` and use the
  **magic MCP** to gather component templates, styles, palettes, and UX guidelines.

Give each agent the shared rules from `SKILL.md` and a tight scope. Collect and
synthesize their findings.

### 3. Ask the user clarifying questions
Based on the research, use `AskUserQuestion` to resolve genuine decisions you can't
settle yourself: scope boundaries, approach trade-offs, tech/library choices, UX
direction, non-obvious constraints. Ask only what changes the plan.

### 4. Additional research if needed
If answers open new unknowns, fan out another round of subagents before writing the
plan. Loop research ↔ questions until the plan can be unambiguous.

### 5. Write the plan + split tasks
Create `.whl/plan/` and write:

- `.whl/plan/<slug>.md` — the plan: goal, approach, architecture/key decisions,
  affected files, risks, verification/success criteria, and the chosen library
  usage (cite context7 findings).
- `.whl/plan/tasks.md` — an ordered task breakdown. Each task: a clear subject,
  what to do, which files, dependencies, and how to verify it. Size tasks so they
  can be delegated to individual implement-mode subagents (parallel where
  independent). Mirror these into the `TaskCreate` tool so progress is trackable.

### 6. Hand off to implement
Tell the user the plan is ready at `.whl/plan/` and guide them to run
**implement mode** (`/whl implement`) to build it. Do not start implementing in
plan mode.
