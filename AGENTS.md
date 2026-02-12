# Truth Lens AI - Agent Context

**Last Updated:** Feb 12, 2026
**Total Tasks Completed:** 0/77

---

## Project Info

- **Project Root:** /Users/ralph/Projects/truth-lens-ai
- **Python Version:** 3.12
- **Package Manager:** uv
- **Test Command:** `pytest tests/ -v`
- **Type Check Command:** `mypy src/ && pyright src/`
- **Lint Command:** `ruff check src/ && ruff format src/`
- **Run API Server:** `uvicorn src.api.main:app --reload`
- **Run Telegram Bot:** `python -m src.telegram.bot`

---

## Architecture Overview

### High-Level Flow

```
User (Telegram forward)
    ↓
Telegram Bot (python-telegram-bot)
    ↓
FastAPI POST /investigate
    ↓
AgentOrchestrator
    ↓
┌─────────────────────────────────────┐
│  LAYER 1: Intake Agent (Opus 4.6)  │
│  "The Desk Editor"                  │
│  - Classify claim type              │
│  - Extract sub-claims               │
│  - Set investigation parameters     │
│  Output: ResearchBrief (JSON)       │
│  Thinking Budget: 15K tokens        │
│  Tools: None (pure reasoning)       │
└────────────┬────────────────────────┘
             ↓
┌─────────────────────────────────────┐
│  LAYER 2a: PARALLEL Investigators   │
│  (2 Subagents, Opus 4.5 each)      │
│                                     │
│  ┌──────────────┐  ┌──────────────┐│
│  │ Source Tracer│  │Domain Expert ││
│  │ (Opus 4.5)   │  │ (Opus 4.5)   ││
│  └──────┬───────┘  └──────┬───────┘│
│         │                 │         │
│         │  asyncio.gather │         │
│         └─────────┬───────┘         │
│                   ▼                 │
│         ┌──────────────────┐        │
│         │ DEVIL'S ADVOCATE │        │
│         │  (runs AFTER)    │        │
│         │  (Opus 4.5)      │        │
│         └─────────┬────────┘        │
└───────────────────┼─────────────────┘
                    │ All Findings (JSON)
                    ↓
┌─────────────────────────────────────┐
│  LAYER 3: Debate Agent (Opus 4.6)  │
│  "The Editorial Meeting"            │
│  - Identify contradictions          │
│  - Resolve disagreements            │
│  - Flag uncertainty                 │
│  - Produce preliminary verdict      │
│  Thinking Budget: 12K tokens        │
│  Tools: None (synthesis only)       │
└────────────┬────────────────────────┘
             │ Preliminary Verdict
             ↓
┌─────────────────────────────────────┐
│  LAYER 4: Verdict Agent (Opus 4.6) │
│  "The Senior Editor"                │
│  - Final verdict + confidence       │
│  - Citation verification            │
│  - User-readable summary            │
│  - Format for Telegram/web          │
│  Thinking Budget: 5K tokens         │
│  Tools: None (formatting only)      │
└─────────────────────────────────────┘
             ↓
Store in SQLite + Reply to User
```

### Module Map

| Module | Purpose | Key Files |
|--------|---------|-----------|
| `src/agents/` | Multi-agent system | `intake.py`, `source_tracer.py`, `domain_expert.py`, `devils_advocate.py`, `debate.py`, `verdict.py` |
| `src/tools/` | Agent tools | `investigate_web.py`, `verify_source.py`, `cross_reference.py` |
| `src/orchestrator/` | Pipeline coordination | `orchestrator.py`, `state.py` |
| `src/models/` | Pydantic schemas | `research_brief.py`, `agent_report.py`, `verdict.py` |
| `src/db/` | Database layer | `connection.py`, `investigation_repo.py` |
| `src/telegram/` | Bot integration | `bot.py`, `handlers.py` |
| `src/api/` | FastAPI endpoints | `main.py`, `routes.py` |
| `src/config/` | Configuration | `settings.py`, `logging.py` |

