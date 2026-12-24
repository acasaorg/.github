#!/usr/bin/env bash
# Labels, checks, reviews and merges pull requests from this computer, without
# GitHub Actions. Explained in docs/pull-request-automation.md.
set -euo pipefail

usage() {
  cat << 'TEXT'
tools/pull-request.sh check  <repository> <number>
tools/pull-request.sh review <repository> <number> <commit> approved|changes <file with the review>
tools/pull-request.sh merge  <repository> <number>
TEXT
  exit 2
}
stop() { echo "✗ $1"; exit 1; }

[ $# -ge 3 ] || usage
tools=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
action=$1 repo=acasaorg/$2 number=$3
[[ $2 =~ ^[a-z.-]+$ && $number =~ ^[0-9]+$ ]] || usage

# The rules come from main, so that a pull request can't change its own.
git -C "$tools" fetch --quiet origin main
if git -C "$tools" cat-file -e origin/main:tools/pull-request.sh 2> /dev/null; then
  git -C "$tools" diff --quiet origin/main -- . || stop 'This script is not the one on main. Switch the .github repository to its newest main.'
fi

# One check or merge of a repository at a time, also between several AI tools.
copy=${XDG_CACHE_HOME:-$HOME/.cache}/acasa-checks/$2
mkdir -p "$(dirname "$copy")"
if [ "$action" != review ]; then
  exec 9> "$copy.lock"
  flock -n 9 || stop "Another check or merge of $2 is running. Try again when it is done."
fi

pr=$(gh api "repos/$repo/pulls/$number")
field() { jq -r "$1" <<< "$pr"; }
head=$(field .head.sha)
[ "$(field .state)" = open ] || stop 'It is not open.'
[ "$(field .base.ref)" = main ] || stop 'It is not for main.'
# Its code would run here with the rights of the user.
[ "$(field .head.repo.full_name)" = "$repo" ] || stop 'It comes from a fork. The owner reads it first and decides.'
main=$(gh api "repos/$repo/commits/main" --jq .sha)

status() { # name, state, description
  gh api "repos/$repo/statuses/$head" --silent -f context="$1" -f state="$2" -f description="$3"
}

# Matched without regard to case. Data and root programs, everything whose name
# starts with a dot, and what decides how a change is checked or reviewed.
RED='^internal/(storage|backup|accounts|updates|release|installer|hostd|filed|updater|platform)/|^cmd/acasa-(hostd|filed|updater)/|(^|/)migrations/|^install(er)?/|(^|/)signing|(^|/)\.|(^|/)mise/|^tools/|(^|/)(gnu)?makefile$|\.mk$|(^|/)(agents|claude)[^/]*\.md$|(^|/)(mise|bunfig|lychee|osv-scanner)[^/]*\.toml$|(^|/)(tsconfig|renovate)[^/]*\.json$|\.config\.[a-z]+$|(^|/)go\.work|^docs/architecture/'
# Tools look for their settings in the top folder, so a file there is red unless it is one of these.
TOP='^README\.md$|^LICENSE$|^go\.(mod|sum)$|^package\.json$|^bun\.lock$|^glossary\.csv$|/'
# Only these are green. Every other file is yellow, also one that nobody thought of.
GREEN='\.md$|^web/src/|^catalog/|^glossary\.csv$|^style/|_test\.go$|\.test\.tsx?$|^LICENSE$'

label() {
  local lines size color range files top risk riskcolor old
  lines=$(field '.additions + .deletions')
  if   ((lines < 50));   then size=S    color=3cbf65 range='0–49'
  elif ((lines < 200));  then size=M    color=8acb50 range='50–199'
  elif ((lines < 500));  then size=L    color=d4c64a range='200–499'
  elif ((lines < 1000)); then size=XL   color=e99b40 range='500–999'
  elif ((lines < 3000)); then size=XXL  color=e36b35 range='1000–2999'
  else                        size=XXXL color=c93c37 range='3000+'
  fi
  # A renamed file counts under its old name too.
  files=$(gh api --paginate "repos/$repo/pulls/$number/files" --jq '.[] | .filename, .previous_filename // empty')
  top=$(grep -viE "$TOP" <<< "$files" || true)
  # GitHub lists at most 3000 files, so more than that can't be judged.
  if [ -n "$top" ] || grep -qiE "$RED" <<< "$files" || (($(field .changed_files) >= 3000)); then
    risk=red riskcolor=b60205
  elif grep -qvE "$GREEN" <<< "$files"; then risk=yellow riskcolor=fbca04
  else                                       risk=green  riskcolor=0e8a16
  fi
  gh label create "size/$size" -R "$repo" --force --color "$color" --description "$range added + deleted lines (all files); change volume, not priority." > /dev/null
  gh label create "risk/$risk" -R "$repo" --force --color "$riskcolor" --description 'Set from the changed files. The highest level wins.' > /dev/null
  for old in $(field '.labels[].name | select(test("^(size|risk)/"))'); do
    [ "$old" = "size/$size" ] || [ "$old" = "risk/$risk" ] \
      || gh api -X DELETE "repos/$repo/issues/$number/labels/$old" --silent
  done
  gh api "repos/$repo/issues/$number/labels" --silent -f "labels[]=size/$size" -f "labels[]=risk/$risk"
  echo "size/$size, risk/$risk"
}

case $action in
check)
  label
  # A copy of its own, so that nobody's unfinished work is touched or tested.
  [ -d "$copy" ] || git clone --quiet "https://github.com/$repo.git" "$copy"
  cd "$copy"
  git fetch --quiet --prune origin '+refs/heads/*:refs/remotes/origin/*'
  # Tests what main will be after the merge.
  git cat-file -e "$head" 2> /dev/null || stop 'A newer commit was just pushed. Start again.'
  git checkout --quiet --force --detach "$main"
  # Nothing from an earlier check may help this one, except large downloads with their own checksums.
  git clean -qffdx -e /.dev/vm
  if ! git -c user.name=acasa -c user.email=checks@acasa.invalid merge --quiet --no-edit "$head"; then
    git merge --abort || true
    status Checks failure 'Does not fit together with main'
    stop 'It does not fit together with main. Rebase it.'
  fi
  mise trust --quiet mise.toml
  status Checks pending "Running with main at ${main:0:12}"
  log=$copy.log
  if "$tools/checks.sh" > "$log" 2>&1 9>&-; then
    status Checks success "Passed with main at ${main:0:12}"
    grep '^! ' "$log" || true
    echo "✓ All checks passed at $head. The log is in $log"
  else
    status Checks failure "Failed with main at ${main:0:12}"
    tail -40 "$log"
    stop "Some checks failed. The whole log is in $log"
  fi
  ;;
