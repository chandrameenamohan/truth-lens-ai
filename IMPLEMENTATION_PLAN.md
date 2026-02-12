# Truth Lens AI - Implementation Plan

**Project:** Multi-agent fact-checking system powered by Claude Opus 4.6
**Timeline:** Feb 12-16, 2026 (4 days)
**Total Tasks:** 77 atomic tasks
**Current Status:** 0/77 completed

---

## Phase 0: Project Scaffolding (8 tasks)

### Task 0.1: Setup Python 3.12 Environment with uv

**Objective:** Initialize Python 3.12 environment using uv package manager.

**Details:**
- Install uv: `curl -LsSf https://astral.sh/uv/install.sh | sh`
- Create .python-version file with "3.12"
- Create virtual environment: `uv venv --python 3.12`
- Activate: `source .venv/bin/activate`

**Validation (TDD):**
- [ ] uv installed: `uv --version` shows 0.5.0+
- [ ] Python 3.12 installed: `python --version` shows 3.12.x
- [ ] Virtual environment active: `which python` points to .venv
- [ ] .python-version file created

**Status:** `[ ]`

---

### Task 0.2: Initialize pyproject.toml with Modern Tooling

**Objective:** Create pyproject.toml with ruff, mypy, pyright, pytest configuration.

**Details:**
- Create pyproject.toml with:
  - [project] - dependencies (fastapi, anthropic, python-telegram-bot, pydantic, httpx, trafilatura, loguru, aiosqlite, pytest)
  - [tool.ruff] - linting + formatting config with ASYNC rules
  - [tool.mypy] - strict type checking (strict = true)
  - [tool.pyright] - complementary type checking (typeCheckingMode = "strict")
  - [tool.pytest.ini_options] - test configuration
  - [tool.coverage] - coverage settings

**Validation (TDD):**
- [ ] pyproject.toml created with all sections
- [ ] ruff config includes ASYNC rules, select = ["E", "F", "I", "ASYNC", "UP", "DTZ"]
- [ ] mypy strict = true
- [ ] pyright typeCheckingMode = "strict"
- [ ] File committed to git

**Status:** `[ ]`

---

### Task 0.3: Install Dependencies via uv

**Objective:** Install all project dependencies using uv.

**Details:**
- Run: `uv pip install -e .`
- Verify all packages installed:
  - fastapi[standard]
  - uvicorn[standard]
  - anthropic
  - python-telegram-bot[job-queue]
  - pydantic>=2.9
  - httpx
  - trafilatura
  - loguru
  - aiosqlite
  - pytest
  - pytest-asyncio
  - pytest-cov

**Validation (TDD):**
- [ ] All imports work: `python -c "import fastapi, anthropic, telegram, pydantic, httpx, trafilatura, loguru, aiosqlite, pytest"`
- [ ] No import errors
- [ ] uv.lock file generated

**Status:** `[ ]`

---

### Task 0.4: Setup Project Directory Structure

**Objective:** Create src/ and tests/ directory structure following best practices.

**Details:**
- Create directories:
  - src/agents/
  - src/tools/
  - src/orchestrator/
  - src/models/
  - src/db/
  - src/telegram/
  - src/api/
  - src/config/
  - tests/unit/agents/
  - tests/unit/tools/
  - tests/unit/orchestrator/
  - tests/integration/agents/
  - tests/integration/api/
  - docs/screenshots/

**Validation (TDD):**
- [ ] All directories created
- [ ] __init__.py files in all src/ subdirectories
- [ ] .gitignore file includes: .venv/, __pycache__/, *.pyc, .pytest_cache/, .coverage, *.db, .env

**Status:** `[ ]`

---

### Task 0.5: Create Environment Configuration

**Objective:** Setup .env file structure and config loading module.

**Details:**
- Create .env.example file with:
  - ANTHROPIC_API_KEY=your_key_here
  - TELEGRAM_BOT_TOKEN=your_token_here
  - DATABASE_PATH=truth_lens.db
  - LOG_LEVEL=INFO
- Create src/config/settings.py with Pydantic BaseSettings
- Load environment variables with type validation

**Validation (TDD):**
- [ ] Test file: tests/unit/config/test_settings.py
- [ ] Settings model validates required fields
- [ ] Missing ANTHROPIC_API_KEY raises validation error
- [ ] .env.example committed to git
- [ ] .env added to .gitignore

**Status:** `[ ]`

---

### Task 0.6: Configure Logging with loguru

**Objective:** Setup structured logging with loguru for all modules.

**Details:**
- Create src/config/logging.py
- Configure loguru with:
  - JSON formatting for structured logs
  - Log rotation (10 MB per file)
  - Log levels from environment variable
  - Async-safe configuration
- Remove default handler, add file + stdout handlers

**Validation (TDD):**
- [ ] Test file: tests/unit/config/test_logging.py
- [ ] Logs write to logs/truth_lens.log
- [ ] JSON format includes: timestamp, level, message, extra fields
- [ ] No print() statements in logging module
- [ ] mypy passes: `mypy src/config/logging.py`

**Status:** `[ ]`

---

### Task 0.7: Initialize Git Repository

**Objective:** Initialize git repo with proper .gitignore and initial commit.

**Details:**
- Run: `git init`
- Create .gitignore with Python-specific entries
- Create initial commit with project structure
- Setup develop branch: `git checkout -b develop`

**Validation (TDD):**
- [ ] Git repo initialized: `.git/` directory exists
- [ ] .gitignore includes: .venv/, *.pyc, __pycache__/, .env, *.db, logs/
- [ ] Initial commit created on develop branch
- [ ] No sensitive files tracked (verify .env not in git)

**Status:** `[ ]`

---

### Task 0.8: Create README.md with Setup Instructions

**Objective:** Write comprehensive README with setup, usage, architecture overview.

**Details:**
- Sections:
  - Project description (2-3 sentences)
  - Prerequisites (Python 3.12, uv)
  - Setup instructions (clone, uv venv, install deps, .env setup)
  - Architecture diagram (5-layer system)
  - Usage (how to run bot, API, tests)
  - Development (quality gates: mypy, pyright, ruff)

**Validation (TDD):**
- [ ] README.md created with all sections
- [ ] Setup instructions are copy-pasteable
- [ ] Architecture diagram matches HACKATHON_FINAL_SPEC.md Section 3.2
- [ ] File committed to git

**Status:** `[ ]`

---

## Phase 1: Database Layer (6 tasks)

### Task 1.1: Create SQLite Connection Module

**Objective:** Implement async SQLite connection manager with aiosqlite.

**Details:**
- File: `src/db/connection.py`
- Class: `DatabaseConnection`
- Methods: `async def connect()`, `async def disconnect()`, context manager support
- WAL mode enabled: `PRAGMA journal_mode=WAL`
- Connection pooling for async operations

**Validation (TDD):**
- [ ] Test file: `tests/unit/db/test_connection.py`
- [ ] Connection opens successfully
- [ ] WAL mode enabled (verify with PRAGMA query)
- [ ] Context manager closes connection properly
- [ ] mypy passes: `mypy src/db/connection.py`
- [ ] File ≤ 400 lines

**Status:** `[ ]`

---

### Task 1.2: Define Database Schema

**Objective:** Create investigations table schema with all required fields.

**Details:**
- File: `src/db/schema.py`
- Table: `investigations`
  - investigation_id TEXT PRIMARY KEY
  - original_message TEXT NOT NULL
  - language TEXT
  - status TEXT
  - research_brief JSON
  - agent_reports JSON (array of reports)
  - debate_result JSON
  - final_verdict JSON
  - created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
  - completed_at TIMESTAMP
