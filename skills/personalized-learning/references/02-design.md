# 02 — Design phases (Curriculum → Unit synthesis → Approval gate)

These phases run mostly **alone** (agent ↔ Exa + filesystem). The user only re-enters at the **approval gate**.

The agent **MUST ultrathink** at the synthesis steps in Phase 6. Treat that as non-optional — these are the architectural decisions everything else depends on.

---

## Phase 5 — Curriculum design

**Where:** agent works alone, no user interaction.
**Reads:** `course-definition.md`, `prereqs.md`, `baseline-map.md`, `pacing.md`.
**Writes:** `curriculum.md`, `resource-library.md`, `interleaving-map.md`, `spaced-retrieval-plan.md`.

### Step 1 — Heavy Exa research

The agent runs a research pass at the depth of a proper curriculum design. Run **5-10 Exa queries minimum**, weighted by the user's goal. Suggested query families:

| Family | Sample queries |
|--------|----------------|
| **Practitioner workflow** | "how do practitioners actually do [task] in 2026", "day-to-day workflow [role+domain]", "frontier tools [domain]" |
| **Best teaching sequences** | "how is [topic] sequenced in graduate / bootcamp / industry training", "what order do experts say [topic] should be learned" |
| **Sub-skills + dependencies** | "core sub-skills of [topic] for [goal]", "what skills compose into [target capability]" |
| **Confusable concepts** | "common confusions in [topic]", "things newcomers conflate in [topic]" |
| **Failure modes** | "where do [topic] learners get stuck", "patterns of plateaus in [topic]" |
| **Assessment patterns** | "how is [topic] tested at [target context]", "what makes a strong assessment of [skill]" |

Follow up promising results with `mcp__claude_ai_Exa__web_fetch_exa`. Save key quotes and citations into `resource-library.md` as you go.

**Goal-weighting:** if Exa returns generic results, re-query with the user's specific end goal in the prompt. Don't synthesize from generic material.

### Step 2 — Synthesize the master curriculum

Produce `curriculum.md` containing:

1. **Learning outcomes** — concrete capabilities the user will have on completion. Must map to `course-definition.md`'s target skills.
2. **Assessment design** — what evidence proves each outcome. Pre-tests, checkpoints, final.
3. **Homework + supplemental resource library** — pointer to `resource-library.md` with curated reading/videos/exercises (cited).
4. **Domain-appropriate format research** — for each outcome, the modality that best builds it *in terminal-only mode*. See `references/06-modalities.md`.
5. **Memorable anchoring design** — projects designed for memory formation through productive friction.
6. **Productive failure attempts** — per-unit + per-lesson plan.
7. **Spaced retrieval schedule** — pointer to `spaced-retrieval-plan.md`.
8. **Interleaving map** — pointer to `interleaving-map.md`.
9. **Pre-test plan** — one per unit, retrieval-focused, ≤10 min.
10. **Lesson format spec** — derive the per-course note-taking section structure from `course-definition.md` (domain + goals + use cases) and write it to `lesson-format.md`. This is the format EVERY lesson body in this course follows. Do NOT reuse another course's section list — a robotics-pitch course and a piano course need different sections. See `references/06-modalities.md` §Lesson body formatting for the derivation procedure and worked examples.

### `curriculum.md` schema

```markdown
# Curriculum: <topic>

**Generated:** 2026-05-21

## Learning outcomes
1. <Concrete capability> — assessed by: <how>
2. ...

## Assessment design
- Pre-test per unit (10-min retrieval probe)
- Checkpoint after each unit (mix of new + interleaved + spaced-retrieval items)
- Final assessment (interleaved items + spaced retrieval from across course)

## Format mapping (per outcome)
| Outcome | Primary modality | Why |
|---------|------------------|-----|
| ... | conversational walkthrough | concept-heavy, benefits from teach-back |
| ... | take-home project + debrief | hands-on, no other way in terminal |

## Memorable anchoring
- Unit 4 project: <something with productive friction the user will remember>
- Unit 6 project: <ditto>

## Productive failure plan
PF attempts open every unit and every lesson. Specifics in pf-attempts/.

## Spaced retrieval
See spaced-retrieval-plan.md.

## Interleaving
See interleaving-map.md.

## Pre-test plan
- Unit 1: 5 retrieval items on <pre-existing knowledge from baseline>
- Unit 2: 5 retrieval items on unit 1 + new probes for unit 2
- ...
```

### `resource-library.md` schema

```markdown
# Resource library

## Primary references
- <Title> by <author>, <year> — <one-line why this matters for goal> — [link]
- ...

## Articles / posts
- ...

## Videos (for agent reference during content gen, not delivered to user)
- ...

## Practice resources
- LeetCode tag: dp — filter by hard
- ...

## Frontier-tool grounding
- <Tool A> — how practitioners use it now — [link]
- ...
```

### `interleaving-map.md` schema

```markdown
# Interleaving map

## Confusable groupings
- Memoization vs. tabulation
- 1D vs. 2D state spaces
- Top-down vs. bottom-up recurrences
- ...

## Where to interleave
- Unit 3 checkpoint: mix items from unit 1 + unit 2 + new
- Unit 5 talk sessions: surface unit 2 concepts during unit 5 probes
- ...
```

### `spaced-retrieval-plan.md` schema

