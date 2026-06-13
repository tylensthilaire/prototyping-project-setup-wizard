# prototyping-project-setup-wizard

A self-decompiling skill that turns a fresh repo into a fully-scaffolded prototyping project: an LLM-maintained wiki knowledge base, a portable `AGENTS.md`, test scaffolding, dependency manifests, a recommended deployment platform, and ingested source documentation — all conforming to a stable, reusable set of conventions.

**Version:** 0.9.1

> Maintaining or releasing this skill? See [CONTRIBUTING.md](./CONTRIBUTING.md) for the repo layout, build, and release process.

## What it does

On first run, it:

1. **Preflights the environment** — checks for a Unix-like shell, Python 3, and git; asks how to proceed only if something's missing.
2. **Interviews you** about the project: from-scratch vs an existing coded design system, tech stack, which agent runtimes will work in the repo, MCP/tool servers, source-document ingestion (incl. cloud connectors like Google Drive), test framework, database/server needs, a recommended deployment platform, imported skills, git remote, and branch prefixes.
3. **Scaffolds the repo** — `AGENTS.md` (a thin Map of Content), thin host-pointer files only for agents that don't read `AGENTS.md` natively, a project `README.md`, `.gitignore`, `.mcp.json`, `.skills.json`, a `wiki/` knowledge base, and a test scaffold.
4. **Decompiles its conventions** into eight atomic `wiki/conventions/` nodes (seven verbatim, plus a generated `deployment` node), each summarised by one line in `AGENTS.md`.
5. **Ingests your briefs/docs** into the wiki as an atomic, cross-linked knowledge graph.
6. **Validates** the scaffold with an embedded Python validator before finishing.

After a successful run the repo is self-contained and no longer depends on the skill — it has "decompiled itself" into the project, and offers to remove itself from disk.

## The conventions it installs

- **LLM-maintained wiki** — human owns `raw/`, the agent owns `wiki/`, `AGENTS.md` is the contract.
- **Knowledge operations** — ingest / query / lint / append-only log.
- **Branch & worktree lifecycle** — board-driven, no AI merges without human confirmation.
- **Test discipline** — tests are the merge gate; ID-linked scenarios.
- **Versioning & commits** — Conventional Commits drive SemVer bumps; milestones are annotated git release tags.
- **Deployment** — recommended platform, build/deploy commands, human-run launch.
- **Spikes** — timeboxed, non-destructive explorations producing an adopt/reject recommendation.
- **Runtime portability** — capability-relative instructions, secrets/paths/model-tiers at the host boundary, skills imported as a pinned git dependency.

## Getting started

Three ways to start, depending on how you work. All end the same way: run the wizard, answer the interview, and it scaffolds the project around you.

### 1. From the GitHub template

**This repository is a GitHub template.** A new project starts as a copy of it:

1. Click **“Use this template” → “Create a new repository”** and create your project repo.
2. Clone it locally and open it in your agent (Cowork / Claude Code / etc.).
3. Ask the agent to **“set up this project”** or **“run the setup wizard.”**
4. Answer the interview questions.
5. Review the scaffold, then make the first commit and (optionally) a `v0.1.0` baseline tag — the wizard prepares but never merges, pushes, tags, or deploys without you.

### 2. Let your agent set it up from this repo

If you're in an agent, you don't need GitHub's UI — point the agent at this repo and ask it to start a project, e.g.:

> "Using the prototyping-project-setup-wizard at `<URL of this repo>`, create a new project repo from it and run the setup wizard."

The agent creates a new repository seeded from this one (**starting fresh — not carrying over this repo's git history**), then runs the wizard inside it.

### 3. Install as a plugin

To have the skill available across projects without templating, download `prototyping-project-setup-wizard.plugin` from this repo's [Releases](../../releases) and install it in Cowork / your plugin manager. Then run it inside any fresh project directory.

---

On a successful run the wizard decompiles itself into the project — writing `AGENTS.md` + the `wiki/` knowledge base, replacing this seed README with a project README, keeping itself out of the new project's git history, and offering to remove itself from disk at the end. You finish with a clean project repo.
