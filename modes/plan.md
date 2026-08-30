# whl — PLAN mode

Goal: turn a user request into a researched, validated, task-split plan written to
`.whl/plan/`, then hand off to implement mode.

> Run **Session start** from `SKILL.md` first (read/init codegraph, read `.whl/`
> state). Then proceed.

## Steps

### 1. Capture the goal
Restate what the user wants in one or two sentences so scope is explicit.

### 2. Deep research via subagents (fan-out)
Delegate subagents in parallel (one `Agent` message, several calls) to research the
problem from independent angles — **minimum 3, typically 4–6**; a non-trivial goal
should never get fewer than 3 research agents. Split each angle further when it's
big (e.g. one codebase agent per subsystem, one library agent per major dependency
instead of one for all). Typical splits:

- **Codebase agent(s)**: map relevant files, existing patterns, conventions,
  integration points, constraints. Tell them to use the **codegraph MCP**
  (`codegraph_explore` first, then `codegraph_search`/`callers`/`callees`/`impact`)
  as the primary way to understand the code — it's the pre-built index, faster and
  cheaper than grep/read loops.
- **Library/API agent(s)**: use **context7 MCP** to pull current usage for every
  library/framework the task will touch. (`resolve-library-id` → `query-docs`.)
- **Approach/research agent(s)**: compare viable implementation approaches and
  trade-offs; for open factual questions use web search or the `deep-research`
  skill.
- **Frontend agent (REQUIRED whenever any UI/frontend is involved)**: the frontend
  must be **designed during planning**, not improvised at implement time. Have this
  agent invoke `ui-ux-pro-max`, use the **heroui-react MCP** (`list_components` →
  `get_component_docs`; `get_theme_variables` for tokens) to pick the base
  components, and the **magicuidesign-mcp** (`searchRegistryItems` →
  `getRegistryItem`) for animated/visual components. It should produce a
  concrete frontend plan: design direction/style, palette, typography/font pairing,
  layout & key components, states, and UX guidelines — so the written plan already
  carries the design decisions for implement mode to follow. The ui-ux-pro-max,
  heroui-react and magicuidesign-mcp calls are a hard gate (SKILL.md shared rule 3):
  the agent's report must name the HeroUI components / Magic UI registry items /
  design guidance it used, and the plan document must
  record them so implement mode reuses the same sources instead of improvising.

Give each agent the shared rules from `SKILL.md` (including: it may read the
codegraph whenever it doesn't know something) and a tight scope. Collect and
synthesize their findings.

### 3. Discuss with the user (don't under-ask)
Plan mode is collaborative — **talk with the user as much as it takes** to get the
plan right rather than guessing. Use `AskUserQuestion` to resolve genuine decisions:
scope boundaries, approach trade-offs, tech/library choices, UX/design direction,
non-obvious constraints. Surface options with their trade-offs and your
recommendation, confirm assumptions, and iterate over several rounds if needed. For
frontend work, walk the user through the proposed design direction (style, palette,
layout) and get their sign-off. Prioritize questions that change the plan, but err
toward discussing more, not less — a fresh session shouldn't inherit ambiguity.

### 4. Additional research if needed
If answers open new unknowns, fan out another round of subagents (again in parallel,
one per unknown) before writing the plan. Loop research ↔ questions until the plan
can be unambiguous.

### 5. Write the plan + split tasks
Create `.whl/plan/` and write:

- `.whl/plan/<slug>.md` — the plan: goal, approach, architecture/key decisions,
  affected files, risks, verification/success criteria, and the chosen library
  usage (cite context7 findings).
- `.whl/plan/tasks.md` — an ordered task breakdown. Each task gets a **unique,
  stable kebab-case name** (e.g. `02-auth-jwt-refresh`) that won't collide with any
  other task — this same name is reused as the `.whl/subagent/<NN>-<slug>.md`
  filename and the `TaskCreate` subject so any session can match them up. Each task:
  unique name, an explicit **Status** (pending to start), what to do, which files,
  dependencies, and how to verify it. Size tasks so they can be delegated to
  individual implement-mode subagents (parallel where independent). Mirror these
  into the `TaskCreate` tool so progress is trackable.

### 6. Hand off to implement
Tell the user the plan is ready at `.whl/plan/` and guide them to run
**implement mode** (`/whl implement`) to build it. Do not start implementing in
plan mode.
