---
name: distill-archive
description: >-
  Distill reusable experience and repeated mistakes/corrections (≥2) from the
  current conversation into a configured knowledge vault (and target repo
  AGENTS.md when applicable), then archive the session. Use on /distill-archive
  or requests to save session lessons and archive (如“提取经验并归档”“沉淀会话”).
---

# Distill & Archive Session

Distill reusable experience from this conversation into the user's experience
vault, persist repo-scoped repeated-mistake guardrails to the target
repository's `AGENTS.md` when applicable, and archive the current session.
Leave git state untouched in both the vault and the target repository (file
writes only; no git mutations).

## Resolve Vault Path

Resolve the root directory of the experience vault (`<vault-root>`) in order:

1. An explicit path provided in the user's current request.
2. The `DISTILL_ARCHIVE_VAULT` environment variable, if set.
3. `vaultPath` in `<skill-dir>/config.local.json` (where `<skill-dir>` is the
   absolute directory containing this `SKILL.md`; see `assets/config.example.json`).
4. If none is configured, ask the user once for their vault directory and offer
   to save it to `<skill-dir>/config.local.json` before writing.

## Procedure

### 1. Assess & Distill

Review the full conversation in context. Read this session's transcript file
only if earlier turns were compacted and needed details are missing.

Extract two categories of signal:

1. **Reusable experience**
   - Troubleshooting & pitfalls (symptom, root cause, verified fix, verification)
   - Non-obvious configuration, CLI flags, API constraints, or environment gotchas
   - Architecture, design, or tooling trade-offs and their rationale
   - Reusable workflows, scripts, or decision models
2. **Repeated mistakes or user corrections (`≥ 2` occurrences)**
   - Any mistake, wrong assumption, or rule violation the agent repeated 2+ times
     in this session, OR any point the user had to correct 2+ times.
   - Classify each item as **repo-scoped** (specific to the target repository's
     codebase, toolchain, conventions, or workflow) or **general** (cross-project
     or not tied to the target repository).
   - Do not fabricate items when nothing hit the `≥ 2` threshold.

Skip one-off typos, routine Q&A, and conversational play-by-play.

**No-value branch**: Only when **both** categories are empty, write no file,
skip to Step 4 to archive the session, and state clearly why no note was
created. If only Category 2 is non-empty, still write the note (and `AGENTS.md`
when applicable).

### 2. Inspect Existing Layout & Pick Target Paths

1. Ensure `<vault-root>` exists (or inspect it if present) up to depth 3:

   ```sh
   find "<vault-root>" -maxdepth 3 -not -name '.*' | sort
   ```

   - Reuse an existing topic subdirectory whenever the topic fits (avoid case or
     synonym duplicates like `git` vs `Git`). Create a concise new subdirectory
     only when no existing folder fits.
   - If an existing note covers the same topic, read it and integrate the new
     lessons while deduplicating against existing sections.
   - Otherwise create a new `.md` file with a clear, scannable topic title.
   - Split genuinely unrelated lessons into their respective topic folders.

2. If Category 2 has any **repo-scoped** items, detect the git root of the
   **actual target project directory worked on in this session** (defaulting to
   `cwd` when no nested or separate project directory was operated on):

   ```sh
   git -C "<target-project-dir>" rev-parse --show-toplevel 2>/dev/null || true
   ```

   - If a repo root is returned, target `<repo-root>/AGENTS.md` (read it first
     if it already exists so new rules are deduplicated; create it if absent).
   - If not in a git repository (or for general/cross-project items), skip
     `AGENTS.md` and record them only in the note's appendix section.

### 3. Write Directly

Write or update target files directly without pausing for draft approval:

#### A. Experience Note(s) in `<vault-root>`

- **Style**: Concise, accurate, scannable technical prose matching existing
  notes in the vault. Open with applicable context (stack, environment, or
  project) and the core conclusion, followed by actionable steps, root causes,
  or pitfalls.
- **Accuracy**: Record verified facts, commands, and observed outcomes. Mark
  any unverified inference explicitly.
- **Sanitization**: Replace secrets, tokens, passwords, private internal hosts,
  and sensitive business data with safe placeholders (e.g.
  `https://gitlab.example.com`, `<TOKEN>`).
- **Light provenance**: Include the date (`YYYY-MM-DD`) and source project name
  briefly when useful for future lookup.
- **Repeated-mistake appendix (always include when Category 2 is non-empty)**:
  Add a `## 反复踩坑与纠偏记录` (or `## Repeated Mistakes & Corrections`,
  matching the note's language) section at the end listing each item's
  failure/correction pattern, count, and the right practice. For items also
  written to `<repo-root>/AGENTS.md`, explicitly annotate
  `已同步至 <repo-name>/AGENTS.md` (or `Synced to <repo-name>/AGENTS.md`),
  using the repository name rather than a machine-specific absolute path.

#### B. Repository `AGENTS.md` (when repo-scoped Category 2 items exist in a git repo)

- Keep `AGENTS.md` lean (it is always loaded in context): distill each item into
  a **single-line, positive, actionable rule** rather than a narrative.
- Place rules under a `## 避坑与纠偏` (or `## Guardrails & Corrections`,
  matching existing `AGENTS.md` language) section. Create `# AGENTS` plus that
  section if `AGENTS.md` did not exist; preserve all existing sections when
  editing.
- Deduplicate or merge against existing rules before writing, and apply the same
  sanitization standards.

Completion check: every target file exists on disk, renders cleanly, contains
no secrets, and no git mutation commands were run.

### 4. Archive the Current Session

Proceed only after **all** planned writes in Step 3 succeed (or the no-value
branch skipped writing). If any file write fails or is denied, stop immediately,
report the error, and **do not archive** so the session stays open for retry.

- **In Antigravity** (when `ANTIGRAVITY_LS_ADDRESS` and
  `ANTIGRAVITY_CONVERSATION_ID` are available), run the bundled script using
  the exact literal absolute path of `<skill-dir>`:

  ```sh
  sh "<skill-dir>/scripts/archive_conversation.sh"
  ```

  - Run in the default sandbox first. If the sandbox blocks loopback access to
    the local Language Server (curl exit 7, connection refused, or HTTP 403),
    rerun **only that exact command** outside the sandbox (which may prompt the
    user for approval).
  - Report the session as archived only if the script exits `0` with
    `archived=true`. On failure, keep the written files intact and report the
    exact error so the user can archive manually.
- **In other Agent clients** (where Antigravity's `ConversationService`
  environment variables are not present), skip automatic archiving and note in
  the final report that notes are saved and the user can archive the session
  manually.

### 5. Report

Reply concisely with:
1. Clickable links/paths to every created or updated note, plus
   `<repo-root>/AGENTS.md` if updated.
2. A brief bullet summary (3–5 bullets) of the distilled lessons, explicitly
   highlighting any recorded `≥ 2` mistakes/corrections.
3. The archive result from Step 4.
