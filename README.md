# AI vocabulary

Short keywords I teach an AI agent once, instead of retyping instructions.
`vocabulary.md` and `ai-vocabulary.md` are the source; `install.sh` installs
them for whichever agent you use. `vocabulary.md` goes into the instructions
file and is loaded every session, so it holds only the often used and very
short keywords plus a list of all other names. Their definitions are in
`ai-vocabulary.md`, copied next to the instructions file and read only when
one of them is used.

```
./install.sh claude            # ~/.claude/CLAUDE.md (global, all projects)
./install.sh codex             # ~/.codex/AGENTS.md
./install.sh gemini            # ~/.gemini/GEMINI.md
./install.sh project [dir]     # <dir>/AGENTS.md
./install.sh file <path>       # anywhere else
```

The three global targets also get a `cue-source` file next to them, holding
the path of this clone, so the `reload-me` keyword can update and reload from
any project.

Re-running replaces only the managed block between the markers, so the rest
of the target file is left alone. Start a new agent session afterwards;
instruction files are read at session start.

To change a keyword: edit the file that defines it, commit, then re-run `install.sh`
on each machine after `git pull`. `./update.sh` does both: it pulls
(fast-forward only) and runs `install.sh claude`.

Long keywords can live in a sidecar file in `keywords/` instead of in
`vocabulary.md`, which then holds only a one-line reference. `install.sh`
copies `keywords/*.md` into a `keywords/` dir next to the target file
(e.g. `~/.claude/keywords/`).
