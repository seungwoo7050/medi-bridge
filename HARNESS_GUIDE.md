# Antigravity 로컬 실행 & Git 하네스 분리 가이드 (본인 참고용 비공개 문서)

> 이 파일(`HARNESS_GUIDE.md`) 역시 `init-git-harness.sh` 실행 시 `.git/info/exclude`에 자동 등록되어 **`main` 브랜치에는 절대 올라가지 않습니다.** 안심하고 로컬 폴더에 두고 참고하세요.

---

## 1. 최초 1회 초기 세팅 순서 (압축 해제 직후)

터미널에서 압축을 푼 폴더(`modoodoc-naver-bridge`)로 이동한 뒤 아래 명령어를 순서대로 실행하세요.

```bash
# 1) Git 저장소 초기화 + main/harness 브랜치 자동 분리 세팅
bash scripts/init-git-harness.sh

# 2) 패키지 설치 (설치 직후 wxt prepare가 자동 실행되어 .wxt 타입이 생성됩니다)
pnpm install

# 3) 하네스 검증 루프 테스트 (TypeScript + Biome + Vitest 3종 통과 확인)
pnpm verify

# 4) 프로덕션 빌드 및 Playwright E2E 검증
pnpm build
pnpm test:e2e
```

---

## 2. Git 브랜치 격리 구조 작동 원리 (방식 B)

1. **`main` 브랜치 (모두닥 공개용):**
   - `git status`를 쳐보시면 `AGENTS.md`, `.agents/`, `HARNESS_GUIDE.md`, `scripts/`가 전혀 잡히지 않습니다.
   - `.gitignore`에도 해당 단어가 적혀 있지 않고 내 PC의 `.git/info/exclude`에만 등록되어 있으므로, 나중에 GitHub 퍼블릭 저장소를 파서 `git push -u origin main`만 하면 **100% 순수한 프로덕션 익스텐션 코드만 깔끔하게 공개**됩니다.
2. **로컬 워킹 디렉토리 (Antigravity 작업용):**
   - 파일들은 폴더 안에 그대로 살아 있으므로, Antigravity로 이 폴더를 열면 즉시 `AGENTS.md`, `.agents/rules/*.md`, `.agents/skills/*/SKILL.md`를 모두 인식합니다.
3. **`harness` 브랜치 (개인 백업용 고아 브랜치):**
   - 하네스 규칙(`AGENTS.md` 등)을 수정하고 따로 기록해 두고 싶을 때만 아래 스크립트를 실행하세요:
     ```bash
     bash scripts/sync-harness-branch.sh "chore(harness): 네이버 지도 신규 셀렉터 규칙 추가"
     ```
   - 이 스크립트는 브랜치를 `checkout` 하지 않고 Git 내부 트리 명령어(`git write-tree` / `commit-tree`)로 백그라운드 커밋만 찍기 때문에 **열려 있는 에디터 화면이나 `node_modules`가 전혀 흔들리지 않습니다.**
   - 본인 개인용 비공개 저장소에만 하네스를 백업하고 싶다면 `git push <개인원격> harness`로 별도 관리할 수 있습니다.

---

## 3. Antigravity에서 활용 가능한 내장 스킬 프롬프트 예시

Antigravity 채팅창에서 다음과 같이 지시해 보세요:

- **기능 확장 및 규격 커밋 (`implement-and-commit` 스킬 자동 활성화):**
  > "배지 오른쪽에 작은 툴팁이나 진료과 태그도 표시하도록 개선해 줘. `implement-and-commit` 절차대로 테스트까지 돌리고 통과하면 커밋해 줘."
- **네이버 지도 실제 DOM 셀렉터 보정 (`calibrate-naver-selectors` 스킬 자동 활성화):**
  > "`pnpm build`해서 네이버 지도에서 치과를 눌러봤는데 배지가 안 떠. 내가 개발자 도구에서 복사한 `#_title` HTML은 다음과 같아: `<div id='_title'>...</div>` 셀렉터 보정하고 픽스처 테스트도 추가해 줘."
