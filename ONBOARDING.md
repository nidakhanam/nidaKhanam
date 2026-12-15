# Welcome to nidaKhanam

> This repository does two jobs: its `README.md` is the owner's **GitHub profile page**, and it hosts a **Claude Code skill** (`repo-onboarding`) that writes beginner-friendly onboarding guides like this one.
> Generated 2026-12-15 from commit `a2c6754` by the `repo-onboarding` skill. Some details may drift, so trust the files.

---

## 1. TL;DR (read this first)

- **What it is:** a GitHub profile repo (`README.md:54`) plus one Claude Code skill in `.claude/skills/repo-onboarding/`.
- **Tech stack:** Markdown and one Bash script. Nothing to compile or install.
- **Run it:** open the repo in Claude Code and type `/repo-onboarding` (or ask "help me understand this repo").
- **Test it:** there's no test suite. Run `bash .claude/skills/repo-onboarding/scripts/scan_repo.sh` and check its output looks sensible.
- **Where to start reading:** `README.md`, then `.claude/skills/repo-onboarding/SKILL.md`, then `samples/express-ONBOARDING.md` to see what the skill produces.

## 2. The big picture

**The profile page.** GitHub treats a repository named exactly like your username as special: its `README.md` is shown at the top of your profile page (`README.md:54`, in a hidden comment). Editing that file changes what visitors to the profile see. It introduces the owner's role and focus (Python backends, GenAI, cloud certifications, `README.md:3-13`), showcases their projects (`README.md:16-30`) and links to their profiles (`README.md:32-51`).

**The skill.** A *skill* is a folder of instructions that Claude Code loads when a task matches its description (`SKILL.md:2-3`). This one turns any repository into an `ONBOARDING.md` guide in five phases:

```mermaid
flowchart LR
  User["/repo-onboarding"] --> Skill["SKILL.md<br/>rules + workflow"]
  Skill -->|Phase 1| Scan["scripts/scan_repo.sh<br/>read-only facts"]
  Skill -->|Phase 2| Read[Claude reads key files]
  Scan --> Write
  Read --> Write["Phase 3: fill<br/>references/output-template.md"]
  Write --> Verify["Phase 4: check paths,<br/>commands, line numbers"]
  Verify --> Out[ONBOARDING.md]
```

## 3. Repository map

| Path | What lives here | When you'd touch it |
|------|-----------------|---------------------|
| `README.md` | The GitHub profile page: intro, interests, projects, contact links and icons | Updating what visitors see on the profile |
| `.claude/skills/repo-onboarding/SKILL.md` | The skill's name, trigger description (`:2-3`), options (`:12`), ground rules (`:20`) and 5-phase workflow (`:37-102`) | Changing how the skill behaves |
| `.claude/skills/repo-onboarding/references/output-template.md` | The 11-section layout every guide follows | Changing what the guide contains |
| `.claude/skills/repo-onboarding/scripts/scan_repo.sh` | A read-only Bash scanner (86 lines) that prints facts about a repo | Adding a new kind of fact to detect |
| `samples/express-ONBOARDING.md` | Example output generated for the Express.js repository | Reference only; regenerate it after big template changes |
| `ONBOARDING.md` | This file | Regenerate with the skill when the repo changes |

## 4. Run it locally

