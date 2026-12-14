# Contributing Guidelines

## 1. Orientation First
- Read `docs/CODEBASE_MAP.md` before planning or modifying code.
- Use the Task-to-File Routing Table ("Where to Look First") instead of running broad repository scans.

## 2. Branching & Commit Hygiene
- Never commit, merge, or push directly to `main`.
- Create a dedicated feature or fix branch for each logical task.
- When branching from remote `origin/main`, always use `--no-track` (`git checkout -b <branch> --no-track origin/main`) or run `git branch --unset-upstream` so a plain `git push` never bypasses PR review onto `origin/main`.
- Use granular Conventional Commits (`feat(...)`, `fix(...)`, `test(...)`, `docs(...)`, `ci(...)`, `chore(...)`).
- Run `git diff --name-only` and `git status --short` before committing to confirm 100% in-scope edits.

## 3. Codebase Map Maintenance
- Update `docs/CODEBASE_MAP.md` in the **same branch** whenever files are added, moved, renamed, or deleted, or when architectural, routing, or security wiring changes.

## 4. Security, Privacy & Data Contracts
- **Secrets**: Never read, print, or commit `.env*` files (other than `.env.example`), private keys, or real credentials.
- **Logging**: Never log cleartext PII, passwords, tokens, or raw entity payloads (watch AOP advice such as `LoggingAspect`).
- **API & Binding**: Never expose JPA entities directly in REST responses or bind them directly to public registration/input endpoints; use explicit DTOs and enforce ownership/role checks server-side.
- **Seed Data**: Never seed hardcoded default credentials outside explicit local/dev profiles.

## 5. Verification & Documentation Integrity
- Run `./mvnw test` (or `mvnw.cmd test` on Windows) after final edits and report verbatim test results and counts—never claim passes from memory.
- Include negative and authorization/boundary test cases (`401`, `403`, `400`, `404`, and cross-user access checks), not only happy-path `200` tests.
- **Test Preservation**: Never delete, skip, or weaken existing test assertions or lower coverage thresholds during cleanup or refactoring; update imports or relocate tests with full assertions when extracting shared modules.
- **External Research Guardrails**: When stuck on version-specific or unfamiliar issues, verify against official docs, GitHub Issues, or practitioner communities—cross-checking repository versions, never including secrets or PII in queries, and proving adopted fixes with local tests.
- **No Chat-Memory Rules**: Persist durable repository rules in `CONTRIBUTING.md` or `docs/` rather than relying on chat memory.
- Keep `README.md` and all documentation factual and modest: document only verified current behavior and separate current capabilities from future improvements.

## 6. PR Summary
- At the end of work on any branch, provide a concise English Markdown **PR Summary** inside a fenced markdown code block (` ```markdown ` / ` ``` `) ready to paste into GitHub, covering:
  - **Summary / Why**
  - **Key Changes**
  - **Exact Verification Outputs**
  - **Notes / Risks**
  - **Next action** with the explicit command `git push -u origin <branch-name>`
