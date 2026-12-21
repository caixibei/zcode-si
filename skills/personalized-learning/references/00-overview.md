# 00 — Orchestration, Resume, and Course Manifest

This file is the agent's playbook for **entering the skill**. Read it on every invocation before anything else.

## The course root

```
~/thinker/vault/learning/
├── index.md            # course manifest (all courses, one row each)
├── <course-slug>/      # one directory per course
│   ├── course-definition.md
│   ├── progress.md
│   ├── student-model.md
│   └── ... (see references/05-state.md)
└── <another-slug>/
    └── ...
```

`<course-slug>` is kebab-case, derived from the user's stated topic during intake. Example: `dynamic-programming-for-trading-interviews`, `golang-distributed-systems`, `pricing-strategy-for-saas`.

## The course manifest — `index.md`

Single index file. Keep it short. One row per course.

Schema:

```markdown
# Learning courses

| slug | topic | goal (one line) | status | last activity | phase |
|------|-------|-----------------|--------|---------------|-------|
| dp-for-trading-interviews | Dynamic programming | Pass trading-firm DP interviews | active | 2026-05-21 | unit 3 / 7 |
| pricing-strategy-saas | Pricing strategy | Set pricing for my SaaS PoC | paused | 2026-04-10 | curriculum |
| ...  | ...   | ...             | ...    | ...           | ...   |
```

Statuses: `active`, `paused`, `complete`, `abandoned`.

If `index.md` doesn't exist, create it with the header row only (or use `scripts/init_course.sh`).

## Entry decision tree

```
INVOKED
  │
  ├─ user said "list" / "list my courses" / "what courses do I have"
  │    → print the manifest table. End.
  │
  ├─ user named an existing course OR said "resume" / "continue" / "where was I"
  │    → identify the course (ask if ambiguous), load its state, resume.
  │
  ├─ user said "start a new course" / "I want to learn X"
  │    → check manifest for an existing slug on similar topic.
  │       - If a close match exists → ask: resume that one, or start fresh?
  │       - Otherwise → start Setup Phase 1 (intake).
  │
  ├─ user said "delete <slug>" / "abandon <slug>"
  │    → confirm explicitly, then mark `abandoned` in manifest (do NOT rm files unless they ask).
  │
  └─ ambiguous
       → ask one question to disambiguate.
```

## Resuming a course

When resuming:

1. **Read** `<course-slug>/progress.md` first. It's the source of truth on where the user is.
2. **Read** `<course-slug>/student-model.md` next. This is the agent's understanding of the user.
3. **Read** the file(s) for the current phase per `progress.md`.
4. Open the conversation with a short re-orientation: "We're on unit 3 of 7. Last session you finished the talk session on X. Next up is the PF attempt for lesson 4. Ready?"
5. **Always offer**: "or do you want to do something else first — review prior material, ask questions, change pacing?"

## Done-criteria per phase

Each phase has an explicit done predicate. The agent must check this before advancing.

| Phase | Done when |
|-------|-----------|
| Intake | `course-definition.md` has all 4 fields populated with concrete content. |
| Prereq analysis | Every hard prereq in `prereqs.md` has a resolution (`accepted-trade-off` / `deferred-to-supplementary` / `passed-assessment`). |
| Baseline | `baseline-map.md` exists with modality used, starting capabilities, gaps, strengths, notes. |
| Pacing | `pacing.md` records a chosen window + caveats. |
| Curriculum | `curriculum.md`, `resource-library.md`, `interleaving-map.md`, `spaced-retrieval-plan.md` all exist and are mutually consistent. |
| Unit synthesis | `units/index.md` + `units/unit-N.md` for every N. |
| Approval gate | `approval.md` exists with explicit user approval (timestamped). |
| Content gen | Every unit has lesson outlines + reading versions, PF attempts, talk session contexts, project briefs, simulations (if any), assessments. |
| Unit execution | All lessons completed (PF + lesson + talk session results written), project completed, checkpoint passed. |
| Final | `completion.md` written with final assessment results + what was demonstrated + what remains brittle. |

If the done-predicate is not met, do NOT advance. Either complete the current phase or surface the gap to the user.

## Setting `progress.md`

Always reflects current state. Schema:

```markdown
# Progress

**Course:** <slug>
**Created:** 2026-05-21
**Last updated:** 2026-05-21
**Status:** active

## Current phase
unit-execution

## Current position
- Unit 3 of 7
- Lesson 4 of 6 in this unit
- Just completed: talk session for lesson 3
- Next action: PF attempt for lesson 4

## History (newest first)
- 2026-05-21 14:02 — completed talk session lesson 3, student model updated
- 2026-05-21 13:30 — completed lesson 3 walkthrough
- 2026-05-21 13:15 — completed PF attempt lesson 3
- ...
```

Append to history every meaningful step. Keep history bounded — see `references/05-state.md` compaction rules.

## Re-engagement protocol (user ghosts mid-take-home)

If the user disappears mid-take-home project:

- On their next invocation, the agent should detect this from `progress.md` ("next action: complete project X, assigned 2026-05-10").
- Open with: "Last session I gave you the project on X. How did it go? Did you finish? Hit a wall? Want to drop it? Want a smaller version?"
- Do not silently pretend they finished. Do not silently abandon. Surface, choose.

## When to bail on a course

If the agent detects a sustained pattern of disengagement (e.g. 3+ consecutive sessions where the user starts then stops, or no return for 30+ days), it should ask:

- "We started this course on X but haven't progressed in a while. Want to (a) restart with shorter sessions, (b) pause it formally, (c) pivot the goal, (d) abandon it?"

This is not nagging — it's offering an off-ramp instead of forcing pretend-progress.