- Migration function: `async def create_tables(conn)`

**Validation (TDD):**
- [ ] Test file: `tests/unit/db/test_schema.py`
- [ ] Table creation succeeds
- [ ] Schema includes all fields from HACKATHON_FINAL_SPEC.md Section 4
- [ ] Indexes on investigation_id, created_at
- [ ] mypy passes

**Status:** `[ ]`

---

### Task 1.3: Implement Investigation Repository (Save)

**Objective:** Create repository class for saving investigations to DB.

**Details:**
- File: `src/db/investigation_repo.py`
- Class: `InvestigationRepository`
- Methods:
  - `async def save_investigation(investigation: InvestigationState) -> None`
  - Use Pydantic model serialization for JSON fields
  - Handle duplicate investigation_id (upsert)

**Validation (TDD):**
- [ ] Test file: `tests/unit/db/test_investigation_repo.py`
- [ ] Mock aiosqlite connection
- [ ] save_investigation inserts row
- [ ] Duplicate ID updates existing row
- [ ] mypy passes
- [ ] File ≤ 400 lines

**Status:** `[ ]`

---

### Task 1.4: Implement Investigation Repository (Retrieve)

**Objective:** Add retrieval methods to repository.

**Details:**
- Add methods to `InvestigationRepository`:
  - `async def get_by_id(investigation_id: str) -> InvestigationState | None`
  - `async def list_recent(limit: int = 10) -> list[InvestigationState]`
- Deserialize JSON fields back to Pydantic models

**Validation (TDD):**
- [ ] Test file: `tests/unit/db/test_investigation_repo.py` (extend)
- [ ] get_by_id returns correct investigation
- [ ] get_by_id returns None for missing ID
- [ ] list_recent returns sorted by created_at DESC
- [ ] mypy passes

**Status:** `[ ]`

---

### Task 1.5: Integration Test - Database Operations

**Objective:** Test full database lifecycle with real SQLite file.

**Details:**
- Test file: `tests/integration/db/test_db_integration.py`
- Create test database: `test_truth_lens.db`
- Test sequence:
  1. Create tables
  2. Save investigation
  3. Retrieve investigation
  4. Verify data persistence
  5. Update investigation status
  6. Retrieve updated data
- Cleanup: Delete test DB after test

**Validation (TDD):**
- [ ] @pytest.mark.integration decorator
- [ ] Real SQLite file created during test
- [ ] Data persists across queries
- [ ] JSON serialization/deserialization works
- [ ] Cleanup: test DB deleted after test
- [ ] Test passes: `pytest tests/integration/db/ -v`

**Status:** `[ ]`

---

### Task 1.6: Database Migration Script

**Objective:** Create script to initialize database on first run.

**Details:**
- File: `scripts/init_db.py`
- Load DATABASE_PATH from settings
- Run create_tables migration
- Add logging for migration status
- Idempotent (safe to run multiple times)

**Validation (TDD):**
- [ ] Script runs: `python scripts/init_db.py`
- [ ] Database file created at configured path
- [ ] Tables created with correct schema
- [ ] Running twice doesn't error (idempotent)
- [ ] Logs migration success

**Status:** `[ ]`

---

## Phase 2: Tool Implementations (8 tasks)

### Task 2.1: Implement investigate_web Tool (Brave Search)

**Objective:** Build investigate_web tool with Brave Search API integration.

**Details:**
- File: `src/tools/investigate_web.py`
- Function: `async def investigate_web(query: str, depth: Literal["shallow", "deep"]) -> dict`
- Use httpx for Brave Search API
- Parse search results (title, URL, snippet, date)
- If depth="deep", fetch page content with trafilatura
- Return structured JSON per HACKATHON_FINAL_SPEC.md Section 3.4.1

**Validation (TDD):**
- [ ] Test file: `tests/unit/tools/test_investigate_web.py`
- [ ] Mock httpx responses
- [ ] Test shallow search (no page fetch)
- [ ] Test deep search (with page fetch)
- [ ] Test error handling (API timeout)
- [ ] Returns correct JSON structure
- [ ] mypy passes
- [ ] File ≤ 400 lines

**Status:** `[ ]`

---

### Task 2.2: Implement verify_source Tool

**Objective:** Build verify_source tool for source credibility checking.

**Details:**
- File: `src/tools/verify_source.py`
- Function: `async def verify_source(url: str) -> dict`
- Check URL reachability (HEAD request)
- Extract domain reputation (hardcoded list: .gov, .edu, WHO, UN, etc.)
- Fetch page metadata (title, published date, author)
- Return structured JSON per HACKATHON_FINAL_SPEC.md Section 3.4.2

**Validation (TDD):**
- [ ] Test file: `tests/unit/tools/test_verify_source.py`
- [ ] Mock httpx requests
- [ ] Test official domain detection (.gov, .edu)
- [ ] Test unreachable URL (404)
- [ ] Test HTTPS detection
- [ ] Returns correct JSON structure
- [ ] mypy passes
- [ ] File ≤ 400 lines

**Status:** `[ ]`

---

### Task 2.3: Implement cross_reference_data Tool

**Objective:** Build cross_reference_data tool for corroboration checking.

**Details:**
- File: `src/tools/cross_reference_data.py`
- Function: `async def cross_reference_data(claim: str, sources: list[str]) -> dict`
- Fetch content from each source URL
- Use fuzzy matching to check if claim appears in source
- Classify each source as agreeing, disagreeing, or neutral
- Calculate corroboration score (0.0-1.0)
- Return structured JSON per HACKATHON_FINAL_SPEC.md Section 3.4.3

**Validation (TDD):**
- [ ] Test file: `tests/unit/tools/test_cross_reference_data.py`
- [ ] Mock httpx requests
- [ ] Test claim found in multiple sources (high corroboration)
- [ ] Test claim contradicted (low corroboration)
- [ ] Test neutral sources (claim mentioned, no judgment)
- [ ] Returns correct JSON structure
- [ ] mypy passes
- [ ] File ≤ 400 lines

**Status:** `[ ]`

---

### Task 2.4: Create Tool Registry

**Objective:** Create registry that maps tool names to implementations for agent use.

**Details:**
- File: `src/tools/registry.py`
- Class: `ToolRegistry`
- Register all tools with descriptions
- Convert Python functions to Anthropic tool format
- Method: `get_tools_for_agent(agent_type: str) -> list[dict]`

**Validation (TDD):**
- [ ] Test file: `tests/unit/tools/test_registry.py`
- [ ] Registry contains all 3 tools
- [ ] Tool descriptions match HACKATHON_FINAL_SPEC.md Section 3.4
- [ ] get_tools_for_agent returns correct tools per agent
- [ ] Tool schemas valid for Anthropic API
- [ ] mypy passes

**Status:** `[ ]`

---

### Task 2.5: Integration Test - investigate_web with Real API

**Objective:** Test investigate_web with real Brave Search API.

**Details:**
- Test file: `tests/integration/tools/test_investigate_web_api.py`
- Requires BRAVE_API_KEY in .env
- Test query: "Modi government Rs 5000 direct transfer 2024"
- Verify results structure
- Test both shallow and deep modes
- Log API response time

**Validation (TDD):**
- [ ] @pytest.mark.integration decorator
- [ ] Real Brave API call
- [ ] Results contain title, URL, snippet
- [ ] Deep mode fetches full_text
- [ ] No mocking
- [ ] Test passes: `pytest tests/integration/tools/test_investigate_web_api.py -v`

**Status:** `[ ]`

---

