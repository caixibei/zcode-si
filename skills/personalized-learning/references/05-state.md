# 05 — State files ("the pump")

Markdown files are the agent's only memory across invocations. This file defines:

1. **The full file layout per course.**
2. **The schema for each shared file.**
3. **Compaction rules** so files don't rot.
4. **Concurrency rules** (single-writer for shared files; subagent write-scope per `references/03-content.md`).
5. **Versioning** so old courses survive skill iteration.

---

## Course root layout

```
~/thinker/vault/learning/
├── index.md                       # course manifest (one row per course)
└── <course-slug>/
    ├── course.meta.yaml           # version + metadata (NEW; see §versioning)
    ├── course-definition.md       # Phase 1 output
    ├── prereqs.md                 # Phase 2 output
    ├── supplementary-prompts/
    │   └── <prereq-slug>.md
    ├── baseline-map.md            # Phase 3 output
    ├── pacing.md                  # Phase 4 output
    ├── curriculum.md              # Phase 5 output
    ├── resource-library.md
    ├── interleaving-map.md
    ├── spaced-retrieval-plan.md
    ├── spaced-retrieval-queue.md  # runtime-evolving
    ├── student-model.md           # runtime-evolving; most important
    ├── progress.md                # runtime-evolving
    ├── approval.md                # Phase 7 gate
    ├── units/
    │   ├── index.md
    │   └── unit-N.md
    ├── lessons/
    │   └── unit-N/
    │       ├── lesson-M-outline.md      # agent-side plan (Phase 8 / inline)
    │       ├── lesson-M-reading.md      # REQUIRED — user-facing lesson body (note-takeable markdown)
    │       ├── lesson-M-reading.html    # REQUIRED — self-contained styled HTML render
    │       ├── lesson-M-walk-log.md     # runtime — conversational log
    │       ├── lesson-M-slides.md       # OPTIONAL (Slidev — only if user opts in)
    │       └── lesson-M-slides.html     # OPTIONAL (rendered slides)
    ├── pf-attempts/
    │   └── unit-N/
    │       ├── lesson-M.md              # brief
    │       └── lesson-M-result.md       # runtime-written
    ├── talk-sessions/
    │   └── unit-N/
    │       ├── lesson-M.md              # context
    │       └── lesson-M-result.md       # runtime-written
    ├── projects/
    │   └── unit-N/
    │       ├── project-K.md             # brief + debrief script + fading guidance
    │       └── project-K-result.md      # runtime-written
    ├── simulations/
    │   └── unit-N/
    │       └── sim-K.md
    ├── assessments/
    │   ├── unit-N/
    │   │   ├── pretest.md
    │   │   ├── pretest-results.md
    │   │   ├── checkpoint.md
    │   │   └── checkpoint-result.md
    │   └── final.md
    └── completion.md
```

---

## Versioning — `course.meta.yaml`

Every course directory has a small YAML file pinning the skill version that generated it. If the skill iterates, old courses still load.

```yaml
course_meta:
  slug: dp-for-trading-interviews
  skill_version: 0.1.0           # bump when SKILL.md schema changes
  created: 2026-05-21
  topic: dynamic programming
  status: active                  # active | paused | complete | abandoned
```

On resume, the orchestrator reads this first. If `skill_version` is older than the current skill version, the orchestrator notes any migration needed (and either auto-migrates or surfaces to the user).

For v0.1.0 there is nothing to migrate. Just stamp the file.

---

## Concurrency rules (recap)

| Role | What it may write |
|------|-------------------|
| **Orchestrator** (main Claude turn) | ANY file. Sole writer of shared files. |
| **Subagent** | ONLY its own scoped output file (per `references/03-content.md` §write-scope). |
| **User** (via terminal text) | Never writes files directly. Orchestrator transcribes their input into result files. |

If two subagents are in flight, they MUST be writing to different paths. Verify before spawning.

---

## Shared file schemas

### `student-model.md` (THE most important file)

This is the agent's running model of the user. Without it, the agent has no memory of who they're teaching.

**Schema:**

