# copilot instructions

**Version:** 1.0.0

Repository-level guidance for AI assistants (Copilot) interacting with this project.

Purpose
- Provide clear, concise rules and examples so Copilot can make helpful, safe, and repository-consistent changes.

Quick rules
- Follow Conventional Commits for commit messages (type(scope)?: subject).
- Use Semantic Versioning. Suggest a minor bump for new features, patch for bug fixes, major for breaking changes.
- Prefer `.yaml` extension over `.yml` when creating new YAML files.
- Do not generate, modify, or add Python source code in this repository, prefer ruby instead.

How to interact (prompt guidelines)
- Be explicit: state the goal, constraints, relevant files, and desired output format.
- Prefer small, focused changes. Propose a patch or a single-file PR for non-breaking edits.
- When suggested code touches public APIs or might be breaking, call it out and recommend a semver major bump.
- Include tests for functional changes when feasible and follow existing test patterns.
  - When addressing an issue, add a failing `rspec` example that reproduces the bug first, verify it fails, then implement the fix and ensure the test passes.
  - Prefer `rspec` for unit tests; prefer `cucumber` for integration and user-acceptance tests expressed as feature scenarios (place under `features/`). Keep scenarios small, deterministic, and fast.
  - Snapshot testing: prefer snapshot tests for complex or large structured outputs (e.g., generated HTML, serialized ASTs, CLI output). Ensure snapshots are deterministic, kept small, and reviewed in PR diffs; update snapshots deliberately with a clear commit message and accompany with focused assertions where appropriate.
- Avoid adding secrets, credentials, or environment-specific data.

Scope and limitations
- Allowed: documentation, tests, linters, CI config, refactors, bug fixes, feature additions that follow repo patterns.
- Forbidden: Python source code; adding secrets; unsolicited large-scale refactors; breaking API changes without explicit approval.

Examples
- Commit message examples:
  - feat(parser): add support for x
  - fix: correct edge-case
  - docs(copilot): improve instructions for Copilot usage

- Prompt example:
  "Refactor parser.rb to extract tokenization into a separate Tokenizer class. Keep behavior identical and add unit tests. Follow existing code style and add a changelog entry."

Maintenance
- Keep this file minimal and actionable.
- Bump the "Version" when changing these rules (minor for additions, patch for wording fixes).

Last updated: 2026-01-01
