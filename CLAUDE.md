# ai-vocabulary

This directory is where my personal keywords (all ending in `-me`, e.g.
`land-me`, `todo-me`, `widget-me`, `snap-me`) are defined.

## Workflow for any keyword change (add, edit, remove)

1. Make the change here first, in the file that defines the keyword:
   `vocabulary.md` (loaded every session: often used and very short ones)
   or `ai-vocabulary.md` (read on demand: all others, the default for a
   new keyword). Adding, renaming or removing one in `ai-vocabulary.md`
   also updates the name list at the end of `vocabulary.md`. Never edit the keywords in the user-wide `~/.claude/CLAUDE.md`
   directly: its managed block (between the `vocabulary:begin` and
   `vocabulary:end` markers) is overwritten by the install step, so a direct
   edit is lost.
2. Run `./install.sh claude`. This copies `vocabulary.md` into the managed
   block of `~/.claude/CLAUDE.md` and `ai-vocabulary.md` next to it, which
   is how the keywords reach the user-wide instructions. See `README.md` for other agents (codex, gemini).
   New agent sessions pick up the change.
3. Verify both are in sync (e.g. `grep <keyword> vocabulary.md
   ~/.claude/CLAUDE.md ~/.claude/ai-vocabulary.md`).
4. Commit here. Do not push unless I say so.

A keyword with a long definition may live in `keywords/<name>.md`
(sidecar); its entry then keeps only a short reference. Currently:
`project-me`. Edit the sidecar here, never the installed copy.

## Style

- Keep the definition style: `- **name-me**: ...`, wrapped at ~78 columns,
  filed under the section that fits (Acting, Modifiers, Output style,
  Report only).
- The repo is public, so keep no private details in it.
