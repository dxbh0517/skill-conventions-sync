---
name: conventions-sync
description: Apply the conventions profile's shared templates to a repository - task runner config, git hooks, the CI workflow, env validation, the production-database guard, dependency-update config, the script contract - and later find and fix drift when the templates change or a repo wanders off. Works on brand-new repos (during new-project) and on existing ones that drifted; dry run with diffs by default, managed files overwritten only on request, starter files copied once and then owned by the repo. Use when the user says "apply my templates to this repo", "sync templates", "this repo drifted from my conventions", "update every repo's CI to the new template", "roll out the new lefthook config", "bring this old project up to my standard", or as steps L5-L6 and L10 of new-project. Not for creating repos or cloud resources (repo-create, hosting-link, data-provision) or for designing the templates themselves (project-bootstrap, quality-gates, secrets-hygiene).
---

# Conventions sync

Goal: every repo carries the same managed files as the profile's template
folder, byte for byte, and the differences that remain are deliberate and
written down.

## Sources

The profile's `templates` section lists each file with `src`, `dest` and
`mode`:

- **managed**: identical across repos; `--write` overwrites. Change the
  template, then sync every repo.
- **starter**: copied once when missing (env validation, `.env.example`),
  then adapted per app and never overwritten.

`templates.source` is either a folder (for example a shared infra repo) or
`companions`, which takes the assets of the installed dxbh skills (quality-gates CI and
hooks, project-bootstrap task runner and env example, secrets-hygiene guard
and env validation, release-flow migrate-on-deploy). The script looks in the agent skills folders and in the
dxbh-skills installer's checkout folder (`DXBH_SKILLS_HOME`, default
`~/.local/share/dxbh-skills`). If `templates.sync_command` is set, the user has their own
tool; use it and keep this skill's script for checking.
How managed and starter files, placeholders and per-repo exceptions work:
[references/templates.md](references/templates.md).

## Workflow

### 1. Compare (read-only)

```bash
node <this skill>/scripts/sync-templates.mjs <repo>          # exit 1 = drift; shows diffs
node <this skill>/scripts/sync-templates.mjs <repo> --json   # for scripts and project-doctor
```

For each file: `same`, `differs` (with a unified diff), `missing`,
`starter-present`, or `source-missing`. When the repo uses Prettier, a
`.prettierignore` line reports managed files the formatter could still
rewrite: a pre-commit format hook otherwise reformats them (JSON arrays
collapse) and the repo drifts on its very first commit. `--write` adds them. Read the diffs with the user. A
difference is either drift (sync it) or a real per-repo need (keep it, and
record why in the repo's `.project/setup-log.md` or a comment at the top of
the file, so the next sync does not undo it blindly).

### 2. Write

```bash
node <this skill>/scripts/sync-templates.mjs <repo> --write [--only mise.toml,lefthook.yml]
git -C <repo> diff --stat
```

Commit on a branch (`chore/sync-templates`), never straight to the
default branch of an existing repo, and let CI run. In a brand-new repo
this happens before the first commit.

### 3. Wire what templates cannot

Templates are files; some conventions are edits to files the repo owns:

- **Script contract** in `package.json` (or pyproject/justfile): `dev`,
  `lint`, `typecheck`, `test:unit`, `test:int`, `test:e2e`, `db:migrate`,
  `db:deploy`, `db:seed`, `db:reset`, `db:check` (project-bootstrap's
  contract). Missing ones become honest stubs so hooks and CI can call them.
- **Guard wiring**: every migrate/seed/reset script runs the guard first.
- **Migrate on deploy** where the profile's `environments.migrate_on_deploy`
  says so (`vercel-build` script or the host's release command).
- **Lifecycle scripts**: pnpm 10's `onlyBuiltDependencies` for packages
  that need install scripts (ORM engines, esbuild, sharp).
- **ORM client generation** in `postinstall`.
- **Generated types before typecheck**: frameworks that generate route
  types need that step first (Next.js 15.5+: `"typecheck": "next typegen && tsc --noEmit"`,
  or `LayoutProps`/`PageProps` are unknown on a fresh clone and in CI).
- **Matching versions** for CLI/runtime pairs (`prisma` and
  `@prisma/client`): add both with the same exact version, because a
  package's `latest` tag can be a pre-release.

Task-runner specifics: [references/mise.md](references/mise.md),
[references/just.md](references/just.md), [references/make.md](references/make.md).

### 4. Run setup and prove it

```bash
cd <repo> && <task runner> setup     # deps, hooks, own local database, .env.local, migrate, seed
<task runner> check
node <project-doctor>/scripts/doctor.mjs <repo> --local-only
```

In a linked worktree, hooks must be installed for that worktree; if an old
tool left `core.hooksPath` (husky), the new hooks never run. The profile's
`hooks_install` script or quality-gates' guidance handles both cases.

### 5. Many repos

```bash
for r in <code_root>/*/*/; do [ -d "$r/.git" ] && node <this skill>/scripts/sync-templates.mjs "$r" --quiet >/dev/null || echo "drift: $r"; done
```

List drifted repos first; sync one, check it, then the rest, each on its
own branch and PR. Repos in the dormant tier are skipped.

## Existing repos that drifted a lot

When a repo predates the conventions (several lockfiles, husky, a CI
workflow that builds what the host already builds, no task runner), do the
structural moves first with these dxbh skills, if installed: **project-bootstrap**
(package manager, task contract, local database per worktree),
**quality-gates** (hooks and CI), **secrets-hygiene** (guard, env
validation). Then run this skill to make the files identical to the
templates.
