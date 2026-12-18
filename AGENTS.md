# Working on Awesome Anything

## Catalog edits

- Read CONTRIBUTING.md before editing. Write README entries in English.
- Verify each candidate on GitHub. Include public, non-archived, non-fork repositories with at least 1,000 stars and a name ending in `-anything` (case-insensitive). Check for mirrors and duplicate URLs.
- Compare full owner/repository paths, not just names. Show the owner in the label when names collide.
- Keep one project per Markdown table row. Use a direct GitHub URL, stars rounded to one decimal in thousands, and one concrete description without marketing claims or embedded pipes.
- Sort each section by exact star count descending. Update the total and contents when adding entries or sections. Change the snapshot date only after refreshing all counts.

## Automation and review

- Keep the threshold consistent in README.md, CONTRIBUTING.md, AGENTS.md, the repository description and the search query in .github/weekly.sh. The 1,000-result search limit is independent of the admission threshold.
- Preserve the weekly job's manual review process for new entries. Never enable automatic approvals or merge candidate branches automatically.
- Run `bash -n .github/weekly.sh` and `git diff --check`. Check the row total and unique URLs against the header. Test workflow changes using the Weekly catalog preview on GitHub. The script restores README.md during previews, so only run it locally in a clean disposable checkout.
