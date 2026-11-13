---
name: implement-and-commit
description: 기능 구현 또는 버그 수정을 수행한 뒤 TypeScript/Biome/Vitest 하네스 검증 루프를 통과시키고 규격화된 Git 커밋까지 안전하게 수행할 때 사용합니다.
---

# Implement, Verify, and Commit Skill

사용자가 새 기능 추가, 셀렉터 보완, 리팩터링 또는 커밋을 요청할 때 아래 5단계를 순서대로 엄격히 수행하세요.

## Step 1: 영향 범위 분석 및 계획 수립
1. 변경이 필요한 계층(`domain` / `adapters` / `components` / `entrypoints`)을 식별합니다.
2. 순수 로직(`src/domain/`)이 변경되거나 추가된다면 대응하는 단위 테스트(`tests/*.test.ts`) 케이스를 먼저 설계합니다.

## Step 2: 코드 및 단위 테스트 구현
1. `AGENTS.md` 및 `.agents/rules/`의 규칙(`any` 금지, Shadow DOM `px` 단위 유지, 다중 폴백 셀렉터 등)을 준수하여 코드를 작성합니다.
2. 새로운 엣지 케이스(예: 특정 진료과 추가, 주소 파싱 예외 등)에 대한 Vitest 테스트 코드를 추가하거나 갱신합니다.

## Step 3: 자동 검증 루프 실행 (필수 게이트)
터미널 도구를 사용해 아래 명령어를 순서대로 실행합니다:
```bash
pnpm verify
pnpm build
pnpm test:e2e
```
- 만약 `typecheck`, `lint`, `test`, `build`, `test:e2e` 중 하나라도 실패하면, 사용자에게 되묻지 말고 에러 로그를 분석해 즉시 코드를 수정한 뒤 **모두 통과할 때까지 Step 3를 반복**합니다.

## Step 4: Git 스테이징 안전성 점검 (하네스 유출 차단)
커밋 전 반드시 `git status --short`를 실행해 스테이징 대상을 점검합니다.
- **절대 커밋 금지 파일:** `AGENTS.md`, `.agents/`, `HARNESS_GUIDE.md`, `scripts/init-git-harness.sh`, `scripts/sync-harness-branch.sh`
- 만약 위 파일들이 Untracked(`??`) 또는 Staged 상태로 보인다면 `main` 브랜치에 섞이지 않도록 즉시 제외하고 `bash scripts/init-git-harness.sh` 설정 상태를 점검합니다.

## Step 5: 규격화된 Conventional Commit 작성
검증이 완료되고 작업 트리가 안전하면 아래 컨벤션에 맞춰 한국어로 명확한 커밋을 생성합니다(사용자가 커밋 전 확인을 원한 경우 커밋 메시지 초안만 제시):

- **형식:** `<type>(<scope>): <한국어 요약 (50자 이내)>`
- **허용 `<type>`:**
  - `feat`: 새로운 기능 또는 진료과/UI 추가
  - `fix`: 버그 수정 또는 네이버 지도 DOM 셀렉터 대응
  - `refactor`: 동작 변경 없는 구조 개선
  - `test`: 테스트 케이스 추가 및 보완
  - `docs`: `README.md` 등 문서 수정
  - `chore`: 빌드 설정, 패키지 의존성 관리
- **예시:**
  ```text
  feat(domain): 마취통증의학과 카테고리 매칭 및 도로명 주소 파싱 보완

  - 모두닥 주요 비급여 타겟인 통증의학과 키워드 매칭 추가
  - 건물명/층수가 포함된 주소에서 시·군·구 힌트만 남기도록 정규화
  - 관련 단위 테스트 케이스 3건 추가
  ```
