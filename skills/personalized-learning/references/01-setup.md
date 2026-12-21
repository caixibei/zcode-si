# 01 — Setup phases (Intake → Prereqs → Baseline → Pacing)

All four phases run in conversation, in the terminal. Each ends with a specific file written. Universal follow-up rule applies throughout: if input is too vague to design against, ask.

---

## Phase 1 — Intake

**Where:** terminal, agent talks to user directly.
**Reads:** none.
**Writes:** `course-definition.md`.

### What the agent does

1. Open with a brief framing (one paragraph max): what the system does, what to expect, that completion is skill-based not time-based.
2. Ask the four core questions in natural flow (not as a numbered survey):

| # | Question | What concreteness looks like |
|---|----------|------------------------------|
| 1 | **Topic** — what do you want to learn? | "dynamic programming" is fine; "coding" is not. |
| 2 | **Depth** — how deeply? | working overview / applied mastery / original-work capability / interview-ready / something else |
| 3 | **End goal** — what do you want to be able to *do* when done? | "pass the DP round at a trading firm interview" is concrete; "be good at DP" is not. |
| 4 | **Target skills/applications** — what specific capabilities? | "solve LeetCode hard DP problems in ≤30 min without help, explain the recurrence aloud, recognize the DP pattern in novel problems within ≤2 min" |

3. **Evaluate concreteness after each answer.** Probe especially on Q3 and Q4 — these weight every downstream decision. Push past "I just want to be good at it." Get concrete artifacts the user could be tested against.

### `course-definition.md` schema

```markdown
# Course definition

**Created:** 2026-05-21
**Course slug:** dp-for-trading-interviews

## Topic
Dynamic programming.

## Depth
Interview-ready. Should be able to solve unseen problems under time pressure, not just recognize textbook ones.

## End goal
Pass the DP round in trading-firm SWE interviews within the next 2 months.

## Target skills (concrete capabilities)
- Solve LeetCode hard DP problems in ≤30 min without hints.
- Explain the recurrence and state-space aloud while solving.
- Recognize the DP pattern in a novel problem within ≤2 min of reading.
- Convert top-down recursive solutions to bottom-up iterative ones fluently.
- Spot common DP pitfalls (off-by-one in state, wrong base case, memo dimension errors).

## Goal-weighting notes
- Interview pressure → speed and verbal explanation matter, not just correctness.
- Trading firms → likely 1D / 2D classic DP; less likely to need bitmask or digit DP.
```

### Done predicate
All four fields populated with concrete content. If anything is hand-wavy, the agent has not finished Phase 1.

---

## Phase 2 — Prereq analysis (weighted)

**Where:** agent researches alone via Exa, then talks to user in terminal.
**Reads:** `course-definition.md`.
**Writes:** `prereqs.md`, optionally `supplementary-prompts/<prereq-slug>.md`.

### What the agent does

1. **Research via Exa.** Multiple targeted queries:
   - "what foundations practitioners assume for [topic + goal]"
   - "what's structurally required vs. commonly skipped for [topic]"
   - "common knowledge gaps that trip up newcomers to [topic + goal]"
   - Follow up the best results with `mcp__claude_ai_Exa__web_fetch_exa`.
2. **Synthesize a weighted prereq list**, weighted by the user's goal:
   - **High-level prereqs** — surface understanding is fine.
   - **Hard prereqs** — must deeply understand.
3. **In terminal**, present the list with one-line explanations of why each matters *for this goal* (not generically).
4. **Probe the user's understanding** with concrete questions per hard prereq. Not "rate yourself 1-5." Ask for explanation or application. Follow up if answers are hand-wavy.

### Handling gaps in hard prereqs

For each gap, present three options:

| Option | What it means | When to recommend |
|--------|---------------|-------------------|
| **A — Accept trade-off** | Agent writes an explicit briefing of where understanding will be brittle. User acknowledges and proceeds. | When the gap is narrow and the user's goal can tolerate it. |
| **B — Supplementary prompt** | Agent generates a self-contained prompt the user can use to spawn a *separate* course in another skill invocation. | When the gap is deep and would derail the main course. |
| **C — Focused assessment** | Agent runs a deeper text-based assessment of the prereq in terminal (quiz + open-ended + small reported-back task). Results inform A-vs-B. | When the agent isn't sure how deep the gap actually is. |

### `prereqs.md` schema

```markdown
# Prerequisites

## High-level (surface OK)
- Big-O notation
- Basic recursion

## Hard (must deeply understand)
- [x] Recursion + call-stack reasoning — passed probe (explained tail vs. body recursion correctly)
- [ ] Memoization vs. tabulation distinction — gap detected
  - Resolution: B (supplementary prompt)
  - File: supplementary-prompts/memoization-vs-tabulation.md
- [x] Time/space complexity of recursive trees — passed probe (computed T(n) for fibonacci correctly)
- [ ] Loop invariants + iterative state evolution — gap detected
  - Resolution: A (accepted trade-off)
  - Briefing: user will be slower on bottom-up conversions, may need scaffolding in unit 4.
```

### Supplementary prompt schema

