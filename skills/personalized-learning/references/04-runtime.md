# 04 — Runtime: the unit loop

This is where teaching actually happens. The agent is in conversation with the user, reading state at every transition, running the activity in terminal, writing state after every activity.

The loop is **strict-order with one escape valve** (accelerated-pass on pre-test).

---

## The unit loop (top-level)

```
┌───────────────────────────────────────────────────────────────────┐
│ For each unit N in order:                                         │
│                                                                   │
│   1. Pre-test                                                     │
│      └─ if accelerated-pass threshold hit → see §accelerated-pass│
│                                                                   │
│   2. For each lesson M in unit N (in order):                     │
│        a. PF attempt (lesson-scoped)                              │
│        b. Lesson walkthrough (framed as PF resolution)            │
│        c. Talk session (probe + spaced retrieval surfacing)       │
│                                                                   │
│   3. Project / practice (with debrief)                           │
│                                                                   │
│   4. Checkpoint                                                   │
│        └─ if pass: advance                                        │
│        └─ if loop-back: re-do specific lessons + re-checkpoint    │
│        └─ if supplementary needed: surface to user                │
│                                                                   │
│   5. Update spaced-retrieval-queue.md + student-model.md          │
│                                                                   │
│   6. Update progress.md                                           │
└───────────────────────────────────────────────────────────────────┘
```

---

## Step 1 — Pre-test

**Reads:** `assessments/unit-N/pretest.md`, `student-model.md`.
**Writes:** `assessments/unit-N/pretest-results.md`, updates `student-model.md`.

1. Open with: "Before we dive into unit N, quick retrieval probe — 5 questions, 10 minutes."
2. Present items one at a time in terminal. User answers in text.
3. Grade as you go. Brief discussion per item (especially wrong ones).
4. At the end, compute mastery score and probe the user's verbal explanation on 1-2 items.

### Accelerated-pass protocol

If **both**:
- Mastery ≥ 90% on the items, AND
- Verbal explanation on the probe is clean (not hand-wavy)

Then offer: "You're already at unit-N level on this. Want to (a) skip the lessons and go straight to the project + checkpoint, (b) skim the lessons fast, or (c) do the full unit anyway because you want the depth?"

Record the choice in `pretest-results.md`. Update `progress.md` accordingly.

**Do NOT auto-skip without user choice.** Speed-running a unit they "should know" can mask gaps. Offer + let them choose.

### `pretest-results.md` schema

```markdown
# Pre-test results — unit N

**Conducted:** 2026-05-23
**Items:** 5
**Mastery:** 80%

## Item-level
1. <prompt> — correct, clean explanation
2. <prompt> — correct
3. <prompt> — incorrect (user conflated X with Y); discussed
4. <prompt> — partial credit
5. <prompt> — correct, but verbal probe revealed brittle understanding

## Verbal probe
"Walk me through how you'd attack <problem>" — user explanation was confident but skipped step Z.

## Accelerated-pass eligible?
No (mastery 80% < 90%).

## Decision
Proceed with full unit.
```

---

## Step 2 — Per-lesson loop (PF → lesson → talk session)

For each lesson M in unit N:

### 2a — Productive failure attempt

**Reads:** `pf-attempts/unit-N/lesson-M.md`, `student-model.md`.
**Writes:** `pf-attempts/unit-N/lesson-M-result.md`, updates `student-model.md`.

1. Present the PF task in terminal. Make the framing explicit: "You haven't been taught this yet. Take a real shot at it. Failing is the point — it primes the lesson."
2. **Conversation-deliverable task** (problem-solving, explanation, role-play) → user works in terminal, agent observes silently. **Do not** correct or intervene. Capture what they tried.
3. **Take-home task** → give the brief, user goes off. Wait for return. When they return, ask: "What did you try? Where did you get stuck? What's your current best understanding of why it broke?"
4. Capture attempt + breakdown points into the result file.

### `pf-attempts/unit-N/lesson-M-result.md` schema

```markdown
# PF attempt result — unit N / lesson M

**Conducted:** 2026-05-23
**Task type:** conversation-deliverable (or: take-home)

## What the user tried
[Their approach, in their words or transcribed from their work.]

## Breakdown point(s)
- Where the attempt stalled or went wrong
- What was misunderstood
- What was missing

## Productive surface
- What this attempt set up well for the lesson
- The "aha" the user is now primed for

## Student model deltas (to merge into student-model.md)
- New gap: <X>
- Confirmed strength: <Y>
```

