#!/bin/bash
# Renews the mutation branch of 1.9 on a new base, in one command from any clean worktree that stands on it:
#   bash tools/mutations/renew.sh <base> [--name r19-q-m1-<letter>] [--without P3,F2] [--check]
# <base>: for the branch that goes to GitHub, origin/r19 after a `git fetch origin` (there is no local r19; the new branch then has the public
# history and nothing of the private one). r19-v is for a look on the Mac: such a branch is never pushed. --check makes nothing: it only says
# whether every mutation still has its place on <base>, and goes back.
# One commit on <base>, on a new branch (the next free letter without --name): this folder as it is here, and all that apply.py makes of the
# base's own files. The old branch stays where it is; no merge, no conflict, no force. When the place of a mutation has gone, apply.py names it, nothing
# is made and the worktree goes back: mend its text in apply.py (commit), or leave it out with --without.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
BASE="${1:?the base: origin/r19 (after git fetch origin), or r19-v}"
shift
NAME=""
WITHOUT=""
CHECK=""
while [ $# -gt 0 ]; do
  case "$1" in
    --name) NAME="$2"; shift 2 ;;
    --without) WITHOUT="$2"; shift 2 ;;
    --check) CHECK=1; shift ;;
    *) echo "renew.sh: what is $1?"; exit 1 ;;
  esac
done
if [ -n "$(git status --porcelain)" ]; then echo "renew.sh: the worktree is not clean."; exit 1; fi
OLD="$(git symbolic-ref --short HEAD)"
FROM="$(git rev-parse HEAD)"
TO="$(git rev-parse -q --verify "$BASE^{commit}")" || { echo "renew.sh: there is no $BASE here (the public branch is origin/r19, after git fetch origin)."; exit 1; }
if [ -z "$NAME" ]; then
  for L in a b c d e f g h i j k l m n o p q r s t u v w x y z; do
    if ! git show-ref -q --verify "refs/heads/r19-q-m1-$L" && ! git show-ref -q --verify "refs/remotes/origin/r19-q-m1-$L"; then NAME="r19-q-m1-$L"; break; fi
  done
fi
case "$NAME" in r19-q-m1|r19-q-m1-*) ;; *) echo "renew.sh: a mutation branch is called r19-q-m1-<letter>: only those start mutants.yml, and none of them the full run."; exit 1 ;; esac
if git show-ref -q --verify "refs/heads/$NAME"; then echo "renew.sh: $NAME is there already."; exit 1; fi
back() { git reset -q --hard; git clean -fdq -- tools/mutations Sources .github; git switch -q "$OLD"; echo "renew.sh: nothing made, back on $OLD."; }
trap back EXIT
git switch -q --detach "$TO"
git checkout -q "$FROM" -- tools/mutations
python3 -I -B tools/mutations/apply.py ${WITHOUT:+--without "$WITHOUT"}
if [ -n "$CHECK" ]; then echo "renew.sh: every mutation has its place on $(git log --oneline -1 "$TO")"; exit 0; fi    # the trap puts all back
git add -A tools/mutations Sources/TegakiCalendar .github/workflows
git commit -q -F - <<EOF
1.9: the mutants only a screen can judge, behind switches, on $(git rev-parse --short "$TO") (never merged)

tools/mutations/expected.tsv, written before the run, says what each must turn red.
Any build but mutants.yml's stops at an #error in Support/ZZMut.swift.

Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
EOF
git switch -q -c "$NAME"
trap - EXIT
echo "$NAME: $(git log --oneline -1)"
echo "its base: $(git log --oneline -1 "$TO")"
