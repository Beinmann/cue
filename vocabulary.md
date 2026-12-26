# Personal vocabulary

Using keywords to interact with ai's. Decided to keep this (2026-11-25). Public repo so I can clone this from machines without my github login

Keywords I use in any project. When a message contains one, follow its
definition. All end in `-me`.

## Visual alphabet

Keywords that report status or ask me something mark lines with a few
emoji so I can skim and see the important points first. One symbol has one
meaning, in every keyword:

- ❓ waiting on me: a question or decision only I can answer
- ⚠️ problem or risk: failure, blocker, corrected or open item
- 📍 current: in progress, where we are
- ✅ done
- 👉 next action
- 💡 idea
- 🎫 became a ticket

Rules:
- Budget: at most 3 different symbols per response, on average about 1.
  Repeating one symbol is calm, variety is the noise.
- Mark the exception, not the norm: routine items (todo, untested, passed,
  started) stay plain. No emoji at all is a valid answer, e.g. `close-me`
  with nothing open.
- Only at the start of a line or tree node, one per line. Never mid-sentence
  and never in code, commits, files or tickets. Chat output only; widgets
  and boards use their own styling.
- Home symbols per keyword, nothing beyond them:
  - `todo-me`, `step-me`: 📍 current, ✅ done
  - `test-me`: ⚠️ failed
  - `spec-me`: ⚠️ corrected or open cases
  - `brief-me`: ❓ needs my decision, ⚠️ blocked
  - `status-me`: 👉 next action
  - `close-me`: ⚠️ each open item
  - `progress-me`: ✅ done, 📍 current, 👉 next, ❓ waiting on me
  - `path-me`: as defined there
  - `wave-me`, `wave-me-light`: ❓ each held-back unclear item, ⚠️ failures
  - `sweep-me`: ⚠️ failures
  - `quiz-me`, `chisel-me`, `ask-me`, `interview-me`, `confirm-me`,
    `collect-me`: ❓ on the questions
  - all others: none, except ❓ for something waiting on me and ⚠️ for a
    real problem

## Acting

- **log-close-me**: `log-me`, then `close-me`, in one go. Both work as
  defined, with one difference: if `log-me` finds no fitting outer
  directory, do not ask, create `logs/` under the current directory (if
  missing) and write there. The log is written first, so `close-me` judges
  the state after it.
- **wave-me**: I point at a collection of things to do (list, tickets,
  notes, selection) and want it done in two waves. Wave 1: everything clear
  enough to implement is implemented in the background by one agent, in one
  worktree on one branch (one commit per item, one merge into `main`, as in
  `land-me`). Only a large change may get its own agent and branch. Ask me
  no questions about clear items; tell me which ones you started. Wave 2:
  nothing is dropped. The unclear items are held back, not implemented. If
  the project has a `questions.md` (see `wave-me-light`), read it first:
  entries marked answered there count as answers: answered items that are
  not yet merged are clear now and go into wave 1; open ones are asked. Ask
  me your questions in one batch (as in `quiz-me`) in the foreground and
  discuss until each can be implemented competently, then implement those in
  the background too. If my answers still leave items unclear or raise new
  questions, you may ask one more round, but only when really necessary
  (rare; most runs have a single round): the goal is turning ideas into
  product quickly, not a long interview. Be critical of my input, not
  accepting: if an answer or idea has a clear flaw, conflicts with existing
  keywords or rules, or carries a risk, say so briefly and ask before
  implementing that item. Failures (tests, merge conflicts) are reported,
  not forced. Marking: once an item is merged into `main`, mark it as done
  in place in the collection I pointed at (ideas file, list, ticket), with at
  least the date, in that item's commit. Only merged items are marked;
  held-back, failed and unmerged ones stay untouched. Never move items to
  an archive; I do that myself later.
- **park-me**: capture the idea as a ticket or note (not code) and return to
  what we were doing.
