---
name: prototyping-project-setup-wizard
version: 0.9.1
description: "Use this skill when the user has cloned a near-empty repo (containing little more than this skill file) and wants to stand up a new prototyping project from it. Trigger whenever the user says 'set up this project', 'set up the repo', 'scaffold a prototyping project', 'initialise this project', 'bootstrap the repo', 'run the setup wizard', 'turn this into a project', 'get this repo ready', 'start a new prototype project here', or points at an empty/skeleton repo and asks to configure it. The skill runs an environment preflight (Unix shell + Python 3 + git, asking only if something is missing) then a comprehensive interactive interview (starting from scratch vs an existing coded design system, tech stack, target agent runtimes, MCP/tool servers needed, source-document ingestion including cloud connectors like Google Drive, test framework, database/server needs and a recommended deployment platform with its CLI installed, imported skills pinned from a git repo, git remote, branch-naming prefixes), then writes the full project structure and boilerplate (a project README that replaces the cloned seed's README, lean AGENTS.md + thin CLAUDE.md pointer, .gitignore, .mcp.json, .skills.json, wiki knowledge base, test scaffold) and populates it — decompiling its own embedded conventions into a lean AGENTS.md of summary rules that wikilink to atomic detail nodes under wiki/conventions/, and ingesting briefs/documentation into an atomic wiki knowledge graph (raw/ -> wiki/). This is a self-decompiling bootstrap: the skill is the seed; on first run it rewrites its convention payload into the repo as a knowledge graph and then offers to remove itself (on confirmation) since it is no longer needed afterward. The skill includes an embedded Python validator — run it against the scaffolded repo, every time, before confirming completion. Do NOT use this skill to add features to an already-set-up project; it is a one-time bootstrap."
---

# prototyping-project-setup-wizard

## Purpose

Turn a freshly-cloned, near-empty repo (containing little more than this skill file) into a fully-scaffolded prototyping project: an LLM-maintained wiki knowledge base, a lean portable instruction file, test scaffolding, dependency manifests, and ingested source documentation — all conforming to a stable set of reusable conventions.

The skill is a **self-decompiling bootstrap**. It carries its entire convention payload inline (the summary rules, the atomic detail nodes, the boilerplate templates, and the validator). On first run it interviews the user, then *writes that payload out into the repo* as a working knowledge graph and supporting structure. After a successful run the repo is self-contained and no longer depends on the skill — the skill has "decompiled itself" into the project, and the final step (Procedure step 14) **offers to remove it** so the framing is literal rather than figurative. Removal is on user confirmation, never silent; declined, the skill sits dormant.

## Principles

Three ideas govern the whole design. They are the same ideas the scaffolded project will go on to follow, which is why the skill embeds them rather than inventing setup-only rules.

- **Separate intent from wiring.** The portability lesson from [[Making an Agent Harness Portable]]: write capability-relative ("run the test suite"), not tool-relative ("call the Bash tool"); inject paths, secrets, and model names at the host boundary; keep one canonical `AGENTS.md` with thin per-host pointers. The wizard's outputs obey this so the resulting harness moves cleanly between runtimes (Claude Code, Codex, Cursor, Copilot, in-house). **This skill's own Procedure obeys it too** — steps are written capability-relative (e.g. "ask the user via your structured-question mechanism", "present the files to the user", "get today's date"), naming no host-specific tool, so the wizard itself runs under any agent runtime, not only the one it was authored in. The only hard runtime assumptions are a filesystem, a shell, and a Python interpreter for the validator — all declared up front in *When to Use*.

- **`AGENTS.md` is a thin Map of Content (MOC), not a manual.** Detail lives in many small, cross-linked wiki nodes — one fact / one convention per page, `[[wikilinked]]`, catalogued in `index.md`, with an append-only `log.md`. `AGENTS.md` is a **map of content**: a one-line summary rule per convention, each wikilinking to its detail node, and nothing more. It tells the agent *what* the rules are and *where* the detail lives; it never holds the detail itself. This keeps the always-in-context instruction file lean and forces progressive disclosure — the agent *fetches* the relevant convention node on demand rather than carrying a monolithic ruleset every turn. The ingested source documents become atomic nodes the same way, and `index.md` is itself a MOC over them.

- **Traceability.** Every wiki claim traces to a `raw/` source; every convention summary in `AGENTS.md` traces to a detail node; every setup decision traces to a dated `log.md` entry recording the choice and its rationale. This is what makes the scaffold auditable and the conventions reusable rather than cargo-culted.

### What gets decompiled where

| Payload | Lands at | Shape |
|---|---|---|
| Convention **summaries** | `AGENTS.md` (MOC) | One terse rule each + `[[wikilink]]` to detail. Always in context; a map, not the territory. |
| Convention **detail** | `wiki/conventions/*.md` | One atomic node per convention, cross-linked. Fetched on demand. |
| Host pointer | `CLAUDE.md` (+ any other host names) | Thin pointer/symlink → `AGENTS.md`. |
| Source **briefs/docs** | `raw/` (immutable) → `wiki/*.md` | Ingested into atomic entity/concept/synthesis nodes. |
| Tool dependencies | `.mcp.json` | Servers by name; secrets declared by name only, never values. |
| Tests | `<build>/tests/` + config | Scaffolded for the chosen framework; capability-relative in docs. |

## When to Use

Use this once, at the very start of a project's life, when the repo is essentially empty apart from the skill. The trigger is "make this clone into a real project."

**Runtime prerequisites (opinionated default; verified by the Preflight step).** The skill assumes a typical dev environment: a writable filesystem at the repo root, a Unix-like shell for basic commands (listing files, getting the date), Python 3 for the embedded validator, and git for the branch lifecycle, versioning, and milestone tags. The Preflight step probes for these and, if any is missing, asks the user how to proceed (install / runtime-provided equivalent / proceed without and accept the consequence) — so the default is opinionated but the user keeps control. Everything else is capability-relative: any runtime that can ask a structured question and present a file satisfies the rest.

Not a fit?
- The project is already scaffolded (an `AGENTS.md` or populated `wiki/` already exists) — this is a one-time bootstrap, not an idempotent re-runner. If re-run, it MUST detect existing structure and switch to a non-destructive "top-up only" mode (see Procedure step 9), never overwriting populated files.
- The user wants to add a feature, fix, or spike to an existing project — that's normal task work governed by the conventions this skill installs, not the wizard.
- The user wants a brand-new Second-Brain Project or Task note — use [[create-project]] / [[create-task]] instead. This skill scaffolds a *code/prototyping repo*, not a vault note.

## Inputs

