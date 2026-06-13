# Contributing / maintaining

This is the maintainer's guide for the **prototyping-project-setup-wizard** skill. End users don't need any of this — see [README.md](./README.md) for installing and using the skill.

## Repository layout

```
.
├── skills/
│   └── prototyping-project-setup-wizard/
│       └── SKILL.md          # the skill — single source of truth (single file, embedded validator)
├── build.sh                  # builds the distributable .plugin from SKILL.md
├── .gitignore
├── README.md                 # user-facing
└── CONTRIBUTING.md           # this file
```

## Editing the skill

`SKILL.md` is the single source of truth. A few rules keep it consistent:

- **The seven convention nodes in §C are verbatim.** They're copied byte-for-byte into every scaffolded project, so editing the *wording* of a convention happens here, in the §C payload — never by paraphrasing at scaffold time. The eighth node, `deployment`, is the deliberate exception (generated per project).
- **Keep the embedded Python validator in sync.** It's the single ```python block at the foot of the file. If you add a required file, directory, or convention node, update the validator's checks (and `CORE_CONVENTIONS`) to match — the validator is the contract the scaffold must satisfy.
- **Code fences must stay balanced.** The build reads exactly one ```python block; an unbalanced fence breaks extraction.
- **No vault-specific frontmatter for distribution.** The canonical authoring copy may carry extra keys (Obsidian `title`, `related-skills` wikilinks, etc.), but the committed `SKILL.md` frontmatter should be just `name`, `version`, `description`.

## Building the .plugin

```bash
./build.sh                 # -> dist/prototyping-project-setup-wizard.plugin
./build.sh /path/to/out    # -> writes the .plugin into /path/to/out
```

The script reads the `version:` from `SKILL.md` (so the plugin manifest can never drift from the skill), generates the manifest, validates the bundle (kebab-case name, semver version, present `SKILL.md`, balanced fences, validator present, no vault wikilinks), and zips it to a `.plugin`. The output is gitignored.

> Why a script and not copy-paste commands? It's the single source of truth for *how to build*, so the docs and the build can't disagree — and it's the same "keep logic in a standalone script, reference it capability-relative" principle the skill's runtime-portability convention installs.

## Versioning

The skill follows the [SemVer](https://semver.org/) + [Conventional Commits](https://www.conventionalcommits.org/) convention it installs. **Version history lives in git** (tags + release notes), not in the file — the skill carries only a `version:` field. `0.x` while it's a maturing tool.

## Releasing a new version

1. Make the change in `skills/<name>/SKILL.md` and bump its `version:` (SemVer).
2. Commit with a Conventional Commit message (`feat:` / `fix:` / `chore:` …).
3. Tag an annotated release: `git tag -a vX.Y.Z -m "…"` and push it (`git push --follow-tags`).
4. Build the bundle: `./build.sh`.
5. Create the GitHub Release for the tag, attach `dist/<name>.plugin`, and write the release notes (these are the changelog).

The manifest version is derived from `SKILL.md` by `build.sh`, so step 1's bump is the only place you set the version.
