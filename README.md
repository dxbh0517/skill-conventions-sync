# skill-conventions-sync

Apply your shared templates to a repo and find drift later; works on new and existing repos.

Part of [dxbh-skills](https://github.com/dxbh0517/dxbh-skills). Browse all skills at
[skills.dxbh.dev](https://skills.dxbh.dev).

## What it does

Apply the conventions profile's shared templates to a repository - task runner config, git hooks, the CI workflow, env validation, the production-database guard, dependency-update config, the script contract - and later find and fix drift when the templates change or a repo wanders off. Works on brand-new repos (during new-project) and on existing ones that drifted; dry run with diffs by default, managed files overwritten only on request, starter files copied once and then owned by the repo.

Goal: every repo carries the same managed files as the profile's template folder, byte for byte, and the differences that remain are deliberate and written down.

## Install

```sh
# 1. skills CLI
npx skills add dxbh0517/skill-conventions-sync

# 2. hub installer
git clone https://github.com/dxbh0517/dxbh-skills && ./dxbh-skills/install.sh conventions-sync

# 3./4. manual: clone and symlink into your harness's skills folder
git clone https://github.com/dxbh0517/skill-conventions-sync
ln -s "$PWD/skill-conventions-sync/skills/conventions-sync" ~/.claude/skills/conventions-sync   # Claude Code
# or ~/.agents/skills/conventions-sync, ~/.cursor/skills/conventions-sync, ~/.codex/skills/conventions-sync
```

## Triggers

Use when the user says "apply my templates to this repo", "sync templates", "this repo drifted from my conventions", "update every repo's CI to the new template", "roll out the new lefthook config", "bring this old project up to my standard", or as steps L5-L6 and L10 of new-project.

Not for creating repos or cloud resources (repo-create, hosting-link, data-provision) or for designing the templates themselves (project-bootstrap, quality-gates, secrets-hygiene).

Works alongside [new-project](https://skills.dxbh.dev/skills/new-project), [project-bootstrap](https://skills.dxbh.dev/skills/project-bootstrap), [quality-gates](https://skills.dxbh.dev/skills/quality-gates), [secrets-hygiene](https://skills.dxbh.dev/skills/secrets-hygiene), [project-doctor](https://skills.dxbh.dev/skills/project-doctor) if installed; it does not need them.

## Requirements

- `node>=20`
- `git`
- Harnesses: Claude Code, Codex, Cursor, T3 Code.

## Privacy

`scripts/sync-templates.mjs` reads templates from the folder in your profile (or installed companion skills) and is a dry run unless you pass `--write`. No network access.

## Development

```sh
python3 tools/check_skill.py
bash tests/run.sh
```

## License

MIT
