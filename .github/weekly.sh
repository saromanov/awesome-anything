#!/usr/bin/env bash
set -euo pipefail
tmp=$(mktemp -d)
base=$(git rev-parse HEAD)
git config --local user.name 'github-actions[bot]'
git config --local user.email '41898282+github-actions[bot]@users.noreply.github.com'

grep '^| \[' README.md | cut -d"(" -f2 | cut -d/ -f4-5 | cut -d')' -f1 > "$tmp/list"
while read -r repo; do
  gh api "repos/$repo" --jq '[.full_name,.stargazers_count] | @tsv'
done < "$tmp/list" > "$tmp/counts"

publish() {
  local branch=$1 title=$2 state
  git diff --quiet -- README.md && return 0
  if [[ ${PREVIEW:-true} == true ]]; then
    echo "$title"
    git diff -- README.md
    git restore README.md
    return 0
  fi
  state=$(gh pr list --head "$branch" --base main --state all --limit 1 --json state --jq '.[0].state // ""')
  if [[ -n $state ]]; then
    echo "Skipping $branch ($state)"
    git restore README.md
    return 0
  fi
  git switch --detach "$base"
  git add README.md
  git commit -m "$title"
  if ! git ls-remote --exit-code origin "refs/heads/$branch" >/dev/null; then
    git push origin "HEAD:refs/heads/$branch"
  fi
  echo "- [$title](https://github.com/$GITHUB_REPOSITORY/compare/main...$branch?expand=1)" >> "$GITHUB_STEP_SUMMARY"
  git switch --detach "$base"
}

awk -F '\t' -v today="$(LC_ALL=C date -u '+%B %-d, %Y')" '
NR==FNR {stars[tolower($1)]=$2; next}
function flush( i,j,t) {
  for(i=2;i<=n;i++) for(j=i;j>1 && score[j]>score[j-1];j--){
    t=row[j];row[j]=row[j-1];row[j-1]=t
    t=score[j];score[j]=score[j-1];score[j-1]=t
  }
  for(i=1;i<=n;i++) print row[i]
  n=0
}
/^\| \[/ {
  split($0,a,"github.com/"); split(a[2],b,")"); key=tolower(b[1])
  if(!(key in stars)) exit 1
  score[++n]=stars[key]
  sub(/\| [0-9.,]+k? \|/,sprintf("| %.1fk |",score[n]/1000))
  row[n]=$0;next
}
{flush()}
/^\*\*[0-9]+ projects/ {sub(/stars to qualify · .*/, "stars to qualify · " today "**")}
{print}
END {flush()}' "$tmp/counts" README.md > "$tmp/readme"
cp "$tmp/readme" README.md
cp .github/stars.json "$tmp/stars.json"
bash .github/trending.sh "$(date -u +%F)" "$tmp/counts" "$tmp/stars.json" README.md
if [[ ${PREVIEW:-true} == true ]]; then
  git diff -- README.md
  git restore README.md
else
  cp "$tmp/stars.json" .github/stars.json
  if ! git diff --quiet -- README.md .github/stars.json; then
    git add README.md .github/stars.json
    git commit -m "Refresh weekly star rankings"
    git push origin HEAD:main
    base=$(git rev-parse HEAD)
  fi
fi

if [[ ${SNAPSHOT_ONLY:-false} == true ]]; then exit 0; fi
# Search only discovers candidates. Existing projects can fall below the cutoff.
gh api --paginate -X GET search/repositories \
  -f q='anything in:name stars:>=1000 archived:false fork:false is:public' \
  -f sort=stars -F per_page=100 > "$tmp/pages"
jq -es 'if any(.[]; .incomplete_results or .total_count > 1000)
  then error("Incomplete GitHub search, split query by star range")
  else [.[].items[] | select(.name | test("-anything$";"i"))]
  | unique_by(.id) end' "$tmp/pages" > "$tmp/new"

jq -r '.[] | [.id,.full_name,.stargazers_count,
  ((.description // .name) | gsub("[^a-zA-Z0-9 .,()+:/-]";" ") | gsub(" +";" ") | .[0:150])] | @tsv' "$tmp/new" > "$tmp/candidates"
while IFS=$'\t' read -r id repo stars description; do
  grep -Fxiq "$repo" "$tmp/list" && continue
  export LINE="| [${repo#*/}](https://github.com/$repo) | $(awk -v s="$stars" 'BEGIN{printf "%.1fk",s/1000}') | $description |"
  awk '/^\*\*[0-9]+ projects/ {sub(/[0-9]+/,substr($1,3)+1)}
    /^## Contributing/ && !added {
      print "## New discoveries\n\n| Project | Stars | What it does |\n| --- | ---: | --- |"
      print ENVIRON["LINE"] "\n"
    }
    /^## New discoveries/ {seen=1}
    {print}
    seen && /^\| ---/ {print ENVIRON["LINE"];seen=0;added=1}
  ' README.md > "$tmp/readme"
  cp "$tmp/readme" README.md
  publish "bot/project-$id" "Add $repo ($stars stars)"
done < "$tmp/candidates"
