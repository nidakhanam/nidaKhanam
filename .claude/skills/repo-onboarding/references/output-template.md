# Onboarding guide template

Use these headings in this order. Replace the guidance in *italics*.
Skip a section only by writing "None found" under it.

---

# Welcome to <project name>

> *One sentence: what this project does and who uses it.*
> Generated <date> from commit `<short sha>`. Some details may drift — trust the code.

## 1. TL;DR (read this first)

- **What it is:** *one line*
- **Tech stack:** *languages, frameworks, database, hosting*
- **Run it:** *the single most important command*
- **Test it:** *the test command*
- **Where to start reading:** *1–3 files, with paths*

## 2. The big picture

*2–4 short paragraphs: the problem, the users, the main pieces.*

```mermaid
flowchart LR
  User --> Frontend --> API --> DB[(Database)]
```

*Only include the diagram if there are 3+ interacting components.*

## 3. Repository map

| Path | What lives here | When you'd touch it |
|------|-----------------|---------------------|
| `src/api/` | *HTTP handlers* | *adding an endpoint* |

*Also list files at the root that matter (manifests, config, CI).*

## 4. Run it locally

**Prerequisites:** *runtimes and versions, tools, services (with source file).*

```bash
# step-by-step, copy-pasteable; cite where each command comes from
```

**Environment variables:** *names only, what each is for, and where they're read.*

**Common setup problems:** *and their fixes, if docs/issues show any.*

## 5. How it works: one request, end to end

*Pick one representative flow and walk it as a numbered list:*

1. `path/to/entry.ts:12` — *what happens here*
2. `path/to/service.ts:40` — *...*

## 6. Key concepts and glossary

| Term | Meaning in this project | Where you'll see it |
|------|-------------------------|---------------------|

## 7. How we work here

- **Code style:** *formatter/linter and config file*
- **Tests:** *framework, where tests live, how to run one test*
- **Branches, commits, PRs:** *rules from CONTRIBUTING / templates / CI*
- **CI checks:** *what runs on a PR and where it's defined*
- **Release/deploy:** *if visible in the repo*

## 8. Gotchas and sharp edges

- *generated files not to edit, slow tests, required services, TODO/FIXME hotspots*

## 9. Your first week

**Suggested reading path:** *ordered list of files, ~5–8, each with why.*

**Good first tasks:**
- *real issue links, or concrete small tasks found in the code*

## 10. Check your understanding

*5 short questions a newcomer should be able to answer after reading,
with answers in a collapsed block:*

<details><summary>Answers</summary>

1. *...*

</details>

## 11. Where to get help

*CODEOWNERS, docs links, issue tracker, chat channels mentioned in the repo.*