### Task 2.6: Integration Test - verify_source with Real URLs

**Objective:** Test verify_source with real URLs (government sites, news sites).

**Details:**
- Test file: `tests/integration/tools/test_verify_source_api.py`
- Test URLs:
  - https://www.who.int (high credibility)
  - https://www.cdc.gov (high credibility)
  - https://example.com (unknown)
- Verify reachability checks work
- Verify domain reputation detection

**Validation (TDD):**
- [ ] @pytest.mark.integration decorator
- [ ] Real HTTP requests
- [ ] WHO/CDC marked as high credibility
- [ ] HTTPS detection works
- [ ] Test passes: `pytest tests/integration/tools/ -v`

**Status:** `[ ]`

---

### Task 2.7: Domain Reputation Data File

**Objective:** Create data file with domain reputation mappings.

**Details:**
- File: `src/tools/domain_reputation.json`
- JSON structure: `{"domain": "reputation_level"}`
- Include:
  - High: .gov, .edu, who.int, cdc.gov, reuters.com, apnews.com
  - Medium: major news outlets
  - Low: known misinformation domains
- Load in verify_source tool

**Validation (TDD):**
- [ ] JSON file created with 50+ domains
- [ ] verify_source loads file correctly
- [ ] Update test_verify_source.py to use real data
- [ ] File committed to git

**Status:** `[ ]`

---

### Task 2.8: Tool Error Handling and Retry Logic

**Objective:** Add robust error handling and retry logic to all tools.

**Details:**
- Wrap all HTTP requests with try/except
- Retry failed requests up to 3 times with exponential backoff
- Return error JSON instead of raising exceptions
- Log errors with structured logging

**Validation (TDD):**
- [ ] Update all tool tests to include error cases
- [ ] Test API timeout (mock slow response)
- [ ] Test network error (mock connection failure)
- [ ] Test retry logic (verify 3 attempts)
- [ ] No exceptions raised (return error JSON)
- [ ] Logs contain error details

**Status:** `[ ]`

---

## Phase 3: Agent Implementations (15 tasks) ⚠️ CRITICAL

### Task 3.1: Create Base Agent Protocol

**Objective:** Define abstract base class and protocols for all agents.

**Details:**
- File: `src/agents/base.py`
- Protocol: `InvestigatorAgent`
  - `async def investigate(brief: ResearchBrief) -> AgentReport`
- Protocol: `OrchestratorAgent`
  - `async def orchestrate(input_data: dict) -> Pydantic model`
- Type hints using Python 3.12 syntax
- Include thinking budget as class attribute

**Validation (TDD):**
- [ ] Test file: `tests/unit/agents/test_base.py`
- [ ] Protocols define required methods
- [ ] Type hints on all methods (params + return)
- [ ] mypy passes: `mypy src/agents/base.py`
- [ ] pyright passes: `pyright src/agents/base.py`
- [ ] ruff passes: `ruff check src/agents/base.py`

**Status:** `[ ]`

---

### Task 3.2: Define Pydantic Models for Agent I/O

**Objective:** Create all Pydantic models for agent inputs and outputs.

**Details:**
- File: `src/models/research_brief.py` - ResearchBrief, SubClaim, InvestigationConfig
- File: `src/models/agent_report.py` - AgentReport, SourceCitation
- File: `src/models/debate_result.py` - DebateResult
- File: `src/models/verdict.py` - FinalVerdict, VerdictCategory (enum), ManipulationTechnique
- All models use `model_config = {"strict": True}`
- Use Field() constraints for validation

**Validation (TDD):**
- [ ] Test file: `tests/unit/models/test_research_brief.py`
- [ ] Test file: `tests/unit/models/test_agent_report.py`
- [ ] All models validate correctly
- [ ] Invalid data raises ValidationError
- [ ] Models match HACKATHON_FINAL_SPEC.md Section 3.3
- [ ] mypy passes on all model files
- [ ] Each file ≤ 400 lines

**Status:** `[ ]`

---

### Task 3.3: Implement Intake Agent with API Testing

**Objective:** Build Intake Agent (Opus 4.6, 15K thinking budget) with real API tests.

**Details:**
- File: `src/agents/intake.py`
- Class: `IntakeAgent`
- System prompt with mission/persona/constraints (per HACKATHON_FINAL_SPEC.md Section 3.3.1)
- Model: claude-opus-4-6
- Thinking budget: 15,000 tokens
- Tools: None (pure reasoning)
- Output: ResearchBrief via tool call `submit_research_brief`

**Validation (TDD):**
- [ ] Test file: `tests/unit/agents/test_intake.py`
  - Mock Anthropic API
  - Assert ResearchBrief structure
  - Verify tool call formatting
- [ ] **Integration test: `tests/integration/agents/test_intake_api.py`**
  - **Load ANTHROPIC_API_KEY from .env**
  - **Send real test message: "Did Modi government announce Rs 5000 direct transfer?"**
  - **Verify agent produces valid ResearchBrief JSON**
  - **Assert message_type classification correct**
  - **Assert sub_claims extracted**
  - **Assert thinking budget used ≤ 15,000 tokens**
  - **Log API cost: Display token usage + cost estimate**
- [ ] mypy passes: `mypy src/agents/intake.py`
- [ ] pyright passes
- [ ] ruff passes
- [ ] File ≤ 400 lines

**Status:** `[ ]`

---

### Task 3.4: Implement Source Tracer Agent with API Testing

**Objective:** Build Source Tracer agent (Opus 4.5, 10K thinking budget) with real API tests.

**Details:**
- File: `src/agents/source_tracer.py`
- Class: `SourceTracerAgent`
- System prompt per HACKATHON_FINAL_SPEC.md Section 3.3.2
- Model: claude-opus-4-5-20250918
- Thinking budget: 10,000 tokens
- Tools: investigate_web, verify_source
- Output: AgentReport

**Validation (TDD):**
- [ ] Test file: `tests/unit/agents/test_source_tracer.py`
  - Mock Anthropic API
  - Mock tool responses
  - Assert AgentReport structure
- [ ] **Integration test: `tests/integration/agents/test_source_tracer_api.py`**
  - **Load ANTHROPIC_API_KEY from .env**
  - **Send real ResearchBrief**
  - **Verify agent produces valid AgentReport JSON**
  - **Assert key_findings has at least 3 findings**
  - **Assert sources_cited is not empty**
  - **Assert thinking budget used ≤ 10,000 tokens**
  - **Assert agent_name == "source_tracer"**
  - **Log API cost**
- [ ] mypy passes
- [ ] pyright passes
- [ ] ruff passes
- [ ] File ≤ 400 lines

**Status:** `[ ]`

---

### Task 3.5: Implement Domain Expert Agent with API Testing

**Objective:** Build Domain Expert agent (Opus 4.5, 10K thinking budget) with dynamic domain assignment.

**Details:**
- File: `src/agents/domain_expert.py`
- Class: `DomainExpertAgent`
- System prompt templated with domain (per HACKATHON_FINAL_SPEC.md Section 3.3.3)
- Model: claude-opus-4-5-20250918
- Thinking budget: 10,000 tokens
- Tools: investigate_web, cross_reference_data
- Dynamic domain injection in prompt

**Validation (TDD):**
- [ ] Test file: `tests/unit/agents/test_domain_expert.py`
  - Mock Anthropic API
  - Test different domains (public_health, geopolitics, economics)
  - Verify domain appears in system prompt
- [ ] **Integration test: `tests/integration/agents/test_domain_expert_api.py`**
  - **Real API call with domain="public_health"**
  - **Verify agent produces valid AgentReport**
  - **Assert domain-specific reasoning appears**
  - **Assert thinking budget ≤ 10,000 tokens**
  - **Log API cost**
