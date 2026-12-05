# Templates: managed, starter, exceptions

## Managed files

Kept byte-identical to the template so a single diff shows drift. Typical:
CI workflow, hook config, task runner config, database guard, dependency
update config. Rules:

- Edit the template, not the copy; then sync every repo.
- No per-repo placeholders inside managed files. If a value differs per
  repo, it belongs in an env var, the task runner's local override
  (`mise.local.toml`, git-ignored) or a starter file.
- A header comment names the template path, so whoever opens the file knows
  where to change it.

## Starter files

Copied when missing, then owned by the repo: env validation schema,
`.env.example`, Playwright config, seed script. Sync never overwrites them;
project-doctor only reports "starter never copied".

Special cases the sync script handles:

- an env-validation starter is skipped when the repo already validates env
  (`src/env.ts`, `src/env.mjs`, `src/lib/env.ts`, `lib/env.ts`, `env.ts`, ...);
- a starter under `src/` is skipped when the repo has no `src/` folder,
  with a note to place it by hand.

## Per-repo exceptions

When a managed file must differ (an extra task in `mise.toml`, a different
pre-push for a repo without integration tests):

1. Prefer making the template accept it (a task that is a no-op when the
   script is missing, a hook that runs `check` which the repo defines).
2. Otherwise keep the difference, mark it in the file
   (`# local change: <reason>`), and record it in `.project/setup-log.md`.
   The next sync shows it as drift; the marker tells the reader to keep it.
3. Remove `--write` for that file in bulk runs (`--only` the others).

## Template changes that need care

- **CI action pins**: bump the SHA in the template, sync, and let each
  repo's CI prove it.
- **Runtime version** (`node = "24"` → `"26"`): also update the hosting
  project's runtime (hosting-link) in the same change, or builds and local
  runs diverge.
- **Hook changes** that add a slow check: measure the hook time in one repo
  first (quality-gates keeps pre-commit to seconds).
- **Guard changes**: test with a fake hosted URL in one repo
  (`DATABASE_URL=postgres://u:p@db.example.com/x <pm> db:migrate` must
  refuse) before rolling out.
