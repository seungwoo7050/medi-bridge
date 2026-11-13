#!/usr/bin/env bash
set -euo pipefail

# 프로젝트 루트로 이동
cd "$(dirname "$0")/.."

echo "🚀 [1/4] Git 저장소 초기화 확인 (기본 브랜치: main)..."
if [ ! -d ".git" ]; then
  git init -b main
else
  echo "   이미 .git 폴더가 존재합니다."
fi

# 로컬 Git user 설정이 비어있는 환경을 위한 안전 장치 (필요시 본인 정보로 변경 가능)
if ! git config user.name >/dev/null 2>&1; then
  echo "ℹ️  로컬 Git user.name이 설정되지 않아 임시 로컬 프로필을 지정합니다."
  echo "   (추후 git config user.name '본인이름' && git config user.email '본인이메일' 로 변경하세요)"
  git config user.name "Developer"
  git config user.email "developer@example.com"
fi

echo "🛡️  [2/4] .git/info/exclude에 Antigravity 하네스 경로 등록 (.gitignore 오염 방지)..."
mkdir -p .git/info
EXCLUDE_FILE=".git/info/exclude"
touch "$EXCLUDE_FILE"

HARNESS_PATHS=(
  "AGENTS.md"
  ".agents/"
  "HARNESS_GUIDE.md"
  "scripts/init-git-harness.sh"
  "scripts/sync-harness-branch.sh"
)

for item in "${HARNESS_PATHS[@]}"; do
  if ! grep -qxF "$item" "$EXCLUDE_FILE"; then
    echo "$item" >> "$EXCLUDE_FILE"
  fi
done

echo "📦 [3/4] 독립 고아 브랜치(harness)에 초기 하네스 파일 스냅샷 생성..."
bash scripts/sync-harness-branch.sh "chore(harness): 초기 Antigravity 하네스 규칙 및 스킬 세팅"

echo "✨ [4/4] main 브랜치에 100% 순수 익스텐션 보일러플레이트 초기 커밋 생성..."
if ! git rev-parse --verify main >/dev/null 2>&1; then
  git checkout -b main
else
  git checkout main
fi

git add .
if ! git diff --cached --quiet; then
  git commit -m "feat: 모두닥 네이버 지도 리뷰 브릿지 초기 프로젝트 구성 (WXT + React + TS)"
fi

echo ""
echo "✅ 세팅 완료!"
echo "   - 현재 브랜치: $(git branch --show-current) (하네스 흔적이 전혀 없는 클린 코드)"
echo "   - 로컬 작업 폴더에는 AGENTS.md 및 .agents/가 그대로 유지되어 Antigravity가 즉시 인식합니다."
echo "   - 하네스 백업 브랜치 확인: git log harness --stat -n 1"