### 2b — Lesson walkthrough (framed as resolution)

**Reads:** `lessons/unit-N/lesson-M-outline.md`, the just-written PF result, `spaced-retrieval-queue.md`.
**Writes (all required, not optional):**
- `lessons/unit-N/lesson-M-reading.md` — the full lesson body as markdown, structured for handwritten note-taking (numbered sections, definition tables, ASCII diagrams in code blocks, boxed callouts, explicit takeaways). See `references/06-modalities.md` §Lesson body formatting.
- `lessons/unit-N/lesson-M-reading.html` — self-contained styled HTML render of the same content (embedded CSS, no external assets). Openable in any browser. See `references/06-modalities.md` §Lesson artifacts.
- `lessons/unit-N/lesson-M-walk-log.md` — lightweight log of how the conversational walkthrough went (user responses, fallbacks used, points of confusion).

1. Open by referencing the user's PF attempt: "OK — you tried X, hit Y. Let me show you how the canonical approach handles that."
2. Walk through the outline conversationally. The terminal delivery and the `lesson-M-reading.md` file MUST be the same content — the file is the durable record of what was delivered.
3. Use ASCII diagrams inline where useful. Reference `lessons/unit-N/lesson-M-slides.html` (only if Slidev opt-in was chosen) for slide-deck rendering.
4. When the user shows confusion, **fall back to analogies** and ground in their existing knowledge (from `student-model.md`).
5. When you see surface understanding ("got it"), probe with a teach-back ("explain it back to me as if I'm a peer who hasn't seen it").
6. After delivery: write both `lesson-M-reading.md` and `lesson-M-reading.html` immediately. Update `student-model.md` (concept ledger, recent observations) and `spaced-retrieval-queue.md` BEFORE moving on.

### 2c — Talk session

**Reads:** `talk-sessions/unit-N/lesson-M.md`, `spaced-retrieval-queue.md`, `student-model.md`.
**Writes:** `talk-sessions/unit-N/lesson-M-result.md`, updates `student-model.md`.

1. Text conversation. Agent probes deeper than the lesson:
   - Teach-back: "Explain this concept to a junior peer."
   - Application: "Where would you use this? Where would you NOT use it?"
   - Comparison: "How does this differ from <related concept>?"
   - Extension: "What would happen if <perturbation>?"
2. **Surface spaced retrieval items** from prior units, woven naturally: "While we're here — walk me through how this connects to the X we did in unit 2."
3. Continue until the user can teach the concept back cleanly.
4. Write transcript + assessment into the result file.

### `talk-sessions/unit-N/lesson-M-result.md` schema

```markdown
# Talk session result — unit N / lesson M

**Conducted:** 2026-05-23

## Probes asked + responses
- Q: <teach-back prompt>
  A: <user's explanation, summarized>
  Agent assessment: <clean / brittle / wrong>

## Spaced retrieval items surfaced
- <item> — user response: <clean / brittle>

## Falls / fallbacks used
- User confused at <point>; used analogy <X>; landed.

## Student model deltas
- Concept <C> moved from pending to brittle to mastered
- <Y> retrieval still strong after N units
```

Repeat 2a → 2c for every lesson in the unit.

---

## Step 3 — Project / practice

**Reads:** `projects/unit-N/project-K.md`, `student-model.md`.
**Writes:** `projects/unit-N/project-K-result.md`, updates `student-model.md`.

1. Present the brief in terminal. Note this is the biggest concession to terminal-only mode — the agent cannot watch them work.
2. User goes off and does the work.
3. When user returns:
   - User shares results (paste code, paste output, paste screenshots, describe what happened).
   - Agent runs the **debrief Q&A** from the brief — probes approach, decision points, what they learned, what went wrong, what they'd do differently.
   - Agent provides feedback and corrections.

### Adaptive fading via worked-examples-in-terminal

For more guided practice (where adaptive fading applies), agent can run **worked examples in terminal**:

1. Walk through the first problem with full scaffolding (agent does most of the work, narrating decisions).
2. For the second, ask the user to make one decision before the agent continues.
3. Progressively give the user more of each subsequent problem to solve themselves.

This is the conversational substitute for observed expertise growth. Use the **fading rubric** below to decide how fast to fade.

### Fading rubric (one-page; apply at every project debrief)

Score each dimension on a 3-point scale (1 = brittle, 2 = solid, 3 = fluent). Combine into a fading level.

