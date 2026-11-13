---
name: calibrate-naver-selectors
description: 네이버 지도의 실제 DOM 클래스명이 변경되어 배지 또는 목록 미니 칩이 뜨지 않을 때 HTML 스냅샷을 기반으로 셀렉터를 보정하고 픽스처 테스트를 추가하는 스킬입니다.
---

# Calibrate Naver Map DOM Selectors Skill

네이버 지도는 주기적으로 프론트엔드 CSS Module 해시 클래스를 갱신합니다. 실제 브라우저에서 병원 상세 패널이나 검색 목록에 UI가 렌더링되지 않는다면 아래 절차로 해결하세요.

## 진단 및 보정 절차
1. Chrome 개발자 도구(F12) 또는 Playwright로 `#entryIframe`(상세) / `#searchIframe`(목록)의 HTML 스냅샷을 확인합니다.
2. 전달받은 HTML 구조에서 최신 셀렉터를 파악합니다:
   - **상세 패널 (`src/adapters/naverEntryDom.ts`):** `ENTRY_NAME_SELECTORS`, `ENTRY_CATEGORY_SELECTORS`, `ENTRY_ADDRESS_SELECTORS`, `ENTRY_ANCHOR_SELECTORS`
   - **검색 목록 (`src/adapters/naverSearchListDom.ts`):** `LIST_NAME_SELECTORS`, `LIST_CATEGORY_SELECTORS`, `LIST_REGION_SELECTORS`
3. 각 어댑터 파일 상단 배열의 **최상단(1순위)**에 신규 셀렉터를 추가하되, 기존 셀렉터도 하위 폴백으로 유지합니다.
4. `tests/naverEntryDom.test.ts` 또는 `tests/naverSearchListDom.test.ts`와 `e2e/extension.spec.ts`에 신규 HTML 픽스처 케이스를 반영하고 `pnpm verify && pnpm build && pnpm test:e2e`를 통과시킵니다.
