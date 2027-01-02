# 변경점

https://github.com/aspilla/asMOD/blob/main/ChangeLogs_kr.md

## 270102 Update

### asSkyRide
- `C_PlayerInfo.GetGlidingInfo()` 및 하늘 비행/탑승 이벤트를 사용해 실제 하늘 비행 탑승 시에만 동작하도록 개선 (던전 내 공중 부양 기믹, 안정 비행 등에서 잘못 표시되던 문제 수정)
- 상시 실행되던 타이머를 제거하고 하늘 비행 활성 시에만 단일 타이머로 갱신되도록 개선하며, 최대 충전 수 변동이 없을 때 바 재초기화를 생략하도록 최적화

## 261230 Update

### 12.2.0 패치 대응
- **asCastingAlert**: 12.2.0 이상에서 플레이어 대상 시전 판별(`UnitIsUnit`)이 불가능해짐에 따라 애드온 동작을 비활성화하고, 쿨다운 흑백 처리를 `cd.isActive` / `cd.isOnGCD` 기반으로 변경
- **asNamePlates, asDBMCastingAlert, asTargetCastBar**: 12.2.0 이상에서 `SecretCapability` 오류 방지 및 CPU 사용률 절감을 위해 플레이어 대상 지시자(`targetedindi`) 갱신 비활성화
- **asInterruptHelper**: `SetAlpha`의 `Color` capability 제한에 대응해 쿨다운 흑백 처리를 `cd.isActive` / `cd.isOnGCD` 기반으로 변경
- **asFirestarter**: `SetAlpha`의 `Color` capability 요구에 맞추어 대상 체력 곡선을 `CreateCurve`에서 `CreateColorCurve`(`:GetRGBA()`)로 변경
- **asReady**: 차단된 주문 아이콘 조회를 `C_Spell.GetSpellInfo`에서 `Asset` capability가 보장되는 `C_Spell.GetSpellTexture`로 변경
- **asInformation**: 12.2.0 이상에서 2차 능력치(치명·가속·특화·유연) 바는 정상 갱신하고, 주 능력치(`UnitStat`)만 비밀 값일 때 안전하게 우회 처리
- **asPowerBar**: 12.2.0 이상에서 충전 기반 스킬 바(`GetSpellCharges`)를 복구하고, 복수 악마사냥꾼 영혼 베기(`228477`, `GetSpellCastCount`)만 비활성화 유지
- **asCombatInfo**: 최신 12.2.0 PTR의 `CooldownViewer` 접근 제한 제거에 따라 기존 전체 기능 복원

## 261229 Update

### asFixCombatText
- `ABSORB`, `BLOCK`, `RESIST` 발생 시 기본 UI 문자열로 `-<값> - <흡수/방패 막기/저항>` 표시 지원 추가
- 프레임 계층(`SetFrameStrata`)을 `LOW`로 변경

## 261228 Update

### asFixCombatText
- 한밤(Midnight: 12.1.7 / 12.2.0)에 맞추어 기본 전투 텍스트 후킹 없이 `UNIT_COMBAT` 이벤트 기반 독립 애드온으로 신규 개편
- `OnUpdate` 없이 와우 기본 UI `AnimationGroup`을 사용한 상향 스크롤/페이드아웃/치명타 팝업 애니메이션 및 최대 10개 텍스트 풀 적용
- `ShowHeal`(받은 치유량 표시, 기본 Off), 폰트/크기/스크롤 높이/큰 숫자 축약 옵션, `/asConfig` 위치 이동, 로딩 시 기본 전투 텍스트 활성화 안내 추가

## 261227 Update

### asUnitFrame
- 차량 탑승 등으로 플레이어 프레임이 `playerpet` 유닛을 표시할 때 secret 값인 `UnitPowerMax` 비교로 발생하던 Lua 오류 수정

## 261225 Update

### asPremadeGroupsFilter
- 공격대/던전 찾기 목록에서 파티원의 전문화 또는 역할 정보가 없는 경우(`nil`) 발생하던 Lua 오류 수정

## 261219 Update

### asCooldownButton
- 생존기 스킬 목록(`ACDB_Spelllist`)을 전문화(특성)별로 따로 관리하도록 변경

