#!/bin/sh
# Push this folder to GitHub as a new repository.
#
#   GITHUB_TOKEN=ghp_xxx GITHUB_USER=yourname sh push-to-github.sh [repo-name]
#
# The token needs the "repo" scope (classic) or Contents+Administration
# read/write (fine-grained). The repo is created private by default; set
# GITHUB_VISIBILITY=public to make it public.
set -eu

: "${GITHUB_TOKEN:?Set GITHUB_TOKEN}"
: "${GITHUB_USER:?Set GITHUB_USER}"
REPO="${1:-cmc-miner}"
VISIBILITY="${GITHUB_VISIBILITY:-private}"

api="https://api.github.com"

echo "Creating $GITHUB_USER/$REPO ($VISIBILITY) ..."
code="$(curl -sS -o /tmp/gh-create.json -w '%{http_code}' \
  -X POST "$api/user/repos" \
  -H "Authorization: Bearer $GITHUB_TOKEN" \
  -H "Accept: application/vnd.github+json" \
  -d "{\"name\":\"$REPO\",\"private\":$([ "$VISIBILITY" = public ] && echo false || echo true),\"description\":\"CMC ARM miner installer and prebuilt binaries (VerusHash 2.2)\"}")"
case "$code" in
  201) echo "Repository created." ;;
  422) echo "Repository already exists; pushing to it." ;;
  *) echo "GitHub API returned $code:"; cat /tmp/gh-create.json; exit 1 ;;
esac

git remote remove origin 2>/dev/null || true
git remote add origin "https://$GITHUB_USER:$GITHUB_TOKEN@github.com/$GITHUB_USER/$REPO.git"
git branch -M main
git push -u origin main
git remote set-url origin "https://github.com/$GITHUB_USER/$REPO.git"

echo
echo "Done: https://github.com/$GITHUB_USER/$REPO"
echo "Website download base:"
echo "  CMC_MINER_BASE_URL=https://raw.githubusercontent.com/$GITHUB_USER/$REPO/main/bin sh install.sh"
