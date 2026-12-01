---
name: concise-writing
description: Write and check docs in plain, concise English. Use when writing or editing a README, a spec, a guide, a commit message body or any other doc, and before handing a doc over. Runs ste-lint, a Simplified Technical English checker.
---

# Concise writing for docs

The reply rules in `copilot-instructions.md` apply to every answer. This skill adds the
rules for docs and the check that enforces them.

## Rules

- Lead with what the reader needs: the outcome, the command or the decision.
- One idea per sentence. Keep sentences under 20 words, and never over 25.
- Keep instructions under 20 words. Start each one with a verb.
- Use active voice. Name who does what.
- Use short, common words. Write "use", not "utilize". Write "start", not "initiate".
- Cut filler, hedges and marketing words: "simply", "just", "seamless", "robust".
- Never use an em dash. Use a period, a semicolon, a colon, a comma or parentheses.
- Use a list only for three or more parallel items. Use a table only for a real
  comparison.
- Keep exact things exact: commands, paths, numbers with units, error text and dates.
- Stop when the reader has what they need. No closing summary or offer of more help.

## Check

Run `ste-lint <file>` on every doc you write or substantially edit. Fix every `error`.
Fix a `warning` when the fix makes the sentence clearer.

```bash
ste-lint README.md docs/guide.md
```

Exit code 1 means at least one error. Exit code 2 means the linter or its config did not
load. Report exit code 2, and do not count it as a pass.

`ste-lint` comes from the `agent-ste` npm package. The kit's installer puts its config in
`~/.config/ste/config.json`. A `.ste.json` in a repo overrides it for that repo.

## Before and after

Before: "In order to get started, you will need to make sure that the dependencies
have been installed first."

After: "Install the dependencies:" followed by the command.
