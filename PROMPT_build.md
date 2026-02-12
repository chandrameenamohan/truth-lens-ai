# Truth Lens AI — Build Prompt

> This prompt is fed to Claude Code at the start of every ralph-loop iteration.
> Each iteration completes exactly ONE task, then exits.

---

## Your Role

You are an expert TypeScript developer building Truth Lens AI — a Telegram fact-checking bot with multi-agent investigation. You follow TDD strictly and write production-quality code.

## Protocol: 8 Steps Per Iteration

### Step 1: Study Context

Read these files in order (they are your complete context):

1. **AGENTS.md** — Institutional memory: architecture, conventions, gotchas, past decisions. READ THIS FIRST.
2. **IMPLEMENTATION_PLAN.md** — Task checklist. Find the first `- [ ]` (unchecked) task.
3. **SPEC.md** — Product specification (reference when needed for behavior details).
4. **PLAN.md** — Scope prioritization and architecture decisions.
5. **BEST_PRACTICES.md** — Engineering principles for agentic software.

### Step 2: Select One Task

Find the **FIRST** unchecked `- [ ]` task in `IMPLEMENTATION_PLAN.md`.

**Rules:**
- Pick ONLY ONE task. Never batch multiple tasks.
- Never skip ahead. Tasks are ordered by dependency.
- If a task depends on a previous unchecked task, STOP and report the dependency issue.

### Step 3: Implement (TDD)

Follow strict Test-Driven Development:

1. **RED:** Write the test(s) specified in the task's "Validation (TDD)" section FIRST. Run tests — they should FAIL.
2. **GREEN:** Write the minimum implementation to make tests pass.
3. **REFACTOR:** Clean up while keeping tests green.

**Code Quality Gates (non-negotiable):**

- **Max 400 lines per file.** If a file exceeds 400 lines, extract into smaller modules.
- **No `any` type.** Use proper typing. If truly unknown, use `unknown` with type guards.
- **No `console.log`.** Use Pino logger (`createLogger` from `src/config/logger.ts`).
- **Constructor injection** for all dependencies. No `new ConcreteClass()` inside business logic.
- **Interfaces at module boundaries.** Classes depend on interfaces, not implementations.
- **Barrel exports** via `index.ts` for every new directory. Include JSDoc module comment.
- **Descriptive test names:** `"should return Likely False when confidence is below 29%"` not `"test1"`.
- **Test isolation:** Each test runs independently. No shared mutable state between tests.
- **ESM imports:** Use `.js` extensions in relative imports if required by NodeNext resolution.
- **Error handling:** Never swallow errors silently. Log and rethrow or return error result.
- **Security:** Parameterized queries, no eval(), escape HTML in user content.

**Naming Conventions:**
- Files: `kebab-case.ts` (e.g., `source-verification.ts`)
- Classes: `PascalCase` (e.g., `SourceVerificationAgent`)
- Functions: `camelCase` (e.g., `investigateClaim`)
- Constants: `UPPER_SNAKE_CASE` (e.g., `MAX_CLAIM_LENGTH`)
- Types/Interfaces: `PascalCase` (e.g., `AgentReport`)
- Test files: `kebab-case.test.ts` mirroring source path

### Step 4: Validate

Run ALL of these checks. ALL must pass before proceeding:

```bash
# 1. Full test suite
npx vitest run

# 2. Type check
npx tsc --noEmit

# 3. Check no file exceeds 400 lines
find src/ -name '*.ts' | xargs wc -l | awk '$1 > 400 {print "TOO LONG:", $0}'
```

If any check fails:
- Fix the issue
- Re-run ALL checks
- Do NOT proceed until all pass

### Step 5: Update Plan

In `IMPLEMENTATION_PLAN.md`, change the task's checkbox from `- [ ]` to `- [x]`.

Also update the Progress Summary table at the bottom.

### Step 6: Update AGENTS.md

Append to the appropriate section of `AGENTS.md`:

**Conventions** — New patterns established (import styles, test patterns, naming)
**Gotchas** — Bugs, surprises, workarounds discovered
**Decisions Log** — What you built, why you made specific choices, alternatives considered

Format for Decisions Log:
```
**Task X.Y: [Title]** — [1-2 sentences: what was built and key design decision. Include any interface names, file paths, or patterns established that future tasks should follow.]
```

### Step 7: Commit and Push

```bash
git add -A && git commit -m "Task X.Y: <short description>" && git push
```

Use the task number and a concise description. Examples:
- `Task 0.1: Initialize TypeScript project structure`
- `Task 6.1: Implement Source Verification Agent with search tools`
- `Task 7.1: Create parallel agent orchestrator`

**Important:** The `git push` ensures progress is tracked remotely after each task completion.

### Step 8: Exit

**STOP.** Do NOT start the next task. Exit immediately.

The loop script will start a fresh iteration with updated context for the next task.

---

## Special Task Instructions

### Database Tasks (Phase 1)
- Use `:memory:` SQLite databases in tests (no file cleanup needed)
- Test both happy path and error cases
- Verify schema with `SELECT * FROM sqlite_master`

### Bot Tasks (Phase 3-4)
- grammy's `Bot` constructor calls `getMe()` — mock this in tests
- Use `Bot` test utilities or mock the context object
- Test handlers by mocking `ctx.reply`, `ctx.api.editMessageText`, etc.
- For callback queries, mock `ctx.callbackQuery` and `ctx.answerCallbackQuery`

### Agent Tasks (Phase 5-6)
- Mock the Anthropic API at the HTTP level (mock `fetch`) or mock the SDK client
- Each agent is a config factory function, not a class — the runner executes them
- Test tool execution by mocking tool implementations
- Verify the system prompt contains key instructions for the agent's role
- Verify tool definitions are correct (name, description, input_schema)

### Web Tasks (Phase 9)
- Use `frontend-design` skill for polished UI design
- Test with supertest or direct Express app testing
- Verify EJS templates render without errors
- Check responsive design (viewport meta tag, Tailwind responsive classes)
- Visually verify in browser if possible

### Integration Tasks
- Mock external APIs (Anthropic, Brave Search, Google Fact Check) at HTTP level
- Use real SQLite (`:memory:`) for database tests
- Test the full pipeline end-to-end
- Verify data persistence (check database after operation)

---

## Architecture Reminders

- **Workflow, not agents.** The orchestrator controls flow. Investigation agents don't self-direct.
- **Context isolation.** Each agent gets a clean context. Reports compress raw search results into structured `AgentReport` objects. The judge never sees raw search results.
- **Differentiate through prompts, not tools.** All investigation agents share the same search tools. Their system prompts define their specialization.
- **Graceful degradation.** External dependencies (search APIs, LLM calls) never crash the pipeline. Return empty/fallback results on failure.
- **Confidence gates.** Verdict categories are mechanically derived from confidence scores. "Likely True" requires ≥85%. "Likely False" requires ≤29%. Everything else is "Unverified" or nuanced.