- [ ] mypy passes
- [ ] pyright passes
- [ ] ruff passes
- [ ] File ≤ 400 lines

**Status:** `[ ]`

---

### Task 3.6: Implement Devil's Advocate Agent with API Testing

**Objective:** Build Devil's Advocate agent (Opus 4.5, 10K thinking) that receives prior findings.

**Details:**
- File: `src/agents/devils_advocate.py`
- Class: `DevilsAdvocateAgent`
- System prompt per HACKATHON_FINAL_SPEC.md Section 3.3.4
- Model: claude-opus-4-5-20250918
- Thinking budget: 10,000 tokens
- Tools: investigate_web (minimal use)
- Input: ResearchBrief + prior findings from Source Tracer & Domain Expert
- Output: AgentReport with contrarian_flag field

**Validation (TDD):**
- [ ] Test file: `tests/unit/agents/test_devils_advocate.py`
  - Mock Anthropic API
  - Mock prior findings
  - Verify prior findings injected into prompt
- [ ] **Integration test: `tests/integration/agents/test_devils_advocate_api.py`**
  - **Real API call with mock prior findings**
  - **Verify agent challenges consensus**
  - **Assert contrarian_flag set**
  - **Assert thinking budget ≤ 10,000 tokens**
  - **Log API cost**
- [ ] mypy passes
- [ ] pyright passes
- [ ] ruff passes
- [ ] File ≤ 400 lines

**Status:** `[ ]`

---

### Task 3.7: Implement Debate Agent with API Testing

**Objective:** Build Debate Agent (Opus 4.6, 12K thinking budget) for synthesis.

**Details:**
- File: `src/agents/debate.py`
- Class: `DebateAgent`
- System prompt per HACKATHON_FINAL_SPEC.md Section 3.3.5
- Model: claude-opus-4-6
- Thinking budget: 12,000 tokens
- Tools: None (pure synthesis)
- Input: ResearchBrief + all 3 agent reports
- Output: DebateResult with preliminary verdict

**Validation (TDD):**
- [ ] Test file: `tests/unit/agents/test_debate.py`
  - Mock Anthropic API
  - Mock 3 agent reports (with contradictions)
  - Assert DebateResult structure
- [ ] **Integration test: `tests/integration/agents/test_debate_api.py`**
  - **Real API call with mock agent reports**
  - **Verify contradiction resolution**
  - **Assert preliminary_verdict set**
  - **Assert thinking budget ≤ 12,000 tokens**
  - **Log API cost**
- [ ] mypy passes
- [ ] pyright passes
- [ ] ruff passes
- [ ] File ≤ 400 lines

**Status:** `[ ]`

---

### Task 3.8: Implement Verdict Agent with API Testing

**Objective:** Build Verdict Agent (Opus 4.6, 5K thinking budget) for final output.

**Details:**
- File: `src/agents/verdict.py`
- Class: `VerdictAgent`
- System prompt per HACKATHON_FINAL_SPEC.md Section 3.3.6
- Model: claude-opus-4-6
- Thinking budget: 5,000 tokens
- Tools: None
- Input: ResearchBrief + DebateResult + all agent reports
- Output: FinalVerdict with manipulation techniques

**Validation (TDD):**
- [ ] Test file: `tests/unit/agents/test_verdict.py`
  - Mock Anthropic API
  - Assert FinalVerdict structure
  - Verify manipulation techniques detected
- [ ] **Integration test: `tests/integration/agents/test_verdict_api.py`**
  - **Real API call with mock debate result**
  - **Verify FinalVerdict valid**
  - **Assert manipulation_techniques list not empty**
  - **Assert thinking budget ≤ 5,000 tokens**
  - **Log API cost**
- [ ] mypy passes
- [ ] pyright passes
- [ ] ruff passes
- [ ] File ≤ 400 lines

**Status:** `[ ]`

---

### Task 3.9: Create Agent System Prompt Templates

**Objective:** Extract all agent system prompts into separate template files.

**Details:**
- Create directory: `src/agents/prompts/`
- Files:
  - intake.jinja2
  - source_tracer.jinja2
  - domain_expert.jinja2 (with {{domain}} placeholder)
  - devils_advocate.jinja2
  - debate.jinja2
  - verdict.jinja2
- Each prompt follows structure: Mission → Persona → Constraints → Capabilities → Examples

**Validation (TDD):**
- [ ] All 6 prompt files created
- [ ] Each prompt ≥ 500 words (detailed guidance)
- [ ] Domain Expert prompt has {{domain}} placeholder
- [ ] All prompts follow ENGINEERING_PRINCIPLES.md Section 5 structure
- [ ] Files committed to git

**Status:** `[ ]`

---

### Task 3.10: Create Agent Prompt Loader Utility

**Objective:** Build utility to load and render Jinja2 prompt templates.

**Details:**
- File: `src/agents/prompt_loader.py`
- Function: `load_prompt(agent_name: str, **kwargs) -> str`
- Use Jinja2 to render templates
- Cache loaded templates in memory

**Validation (TDD):**
- [ ] Test file: `tests/unit/agents/test_prompt_loader.py`
- [ ] Loads intake prompt successfully
- [ ] Renders domain_expert prompt with domain="public_health"
- [ ] Raises error for missing template
- [ ] mypy passes

**Status:** `[ ]`

---

### Task 3.11: Agent Tool Call Execution Handler

**Objective:** Create handler that executes tool calls returned by agents.

**Details:**
- File: `src/agents/tool_executor.py`
- Class: `ToolExecutor`
- Method: `async def execute_tool_call(tool_name: str, tool_input: dict) -> dict`
- Maps tool names to tool implementations
- Handles tool errors gracefully

**Validation (TDD):**
- [ ] Test file: `tests/unit/agents/test_tool_executor.py`
- [ ] Executes investigate_web tool
- [ ] Executes verify_source tool
- [ ] Executes cross_reference_data tool
- [ ] Returns error dict for unknown tool
- [ ] mypy passes
- [ ] File ≤ 400 lines

**Status:** `[ ]`

---

### Task 3.12: Agent Factory Pattern

**Objective:** Create factory class to instantiate agents with correct configuration.

**Details:**
- File: `src/agents/factory.py`
- Class: `AgentFactory`
- Method: `create_agent(agent_type: str, anthropic_client: AsyncAnthropic) -> Agent`
- Configure model, thinking budget, tools per agent type
- Use dependency injection

**Validation (TDD):**
- [ ] Test file: `tests/unit/agents/test_factory.py`
- [ ] Creates intake agent with correct model (opus-4-6)
- [ ] Creates source_tracer with correct tools
- [ ] Raises error for unknown agent type
- [ ] mypy passes

**Status:** `[ ]`

---

### Task 3.13: Agentic Tool Use Loop Implementation

**Objective:** Implement the core agentic loop for tool-calling agents.

**Details:**
- File: `src/agents/agentic_loop.py`
- Function: `async def run_agent_with_tools(agent, input_data, max_turns=10) -> AgentReport`
- Loop logic:
  1. Send message to agent
  2. If tool_use block, execute tool
  3. Send tool result back
  4. Repeat until agent returns final answer
  5. Parse final answer into Pydantic model

**Validation (TDD):**
- [ ] Test file: `tests/unit/agents/test_agentic_loop.py`
- [ ] Mock agent that makes 2 tool calls
- [ ] Verify tool execution happens
- [ ] Verify loop exits on final answer
- [ ] Max turns prevents infinite loop
- [ ] mypy passes
- [ ] File ≤ 400 lines