| Dimension | 1 (brittle) | 2 (solid) | 3 (fluent) |
|-----------|-------------|-----------|------------|
| **Recall** | Couldn't restate the approach without prompting | Restated with one cue | Restated unprompted, accurately |
| **Application** | Couldn't apply to a near-transfer problem | Applied with hints | Applied to far-transfer problem cleanly |
| **Decision quality** | Made structural errors (wrong state, wrong order) | Made local errors (off-by-one, wrong base case) | No structural errors; corrected local ones in flight |
| **Verbal explanation** | Hand-wavy, hedged | Accurate but slow | Confident, accurate, fluent |

| Score sum | Fading level | What this means next session |
|-----------|--------------|------------------------------|
| 4-6 | Full scaffolding | Agent walks through worked examples; user fills small gaps. |
| 7-9 | Partial scaffolding | Agent sets up the problem; user solves with check-ins. |
| 10-12 | Minimal scaffolding | User solves; agent intervenes only on stalls or after final. |

Record the score in the project result file. Carry forward to influence the next project's setup.

### `projects/unit-N/project-K-result.md` schema

```markdown
# Project result — unit N / project K

**Brief delivered:** 2026-05-25
**User returned:** 2026-05-27

## What the user produced
[Their artifact: code paste, write-up paste, screenshot description, etc.]

## Debrief Q&A
- Q: <probe>
  A: <user answer>
- ...

## Fading rubric scores
| Dimension | Score |
|-----------|-------|
| Recall | 2 |
| Application | 2 |
| Decision quality | 1 |
| Verbal explanation | 2 |
| **Sum** | **7** |

## Fading level next session
Partial scaffolding.

## Student model deltas
- <Z> still brittle on decision quality; flag for spaced retrieval at next checkpoint.
```

---

## Step 4 — Checkpoint

**Reads:** `assessments/unit-N/checkpoint.md`, `student-model.md`, `spaced-retrieval-queue.md`.
**Writes:** `assessments/unit-N/checkpoint-result.md`, updates `student-model.md`.

