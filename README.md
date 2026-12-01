# Copilot CLI report kit

This kit sets up GitHub Copilot CLI to do two things:

- **Write long answers as HTML reports.** Copilot writes a plan or an analysis as a styled page in `~/reports`. It then replies with a short summary and a link. Nothing leaves the machine.
- **Write concisely.** Replies lead with the answer, in plain sentences, with no preamble. Docs pass `ste-lint`, a Simplified Technical English checker.

It is the companion to [copilot-orchestration-kit](https://github.com/lacrx/copilot-orchestration-kit).

## Install

You need Python 3, Node.js and Copilot CLI.

```bash
git clone https://github.com/lacrx/copilot-report-kit.git
cd copilot-report-kit
npm install -g agent-ste
./install.sh
```

Restart Copilot CLI. Then run `/skills` to see `html-report` and `concise-writing`.

The installer changes these paths:

| Path | Change |
|---|---|
| `~/.copilot/skills/html-report`, `concise-writing` | Symlinks into this checkout |
| `~/.copilot/copilot-instructions.md` | Adds one fenced block. Your own text stays |
| `~/.local/bin/report-publish`, `report-index`, `report-chrome` | Symlinks into this checkout |
| `~/reports/` | Created, with `report.css` and `index.html` |
| `~/.config/ste/config.json` | Copied only if absent |

Update with `git pull`. Run `./install.sh` again if `config/copilot-instructions.md` changed. Remove with `./install.sh --uninstall`. Your reports stay.

## Settings

| Variable | Default | Effect |
|---|---|---|
| `REPORTS_DIR` | `~/reports` | Where reports go |
| `REPORTS_MAX` | `1000` | Older reports move to the trash folder |
| `REPORTS_TRASH` | `~/.reports-trash` | Where retired reports go. Nothing is deleted |
| `COPILOT_HOME` | `~/.copilot` | Copilot CLI config folder |
| `BIN_DIR` | `~/.local/bin` | Where the scripts are linked |

## Use it

Ask Copilot for something page-shaped, such as "compare these three options" or "plan this migration". It writes the page and runs `report-publish`. Open the `file://` link it prints.

To publish by hand:

```bash
report-publish draft.html          # publish a page
report-publish --list              # list reports
open ~/reports/index.html          # macOS; use xdg-open on Linux
```

[`examples/sample-report.html`](examples/sample-report.html) uses every element the stylesheet covers.

## What is in it

| Path | Purpose |
|---|---|
| `config/copilot-instructions.md` | Always-on reply rules |
| `skills/html-report/` | When and how to write a report |
| `skills/concise-writing/` | Doc rules and the `ste-lint` check |
| `bin/report-publish` | Copies a report into the folder, then runs the other two scripts |
| `bin/report-chrome` | Adds a breadcrumb, a contents box and the stylesheet link |
| `bin/report-index` | Rebuilds `index.html` |
| `assets/report.css` | The one stylesheet, dark with a light variant |
| `config/ste.json` | `ste-lint` severities: only long sentences are errors |

## Test

```bash
python3 -m unittest discover -s tests
```

The tests run the scripts and the installer in a temporary home folder.

## Work machines

The kit writes only to your home folder and makes no network calls. Check your employer's policy on AI tools before you use Copilot CLI on a managed machine.

## License

MIT