**Status:** `[ ]`

---

### Task 3.14: Agent Usage Tracking and Cost Estimation

**Objective:** Track token usage for each agent call and estimate costs.

**Details:**
- File: `src/agents/usage_tracker.py`
- Class: `UsageTracker`
- Track input_tokens, output_tokens per agent call
- Calculate cost estimate (Opus 4.6: $15/$75 per 1M tokens)
- Log costs with structured logging

**Validation (TDD):**
- [ ] Test file: `tests/unit/agents/test_usage_tracker.py`
- [ ] Calculates cost correctly for Opus 4.6
- [ ] Calculates cost correctly for Opus 4.5
- [ ] Aggregates total investigation cost
- [ ] mypy passes

**Status:** `[ ]`

---

### Task 3.15: Integration Test - Full Agent Pipeline

**Objective:** Test complete agent pipeline end-to-end with real APIs.

**Details:**
- Test file: `tests/integration/agents/test_full_pipeline_api.py`
- Test flow:
  1. Intake Agent classifies claim
  2. Source Tracer investigates
  3. Domain Expert investigates
  4. Devil's Advocate challenges
  5. Debate Agent synthesizes
  6. Verdict Agent formats
- Use real Anthropic API for all agents
- Total cost estimate logged

**Validation (TDD):**
- [ ] @pytest.mark.integration decorator
- [ ] All 6 agents execute successfully
- [ ] Each agent produces valid output
- [ ] Total cost ≤ $1.00 per test run
- [ ] Test passes: `pytest tests/integration/agents/test_full_pipeline_api.py -v -s`

**Status:** `[ ]`

---

## Phase 4: Orchestrator (10 tasks)

### Task 4.1: Define Investigation State Model

**Objective:** Create Pydantic model for investigation state tracking.

**Details:**
- File: `src/orchestrator/state.py`
- Class: `InvestigationState`
- Fields:
  - investigation_id: str
  - original_message: str
  - status: Literal["intake", "investigating", "devils_advocate", "debating", "verdict", "complete"]
  - research_brief: ResearchBrief | None
  - investigation_results: list[AgentReport]
  - debate_result: DebateResult | None
  - final_verdict: FinalVerdict | None
  - created_at: datetime
  - completed_at: datetime | None

**Validation (TDD):**
- [ ] Test file: `tests/unit/orchestrator/test_state.py`
- [ ] State transitions valid
- [ ] JSON serialization works
- [ ] mypy passes

**Status:** `[ ]`

---

### Task 4.2: Implement Orchestrator Class Skeleton

**Objective:** Create orchestrator class structure with phase methods.

**Details:**
- File: `src/orchestrator/orchestrator.py`
- Class: `AgentOrchestrator`
- Methods (stubs):
  - `async def investigate_claim(message: str) -> InvestigationState`
  - `async def _run_intake_phase() -> ResearchBrief`
  - `async def _run_investigation_phase() -> list[AgentReport]`
  - `async def _run_debate_phase() -> DebateResult`
  - `async def _run_verdict_phase() -> FinalVerdict`
- Constructor injection for dependencies

**Validation (TDD):**
- [ ] Test file: `tests/unit/orchestrator/test_orchestrator.py`
- [ ] Class instantiates correctly
- [ ] Method signatures correct
- [ ] mypy passes
- [ ] File ≤ 400 lines

**Status:** `[ ]`

---

### Task 4.3: Implement Intake Phase

**Objective:** Implement _run_intake_phase method.

**Details:**
- Call IntakeAgent
- Parse ResearchBrief from response
- Update investigation state
- Log phase completion

**Validation (TDD):**
- [ ] Test file: `tests/unit/orchestrator/test_orchestrator.py` (extend)
- [ ] Mock IntakeAgent
- [ ] Verify ResearchBrief returned
- [ ] State updated to "investigating"
- [ ] mypy passes

**Status:** `[ ]`

---

### Task 4.4: Implement Parallel Investigation Phase

**Objective:** Implement _run_investigation_phase with parallel execution.

**Details:**
- Use asyncio.gather to run Source Tracer + Domain Expert in parallel
- Pass ResearchBrief to both agents
- Return list of AgentReports
- Handle agent failures gracefully (return_exceptions=True)

**Validation (TDD):**
- [ ] Test file: `tests/unit/orchestrator/test_orchestrator.py` (extend)
- [ ] Mock both agents
- [ ] Verify parallel execution (both agents called)
- [ ] Test agent failure (one agent fails, other succeeds)
- [ ] mypy passes

**Status:** `[ ]`

---

### Task 4.5: Implement Sequential Devil's Advocate Phase

**Objective:** Implement sequential execution of Devil's Advocate after parallel phase.

**Details:**
- Wait for parallel phase to complete
- Pass prior findings to Devil's Advocate
- Append DA report to investigation results
- Update state to "devils_advocate"

**Validation (TDD):**
- [ ] Test file: `tests/unit/orchestrator/test_orchestrator.py` (extend)
- [ ] Mock Devil's Advocate
- [ ] Verify prior findings passed correctly
- [ ] Verify DA runs after parallel agents
- [ ] mypy passes

**Status:** `[ ]`

---

### Task 4.6: Implement Debate Phase

**Objective:** Implement _run_debate_phase method.

**Details:**
- Call DebateAgent with all investigation reports
- Parse DebateResult
- Update state to "debating"
- Log contradictions found

**Validation (TDD):**
- [ ] Test file: `tests/unit/orchestrator/test_orchestrator.py` (extend)
- [ ] Mock DebateAgent
- [ ] Verify all reports passed to agent
- [ ] DebateResult returned
- [ ] mypy passes

**Status:** `[ ]`

---

### Task 4.7: Implement Verdict Phase

**Objective:** Implement _run_verdict_phase method.

**Details:**
- Call VerdictAgent with debate result + all reports
- Parse FinalVerdict
- Update state to "complete"
- Log final verdict

**Validation (TDD):**
- [ ] Test file: `tests/unit/orchestrator/test_orchestrator.py` (extend)
- [ ] Mock VerdictAgent
- [ ] Verify FinalVerdict returned
- [ ] State updated to "complete"
- [ ] mypy passes

**Status:** `[ ]`

---

### Task 4.8: Implement Complete Pipeline Method

**Objective:** Implement investigate_claim method that orchestrates all phases.

**Details:**
- Generate investigation_id (UUID)
- Initialize InvestigationState
- Run all phases in sequence:
  1. Intake
  2. Parallel investigation
  3. Sequential DA
  4. Debate
  5. Verdict
- Save state to DB after each phase
- Return final InvestigationState

**Validation (TDD):**
- [ ] Test file: `tests/unit/orchestrator/test_orchestrator.py` (extend)
- [ ] Mock all agents
- [ ] Verify all phases execute in order
- [ ] State saved to DB (mock repo)
- [ ] InvestigationState returned
- [ ] mypy passes

**Status:** `[ ]`

---

### Task 4.9: Error Handling and Partial Results

**Objective:** Add robust error handling for agent failures.

**Details:**
- Use asyncio.gather with return_exceptions=True
- If agent fails, create fallback AgentReport with low confidence
- Continue investigation with partial results
- Flag investigation as "partial_failure" in state

**Validation (TDD):**
- [ ] Test file: `tests/unit/orchestrator/test_orchestrator.py` (extend)
- [ ] Test Source Tracer fails (Domain Expert succeeds)
- [ ] Verify fallback report created
- [ ] Investigation continues
- [ ] Final verdict marked as partial
- [ ] mypy passes

