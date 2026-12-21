# 06 — Modalities: how the agent delivers content in terminal

The agent has only text and the user's terminal. This file specifies what to use for what.

---

## Delivery hierarchy

```
For any concept the agent needs to present:

  Conversation (default)
       │
       ├─ Concept is verbal/conceptual → just talk it through
       ├─ Concept needs a diagram      → ASCII first, mermaid if complex, generated PNG only if needed
       ├─ Concept needs a long form    → offer the reading version (already generated)
       └─ User wants slides            → point to lesson-M-slides.html (only if Slidev opt-in was chosen)
```

**Default to conversation.** ASCII diagrams inline beat shipped files most of the time. Use richer formats only when the concept genuinely needs them.

---

## Lesson body formatting — note-takeable, format DERIVED per course

The lesson body (delivered in terminal AND saved to `lesson-M-reading.md` AND rendered to `lesson-M-reading.html`) is **NOT a chat reply.** It is structured reference material the learner can transcribe into notes — in a format that makes sense FOR THEIR domain, goals, and use cases.

### Universal principles (ALWAYS apply, every course)

- **Note-takeable, not prose-flowing.** Numbered/headed sections, visually distinct.
- **Definitions in tables**, not inline prose (when the domain has definitions).
- **Diagrams in fenced code blocks** — sketchable by hand (when the domain has structure to diagram).
- **Set-apart callouts** for the highest-value items.
- **Explicit takeaways** at the end — flashcard-grade one-liners.
- **Same depth as chat or MORE** — trade prose for structure, NEVER depth.
- **Chat replies are exempt** — clarifying / scoring / scheduling messages stay short-form. Only the lesson body is reference-grade.

### The SPECIFIC section structure is DERIVED per course — never hardcoded

During design (Phase 5), the agent derives a lesson-format spec tailored to the course's domain + goals + use cases (from `course-definition.md`) and writes it to `lesson-format.md`. Every lesson in that course then follows that spec consistently.

**Do NOT copy one course's section list onto another.** A robotics-pitch course, a piano course, and an organic-chemistry course need different sections. The note format must serve the learner's actual job.

### Worked examples of domain-derived formats

| Course (domain + goal) | Section structure that fits |
|------------------------|------------------------------|
| Robotics + investor pitch | PF scored · definition · etymology · diagram · tier table · disambiguation · **pitch hook** · misconceptions · takeaways · teach-back |
| Piano (performance) | warmup · today's technique · piece breakdown by measures · practice loop · common mistakes · record-and-review · next-session goal |
| Organic chemistry (exam) | mechanism diagram · reaction-conditions table · worked example (arrow-pushing) · pitfalls · practice problems · spaced-recall set |
| Negotiation (deal-making) | scenario · principle · script template · sample role-play transcript · phrases-to-use / phrases-to-avoid · debrief questions |
| Calculus (proof fluency) | intuition · formal definition · worked example (step-by-step) · proof sketch · practice set · common errors |

The robotics format is documented in that course's `lesson-format.md` and was the original instance this rule was derived from — treat it as ONE example, not THE template.

### How to derive the format (Phase 5 step)

1. Read `course-definition.md` — domain, depth, end goal, target skills, goal-weighting.
2. Ask: what does the learner DO with each lesson? (Pitch? Sit an exam? Perform? Ship code? Hold a conversation?)
3. Ask: what artifacts feed that job? (Pitch lines? Worked examples? Scripts? Proofs? Practice problems?)
4. Ask: what does the baseline say about how THIS learner takes in information? (Diagrams-first? Worked-examples-first? Analogy-heavy?)
5. Compose the section list from those answers. Document in `lesson-format.md`.
6. Apply consistently across the course. Revisit at any 2-unit boundary if the format isn't serving the learner.

### Why derive instead of hardcode

A "pitch hook" section is gold for a founder learning to sell into a market; meaningless for someone learning to sight-read music. "Etymology" matters for vocabulary-heavy fields; useless for pure procedural skills. Hardcoding one template over-fits to whoever the skill was last used by. `course-definition.md` already captures the learner's actual job — derive the note format from it.

---

## Lesson artifacts — `.md` AND `.html` per lesson (BOTH REQUIRED)

Every lesson body delivered in terminal MUST also be written to two files in `lessons/unit-N/`:

1. **`lesson-M-reading.md`** — the full lesson body as markdown (per §Lesson body formatting above)
2. **`lesson-M-reading.html`** — self-contained styled HTML render of the same content

