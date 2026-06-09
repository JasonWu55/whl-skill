# whl — REVIEW mode

Goal: fully test and review the implementation, fix any bugs found, and re-review
until clean. Frontend changes get exercised in a real browser.

## Steps

### 1. Choose reviewers and delegate
Run an independent review by delegating — do not just self-review. Use one or both:

- **Codex subagent (preferred for code review):** invoke the codex plugin via the
  `codex:rescue` skill (or the `codex:codex-rescue` agent) to get a second,
  independent review/diagnosis pass over the diff.
- **Review subagent:** delegate a `code-reviewer` / `general-purpose` agent (or run
  the `/code-review` skill) focused on correctness, edge cases, security, and
  adherence to the plan's success criteria.

Launch independent reviewers concurrently. Give each the diff/changed files and the
plan's success criteria.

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
- Fix them (delegate to implement-style subagents for non-trivial fixes; use
  context7 MCP for library usage and ui-ux-pro-max + magic MCP for frontend fixes).
- **Loop back to step 1/2** and review again. Repeat until tests pass and reviewers
  report no outstanding issues.

### 5. Report
Write a concise review report to `.whl/review/<slug>.md`: what was tested, results,
bugs found and fixed, residual risks, and confirmation that success criteria are
met. Summarize the outcome to the user faithfully.