### Data Flow

1. **User → Telegram Bot** - Forwards suspicious message
2. **Bot → FastAPI** - POST /investigate with message text
3. **Orchestrator → Intake Agent** - Classify + extract claims
4. **Intake → Investigators** - ResearchBrief with investigation plan
5. **Investigators (parallel) → Findings** - Source Tracer + Domain Expert run simultaneously via `asyncio.gather()`
6. **Investigators → Devil's Advocate** - AgentReports passed to DA (runs sequentially after parallel agents)
7. **All → Debate Agent** - Synthesize contradictions from all 3 investigation reports
8. **Debate → Verdict Agent** - Preliminary verdict → final verdict
9. **Verdict → SQLite + Telegram** - Store investigation + reply with verdict

---

## Coding Standards

### SOLID Principles

- **Single Responsibility** - Each agent has one role (e.g., Source Tracer only tracks origins)
- **Open/Closed** - Use Protocols for extension (e.g., `InvestigatorAgent` protocol)
- **Liskov Substitution** - All agents implement same interface, can be used interchangeably
- **Interface Segregation** - Separate interfaces for tools vs agents
- **Dependency Injection** - Constructor injection, no concrete imports in business logic

### File Organization

- **Max 400 lines per file** - Strict enforcement
- **If approaching limit:** Extract classes/functions into separate modules
- **Naming conventions:**
  - Files: `snake_case.py`
  - Classes: `PascalCase`
  - Functions: `snake_case`
  - Constants: `UPPER_SNAKE_CASE`

### Type Safety

- **Type hints required** on all function signatures (params + return)
- **Use Python 3.12 features:**
  - Type parameters: `class AgentReport[T]:`
  - Override decorator: `@override` for clarity
  - Union types: `str | None` (not `Optional[str]`)
  - List types: `list[str]` (not `List[str]`)
- **No bare `Any`** without justification comment
- **Both mypy and pyright must pass**

### Pydantic Models

- **Use Pydantic v2** (not v1)
- **Enable strict validation:** `model_config = {"strict": True}`
- **Use Field() constraints:**
  ```python
  from pydantic import BaseModel, Field

  class AgentReport(BaseModel):
      model_config = {"strict": True}

      confidence_score: float = Field(ge=0.0, le=1.0)
      key_findings: list[str] = Field(min_length=1, max_length=10)
  ```

### Logging

- **Use loguru** (not print, not structlog)
- **Structured logging:**
  ```python
  from loguru import logger

  logger.info("agent_completed", agent="source_tracer", duration_ms=1234)
  logger.bind(investigation_id="abc123").info("Starting investigation")
  ```
- **No print() statements anywhere**

### Testing

- **TDD mandatory:** Red → Green → Refactor
- **Test file structure mirrors src/:**
  - `src/agents/source_tracer.py` → `tests/unit/agents/test_source_tracer.py`
- **Use pytest markers:**
  - `@pytest.mark.unit` - Fast, no external deps
  - `@pytest.mark.integration` - Hits real APIs/DB
  - `@pytest.mark.slow` - Skip in CI with `-m 'not slow'`

---

## Conventions

### Agent System Prompts

- **Structure:** Mission → Persona → Constraints → Capabilities → Examples
- **Thinking budgets:**
  - Intake: 15,000 tokens (extended thinking for planning)
  - Debate: 12,000 tokens (synthesis reasoning)
  - Investigators: 10,000 tokens (search + analyze)
  - Verdict: 5,000 tokens (formatting, less reasoning)

### Async Patterns

- **All agents are async:** `async def investigate()`
- **Parallel execution:** `asyncio.gather(task1, task2)`
- **Sequential execution:** `await task1; await task2`
- **Error handling:** `asyncio.gather(*tasks, return_exceptions=True)`

### Tool Definitions

- **Return structured JSON** (not raw HTML)
- **Clear descriptions** (serve as "onboarding docs")
- **Include error states** in schema
- **Async-first**