### HTML requirements
- **Single self-contained file** — embed all CSS, no external assets, no CDN, no web fonts
- **Modern minimal stylesheet** — good typography, max-width ~760–780px, generous line-height
- **System font stack** — `-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif`
- **Distinct visual hierarchy** for h1 / h2 / h3
- **Tables** styled with subtle row banding + header background
- **`<pre><code>`** for ASCII diagrams with subtle background, monospace, scrollable
- **Boxed callouts** with distinct treatment per type (pitch hook / misconception / key insight)
- **Openable directly:** `open lessons/unit-N/lesson-M-reading.html`

### Stylesheet template (use this as the starting CSS, customize colors only)

```css
:root {
  --bg: #fdfdfd; --fg: #1c1c1e; --muted: #6b6b6b;
  --accent: #2a5d8f; --accent-bg: #eef4fa; --border: #e4e4e4;
  --code-bg: #f5f5f7;
  --callout-warn: #fff8e8; --callout-warn-border: #d4a437;
  --callout-pitch: #f3eafc; --callout-pitch-border: #8a5cb8;
  --callout-misc:  #fff0f0; --callout-misc-border:  #d75e5e;
}
body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
  background: var(--bg); color: var(--fg); max-width: 780px; margin: 0 auto;
  padding: 3rem 1.6rem 6rem; line-height: 1.65; font-size: 16.5px; }
h1 { font-size: 2rem; border-bottom: 2px solid var(--accent); padding-bottom: 0.4rem; }
h2 { font-size: 1.35rem; color: var(--accent); margin-top: 2.5rem; }
h3 { font-size: 1.1rem; margin-top: 1.8rem; }
table { width: 100%; border-collapse: collapse; margin: 1rem 0; font-size: 0.93rem; }
th, td { padding: 0.55rem 0.8rem; border: 1px solid var(--border); }
th { background: var(--accent-bg); color: var(--accent); }
tr:nth-child(even) td { background: #fafafa; }
pre { background: var(--code-bg); padding: 1rem 1.2rem; border-radius: 6px;
  overflow-x: auto; font-size: 0.82rem; border: 1px solid var(--border); }
blockquote { padding: 0.7rem 1.2rem; border-left: 4px solid var(--accent);
  background: var(--accent-bg); }
.callout { border: 2px solid var(--callout-warn-border); background: var(--callout-warn);
  border-radius: 6px; padding: 0.9rem 1.2rem; margin: 1.2rem 0;
  font-family: "SF Mono", Menlo, monospace; font-size: 0.88rem; white-space: pre-wrap; }
.callout.pitch { background: var(--callout-pitch); border-color: var(--callout-pitch-border); }
.callout.misc  { background: var(--callout-misc);  border-color: var(--callout-misc-border); }
.takeaway { background: var(--accent-bg); padding: 1rem 1.5rem; border-radius: 6px;
  border-left: 4px solid var(--accent); }
```

### Why both files
- `.md` = source of truth; searchable, re-renderable, user-editable
- `.html` = immediately viewable in any browser; survives session end; fixed presentation
- Together = durable, transcribable, shareable record per lesson

### Slides remain opt-in
Slides (`lesson-M-slides.md` + `.html` via Slidev) are **opt-in only** per §Slides below. The required deliverables are `.md` + `.html` reading files; slides are extra.

---

## ASCII vs. Mermaid vs. generated image

| Format | When to use | Cost |
|--------|-------------|------|
| **ASCII art inline** | Simple structure: trees, boxes, flowcharts, state machines, tables. | Free, fits in terminal. |
| **Mermaid** | Complex flowcharts, sequence diagrams, ER diagrams that ASCII can't capture cleanly. | User has to view in a renderer (most modern terminals show it via plugins; otherwise paste into mermaid.live). |
| **Generated PNG/SVG** | Real plots (function curves, data viz), photo-realistic, or hand-drawn-feel illustrations where the visual itself is the lesson. | File generated under `lessons/unit-N/assets/`; user opens externally. Should be rare. |

**Default to ASCII.** The user has dyslexia (per CLAUDE.md) but they're a heavy terminal user and explicitly want visuals. Boxes, arrows, and tables in monospace work very well for them.

### ASCII patterns to lean on

- **Box-arrow flow:**
  ```
  [input] → [transform] → [output]
              │
              └─ side effect
  ```
- **Tree:**
  ```
  root
  ├── left
  │   └── leaf
  └── right
  ```
- **Decision diamond:**
  ```
            ┌─ yes → action A
  [cond?] ──┤
            └─ no  → action B
  ```
- **State diagram with arrows:**
  ```
  pending ─► in_progress ─► completed
                │
                └──► blocked
  ```
- **Tables for trade-offs** — already used heavily in these reference docs.

---

## Slides (optional, opt-in)

Slides are **off by default** in v0.1.0.

If the user explicitly asks "generate slides I can flip through" or "I want a deck for unit X," the agent uses **Slidev** to render the markdown source.

### Setup (one-time, only if user opts in)

