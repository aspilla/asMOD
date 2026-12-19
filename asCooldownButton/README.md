# asCooldownButton (Midnight)

Displays cooldowns for trinkets, racial abilities, defensive spells, healthstones, and potions.

![asCooldownButton](https://media.forgecdn.net/attachments/2267/564/ascooldownbutton-jpg.jpg)

## Key Features
- **Trinket Cooldown Display (Bottom of TargetFrame, Default off)**: Displays cooldowns for usable trinkets when equipped.
- **Racial Ability Cooldown Display (Bottom of TargetFrame, Default off)**
- **Combat Potion Cooldown Display (Left)**: Displays the cooldown for major combat potions.
- **Survival Potion Cooldown Display (Left)**: Displays the cooldown for major survival potions.
- **Healthstone Cooldown/Count Display (Left)**: Only displayed when a Healthstone is in your inventory.
- **Skill Cooldown Tracking (Right)**: Designed to track specific defensive or utility skills registered per specialization.

## Configuration

- Accessible via `ESC` > `Options` > `AddOns` > `asCooldownButton`.
  - Icon size for skill ready alert (Default: 60, 0 for off).
  - Adjusts transparency when out of combat (Default: On).
  - Toggle display of trinket/racial cooldowns (Default: Off).
  - Icon size for trinket/racial cooldowns (Default: 28).
  - Toggle display of potion/Healthstone cooldowns (Default: On).
  - Icon size for potion/Healthstone cooldowns (Default: 28).
  - Toggle display of skill cooldown tracking (Default: On).
  - Icon size for skill cooldown tracking (Default: 28).
  - The time threshold at which the remaining cooldown begins displaying in 0.1-second increments (Default: 3 seconds).
  - Display hotkey (Default: On)
-  `/reload` is required after changing sizes.

- You can register skills for cooldown tracking via `ESC` > `Options` > `AddOns` > `asCooldownButton` > `Defensive Spell List`. (Managed independently per specialization.)
- To find the `Spell ID`, using an additional addon like ID Tip is recommended.

<iframe width="560" height="315" src="https://www.youtube.com/embed/51H0QW8MXyY?si=04JGGrTUrJJo6jzj" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>

- **Repositioning**: Enter the `/asconfig` command in the chat window.
- **Reset Position**: Enter the `/asclear` command in the chat window to reset to default settings.

## Contact Information

1.  **Korean Users:** Visit the [Inven asMOD Forum](https://www.inven.co.kr/board/wow/5288).
2.  **English Users:** Visit the [asMOD YouTube Channel](https://www.youtube.com/@asmod-wow) or [GitHub](https://github.com/aspilla/asMOD/).

---

# asCooldownButton (한밤)

생존기, 장신구, 종특, 생석, 물약 쿨 표시

![asCooldownButton](https://media.forgecdn.net/attachments/2267/564/ascooldownbutton-jpg.jpg)

## 주요 기능

- **장신구 쿨 표시(타켓 프레임 하단, 기본 off)**: 사용가능 장신구 착용시 장신구 쿨 표시.
- **종특 쿨 표시(타켓 프레임 하단, 기본 off)**
- **전투 물약 쿨 표시(좌측)** : 대표 물약 쿨만 표시
- **생존 물약 쿨 표시(좌측)** : 대표 물약 쿨만 표시
- **생석 쿨/사용 가능 개수 표시(좌측)** : 생석을 지니고 있을때만 표시
- **생존기 쿨 추적 (우측)** : 전문화(특성)별로 등록된 생존기/유틸기 추적

## 설정

- `ESC` > `설정` > `애드온` > `asCooldownButton` 에서 설정 가능
  - 스킬 사용가능 알림 아이콘 크기 (기본 60, 0 이면 기능 끄기)
  - 비전투시 투명도 변경 (기본 On)
  - 장신구/종특 쿨 표시 여부 (기본 off)
  - 장신구/종특 쿨 사이즈 (기본 28)
  - 물약/생석 쿨 표시 여부 (기본 On)
  - 물약/생석 쿨 사이즈 (기본 28)
  - 스킬 쿨 추적 표시 여부 (기본 On)
  - 스킬 쿨 추적 사이즈 (기본 28)
  - 남은 쿨을 0.1초 단위로 보여줄 최소 시간 (기본 3초)
  - 단축키 표시 여부 (기본 On)

- 크기 변경후 `/reload` 필요
- `ESC` > `설정` > `애드온` > `asCooldownButton` > `생존기 스킬 목록` 에서 쿨 추적할 스킬 등록 가능 (전문화별로 독립 관리)
- `스킬 번호(Spell ID)` 확인이 필요하여 ID Tip등 추가 애드온 사용

<iframe width="560" height="315" src="https://www.youtube.com/embed/51H0QW8MXyY?si=04JGGrTUrJJo6jzj" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>

- **위치 이동** : `/asConfig` 명령어 채팅창에 입력
- **위치 초기화** : `/asClear` 명령어 채팅창에 입력, 기본 설정으로 초기화

## 문의처

1. `한글 유저` : `인벤 asMOD 포럼` 방문 (https://www.inven.co.kr/board/wow/5288)
2. `영문 유저` : `Youtube asMOD 채널` 방문 (https://www.youtube.com/@asmod-wow), `Github` 방문 (https://github.com/aspilla/asMOD/)