```markdown
# Spaced retrieval plan

## Per-concept return schedule (expanding intervals)
| Concept | First taught (unit/lesson) | Returns at |
|---------|----------------------------|------------|
| overlapping subproblems | 1/1 | 1/3, 2/2, 4/3, 7/1 |
| state-space design | 1/2 | 2/1, 3/2, 5/3, 7/2 |
| ... | ... | ... |

## Surface points
- Talk session probes
- Checkpoint items
- Natural conversational hooks ("while we're here, walk me through X")
```

### Done predicate
All four design files exist and are mutually consistent (cross-references resolve, no orphan concepts).

---

## Phase 6 — Unit synthesis (ULTRATHINK)

**Where:** agent works alone. ULTRATHINK during synthesis.
**Reads:** all Phase 5 outputs + setup files.
**Writes:** `units/index.md`, `units/unit-N.md` for every N.

### What the agent does

1. **Read** all Phase 5 outputs end-to-end.
2. **Ultrathink** across the full curriculum:
   - What's the right unit count? (Usually 5-9. Goal-weighted.)
   - What's the right unit ordering? (Foundation → composition → application, with PF entering each step.)
   - Where do checkpoints sit?
   - Where do PF attempts go (per unit + per lesson)?
   - How do spaced retrieval and interleaving thread through?
   - Where do projects live? (Usually one per 1-2 units.)
   - Where do simulations live (if any)?
3. **If synthesis surfaces a gap** (e.g. "I need to know what tools the practitioner uses in step 4 of their day"), call additional Exa research before continuing. Don't paper over.
4. Write `units/index.md` — the unit-level skeleton.
5. Write `units/unit-N.md` — full detail per unit.

### `units/index.md` schema

```markdown
# Unit index

| # | Title | Goal | Lessons | Project? | Checkpoint? | Approx pacing |
|---|-------|------|---------|----------|-------------|---------------|
| 1 | DP foundations | Recognize and solve canonical 1D DP | 4 | mini-project | yes | week 1 |
| 2 | 2D DP | Solve grid/matrix DP problems | 4 | mini-project | yes | week 2 |
| 3 | State design | Design state spaces from problem statements | 5 | big project | yes | week 2-3 |
| ... | ... | ... | ... | ... | ... | ... |

## Course-level pacing fit
Aligned with pacing.md (6 weeks, 3-4 sessions/week, 45-60 min sessions).

## Spaced retrieval threading
Per spaced-retrieval-plan.md.

## Interleaving threading
Per interleaving-map.md.
```

### `units/unit-N.md` schema

```markdown
# Unit N: <title>

**Goal:** <one-sentence unit goal, mapped to a learning outcome>
**Maps to outcome(s):** <from curriculum.md>

## Pre-test
- 5 retrieval items
- Tests: <which concepts from prior units + this unit's assumed-knowledge>
- Accelerated-pass threshold: 90%+ correct AND clean verbal explanation on a probe
  → if hit, see references/04-runtime.md for accelerated-pass protocol

## Lessons (in order)
| # | Concept | PF attempt | Talk session focus | Spaced retrieval surfaced |
|---|---------|------------|---------------------|---------------------------|
| 1 | <concept> | <task> | <probes> | <prior items> |
| 2 | ... | ... | ... | ... |

## Project / practice
- Brief: <one-line>
- Deliverable: <what the user produces>
- Debrief script: see projects/unit-N/project-1.md

## Checkpoint
- Mix: <how many new + interleaved + spaced retrieval items>
- Format: <quiz / text-sim / take-home + debrief>
- Pass criteria: <concrete>

## Connections
- Builds on: units <list>
- Feeds into: units <list>
```

### Done predicate
`units/index.md` + one `units/unit-N.md` per N exist. Cross-references to curriculum + spaced retrieval + interleaving all resolve.

---

## Phase 7 — User approval gate (HARD STOP)

**Where:** terminal, agent talks to user directly.
**Reads:** all design files.
**Writes:** `approval.md`.

This is the only point between intake and runtime where the user re-enters the loop. **Do not proceed to content generation without explicit approval.**

### What the agent does

1. **Present the full unit structure** in terminal:
   - Read out `units/index.md` table.
   - Walk through each unit briefly (1-2 sentences each).
   - Show where checkpoints sit, where PF goes, where projects live.
   - Show how spaced retrieval and interleaving thread through.
   - Show what the user is committing to (pacing + total session count).
2. **Push past "looks good."** Ask specific questions:
   - "Anything you want to add to unit 4 or pull from it?"
   - "Does the unit 3 project look like something you actually want to do?"
   - "Is the pre-test cadence too much / too little?"
3. **Iterate** if the user requests changes — rewrite the relevant files, re-present.
4. **Capture explicit approval** with a timestamp.

### `approval.md` schema

```markdown
# Approval

**Approved by user on:** 2026-05-21 14:33
**Approved structure version:** v1 (after 2 iterations)

## What was approved
- Unit count: 7
- Total estimated sessions: 22
- Pacing: 6 weeks, 3-4 sessions/week
- Projects: 4 (units 2, 3, 5, 6)
- Approval scope: full curriculum and unit structure as of 2026-05-21 14:33

## Iteration history
- v0 → user asked to drop unit on bitmask DP (low ROI for trading interviews)
- v1 → user approved
```

### Done predicate
`approval.md` exists with explicit timestamp. No content generation may start until this file exists.

---

## Transition out of design

After approval, update `progress.md`:

```markdown
**Current phase:** content-generation
**Current position:** approval received, ready to spawn subagent batches
**Next action:** Phase 8 — content generation per unit
```

Then read `references/03-content.md`.
