# mise as the task runner

Contract tasks live under `[tasks.<name>]`; tools are pinned under
`[tools]` (the same major the host runs). project-bootstrap's
`assets/mise.toml` is the companion template.

Traps seen in real migrations:

- `[env] _.file = ".env.local"` loads values **over** variables passed on the
  command line inside tasks: `PORT=4000 mise run dev` still gets `.env.local`'s
  `PORT`. Set overrides inline inside the task (`run = "PORT=4000 pnpm start"`).
- Steps that write `.env.local` and steps that read it must be separate
  processes: `setup` runs `mise exec -- pnpm db:deploy` after the env step so
  the new values are seen.
- With mise activated in the shell, every value in `.env.local` reaches every
  command run in that folder, including agents' commands: one more reason
  `.env.local` must hold only local values.
- `mise trust` is needed once per clone and worktree before tasks run.
- `{{config_root}}` in a task points at the repo root (useful when shared
  scripts take the project folder as an argument).

Per-repo additions that must not touch the managed `mise.toml` go into
`mise.local.toml` (git-ignored) for personal tweaks, or into the template
behind a no-op default when every repo should have them.