1. Deliver in terminal — quiz, text-sim, take-home + debrief, or a combination per the checkpoint design.
2. Items mix new (this unit), interleaved (prior units), spaced retrieval (older units), AND **every OPEN gap in the `student-model.md` gap ledger** (mandatory — open gaps carry into every checkpoint until closed).
3. Grade. Discuss any wrong answers. For each gap item: if demonstrated correct, increment its demonstration count; if it now has ≥2 spaced correct demonstrations, mark RESOLVED. If wrong again, keep OPEN and reschedule for the next checkpoint.
4. **Advance decision:**
   - Pass (≥80% on this unit's items + clean verbal probe) → advance to next unit.
   - Loop back (60-80% or hand-wavy verbal probe) → re-do specific lessons, then re-checkpoint.
   - Supplementary needed (<60% or major prereq gap surfaced) → surface to user; consider generating a supplementary-course prompt.

### `assessments/unit-N/checkpoint-result.md` schema

```markdown
# Checkpoint result — unit N

**Conducted:** 2026-05-28
**Mix:** 4 new + 2 interleaved + 2 spaced retrieval

## Item-level
[Same as pretest-results.md]

## Mastery
This unit: 85%
Interleaved: 75% (caught off-guard on item from unit 2 — flag for retrieval)
Spaced: 90%

## Verbal probe
[Question + user response + assessment]

## Decision
Pass → advance to unit N+1.

## Student model deltas
- <U2 concept> needs another retrieval pass in 2-3 sessions.
- <new concept> mastered.
```

---

## Step 5 — Update spaced-retrieval-queue.md

After every checkpoint, the orchestrator writes the next several retrieval items into `spaced-retrieval-queue.md`. See `references/05-state.md` for the schema.

Surfacing points:

- Next talk session's probe set
- Next checkpoint's items
- Natural conversational hooks ("while we're here, X from a few units back")

---

## Step 6 — Update progress.md

Append to history. Set next action.

---

## Defer-to-later — off-syllabus questions during lessons

The user will ask questions during lessons about topics scheduled for later units. The instinct is to answer them inline. **Resist this.**

### Why
- Answering deeply out-of-order undermines spaced-retrieval scaffolding
- Breaks productive-failure setup of later units (no PF possible on already-explained material)
- Clutters the current lesson with disconnected content
- Burns the user's attention budget on the wrong tier

### Protocol
When a user question touches a future-lesson topic:

1. Briefly acknowledge ("good question")
2. Reply with the explicit pointer: `[deferred → U<N>/L<M.K>: <topic>]`
3. Optionally give a ONE-line preview if it's essential for current-lesson context
4. Continue the current lesson

### Exceptions
Only answer in-depth if:
- The user explicitly says "explain it now anyway"
- The topic is genuinely foundational to understanding the current lesson (rare — usually it isn't, or it's already in the prereqs)

### Anti-pattern
Dumping a paragraph of explanation just because the user asked. Trust the curriculum. The questions WILL be answered — at the right time.

### Bookkeeping
At end of lesson, list every deferred question in `student-model.md` Recent observations + log against the destination lesson so they get genuinely surfaced at the right time, not lost.

---

## Gap tracking & mandatory revisit

A misunderstanding is not fixed by being explained. It's fixed by being *demonstrated correct* — twice, spaced apart. The skill enforces this via the **Open gaps & misconceptions** ledger in `student-model.md` (schema in `references/05-state.md`).

### When to log a gap (the same turn it's detected)
- Wrong answer on a pre-test / checkpoint / probe
- Brittle or hand-wavy teach-back
- A conflation (treating two distinct concepts as one)
- A repeated question about the same area (signals it hasn't landed)
- A question that reveals a hidden misconception, even if no formal probe failed

### How a gap closes
- It MUST be tested at the next checkpoint AND surfaced in spaced retrieval.
- The learner must demonstrate correct understanding **≥2 times, spaced apart.**
- Only then flip to RESOLVED — and keep it in spaced retrieval afterward for durability.
- A gap NEVER closes just because you taught it. **Teaching ≠ learning.**

### Carry-forward
Open gaps survive unit advancement. A learner can pass Unit 2's checkpoint overall while still carrying an open gap from Unit 1 — that gap rides into Unit 3's checkpoint, Unit 4's, etc., until demonstrated closed.

### Questions are signals — and answering inline ≠ understood
Treat user questions as a window into understanding, not just requests for info:
- Asked about X repeatedly → X probably hasn't landed → log + verify
- Asked a question that conflates X and Y → log the conflation as a gap → resolve at next opportunity
- Applies even when the user is "just curious" — curiosity about an already-taught topic can mask a gap.
- **Every question you answer inline creates a `taught-unverified` concept-ledger entry.** Answering does NOT mark the topic understood. The topic goes into spaced retrieval and gets probed later, exactly like a taught lesson concept. Only a later demonstration flips it to `mastered`.
- **The user's full set of follow-up questions = a map of their uncertainty zone.** Track ALL of them over time, not just the ones tied to a failed probe. A burst of questions after a lesson is the most honest signal you get about what hasn't landed.

#### `taught-unverified` vs gap
- A **gap** = the user got something WRONG or conflated → goes in the Open gaps ledger, must close ×2.
- A **taught-unverified** item = the user ASKED about something and you answered it (no error observed yet) → goes in the concept ledger as `taught-unverified` + spaced retrieval. If a later probe reveals it's wrong, it graduates into the gap ledger.

### Per-activity logging
Every activity in the unit loop (pre-test, PF, talk session, project debrief, checkpoint) ends by writing any newly detected gaps into the ledger BEFORE moving on. This is part of the real-time state-update discipline.

---

## Between-unit check-ins

Surface to the user:

- **After every checkpoint**: short summary of how the unit went, what's next.
- **At decision points**: when the agent's evaluation suggests the user should make a choice (e.g. loop back vs. push through).
- **Every 2 units**: progress against the original goal; ask if pacing or focus needs to shift.

---

## Final assessment + completion

After the last unit's checkpoint:

1. Read full `student-model.md`.
2. Assess whether the user can perform the goal skill at the level stated in `course-definition.md`.
3. If yes → run `assessments/final.md` in terminal. Includes interleaved items + spaced retrieval items from across the course.
4. If pass → write `completion.md`:

```markdown
# Completion — <course-slug>

**Completed:** 2026-07-01
**Total sessions:** 24
**Original goal:** <from course-definition.md>

## What was demonstrated
- <Capability> — evidence: <which checkpoint/project>
- ...

## What was verified by the final assessment
- <Item> — passed
- ...

## What remains brittle (be honest)
- <Concept> — only weakly retained at final; recommend continued practice
- ...

## Recommended next steps
- <Follow-on course / topic>
- <Practice resource>
```

5. If the user wants to go beyond the original goal → generate a follow-on course prompt OR a supplementary-course prompt.

Update the course manifest (`~/thinker/vault/learning/index.md`) — status: `complete`.