- **ticket-me**: create a ticket for this (what we're discussing or pointing
  at). Ticket only, no code.
- **ask-me**: ask me 2-5 questions in one batch, then go ahead with the
  work on my answers, no further confirmation. Questions only where the
  answer changes what you build, each with a proposed default so I can reply
  "yes"; take the default for anything I leave unanswered. If the project
  has a `questions.md` (see `wave-me-light`), read it first and do not
  re-ask answered entries. Differs from
  `quiz-me` (asks everything needed, before starting) and `chisel-me`
  (stops after a summary, no work).
- **interview-me** (working title): get to the best possible answer over
  several turns, interactively. Ask only 1-2 questions per turn, never a
  big batch, each with a proposed default so I can reply "yes"; build on my
  previous answer for the next question. Stop asking as soon as you could
  answer or implement competently, say so in one line, then: if my request
  was to act, go ahead; otherwise give the result or a short summary. For
  simple things one turn is enough. Differs from `ask-me` (one batch of
  2-5, then works), `quiz-me` (all questions in one batch), `chisel-me`
  (1-2 turns, summary only, no work) and `brainstorm-me` (discussion, no
  verdict).
- **log-me**: write a log of this session into a dated file in `logs/` of
  the project's outer directory. Work from context first. If context is thin
  (e.g. after compaction), fill gaps with cheap read-only checks only: `git
  log` since the previous section, `git status`, `git diff --stat`, the day's
  last log section; no wider exploring. Find the outer dir in this order:
  (1) the superproject root if the project is a git submodule; (2) the
  nearest ancestor that is a git repo containing the project (gitignored
  nested clone); (3) the parent of the project repo if it is not a repo and
  holds `CLAUDE.md` or `logs/`, or the working directory if it is a non-git
  dir containing the project repo. If none fits (project dir only), ask
  where to write and write nothing before the answer. Do not stage or commit
  the log or the notes below by default; only when I ask (e.g. `log-me
  commit`), commit just that day's log file in the repo that holds `logs/`,
  message "Add log YYYY-MM-DD" (new file) or "Update log YYYY-MM-DD"
  (appended), plus the `docs/` changes `log-me` made, in the repo that holds
  them, never push. File: `logs/log-YYYY-MM-DD.md` (create `logs/` if
  missing). The
  log day starts at 06:00: take the date from the current time minus 6
  hours, so before 06:00 it is still the previous day's file (the section
  heading keeps the real clock time). Never overwrite or rewrite existing
  content: if that day's file exists, append a new section; otherwise
  create it with a `# Log YYYY-MM-DD` title. I may call it several times
  per session: a section covers only what happened since the previous
  `log-me` in this session (if you cannot tell, e.g. after compaction, read
  the last section of that day's file and continue from there); if nothing
  is new, say so and write nothing; only commits made during this session
  count. Section:
  `## HH:MM – <short session goal>`, then `### Steps` (chronological, the
  path through the whole session: what I asked, what you did with files
  touched, commit hashes, the commands that mattered with their results
  trimmed to the relevant lines, dead ends and changes of direction, failed
  attempts too; results and numbers such as test counts; multi-line entries
  are fine), then `### Decisions` (what was chosen and why, alternatives
  rejected and why), `### Mistakes` (and gotchas), `### Open follow-ups`
  (the end state: done, untested, uncommitted, and the exact next step);
  omit empty ones. Length follows the session, no cap: every commit, merge,
  decision and failed attempt of the session appears. A short session stays
  short (about 30 lines, no padding), a day-long one may reach 100-200+
  lines. The log is for later agents (recent work, searching past changes,
  debugging history), not for looks. Leave out secrets, tokens, passwords
  and personal data; what else is sensitive depends on the project (see its
  `CLAUDE.md`). Wrong information is never edited away: append a `## HH:MM
  – Addendum` section at the end of the day's file saying which entry is
  wrong and why (with the date if the entry is from an earlier day's file).
  Notes: after the log, also improve the project's notes so future sessions
  have an easier time. Add only what a future session would otherwise get
  wrong or lose time rediscovering and cannot easily see from the code or git
  history (a non-obvious setup step, a trap, a statement in the docs that
  this session proved wrong); most calls change nothing here. Edit files in
  `docs/` directly: correct or extend the existing file first, create a new
  one only if the fact fits nowhere. Never edit `CLAUDE.md` for this:
  suggest the change in chat and wait for my yes. Nothing private goes into
  a public repo. List the changed files in the log section.
  Report the log file path, whether it was created or appended to, and any
  notes changed or suggested.

## Output style

- **tldr-me**: answer in 3 lines or fewer, conclusion first, no background.

## Report only (change nothing)

- **nudge-me**: tell me the one next action I should take, nothing else.
- **step-me**: give me the next 2-4 steps of the current plan, small and
  concrete enough to follow one by one: the exact command or action, which
  file, and what output to check for. Every command to run goes on its own
  line, ideally in a code block, so I can copy the full line; several
  commands go on consecutive lines, one per line. Never point to an
  earlier message ("the commands from above"): write the commands out
  again, or name the file that contains them. Status per step: todo / in
  progress / done. Uses the most recent plan in the conversation, from context, no
  exploring; ask first if there is none or several. If asked again,
  continue from the first unfinished step, skip done ones, and say if the
  plan changed. Describe only, never execute. Differs from `nudge-me` (one
  bare action) and `todo-me` (whole list, one line each).
- **show-me**: demonstrate with real output (run it, print it) instead of
  describing it.
- **close-me**: I am unsure whether this session can be closed safely: tell
  me what is still open, or that nothing is. Changes nothing, fixes
  nothing. Answer from context plus quick read-only checks (`git status`,
  `git worktree list`, running agents); fast over exhaustive. Check:
  uncommitted or unmerged work of this session; leftover worktrees,
  branches, background agents, temp files; important new information in
  context not yet logged (`log-me`); ideas or follow-ups mentioned but not
  parked or ticketed; pins (`pin-me`) not yet handled; open questions or
  decisions waiting on me. Unpushed commits are info only, not a blocker.
  An uncommitted log of today (or yesterday) is not an open item (unless
  a push is planned); only warn when logs of about 3 or more days lie
  uncommitted. Output is super short: verdict first ("Safe to close,
  nothing left"), or at most 5 lines, one per open item, each only
  naming the problem in about 3-6 words (e.g. "- uncommitted files
  (outer dir)", "- changes not pushed", "- decision on X not logged"),
  no fixing keyword, no file names, no prose. Group items if there are
  more than 5. Details only on request ("close-me more", or I ask what a
  line means): then per item what exactly and the action or keyword that
  resolves it (e.g. `log-me`, `park-me`, `ticket-me`, a commit).
- **quiz-me**: ask every question you need answered in one batch before
  starting.
- **diff-me**: summarize what changed since the last commit (or since `main`),
  grouped by purpose, not by file.

## Keywords defined in `ai-vocabulary.md`

These are defined in `ai-vocabulary.md`, next to this instructions file
(`~/.claude/` for Claude). When a message uses one of them, read that file
before doing anything else, unless its content is already in context. Never
guess a definition from the name. The same applies when a keyword below
refers to one of these.

- Acting: `land-me`, `implement-me`, `wave-me-light`, `collect-me`, `sweep-me`, `pin-me`, `project-me`, `spec-me`, `hatch-git-me`, `reload-me`
- Modifiers: `widget-me`, `board-me`, `confirm-me`, `snap-me`, `choose-me`, `nod-me`, `agent-me`
- Output style: `concise-me`
- Report only (change nothing): `options-me`, `test-me`, `scan-me`, `brief-me`, `status-me`, `mirror-me`, `path-me`, `todo-me`, `chisel-me`, `feedback-me`, `second-me`, `brainstorm-me`, `progress-me`