review)
  [ $# = 6 ] && [ -s "$6" ] || usage
  [ "$4" = "$head" ] || stop "The review is about another commit. The newest one is $head."
  case $5 in
  approved) title='**AI review: approved**' state=success ;;
  changes)  title='**AI review: changes needed**' state=failure ;;
  *) usage ;;
  esac
  { printf '%s\n\n' "$title"; cat "$6"; } \
    | gh api "repos/$repo/pulls/$number/reviews" --silent -f event=COMMENT -f commit_id="$head" -F body=@-
  status 'AI review' "$state" "$5"
  ;;
merge)
  statuses=$(gh api --paginate "repos/$repo/commits/$head/statuses" --jq '.[] | "\(.context)|\(.state)|\(.description)"')
  # GitHub lists the newest first.
  [ "$(grep -m1 '^Checks|' <<< "$statuses" || true)" = "Checks|success|Passed with main at ${main:0:12}" ] \
    || stop "The checks have not passed together with the newest main. Run: tools/pull-request.sh check $2 $number"
  grep -q '^AI review|success|' <<< "$statuses" || stop 'No review approved this commit.'
  # A second try on the same commit must not outvote the first.
  ! grep -q '^AI review|failure|' <<< "$statuses" || stop 'A review of this commit asks for changes.'
  [ "$(field .draft)" = false ] || stop 'It is a draft.'
  [ "$(field 'any(.labels[]; .name == "hold")')" = false ] || stop 'The label "hold" is set.'
  # GitHub would copy the whole description, with its links to chats, into the commit.
  # Only the problem, the approach and who helped belong there.
  if [ "$(field .user.login)" = 'renovate[bot]' ]; then
    message='Update of a dependency by Renovate.'
  else
    message=$(field '.body // ""' | tr -d '\r' | perl -0pe 's/<!--.*?-->//gs' \
      | awk '/^```/{code = !code} !code && /^## /{keep = /^## +(Problem|Approach):? *$/} keep')
    grep -qv '^## \|^ *$' <<< "$message" || stop 'The description has no text under "## Problem" and "## Approach".'
  fi
  helpers=$(gh api --paginate "repos/$repo/pulls/$number/commits" --jq '.[].commit.message' \
    | grep -iE '^Co-authored-by: ' | sort -fu || true)
  message=$(printf '%s\n\n%s' "$message" "$helpers")
  ! grep -qiE 'claude\.ai|claude-session|claude\.com/share|chatgpt\.com|gemini\.google|aistudio\.google' <<< "$(field .title) $message" \
    || stop 'The title, problem or approach has a link to a chat. It would end up in the commit.'
  gh pr merge "$number" -R "$repo" --squash --match-head-commit "$head" \
    --subject "$(field .title) (#$number)" --body "$message"
  ;;
*) usage ;;
esac