The skill gathers these through a comprehensive interview (grouped via the runtime's structured-question mechanism; pre-fill and confirm anything the user already stated). All are captured into `log.md` as the setup decision record.

Required:
- **project_name** — human-readable name; used in README H1 and `AGENTS.md` title.
- **build_dir** — directory name for built artefacts (default `prototype`; could be `src`, `app`).
- **starting_point** — **from scratch** vs **existing coded design system**. If a design system: its name, install mechanism (npm package, CDN, git submodule, local path), and any component/HTML conventions to record as a `wiki/` entity node.
- **tech_stack** — language(s) + framework(s) (e.g. "React + TypeScript / Node.js", "static HTML + vanilla JS", "Svelte"). Recorded capability-relative in `AGENTS.md`; concrete versions go in `wiki/` + manifests.
- **target_agents** — which agent runtime(s) will work in this repo (Claude Code, Codex, Cursor, Copilot, Gemini CLI, Aider, Windsurf, Amazon Q, in-house, other). `AGENTS.md` is always the canonical instruction file. This answer decides **which extra thin pointer files to write** for agents that do *not* read `AGENTS.md` natively (see the pointer-map in Determinism Notes). If the user is unsure, default to `AGENTS.md` + a `CLAUDE.md` pointer and note the assumption.

Comprehensive (ask all; let the user defer any to a stub):
- **runtime_env** — the working environment. **Opinionated default: a Unix-like shell + Python 3 + git.** Only surfaced as a question if the preflight (Procedure step 1) finds one missing — then ask whether to install it, rely on a runtime-provided equivalent, or proceed without it (accepting the named consequence, e.g. validator run elsewhere, no auto-tagging). Recorded in `log.md`.
- **mcp_servers** — which tool/data connectors the project needs (e.g. Slack, Google Drive, a database). Declared in `.mcp.json` by name with secrets as named env vars only.
- **skill_imports** — does the project need to import skills from a shared git repo (e.g. an org's prototyping skills)? If yes, capture the repo URL, the **pinned ref** (a SemVer release tag like `v1.2.0`, or a full commit SHA if the repo doesn't tag — never a branch), and which named skills to import. Declared in a `.skills.json` manifest (sibling to `.mcp.json`); the fetched skills live in a gitignored `.skills/` directory, like `node_modules`. "None" skips the manifest. See the *Skill imports* part of the runtime-portability node.
- **source_ingestion** — where the briefs/specs/docs live: a cloud connector (Google Drive, Box, etc.), a local folder, or none yet. Drives the ingest step.
- **test_framework** — e.g. Playwright, Vitest, Jest, pytest. Drives the test scaffold and the test-discipline node's concrete commands.
- **deploy_platform** — where the prototype will be hosted. **Recommendation-driven, not a bare pick:** the skill infers the project's needs from the stack, database, and server-side answers, recommends a best-fit platform with a one-line rationale (using the decision matrix in Procedure step 8), and lets the user accept or override. Drives the generated `wiki/conventions/deployment.md` node, the deploy config files, and the platform CLI install. Candidates include Netlify, Vercel, Cloudflare Pages, GitHub Pages (static / serverless-functions), and Railway, Render, Fly.io, Heroku (managed DB / always-on server). "None yet" is allowed and writes a stub node.
- **needs_database** / **needs_server** — does the prototype need a managed database (and which: Postgres, MySQL, SQLite, none) and/or an always-on server process (vs static + serverless)? These two answers are the primary inputs to the deployment recommendation. If the user is unsure, infer from the stack and confirm.
- **git_remote** — remote URL if the user wants `origin` set; else skipped.
- **branch_prefixes** — defaults `fix/`, `feat/`, `spike/`; let the user extend (e.g. `chore/`).
- **model_tiers** — optional: which capability tiers the project assumes ("strong reasoning for planning, fast for summaries"). Expressed as tiers, never exact model strings.
- **license / private** — affects README + `.gitignore` notes.

Group questions efficiently. The highest-leverage questions (starting_point, tech_stack, target_agents, source_ingestion, mcp_servers) come first; the rest can be a second batch.

## Procedure

**Preflight — check the environment first.** Before anything else, verify the opinionated default environment is present: a Unix-like shell, Python 3 (for the validator), and git (for the lifecycle, versioning, and milestone tags). Probe each (e.g. `python3 --version`, `git --version`, a trivial shell command). For each that is **missing**, ask the user via the runtime's question mechanism how to proceed — (a) install it now, (b) the runtime provides an equivalent the skill should use, or (c) proceed without it and accept the named consequence (no Python → run the validator elsewhere before trusting the scaffold; no git → skip `git init`/tagging and leave the lifecycle/versioning nodes as documentation only). Record the resolved `runtime_env` and any consequences in `log.md`. Do not ask when all three are present — proceed silently to step 1.

1. **Confirm the repo is a fresh bootstrap target.** List the repo root. "Fresh" is keyed on `AGENTS.md` or a populated `wiki/` — if either already exists, STOP and switch to top-up mode (step 10). A cloned seed repo will normally already contain *this skill file and a seed `README.md`* (describing the skill); that is expected and does **not** make the repo non-fresh — the seed README gets replaced in step 5. Otherwise proceed. Get today's date (ISO `YYYY-MM-DD`) for all dated entries.

2. **Run the interview** using the runtime's structured-question mechanism, batched. Capture every answer. Pre-fill from anything the user already said and confirm rather than re-ask. Do not invent answers silently — if the user defers an item, record it as an explicit stub decision.

3. **Write the directory skeleton.** Create:
   ```
   <repo>/
   ├── AGENTS.md                 # canonical instructions (always)
   ├── <host pointers>           # only for target_agents that don't read AGENTS.md natively
   │                             #   e.g. CLAUDE.md, .cursor/rules, .github/copilot-instructions.md
   ├── README.md
   ├── .gitignore
   ├── .mcp.json                 # only if mcp_servers chosen; else a commented stub
   ├── .skills.json              # only if skill_imports chosen; pins a skills repo + ref
   ├── <deploy config>           # for the chosen platform: netlify.toml / vercel.json /
   │                             #   render.yaml / railway.json / fly.toml / Procfile
   ├── .skills/                  # gitignored — fetched skills, reconstructed from .skills.json
   ├── raw/                      # immutable sources
   │   └── assets/
   ├── wiki/
   │   ├── index.md
   │   ├── log.md
   │   └── conventions/          # atomic convention detail nodes
   └── <build_dir>/
       └── tests/
   ```

4. **Decompile the conventions.** Write the thin `AGENTS.md` MOC (Output Template §A: one summary rule per convention, each `[[wikilinking]]` to its detail node). Then write the seven **verbatim** atomic detail nodes under `wiki/conventions/` **by copying the node payloads in Output Template §C byte-for-byte**, performing *only* the explicit `$VARIABLE$` substitutions listed there (build dir, branch prefixes, test framework, concrete test command, stack). Do **not** paraphrase, summarise, reorder, or "improve" the node prose — verbatim copying is what guarantees identical conventions across every project. (The eighth node, `deployment`, is *generated* in step 9 from the platform recommendation, not written here.) Finally, write the host-pointer file(s) for the chosen `target_agents` (§B + the pointer-map in Determinism Notes); always write `AGENTS.md`, add pointers only for agents that don't read it natively.

5. **Write the supporting boilerplate.**
   - **`README.md` (§D) — replace the clone's existing README.** The repo was cloned from a skill-only seed, so it almost certainly already has a `README.md` describing *the skill*, not *this project*. **Overwrite it** with the project README from §D — this is the one deliberate exception to the "never overwrite without confirmation" rule, because the seed README is known boilerplate, not user content. Before overwriting, do a quick sanity check that the existing README looks like the seed's (mentions the wizard/skill, no project-specific content); if it contains anything that looks hand-written or project-specific, stop and confirm with the user rather than clobbering it. The same applies in top-up mode (step 10): a seed README is replaced, a populated one is left alone pending confirmation.
   - **`.gitignore` (§E)** — sensible defaults for the stack (node_modules, env files, build output, OS cruft, the `.skills/` fetch dir).
   - **`.mcp.json` (§F)** — chosen servers, secrets as named env vars only, versions pinned where known; a commented stub if none.
   - **`.skills.json` (§F-skills)** — only if `skill_imports` was chosen: the source repo, the pinned ref (tag, or commit SHA fallback — never a branch), and the named skills to import. Skip the file entirely if no imports.

6. **Seed the wiki knowledge graph.** Create `wiki/index.md` (catalogue, §G) and `wiki/log.md` (append-only ledger, §H) with the first entry `## [today] setup | Project bootstrapped via prototyping-project-setup-wizard` recording the interview decisions and rationale. If a design system was named, write `wiki/<design-system>.md` as an entity node and link it from `index.md`.

7. **Ingest source documents** (per `source_ingestion`):
   - **Cloud connector** (e.g. Google Drive): if a connector is available, let the user point at a folder; copy each relevant doc into `raw/` as Markdown with a provenance header (source title, file id, URL). Then run the **ingest operation** defined in the `knowledge-operations` node: read each source, write/refresh an atomic `wiki/*.md` synthesis or entity node (one concept per page, `[[wikilinked]]`), update `index.md`, append a `## [today] ingest | <Source Title>` line to `log.md`. If no connector is available, fall back to local, then to structure-only with a note.
   - **Local folder:** same, sourcing from the path the user gives.
   - **None yet:** leave `raw/` empty with a short `raw/README.md` explaining how to drop sources in and re-trigger ingest later.
   Synthesise — never transcribe verbatim — and never let the LLM edit anything already in `raw/`.

8. **Scaffold tests.** Under `<build_dir>/tests/` create the chosen framework's config and a single smoke spec demonstrating the ID-linked scenario convention (`<PREFIX>-1`). Keep the run command capability-relative in `AGENTS.md` ("run the test suite") and concrete only in the `test-discipline` node and the test config.

9. **Recommend a deployment platform, then scaffold it.** Using `needs_database` / `needs_server` and the stack, form a recommendation from this decision matrix, present it with a one-line rationale, and let the user accept or override:

   | Project shape | Recommend | Why |
   |---|---|---|
   | Pure static site (HTML/CSS/JS, SPA build) | **Netlify / Vercel / Cloudflare Pages / GitHub Pages** | Zero-server, instant CDN, free tier; Pages if already on GitHub |
   | Static + a few serverless functions | **Vercel / Netlify** | First-class edge/serverless functions alongside the static build |
   | Always-on server, **no** managed DB | **Render / Railway / Fly.io** | Persistent process, simple container deploy |
   | Always-on server **with** a managed database (Postgres/MySQL) | **Railway / Render / Fly.io / Heroku** | One-click managed DB + app in the same platform; pick Heroku only if the user already standardises on it |

   Then, for the **chosen** platform:
   - **Check for its CLI, install only if missing** (mirrors the env preflight): probe (e.g. `netlify --version`, `vercel --version`, `railway --version`, `flyctl version`, `heroku --version`). If absent, **ask before installing**; respect "I'll install it myself" / "already have it elsewhere". Install via the platform's documented mechanism (npm global for `netlify-cli`/`vercel`, the platform's installer script for `railway`/`flyctl`/`heroku`).
   - **Write the deploy config** for that platform (e.g. `netlify.toml`, `vercel.json`, `render.yaml`, `railway.json`, `fly.toml`, or a `Procfile`), with the build command and publish/output dir for the stack. Declare any required env vars **by name only** (never values) — same secret discipline as `.mcp.json`.
   - **Generate `wiki/conventions/deployment.md`** (Output Template §C-deploy) capturing the chosen platform, the exact build + deploy commands, env vars, and the human-run launch step. This node is **generated, not verbatim** — its content legitimately varies per project (see the note in §C and Determinism Notes) — but it is still a first-class convention node: linked from `AGENTS.md` and `index.md`, frontmatter + H1, cross-linked.
   - **Do not run a production deploy.** The skill scaffolds and documents the launch command so the user can deploy from their IDE; firing the actual deploy is a human action, like merges and tag pushes. If `deploy_platform` is "none yet", write the deployment node as a stub explaining how to choose and wire one later, and skip the CLI/config.

