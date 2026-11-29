# project-me

Bring a directory into my project structure: one outer repo holding what
surrounds the project (notes, ideas, logs, tickets, never pushed) and one
inner repo holding the project itself (gitignored by the outer repo, has
its own history, meant to be pushed).

Phases: checks, report, questions, migration. Nothing is changed before my
answers. Call it with `confirm-me` or `snap-me` and those apply as usual.
Works from the structure below, not from other projects on the system.
Only if I name a dir ("`project-me` like `<dir>`") read that one too, and
only for details this file does not cover.

## The structure

```
<dir>/                    outer repo: own git repo, never pushed
├─ CLAUDE.md              project instructions (template below)
├─ .gitignore             lists <name>/ and <name>-worktrees/
├─ ideas.md               loose ideas, not yet tickets
├─ logs/                  log-YYYY-MM-DD.md files (written by `log-me`)
├─ tickets/               README.md, _template.md, <id>-<slug>.md
├─ <name>/                inner repo: the project, own history, pushed
└─ <name>-worktrees/      only when worktrees are used, gitignored
```

- `<name>` is the project's own name (from its manifest or README), not
  the dir name or number.
- Optional extras can exist (`prototypes/`, `research/`, `reviews/`,
  `boards/`, tool state dirs). `project-me` never creates them, and leaves
  existing ones alone.
- The inner repo is public or meant to be: no hostnames, usernames,
  absolute home paths or outer-dir names in it. Outer files never go into
  it, inner files never into the outer repo.

### Outer `CLAUDE.md` template

```
# <dir>

<one or two lines: what this working dir is for>

## Two repos, don't mix them up

- This outer dir is its own git repo, tracking `CLAUDE.md`, `ideas.md`,
  `logs/` and `tickets/`. It is private notes; nothing here is pushed.
- `<name>/` is the inner repo: the project itself, meant to be pushed. It
  is gitignored here and has its own history. Keep it free of private
  details (hostnames, usernames, absolute home paths, names of other
  projects). Don't put outer files into it or the reverse.

## Tickets

One Markdown file per ticket in `tickets/`. Read `tickets/README.md`
before creating or updating one; start new ones from
`tickets/_template.md`. When you finish implementing a ticket, set
`status: testing` (not `done`); I test it and mark it `done`.

## Logs

Record what was done in `logs/log-YYYY-MM-DD.md` (`log-me` writes it),
including mistakes and open follow-ups.
```

### Tickets

`tickets/README.md` (minimal, written by `project-me`):

- One file per ticket: `tickets/<id>-<slug>.md`. `id` is a zero-padded
  number of at least 3 digits, unique, highest + 1, and lives in the
  filename only. `slug` is the short kebab-case title.
- Copy `_template.md` to start one. Refer to other tickets by id.
- Status in YAML front matter: `open | design | in-progress | testing |
  blocked | deferred | done`. `testing` means implemented, waiting for me.
- Required sections: Problem / motivation, Acceptance criteria (1-4
  verifiable checkboxes). Optional: Summary (filled in when moving to
  `testing`: what was done, "To test: ..."), Proposed approach, Notes
  (dated log).

`tickets/_template.md`:

```
---
status: open
area: <scope, e.g. ui, cli, docs>
---

# <Short imperative title>

## Summary

<Optional. Filled in when moving to `testing`: 2-5 lines on what was done
and "To test: ...".>

## Problem / motivation

<Why this matters, what's broken or missing.>

## Acceptance criteria

- [ ] <concrete, verifiable condition>
- [ ] <concrete, verifiable condition>

## Proposed approach

<Optional.>

## Notes

<Dated running log of decisions and context.>
```

## 1. Checks (read-only)

Target is the directory I point at, else the working directory.

1. **Sanity: is there a project?** Soft check, not a definition. Look for
   code, build or manifest files (`package.json`, `Cargo.toml`,
   `pyproject.toml`, `Makefile`, scripts, sources), a README, a git repo.
   Not strictly code (a docs or config project counts). Refuse, change
   nothing and say why if the dir is basically empty or holds just a few
   loose files (e.g. one small text file).
2. **Compare against the structure above.** Report per item: present,
   missing or deviating.
3. **Current state.** Is the dir itself a git repo? Is it inside another
   repo? Branch, remote, uncommitted changes, stashes, submodules,
   worktrees, unpushed commits.
4. **Blockers.** Running processes with cwd or open files in the dir
   (`lsof +D`, `ps`, dev servers, watchers, containers), editors,
   tmux/shell sessions, systemd units or cron entries or symlinks or
   configs elsewhere that point at the current path, hardcoded absolute
   paths inside the project, uncommitted changes, anything that makes a
   move unsafe.

## 2. Plan and report

Think about the cheapest path from the current state to the structure:

- Dir root is a repo of the project (usual case): the whole repo moves
  as-is into `<name>/` (plain move, `.git` included, no history rewrite,
  no `git mv`). A new outer repo is created at the dir root.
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
material, how to handle each blocker. No questions about things the
structure above settles. Wait for my answers.

## 4. Migrate

Only after my answers. Stop and report, do not force, if a blocker is
still there or something unexpected comes up.

- Plain moves, no history rewriting, never delete.
- Create the missing outer files from the templates above.
- Outer repo: `git init`, one commit "Initial commit: notes, logs,
  tickets". Inner repo: left as it was, no new commits unless needed.
- Fix what the move breaks (paths, links, symlinks, configs) that I
  agreed to.
- No remote, no push, no repo creation on a hosting service unless I
  asked for it. Only tell me what is missing for pushing.
- Verify: both repos clean and separate, the outer ignores the inner, the
  project still builds or starts if it did before, and report what was
  done, skipped and left for me.