**Prerequisites:** Git, Bash, standard Unix tools (`grep`, `awk`, `sed`, `sort`). Node.js is optional: the scanner uses it to list `package.json` scripts and falls back to `sed` without it (`scan_repo.sh`, "Scripts" section). Using the skill needs [Claude Code](https://claude.com/claude-code).

```bash
git clone https://github.com/nidakhanam/nidaKhanam.git
cd nidaKhanam

# Preview the profile page: open README.md in any Markdown viewer, or view it on GitHub.

# Try the scanner on this repo (read-only):
bash .claude/skills/repo-onboarding/scripts/scan_repo.sh

# Or on any other repo / subfolder (run from that repo's root):
bash /path/to/nidaKhanam/.claude/skills/repo-onboarding/scripts/scan_repo.sh [subfolder]

# Use the skill: start Claude Code in a repo that contains .claude/skills/repo-onboarding/, then
#   /repo-onboarding            or   /repo-onboarding level=intermediate path=packages/api
```

**Environment variables:** none.

**Using the skill in another repo:** copy the whole `.claude/skills/repo-onboarding/` folder into that repo (or into `~/.claude/skills/` to have it everywhere). (unverified: `~/.claude/skills/` is Claude Code's standard personal skills folder, not something this repo sets up.)

## 5. How it works: one run, end to end

What happens when someone types `/repo-onboarding` in a repo:

1. `SKILL.md:2-3` — Claude Code matches the request to the skill's description and loads its instructions.
2. `SKILL.md:20` — the ground rules apply: cite files for every claim, explain jargon, stay read-only, never read secrets, keep it proportional.
3. `SKILL.md:39-44` — **Phase 1:** runs `scan_repo.sh`, which uses `git ls-files` to list tracked files and prints sections such as languages, manifests, entry points, CI, tests and TODO hotspots.
4. `SKILL.md:58` — **Phase 2:** Claude reads the README, manifests, CI config and entry points, and traces one real flow through the code.
5. `SKILL.md:75-77` — **Phase 3:** writes the guide using `references/output-template.md`.
6. `SKILL.md:82` — **Phase 4:** checks every cited path exists, every command appears in the repo, and every line number came from real file output.
7. `SKILL.md:97` — **Phase 5:** reports where the file is and offers follow-ups; doesn't commit unless asked.

## 6. Key concepts and glossary

| Term | Meaning in this project | Where you'll see it |
|------|-------------------------|---------------------|
| **Profile README** | A `README.md` in a repo named after your GitHub username; GitHub shows it on your profile | `README.md:54` |
| **Claude Code** | Anthropic's AI coding assistant for the terminal, desktop and web | Everywhere in `.claude/` |
| **Skill** | A folder with a `SKILL.md` that teaches Claude Code a repeatable task | `.claude/skills/repo-onboarding/` |
| **Frontmatter** | The `---`-fenced block at the top of `SKILL.md` holding its `name` and `description` | `SKILL.md:1-4` |
| **Trigger description** | The text Claude uses to decide when to load the skill | `SKILL.md:3` |
| **Recon / scan** | Phase 1: collecting basic facts quickly, before reading code | `scan_repo.sh` |
| **Manifest** | A file that lists a project's dependencies and scripts (`package.json`, `pyproject.toml`...) | Scanner "Manifests" section |
| **(unverified)** | The label the skill puts on any claim it couldn't confirm in the repo | `SKILL.md:20` rules |
| **Mermaid** | A text format GitHub renders as diagrams | Section 2 of this guide |

## 7. How we work here

- **Code style:** none configured. The Bash script uses `set -uo pipefail` and plain POSIX-style tools so it runs on Linux and macOS.
- **Tests:** none. The scanner was checked by hand against this repo and Express.js.
- **Branches and PRs:** changes go through pull requests into `main` (see PR #1). Commit messages are short imperative sentences ("Add …", "Update …").
- **CI checks:** none found.
- **Release/deploy:** nothing to deploy. Changes to `README.md` on `main` appear on the GitHub profile immediately.

## 8. Gotchas and sharp edges

- **Only `main` shows on the profile:** edits to `README.md` on another branch aren't visible on the GitHub profile until merged.
- **The README contains personal contact links** (`README.md:32-51`). Anything added there is public.
- **Hidden template text:** `README.md:53-66` is a commented-out block from GitHub's default profile template. It doesn't display, so you can delete it or fill in its prompts.
- **`ONBOARDING.md` and the sample are snapshots:** they don't update themselves. Regenerate them after meaningful changes.
- **The scanner's TODO search** skips the skill's own folder, because the skill's files mention the word "TODO" as text. The one remaining hit (`samples/express-ONBOARDING.md`) is also just a mention, not a real TODO.

## 9. Your first week

**Suggested reading path**
1. `README.md` — see what the profile page shows.
2. `.claude/skills/repo-onboarding/SKILL.md` — the whole skill in about 100 lines.
3. `.claude/skills/repo-onboarding/references/output-template.md` — what every guide contains.
4. `samples/express-ONBOARDING.md` — a full guide for a real codebase.
5. `.claude/skills/repo-onboarding/scripts/scan_repo.sh` — then run it on a repo you know and compare.

**Good first tasks**
- Fill in or delete the hidden template prompts in `README.md:53-66` (currently working on, currently learning, and so on).
- Make the DocuMind repo public and link it from the Projects section (`README.md:18-19`).
- Add a small test for `scan_repo.sh`: run it on a fixture folder and compare against expected output.
- Add a GitHub Actions workflow that runs `shellcheck` on `scan_repo.sh`.
- Run the skill on one of your Java / Spring Boot projects and add the result to `samples/`. It would show the skill working on a Maven or Gradle project.

## 10. Check your understanding

1. Why does editing `README.md` change a GitHub profile page?
2. Where does Claude Code decide whether to use the onboarding skill?
3. Which file controls the sections that appear in every generated guide?
4. Does the scanner change anything in the repo it scans?
5. How do you make the skill available in a different repository?

<details><summary>Answers</summary>

1. The repo has the same name as the GitHub username, so GitHub displays its README on the profile (`README.md:54`).
2. The `description` in the frontmatter of `SKILL.md` (`SKILL.md:3`).
3. `.claude/skills/repo-onboarding/references/output-template.md`.
4. No, it's read-only: it only lists and reads files and prints a report.
5. Copy the `.claude/skills/repo-onboarding/` folder into that repo.

</details>

## 11. Where to get help

- The repo owner's contact links are in `README.md:32-51`.
- Claude Code skills documentation: https://docs.claude.com/en/docs/claude-code/skills (unverified: external link, not referenced in the repo).
- Open an issue or a pull request on this repository.
