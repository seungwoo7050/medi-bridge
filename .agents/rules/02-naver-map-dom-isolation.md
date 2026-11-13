---
trigger: always_on
description: 네이버 지도 다중 iframe 구조(entryIframe) 및 Shadow DOM 격리 설계 규칙
---

# Naver Map DOM & Shadow UI Isolation Rules

1. **네이버 지도 다중 서브 프레임(`pcmap.place.naver.com`) 이해:**
   - 네이버 지도 웹(`map.naver.com`)에서 검색 목록은 `#searchIframe`(`https://pcmap.place.naver.com/hospital/list` 또는 `/place/list`), 장소 상세 패널은 `#entryIframe`(`https://pcmap.place.naver.com/hospital/.../home` 등) 내부 Document에 렌더링됩니다.
   - 따라서 Content Script 설정에서 `matches`에 `https://pcmap.place.naver.com/*`를 반드시 포함하고 `allFrames: true`를 유지해야 합니다.
   - 목록 파서(`naverSearchListDom.ts`)와 상세 파서(`naverEntryDom.ts`)가 서로 다른 프레임에서 오동작하지 않도록 프레임 구분 가드를 유지하세요.
2. **폴링 금지 & 디바운스 `MutationObserver` 필수:**
   - `setInterval`로 DOM을 감시하는 코드는 성능 저하 및 코드 리뷰 감점 요인이므로 절대 사용하지 마세요.
   - 반드시 `MutationObserver`와 디바운스 타이머(100~150ms)를 조합하고, `ctx.onInvalidated`에서 `observer.disconnect()`, `storage` 구독 해제, 모든 Shadow UI 제거를 수행해 메모리 누수를 막으세요.
3. **Shadow DOM 스타일 오염 및 `rem` 왜곡 방지:**
   - UI 주입 시 반드시 WXT의 `createShadowRootUi` (`cssInjectionMode: 'ui'`)를 사용하세요. 목록 미니 칩에는 `isolateEvents`를 적용해 상위 카드 클릭 전파를 막으세요.
   - 호스트 페이지의 `html { font-size: 10px }` 같은 스타일 때문에 `rem` 단위가 축소될 수 있으므로, 배지·미니 칩 UI의 폰트 크기·패딩·간격은 `style.css`에서 `px` 단위로 명시하세요.
4. **다중 폴백 셀렉터 전략:**
   - 네이버 지도의 난독화 클래스(`.PbnXW`, `.mwWcl`, `.pz7wy`, `.q2LdB`, `.lHBM6`, `.suKMR` 등)가 업데이트되어 변경될 수 있으므로, `src/adapters/naverEntryDom.ts`와 `src/adapters/naverSearchListDom.ts`에만 셀렉터 상수를 모아두고 레거시/구조적 폴백을 함께 유지하세요.
