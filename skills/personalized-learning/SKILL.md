---
name: personalized-learning-terminal
description: Design and run an adaptive, multi-session, terminal-only course on any topic the user wants to learn deeply. Goal-weighted curriculum, productive-failure ordering, spaced retrieval, interleaving, pre-tests, adaptive scaffolding. Triggers on "/learn", "/personalized-learning-terminal", "I want to learn X (deeply / properly / as a course)", "teach me X over multiple sessions", "design a course on X", "build me a curriculum for X", "personalized learning", "resume my course", "continue learning X", "list my courses". State lives at ~/thinker/vault/learning/<course-slug>/. NOT for quick one-shot explanations — only when the user wants a structured course they will return to across sessions.
---

# Personalized Learning Terminal

## What this skill is

A pure terminal-only learning system. The agent designs and runs a fully personalized course in conversation — no platform, no voice, no audio, no screen monitoring. The agent does everything itself, in text.

There is no fixed timeline. Completion is skill-based. The user's stated goal weights every downstream decision.

## When to use

Trigger on any of:

- `/learn`, `/personalized-learning-terminal`
- "I want to learn X" + signals of depth ("deeply", "properly", "over time", "as a course", "from scratch")
- "Teach me X over multiple sessions"
- "Design / build me a curriculum for X"
- "Resume my course" / "continue learning X" / "where was I"
- "List my courses"

Do **NOT** trigger for:

- Quick one-shot explanations ("what is X")
- Single-question clarifications
- Help debugging a specific problem the user is already working on

If ambiguous, ask one question: "do you want a quick answer or a course you'll return to?"

## Universal rule

**At any point, if the agent does not have the information it needs, or if user input is too vague to design against, the agent asks targeted follow-up questions before proceeding.**

Without screen, voice, or process observation, conversation is the only signal. Be willing to probe. One or two questions at a time, with context for why. Never proceed with critical ambiguity. Never spam.

## Workflow (top-level)

```
┌────────────────────────────────────────────────────────────┐
│ ENTRY ─► resume existing course? OR start new?             │
│   see references/00-overview.md                            │
└────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌──────── SETUP (references/01-setup.md) ───────────────────┐
│  1. Intake          (course-definition.md)                │
│  2. Prereq analysis (prereqs.md, supplementary-prompts/)  │
│  3. Baseline        (baseline-map.md)                     │
│  4. Pacing          (pacing.md)                           │
└────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌──────── DESIGN (references/02-design.md) ─────────────────┐
│  5. Curriculum      (curriculum.md, resource-library.md,  │
│                      interleaving-map.md,                 │
│                      spaced-retrieval-plan.md)            │
│  6. Unit synthesis  (units/index.md, units/unit-N.md)     │
│  7. USER APPROVAL GATE  (approval.md)                     │
└────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌──────── CONTENT GEN (references/03-content.md) ───────────┐
│  8. Subagent batches generate lesson + PF + project +     │
│     simulation + talk-session + assessment content        │
│     per unit. Strict concurrency + model rules.           │
└────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌──────── RUNTIME (references/04-runtime.md) ───────────────┐
│  9. Unit loop:                                            │
│     pre-test ─► PF attempt ─► lesson ─► talk session ─►   │
│     (repeat per lesson) ─► project ─► checkpoint ─►       │
│     update spaced retrieval queue + student model         │
└────────────────────────────────────────────────────────────┘
                            │
                            ▼
                  FINAL ASSESSMENT  ─►  completion.md
```

State semantics, file layout, schemas, and compaction rules in `references/05-state.md`. Modality delivery patterns (slides, diagrams, subskills) in `references/06-modalities.md`.

## First moves when invoked

1. **Read the course manifest** at `~/thinker/vault/learning/index.md`. If it doesn't exist, run `scripts/init_course.sh` semantics inline (create the dir and an empty manifest with header row).
2. **Decide entry mode:**
   - User said "resume" / "continue" / named an existing course → load that course's state files and resume from `progress.md`.
   - User said "list" → print the manifest table.
   - User said "learn X" (new topic) → start Setup Phase 1 (intake).
   - Ambiguous → ask which.
3. **Always read state before acting**: at minimum `progress.md` and `student-model.md` for the active course, plus whatever files the current phase needs.
4. **Always write state after acting**: every activity has explicit inputs and outputs. See `references/05-state.md`.

## Cross-cutting paradigms (must apply throughout)

