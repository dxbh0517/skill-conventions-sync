# just as the task runner

Recipes map to the contract (`setup`, `dev`, `check`, `test-unit` or
`test:unit` via quoting, `db-migrate`, ...). project-bootstrap's
`assets/justfile` is the companion template.

- Load env with `set dotenv-load` and `set dotenv-filename := ".env.local"`;
  unlike mise, variables already set in the environment win over the file,
  so `PORT=4000 just dev` works as expected.
- Pin tool versions elsewhere (mise `[tools]` without tasks, `.nvmrc`,
  `.python-version`, `rust-toolchain.toml`); just does not install tools.
- Recipes run each line in a new shell unless the recipe uses a shebang
  (`#!/usr/bin/env bash` + `set -euo pipefail`); multi-step setup recipes
  should use one.
- Hooks call `just check` so the hook config can stay identical across repos.