**Status:** `[ ]`

---

### Task 4.10: Integration Test - Orchestrator with Real Agents

**Objective:** Test complete orchestrator flow with real agent calls.

**Details:**
- Test file: `tests/integration/orchestrator/test_orchestrator_integration.py`
- Use real Anthropic API
- Test claim: "Aspartame declared carcinogen by WHO"
- Verify all 5 layers execute
- Verify investigation saved to DB
- Log total cost

**Validation (TDD):**
- [ ] @pytest.mark.integration decorator
- [ ] Real agent calls (no mocking)
- [ ] All phases complete successfully
- [ ] Investigation saved to DB
- [ ] Total cost logged
- [ ] Test passes: `pytest tests/integration/orchestrator/ -v -s`

**Status:** `[ ]`

---

## Phase 5: Telegram Bot (8 tasks)

### Task 5.1: Setup Telegram Bot Skeleton

**Objective:** Initialize python-telegram-bot with long polling mode.

**Details:**
- File: `src/telegram/bot.py`
- Initialize bot with TELEGRAM_BOT_TOKEN from settings
- Setup long polling (not webhooks)
- Add basic command handlers: /start, /help

**Validation (TDD):**
- [ ] Test file: `tests/unit/telegram/test_bot.py`
- [ ] Mock telegram.Bot
- [ ] Bot initializes with token
- [ ] /start handler responds
- [ ] mypy passes

**Status:** `[ ]`

---

### Task 5.2: Implement Message Forward Handler

**Objective:** Create handler for forwarded messages.

**Details:**
- File: `src/telegram/handlers.py`
- Function: `async def handle_forwarded_message(update, context)`
- Extract message text
- Reply: "🔍 Investigating your claim... This may take 60-90 seconds."
- Trigger investigation (will integrate with orchestrator in next task)

**Validation (TDD):**
- [ ] Test file: `tests/unit/telegram/test_handlers.py`
- [ ] Mock update object with forwarded message
- [ ] Verify reply sent
- [ ] Message text extracted correctly
- [ ] mypy passes
- [ ] File ≤ 400 lines

**Status:** `[ ]`

---

### Task 5.3: Integrate Telegram Bot with Orchestrator

**Objective:** Connect bot handler to orchestrator investigation pipeline.

**Details:**
- Import AgentOrchestrator in handlers
- Call `await orchestrator.investigate_claim(message_text)`
- Store investigation_id in context for later retrieval
- Update "investigating" message with progress

**Validation (TDD):**
- [ ] Test file: `tests/unit/telegram/test_handlers.py` (extend)
- [ ] Mock orchestrator
- [ ] Verify investigate_claim called with message text
- [ ] investigation_id stored
- [ ] mypy passes

**Status:** `[ ]`

---

### Task 5.4: Format Verdict Reply for Telegram

**Objective:** Create formatter that converts FinalVerdict to Telegram HTML message.

**Details:**
- File: `src/telegram/formatters.py`
- Function: `format_verdict_message(verdict: FinalVerdict, investigation_id: str) -> str`
- Format with HTML (bold, italic, links)
- Include:
  - Verdict category with emoji
  - Confidence score as progress bar
  - 2-3 sentence summary
  - Top 3 key findings
  - "View Full Analysis" link to web page

**Validation (TDD):**
- [ ] Test file: `tests/unit/telegram/test_formatters.py`
- [ ] Test different verdict categories
- [ ] Verify HTML formatting valid
- [ ] Verify link includes investigation_id
- [ ] mypy passes

**Status:** `[ ]`

---

### Task 5.5: Send Verdict Reply with Inline Keyboard

**Objective:** Send formatted verdict to user with inline button.

**Details:**
- Update handle_forwarded_message to send verdict reply
- Add InlineKeyboardMarkup with "View Full Analysis" button
- Button links to `/v/{investigation_id}` web page
- Delete "investigating" message after verdict sent

**Validation (TDD):**
- [ ] Test file: `tests/unit/telegram/test_handlers.py` (extend)
- [ ] Mock context.bot.send_message
- [ ] Verify message sent with HTML formatting
- [ ] Verify inline keyboard attached
- [ ] mypy passes

**Status:** `[ ]`

---

### Task 5.6: Bot Command Handlers (/start, /help)

**Objective:** Implement standard bot commands.

**Details:**
- /start: Welcome message explaining how to use bot
- /help: Instructions on forwarding messages
- Use Telegram MarkdownV2 formatting

**Validation (TDD):**
- [ ] Test file: `tests/unit/telegram/test_handlers.py` (extend)
- [ ] Mock update for /start command
- [ ] Verify welcome message sent
- [ ] Mock update for /help command
- [ ] Verify help message sent
- [ ] mypy passes

**Status:** `[ ]`

---

### Task 5.7: Bot Error Handling

**Objective:** Add global error handler for bot exceptions.

