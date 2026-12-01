---
name: html-report
description: Write an answer as a styled HTML report in the local reports folder instead of terminal text. Use when the answer is page-shaped, such as an analysis, a comparison, a multi-step plan, a table, a chart or a diagram. Also use for anything hard to read in a terminal or that the user will come back to.
---

# Local HTML reports

Reports live in one local folder, `~/reports` by default. Set `REPORTS_DIR` to move it.
Nothing is uploaded and no server runs. The user opens the file in a browser.

## When to write a report

Write a report when the answer would be hard to read in the terminal:

- a multi-step plan, a comparison table or a survey of files;
- more than about 2,000 characters of prose;
- a chart, a diagram or anything with a wide layout;
- a result the user will come back to.

Keep short answers in the terminal: one command, a yes or no with its reason, or a
status line.

## Publish

1. Write a complete standalone `.html` file in a scratch location.
2. Run `report-publish <file.html>`.
3. Reply with a two or three line summary and the `file://` link it prints. Do not paste
   the report body into the chat.

```bash
report-publish draft.html                  # publish
report-publish - --slug water-usage        # read the report from stdin
report-publish draft.html --asset fig.png  # copy a referenced file beside it
report-publish draft.html --replace        # overwrite today's report of that name
report-publish --list                      # list what is published
```

The file name is `YYYY-MM-DD-<slug>.html`, with the slug from `<title>`. A second report
with the same name on the same day gets `-2`. The folder keeps the newest 1,000 reports.
Older ones move to `~/.reports-trash`, and nothing is deleted.

## Write the page

- Give it a real `<title>`. The index lists reports by title.
- Add `<meta name="description" content="...">` with one sentence. The index shows it.
- Add `<meta name="viewport" content="width=device-width, initial-scale=1">`.
- Wrap the content in `<main>`.
- Put a one-sentence summary in a `<p>` directly after the `<h1>`.
- Use `<h2>` for sections and `<h3>` for subsections.
- **Write no CSS.** `report.css` in the folder styles every report. The publish step strips
  a page's own `<style>`. Pass `--keep-css` only when the page's own rules are the point.
- Inline any script. A page that needs a CDN fails offline.
- Show a colour you name: `<span class="swatch" style="--c:#efac32">#efac32</span>`.
- For a chart, inline an SVG inside `<figure class="report-chart">`, with a `<figcaption>`.

The publish step adds these. Do not write them by hand:

- a breadcrumb back to the index;
- a contents box, when the page has two or more `<h2>` or `<h3>` headings;
- an `id` on each heading;
- `target="_blank"` on outbound links;
- the link to `report.css`.

## Check it before you hand it over

Open the published file and look at it. If a headless browser is available, take a
screenshot at 390px and at 1280px wide, then read the image. Check that tables and code
blocks scroll inside their box and do not widen the page. Mention the check in the reply
only if it failed or could not run.

## Template

See `examples/sample-report.html` in the kit for a page that uses every element.