## 261217 Update

### asCastBar, asTargetCastBar, asUnitFrame, asDBMCastingAlert
- 시전 바에 주문의 `name` 대신 `displayName`(표시 이름)이 출력되도록 개선

## 261209 Update

### asCooldownPulse
- `묶음 스킬 추가` 옵션 변경 시 `/reload` 없이 즉시 반영되도록 개선

### asInformation
- 기본 수치가 100을 초과하는 능력치(예: 특화 100% 이상)의 바 최대값이 자동 조정되도록 개선

## 261207 Update

### asCooldownPulse
- 12.1.7 이후 묶음 스킬이 표시되는 이슈 개선 (ex. 용 조련술 스킬 등), `묶음 스킬 추가` 옵션 추가로 선택 가능 (기본 Off)

## 261205 Update

### asCooldownButton, asNextSkill, asCombatInfo
- 코드 최적화

## 261203 Update

### asCooldownButton

- 스킬 단축키 표시

### asCombatInfo, asNextSkill

- 단축키 변경시 반영이 안되는 문제 개선

### asMOD

- 12.1.7 반영

## 261129 Update

- 12.1.7 지원

## 261125 Update

### asCooldownPulse

- 오류 수정

## 261124 Update

### asCooldownButton (신규 애드온)

- asCooldownPulse에서 장신구/생존기/물약 버튼 분리

### asCooldownPulse (신규 기능)

