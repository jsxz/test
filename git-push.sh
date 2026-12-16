#!/usr/bin/env bash
set -Eeuo pipefail

cd "$(dirname "$(realpath "$0")")"
ROOT=$(git rev-parse --show-toplevel 2>/dev/null) || {
    echo "错误：不是 Git 仓库"
    exit 1
}
cd "$ROOT"

BRANCH=$(git branch --show-current)
[[ -n "$BRANCH" ]] || { echo "detached HEAD"; exit 1; }

MESSAGE="${*:-}"
if [[ -z "$MESSAGE" ]]; then
    read -rp "提交说明: " MESSAGE
fi
[[ -n "$MESSAGE" ]] || { echo "提交说明不能为空"; exit 1; }

git add -A

if git diff --cached --quiet; then
    echo "没有变化，无需提交"
    exit 0
fi

git commit -m "$MESSAGE"

if git rev-parse --abbrev-ref --symbolic-full-name '@{upstream}' >/dev/null 2>&1; then
    git push
else
    REMOTE=$(git remote | head -n 1)
    [[ -n "$REMOTE" ]] || { echo "没有远程仓库"; exit 1; }
    git push -u "$REMOTE" "$BRANCH"
fi

echo "Push 成功"