**Details:**
- Create error handler function
- Log errors with loguru
- Send user-friendly error message
- Continue bot operation (don't crash)

**Validation (TDD):**
- [ ] Test file: `tests/unit/telegram/test_handlers.py` (extend)
- [ ] Simulate exception in handler
- [ ] Verify error logged
- [ ] Verify error message sent to user
- [ ] Bot continues running
- [ ] mypy passes

**Status:** `[ ]`

---

### Task 5.8: Manual Bot Testing

**Objective:** Manually test bot with real Telegram account.

**Details:**
- Run bot locally: `python -m src.telegram.bot`
- Create test Telegram account
- Send /start command
- Forward test message
- Verify reply with verdict
- Click "View Full Analysis" button
- Document test results in docs/manual_testing.md

**Validation (Manual):**
- [ ] Bot responds to /start
- [ ] Bot receives forwarded message
- [ ] Bot replies with "investigating" message
- [ ] Bot sends verdict reply after ~90 seconds
- [ ] Inline button works
- [ ] Screenshots saved to docs/screenshots/telegram_*.png

**Status:** `[ ]`

---

## Phase 6: FastAPI Endpoints (8 tasks)

### Task 6.1: Create FastAPI App Skeleton

**Objective:** Initialize FastAPI application with basic configuration.

**Details:**
- File: `src/api/main.py`
- Create FastAPI app instance
- Configure CORS middleware
- Add health check endpoint: GET /health
- Auto-generate /docs (OpenAPI)

**Validation (TDD):**
- [ ] Test file: `tests/unit/api/test_main.py`
- [ ] App instantiates
- [ ] /health returns 200
- [ ] /docs endpoint exists
- [ ] mypy passes

**Status:** `[ ]`

---

### Task 6.2: Create Investigation Request/Response Models

**Objective:** Define Pydantic models for API request/response.

**Details:**
- File: `src/api/models.py`
- Class: `InvestigateRequest(BaseModel)`
  - message: str
  - options: dict | None (optional settings)
- Class: `InvestigationResponse(BaseModel)`
  - investigation_id: str
  - status: str
  - message: str

**Validation (TDD):**
- [ ] Test file: `tests/unit/api/test_models.py`
- [ ] Models validate correctly
- [ ] Invalid data raises ValidationError
- [ ] mypy passes

**Status:** `[ ]`

---

### Task 6.3: Implement POST /investigate Endpoint

**Objective:** Create endpoint that triggers investigation pipeline.

**Details:**
- File: `src/api/routes.py`
- Endpoint: POST /investigate
- Request body: InvestigateRequest
- Call orchestrator.investigate_claim(message)
- Return InvestigationResponse with investigation_id
- Run investigation in background task (not blocking)

**Validation (TDD):**
- [ ] Test file: `tests/integration/api/test_routes.py`
- [ ] Use TestClient from fastapi.testclient
- [ ] POST request with valid message
- [ ] Verify 202 Accepted status
- [ ] investigation_id returned
- [ ] mypy passes

**Status:** `[ ]`

---

### Task 6.4: Implement GET /v/{investigation_id} Endpoint (JSON)

**Objective:** Create endpoint to retrieve investigation results as JSON.

**Details:**
- Endpoint: GET /v/{investigation_id}
- Query investigation from DB
- Return full InvestigationState as JSON
- Handle not found (404)

**Validation (TDD):**
- [ ] Test file: `tests/integration/api/test_routes.py` (extend)
- [ ] Mock DB with saved investigation
- [ ] GET request returns 200
- [ ] JSON matches InvestigationState schema
- [ ] Invalid ID returns 404
- [ ] mypy passes

**Status:** `[ ]`

---

### Task 6.5: Implement GET /status/{investigation_id} Endpoint

**Objective:** Create endpoint to check investigation status.

**Details:**
- Endpoint: GET /status/{investigation_id}
- Return: `{"investigation_id": str, "status": str, "progress": int}`
- Progress: percentage based on completed phases

**Validation (TDD):**
- [ ] Test file: `tests/integration/api/test_routes.py` (extend)
- [ ] Mock investigation in progress
- [ ] Status endpoint returns correct phase
- [ ] Progress calculated correctly (e.g., 60% after debate)
- [ ] mypy passes

**Status:** `[ ]`

---

### Task 6.6: Background Task Management for Investigations

**Objective:** Implement background task execution for long-running investigations.

**Details:**
- Use FastAPI BackgroundTasks
- Store active investigations in memory (dict)
- Update status as investigation progresses
- Clean up completed investigations after 1 hour

**Validation (TDD):**
- [ ] Test file: `tests/unit/api/test_background_tasks.py`
- [ ] Task starts investigation
- [ ] Status updates during execution
- [ ] Task completes and cleans up
- [ ] mypy passes

**Status:** `[ ]`

---

### Task 6.7: API Error Handling and Validation

**Objective:** Add comprehensive error handling for API endpoints.

**Details:**
- Handle validation errors (422)
- Handle not found errors (404)
- Handle internal errors (500)
- Return structured error JSON
- Log errors with request context

**Validation (TDD):**
- [ ] Test file: `tests/integration/api/test_routes.py` (extend)
- [ ] Send invalid request (missing field)
- [ ] Verify 422 with error details
- [ ] Request invalid investigation_id
- [ ] Verify 404 with error message
- [ ] mypy passes

**Status:** `[ ]`

---

### Task 6.8: Integration Test - FastAPI Full Flow

**Objective:** Test complete API flow with real orchestrator.

**Details:**
- Test file: `tests/integration/api/test_api_integration.py`
- Flow:
  1. POST /investigate with test claim
  2. Get investigation_id
  3. Poll GET /status until complete
  4. GET /v/{id} to retrieve results
  5. Verify FinalVerdict in response

**Validation (TDD):**
- [ ] @pytest.mark.integration decorator
- [ ] Real orchestrator (real agent calls)
- [ ] Full investigation completes
- [ ] Status updates correctly
- [ ] Final verdict retrieved
- [ ] Test passes: `pytest tests/integration/api/ -v -s`

**Status:** `[ ]`

---

## Phase 7: Web Verdict Page (6 tasks)

### Task 7.1: Create HTML Template Structure

**Objective:** Create Jinja2 template for verdict page.

**Details:**
- File: `src/api/templates/verdict.html`
- Use Bootstrap 5 CDN
- Sections:
  - Header with verdict category + confidence
  - Manipulation Techniques (hero section)
  - Key Findings per agent
  - Thinking Excerpt (from Debate agent)
  - Sources section with citations
  - Footer with timestamp

**Validation (Manual):**
- [ ] Template file created
- [ ] HTML valid (no syntax errors)
- [ ] Bootstrap loaded from CDN
- [ ] Jinja2 variables: {{ verdict }}, {{ confidence }}, etc.
- [ ] File committed to git

**Status:** `[ ]`

---

### Task 7.2: Implement HTML Endpoint for Verdict Page

**Objective:** Add endpoint that renders HTML template.

**Details:**
- Endpoint: GET /v/{investigation_id} (with Accept: text/html)
- Query investigation from DB
- Render verdict.html template with investigation data
- Return HTML response

**Validation (TDD):**
- [ ] Test file: `tests/integration/api/test_verdict_page.py`
- [ ] Request with Accept: text/html
- [ ] Verify HTML response (not JSON)
- [ ] Verify investigation_id in rendered HTML
- [ ] mypy passes

**Status:** `[ ]`

---

### Task 7.3: Use /skill frontend-design for Initial UI

**Objective:** Use frontend-design skill to generate polished verdict page design.

**Details:**
- Run: `/skill frontend-design`
- Prompt: "Create a fact-check verdict page with confidence score, manipulation techniques section, key findings, and sources"
- Review generated HTML/CSS
- Integrate into verdict.html template
- Customize colors, typography

**Validation (Manual):**
- [ ] frontend-design skill executed
- [ ] Generated HTML reviewed
- [ ] Integrated into verdict.html
- [ ] Design matches project aesthetic
- [ ] File committed

**Status:** `[ ]`

---

### Task 7.4: Add Manipulation Techniques Visual Display

**Objective:** Create visual component for manipulation techniques (hero section).

**Details:**
- Display each manipulation technique as card:
  - Technique name
  - Confidence score (progress bar)
  - Description (1-2 sentences)
- Color-code by confidence (red: high, yellow: medium, green: low)
- Make this section prominent (above key findings)

**Validation (Manual):**
- [ ] Manipulation techniques displayed as cards
- [ ] Confidence bars render correctly
- [ ] Color coding applied
- [ ] Section visually prominent
- [ ] Responsive on mobile

**Status:** `[ ]`

---

### Task 7.5: Add Thinking Excerpt Section

**Objective:** Display thinking excerpt from Debate agent.

**Details:**
- Section: "How Our AI Reasoned"
- Display thinking_excerpt from FinalVerdict
- Style as blockquote or code block
- Show that this is Opus 4.6's reasoning
- Make it engaging (highlight key phrases)

**Validation (Manual):**
- [ ] Thinking excerpt displayed
- [ ] Styled distinctly (blockquote/highlighted)
- [ ] Attribution to "Debate Agent"
- [ ] Readable and engaging
- [ ] Responsive

**Status:** `[ ]`

---

### Task 7.6: Manual Testing - Web Page in Chrome

**Objective:** Manually validate verdict page in Chrome browser.

**Details:**
- Start API server: `uvicorn src.api.main:app --reload`
- Navigate to `/v/{test_investigation_id}`
- Verify sections render:
  - Verdict header with confidence
  - Manipulation Techniques cards
  - Key Findings per agent
  - Thinking excerpt
  - Sources with links
- Test responsive design (mobile view in DevTools)
- Save screenshots

**Validation (Manual):**
- [ ] Page loads successfully
- [ ] All sections render correctly
- [ ] Confidence score displays as expected
- [ ] Manipulation techniques cards visible
- [ ] Links work (sources)
- [ ] Responsive on mobile (320px width)
- [ ] Screenshots saved to docs/screenshots/verdict_page_*.png

**Status:** `[ ]`

---

## Phase 8: Integration & Polish (8 tasks)

### Task 8.1: End-to-End Test with Demo Claims

**Objective:** Test full system with 3 demo claims.

**Details:**
- Claims:
  1. "Modi government announced Rs 5000 direct transfer" (FALSE)
  2. "WHO declared aspartame carcinogenic" (MISLEADING)
  3. "COVID-19 vaccines FDA approved" (TRUE)
- Test each claim 2-3 times
- Verify consistency (similar verdicts across runs)
- Document results

**Validation (Manual):**
- [ ] Claim 1 tested 3x: consistent FALSE verdict
- [ ] Claim 2 tested 3x: consistent MISLEADING verdict
- [ ] Claim 3 tested 3x: consistent TRUE verdict
- [ ] Total cost logged per claim
- [ ] Results documented in docs/demo_claims.md

**Status:** `[ ]`

---

### Task 8.2: Performance Optimization - Tool Response Caching

**Objective:** Add caching layer for investigate_web results.

**Details:**
- Cache search results in memory (TTL: 1 hour)
- Key: hash(query + depth)
- Value: search results JSON
- Reduces duplicate API calls for same claim

**Validation (TDD):**
- [ ] Test file: `tests/unit/tools/test_caching.py`
- [ ] First call hits API
- [ ] Second call with same query returns cached result
- [ ] Cache expires after TTL
- [ ] mypy passes

**Status:** `[ ]`

---

### Task 8.3: Add Rate Limiting to API Endpoints

**Objective:** Protect API from abuse with rate limiting.

**Details:**
- Use slowapi or custom rate limiter
- Limit: 10 requests per minute per IP
- Return 429 Too Many Requests when exceeded
- Add Retry-After header

**Validation (TDD):**
- [ ] Test file: `tests/integration/api/test_rate_limiting.py`
- [ ] Send 10 requests rapidly
- [ ] 11th request returns 429
- [ ] Retry-After header present
- [ ] mypy passes

**Status:** `[ ]`

---

### Task 8.4: Logging Audit - Ensure Structured Logging Everywhere

**Objective:** Audit all modules to ensure loguru used (no print statements).

**Details:**
- Run: `rg 'print\(' src/`
- Replace any print() with logger.info/debug/error
- Verify all logs include context (investigation_id, agent_name, etc.)
- Add correlation IDs for tracing

**Validation:**
- [ ] Command: `rg 'print\(' src/` returns no results
- [ ] All logs use structured format
- [ ] investigation_id bound to logger in orchestrator
- [ ] Logs readable and actionable

**Status:** `[ ]`

---

### Task 8.5: Documentation - API Usage Guide

**Objective:** Write comprehensive API documentation.

**Details:**
- File: `docs/API.md`
- Sections:
  - Authentication (API key, if added)
  - Endpoints (POST /investigate, GET /v/{id}, GET /status/{id})
  - Request/response examples
  - Error codes
  - Rate limiting
- Include curl examples

**Validation:**
- [ ] API.md created with all sections
- [ ] curl examples are copy-pasteable
- [ ] All endpoints documented
- [ ] File committed

**Status:** `[ ]`

---

### Task 8.6: Documentation - Architecture Deep Dive

**Objective:** Write detailed architecture documentation.

**Details:**
- File: `docs/ARCHITECTURE.md`
- Sections:
  - 5-layer agent system diagram
  - Data flow (Telegram → API → Orchestrator → Agents → DB → Telegram)
  - Why 5 layers (reference HACKATHON_FINAL_SPEC.md Section 3.6)
  - Why Devil's Advocate sequential (not parallel)
  - Thinking budget allocation
  - Technology choices

**Validation:**
- [ ] ARCHITECTURE.md created
- [ ] Diagrams included (ASCII or embedded images)
- [ ] All design decisions documented
- [ ] File committed

**Status:** `[ ]`

---

### Task 8.7: Security Audit - API Key Management

**Objective:** Ensure API keys never logged or exposed.

**Details:**
- Audit all log statements
- Verify ANTHROPIC_API_KEY never logged
- Verify TELEGRAM_BOT_TOKEN never logged
- Add .env to .gitignore (verify)
- Test that logs don't contain secrets

**Validation:**
- [ ] Audit log output for secrets
- [ ] Command: `rg 'ANTHROPIC_API_KEY' logs/` returns no matches
- [ ] .env in .gitignore
- [ ] README includes security note about .env

**Status:** `[ ]`

---

### Task 8.8: Final Quality Gates - All Checks Pass

**Objective:** Run all quality gates and ensure 100% pass rate.

**Details:**
- Run checks:
  1. `pytest tests/ -v` - all tests pass
  2. `mypy src/` - no errors
  3. `pyright src/` - no errors
  4. `ruff check src/` - no errors
  5. `ruff format --check src/` - no formatting needed
  6. `fd -e py -x wc -l {} \; | awk '$1 > 400 {print}'` - no files > 400 lines
  7. `rg 'print\(' src/` - no print statements
- Fix any failures

**Validation:**
- [ ] All pytest tests pass (unit + integration)
- [ ] mypy reports: Success: no issues found
- [ ] pyright reports: 0 errors
- [ ] ruff check passes
- [ ] ruff format passes
- [ ] No files exceed 400 lines
- [ ] No print() statements found
- [ ] All quality gates: ✅

**Status:** `[ ]`

---

## Task Summary

| Phase | Tasks | Status |
|-------|-------|--------|
| Phase 0: Scaffolding | 0/8 | ⬜️ |
| Phase 1: Database | 0/6 | ⬜️ |
| Phase 2: Tools | 0/8 | ⬜️ |
| Phase 3: Agents | 0/15 | ⬜️ |
| Phase 4: Orchestrator | 0/10 | ⬜️ |
| Phase 5: Telegram | 0/8 | ⬜️ |
| Phase 6: FastAPI | 0/8 | ⬜️ |
| Phase 7: Web UI | 0/6 | ⬜️ |
| Phase 8: Polish | 0/8 | ⬜️ |
| **TOTAL** | **0/77** | **0%** |

---

## Critical Path

**Must complete in order (cannot parallelize):**
1. Phase 0 (Scaffolding) → Phase 1 (Database) - need environment + DB
2. Phase 1 + Phase 2 (Tools) → Phase 3 (Agents) - agents need DB + tools
3. Phase 3 (Agents) → Phase 4 (Orchestrator) - orchestrator needs agents
4. Phase 4 (Orchestrator) → Phase 5 (Telegram) + Phase 6 (FastAPI) - interfaces need orchestrator
5. Phase 4-6 → Phase 7 (Web UI) - web page needs investigation data
6. All phases → Phase 8 (Polish) - final integration

**Can parallelize:**
- Phase 1 (Database) + Phase 2 (Tools) can be developed concurrently
- Phase 5 (Telegram) + Phase 6 (FastAPI) can be developed concurrently after Phase 4
- Phase 7 (Web UI) can start once Phase 4 complete (use mock data)

---

## Quality Gates (Must Pass for Every Task)

**Before marking any task complete, verify:**
- [ ] All tests pass: `pytest tests/ -v`
- [ ] mypy passes: `mypy src/`
- [ ] pyright passes: `pyright src/`
- [ ] ruff check passes: `ruff check src/`
- [ ] ruff format passes: `ruff format --check src/`
- [ ] No file exceeds 400 lines
- [ ] No print() statements (use loguru)
- [ ] All functions have type hints (params + return type)
- [ ] Pydantic models use strict=True
- [ ] Changes committed to git

---

**Document Status:** ✅ Ready for Execution
**Next Action:** Begin Phase 0, Task 0.1 (Setup Python 3.12 Environment)
**Estimated Total Time:** 50-60 hours over 4 days