10. **Top-up mode (only if step 1 found existing structure).** Do not overwrite. Diff what's present against the expected skeleton; offer to add only missing pieces (e.g. a missing `wiki/conventions/` node, an absent `.mcp.json`). Confirm each addition with the user. Never touch populated `raw/`, `AGENTS.md`, or existing wiki nodes without explicit per-file confirmation.

11. **Initialise git** (optional, ask first; skipped if the preflight resolved git as absent): `git init` if not already a repo; set `origin` if `git_remote` given.

    **Before the first commit, keep any seed artifacts out of history.** The wizard and the files that ship it are build-time tooling (like `node_modules` or the built `.plugin`), so the project's history should never contain them. *Which seed artifacts exist in the project depends on how the wizard arrived* — act only on the ones actually present in the project directory, and **never touch anything outside it** (see the install-method map below). The candidate seed paths, all relative to the project root, are:
    - `skills/<this-skill>/` — the skill folder (only present in the template/clone case, and sometimes the agent-seeded case);
    - `CONTRIBUTING.md`, `build.sh`, `dist/` — the maintainer/build tooling (normally only the template/clone case).

    For each candidate **that exists and is tracked**, gitignore it and untrack it without deleting from disk: `git rm -r --cached <path> 2>/dev/null || true` and add a matching `.gitignore` line. The working copy keeps functioning during the run; the commit just won't include them.

    **Initial state by install method:**
    - **Template / clone** — all of the above are present and tracked (inherited from the template). Untrack + gitignore all of them.
    - **Agent-seeded from this repo** — only whatever the agent copied in is present (often just `skills/<this-skill>/SKILL.md`, rarely the tooling); git is usually fresh. Untrack + gitignore *only what's actually there*.
    - **Plugin install** — **none** of these are in the project; the skill lives in the agent's plugin directory, outside the project. There is nothing to untrack or ignore — skip this entirely.

    Then stage and make an initial **Conventional Commit** `chore: bootstrap project via setup wizard` (the format the versioning-and-commits node installs). Optionally offer an initial milestone tag `v0.1.0` (annotated). **Never do this in the template seed repo itself** — the template must keep these files committed, since that is what it distributes. Do **not** push, and do **not** push tags, without explicit human confirmation — the no-AI-merge ground rule extends to releases/tags and binds the wizard too.

12. **Validate before presenting — non-skippable.** Extract the Python validator at the bottom and run it against the repo root with the host's Python interpreter (`python validator.py <repo-root>`). Iterate until every check passes. *Why:* the validator encodes the structural and portability properties the scaffold must have — a thin `AGENTS.md` MOC whose convention wikilinks all resolve, required dirs present, index/log present, no broken/orphan convention links, secrets-by-name-only in `.mcp.json` and the deploy config. If the runtime has no Python, say so explicitly and have the validator run elsewhere before the scaffold is trusted — do not silently skip it. Presenting an unvalidated scaffold breaks the contract.

13. **Present** the key files to the user (at minimum `AGENTS.md`, `README.md`, `wiki/index.md`, and the deployment node) using whatever file-presentation capability the runtime offers, and give a one-paragraph summary of what was created, the deploy command, and what stubs remain for the user to fill.

