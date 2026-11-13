# AGENTS.md — Antigravity Workspace Harness (Modoodoc Naver Bridge)

이 문서는 로컬 Google Antigravity 에이전트를 위한 최상위 아키텍처 및 행동 제어 지침(AI Harness)입니다.
코드를 탐색, 수정, 검증 또는 커밋할 때 반드시 아래 원칙을 준수하세요.

## 1. 프로젝트 목적 및 범위
- **목표:** 네이버 지도(`map.naver.com` 및 내부 `pcmap.place.naver.com` 프레임)의 검색 결과 목록(`#searchIframe`)에 저채도(Ghost) `[모두닥 리뷰]` 칩을, 의료기관 상세 패널(`#entryIframe`)에 모두닥 평점·다빈도 시술·비급여/특가 가격 요약 카드와 상세 페이지 직결 버튼을 Shadow DOM으로 주입하며, 툴바 Popup을 통해 ON/OFF 토글·빠른 검색·후보 병원 비교 히스토리를 제공하는 Chrome Extension(MV3)입니다.
- **범위 제한:** 카카오맵 등 타 지도 플랫폼은 지원하지 않습니다. 오직 네이버 지도 웹 환경에서의 안정성과 완성도에 집중합니다.
- **트래픽·보안 가드레일:** 검색 목록(`#searchIframe`)에서는 외부 네트워크 요청을 절대 보내지 마세요. 상세 패널 오픈 시에만 `src/entrypoints/background.ts`가 공개 검색 SSR 페이지 1건을 단건 조회하고 `browser.storage.local` TTL 캐시(24h/30m)를 우선 사용합니다. 비공개 API 역공학이나 무단 대량 크롤링 코드를 절대 작성하지 마세요.

## 2. 디렉토리 책임 분리 (Clean Architecture)
- `src/types/`: 도메인, DOM 추출, 모두닥 요약 및 스토리지 인터페이스 정의 (`place.ts`)
- `src/domain/`: 비즈니스 로직 및 상태/캐시 관리 계층 (`medicalCategory.ts`, `modoodocUrl.ts`, `bridgeStorage.ts`). 모든 도메인 모듈은 `tests/`에 단위 테스트가 존재해야 합니다.
- `src/adapters/`: 네이버 지도 이중 프레임 DOM 파서 (`naverEntryDom.ts`, `naverSearchListDom.ts`) 및 모두닥 `__NEXT_DATA__` SSR 파서 (`modoodocSearchParser.ts`).
- `src/components/`: Shadow DOM 내부에 마운트되는 순수 React UI 컴포넌트 (`ModoodocBadge.tsx`, `ModoodocListChip.tsx`)
- `src/entrypoints/`: WXT 엔트리포인트 (`background.ts`, `naver-place.content/`, `popup/`).
- `e2e/`: Playwright 기반 크롬 확장프로그램 E2E 테스트 (`extension.spec.ts`, `output/chrome-mv3` 대상)
- **빌드 산출물:** 크롬 확장프로그램 로드 편의성을 위해 `wxt.config.ts`의 `outDir: 'output'` 설정을 유지합니다.

## 3. 필수 자동 검증 루프 (Verification Harness)
어떤 코드 수정이든 작업을 완료했다고 보고하기 전에 **반드시** 터미널에서 아래 명령어를 실행해 통과(Exit Code 0)를 확인해야 합니다:

```bash
pnpm verify
pnpm build
pnpm test:e2e
```
(`pnpm verify`는 `tsc --noEmit` + `biome check .` + `vitest run`을 순차 실행합니다.)
타입 에러, 린트 경고(`any` 사용 등), 단위·E2E 테스트 실패가 단 하나라도 있으면 완료로 간주하지 말고 즉시 스스로 수정하세요.

## 4. Git 브랜치 및 하네스 격리 주의사항 (매우 중요)
- 현재 워크스페이스는 **방식 B (로컬 `.git/info/exclude` + 독립 `harness` 고아 브랜치)**로 세팅되어 있습니다.
- `main` 브랜치는 채용 담당자 및 모두닥 개발팀에게 공개될 **100% 순수 익스텐션 코드 전용 브랜치**입니다.
- **절대 금지:** `.gitignore` 파일에 `AGENTS.md`, `.agents/`, `HARNESS_GUIDE.md` 등을 추가하지 마세요(`.gitignore` 자체에 하네스 흔적이 남는 것을 방지하기 위함입니다). 해당 파일들은 로컬 `.git/info/exclude`에서 무시 처리되고 있습니다.
- 하네스 설정 자체를 백업하고 싶을 때는 `bash scripts/sync-harness-branch.sh`를 실행하세요.
