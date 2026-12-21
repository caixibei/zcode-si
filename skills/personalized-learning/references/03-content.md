# 03 — Content generation (subagent fan-out)

This phase runs only **after** `approval.md` exists. It generates the per-unit content the runtime will deliver. Heavy parallel subagent use; strict concurrency, write-scope, and model rules.

---

## What gets generated, per unit

For each unit (N):

| Artifact | Per | Output path |
|----------|-----|-------------|
| **PF attempt brief** | lesson | `pf-attempts/unit-N/lesson-M.md` |
| **Lesson outline (agent's teaching script)** | lesson | `lessons/unit-N/lesson-M-outline.md` |
| **Lesson reading version (long-form)** | lesson | `lessons/unit-N/lesson-M-reading.md` |
| **Lesson slides (optional, opt-in)** | lesson | `lessons/unit-N/lesson-M-slides.md` (Slidev) |
| **Talk session context** | lesson | `talk-sessions/unit-N/lesson-M.md` |
| **Project brief + debrief script + fading guidance** | project | `projects/unit-N/project-K.md` |
| **Simulation script (if any)** | sim | `simulations/unit-N/sim-K.md` |
| **Pre-test item bank** | unit | `assessments/unit-N/pretest.md` |
| **Checkpoint item bank** | unit | `assessments/unit-N/checkpoint.md` |

Plus, once per course:

| Artifact | Output path |
|----------|-------------|
| **Final assessment item bank** | `assessments/final.md` |

---

## Concurrency rule

**Cap: 3 subagents in parallel at any one time.**

This matches the user's documented limit on parallel background agents (memory: `feedback_lyceum_parallel_limit.md`). More than that breaks down — rate limits, quality issues.

Implementation:
- Group jobs into batches of ≤3.
- Launch batch with `run_in_background: true`.
- Wait for completion notifications.
- Launch next batch.

**Do NOT** spawn N subagents at once because Python or shell will let you. Respect the cap.

---

## Model assignment rule

| Subagent job | Model | Why |
|--------------|-------|-----|
| Lesson outline | Sonnet 4.6 | Long-context reads of curriculum + Exa research |
| Lesson reading version | Sonnet 4.6 | Long-form writing |
| PF attempt brief | Sonnet 4.6 | Short writing, mid-context |
| Talk session context | Sonnet 4.6 | Cross-unit context required |
| Project brief + debrief | Sonnet 4.6 | Cross-unit context required |
| Simulation script | Sonnet 4.6 | Character + scenario writing |
| Assessment item bank | Sonnet 4.6 | Many items, mid-context each |
| **Orchestration / synthesis** | **Opus 4.7** | Decision-making across all subagent outputs |

User memory: `feedback_research_agent_model.md` and `feedback_digest_model_choice.md` — Sonnet 4.6 for long-context subagent reads, Opus for orchestration. Apply explicitly via `Agent({ model: "sonnet" })`.

---

## Write-scope rule (no concurrent writes to shared files)

**Each subagent writes ONLY to its own scoped file.** Never to `student-model.md`, `progress.md`, `spaced-retrieval-queue.md`, or any other course-level shared file.

```
ALLOWED for subagents:
  pf-attempts/unit-N/lesson-M.md
  lessons/unit-N/lesson-M-*.md
  talk-sessions/unit-N/lesson-M.md
  projects/unit-N/project-K.md
  simulations/unit-N/sim-K.md
  assessments/unit-N/*.md
  (any file path that names a specific unit-N/lesson-M owned by the subagent)

FORBIDDEN for subagents (orchestrator-only writes):
  student-model.md
  progress.md
  spaced-retrieval-queue.md
  units/index.md
  curriculum.md
  approval.md
  completion.md
  index.md (course manifest)
```

The orchestrator (the main Claude turn driving this skill) is the **single writer** for shared files. Subagents read shared files freely; they never write them.

If a subagent needs to communicate state back to the orchestrator, it returns it in its final message. The orchestrator merges it into shared files itself.

---

## Idempotency + retry rule

**Every subagent job must be idempotent.**

- Before writing its output file, the subagent reads it. If it exists and looks complete (has all required sections per the relevant schema), the subagent reports "already done" and exits.
- If the file exists but is incomplete, the subagent overwrites.
- On error or partial output, orchestrator retries the same job — no special recovery state needed.

This means content gen can be interrupted and resumed. Power-cycle the laptop, kill the session, come back later — the orchestrator re-launches missing/incomplete jobs.

---

## Subagent prompt template

When spawning a subagent, the prompt should be self-contained:

```
You are generating <artifact type> for a personalized terminal-only learning course.

# Course context
[Paste course-definition.md inline.]

# Unit context
[Paste relevant units/unit-N.md section inline.]

# Curriculum context (relevant slice)
[Paste relevant slice of curriculum.md, spaced-retrieval-plan.md, interleaving-map.md.]

# Resource library
[Paste resource-library.md inline.]

# Your task
Generate <artifact> for unit N, lesson M (or project K, sim K, etc).

# Output path
Write to: <absolute path>

# Output schema
[Paste the schema for this artifact type, from references/05-state.md.]

# Idempotency
Read the output path first. If it exists and has all schema sections, report "already done" and exit. Otherwise generate fresh and write.

# Write-scope
You may write ONLY to the output path above. Do NOT touch student-model.md, progress.md, or any shared file.

# Done criteria
- Output file exists at the specified path.
- All schema sections present.
- Content goal-weighted: every choice is justified by the user's stated goal in course-definition.md.

Report back when done with a 3-line summary of what you produced.
```

---

## Verification after content gen

After all batches complete, the orchestrator runs a **completeness audit**:

```bash
# For each unit N:
#   For each lesson M in units/unit-N.md:
#     Check pf-attempts/unit-N/lesson-M.md exists
#     Check lessons/unit-N/lesson-M-outline.md exists
#     Check lessons/unit-N/lesson-M-reading.md exists
#     Check talk-sessions/unit-N/lesson-M.md exists
#   For each project K in units/unit-N.md:
#     Check projects/unit-N/project-K.md exists
#   For each sim K:
#     Check simulations/unit-N/sim-K.md exists
#   Check assessments/unit-N/pretest.md exists
#   Check assessments/unit-N/checkpoint.md exists
# Check assessments/final.md exists
```

If anything is missing, re-launch the relevant subagent. Loop until clean.

Update `progress.md`:

```markdown
**Current phase:** runtime
**Current position:** content generated for all 7 units, completeness audit passed
**Next action:** start unit 1 — pre-test
```

Read `references/04-runtime.md` to begin the unit loop.

---

## What about Exa research during content gen?

Subagents have access to Exa MCP. They should use it for:

- Concrete examples / problems / case studies to put in lesson content.
- Frontier-tool grounding for project briefs.
- Citations for the reading version.

But they should NOT re-do the curriculum-level research — that's already in `resource-library.md`. They're filling in the body content.

If a subagent surfaces a major curriculum gap (e.g. "this unit is missing a critical sub-skill"), it should report this in its final message rather than silently expand. Orchestrator decides whether to patch the curriculum and re-spawn.
