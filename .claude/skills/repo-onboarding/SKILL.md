---
name: repo-onboarding
description: Produce a beginner-friendly onboarding guide for the current repository — what it does, how it is organized, how to run and test it, how a request flows through the code, conventions, gotchas, and good first tasks. Use when someone says they are new to a project or codebase, asks to be onboarded, asks "how does this repo work", "explain this codebase", "where do I start", or wants an ONBOARDING.md. Accepts optional arguments - a subdirectory to scope to, and a level (beginner | intermediate, default beginner).
---

# Repo Onboarding

Goal: a newcomer should be able to read one document and, within an hour,
know what the project does, run it locally, find their way around the code,
and pick a first task — without having to interrupt a teammate.

## Arguments

- `path` (optional): limit the guide to a subdirectory (e.g. a package in a monorepo).
- `level` (optional): `beginner` (default) explains jargon and basics like
  "what is a package manager"; `intermediate` skips those.
- `out` (optional): output file, default `ONBOARDING.md` at the repo root
  (or `<path>/ONBOARDING.md` when scoped).

## Ground rules

1. **Evidence over guessing.** Every factual claim about the repo cites a
   file, e.g. `src/server.ts:42`. If you infer something you could not verify,
   mark it `(unverified)`. Never invent commands, env vars, or services.
2. **Explain like a good mentor.** Short sentences, define each term the first
   time it appears (and add it to the glossary), say *why* things are the way
   they are when the code or docs show it.
3. **Read-only and safe.** Do not install dependencies, run migrations, start
   services, or run anything that writes outside the output file unless the
   user asks. Never open or quote secret files (`.env`, keys, credentials);
   list only the variable *names* found in `.env.example`-style files or code.
4. **Proportional.** Small repo → short guide. Do not pad sections; write
   "None found" rather than filler.
5. **No personal data.** Don't list individual contributors' emails. You may
   point to `CODEOWNERS` or say "see git log for owners of this area".

## Workflow

### Phase 1 — Recon (fast, mechanical)

Run the bundled scanner from the repo root to collect facts in one pass:

```bash
bash .claude/skills/repo-onboarding/scripts/scan_repo.sh [path]
```

It reports: languages by file count, manifests and lockfiles, likely entry
points, scripts/Make targets, CI workflows, Docker/infra files, docs, env-var
templates, test directories, TODO/FIXME counts, and recent git activity by
directory. If the script is not present, gather the same facts with `find`,
`git ls-files`, and `grep`.

Then read, in this order, stopping when you have enough: README and any
`docs/`, CONTRIBUTING, the main manifest(s) (`package.json`, `pyproject.toml`,
`go.mod`, `Cargo.toml`, `pom.xml`, ...), CI config, the entry point(s), and
the top-level file of each major directory.

### Phase 2 — Understand

Build a mental model before writing:

- **Purpose:** what problem it solves and for whom (from README, docs, names).
- **Architecture:** the main components, how they talk (HTTP, queues, DB,
  function calls), and external dependencies (databases, APIs, cloud).
- **One end-to-end trace:** pick the most representative path (an HTTP
  request, a CLI command, a UI click, a job) and follow it file by file.
- **Conventions:** formatting/lint config, naming, folder patterns, test
  style, branch/commit/PR rules (PR templates, commitlint, CONTRIBUTING).
- **Gotchas:** required env vars, setup steps that commonly fail, generated
  code that must not be edited by hand, slow or flaky tests, TODO/FIXME hotspots.

For large repos, fan out reading per top-level area, but only if the user has
asked for subagents; otherwise read the key files yourself.

### Phase 3 — Write the guide

Follow `references/output-template.md` exactly for section order and
headings. Include a Mermaid architecture diagram when there are 3+
interacting components. Keep the whole guide skimmable: tables and bullets
over paragraphs.

### Phase 4 — Verify

Before finishing, check:

- Every command in "Run it locally" appears in a manifest, Makefile, script,
  CI file, or README. Otherwise mark it `(unverified)`.
- Every file path you cite exists (`ls`/`test -e`).
- Every line number you cite came from `grep -n`, `cat -n` or `sed -n` output,
  not from memory. Spot-check manifest line numbers in particular, which are
  easy to get wrong.
- The glossary covers each acronym and project-specific term used.
- The "First tasks" are real: link existing issues labelled
  `good first issue` if `gh` access works, else suggest small concrete tasks
  based on TODOs, missing tests, or docs gaps.

### Phase 5 — Hand off

Tell the user where the file was written, give a 3–5 line summary of the
project, and offer follow-ups: a deeper dive into one area, a guided
walkthrough of the end-to-end trace, or turning the quiz into a checklist.
Do not commit the file unless the user asks.
