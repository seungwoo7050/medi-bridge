#!/usr/bin/env bash
set -euo pipefail

# 작업 폴더의 파일을 전혀 건드리지 않고(checkout 없이) Git 저수준(plumbing) 명령어로
# 하네스 파일들만 'harness' 독립 브랜치에 안전하게 백업 커밋합니다.

cd "$(dirname "$0")/.."

COMMIT_MSG="${1:-chore(harness): Antigravity 하네스 규칙 및 스킬 업데이트}"

if [ ! -d ".git" ]; then
  echo "❌ .git 저장소가 없습니다. 먼저 bash scripts/init-git-harness.sh 를 실행하세요."
  exit 1
fi

TMP_INDEX="$(mktemp)"
rm -f "$TMP_INDEX"
trap 'rm -f "$TMP_INDEX"' EXIT

HARNESS_TARGETS=(
  "AGENTS.md"
  ".agents"
  "HARNESS_GUIDE.md"
  "scripts/init-git-harness.sh"
  "scripts/sync-harness-branch.sh"
)

EXISTING_TARGETS=()
for target in "${HARNESS_TARGETS[@]}"; do
  if [ -e "$target" ]; then
    EXISTING_TARGETS+=("$target")
  fi
done

if [ "${#EXISTING_TARGETS[@]}" -eq 0 ]; then
  echo "⚠️ 백업할 하네스 파일이 없습니다."
  exit 0
fi

# 임시 인덱스에 하네스 파일들만 강제 스테이징 (-f로 exclude 우회, 실제 워킹트리 영향 0)
GIT_INDEX_FILE="$TMP_INDEX" git add -f "${EXISTING_TARGETS[@]}"
TREE_HASH="$(GIT_INDEX_FILE="$TMP_INDEX" git write-tree)"

if git rev-parse --verify harness >/dev/null 2>&1; then
  PARENT_HASH="$(git rev-parse harness)"
  PARENT_TREE="$(git rev-parse harness^{tree})"
  if [ "$TREE_HASH" = "$PARENT_TREE" ]; then
    echo "ℹ️  harness 브랜치에 변경 사항이 없습니다."
    exit 0
  fi
  COMMIT_HASH="$(git commit-tree "$TREE_HASH" -p "$PARENT_HASH" -m "$COMMIT_MSG")"
else
  COMMIT_HASH="$(git commit-tree "$TREE_HASH" -m "$COMMIT_MSG")"
fi

git update-ref refs/heads/harness "$COMMIT_HASH"
echo "✅ 'harness' 브랜치 백업 완료! (commit: ${COMMIT_HASH:0:7})"