- asCooldownButton으로 장신구/생존기/물약 버튼 분리
- **전문화별 블랙리스트 관리**: 전문화(Spec)별로 스킬/아이템 블랙리스트를 개별 관리할 수 있습니다. 체크를 해제하면 알림에서 제외되며, `블랙리스트 사용` 옵션 활성화 시 최소 쿨다운 시간 설정이 무시되고 블랙리스트 외 스킬만 알림이 표시됩니다.
  ![asCooldownPulse](https://media.forgecdn.net/attachments/2267/597/ascooldownblacklist-jpg.jpg)

### asMOD

- 12.1.7 지원

## 261120 Update

### asCastBar, asDBMCastingAlert, asTargetCastBar, asUnitFrame, asReady

- 오류 수정 : 시전바가 중앙에 배치 안되는 문제 수정

### asReady, asDBMCastingAlert

- 위치 이동으로 설정/위치설정이 초기화 됩니다.

## 261119 Update

### asCastBar, asDBMCastingAlert, asTargetCastBar, asUnitFrame

- 오류 수정 : 시전바가 중앙에 배치 안되는 문제 수정

## 261110 Update

### asCastingAlert

- 오류 수정 : `소멸 쿨` 표시 끌 경우 오류 문제 수정

### asInterruptHelper

- 코드 개선

## 261109 Update

### asCastingAlert (신규 기능)

![asCastingAlert](https://media.forgecdn.net/attachments/2172/855/ascastingalert-jpg.jpg)

- `소멸`등 회피기 남은 쿨은 우측에 표시.
- 법사(`투명화`, `상급 투명화`), 사냥꾼 (`죽은척 하기`), 도적 (`소멸`), 나엘 (`그숨`), 전사 (`주문 반사`, 마법 여부는 판단 못함)

### asCastingAlert, asInteruptHelper

- 오류 수정 : 쿨 다운 음영이 반대로 된 부분 개선

### asMOD

- 12.1.7 지원

## 261104 Update

### asCooldownPulse

- 오류 수정 : 쿨 알림 버튼이 `asconfig`로 이동 안되는 문제 수정

## 261031 Update

### asReady

- 오류 수정: 케스팅바 아이콘이 가끔 검게 나오는 이슈 해결

## 261030 Update

### asCooldownPulse (신규 옵션)

- `알림시 크기 애니메이션` (기본 On)

### asUnitFrame (신규 옵션)

- `어그로 상태 표시` (기본 On)
- `몹 타입 표시` (기본 Off)
- `몹 정예 표시/파티 리더 표시` (기본 On)
- `플레이어 역할 표시` (기본 On)
- `전투/휴식 여부 표시` (기본 On)

### asCastBar, asTargetCastBar, asDBMCastingAlert, asUnitFrame

- 오류 수정: 케스팅바 아이콘이 가끔 검게 나오는 이슈 해결

## 261026 Update

### asPremadeGroupsFilter

- 메모리 사용률이 증가하는 이슈 개선

## 261025 Update

### asNamePlates

- `Nameplate TopInset` 설정 (이름표 상단 여백) 기본 설정을 와우 기본 설정으로 변경.
- 개발자 의견 : 침공등의 상단 정보가 나올때 `4`로 설정할 경우 이름표가 숨을 수 있어 기본 설정은 와우 기본 여백으로 설정.

## 261024 Update

### asUnitFrame

- 초상화 스턴기가 10초 이하의 짧은 쿨부터 보이게 수정

## 261023 Update

### asCastBar, asDBMCastingAlert, asReady, asTargetCastBar, asUnitFrame

- 케스팅바 아이콘 모양이 바와 통일성이 되도록 수정

## 261020 Update

### asReady (신규 애드온)

- 파티원 차단 내용 확인용으로 기능 변경하여 한밤 지원

## 261019 Update

### asCombatInfo

- Bugfix : 1 Level 플레이 오류 개선

### asStanceAlert

- Bugfix : 드루이드 플레이시 오류 개선

## 261018 Update

### asStanceAlert (신규 애드온)

- 은신/태세/폼을 알림

<iframe width="560" height="315" src="https://www.youtube.com/embed/x9i9i5ReSS8?si=Z7ZflciuIUbOPmhs" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>

#### 글씨 형식 (기본)

![asStanceAlert](https://media.forgecdn.net/attachments/2070/505/asstancealert-jpg.jpg);

#### 버튼 형식 (설정 필요)

![asStanceAlert](https://media.forgecdn.net/attachments/2070/506/asstancealert2-jpg.jpg);

#### 기능

- **드루이드** : 현 특성 폼이 아닌 경우 알림
- **도적** : `은신`시 알림
- **전사** : 현 특성 태세가 아닌 경우 알림
- **암사** : `암흑 형상`이 아닌 경우 알림
- **주술사** : `늑대폼`인 경우 알림

## 261017 Update

### asNamePlates (신규 기능)

- 이름표 상단 여백 : `0.04`을 기본으로 설정 (와우 기본 설정은 `0.08`, `4`로 설정하면 `0.04`, 만렙이 아닐 경우 `5`로 설정 추천)
  - **참고:** 애드온 삭제시 다음 명령어로 초기화 필요 `/run SetCVar("nameplateTopInset", "0.08")`

### asGCDBar

- 원래 의도대로 글로벌 남은 시간 기준으로 바가 줄어들도록 표시

## 261013 update

### asCastBar, asTargetCastBar, asDBMCastingAlert, asUnitFrame

- 바가 부드럽게 변경 되도록 개선
- 채널 시전바 색상이 기본과 유사한 방식으로 표시 되도록 변경
- 옵션 변경시 설정 창을 닫으면 Reload 하도록 변경

## 261012 update

### asCompactRaidBuff

- 오류 수정: 힐러 HOT 이 표시 안되는 이슈 개선

## 261011 update

- 12.1.5 Toc 및 API 지원

## 261005 Update

### asUnitFrame (신규 기능)

- 초상화창에 대상/주시의 스턴 디버프 1개 표시
- 12.1.5 지원

## 261003 Update

### asCooldownPulse

- 쿨완료 안내된 스킬은 쿨이 짧은 경우에도 알림을 하도록 수정

## 260929 Update

### asPowerInfusion (신규 애드온)

마력 주입 표시

- 참고: 사제 자신이 시전한 `마력 주입` 도 표시 됨

![asPowerInfusion](https://media.forgecdn.net/attachments/1987/81/aspowerinfusion-jpg.jpg)

### asPetAlert (신규 기능)

- 전투중 소환수가 공격하고 있지 않으면, 소환수 수동적 Icon을 화면 중앙에 표시
  - (참고 : '소환수 수동적` 기술을 소환수 바에 추가 해야 동작)

<iframe width="560" height="315" src="https://www.youtube.com/embed/uwxPIyvxujI?si=EG3pWy8DTC7gTxz6" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>

### asBattleRes

- 오류 수정 : 마우스 클릭이 되는 이슈 개선

## 260928 Update

### asCombatInfo

- Bugfix: 정렬 옵션을 켰을때 버프바가 순서가 변경되는 문제 수정

### asNextSkill

- Bugfix

### asFireStarter

- `asFireStarter` 모음집에 포함

## 260927 update

### asCombatInfo

- Bugfix : 가끔 버튼 순서가 변경되는 이슈 개선

## 260926 update

### asSpellRemain (신규 애드온)

스킬 쿨 남은시간 추적

![asSpellRemain](https://media.forgecdn.net/attachments/1974/898/asspellremain-jpg.jpg)

#### 기능

- 원하는 스킬 1가지 쿨일 경우 쿨 남은시간을 추적

<iframe width="560" height="315" src="https://www.youtube.com/embed/u-HoGuD8Cdw?si=Z5s8PJ8PvEbcUdfm" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>

- 다음과 같이 이동기가 등록되어 있음

![asSpellRemain](https://media.forgecdn.net/attachments/1974/899/asspellremain2-jpg.jpg)

## 260923 update

### asPowerBar

- 방어 전사 변경 : 고통 감내 중첩 및 지속시간
- 개발자 의견 : 방어전사 고감 중첩 확인이 어려워 지원하는것이 좋다고 판단됨
  ![asPowerBar](https://media.forgecdn.net/attachments/1967/345/iiei-2026-09-22-222428-png.png)

## 260920 update

### asInformation

- 퍼센트 수치가 잘 보이도록 바와 글자의 색상 조정

## 260915 update

### asPremadeGroupsFilter

- 신규 기능 : 파티모집창 직업 필터에 전문화 아이콘, 직업 색상바 추가.

![asPremadeGroupsFilter_app](https://media.forgecdn.net/attachments/1948/871/aspremadegroupfilter-jpg.jpg)

- 지원자의 전문화 아이콘을 표시.
- 지원자의 직업을 나타내는 작은 색상 바를 표시.
- 선택적으로 탱커에 대한 전문화 아이콘/직업 색상바 표시 (옵션, 기본값: false).
- 선택적으로 힐러에 대한 전문화 아이콘/직업 색상바 표시 (옵션, 기본값: false).

## 260913 update

### asDebuffFilter

- 위치 이동시 디버프 표시 방향이 중앙 중심 되는 부분 개선
- Private Aura 는 중복 표시로 기본 Off 로 변경

### asBuffFilter

- 위치 이동시 버프 표시 방향이 중앙 중심 되는 부분 개선

## 260912 update

### asDotFilter

- 아군 플레이어를 주시 잡았을때만 디버프를 모두 표시

### asDBMTimer

- 큰 아이콘 표시 설정을 기본 Off 로 변경

1.  **큰 아이콘 표시**: 크기 조정 가능 (기본 Off)

### asUnitFrame

- 버그 수정

### asMOD

- 편집모드 Layout 수정, 공격대 알림 위치 및 기본 UI 보스 프레임 위치 변경
- 공격대 알림 위치가 보스 프레임과 겹치는 문제가 있고, 버튼도 중복 정보라 위치를 일부 조정하였습니다.
- `/asmod` 명령어로 적용해 주셔야 합니다.

## 260911 update

### asUnitFrame

- 성능 개선

### asPowerBar

- 암사 정분 쿨 삭제 (정분을 1중첩으로 사용하고 있고 발동도 있어서 삭제)

### asFixUnitFrame

- 직업 색상을 플레이어인 경우만 표시

## 260907 update

### asCastBar

- Option 추가 및 변경, 매프레임마다 변경 옵션은 저사양 PC 에서 끈길 수 있어 옵션 추가
- 매 프레임마다 바를 변경, CPU 점유율 증가 (기본 Off, 고성능 PC에서 권장)
- 초당 업데이트 횟수 (기본 20, 매 프레임마다 바를 변경 옵션을 꺼야 동작)

### asPowerBar

- [악흑] 임프 카운트에서 악마핵 중첩 표시
- 제작자 의견, 악마의 핵 중첩 판단이 중요하다고 생각 되어, 임프 카운트에서 악마의 핵 중첩으로 변경

## 260906 update

### asCastBar

- Option 추가 및 변경, 매프레임마다 변경 옵션은 저사양 PC 에서 끈길 수 있어 옵션 추가
- 매 프레임마다 바를 변경, CPU 점유율 증가 (기본 Off, 고성능 PC에서 권장)
- 초당 업데이트 횟수 (기본 30, 매 프레임마다 바를 변경 옵션을 꺼야 동작)

### asFixChat

- Taint 오류 가능성 개선
- URL 변경은 귓속말에서는 동작 안함

## 260905 update

### asCooldownPulse

- 스킬 쿨 알림시 음성 알림 기능 기본 off 로 변경
- 음성 알림을 원치 않는 사람이 좀 많은거 같습니다. 기본 Off 로 변경하고 원하는 사람은 `스킬 쿨다운시 알림음 재생` 옵션을 켜야 함

## 260904 update

### asCastBar

- 바가 부드럽게 표현되도록 수정 (옵션 추가)
- 부드러운 바, CPU 점유율 증가 (기본 On)

### asCooldownPulse

- 스킬 쿨 알림시 음성 알림 기능 추가 (설명서 확인)
- **음성 알림** 스킬 명 아이템 명을 TTS 음성으로 알림, 애드온 폴더내 `SpellSound` 폴더에 `스킬명.mp3` 파일 추가하고 `TTS 로 스킬 쿨 음성 알림` 옵션을 끄면 특정 스킬만 원하는 사운드로 알림 가능

## 260902/260903 update

### asCooldownPulse

- Bugfix

## 260901 update

### asCooldownPulse

- Bugfix : 일부 스킬 쿨이 안보이는 문제 수정

### asBattleRes

- 사용 가능 회수 다른 asMOD 애드온과 같은 녹색 중앙에 표시, 사용 불가시 회색으로 표시

## 260828 update

### asUnitFrame, asTargetCastBar

- 차단자 직업 색상 표시

### asCompactRaidBuff

- 공찾에서 파티원 변경이 있으면 렉이 일부 생기는 이슈 개선

## 260825 update

### asCompactRaidBuff (신규 기능)

![asCompactRaidBuff](https://media.forgecdn.net/attachments/1893/698/ascompactraidbuff-jpg.jpg)

- `[좌측] 힐러 HOT 버프시 남은 시간을 표시` : (기본: On)
- `[색상] 힐러 HOT 버프 Pandemic 시간에 색상 변경` : 적회색 (기본: On)
- `[크기] 남은 시간 글씨 크기` : (기본: 12)

<iframe width="560" height="315" src="https://www.youtube.com/embed/wQj2mbgynn4?si=T1uaYFFUNq8XyLrj" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>

## 260824 update

- asUnitFrame, asDebuffFilter, asBuffFilter, asDotFilter: 오류 수정 - 몹이 공격 불가에서 가능 변경시 다른 플레이어의 디버프도 보이는 이슈 개선
- asNamePlates : 오류 수정 - 비밀값 참조 가능성 개선

## 260823 update

- asDotFilter : 원하는 디버프를 추적하기 위한 옵션 추가, 사냥꾼 징표, 화법 디버프 추적 가능하도록 추가

## 260821 update

- asCooldownPulse : 10초 이상 쿨의 스킬만 재사용 알림(설정 가능)

## 260815_2 update

### asinterrupthelper

- 거리 및 스킬 쿨다운을 주기적으로 확인 안하는 이슈 개선

## 260815 update

### asCombatTimer

- 영문옵션 안나오는 이슈 수정
- 배경 숨기기 옵션 추가

### asCastBar

- 영문옵션 안나오는 이슈 수정

## 260814 update

- Bugfix asCooldownPulse, asFixChat, asInterruptHelper, asNextSkill, asPowerBar, asUnitFrame

## 260813 update

- asDebuffFilter (Private Aura 위치 수정)

## 260812 update

- Bugfix asBloodlustAlert, asBuffFilter, asCastBar, asDBMCastingAlert, asDebuffFilter, asDotFilter, asFixHotkey, asNamePlates, asSpamFilter, asUnitFrame

## 260811 update (12.1.0, 시즌 2 패치 지원)

### 주의사항, 이패치는 시즌 1에서는 정상 동작 하지 않습니다. 주간 점검이후 다운로드 받으세요.

### Layout 변경

- `재사용 대기시간 관리자` 신규 기능으로 장신구, 종특 추적이 가능하게 변경되어 중앙 주 버튼 개수를 기존 6개에서 8개로 변경
- asMOD Layout 및 애드온 전체적으로 위치가 변경됨
- `재사용 대기시간 관리자` 설정을 다시 하는것을 추천

### 애드온 설정 초기화

- Layout 변경으로 전체 애드온의 위치를 다시 조정 됩니다.
- 별도로 애드온 위치/옵션를 조정해서 사용하시는 분들은 번거롭지만 다시 위치/옵션을 조정하셔야 합니다.

### 애드온 설정 강화 및 설명으로 표시

- 애드온 설정이 조금 강화 되었습니다. 하지만 설정을 사용하지 않는것을 추천 합니다.
- 다시 강조 하지만 `asMOD`는 설정을 고려해서 만든 애드온은 아닙니다.

### asPowerBar

- 각 직업의 필수 버프 등이 강화됨
- `재사용 대기시간 관리자` 종속성이 사라져 asPowerBar 에 표시되는 버프/디버프는 `재사용 대기시간 관리자`에서 빼도 됨
- 상세한 내용은 설명서 참고

### asCooldownPulse

- `재사용 대기시간 관리자`에서 장신구, 종특, 물약 쿨 확인 이 가능하게 변경되어 기존 장신구 자리는 각 직업 생존기로 변경됨
- 장신구 종특 기능은 기본 Off 되며 옵션으로 다시 사용하게 할 수 있음
- 알고있는 오류) 일부 스킬의 쿨 시간이 표시 안됨.

### asDebuffFilter, asUnitFrame

- 블러드 디버프는 표시 하지 않음

### asDotFilter, asDebuffFilter

- 이름표에 표시 되는 주요 디버프 우선으로 이름순으로 정렬하여 표시 됨

### asCompactRaidBuff

- `재사용 대기시간 관리자` 에서 원하는 버프 설정이 가능하게 변경됨, 추가 설정 필요
- 상세한 내용은 설명서 참고

### asBloodlustAlert

- 블러드 디버프 시속시간을 회색 버튼으로 표시

### asCombatTimer

- 0.1 초 단위로 표시 됨

## 260719 update

### asPowerBar

- 부드러운 바 변경 Off 가능하도록 신규 설정 추가
- 연계점수가 사라질때 부르럽게 표현하도록 수정

### asDBMCastingAlert

- 신규 바가 생성 될때 바로 변경 되도록 개선

## 260717 update

### asCountdown

- 오류수정

## 260715 update

### asInterruptHelper

- 스킬의 쿨을 확인하여 쿨일 경우 다른 스킬을 안내 합니다.
- 스킬의 사용 가능 여부를 확인 합니다. 사용가능시 안내 합니다.
- 스킬이 사거리 밖일 경우 빨간색으로 표시 합니다.

### asDBMCastingAlert

- 오류 수정

## 260714 update

### asUnitFrame, asCastBar, asDBMCastingAlert, asTargetCastBar

- 바가 크게 변경될 경우 기민하게 반영하도록 수정

## 260707 update

### asPremadeGroupFilter (신규 기능)

![aspremadegroupsfilter_raid](https://media.forgecdn.net/attachments/1777/967/aspremadegroupfilterraid-jpg.jpg)

- 그룹에 있는 각 역할(탱커, 힐러, 근딜러, 원딜러) 내 각 직업의 수를 표시. (딜러의 경우 총합을 표시)

## 260706 update

### asTargetCastBar

- 주시대상 시전바의 크기 조정 방식을 배수 처리(Scale) 방식에서 크기 조정 방식으로 변경
- 크기 배율 설정 시 `/reload` 필요

## 260702 update

### asCooldownPulse

- asPowerBar 등록 스킬 안내 옵션 추가 (기본 On)
- 스킬이 변경 될 경우 변경 스킬로 안내되도록 수정

### asDBMCastingAlert

- 성능 개선

## 260630 update

### asCooldownPulse (New Feature)

- **스킬, 장신구, 물약, 종특, 사용가능 알림**: `재사용 대기시간 관리자`에 등록된 스킬, 착용중인 장신구, 전투/생존 대표 물약, 종특 사용가능시 화면 중앙에 알림
- 한밤 이후 변경된 API 를 사용한 기능으로 글쿨이 있는 스킬의 경우 늦게 알림이 될 수 있습니다.

<iframe width="560" height="315" src="https://www.youtube.com/embed/DDT9QemuJIE?si=OK1inMFZmvS6PdkW" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>

### asUnitFrame, asTargetCastBar, asCastBar

- 성능 개선

## 260628 update

### asFirestarter

- `가열` 특성시 30% 이하 체력의 대상일 경우 불태우기 아이콘 및 대상 체력 수치 표시

### asUnitFrame, asNameplates

- `가열` 특성 추가.

| 직업   | 낮은 체력 (어두운 보라색) | 높은 체력 (어두운 파란색) |
| ------ | ------------------------- | ------------------------- |
| 마법사 | 불태우기/가열 30%         | 방화광 90%                |

### asCountdown

- **쐐기 시작 타이머 음성 알림**

### asCombatTimer

- 기본 위치 이동, 30인 레이드 고려

## 260618 update

### asFixChat

- URL에서 +등 특수문자가 잘려 나오는 문제 수정

### Bugsack/BugGrabber

- 12.0.7 update

## 260617 update

### asHealthText

- 설정 추가
  **esc >> 설정 >> 애드온 >> asHealthText** 에서 설정 가능
- `생명력 소숫점 첫자리 표시` (기본 On)

### asDBMTimer

- 임무 아이콘 표시 추가
  ![asDBMTimer](https://media.forgecdn.net/attachments/1738/743/asdbmtimer-jpg.jpg)

5.  **역할 임무 아이콘 표시(탱커 등)** : 설정에서 Off 가능

### asInterruptHelper

- 포식악사 `공허 회오리` 추가

## 260615 update

### asPremadeGroupFilter, asCPUProfile, asGCDBar, asInterruptHelper, asRangeDisplay, asTrueGCD, asFixHotkey, asHideActionBars, asHideBagsBar, asMisdirection, asSpamFilter, asFixChat, asActiveAlert, asBuffFilter, asDotFilter

- 12.0.7 Toc 수정

### asSkyRide

- 오류 수정
- `전방 쇄도` 남은시간을 0.1초 단위로 표시

### asCooldownPulse

- 오크 흑마법사 종특 추가

## 260614 update

### asNamePlates

- 색상 설정이 잘 못 되었어도 오류가 안나도록 수정

### asUnitFrame

- 생명력 백분율이 소숫점 1자리까지 표시 되도록 수정
- 재작자 의견 - API 백분율 표시 방식이 자리내림으로 표시 되어 수숫점 표시로 정확도를 높이는것이 좋을것으로 생각됨
- 초상화 off 시 작은 색명력창에 징표 위치 수정
- 신규기능 : **낮은 체력 대상 체력바 배경 색상 변경 (`ShowLowHealth`)**

| 직업   | 낮은 체력 (어두운 보라색)    | 높은 체력 (어두운 파란색) |
| ------ | ---------------------------- | ------------------------- |
| 사냥꾼 | 마무리 사격(어둠 화살) 20%   | 어둠 화살 80%             |
| 전사   | 마무리 일격 20% (특성시 35%) |                           |
| 마법사 | 불태우기 30%                 | 방화광 90%                |
| 사제   | 죽음 20%                     |                           |
| 죽기   | 영혼 수확자 35%              |                           |
| 파흑   | 어둠의 연소 20%              |                           |

### asPowerBar

- 드루이드 수정, 표범폼일때만 연계점수가 보이도록 수정, 전특성 동일

### asHealthText

- 생명력 백분율이 소숫점 1자리까지 표시 되도록 수정
- 재작자 의견 - API 백분율 표시 방식이 자리내림으로 표시 되어 수숫점 표시로 정확도를 높이는것이 좋을것으로 생각됨

## 260613 update

### asNamePlates

- 낮은체력 배경 색상 표시에 화법 방화광 90% 추가

## 260612 update

### asCompactRaidBuff

- 오류수정 : 공격대내 같은 힐러가 있을때 버프 추적이 안되는 이슈 개선

### asNamePlates (신규 기능)

- **낮은 체력 대상 체력바 배경 색상 변경 (`낮은체력 배경 색상 표시`)**
  ![sample](https://media.forgecdn.net/attachments/1729/195/asnameplates_lowcolor-jpg.jpg)

| 직업   | 낮은 체력 (어두운 보라색)         | 높은 체력 (어두운 파란색) |
| ------ | --------------------------------- | ------------------------- |
| 사냥꾼 | 마무리 사격(어둠 화살) 가능시 20% | 어둠 화살 가능시 80%      |
| 전사   | 마무리 일격 20% (특성시 35%)      |                           |
| 마법사 | 불태우기 30%                      |                           |
| 사제   | 죽음 20%                          |                           |
| 죽기   | 영혼 수확자 35%                   |                           |
| 파흑   | 어둠의 연소 20%                   |                           |

## 260611 update

### asCompactRaidBuff

- 성능 개선

## 260610 update

### asGearScoreLite

- 오류 수정 : 다른 애드온과의 충돌 이슈 수정

> ```lua
> Blizzard_InspectUI/InspectPVPFrame.lua:71: bad argument #1 to 'UnitFactionGroup' (Usage: local >?factionGroupTag, localized = UnitFactionGroup(unitName [, checkDisplayRace]))
> [string "=[C]"]: in function `UnitFactionGroup'
> [string "@Blizzard_InspectUI/InspectPVPFrame.lua"]:71: in function `InspectPVPFrame_Update'
> [string "@Blizzard_InspectUI/InspectPVPFrame.lua"]:60: in function <Blizzard_InspectUI/> InspectPVPFrame.lua:58>
> ```

### asUnitFrame

- 성능개선

## 260608 update

### asNamePlates

- 성능개선
- 오류 수정 : Minor 몹 클릭시 대상 선정이 안되는 이슈
- 신규 옵션 추가

  > `[기능] 전투중 색상 표시(끄면 상위 어그로/어그로 상실만 표시)`, 기본 Off,

  > (제작자 의견) 전투중 몹 색상 변경 보다, Mob Type 이 중요하다는 판단, 기존과 같이 동작하려면 Option On 필요

#### 신규 애드온 asCountdown

- 초읽기 음성 알림
- [링크](https://www.curseforge.com/wow/addons/ascountdown)

## 260605 update

### asCompactRaidBuff

- 오류수정, 성능개선

## 260604 update

### asCastBar, asPetAlert

- 오류 수정

## 260603 update

### asCompactRaidBuff

#### 신규 기능

![asCompactRaidBuff](https://media.forgecdn.net/attachments/1713/782/ascompactraidbuff-jpg.jpg)

- 힐러 HOT 색상변경 기능은 조만간 기능이 막힐 예정입니다. 12.0.7 까지는 정상 동작 확인 하였습니다.
- `[색상] 힐러 HOT 버프시 색상 변경` : 버프 변경은 지원하지 않음 (기본: On)

| 직업          | 색상 변경   |
| ------------- | ----------- |
| 회복 드루이드 | 회복        |
| 신성 기사     | 고결의 봉화 |
| 수양 사제     | 속죄        |
| 신성 사제     | 소생        |
| 보존 기원사   | 메아리      |
| 복원 주술사   | 성난 해일   |
| 운무 수도사   | 소생의 안개 |
| 증강 기원사   | 예지        |

## 260601 update

### asCombatInfo, asNextSkill

- 성능 개선

### asScavenger

- 오류 수정

### asMOD

- 12.0.7 layout 적용