---

## Gotchas

*This section grows as Claude implements tasks. Initially empty.*

**Format:**
```markdown
- **Issue:** [Description of problem encountered]
  **Solution:** [How it was resolved]
  **Task:** [Task number where discovered]
  **Date:** [Date encountered]
```

---

## Decisions Log

*This section grows as Claude makes design decisions. Initialize with key decisions from spec.*

### Initial Decisions (from HACKATHON_FINAL_SPEC.md)

- **Decision:** Use Raw Anthropic SDK (not Agent SDK)
  **Rationale:** Agent SDK is for computer-use tools. Our agents need web-search tools. Raw SDK gives control over thinking budgets and model selection per agent.
  **Date:** Feb 12
  **Source:** HACKATHON_FINAL_SPEC.md Section 2.2

- **Decision:** Python 3.12 with uv package manager
  **Rationale:** Type parameter syntax, @override decorator, 10-100x faster installs than pip/poetry. Python 3.13 too new (library compatibility risk).
  **Date:** Feb 12
  **Source:** PRE_BUILD_STEP.md modern tooling updates

- **Decision:** Sequential Devil's Advocate (not parallel)
  **Rationale:** Needs to see prior findings to construct informed counter-argument. Adds 15-20s latency but dramatically improves accuracy on hard cases. When DA says "I tried and failed to argue against this," that's highest confidence signal.
  **Date:** Feb 12
  **Source:** HACKATHON_FINAL_SPEC.md Section 3.6

- **Decision:** Separate Debate and Verdict layers
  **Rationale:** Debate = reasoning (high thinking budget 12K). Verdict = communication (low thinking budget 5K). Separating prevents verbose outputs.
  **Date:** Feb 12
  **Source:** HACKATHON_FINAL_SPEC.md Section 3.6

- **Decision:** Use loguru instead of structlog
  **Rationale:** Zero config, better async support, automatic exception tracing with variable dumps. Simpler API for agent orchestration debugging.
  **Date:** Feb 12
  **Source:** PRE_BUILD_STEP.md modern tooling updates

- **Decision:** mypy + pyright (not just mypy)
  **Rationale:** Complementary coverage - pyright catches async issues (critical for parallel agents), mypy catches protocol issues.
  **Date:** Feb 12
  **Source:** PRE_BUILD_STEP.md modern tooling updates

- **Decision:** Cut Forensic Analyst agent (from 6-layer to 5-layer)
  **Rationale:** Role overlap with Source Tracer (both analyze propagation). Saves 3-4 hours implementation time. 2 investigators + DA = sufficient coverage.
  **Date:** Feb 12
  **Source:** HACKATHON_FINAL_SPEC.md Section 5

- **Decision:** Python + FastAPI over TypeScript + grammy
  **Rationale:** FastAPI auto-generated `/docs` Swagger UI = demo killer feature (zero code). Superior ecosystem for fact-checking (trafilatura, fuzzywuzzy, dateutil).
  **Date:** Feb 12
  **Source:** HACKATHON_FINAL_SPEC.md Section 2

- **Decision:** SQLite (not PostgreSQL/Redis)
  **Rationale:** Simple, file-based, no external dependencies. Good enough for hackathon demo. Can migrate to PostgreSQL post-hackathon if needed.
  **Date:** Feb 12
  **Source:** HACKATHON_FINAL_SPEC.md Section 2

- **Decision:** Long polling (not webhooks) for Telegram bot
  **Rationale:** Simpler for MVP, works locally without ngrok/deployment. Webhooks can be added post-hackathon.
  **Date:** Feb 12
  **Source:** HACKATHON_FINAL_SPEC.md Section 8

**Format for new decisions:**
```markdown
- **Decision:** [What was decided]
  **Rationale:** [Why]
  **Date:** [Date]
  **Task:** [Task number]
  **Alternatives Considered:** [If applicable]
```
