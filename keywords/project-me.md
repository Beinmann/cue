# project-me

Bring a directory into my project structure: one outer repo holding what
surrounds the project (notes, ideas, logs, tickets, never pushed) and one
inner repo holding the project itself (gitignored by the outer repo, has
its own history, meant to be pushed).

Phases: checks, report, questions, migration. Nothing is changed before my
answers. Call it with `confirm-me` or `snap-me` and those apply as usual.

## 1. Checks (read-only)

Target is the directory I point at, else the working directory.

1. **Sanity: is there a project?** Soft check, not a definition. Look for
   code, build or manifest files (`package.json`, `Cargo.toml`,
   `pyproject.toml`, `Makefile`, scripts, sources), a README, a git repo.
   Not strictly code (a docs or config project counts). Refuse, change
   nothing and say why if the dir is basically empty or holds just a few
   loose files (e.g. one small text file).
2. **Learn my conventions from siblings.** List the sibling dirs of the
   target (and `~/Main/Everything` if present) and read the `CLAUDE.md`,
   `.gitignore` and layout of 2-4 that already follow the structure. Use
   them, not memory, as the reference: they define what "fits" today.
3. **Compare against the structure.** The target layout is:
   - outer dir: own git repo (never pushed), with `CLAUDE.md` (two-repos
     warning, ticket rules, privacy rules for the inner repo), `.gitignore`
     (inner repo and its `<name>-worktrees/`), `logs/`, `tickets/` (with
     `README.md`, `_template.md`), `ideas.md`
   - inner repo `<project-name>/`: the project, named after the project,
     not the dir number
   - `<project-name>-worktrees/` next to it when worktrees are used
   Report per item: present, missing or deviating.
4. **Current state.** Is the dir itself a git repo? Is it inside another
   repo? Branch, remote, uncommitted changes, stashes, submodules,
   worktrees, unpushed commits.
5. **Blockers.** Running processes with cwd or open files in the dir
   (`lsof +D`, `ps`, dev servers, watchers, containers), editors,
   tmux/shell sessions, systemd units or cron entries or symlinks or
   configs elsewhere that point at the current path, hardcoded absolute
   paths inside the project, uncommitted changes, anything that makes a
   move unsafe.

## 2. Plan and report

Think about the cheapest path from the current state to the structure:

- Dir root is a repo of the project (usual case): the whole repo moves
  as-is into `<project-name>/` (plain move, `.git` included, no history
  rewrite, no `git mv`). A new outer repo is created at the dir root.
- Dir is already an outer repo with the project nested: no move, only add
  what is missing.
- Files already committed that are clearly outer material (notes, logs,
  tickets) and sit in an outer repo stay there, no move. Loose notes next
  to the project move to the outer dir. Unsure: ask.

Report short and skimmable: verdict, current state, gaps, the planned
steps, blockers. Mark ⚠️ blockers, ❓ the questions.

## 3. Ask

Ask every unclear thing in one batch (as in `quiz-me`), each with a
proposed default so I can reply "yes": project name, what counts as outer
material, how to handle each blocker, anything the siblings do not settle.
Wait for my answers. No questions about things the siblings settle.

## 4. Migrate

Only after my answers. Stop and report, do not force, if a blocker is
still there or something unexpected comes up.

- Plain moves, no history rewriting, never delete.
- Create the missing outer files from what the siblings use, not from
  invention; the outer `CLAUDE.md` names the inner repo and its privacy
  rules.
- Outer repo: `git init`, one commit "Initial commit: notes, logs,
  tickets". Inner repo: left as it was, no new commits unless needed.
- Fix what the move breaks (paths, links, symlinks, configs) that I
  agreed to.
- No remote, no push, no repo creation on a hosting service unless I
  asked for it. Only tell me what is missing for pushing.
- Verify: both repos clean and separate, the outer ignores the inner, the
  project still builds or starts if it did before, and report what was
  done, skipped and left for me.