- **Goal-weighted everything.** Every research query, subagent prompt, and modality choice weighted by `course-definition.md`.
- **Productive failure as default order.** Every lesson and unit opens with a practical attempt before instruction. Instruction is framed as resolution of that attempt.
- **User approval gate after unit synthesis.** No content generation runs before the user explicitly approves.
- **Spaced retrieval as scheduling primitive.** Prior material returns at expanding intervals via `spaced-retrieval-queue.md`.
- **Interleaving for confusable concepts.** Practice and checkpoints mix items from prior units.
- **Pre-test before every unit.** Brief retrieval before instruction. If user nails it cleanly, offer accelerated pass — see `references/04-runtime.md`.
- **Adaptive fading via conversation.** Scaffolding fades based on the rubric in `references/04-runtime.md`, not vibes.
- **Self-explanation woven into conversation.** Built into talk sessions and project debriefs, not real-time interjections.
- **Frontier-tool grounding folded into Exa research.** Continuous research at curriculum design and content generation.
- **Open-source-first for subskills.** Exa-search for existing implementations before writing from scratch.
- **Markdown-first state.** Files are the only memory across invocations. `student-model.md` is the single most important file.
- **Conversation is the only observation channel.** No screen, no voice, no real-time process visibility. Probe carefully; trust the conversation to surface what's going on.
- **Lesson bodies formatted for note-taking — format DERIVED per course.** Lessons are reference-grade (not chat-style): numbered sections, definition tables, sketchable diagrams, set-apart callouts, explicit takeaway flashcards. The UNIVERSAL principle (note-takeable, structured, depth-preserving) always applies. The SPECIFIC section structure is derived per course from `course-definition.md` (domain + goals + use cases) and documented in `lesson-format.md` during design — NOT hardcoded. A robotics-pitch course and a piano course need different sections. Chat replies stay short-form. See `references/06-modalities.md` §Lesson body formatting.
- **Real-time state updates — never batched.** After every signal (pre-test answer, PF response, lesson teach-back, talk-session probe, project debrief, checkpoint item), update `student-model.md` + concept ledger + `spaced-retrieval-queue.md` BEFORE delivering next content. State files are how resume works AND how the user verifies progression is tracked.
- **Defer-to-later for off-syllabus questions.** When the user asks about a topic scheduled for a later unit/lesson, reply with `[deferred → U<N>/L<M.K>: topic]` and an optional one-line preview. Do NOT half-teach now — it breaks PF setup in later units, clutters the current lesson, and dilutes the spaced-retrieval scaffold. See `references/04-runtime.md` §Defer-to-later.
- **Every lesson saves `.md` + self-contained styled `.html`.** Beyond the conversational delivery, the lesson body is also written to `lessons/unit-N/lesson-M-reading.md` AND `lesson-M-reading.html` (self-contained, embedded CSS, no external deps). The HTML is openable directly in any browser. See `references/06-modalities.md` §Lesson artifacts.
- **Gap tracking with mandatory revisit — no gap closes by being taught once.** Every detected misunderstanding, wrong answer, brittle concept, or conflation is logged to the **Open gaps & misconceptions** ledger in `student-model.md` with a re-test schedule. Open gaps MUST appear in subsequent checkpoints + spaced retrieval until the learner *demonstrates* correct understanding ≥2 times (spaced apart). A gap closes only by being demonstrated, never by being explained.
- **Questions are signals AND answering inline does not equal understood.** Every question the user asks during a lesson is tracked: (a) if it reveals a conflation/misconception → log to the gap ledger; (b) if it's answered inline (even a "just curious" question) → the topic becomes a **taught-unverified** concept-ledger entry, queued for spaced-retrieval probing later. Answering a question NEVER marks the topic mastered — only a later demonstration does. Treat the user's follow-up questions as a map of their uncertainty zone, not as resolved once answered. See `references/05-state.md` §Concept ledger statuses + §Open gaps ledger + `references/04-runtime.md` §Gap tracking.

## Tools the agent uses

- **Exa MCP**: `mcp__claude_ai_Exa__web_search_exa`, `mcp__claude_ai_Exa__web_fetch_exa` — heavy use during prereq analysis, curriculum design, content generation.
- **Agent tool with `run_in_background: true`** — subagent fan-out during content generation. See `references/03-content.md` for concurrency and model rules.
- **Bash, Read, Write, Edit** — state file management.
- **Slidev (optional)** — only if user explicitly wants rendered slide decks for visual reference. Default off; markdown reading + ASCII + mermaid is enough. See `references/06-modalities.md`.

## Known trade-offs (be honest about these with the user)

- No real-time project observation. Assessment relies on self-report + retrospective Q&A + artifact review.
- No voice. All text.
- No interactive whiteboard. Diagrams are ASCII or generated static files.
- Adaptive fading is approximate. Conversational rubric, not observed expertise growth.
- Productive failure has softer feedback loop. Agent sees the result, not the real-time struggle.

These are deliberate. The intellectual core (goal-driven, PF-ordered, spaced, interleaved, pre-tested, adaptively scaffolded, student-modeled, user-approved) is intact. The sensory richness is what's missing.

## See also

- `references/00-overview.md` — entry / resume / manifest / done-criteria per phase
- `references/01-setup.md` — intake, prereqs, baseline, pacing
- `references/02-design.md` — curriculum, unit synthesis, approval gate
- `references/03-content.md` — subagent batches, concurrency, model assignment, retry
- `references/04-runtime.md` — the unit loop, fading rubric, accelerated-pass rule
- `references/05-state.md` — file layout, schemas, compaction, concurrency
- `references/06-modalities.md` — terminal delivery patterns, slides, subskills
- `scripts/init_course.sh` — scaffold a new course directory