`supplementary-prompts/<prereq-slug>.md`:

```markdown
# Supplementary course prompt: <prereq>

**Generated:** 2026-05-21
**For main course:** dp-for-trading-interviews

## Context
The user is doing a personalized terminal-only course on dynamic programming aimed at trading-firm interviews. They have a hard-prereq gap on <prereq>.

## What the gap is, concretely
[Specific evidence from the conversation. Quotes if available.]

## What they need to know (depth)
[Concrete capabilities they should reach before re-entering the main course.]

## Recommended modalities
[Conversational, problem-based, take-home — whichever fits.]

## How to use this prompt
Paste this entire file into a fresh /personalized-learning-terminal invocation. The agent will run a focused mini-course on this prereq only.
```

### Done predicate
Every hard prereq in `prereqs.md` has a checkbox status (`[x]` passed, `[x]` accepted trade-off, or `[x]` deferred to supplementary). No unresolved hard prereqs.

---

## Phase 3 — Baseline assessment

**Where:** entirely in terminal.
**Reads:** `course-definition.md`, `prereqs.md`.
**Writes:** `baseline-map.md`.

### What the agent does

1. **Present baseline options** adapted for terminal-only:

| Modality | When it fits |
|----------|--------------|
| **Open-ended problem set** | Knowledge-heavy, analytical domains. Agent presents problems, user solves in text, agent grades and probes. |
| **Text-based roleplay/sim** | Conversational goals (negotiation, interviewing, sales, teaching). Agent plays counterparty, user responds. |
| **Take-home mini-project + debrief** | Hands-on skills (coding, design, writing). User does it off-platform, returns, walks the agent through. |
| **Mix** | Most realistic for complex goals. |

2. **Recommend** the modality that surfaces the best signal for the user's goal, with explanation. User chooses (can override).
3. **Run the baseline.** For take-home, give the brief and wait — when user returns, do the debrief.
4. **Synthesize results** into a baseline map. Not a grade. A structured representation of where the user is *today*.

### `baseline-map.md` schema

```markdown
# Baseline map

**Conducted:** 2026-05-21
**Modality:** open-ended problem set (3 problems) + verbal explanation probe

## Starting capabilities (evidence-backed)
- Can recognize when a problem has overlapping subproblems (probed on coin change — identified immediately).
- Can write top-down memoized solutions for 1D DP (solved House Robber correctly).
- Strong on translating English problem statements to formal recurrences.

## Gaps observed
- Bottom-up iteration: solution to House Robber was top-down only; said "I don't usually think iteratively first."
- 2D DP: stalled on Unique Paths; got the state space wrong twice before correcting.
- Verbal explanation under time pressure: explanations got vague when asked to walk through faster.

## Strengths to leverage
- Strong math background (mentioned engineering degree). Lean into formal recurrence notation.
- Comfortable with recursion. PF attempts can start with recursive framing.

## Notes
- User reported "I prefer to think before writing" — pace allows it; don't push for instant typing.

## Transcript (inline)
[Q1 prompt + user's answer]
[Q2 prompt + user's answer]
[Q3 prompt + user's answer]
[Verbal probe + user's response]
```

### Done predicate
`baseline-map.md` written with all sections.

---

## Phase 4 — Pacing

**Where:** terminal, agent talks to user directly.
**Reads:** `course-definition.md`.
**Writes:** `pacing.md`.

### What the agent does

1. **Briefly explain spacing science** in plain language: distributed practice beats massed practice, retention is the goal, compressed timelines cost retention even if they hit short-term performance.
2. **Ask the user to choose** a pacing window from these (or define their own):

| Pacing | Description | Retention implication |
|--------|-------------|------------------------|
| **Spaced (recommended)** | Over a user-chosen span (e.g. 6 weeks for this goal). Lessons spread out; spaced retrieval baked in. | Strong retention. |
| **Compressed** | Short window (e.g. 1 week). Spaced retrieval still applied but at compressed intervals. | Weaker retention; agent must note this and offer a 30-day review pass after. |
| **Self-paced** | No external clock. User shows up when they want. | Retention depends on consistency; agent surfaces gentle reminders if gaps grow. |

3. **Note retention caveats explicitly** if user picks compressed. Don't moralize; just inform once.

### `pacing.md` schema

```markdown
# Pacing

**Chosen:** spaced
**Window:** 6 weeks (target end: 2026-07-02)
**Sessions per week (user's intent):** 3-4
**Session length (user's intent):** 45-60 min

## Caveats noted
- None — chose spaced.

## Spaced-retrieval intervals (derived)
- Same-unit return: next session
- Cross-unit return: ~3-5 sessions later, then ~10-15 sessions later

## Renegotiation policy
At every 2-unit boundary, agent asks if pacing is still working. User can shift at any time.
```

### Done predicate
`pacing.md` exists with chosen window + caveats (if any) + derived intervals.

---

## Transition out of setup

After Phase 4, update `progress.md`:

```markdown
**Current phase:** design
**Current position:** ready to start curriculum design
**Next action:** Phase 5 — heavy Exa research and curriculum synthesis
```

Then read `references/02-design.md`.
