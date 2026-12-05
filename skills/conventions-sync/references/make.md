# make as the task runner

project-bootstrap's `assets/Makefile` is the companion template.

- Declare every contract target `.PHONY`; use `test-unit`, `db-migrate`
  (colons do not work in target names).
- Recipes need tabs; `.editorconfig` sets `indent_style = tab` for
  `Makefile`.
- Load `.env.local` explicitly only for the targets that need it
  (`set -a; . ./.env.local; set +a; <command>` inside the recipe) rather
  than `include .env.local`, which turns values into make variables and
  breaks on `$` and spaces.
- `MAKEFLAGS += --no-print-directory` and `SHELL := bash` with
  `.SHELLFLAGS := -eu -o pipefail -c` keep failures visible.
- Pin tools outside make (mise `[tools]`, version files).