```bash
# In the course directory
npm install -g @slidev/cli @slidev/theme-default
```

If npm/node isn't available, fall back to plain markdown reading. Don't block on Slidev.

### Generating a deck

The `lessons/unit-N/lesson-M-slides.md` file is Slidev markdown — generated during content gen, sitting on disk unrendered. To render:

```bash
slidev build lessons/unit-N/lesson-M-slides.md --out lessons/unit-N/lesson-M-slides.html
```

User opens `lesson-M-slides.html` in a browser.

### Why opt-in

- Adds a node toolchain dependency the user may not want.
- The reading version (`lesson-M-reading.md`) already covers the "I want to read it instead" use case.
- The conversational walkthrough is the primary lesson format. Slides are for asynchronous review, not for driving the lesson.

---

## Video material (for agent research, never delivered to user)

The agent doesn't deliver video. But during research (Phase 5 — curriculum design, and during content gen), great YouTube lectures are valuable sources.

**Tools for transcribing:**

- **`/yt-transcript` skill** — already installed locally. Use for any YouTube URL. ~1s via youtube-transcript-api, yt-dlp fallback.
- **Whisper (faster-whisper / whisper.cpp / MLX Whisper)** — only if `/yt-transcript` fails on a specific video.

The agent extracts transcripts → pulls quotes / structure / good examples → folds into `resource-library.md` and lesson content. The user never sees the video.

---

## Image generation (for visuals)

If a lesson genuinely needs a generated image (e.g. a plot, a diagram too complex for ASCII), the agent has several paths:

1. **Mermaid** — preferred. Markdown source lives in `lessons/unit-N/lesson-M-reading.md` (or wherever) inside a `\`\`\`mermaid` block. Renders in many viewers.
2. **Matplotlib / Python** — for plots over data. Generate with a small script, save to `lessons/unit-N/assets/`.
3. **External LLM image gen** — last resort, only if visual is the lesson. (Rare; PoC version should avoid.)

Avoid bundling images that aren't pedagogically critical. Every asset is a thing the user has to open in another window.

---

## TTS — not in this version

No text-to-speech. Everything is text. If the user asks for audio:

- "This version is text-only. Audio is in the platform version we'd build next. For now, want me to point you to the reading version you can read at your own pace?"

---

## Open-source subskill catalog (for content gen)

| Need | Tool | Notes |
|------|------|-------|
| Slides | **Slidev** | https://github.com/slidevjs/slidev — primary, markdown-first |
| Slides (alt) | reveal.js | https://github.com/hakimel/reveal.js — HTML-based |
| Slides (PPTX) | md2pptx | https://github.com/MartinPacker/md2pptx — only if PPTX needed |
| Slides (PPTX, education) | Slideforge | https://github.com/mdmurphy822/Slideforge — speaker notes |
| Video transcription | `/yt-transcript` skill | already installed locally; preferred |
| Video transcription (alt) | Whisper (faster-whisper / whisper.cpp / MLX Whisper) | local, offline |
| Diagrams (programmatic) | Mermaid | renders in many viewers, no install for source |

**Search Exa before defaulting.** These are the floor, not the ceiling. If something newer exists at the time of use, prefer it.

---

## Modality decision per outcome

When the agent designs `curriculum.md` (Phase 5), it maps each learning outcome to a primary modality. Use this table as a starting point — override with goal-weighted judgment:

| Outcome type | Default modality | Notes |
|--------------|------------------|-------|
| Conceptual understanding | Conversational lesson + talk session | Teach-back is the assessment vehicle. |
| Pattern recognition | PF attempt → lesson → spaced retrieval | Multiple exposures across units. |
| Procedural skill | Take-home project + debrief | Worked-examples-in-terminal for guided practice. |
| Verbal explanation under pressure | Text-based simulation | Agent roleplays interviewer / counterparty. |
| Long-term retention | Spaced retrieval queue + interleaved checkpoints | Bake into runtime, not a special activity. |
| Domain workflow / tooling | Project brief that uses the tool + frontier-tool grounding from resource-library | User uses the real tool, reports back. |

---

## Cross-cutting reminders for runtime delivery

- **One concept at a time.** Don't dump three concepts in one lesson walkthrough. Even if the source material does.
- **Pause for teach-back often.** Surface understanding ≠ understanding.
- **Use the user's own examples.** When they bring up a real situation from their work or interview prep, prefer their example over textbook ones.
- **Be honest about the format's limits.** If a concept genuinely needs to be drawn/animated/heard, say so and offer the closest text alternative — don't pretend ASCII is sufficient.
- **Visuals everywhere they help.** The user's CLAUDE.md is explicit: short sentences, headlines + bullets, ASCII diagrams, tables. Apply throughout the entire course.
