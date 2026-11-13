---
trigger: always_on
description: TypeScript Strict 모드, Biome 코드 품질 규칙 및 검증 루프 강제 지침
---

# TypeScript Strict & Code Quality Rules

1. **`any` 및 무분별한 타입 단언 금지:**
   - `any` 타입과 `@ts-ignore`, `@ts-expect-error` 사용을 엄격히 금지합니다.
   - DOM 탐색 결과는 항상 `HTMLElement | null`로 다루고, 옵셔널 체이닝(`?.`)과 명시적 Null 가드로 방어하세요.
   - `tsconfig.json`에 `noUncheckedIndexedAccess: true`가 켜져 있으므로 배열 인덱스 접근(`tokens[0]`) 시 반드시 `undefined` 가능성을 처리하세요.
2. **콘솔 로그 제한:**
   - 프로덕션 번들에 불필요한 `console.log`를 남기지 마세요 (`biome.json`에서 경고/차단됨). 디버깅 후 반드시 제거하세요.
3. **선언적 최소 권한 유지 (`wxt.config.ts`):**
   - 크롬 웹스토어 심사 지연을 유발하는 `tabs`, `scripting`, `<all_urls>` 권한을 `manifest.permissions`에 추가하지 마세요(`storage` 권한과 네이버 지도 호스트만 유지).
4. **작업 종료 전 필수 검증:**
   - 파일 수정 후 항상 `pnpm verify` 및 `pnpm build` (엔드투엔드 영향 시 `pnpm test:e2e` 포함)를 실행하여 에러가 0건인지 검증한 뒤 응답하세요.
