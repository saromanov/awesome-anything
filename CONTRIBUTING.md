# Contributing to Awesome Anything

[Search GitHub](https://github.com/search?q=anything+in%3Aname+stars%3A%3E%3D1000+archived%3Afalse+fork%3Afalse&type=repositories&s=stars&o=desc) for public, non-archived projects with at least 1,000 stars. Names must end in `-anything`, ignoring case. Skip forks, mirrors and duplicates.

Open one pull request per project. Place the row in its category by descending star count, describe one concrete use in English and update the project total. Keep the table format so the weekly job can read the link.

## Weekly maintenance

Every day at 04:17 UTC, [Weekly catalog](https://github.com/saromanov/awesome-anything/actions/workflows/weekly.yml) updates counts and rankings directly on main. Discovery runs on Mondays. The threshold applies at admission. Review existing projects manually if they drop below it.

For each candidate, open the comparison link in the run summary and choose **Create pull request**. Verify the description and move the row from New discoveries into the appropriate category before merging. Close a PR to decline the project. Its repository ID prevents repeat proposals.

Manual runs default to preview mode, which prints diffs without writing to GitHub.

## Trending

The daily run compares exact GitHub star totals with the snapshot from seven UTC calendar days earlier. The top ten positive changes include the effect of unstars. Ties favor higher current totals, then repository path. Projects need both snapshots to qualify.

The workflow keeps eight days in `.github/stars.json`. If a baseline is missing, the README shows a collection notice instead of a partial-week ranking.
