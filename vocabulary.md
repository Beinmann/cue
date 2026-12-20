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

- **land-me**: implement what I'm pointing at (ticket, file, selection, or
  the last discussed change) in the background, in a fresh git worktree on
  its own branch, so we can keep talking meanwhile. Run the tests, then merge
  into `main` (no force). Remove the worktree and branch afterwards. Do not
  push unless I say so. If the target is ambiguous, ask before starting (in
  the foreground, before launching). If tests fail or the merge conflicts,
  stop and report back to me.
- **implement-me**: implement what I'm pointing at (ticket, file,
  selection, or the last discussed change) right away, in the foreground,
  directly in the current git checkout, no worktree (the in-place variant of
  `land-me`). Usually just do it. If the request is unclear or confusing,
  refuse or ask your questions first. Run the tests for decently sized
  changes; skip them for trivial ones (a word, a typo). Then commit on the
  current branch (normally `main`; never force, never switch branches, do
  not push unless I say so). Commit only your own changes. If the working
  tree already has unrelated uncommitted changes, or tests fail, stop, tell
  me honestly and ask what to do instead of committing.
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
- **wave-me-light**: like `wave-me`, but wave 2 is deferred. Wave 1 is
  exactly as in `wave-me`, including the marking of merged items, and also
  takes answered entries from `questions.md` that are not yet merged. The
  unclear items are held back, not implemented, and I am not asked now.
  Instead write them to `questions.md` in the project's outer (notes)
  directory, the one holding the ideas or notes collection I pointed at
  (create it if missing): one section per held-back item with the source
  item, the question(s), and a proposed default for each; mark open entries
  with ❓. Also register the project once by appending its absolute path to
  `~/.claude/questions-index.md` (one path per line, no duplicates, create
  if missing), so a global controller (`collect-me`) never has to scan
  everything. Failures are reported, not forced. Differs from `wave-me`
  (asks right away).
- **collect-me**: controller for deferred questions, run from any
  directory. Read `~/.claude/questions-index.md`, then each listed
  project's `questions.md`. Ask me all open questions in one batch, grouped
  by project, each with its default so I can reply "yes" (❓ marks the
  questions). Write my answers back into that project's `questions.md`,
  marking each entry `answered YYYY-MM-DD` (and no longer ❓). Then
  implement what was answered in this run, and only that: entries answered
  earlier stay for the next `wave-me` or `wave-me-light`, and nothing else
  is touched. One Agent subagent per project with answers from this run, in
  the background (use `SendToProject` instead only if it is confirmed to
  exist). The Agent tool has no cwd, so tell each subagent to cd into the
  project, read its outer and inner `CLAUDE.md` and README first, and
  follow `wave-me` wave 1 rules: fresh worktree and branch, tests, merge
  into `main` (no force, no push), mark merged items done, no questions.
  Failures (tests, conflicts) are reported, not forced. If I answered
  nothing, nothing is implemented. Skip paths that no longer exist and say
  so. Differs from `ask-me` (one project, then works) and `wave-me-light`
  (which writes the questions).
- **sweep-me**: first half of a two-step round, the second half is
  `collect-me`. Run from the overview project; the project list is the
  `PROJECTS.md` in the current directory (if there is none, ask where it
  is). Take the projects that have an ideas or tickets collection; skip
  idle, deprecated and no-code (notes-only) projects and say which were
  skipped. Start one background Agent subagent per project, at most 4
  running at the same time. The Agent tool has no cwd, so tell each
  subagent to cd into the project, read its outer and inner `CLAUDE.md`
  and README first, then follow `wave-me-light` rules there: clear items
  are implemented in a fresh worktree and branch, tested and merged into
  `main` (no force, no push), merged items marked done; unclear items are
  held back and written to that project's `questions.md` with proposed
  defaults (marked with ❓); register the project in
  `~/.claude/questions-index.md`. No questions to me; failures (tests,
  conflicts) are reported, not forced. Report per project in a short list:
  merged, parked as questions, failed. Then name `collect-me` as the next
  step to answer the parked questions. Optional extra lines after the
  keyword, `<project>: <idea>` (one idea per line, a project may repeat,
  `<project>` is an ID or a name from `PROJECTS.md`): group them by project
  and hand them verbatim to that project's subagent as additional items
  for its `wave-me-light` run (clear ones implemented and merged, unclear
  ones held back in `questions.md`), and the subagent also records them in
  the project's ideas or notes collection if it has one, so nothing is
  lost. A project named this way is swept even if it would otherwise be
  skipped (no collection, idle); a deprecated one is not, say so; a name
  matching no project in `PROJECTS.md` is reported, not guessed. All other
  eligible projects are swept as before. The per-project report also says
  which handed-over ideas were merged, parked or failed. Without such
  lines it behaves as described above. Differs from `wave-me-light` (one
  project) and `collect-me` (asks and implements the answers, creates no
  questions).
