#!/usr/bin/env bash
# init_course.sh — scaffold a new course directory under ~/thinker/vault/learning/<slug>/
#
# Usage:
#   init_course.sh <slug> "<topic-one-liner>" "<goal-one-liner>"
#
# Example:
#   init_course.sh dp-for-trading-interviews "Dynamic programming" "Pass DP round in trading-firm SWE interviews"
#
# Creates the directory layout per references/05-state.md and adds a row to the manifest.
# Idempotent: if the course directory already exists, this script exits 0 without modification
# (except to refresh the last-touched timestamp via the orchestrator, not here).

set -euo pipefail

if [[ $# -lt 3 ]]; then
  echo "usage: $0 <slug> \"<topic-one-liner>\" \"<goal-one-liner>\"" >&2
  exit 2
fi

SLUG="$1"
TOPIC="$2"
GOAL="$3"
SKILL_VERSION="0.1.0"

ROOT="$HOME/thinker/vault/learning"
COURSE_DIR="$ROOT/$SLUG"
MANIFEST="$ROOT/index.md"
TODAY="$(date +%Y-%m-%d)"

# 0. Validate slug (kebab-case, no spaces)
if ! [[ "$SLUG" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
  echo "error: slug must be kebab-case (lowercase letters, digits, hyphens). got: $SLUG" >&2
  exit 2
fi

# 1. Create root + manifest if missing
mkdir -p "$ROOT"
if [[ ! -f "$MANIFEST" ]]; then
  cat > "$MANIFEST" <<'EOF'
# Learning courses

| slug | topic | goal (one line) | status | last activity | phase |
|------|-------|-----------------|--------|---------------|-------|
EOF
fi

# 2. Idempotency: if course dir exists, exit success
if [[ -d "$COURSE_DIR" ]]; then
  echo "course already exists: $COURSE_DIR"
  echo "(no changes; resume via the skill)"
  exit 0
fi

# 3. Create directory structure
mkdir -p "$COURSE_DIR"/{supplementary-prompts,units,lessons,pf-attempts,talk-sessions,projects,simulations,assessments}

# 4. course.meta.yaml
cat > "$COURSE_DIR/course.meta.yaml" <<EOF
course_meta:
  slug: $SLUG
  skill_version: $SKILL_VERSION
  created: $TODAY
  topic: $TOPIC
  status: active
EOF

# 5. Empty state files with frontmatter where applicable
cat > "$COURSE_DIR/progress.md" <<EOF
---
last_updated: $TODAY
size_budget_lines: 150
---

# Progress

**Course:** $SLUG
**Created:** $TODAY
**Status:** active

## Current phase
intake

## Current position
- Just created. Awaiting intake conversation.

## History (newest first, capped at 50 entries)
- $TODAY — course initialized via init_course.sh
EOF

cat > "$COURSE_DIR/student-model.md" <<EOF
---
last_updated: $TODAY
size_budget_lines: 250
---

# Student model — $SLUG

## Identity (1-paragraph profile, stable)
[To be populated during intake.]

## Overall progress toward goal
Not started.

## Strong areas (with evidence)
[None yet.]

## Weak areas (with evidence)
[None yet.]

## Concept ledger
| Concept | Status | First taught | Last touched |
|---------|--------|--------------|--------------|

## Patterns in user thinking
[None yet.]

## Recent observations (append-only window, last 20)
[None yet.]
EOF

# 6. Append manifest row (insert at top of table body)
TMP_MANIFEST="$(mktemp)"
awk -v slug="$SLUG" -v topic="$TOPIC" -v goal="$GOAL" -v today="$TODAY" '
  BEGIN { inserted = 0 }
  /^\|------\|/ && !inserted {
    print
    printf("| %s | %s | %s | active | %s | intake |\n", slug, topic, goal, today)
    inserted = 1
    next
  }
  { print }
' "$MANIFEST" > "$TMP_MANIFEST"
mv "$TMP_MANIFEST" "$MANIFEST"

echo "created course: $COURSE_DIR"
echo "manifest updated: $MANIFEST"
echo ""
echo "next step: the skill's orchestrator runs the intake conversation (Phase 1 / references/01-setup.md)."
