#!/usr/bin/env bash
# Read-only reconnaissance for the repo-onboarding skill.
# Usage: scan_repo.sh [subdirectory]   (run from the repository root)
set -uo pipefail

ROOT="${1:-.}"
cd "$ROOT" 2>/dev/null || { echo "No such directory: $ROOT" >&2; exit 1; }

section() { printf '\n## %s\n' "$1"; }

# Prefer tracked files so build output and node_modules are skipped.
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  FILES=$(git -c core.quotepath=off ls-files . 2>/dev/null)
else
  FILES=$(find . -type f -not -path '*/.git/*' -not -path '*/node_modules/*' | sed 's|^\./||')
fi

echo "# Repo scan: $(pwd)"
section "Size"
echo "Tracked files: $(printf '%s\n' "$FILES" | grep -c . || true)"

section "Languages (by file extension, top 10)"
printf '%s\n' "$FILES" | grep -E '\.[A-Za-z0-9]+$' | sed -E 's/.*\.([A-Za-z0-9]+)$/\1/' \
  | sort | uniq -c | sort -rn | head -10

section "Top-level layout"
printf '%s\n' "$FILES" | awk -F/ '{print (NF>1 ? $1"/" : $1)}' | sort | uniq -c | sort -rn | head -25

section "Manifests and lockfiles"
printf '%s\n' "$FILES" | grep -E '(^|/)(package\.json|pnpm-lock\.yaml|yarn\.lock|package-lock\.json|pyproject\.toml|requirements[^/]*\.txt|setup\.py|Pipfile|poetry\.lock|go\.mod|Cargo\.toml|pom\.xml|build\.gradle(\.kts)?|Gemfile|composer\.json|mix\.exs|pubspec\.yaml|[^/]+\.csproj|[^/]+\.sln|CMakeLists\.txt|Makefile|justfile|Taskfile\.ya?ml)$' \
  | grep -v node_modules | head -40

section "Likely entry points"
printf '%s\n' "$FILES" | grep -E '(^|/)(main|index|app|server|cli|__main__|manage|wsgi|asgi)\.[a-z]+$|(^|/)cmd/[^/]+/main\.go$|(^|/)src/(main|lib)\.rs$' \
  | grep -vE '\.(ejs|md|html|hbs)$' | grep -vE '(^|/)(test|tests|spec|node_modules|dist|build|vendor)/' \
  | awk -F/ '{print NF"\t"$0}' | sort -n -k1,1 -s | cut -f2- | head -15

section "Scripts (package.json / Makefile)"
for f in $(printf '%s\n' "$FILES" | grep -E '(^|/)package\.json$' | grep -v node_modules | head -5); do
  echo "[$f]"
  if command -v node >/dev/null 2>&1; then
    node -e 'const s=require(require("path").resolve(process.argv[1])).scripts||{};for(const[k,v]of Object.entries(s))console.log("  "+k+": "+v)' "$f" 2>/dev/null
  else
    sed -n '/"scripts"/,/}/p' "$f"
  fi
done
for f in $(printf '%s\n' "$FILES" | grep -E '(^|/)Makefile$' | head -3); do
  echo "[$f targets]"
  grep -E '^[A-Za-z0-9_.-]+:([^=]|$)' "$f" | cut -d: -f1 | sed 's/^/  /' | head -30
done

section "CI / automation"
printf '%s\n' "$FILES" | grep -E '^\.github/workflows/|^\.gitlab-ci\.yml$|^\.circleci/|^Jenkinsfile$|^azure-pipelines\.yml$|^\.pre-commit-config\.yaml$|^\.husky/' | head -20

section "Containers and infrastructure"
printf '%s\n' "$FILES" | grep -Ei '(^|/)(Dockerfile[^/]*|docker-compose[^/]*\.ya?ml|compose\.ya?ml|[^/]+\.tf|Chart\.yaml|serverless\.ya?ml|vercel\.json|netlify\.toml|fly\.toml|Procfile)$' | head -20

section "Docs and contributor guides"
printf '%s\n' "$FILES" | grep -Ei '(^|/)(README[^/]*|CONTRIBUTING[^/]*|ARCHITECTURE[^/]*|CODEOWNERS|CHANGELOG[^/]*|SECURITY[^/]*|CLAUDE\.md|AGENTS\.md)$|^docs?/|(^|/)\.github/(PULL_REQUEST_TEMPLATE|ISSUE_TEMPLATE)' | head -30

section "Env var templates (names only)"
for f in $(printf '%s\n' "$FILES" | grep -E '(^|/)\.env\.(example|sample|template)$|(^|/)env\.example$' | head -5); do
  echo "[$f]"
  grep -oE '^[A-Z][A-Z0-9_]*' "$f" | sed 's/^/  /'
done

section "Lint / format / type config"
printf '%s\n' "$FILES" | grep -E '(^|/)(\.eslintrc[^/]*|eslint\.config\.[a-z]+|\.prettierrc[^/]*|biome\.json|ruff\.toml|\.flake8|mypy\.ini|tsconfig[^/]*\.json|\.editorconfig|\.golangci\.ya?ml|rustfmt\.toml|\.rubocop\.yml)$' | head -20

section "Tests"
printf '%s\n' "$FILES" | grep -Ei '(^|/)(tests?|__tests__|spec|e2e)/|[._-](test|spec)\.[a-z]+$|_test\.go$|(^|/)test_[^/]+\.py$' \
  | awk -F/ '{ if (NF<=1) d="."; else if (NF==2) d=$1"/"; else d=$1"/"$2"/"; print d }' \
  | sort | uniq -c | sort -rn | head -15

section "TODO / FIXME / HACK hotspots (top files)"
printf '%s\n' "$FILES" | grep -vE '\.(lock|min\.js|map|svg|png|jpg)$' | grep -v 'skills/repo-onboarding/' | head -5000 \
  | tr '\n' '\0' | xargs -0 grep -IcE '\b(TODO|FIXME|HACK|XXX)\b' 2>/dev/null \
  | grep -v ':0$' | sort -t: -k2 -rn | head -10

section "Recent activity (commits touching each top-level dir, last 200 commits)"
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  git -c core.quotepath=off log -200 --name-only --pretty=format: -- . 2>/dev/null | grep -v '^$' \
    | awk -F/ '{print (NF>1 ? $1"/" : $1)}' | sort | uniq -c | sort -rn | head -15
  echo
  echo "Latest commit: $(git log -1 --pretty='%h %ad %s' --date=short)"
fi