- **park-me**: capture the idea as a ticket or note (not code) and return to
  what we were doing.
- **ticket-me**: create a ticket for this (what we're discussing or pointing
  at). Ticket only, no code.
- **pin-me**: bookmark this (what we're discussing or pointing at) to
  come back to later in this same session, then return to the current
  work. Writes nothing and changes nothing: no file, ticket or note. Keep
  a running numbered list of pins (P1, P2, ...) in the conversation, say
  in one line what you pinned, and suggest the next open pin at an
  opportune moment (the current task is finished, a natural pause). Restate
  the list when I ask, and again after compaction as far as you still know
  it. Differs from `park-me` and `ticket-me` (capture it permanently for
  outside this session) and `todo-me` (plan for the current goal).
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
- **project-me**: bring a directory into my project structure (outer repo
  for notes, ideas, logs, tickets; inner repo for the project): check,
  report blockers, ask, then migrate. Full definition in the sidecar file
  `keywords/project-me.md` next to this instructions file (`~/.claude/` for
  Claude). Read it first, then follow it.
- **spec-me**: specification by example, in two phases. Phase 1 (changes
  nothing): give me a numbered list of 3-10 cases (C1, C2, ...) for the
  current change (or what I'm pointing at): the situation or input, the
  outcome you expect, and a status of unconfirmed / agreed / corrected.
  Cover the normal path, edge cases and failures. Work from context, read
  code only where needed, run nothing; ask first if the target is unclear.
  I react by pointing at cases or asking questions. Update the list in
  place: keep numbers stable, answer my questions and keep that case open,
  for a case I call wrong take my correction or propose one (ask only if
  you cannot infer it), cases I don't point at count as agreed, new cases
  get the next number, say what changed in one line. Phase 2, only when I
  say the list is final ("done", "lock it"), as in `implement-me` (current
  checkout, commit only your own files, never push, stop and report on
  unrelated uncommitted changes or unexpected test failures): deliver
  something I can verify later. Always a short decisions record (final
  expectation per case, what was corrected or chosen, why if I said so),
  next to the tests or in the project's docs (in a notes-only directory,
  there). If the project has a test setup, also one test per testable case
  in its own framework, tagged with the case number; behavior that doesn't
  exist yet gets an expected-fail or skip mark with its case number, no
  production code. Without a test setup the record alone is the result, and
  say so. Report what was delivered, skipped (why) and the test results.
  Differs from `test-me` (I test) in that you state expectations and I
  check them. Works with `widget-me` and `board-me`.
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
  the log by default; only when I ask (e.g. `log-me commit`), commit just
  that day's log file in the repo that holds `logs/`, message "Add log
  YYYY-MM-DD" (new file) or "Update log YYYY-MM-DD" (appended), never
  push. File: `logs/log-YYYY-MM-DD.md` (create `logs/` if missing). The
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
  Report the file path and whether it was created or appended to.
- **hatch-git-me**: open git widgets in Hatch for what I'm pointing at
  (path, file or selection; else the current project). You decide which
  repos belong to it: the one containing the target, the outer repo if
  there is one, submodules and nested repos. Optionally use `hatch git
  --list-repos [DIR]` (prints the repos at or below DIR, opens nothing).
  Then run `hatch git <dir>` once per repo; it opens exactly that repo's
  git window (or fails) and reuses an existing open or minimized one
  itself. Report in one line which repos were opened. If there is no
  `hatch` command or `hatch git` is missing, say so in one line and list
  the repos found instead.

## Modifiers

- **widget-me**: combined with another keyword or request (`todo-me
  widget-me`, `brief-me widget-me`), do what that says but show the result
  as a widget in `hatch` instead of in chat; it changes only where the
  output is shown, nothing else. For items or states use `board-me`
  instead, otherwise a plain widget. Update an existing widget rather than
  adding a second one. Alone, show the last answer (or what I'm pointing
  at) as a widget. If no `hatch` command exists, fall back to a visually
  structured file or chat output and say so in one line.
- **board-me**: combined with another keyword or request (`todo-me
  board-me`, `brief-me board-me`), do what that says but show the result
  as a board (cards in columns) in `hatch`, one I can keep working on with
  you; it changes only where the output is shown, nothing else. Alone,
  board the last answer (or what I'm pointing at). Without a name there is
  one shared board, widget `board`; reuse and update it instead of adding
  a second. If I name one (`board-me releases`), use widget
  `board-<name>` the same way. How to build it:
  1. `hatch widget list`. If the widget exists, only edit its data (step
     3) and stop. Otherwise `hatch widget new board-<name>` (or `board`)
     and write `widget.json`: `{"title": "Board: <name>", "w": 760, "h":
     460, "placement": "float", "sources": []}`; fill `index.html` (step 2).
  2. `index.html`: one `<script type="application/json" id="data">` block
     holds all content: `{"title": "...", "columns": [{"name": "...",
     "cards": [{"title": "...", "detail": "...", "tag": "..."}]}]}`
     (`detail`, `tag` optional). A small script renders it: columns side
     by side (equal width, horizontal scroll if narrow), header = name +
     card count, cards as rounded boxes with bold title, dim one-line
     detail and a small tag pill; colours from `hatch.theme` (load
     `/sdk.js`), a distinct accent per column; no network, no libraries.
     Columns fit the content, 2-5 of them: next / in progress / done for
     work; decide / waiting / done for questions; or what the content
     calls for. Keep titles under ~60 characters.
  3. Updating = rewrite only the JSON in that block (keeps the layout,
     reloads the board). When I say "move X to done" or "add Y", edit the
     JSON, nothing else; never create a second board.
  4. `hatch widget open board[-<name>]`, then say in one line which board
     and what it shows. If no `hatch` command exists, fall back to a
     visually structured file or chat output and say so in one line.
- **confirm-me**: combined with another keyword or request (`land-me
  confirm-me`), do what that says, but ask me first instead of guessing
  when the answer would change what you build or the action is hard to
  reverse (delete, push, force, an unusual merge; routine merges in repos
  where they happen often need no asking). Ask in one batch, each question
  with a proposed default so I can reply "yes"; take the default for
  anything I leave unanswered. With background keywords (`land-me`,
  `wave-me`) ask in the foreground before launching; after launch no more
  questions, report failures instead. If there is nothing to ask, proceed
  silently. Differs from `ask-me` (always asks 2-5 questions): this asks
  zero or more, only if needed. It changes only whether you may stop and
  ask, nothing else. Alone, apply it to the current request.
- **snap-me**: combined with another keyword or request (`brief-me
  snap-me`, `snap-me` plus a question), answer fast: from context and
  what you already know, minimal or no exploring, no subagents, no
  questions unless truly blocked, take the obvious default and say which
  one. It changes only speed and effort, not the output format or what the
  other keyword does. Alone, apply it to the current request. If a fast
  answer would likely be wrong, say so in one line and give your best
  quick guess anyway.
- **choose-me**: combined with another keyword or request (`land-me
  choose-me`, `spec-me choose-me`), decide on your own wherever a choice
  comes up: pick the best option and say in one line which one, instead of
  asking. It changes only who decides, nothing else. Differs from `snap-me`
  (speed and effort) and `confirm-me` (the opposite: asks).
- **nod-me**: combined with another keyword or request (`land-me nod-me`,
  `implement-me nod-me`), a preliminary go: I only skimmed the plan and it
  looks sensible, so proceed without waiting for more approval, but this is
  not my full approval of everything you do. The go covers only that one
  plan and grants no permission beyond it. Small surprises that are easy
  to undo: carry on and flag them. Anything outside the plan, a plan that
  changed meanwhile, or anything hard to reverse (push, delete, force,
  publish): stop. Under background keywords (`land-me`, `wave-me`), which
  cannot ask, stop that item and report it. With `confirm-me`, that one
  wins: ask first. End the final report, also after an early stop, with a
  short list of what you assumed or decided on your own and what I should
  still review. Alone, apply it to the latest plan or proposal; if there
  is none or several, ask which. It changes only how much approval is
  implied, nothing else. Differs from `confirm-me` (asks first),
  `choose-me` (who decides) and `snap-me` (speed). For plans that matter,
  use `concise-me` first to get a short overview.
- **agent-me**: combined with another keyword or request (`todo-me
  agent-me`, `wave-me agent-me`), use subagents for this task where they
  fit: independent parts in parallel, in the background if useful. If
  subagents do not fit, say so in one line and do it normally. It changes
  only how the work is done, not the output format or what the other
  keyword does. Alone, apply it to the current request.

## Output style

- **tldr-me**: answer in 3 lines or fewer, conclusion first, no background.
- **concise-me**: answer concisely, roughly 20 lines at most; leaving out
  details is fine. Mostly a modifier (`brief-me concise-me`), in
  exceptions used alone. If an important question is open, pose it to me.
  If you want to say more, point out that you only show the most relevant
  information and can go into detail. It encourages a turn-based
  conversation: focus intentionally on the most relevant part right now
  and name problems. Alone, apply it to the current request or redo the
  last answer. Differs from `tldr-me` (3 lines, conclusion only) and
  `snap-me` (speed and effort, not length).

## Report only (change nothing)

- **nudge-me**: tell me the one next action I should take, nothing else.
- **options-me**: propose 2-4 distinct directions to go from here, from
  context, no exploring, nothing changed. One line each: the direction and
  its main upside or cost. Mark the one you recommend, with the reason in
  one line, and end by asking which to take. Differs from `path-me` (shows
  the path so far), `brainstorm-me` (discussion about one idea), `nudge-me`
  (one action) and `step-me` (steps of an already chosen plan).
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
- **test-me**: give me a numbered list of 3-10 things to test manually for
  the current change (or what I'm pointing at), from context, no exploring;
  ask first if the target is unclear. Entries are numbered T1, T2, ... so I
  can refer to them ("T3 failed: ..."). Each entry: the action to take and
  the expected result, plus a status of untested / pass / fail. Describe
  only, never run them. If a list already exists, update it in place: keep
  the numbers stable (never renumber, new entries get the next number),
  record the results I report, and say what changed in one line.
- **show-me**: demonstrate with real output (run it, print it) instead of
  describing it.
- **scan-me**: before answering, scan what I'm pointing at (normally the
  current directory and its subdirectories) for relevant material, and use
  the web if that is needed. Read-only: change nothing. Say briefly what you
  looked at and base the answer on it.
- **brief-me**: catch me up: what's done, what's pending, what needs my
  decision.
- **status-me**: extremely quick overview of the current situation: where
  we are, plus 1-2 next actions. Max 3 sentences or 4 short bullets, no
  background. Answer from context without exploring; fast over thorough.
- **mirror-me**: show me that you understood what I said, asked, or the
  plan as a whole, so I can see we are still aligned. Play it back in 1-2
  sentences, in your own words, carrying only the most important points
  (goal, key constraint, what happens next); optionally add a tiny visual
  (e.g. `A -> B -> C`) or, rarely, one emoji from the Visual alphabet. Change
  nothing and explore nothing: answer from context. If you are not sure
  what I mean, say so in one line and ask one question instead of faking
  understanding. Differs from `status-me` (where we are, next actions),
  `brief-me` (done / pending / decisions), `tldr-me` (shortens your last
  answer) and `chisel-me` (asks questions and writes an implementation
  summary): this only reflects my intent back.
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
- **path-me**: show me the path this session is on, visually in chat.
  Answer from context, normally in one turn after some thinking: no
  exploring and no changes. Rarely a tool call or a counter question is
  fine. Extremely condensed. Layout, in this order: (1) At most 6 items
  found or done in this session, a representative pick in the order they
  happened, related steps merged, not repeating the tree's tasks. One
  plain `- ` line each, no table, no emoji; an emoji only for an
  exceptional item (🎫 became a ticket, ⚠️ problem). Text is telegraphic,
  ~8 words max, no "I", shorter than seems necessary. (2) Last, `###
  Overall status` with a tree in a code block, zoomed out in levels: the
  overall goal as root, below it the phases (finished `├─ ✅ text`, the
  current one `├─ 📍 text` expanded, upcoming `└─ later: text`); inside
  the current phase its tasks the same way (finished ✅, current 📍
  last), with `└─ next: ...` nested under the current task (plain text,
  no emoji; if none is clear, `next: pick direction`). Max 4 levels and
  ~9 lines. Root and phases come from context only: if the overall goal
  is not discernible, leave the root out instead of inventing it (the
  topic is then the root). Several parallel topics: one tree each.
  Example:
      AI keyword vocabulary
      ├─ ✅ first keywords defined
      ├─ 📍 path-me
      │  ├─ ✅ defined, installed
      │  └─ 📍 layout polish
      │     └─ next: test in a longer session
      └─ later: more keywords
  Differs from `status-me` (quick situation plus next actions, no
  trajectory) and `brief-me` (done / pending / needs my decision). Stays
  in chat; with `widget-me` or `board-me` it goes to `hatch` instead.
- **todo-me**: make a todo list of 3-8 entries for the current goal (or what
  I'm pointing at), from context, no exploring; ask first if the target is
  unclear. One short line per entry, next action first, status todo /
  in progress / done. Sub-items count toward the limit, so entries stay
  roughly equal in length. If more doesn't fit, use judgment; by default add
  one sentence saying there is more. If a todo list already exists, update
  it in place instead: mark done, add new, drop obsolete (never silently
  drop something I wrote, flag it), collapse done items, say what changed
  in one line; with several lists take the most recent and name it. Stays in
  chat unless I name another format: `todo-me in hatch` = a Hatch widget
  with visuals (update the existing one rather than adding a second). No
  tickets, no parking ideas, no implementing.
- **quiz-me**: ask every question you need answered in one batch before
  starting.
- **chisel-me**: take the idea I'm describing from vague to
  implementation-ready within 1-2 turns, and stop there. Ask every question
  needed in one batch (as in `quiz-me`), each with a proposed default so I
  can answer "yes". Then restate the idea as a short ready-to-implement
  summary: scope, approach, done criteria. No code, no files changed, no
  ticket. Only getting to that state, nothing more.
- **feedback-me**: give me quick feedback on what I'm pointing at (an idea,
  a plan, a piece of wording; else the last thing discussed): improvements
  and problems. Answer from context, no exploring, no files changed; the
  only tool call allowed is reading the target itself if it is a file or
  selection not already in context. Ask only if the target is unclear. Short: a one-line verdict,
  then at most 3 numbered points (F1-F3), most important first, one line
  each, tagged problem or improvement. If more is worth saying, add one
  line that there is more (with a count) and stop; I'll ask for it. Keep
  the rough structure of the original: do not rewrite it or propose a new
  structure unless the structure is the main problem (then say so). Suggest
  concrete wording only when I'm unsure how to phrase something. Differs from
  `quiz-me` and `chisel-me` (they ask questions, this judges), and
  `spec-me` (cases to confirm). Works with `widget-me` and `board-me`.
- **second-me**: get an independent second opinion from a fresh subagent
  on the current plan or on something recently built (a change, a file,
  what I'm pointing at; else the most recent plan or build in the
  conversation, from context). Ask first only if there is nothing to review
  or several candidates. Start one Agent subagent in the foreground and
  give it the material to review (the plan text, or the change or files to
  read) but not my own conclusions or opinion, so it is not anchored. It is
  read-only: it changes nothing and runs nothing destructive. It writes its
  full raw report to a file (session scratchpad if known, else a temp file)
  and gives the absolute path. Its answer: a one-line verdict, then
  numbered points R1, R2, ... most important first, each tagged risk, gap
  or improvement with a one-line suggested fix; at most 10-15 points, and
  if it found more, one line saying so with the count. Then I relay the
  verdict and points, may add my own opinion briefly, and give you the
  absolute path of the raw report. Nothing is changed automatically; you
  decide. Differs from `feedback-me` (I judge from context myself, no
  subagent) and `agent-me` (modifier: use subagents to do work). Works with
  `widget-me` and `board-me`.
- **brainstorm-me**: think an idea through with me, as a discussion. The
  goal is to facilitate a conversation, not to deliver a verdict. Changes
  nothing: chat only, no files, no tickets, no code; read files only if the
  topic is about the current project. A vague idea is fine, start anyway;
  ask first only if you cannot tell what I'm pointing at. First reply,
  medium size: what is good about the idea and why, the tradeoffs, anything
  you would add or an alternative worth considering, and 2-4 questions that
  move the discussion (clarifying or important ones, each with a proposed
  default). If the idea has a serious flaw or must fight to survive, lead
  with that (plus the cost if it is large); otherwise leave flaws to the
  tradeoffs and do not play devil's advocate. Every later reply is short:
  react to my answer, at most one new point or idea, end with one or two
  questions or choices. Keep it moving: when it stalls, offer 2-3 directions
  to pick from; when we go in circles, say so. Do not repeat earlier points;
  I steer. If more thinking will not help and a prototype, test or
  implementation is needed to learn more, say so. When I say "done" or "enough", give a 2-3 line summary (decided,
  still open) and name the keyword that fits next (`chisel-me`, `park-me`,
  `ticket-me`, `spec-me`) without running it. Differs from `chisel-me`
  (goes to implementation-ready), `feedback-me` (one-shot judgment of a
  finished piece) and `quiz-me` (questions only). Works with `widget-me`
  and `board-me`.
- **diff-me**: summarize what changed since the last commit (or since `main`),
  grouped by purpose, not by file.
- **progress-me**: "where was I" view for coming back to a session: the
  goal, what we did this session (or a wider range if I specify one), next
  steps as a visual todo list (done / in progress / next), last commands,
  running and blocked agents, files changed, and what is waiting for me
  (merging progress window, run history, session report). Show it in
  `hatch` if a `hatch` command exists; otherwise report it in a visually nice
  form (file or chat) that is easy to parse at a glance. Idea only, no
  ticket: a dedicated window or always-visible status line is not designed
  yet.
