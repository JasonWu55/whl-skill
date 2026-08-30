# whl — REVIEW mode

Goal: fully test and review the implementation, fix any bugs found, and re-review
until clean. Frontend changes get exercised in a real browser.

> Run **Session start** from `SKILL.md` first (read/init codegraph, read `.whl/`
> state). Then proceed.

## Steps

### 1. Choose reviewers and delegate
Run an independent review by delegating — do not just self-review. **Launch at least
two reviewers, in parallel (one message)** — e.g. codex AND a review subagent, or
multiple review subagents each owning one dimension (correctness, security,
plan-adherence). Steps 1–3 are independent: kick off the reviewers, the test pass,
and the frontend browser pass concurrently (tests/frontend can themselves be
delegated to subagents) instead of running them one after another. Reviewer options:

- **Codex subagent (preferred for code review):** invoke the codex plugin via the
  `codex:rescue` skill (or the `codex:codex-rescue` agent) to get a second,
  independent review/diagnosis pass over the diff.
- **Review subagent:** delegate a `code-reviewer` / `general-purpose` agent (or run
  the `/code-review` skill) focused on correctness, edge cases, security, and
  adherence to the plan's success criteria.

Launch independent reviewers concurrently. Give each the diff/changed files, the
plan's success criteria, and the shared rules (they may query the **codegraph MCP**
to understand surrounding code and use `codegraph_impact` to gauge blast radius).

### 2. Full test pass
Run the project's tests, build, typecheck, and lint. Add or run targeted tests for
the new behavior. Capture real output — never claim green without running.

### 3. Frontend review (if UI involved)
Use the **chrome-devtools MCP** to drive the app in a real browser:
- Navigate to the affected pages, take snapshots/screenshots.
- Exercise the new UI (clicks, forms), check console + network for errors.
- Verify against `ui-ux-pro-max` guidelines (accessibility, responsive, states).
Optionally run a Lighthouse/performance pass.

### 4. Fix bugs, then re-review
If reviewers or tests surface bugs:
- Fix them (delegate to implement-style subagents for non-trivial fixes — one
  subagent per independent bug, launched in parallel in one message; keep their
  `.whl/subagent/<NN>-<slug>.md` progress files updated; use codegraph MCP to locate
  the code, context7 MCP for library usage, and ui-ux-pro-max + heroui-react MCP +
  magicuidesign-mcp for frontend fixes).
- **Loop back to step 1/2** and review again. Repeat until tests pass and reviewers
  report no outstanding issues.

### 5. Report
Write a concise review report to `.whl/review/<slug>.md`: what was tested, results,
bugs found and fixed, residual risks, and confirmation that success criteria are
met. Summarize the outcome to the user faithfully.

### 6. Tell the user how to run / deploy (always)
Once implement + review are complete, **always finish by telling the user how to
start or deploy** what was built — don't just say "done." Derive the real commands
from the repo (`package.json` scripts, Makefile, Dockerfile/compose, CI config, env
vars, ports). Give them, concisely:
- **Run locally**: exact install + start commands, any required env/config, the URL
  or entrypoint.
- **Deploy** (if applicable): the build command and the deploy path the project uses
  (e.g. Docker build/push, a relevant project skill such as `bell-docker-push`, the
  platform's deploy command). Note any secrets/env that must be set first.
- Anything the user must do manually (migrations, seeding, credentials).
If something can't be determined from the repo, say so instead of guessing.