```markdown
---
last_updated: 2026-05-23 14:33
size_budget_lines: 250
---

# Student model — <slug>

## Identity (1-paragraph profile, stable)
[User's role, background, goal phrasing in their words, learning preferences. Set during intake, lightly edited as new info surfaces.]

## Overall progress toward goal
[2-3 sentences. Where they are relative to course-definition.md target skills.]

## Strong areas (with evidence)
- <area> — evidence: <checkpoint/lesson/project where shown>
- ...

## Weak areas (with evidence)
- <area> — evidence: <where shown> — current resolution: <spaced retrieval / re-lesson / acknowledged-brittle>
- ...

## Open gaps & misconceptions (must re-verify — the active worklist)
| Gap / misconception | Detected | Evidence (quote) | Re-test at | Status | Closes when |
|---------------------|----------|------------------|------------|--------|-------------|
| <what they got wrong / conflated> | u1/l1 PF | "<quote>" | u2/l1 + u2 checkpoint | OPEN | correct demonstration ×2 spaced |
| <repeated-question signal> | u2 talk | "<quote>" | u3 talk + u3 checkpoint | OPEN | ... |
| <resolved one> | u1/l2 | <evidence> | (done) | RESOLVED u3 checkpoint | demonstrated ×2 |

**Rules (enforced — see `references/04-runtime.md` §Gap tracking):**
- Any wrong answer, brittle teach-back, or conflation → add a row here the SAME turn it's detected.
- An OPEN gap MUST be tested at the next checkpoint AND surfaced in spaced retrieval — it carries forward across units until closed.
- A gap closes ONLY after the learner demonstrates correct understanding ≥2 times, spaced apart. **Being taught it once does NOT close it. Teaching ≠ learning.**
- A unit may advance overall with open gaps; the gaps follow the learner into every future assessment.
- Questions the user asks are signals: a repeated question, or one revealing a conflation, gets a row here even if no formal probe failed.

## Concept ledger
| Concept | Status | First taught | Last touched |
|---------|--------|--------------|--------------|
| <concept> | mastered | u1/l1 | u4/l2 (checkpoint) |
| <concept> | brittle | u2/l3 | u3/l1 (talk session) |
| <concept> | pending | — | scheduled u5 |
| <concept> | retrieval-due | u1/l2 | u2 checkpoint — surface in u3 talk session |
| <concept> | taught-unverified | u2/l1 §10 (answered inline from a user question) | scheduled probe u3 talk |

**Concept-ledger statuses:**
- `pending` — not taught yet
- `taught-unverified` — taught (in a lesson) OR answered inline (from a user question), but the learner has NOT demonstrated it back yet. Answering ≠ mastery. Queue for spaced-retrieval probing.
- `brittle` — demonstrated weakly / hand-wavily; needs reinforcement
- `retrieval-due` — mastered earlier, due for a spaced check
- `mastered` — demonstrated correctly ≥2 times, spaced apart

**Rule:** never mark a concept `mastered` just because you taught or answered it. Mastery requires demonstration. A `taught-unverified` item that fails a later probe graduates into the **Open gaps & misconceptions** ledger.

## Patterns in user thinking
- Tends to <pattern>; useful for <X>; cost on <Y>.
- ...

## Recent observations (append-only window, last 20)
- 2026-05-23 — confused about <X> at lesson 3 talk session; analogy <Y> landed.
- 2026-05-22 — confident verbal explanation of <Z>.
- ...
```

#### Compaction rule for `student-model.md`

The file is bounded at **~250 lines** (`size_budget_lines` in frontmatter). When it exceeds the budget:

1. **Recent observations** is the only append-only section. Cap it at the **last 20 observations**. Older observations get rolled up into the **patterns** section (orchestrator-only operation; do not just discard them — they must inform the rolled-up pattern).
2. **Concept ledger**: if a concept has been `mastered` for 5+ sessions and not appeared in any retrieval failure, archive it to `student-model-archive.md`. Keep ledger to ~50 active rows.
3. **Strong areas / weak areas**: consolidate when 3+ rows describe the same underlying pattern.
4. **Open gaps & misconceptions**: NEVER archive an OPEN gap, regardless of file size — open gaps are the active worklist and must stay visible until closed. Only RESOLVED gaps (demonstrated ×2 spaced) may be rolled up, and even then keep a one-line record so a future regression can re-open them.