14. **Offer to remove the seed artifacts from disk — on confirmation, never silently.** The wizard is a one-shot; once the scaffold is validated and presented, its job is done and it has "decompiled itself" into the repo. Step 11 already kept any in-project seed artifacts out of git history, so this is a pure working-tree cleanup, not a history rewrite.

    **Governing rule: act only on seed artifacts that physically exist inside the project directory, and never reach outside it.** What's present — and therefore what there is to remove — depends on how the wizard arrived:

    - **Template / clone** — the full footprint is in the project. On confirmation, delete (all paths relative to the project root):
        - `skills/<this-skill>/` (and the `skills/` dir if that leaves it empty *and* the project imports no other skills);
        - `CONTRIBUTING.md` — the maintainer guide for the wizard repo;
        - `build.sh` — the `.plugin` build script;
        - `dist/` — any build output left by `build.sh`;
        - the now-redundant `skills/<this-skill>/`, `CONTRIBUTING.md`, `build.sh`, `dist/` lines from `.gitignore` (the files they hid are gone). Leave the rest of `.gitignore` intact — `*.plugin`/OS-cruft rules still serve the project.
    - **Agent-seeded from this repo** — only whatever the agent copied in exists; remove *only the subset of the above that is actually present* (commonly just `skills/<this-skill>/`). Check each path before deleting; skip what isn't there.
    - **Plugin install** — **nothing to remove from the project**: no skill folder, no `CONTRIBUTING.md`/`build.sh`/`dist/` were ever copied in. The skill lives in the agent's plugin directory, *outside* the project. **Do not delete, modify, or uninstall the plugin** — that's the user's to manage. At most, tell the user the wizard is done and they may disable/uninstall the plugin themselves if they wish.

    The README is handled separately in every case: step 5 **overwrites** the seed `README.md` with the project README (known boilerplate, so replaced, not removed); the plugin case has no seed README to overwrite. No commit is needed for these deletions — none of it was in history; if the `.gitignore` edit should be recorded, fold it into a small `chore:` commit. **Default to keeping everything** if the user is unsure or declines: any in-project seed artifacts stay on disk, gitignored and dormant (the skill's *When to Use* already forbids re-running on a scaffolded repo), giving a re-run/rebuild escape hatch. **Never** strip any of this from the template seed repo itself — only from a project scaffolded *from* it. This mirrors the wizard's stance everywhere else — it prepares irreversible-ish actions (merges, pushes, tags, deploys, self-deletion) but lets the human pull the trigger, and never touches anything outside the project it was asked to set up.

## Output Schema

A conforming scaffold **must** contain:

1. **`AGENTS.md`** — the canonical instruction file, written as a **thin Map of Content (MOC)**: a title, a one-paragraph project summary, a capability-relative stack line, and a **Conventions** section listing one summary rule per convention, each containing a `[[wiki/conventions/<slug>]]` link into the detail node. No absolute paths, no hardcoded model strings. It must NOT inline the full convention detail — it maps to the detail, it does not contain it.
2. **`CLAUDE.md`** — a thin pointer to `AGENTS.md` (≤ a few lines, or a symlink).
3. **`README.md`** — human onboarding: what the project is, the repo layout, how to run/test (capability-relative), how to ingest new sources.
4. **`wiki/index.md`** — catalogue with a `## Conventions` section linking every `wiki/conventions/*` node, plus sections for any ingested Sources/Entities/Concepts.
5. **`wiki/log.md`** — append-only, first entry is the dated `setup` record.
6. **`wiki/conventions/*.md`** — one atomic node per convention (≥ the eight core: llm-wiki, knowledge-operations, branch-worktree-lifecycle, test-discipline, versioning-and-commits, deployment, spikes, runtime-portability), each with frontmatter, an H1, prose detail, and `[[wikilinks]]` to related nodes. Seven are written verbatim; `deployment` is generated per project. Every convention summarised in `AGENTS.md` has a matching node, and vice versa.
7. **`raw/`** and **`<build_dir>/`** directories present (may be empty/stubbed).
8. **`.gitignore`** present and stack-appropriate.
9. **`.mcp.json`** present if servers were chosen, declaring secrets only as named env vars (no literal token/key values).

## Output Template

### §A — `AGENTS.md` (thin MOC: summary rules + wikilinks)

```markdown
# {project_name} — Agent Instructions

> This file is a **Map of Content (MOC)**. It maps each convention to a one-line rule and a link into the wiki; the detail lives in the linked nodes, not here. Keep it thin — read the relevant `wiki/conventions/` node on demand rather than expanding this file.

{One-paragraph summary of what this project is and its current phase.}

**Stack (capability-relative):** {e.g. component-based web UI; run the test suite with the project's test runner; build artefacts live in `{build_dir}/`.} Concrete versions and commands live in the wiki nodes linked below — read the relevant node when a task touches it rather than carrying detail here.

## Conventions

Each rule below is a summary. Follow the `[[link]]` to the detail node before doing work that touches it.

- **Knowledge base.** The wiki is an LLM-maintained atomic knowledge graph; `raw/` is immutable source, the human owns it. → [[wiki/conventions/llm-wiki]]
- **Knowledge operations.** Ingest / query / lint / append-only log keep the wiki current and auditable. → [[wiki/conventions/knowledge-operations]]
- **Branches & worktrees.** The board is the single source of truth; move To Do→Doing on `main` at branch-open, co-locate fix + its docs on the branch, move to Done on approval, tear down after merge. → [[wiki/conventions/branch-worktree-lifecycle]]
- **Test discipline.** Every feature/fix ships with tests; the suite is the merge gate; ID-linked scenarios keep prose↔test in lock-step. → [[wiki/conventions/test-discipline]]
- **Versioning & commits.** Conventional Commits drive SemVer bumps; milestones are annotated git release tags (`vMAJOR.MINOR.PATCH`). → [[wiki/conventions/versioning-and-commits]]
- **Deployment.** How this project ships: the chosen platform, its build/deploy commands and config, env vars, and the human-run launch step. → [[wiki/conventions/deployment]]
- **Spikes.** Timeboxed, non-destructive explorations that produce an adopt/reject recommendation, not a feature. → [[wiki/conventions/spikes]]
- **Runtime portability.** Capability-relative instructions; secrets/paths/model-tiers injected at the host boundary; policy stated as intent. → [[wiki/conventions/runtime-portability]]

## Ground rules

- **No AI merges without human confirmation.** Prepare the merge, run the suite, report status — then stop and wait for explicit human approval for that specific merge.
- **Capability-relative, never tool-relative.** Express what to do ("run the test suite"), not which tool does it.
```

### §B — host-pointer file(s) (thin; one per non-AGENTS.md-native agent)

`AGENTS.md` is always written. For each `target_agent` that does not read `AGENTS.md` natively, write a thin pointer at that agent's expected path (see the pointer-map in Determinism Notes) with this body:

```markdown
<!-- Host pointer. The canonical instructions live in AGENTS.md. -->
See [AGENTS.md](./AGENTS.md) for all project instructions and conventions.
```

Each pointer is at most a few lines and never duplicates convention content. On systems that support it, a symlink to `AGENTS.md` is preferred over a copy. Do not write a pointer for an agent that already reads `AGENTS.md` natively — `AGENTS.md` alone serves it.

### §C — convention detail nodes

There are **eight** convention nodes. **Seven are verbatim** (copied byte-for-byte from the payloads below) and **one — `deployment` — is generated** per project from the platform recommendation (its template is at the end of this section, clearly marked). The verbatim seven are what guarantee identical conventions across projects; the deployment node varies because deployment legitimately differs per project, but it remains a first-class node the validator checks like the rest.

Write each of the **seven verbatim** nodes below to `wiki/conventions/<slug>.md` **exactly as written**, performing only these substitutions and no other changes:

| Variable | Replace with |
|---|---|
| `$TODAY$` | today's date, ISO `YYYY-MM-DD` |
| `$BUILD_DIR$` | the chosen build directory (e.g. `prototype`) |
| `$BRANCH_PREFIXES$` | the chosen branch prefixes (e.g. `fix/`, `feat/`, `spike/`) |
| `$TEST_FRAMEWORK$` | the chosen test framework (e.g. `Playwright`) |
| `$TEST_COMMAND$` | the concrete command to run the suite (e.g. `cd $BUILD_DIR$ && npm test`) |
| `$STACK$` | the chosen stack one-liner (e.g. `React + TypeScript / Node.js`) |

Do not paraphrase, reorder, trim, or add to the prose. Verbatim copying is the mechanism that makes every project's conventions identical — it is the whole point of carrying them in the skill. To change a convention everywhere, edit the payload here, not a generated copy.

#### `wiki/conventions/llm-wiki.md`

```markdown
---
title: The LLM-Maintained Wiki
tags: [convention]
related: [knowledge-operations, runtime-portability]
updated: $TODAY$
---

# The LLM-Maintained Wiki

A three-layer knowledge base (the Karpathy LLM Wiki pattern): the **human owns the raw sources**, the **LLM owns and maintains the wiki**, and one canonical instruction file (`AGENTS.md`) is the contract between them. Raw sources are immutable and never edited by the LLM; the wiki is synthesised and always editable.

## Page conventions

- **Filenames:** lowercase, hyphenated, no spaces (`correction-types.md`).
- **Frontmatter on every page:** `title`, `tags` (one of `entity | concept | source | synthesis | prototype | task | spike | convention`), `related` (sibling slugs), `updated` (ISO date).
- **Cross-links:** `[[page-name]]` wikilinks for every internal reference. Link liberally; a link to a not-yet-written page marks a stub to create, not an error.
- **Headings:** H1 for the page title, H2 for major sections, H3 for subsections.
- **Stubs over broken links:** if a concept needs a page that isn't written yet, create it with just frontmatter and one sentence rather than leaving a dangling link.

## What does NOT belong in the wiki

- Code or implementation detail that already lives in `$BUILD_DIR$/` — link to the file instead.
- Verbatim text copied from `raw/` — synthesise, don't transcribe.
- Ephemeral task state — that lives on the board, not in prose.

See [[knowledge-operations]] for how the wiki is kept current, and [[runtime-portability]] for why `AGENTS.md` stays a thin map of content over these nodes.
```

#### `wiki/conventions/knowledge-operations.md`

```markdown
---
title: Knowledge Operations
tags: [convention]
related: [llm-wiki, test-discipline]
updated: $TODAY$
---

# Knowledge Operations

Four repeatable operations keep the wiki current and the reasoning auditable. Each ends by updating `index.md` (if pages changed) and appending one line to `log.md`.

## Ingest

A new source lands in `raw/`: read it in full, write or update a summary page, update the entity/concept pages it touches, update `index.md`, append `## [YYYY-MM-DD] ingest | Source Title` to `log.md`.

## Query

Answering a substantive question: read `index.md` first to find relevant pages, read them, synthesise the answer. If the answer is non-trivial and likely to recur, file it back as a new wiki page. Append `## [YYYY-MM-DD] query | Question summary` to `log.md`.

## Lint

Periodic health-check: hunt for contradictions between pages, stale claims superseded by newer sources, orphan pages with no inbound links, important concepts mentioned but lacking a page, and missing cross-references. Trace every claim back to its source of truth and reconcile when they disagree.

## Log

Append-only ledger: every ingest, query, prototype iteration, lint, and convention change gets one dated entry recording not just *what* changed but *why* the decision was made. Capturing rationale is what makes a convention reusable rather than cargo-culted.

Pages and their quality bar are defined in [[llm-wiki]]; the lock-step lint that pairs with this lives in [[test-discipline]].
```

#### `wiki/conventions/branch-worktree-lifecycle.md`

```markdown
---
title: Branch & Worktree Lifecycle
tags: [convention]
related: [test-discipline, spikes]
updated: $TODAY$
---

# Branch & Worktree Lifecycle

The board (`kanban.md` on `main`) is the **single source of truth for board state**. Branches and worktrees are local, so `main` cannot see in-flight work unless the board says so. The lifecycle keeps the board honest at both ends.

## Naming

Branch prefixes carry intent: $BRANCH_PREFIXES$ (corrections / new capabilities / explorations). A worktree's directory mirrors its branch with `/`→`-`, so the worktree list is self-documenting.

## At branch-open — the "Doing" signal

Before any code work, move the task row To Do → Doing on the board and commit *that one edit directly to `main`* and push. Branch from that updated `main` commit. This is the **only** board/docs edit committed straight to `main`; it's the sole way a local branch becomes visible, and branching from post-move `main` keeps the later Done move conflict-free.

## During work — co-locate the fix and its docs

All code commits *and* all wiki/docs changes that are part of delivering the fix (the task page, any entity/concept edits, `index.md`/`log.md` entries) ride the feature branch. They merge atomically with the code, so one merge moves both and a revert reverts both.

## At merge — move to Done on approval

No AI agent merges any branch without explicit human confirmation for that specific merge: prepare it, run the suite, report status, then stop and wait. Once approved, the Doing → Done move is the final in-branch commit so it lands atomically with the fix.

## Post-merge teardown

After the merge is pushed, delete the branch, remove the worktree, and prune. Verify the worktree is clean first — a dirty tree means uncommitted work to deal with, not a reason to force.

**Parallel worktrees** are allowed as a deliberate departure from one-task-at-a-time when tasks touch distinct files (conflict-free merges), but each still carries its own tests ([[test-discipline]]) and its own review. Explorations follow [[spikes]] instead of this build lifecycle.
```

#### `wiki/conventions/test-discipline.md`

```markdown
---
title: Test Discipline
tags: [convention]
related: [knowledge-operations, branch-worktree-lifecycle]
updated: $TODAY$
---

# Test Discipline

The premise: the prototype is the basis of the real application, so **every feature must be regression-testable**.

- **Mandatory tests.** Every new feature or fix ships with automated tests. A task is not "done" until its tests are written, committed, and passing — no feature merges without them.
- **One spec per screen or flow**, named after what it covers.
- **ID-linked scenarios** for checkable lock-step between prose and code. Each scenario gets a stable ID `<PREFIX>-<n>` (PREFIX = uppercase abbreviation of the task slug). The ID heads the prose case in the task file and prefixes the matching test title, with each prose step wrapped in a step block. IDs are stable: never renumber, only append. Chosen over full Gherkin/Cucumber deliberately — the traceability without a step-definition glue layer or a third artifact to keep in sync.
- **Run before merging.** The committed suite is the regression gate. Stated capability-relative in `AGENTS.md` ("run the test suite"); the concrete runner here is **$TEST_FRAMEWORK$**, invoked with `$TEST_COMMAND$`.
- **Shared fixture.** Import the test harness from a local `base` wrapper (not the framework directly), so environment quirks are handled in one place.
- **Lint the lock-step.** Part of the periodic lint ([[knowledge-operations]]): every scenario ID in a task file has a matching test title, and vice versa — flag any ID present in one but missing the other.

The merge gate this guards is defined in [[branch-worktree-lifecycle]].
```

#### `wiki/conventions/versioning-and-commits.md`

```markdown
---
title: Versioning & Commits
tags: [convention]
related: [branch-worktree-lifecycle, test-discipline]
updated: $TODAY$
---

# Versioning & Commits

One coherent workflow ties three standards together: **commits declare intent → intent drives the version bump → milestones are tagged releases of that version.** All three are vendor-neutral public standards, so they port across runtimes and tooling.

## Conventional Commits

Every commit message follows [Conventional Commits](https://www.conventionalcommits.org/): `type(optional-scope): summary`, with an optional body and footer.

- **Core types:** `feat` (a new capability), `fix` (a correction), `docs`, `test`, `refactor`, `chore`, `build`, `ci`, `perf`, `style`, `revert`.
- **Breaking changes:** append `!` after the type/scope (`feat!:`) **or** add a `BREAKING CHANGE:` footer. Either marks an incompatible change.
- **Scope** is the area touched, in parentheses — e.g. `feat(search): add CHI validation`. Optional but encouraged; align scopes with wiki entity/concept names where natural.
- The type maps to the branch prefix it usually rides on: `$BRANCH_PREFIXES$` (e.g. a `fix/` branch carries `fix:` commits, a `feat/` branch carries `feat:` commits).
- Imperative mood, lower-case summary, no trailing period — `add reinstate flow`, not `Added reinstate flow.`

## Semantic Versioning

Releases follow [SemVer](https://semver.org/) `MAJOR.MINOR.PATCH`. The commit types since the last release determine the next number:

| Commits since last release | Bump | Example |
|---|---|---|
| Any `BREAKING CHANGE` / `!` | **MAJOR** | `1.4.2` → `2.0.0` |
| At least one `feat`, no breaking | **MINOR** | `1.4.2` → `1.5.0` |
| Only `fix` / `perf` / `refactor` etc. | **PATCH** | `1.4.2` → `1.4.3` |

Pre-1.0.0 (`0.y.z`) the project is "initial development" — the public API is not stable, and breaking changes bump MINOR rather than MAJOR. A prototype typically lives in `0.x` until it is declared production-ready at `1.0.0`.

## Milestones — annotated git release tags

A **milestone** is a named, releasable point in the project's history, recorded as an **annotated** git tag on `main`:

- Tag name is the SemVer version prefixed with `v`: `v0.3.0`, `v1.0.0`. One tag per release; tags are immutable — never move or delete a published tag.
- Create annotated (not lightweight) tags so the tag carries a message, author, and date: `git tag -a v0.3.0 -m "Milestone: <name> — <one-line summary>"`. Push tags explicitly.
- The tag message summarises what the milestone delivers; the detail lives in the wiki. Record each milestone in `log.md` (`## [YYYY-MM-DD] release | v0.3.0 — <name>`) and, for a substantive release, a short `wiki/` synthesis page listing the features/fixes included (traceable back to their tasks).
- Tagging is a release action: like a merge, the **no-AI-merge ground rule applies** — prepare the tag and the release notes, but a human confirms and pushes the tag.

This sits on top of [[branch-worktree-lifecycle]] (tasks merge to `main`; milestones tag a chosen `main` commit) and pairs with [[test-discipline]] (the suite must be green at the tagged commit — a milestone is never tagged on a failing build).
```

#### `wiki/conventions/spikes.md`

```markdown
---
title: Spikes
tags: [convention]
related: [branch-worktree-lifecycle, test-discipline]
updated: $TODAY$
---

# Spikes

A **spike** is a timeboxed, throwaway exploration that produces a *recommendation, not a feature*. File one when the goal is to explore what something would be like rather than commit to building it.

- Use a `spike/<slug>` branch and an `S<n>` id on the board (not a numbered task), so spikes don't read as committed build work.
- **Be non-destructive:** build on a *copy* of the affected screen so the current flow stays intact for side-by-side comparison.
- The spike page covers: **goal** (the single question it answers), the **current model** being challenged, the **proposed model**, **open questions** it must resolve, a **timeboxed approach**, and a **definition of done**.
- **Definition of done:** a clickable branch demonstrating the idea plus a `## Findings` write-up answering the open questions with an **adopt / adopt-with-changes / reject** recommendation. Spikes are exempt from the mandatory-test policy ([[test-discipline]]), but the recommendation should scope the test surface a real build would need. If a spike graduates, it re-enters as a normal numbered task under [[branch-worktree-lifecycle]] and the test policy applies in full.
```

#### `wiki/conventions/runtime-portability.md`

```markdown
---
title: Runtime Portability
tags: [convention]
related: [llm-wiki]
updated: $TODAY$
---

# Runtime Portability

Make the harness move cleanly between agent runtimes (Claude Code, Codex, Cursor, Copilot, in-house) with minimal rework. The test for any artifact: *could you hand it to a different runtime tomorrow and have it work with zero edits to the body — only, at most, a new pointer file at the top?* Couplings to a single runtime come from one of four sources — a specific filename, a specific tool's API, a hardcoded path, or vendor syntax — and each practice below pulls one apart.

Artifacts, ordered by how cleanly each ports:

1. **Instructions — portable, real standard.** Canonical `AGENTS.md` is the source of truth; host-specific names are thin pointers/symlinks, never duplicates. Write capability-relative ("run the test suite"), no absolute paths, no hardcoded model names, plain Markdown.
2. **MCP / tool dependencies — strong standard.** A dependency manifest (`.mcp.json`) separate from instructions. Instructions reference *capabilities* ("post to Slack"); the manifest declares *where it comes from*. Secrets declared by name, injected at runtime. Pin server versions where supported.
3. **Skills — portable by convention.** A folder with a manifest plus scripts/resources: self-contained (relative paths only), trigger separated from implementation, no hardcoded tool names, versioned and namespaced, packaged as a single archive. **Imported skills are a pinned dependency** — see *Skill imports* below.
4. **Slash commands / prompts — portable body, host-specific wrapper.**
5. **Subagent definitions — mostly portable.** Role description ports; tool allowlist and model name are host-specific — express as capabilities.
6. **Memory — content ports, mechanism doesn't.** Flat Markdown in a known relative location — which is what this `wiki/` already is.
7. **Model selection — express as tiers** ("strong reasoning for planning, fast for summaries"), not exact strings.
8. **Environment & runtime — declare it** (devcontainer, Nix file, or documented prerequisites beside the harness).
9. **Hooks — least portable.** Event names/payloads are vendor-specific; keep logic in standalone scripts, treat registration as a per-host adapter.
10. **Permissions / policy — least portable.** Document *intent* in prose so each host's policy can be reconstructed.

## Skill imports — a pinned dependency manifest

Skills this project depends on are declared like any other dependency, in a `.skills.json` manifest at the repo root (sibling to `.mcp.json`) — not vendored into the repo. The manifest names a source git repo and a **pinned ref**, and the fetched skills live in a **gitignored** `.skills/` directory, exactly like `node_modules`:

```json
{
  "skills": [
    {
      "repo": "https://github.com/your-org/prototyping-skills.git",
      "ref": "v1.2.0",
      "import": ["report-builder", "data-ingest"]
    }
  ]
}
```

- **Pin to a tag, fall back to a commit SHA — never a branch.** A SemVer release tag (`v1.2.0`) is reproducible and human-readable; a full commit SHA is the fallback for repos that don't tag. A branch is a moving target and breaks reproducibility (the same discipline as [[versioning-and-commits]]).
- **`.skills/` is gitignored** and reconstructed by fetching the pinned refs — the manifest is the source of truth, the fetched copy is disposable.
- **Secrets stay out.** A private skills repo authenticates via a named credential injected at fetch time, never a token written into the manifest.
- To bump an imported skill, change its `ref` to a newer tag and re-fetch — a visible, reviewable change, like a dependency bump.

`AGENTS.md` is a thin **Map of Content** over the convention nodes (see [[llm-wiki]]): summary rules + wikilinks only, so the always-in-context instruction file stays lean and the agent fetches detail on demand. Lean hard on MCP (tools) and `AGENTS.md` (instructions); keep everything else portable by discipline.
```

#### `wiki/conventions/deployment.md` — GENERATED, not verbatim

This eighth node is the **one convention node the wizard generates per project** rather than copying verbatim, because its content depends on the platform recommended in Procedure step 9. It is still a first-class convention node — linked from `AGENTS.md` and `index.md`, frontmatter + H1, cross-linked — and the validator treats it like any other. Fill the `{…}` placeholders from the chosen platform; keep env vars **by name only**. Template:

```markdown
---
title: Deployment
tags: [convention]
related: [versioning-and-commits, test-discipline, runtime-portability]
updated: $TODAY$
---

# Deployment

This project deploys to **{chosen platform}**, chosen because {one-line rationale from the decision matrix — e.g. "static SPA build, so a zero-server CDN host with a free tier"}.

## Build & deploy

- **Build command:** `{build command for the stack, e.g. npm run build}`
- **Output / publish dir:** `{e.g. prototype/dist}`
- **Deploy command (run from your IDE/terminal):** `{e.g. netlify deploy --prod, vercel --prod, railway up, fly deploy, git push heroku main}`
- **Config file:** `{netlify.toml | vercel.json | render.yaml | railway.json | fly.toml | Procfile}` (committed at the repo root).
- **Platform CLI:** `{netlify-cli | vercel | railway | flyctl | heroku}` — installed during setup; check with `{cli} --version`.

## Environment variables

Declared **by name only** — values are set in the platform dashboard or injected at deploy, never committed:

- `{VAR_NAME}` — {what it's for}
{… one line per required var; "none" if the prototype needs no runtime env vars …}

## Database

{If needs_database: the managed DB add-on/service used (e.g. "Railway Postgres plugin"), the connection-string env var name (e.g. `DATABASE_URL`), and where migrations live. If none: "No database — static/serverless only."}

## Launching

Deploys are a **human action**, like merges and milestone tags: the agent scaffolds and documents the command above but does not run a production deploy. To ship: ensure the test suite is green ([[test-discipline]]), then run the deploy command from your IDE. Tag the released commit per [[versioning-and-commits]]. Keep the deploy command capability-relative anywhere it's referenced in [[runtime-portability]] terms — the platform CLI is the wiring, "deploy the site" is the intent.
```

For `deploy_platform = "none yet"`, write the same node as a short stub: an H1, a sentence that no platform is chosen, and a pointer to Procedure step 9's decision matrix for choosing one later. It still satisfies the node contract (frontmatter, H1, linked from the MOC).

### §D — `README.md`

```markdown
# {project_name}

{One-paragraph description.}

## Layout

- `AGENTS.md` — canonical agent instructions (a thin map of content; links into the wiki).
- `raw/` — immutable source documents. Never edited by the agent.
- `wiki/` — LLM-maintained knowledge base (`index.md`, `log.md`, atomic nodes, `conventions/`).
- `{build_dir}/` — built artefacts; tests under `{build_dir}/tests/`.

## Working on this project

- Read `AGENTS.md` first; follow a convention's `[[link]]` into `wiki/conventions/` for detail.
- Run the test suite before merging (see the test-discipline node for the concrete command).
- To deploy: ensure tests are green, then run the launch command in the deployment node from your IDE (the platform CLI is already installed).
- To add sources: drop files in `raw/`, then run the ingest operation (knowledge-operations node).
```

### §E — `.gitignore` (adapt to stack)

```gitignore
# dependencies
node_modules/
# env / secrets — never commit
.env
.env.*
# build output
dist/
build/
{build_dir}/**/test-results/
# imported skills — reconstructed from .skills.json, like node_modules
.skills/
# OS / editor
.DS_Store
Thumbs.db
.idea/
.vscode/
```

### §F — `.mcp.json` (secrets by name only)

```json
{
  "mcpServers": {
    "{server_name}": {
      "command": "{launch command or package}",
      "env": { "{SERVICE}_TOKEN": "${{{SERVICE}_TOKEN}}" }
    }
  }
}
```
If no servers were chosen, write a commented stub explaining how to add one and that secret *values* are injected at runtime, never committed.

### §F-skills — `.skills.json` (pinned skills dependency)

Written only if `skill_imports` was chosen. Pin to a tag (commit SHA fallback); never a branch. The `.skills/` fetch dir is gitignored.

```json
{
  "skills": [
    {
      "repo": "{git URL of the skills repo}",
      "ref": "{vMAJOR.MINOR.PATCH tag — or a full commit SHA if the repo doesn't tag}",
      "import": ["{skill-name}", "{another-skill}"]
    }
  ]
}
```

If `skill_imports` is "none", do not write this file at all. For a private repo, authenticate the fetch with a named credential injected at runtime — never write a token into the manifest.

### §G — `wiki/index.md`

```markdown
---
title: Wiki Index
updated: {today}
---

# {project_name} Wiki — Index

Catalogue of all pages, by type. Updated on every ingest.

## Conventions

| Node | Rule |
|------|------|
| [[wiki/conventions/llm-wiki]] | The LLM-maintained knowledge graph |
| [[wiki/conventions/knowledge-operations]] | Ingest / query / lint / log |
| [[wiki/conventions/branch-worktree-lifecycle]] | Board-driven branch lifecycle |
| [[wiki/conventions/test-discipline]] | Tests as the merge gate |
| [[wiki/conventions/versioning-and-commits]] | Conventional Commits, SemVer, milestone tags |
| [[wiki/conventions/deployment]] | Chosen platform, build/deploy commands, launch |
| [[wiki/conventions/spikes]] | Timeboxed explorations |
| [[wiki/conventions/runtime-portability]] | Portable harness |

## Sources

| Page | Summary |
|------|---------|
| _(populated by ingest)_ | |

## Navigation

- [[wiki/log]] — chronological record of ingests, queries, and setup.
```

### §H — `wiki/log.md`

```markdown
# {project_name} Wiki — Log

Append-only chronological record. Format: `## [YYYY-MM-DD] type | description`

---

## [{today}] setup | Project bootstrapped via prototyping-project-setup-wizard

Interview decisions: runtime env = {Unix shell + Python 3 + git | …}; starting
point = {scratch | design system X}; stack = {…}; target agents = {…} (pointer
files written: {…}); MCP servers = {…}; source ingestion = {…}; test framework
= {…}; needs database = {…}; needs server = {…}; deploy platform = {chosen}
({rationale}; CLI {installed | already present | deferred}); skill imports =
{none | repo@ref → skills}; git remote = {…}; branch prefixes = {…}. Seed
README replaced with the project README. Rationale captured per decision.
Conventions decompiled into a thin AGENTS.md Map of Content + atomic
wiki/conventions/ nodes (seven verbatim from the skill + a generated deployment
node). Scaffolded by prototyping-project-setup-wizard v{skill version}.
```

## Determinism Notes

- The scaffold paths are fixed relative to the repo root; never write absolute paths into any produced file.
- `AGENTS.md` is the single canonical instruction file and is **always** written. Host-specific files are thin pointers or symlinks — never duplicates of the convention content — and are written **only** for `target_agents` that don't read `AGENTS.md` natively.
- **Host-pointer map.** `AGENTS.md` is read natively by Claude Code, Codex, Cursor, Aider, GitHub Copilot, Gemini CLI, Windsurf, and Amazon Q (per the AGENTS.md standard) — these need *no* extra pointer. Write a pointer only where an agent expects its own file and does not read `AGENTS.md`. Known expected paths: Claude Code → `CLAUDE.md`; Cursor → `.cursor/rules/` (or legacy `.cursorrules`); GitHub Copilot → `.github/copilot-instructions.md`; Gemini CLI → `GEMINI.md`. If a named agent is known to read `AGENTS.md` natively, do not duplicate. If unsure whether a given agent reads `AGENTS.md`, write a thin pointer rather than risk it being missed, and note the assumption in `log.md`. Default when `target_agents` is unspecified: `AGENTS.md` + a `CLAUDE.md` pointer.
- **Seven of the eight convention nodes are written verbatim** from the §C payloads with only the listed `$VARIABLE$` substitutions. Never regenerate, paraphrase, or summarise them — verbatim copying is what guarantees identical conventions across every project and makes the skill the single source of truth. To change one, edit the §C payload. The eighth node, **`deployment`, is the deliberate exception**: it is generated per project from the step-9 platform recommendation (its content legitimately varies), but it is still a full convention node — linked from `AGENTS.md` + `index.md`, frontmatter + H1 — and the validator checks it identically.
- **Deployment is recommendation-driven and human-launched.** The platform is chosen via the step-9 decision matrix from `needs_database`/`needs_server`/stack and confirmed by the user; the platform CLI is checked-then-installed-if-missing (asking first); deploy config + env-var names (values never committed) are scaffolded. The wizard never runs a production deploy — launching is a human action, like merges and tag pushes.
- `AGENTS.md` is a **thin Map of Content (MOC)**: summary rules + wikilinks only, opening with a one-line note declaring itself a MOC. The full detail lives in `wiki/conventions/*` and is fetched on demand. The validator fails an `AGENTS.md` that inlines large convention bodies (heuristic: length cap + presence of the per-convention wikilinks). The MOC discipline is the whole point — a fat `AGENTS.md` defeats the progressive-disclosure design.
- **Bidirectional convention check:** every convention summarised in `AGENTS.md` has a matching `wiki/conventions/<slug>.md`, and every `wiki/conventions/<slug>.md` is linked from `AGENTS.md`. The validator flags either side missing (the same orphan/broken-link discipline as the wiki lint).
- Wikilinks use the `[[wiki/conventions/<slug>]]` form so they resolve from the repo root; `<slug>` is lowercase-hyphenated and matches the filename without extension.
- Secrets are declared in `.mcp.json` by **name** only (`"${SERVICE_TOKEN}"`), never literal values. The validator fails on anything resembling a committed secret (long hex/base64 token values).
- Model selection, where mentioned, is expressed as **tiers**, never exact model strings — keeps the harness portable.
- The wizard is **non-idempotent and destructive-averse**: on a repo that already has `AGENTS.md` or a populated `wiki/`, it switches to top-up mode and never overwrites without per-file confirmation.
- **Seed-artifact handling branches on install method, and only ever touches the project directory.** What exists in the project differs by how the wizard arrived: **template/clone** has the full footprint (`skills/<this-skill>/`, `CONTRIBUTING.md`, `build.sh`, `dist/`, all tracked); **agent-seeded** has only what the agent copied in (often just the skill folder, git usually fresh); **plugin install** has *none* of it in the project — the skill lives in the agent's plugin directory, outside the project. Steps 11 and 14 act only on artifacts physically present in the project and **never reach outside it** — in particular the wizard never deletes, modifies, or uninstalls the plugin (that's the user's to manage).
- **In-project seed artifacts are kept out of git history, not committed-then-deleted.** Step 11 untracks (`git rm --cached`, guarded per-path) and gitignores whichever of `skills/<this-skill>/`, `CONTRIBUTING.md`, `build.sh`, `dist/` are present *before* the first commit, so history never contains the wizard or its build/distribute machinery. Cleaner than committing then removing (no scaffold-then-delete commit pair). In the plugin case there's nothing to untrack.
- **Self-removal is offered, never automatic** (Procedure step 14): a pure working-tree cleanup of *whatever subset of the seed footprint is actually present*, on confirmation; declined, it stays on disk, gitignored and dormant, as a re-run/rebuild escape hatch. The seed `README.md` is handled separately — **overwritten** by the project README in step 5, not removed (no seed README exists in the plugin case). **Never** strip any of this out of the template seed repo — only out of a project scaffolded *from* it. Self-deletion is the same human-pulls-the-trigger class as merges/pushes/tags/deploys.
- **The cloned seed `README.md` is the one sanctioned overwrite.** The repo is cloned from a skill-only seed whose `README.md` describes the skill, not the project; step 5 replaces it with the project README. This is the sole exception to "never overwrite without confirmation" — and it is guarded: if the existing README looks hand-written or project-specific rather than seed boilerplate, stop and confirm instead of clobbering. The presence of that seed README (and the skill file) does not make the repo "non-fresh".
- **Imported skills are a pinned git dependency.** Declared in `.skills.json` (sibling to `.mcp.json`) with a tag ref (commit-SHA fallback, never a branch); the `.skills/` fetch dir is gitignored and reconstructed from the manifest. Private-repo auth uses a named credential injected at fetch time — no tokens in the manifest. Written only when `skill_imports` is chosen.
- **The skill is itself versioned** via the frontmatter `version` field (SemVer) — it practices the [[versioning-and-commits]] convention it installs. Bump it when the convention payloads or procedure change, and tag the release in the skills repo. **Version history is not kept in-file:** the changelog lives in the skills repo's git tags + release notes, because once skills are pinned git dependencies the consuming agent has already resolved a version and the history is on-demand reference, not execution context. The in-file `version` is the identity; git carries the history.
- `raw/` is immutable: the skill copies sources in but never edits anything already there; wiki nodes synthesise, never transcribe verbatim.
- The skill performs **no git merge**, **no push**, and **no tag push** without explicit human confirmation — the ground rule it installs (extended to releases/milestone tags in the versioning-and-commits node) binds the wizard too.
- The initial commit and any milestone tag the wizard creates follow the installed standards: a **Conventional Commit** message and an **annotated** `v0.y.z` SemVer tag. A prototype starts in the `0.x` "initial development" range.
- Dates (`updated`, `log.md` entries) use today's date in ISO `YYYY-MM-DD`, obtained from the runtime; relative phrasing is never written into nodes.
- **Run the embedded validator before confirming the scaffold is done.** Iterate until it passes.

## Validator

Extract the Python script below and run it against the scaffolded repo root to confirm conformance.

```python
#!/usr/bin/env python3
"""Validator for the `prototyping-project-setup-wizard` skill output.

Usage:
    python validator.py <repo-root>

Exit code 0 = pass; non-zero = number of failed checks.

Checks the structural + portability contract of a freshly scaffolded repo:
  - required files & directories present
  - AGENTS.md is lean (summary rules + per-convention wikilinks), not a monolith
  - every convention summarised in AGENTS.md has a wiki/conventions/<slug>.md node,
    and every node is linked from AGENTS.md (bidirectional, no orphans/broken links)
  - CLAUDE.md is a thin pointer to AGENTS.md, not a duplicate
  - wiki/index.md and wiki/log.md present; log has a dated setup entry
  - .gitignore present; ignores env/secret files
  - .mcp.json (if present) declares secrets by NAME only — no literal token values
  - no absolute filesystem paths baked into AGENTS.md
"""
import re
import sys
from pathlib import Path

SLUG = "prototyping-project-setup-wizard"
NAME = "prototyping-project-setup-wizard"

CORE_CONVENTIONS = {
    "llm-wiki",
    "knowledge-operations",
    "branch-worktree-lifecycle",
    "test-discipline",
    "versioning-and-commits",
    "deployment",
    "spikes",
    "runtime-portability",
}

# AGENTS.md heuristic: a lean file shouldn't be enormous. Detail belongs in nodes.
AGENTS_MAX_LINES = 120

# Patterns that look like a committed secret value (not a ${NAME} reference).
SECRET_VALUE_RE = re.compile(r':\s*"[A-Za-z0-9+/]{24,}={0,2}"')  # long base64/hex literal
ENV_REF_RE = re.compile(r"\$\{[A-Z0-9_]+\}")
ABS_PATH_RE = re.compile(r"(?m)(^|[\s\"'(])(/Users/|/home/|[A-Za-z]:\\\\)")


def wikilink_slugs(text):
    """Extract <slug> from [[wiki/conventions/<slug>]] links."""
    return set(re.findall(r"\[\[wiki/conventions/([a-z0-9\-]+)\]\]", text))


def main():
    if len(sys.argv) != 2:
        print(f"Usage: {sys.argv[0]} <repo-root>", file=sys.stderr)
        return 2
    root = Path(sys.argv[1]).expanduser().resolve()
    results = []

    def check(cond, msg):
        results.append((bool(cond), msg))

    check(root.is_dir(), f"repo root exists: {root}")

    agents = root / "AGENTS.md"
    claude = root / "CLAUDE.md"
    readme = root / "README.md"
    gitignore = root / ".gitignore"
    wiki = root / "wiki"
    index = wiki / "index.md"
    log = wiki / "log.md"
    conv_dir = wiki / "conventions"

    # --- required files / dirs ---
    check(agents.is_file(), "AGENTS.md present")
    check(claude.is_file(), "CLAUDE.md present")
    check(readme.is_file(), "README.md present")
    check(gitignore.is_file(), ".gitignore present")
    check((root / "raw").is_dir(), "raw/ directory present")
    check(wiki.is_dir(), "wiki/ directory present")
    check(index.is_file(), "wiki/index.md present")
    check(log.is_file(), "wiki/log.md present")
    check(conv_dir.is_dir(), "wiki/conventions/ directory present")

    # at least one build dir (heuristic: a dir containing a tests/ subdir, or a known name)
    build_dirs = [p for p in root.iterdir() if p.is_dir() and (p / "tests").is_dir()]
    known_build = [d for d in ("prototype", "src", "app") if (root / d).is_dir()]
    check(bool(build_dirs or known_build), "a build directory is present (with tests/ or a known name)")

    agents_text = agents.read_text(encoding="utf-8") if agents.is_file() else ""
    claude_text = claude.read_text(encoding="utf-8") if claude.is_file() else ""

    # --- AGENTS.md leanness ---
    if agents_text:
        n_lines = len(agents_text.splitlines())
        check(n_lines <= AGENTS_MAX_LINES,
              f"AGENTS.md is lean (<= {AGENTS_MAX_LINES} lines; got {n_lines})")
        check(not ABS_PATH_RE.search(agents_text),
              "AGENTS.md contains no absolute filesystem paths")

    # --- bidirectional convention link integrity ---
    linked = wikilink_slugs(agents_text)
    node_slugs = set()
    if conv_dir.is_dir():
        node_slugs = {p.stem for p in conv_dir.glob("*.md")}

    # core conventions exist as nodes
    for slug in sorted(CORE_CONVENTIONS):
        check(slug in node_slugs, f"core convention node present: wiki/conventions/{slug}.md")
        check(slug in linked, f"core convention linked from AGENTS.md: [[wiki/conventions/{slug}]]")

    # every AGENTS.md link resolves to a node (no broken links)
    for slug in sorted(linked):
        check(slug in node_slugs,
              f"AGENTS.md link resolves to a node (wiki/conventions/{slug}.md exists)")

    # every node is linked from AGENTS.md (no orphan nodes)
    for slug in sorted(node_slugs):
        check(slug in linked,
              f"convention node is linked from AGENTS.md (no orphan: {slug})")

    # convention nodes have frontmatter + H1
    for p in sorted(conv_dir.glob("*.md")) if conv_dir.is_dir() else []:
        t = p.read_text(encoding="utf-8")
        check(t.startswith("---"), f"{p.name}: has YAML frontmatter")
        check(re.search(r"(?m)^#\s+\S", t) is not None, f"{p.name}: has an H1")

    # --- CLAUDE.md is a thin pointer, not a duplicate ---
    if claude_text:
        check(len(claude_text.splitlines()) <= 10, "CLAUDE.md is thin (<= 10 lines)")
        check("AGENTS.md" in claude_text, "CLAUDE.md points to AGENTS.md")
        check(not wikilink_slugs(claude_text),
              "CLAUDE.md does not duplicate convention links (pointer only)")

    # --- index / log ---
    if index.is_file():
        it = index.read_text(encoding="utf-8")
        check("Conventions" in it, "index.md has a Conventions section")
    if log.is_file():
        lt = log.read_text(encoding="utf-8")
        check(re.search(r"(?m)^##\s+\[\d{4}-\d{2}-\d{2}\]\s+setup\b", lt) is not None,
              "log.md has a dated `setup` entry")

    # --- .gitignore ignores secrets ---
    if gitignore.is_file():
        gt = gitignore.read_text(encoding="utf-8")
        check(re.search(r"(?m)^\.env", gt) is not None, ".gitignore ignores .env files")

    # --- .mcp.json secrets-by-name only ---
    mcp = root / ".mcp.json"
    if mcp.is_file():
        mt = mcp.read_text(encoding="utf-8")
        # any long literal token value is a fail; env refs are fine
        literal_secrets = [m.group(0) for m in SECRET_VALUE_RE.finditer(mt)]
        check(not literal_secrets,
              f".mcp.json declares no literal secret values (found {len(literal_secrets)})")

    failed = [r for r in results if not r[0]]
    passed = [r for r in results if r[0]]
    print(f"=== {SLUG} ({NAME}) ===")
    for ok, msg in results:
        print(("[PASS] " if ok else "[FAIL] ") + msg)
    print(f"--- {len(passed)}/{len(results)} checks passed ---")
    return 0 if not failed else len(failed)


if __name__ == "__main__":
    raise SystemExit(main())
```

## Related

### Related Skills

- [[create-project]] — sibling bootstrap, but for a Second-Brain Project note rather than a code repo.
- [[create-task]] — the rigour/validator pattern this skill mirrors (single file, embedded validator run every time).

### Related Notes

- [[Reusable Project Conventions]] — the convention payload this skill decompiles (LLM wiki, knowledge ops, branch lifecycle, test discipline, spikes, runtime portability).
- [[Making an Agent Harness Portable]] — the source of the portability ladder and the lean-`AGENTS.md`-+-on-demand-detail architecture.

## Sources

- Convention payload derived from [[Reusable Project Conventions]] (itself extracted from the VRAA project's wiki + CLAUDE.md), and the portability layer from [[Making an Agent Harness Portable]] (AAIF / AGENTS.md / MCP, June 2026).
- Single-file self-decompiling skill structure, rich triggering `description`, and always-run embedded Python validator follow the house pattern set by [[create-task]].
- Architecture decision (2026-06-13): conventions are decompiled as **summary rules in a thin `AGENTS.md` Map of Content (MOC) + atomic detail nodes under `wiki/conventions/`**, rather than inlined into one large `AGENTS.md`. Rationale: a MOC keeps the always-in-context instruction file small and lets the agent fetch the relevant convention on demand (progressive disclosure / better context management), while still satisfying the atomic-knowledge-graph rule and the AGENTS.md portability standard. Prompted by Tylen's observation that a huge `AGENTS.md` held in context is wasteful — the agent should look up relevant info, not store all of it.
- **Version history lives in the skills repo, not in this file.** The skill carries only a `version:` field (its identity); the changelog lives in the source repo's git tags + generated release notes. Rationale (2026-06-13): once skills are consumed as pinned git dependencies via `.skills.json`, the consuming agent has already resolved a version — the *history* of how the skill evolved is on-demand reference material, not execution context, and baking it into the always-loaded file is the same "fat file in context" waste the MOC design avoids. The `.skills.json` manifest re-attaches the file to its repo, so the canonical history is always one git reference away. To see what changed between versions, consult the skills repo's release tags.