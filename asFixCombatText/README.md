# asFixCombatText (Midnight)

Displays incoming player damage as upward-scrolling floating combat text using a standalone, event-driven system (`UNIT_COMBAT`) without hooking the default Blizzard Combat Text UI.

<iframe width="560" height="315" src="https://www.youtube.com/embed/azRnq2QPshI?si=D-ad8KKVq_PlayKM" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>

## Key Features

1. **Event-Based & Secret-Safe (Midnight 12.1.7 / 12.2.0)**:
   - Works independently without enabling or hooking the default Blizzard Floating Combat Text (`enableFloatingCombatText` can remain disabled).
   - Displays incoming **damage** (`UNIT_COMBAT` `WOUND` events) and optionally incoming **heals** (`HEAL` events, disabled by default) for `player` / `vehicle`, safely handling Midnight Secret Values.
2. **Upward Animation & Max 10 Texts**:
   - Smooth upward scrolling and fade-out animation with anti-overlap spacing.
   - Maintains a fixed pool of up to **10** simultaneous text lines (recycling the oldest line if exceeded).
   - Subtle pop-up scaling for critical/crushing hits.
3. **Color Differentiation**:
   - **Physical Damage (Red)**: `configs.damagecolor`
   - **Spell / Magic Damage (Purple)**: `configs.spelldamagecolor`
   - **Block-Reduced Damage (Light Red)**: `configs.blockdamagecolor`
   - **Incoming Heal (Green)**: `configs.healcolor`

## Settings

- Configure options in `ESC` > `Settings` > `AddOns` > `asFixCombatText`:
  - **Font Size**: Adjusts text size (Default: `14`, Range: `8–40`).
  - **Font**: Choose between `STANDARD_TEXT_FONT`, `UNIT_NAME_FONT`, and `DAMAGE_TEXT_FONT`.
  - **Scroll Height**: Adjusts the vertical scroll distance (Default: `200`, Range: `100–400`).
  - **Abbreviate Large Numbers**: Toggle between comma-separated numbers (`BreakUpLargeNumbers`) and abbreviated numbers (`AbbreviateLargeNumbers`).
  - **Show Incoming Heals**: Toggle displaying incoming healing (`+` green text, Default: Unchecked).
- **Move Position**: Enter `/asConfig` in chat.
- **Reset Position**: Enter `/asClear` in chat.

## Contact Information

1. **Korean Users:** Visit the [Inven asMOD Forum](https://www.inven.co.kr/board/wow/5288).
2. **English Users:** Visit the [asMOD YouTube Channel](https://www.youtube.com/@asmod-wow) or [GitHub](https://github.com/aspilla/asMOD/).

---

# asFixCombatText (한밤)

기본 UI 전투 텍스트를 후킹하지 않고 `UNIT_COMBAT` 이벤트 기반으로 플레이어가 받는 피해량만 위로 스크롤 애니메이션 표시하는 독립형 전투 텍스트 애드온입니다.

<iframe width="560" height="315" src="https://www.youtube.com/embed/azRnq2QPshI?si=D-ad8KKVq_PlayKM" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>

## 주요 기능

1. **이벤트 기반 & 한밤(Midnight) Secret Value 호환 (12.1.7 / 12.2.0)**:
   - 기본 전투 상황 알림 스크롤(`enableFloatingCombatText`)을 켜거나 후킹할 필요 없이 독립적으로 동작합니다.
   - 플레이어(및 탑승 탈것)가 받는 **피해(Damage)**와 선택적으로 **치유량(Heal, 기본 꺼짐)**을 표시하며, Secret Value 제한을 안전하게 준수합니다.
2. **상향 스크롤 애니메이션 & 최대 10개 표시**:
   - 텍스트 겹침을 방지하며 위로 부드럽게 올라가고 서서히 사라지는 애니메이션을 제공합니다.
   - 최대 **10개**의 텍스트 풀을 유지하여, 동시 다발적인 피해 발생 시 가장 오래된 텍스트부터 재사용합니다.
   - 치명타/강타 피해 시 짧은 확대 팝업 효과를 적용합니다.
3. **유형별 색상 구분**:
   - **물리 피해 (적색)**: `configs.damagecolor`
   - **마법 피해 (보라색)**: `configs.spelldamagecolor`
   - **방패 막기 후 피해 (밝은 적색)**: `configs.blockdamagecolor`
   - **받은 치유량 (녹색)**: `configs.healcolor`

## 설정

- `ESC` > `설정` > `애드온` > `asFixCombatText`에서 설정할 수 있습니다.
  - **폰트 크기**: 글자 크기 조정 (기본값: `14`, 범위: `8~40`)
  - **폰트**: `STANDARD_TEXT_FONT`, `UNIT_NAME_FONT`, `DAMAGE_TEXT_FONT` 중 선택
  - **스크롤 높이**: 텍스트가 위로 이동하는 거리 조정 (기본값: `200`, 범위: `100~400`)
  - **큰 숫자 축약 표시**: 천단위 콤마 표시 대신 축약 표시 사용 여부 (기본값: 미체크)
  - **받은 치유량 표시**: 받은 치유량을 녹색(`+`) 텍스트로 표시할지 여부 (기본값: 미체크)
- **위치 이동**: 채팅창에 `/asConfig` 입력
- **위치 초기화**: 채팅창에 `/asClear` 입력

## 문의처

1. **한글 유저**: [인벤 asMOD 포럼](https://www.inven.co.kr/board/wow/5288) 방문
2. **영문 유저**: [YouTube asMOD 채널](https://www.youtube.com/@asmod-wow) 또는 [GitHub](https://github.com/aspilla/asMOD/) 방문