Compaction is **orchestrator-only** and runs lazily — when the orchestrator reads the file at the start of an invocation and notices it's over budget, it compacts before doing anything else, and writes a compaction note to `progress.md`.

---

### `progress.md`

```markdown
---
last_updated: 2026-05-23 14:33
size_budget_lines: 150
---

# Progress

**Course:** <slug>
**Created:** 2026-05-21
**Status:** active

## Current phase
unit-execution

## Current position
- Unit 3 of 7
- Lesson 4 of 6 in this unit
- Just completed: talk session for lesson 3
- Next action: PF attempt for lesson 4

## History (newest first, capped at 50 entries)
- 2026-05-23 14:33 — completed talk session u3/l3
- 2026-05-23 13:45 — completed lesson u3/l3 walkthrough
- 2026-05-23 13:20 — completed PF attempt u3/l3
- ...
```

#### Compaction rule for `progress.md`

Cap **History** at 50 entries. Older entries roll up into a **History (rolled-up)** section by week:

```markdown
## History (rolled-up)
- Week of 2026-05-21: completed unit 1 (4 lessons + project + checkpoint passed at 85%).
- Week of 2026-05-28: started unit 2, completed 2 lessons.
- ...
```

---

### `spaced-retrieval-queue.md`

```markdown
---
last_updated: 2026-05-23
---

# Spaced retrieval queue

## Due this session
- <concept> — first taught u1/l2 — last surfaced u2 checkpoint — verbal explanation probe in talk session
- <concept> — first taught u2/l1 — last surfaced u2/l3 — checkpoint item in u3 checkpoint

## Due next 2-3 sessions
- ...

## Due later (longer-spaced)
- ...

## Recently surfaced (don't repeat too soon)
- <concept> — surfaced u3/l2; next return ≥3 sessions out
- ...
```

The orchestrator updates this after every checkpoint and after every talk session that surfaced items.

---

### Course manifest — `~/thinker/vault/learning/index.md`

Already specced in `references/00-overview.md`. Cap at one row per course. No history; just current state.

---

## Read discipline

At the start of every invocation, the orchestrator reads (in order):

1. `~/thinker/vault/learning/index.md` (manifest)
2. `<course-slug>/course.meta.yaml` (version + status)
3. `<course-slug>/progress.md` (where are we)
4. `<course-slug>/student-model.md` (who is the user)
5. Phase-specific files for the current step.

If the user named no course and the manifest is empty, skip 2-5 and start at intake.

---

## Write discipline

Every activity has an explicit (inputs, outputs) contract. Write outputs **immediately** after the activity, not in a deferred batch. This is what makes resume work.

| Activity | Writes |
|----------|--------|
| Intake | `course-definition.md`, `course.meta.yaml`, manifest row |
| Prereq probe | `prereqs.md`, optional `supplementary-prompts/*` |
| Baseline | `baseline-map.md` |
| Pacing | `pacing.md` |
| Curriculum design | `curriculum.md`, `resource-library.md`, `interleaving-map.md`, `spaced-retrieval-plan.md` |
| Unit synthesis | `units/index.md`, `units/unit-N.md` |
| Approval gate | `approval.md` |
| Content gen (per subagent) | Scoped output file only |
| Pre-test | `assessments/unit-N/pretest-results.md`, `student-model.md` |
| PF attempt | `pf-attempts/unit-N/lesson-M-result.md`, `student-model.md` |
| Lesson walkthrough | `lessons/unit-N/lesson-M-walk-log.md` |
| Talk session | `talk-sessions/unit-N/lesson-M-result.md`, `student-model.md` |
| Project | `projects/unit-N/project-K-result.md`, `student-model.md` |
| Checkpoint | `assessments/unit-N/checkpoint-result.md`, `student-model.md`, `spaced-retrieval-queue.md` |
| Final | `assessments/final-result.md`, `completion.md`, manifest row update |

`progress.md` is updated after **every** activity (the orchestrator does this as part of closing the activity).

---

## File-edit primitives

- For new files → `Write` (per Claude Code's tool).
- For appending to history sections or recent-observations → `Edit` with surgical replacement.
- For full file rewrite (e.g. after compaction) → `Write`.

Never use `>>` shell append for these files — go through the tool layer so reads stay consistent.
