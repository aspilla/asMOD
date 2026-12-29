# World of Warcraft 패치 12.2.0 (Midnight: Eclipse) API 변경 사항 레퍼런스

본 문서는 Warcraft Wiki에 문서화된 World of Warcraft 패치 12.2.0(Midnight: Eclipse)의 공식 개발자 노트(Blue Posts) 및 통합 API 변경 내역을 코딩 AI와 애드온 개발자가 코드 생성·마이그레이션 시 참조할 수 있도록 구조화한 기술 레퍼런스입니다. 기존 12.1.7(Build 71263)에서 12.2.0(Build 71509)으로의 전환 과정에서 도입된 보안 제약, 파괴적 변경 사항(Breaking Changes), 신규 API·ScriptObject·위젯·이벤트·CVar 및 제거된 심볼을 빠짐없이 다룹니다.

## 1. 버전 메타데이터 및 참조 범위

패치 12.2.0은 세 차례의 주요 PTR 빌드 노트를 거쳐 통합되었으며, 애드온 매니페스트(`.toc`)에서 요구하는 인터페이스 버전이 갱신되었습니다. 아래 표는 본 문서가 포괄하는 빌드 식별자와 공식 변경 추적 대상을 정리한 것입니다.

| 항목 | 값 / 범위 | 비고 |
| :--- | :--- | :--- |
| **패치 명칭** | Patch 12.2.0 (Midnight: Eclipse) | 이전 패치: 12.1.7 / 다음 패치: 12.2.5 |
| **TOC 인터페이스 버전** | `120200` | `.toc` 파일의 `## Interface: 120200` 기준 |
| **공식 개발자 노트** | Midnight: Eclipse PTR Development Notes | Blue Posts (2026-12-03, 2026-12-08, 2026-12-15) |
| **PTR 1차 빌드** | Build 71269 (2026-12-03) | `SecretTag` 도입, 스펠 텍스트 비희소화, TOC 지시자 추가 |
| **PTR 2차 빌드** | Build 71330 (2026-12-08) | TOC/애드온 로드 상한, `C_ScriptErrors.Add` 시그니처 변경 |
| **PTR 3차 빌드** | Build 71509 (2026-12-15) | 숫자 축약 검증, 포맷 문자열 안전 처리, `PetDefensiveMode` 제거 |
| **통합 디프(Diff) 기준** | `12.1.7 (71263)` → `PTR 12.2.0 (71509)` | 2026-12-15 기준 (`wow-ui-source`, `BlizzardInterfaceResources`) |

---

## 2. 애드온 보안 및 Secret Value 시스템 변경 (Breaking Changes)

패치 12.2.0에서 코딩 AI가 가장 먼저 확인해야 할 영역은 애드온 보안 정책의 강화입니다. Secret Value(비밀 값)의 출처와 용도를 분류하는 `SecretTag` 시스템이 신설되었고, 오염된(tainted) 코드가 보호된 UI 요소, 숫자 축약, 문자열 포맷팅, 제한된 정보에 접근할 때의 동작 규정이 대폭 변경되었습니다.

### 2.1 SecretTag 시스템과 `StatusBar` / `Texture` API 제한

Build 71269부터 Secret Value가 무엇을 나타내는지 분류하는 `SecretTag` 시스템이 추가되었습니다. 첫 번째 태그 유형은 `Quantity`(`Enum.SecretTag.Quantity`)로, 비밀 상태인 유닛의 생명력(health), 자원(power), 흡수량(absorb), 치유량(heal), 시간차(stagger) 값을 나타내는 모든 값에 부여됩니다. API 문서에서도 비밀 태그가 지정된 반환값과 인자가 별도로 표기됩니다.

코드에서는 새로 추가된 전역 함수 `hassecrettag`를 사용해 특정 값에 태그가 있는지 판별할 수 있습니다.

```lua
hassecrettag(value, Enum.SecretTag.Quantity)
```

이 태그 도입에 따라, `SecretQuantity` 태그가 없는 Secret Value를 오염된(tainted) 코드가 아래의 위젯 메서드에 전달하는 행위가 금지됩니다. 기존 애드온 코드가 임의의 Secret Value를 상태바나 텍스처 속성에 직접 바인딩하고 있었다면 런타임 차단이 발생하므로 태그 검증 또는 로직 분리가 필요합니다.

*   **`StatusBar` 메서드 제한**: `StatusBar:SetValue`, `StatusBar:SetMinMaxValues`, `StatusBar:SetStatusBarDesaturation`, `StatusBar:SetStatusBarDesaturated`
*   **`Texture` 메서드 제한**: `Texture:SetTexCoord`, `Texture:SetRotation`, `Texture:SetSpriteSheetCell`, `Texture:SetRadialProgressBarPercent`, `Texture:SetDesaturation`, `Texture:SetDesaturated`

### 2.2 유닛·위치·전투 접근 제한 및 문자열 포맷 보안 (Build 71269~71509)

유닛 식별 정보와 인스턴스 내 위치 정보, 비밀 오라·재사용 대기시간 상태에서의 UI 접근 규정, 그리고 숫자 축약 및 문자열 포맷팅 시의 보안 처리 규칙이 강화되었습니다.

*   **유닛 이름 비밀 처리**: `UnitFullName`과 `UnitNameUnmodified`는 이제 `UnitName`과 동일한 조건에서 Secret Value를 반환합니다.
*   **내비게이션 거리 반환값 변경**: `C_Navigation.GetDistance`는 인스턴스 맵 등 플레이어 위치 접근이 제한된 구역에서 아무 값도 반환하지 않습니다.
*   **오라 및 재사용 대기시간 프레임 접근 차단**: 오라(aura)나 재사용 대기시간(cooldown)이 비밀 상태일 때, 오염된 코드는 주문 활성화 오버레이(spell activation overlays), 행동 단축바 주문 알림(action button spell alerts), 쿨다운 매니저의 오라/쿨다운 프레임에 접근할 수 없습니다.
*   **전투 잠금 중 툴팁 API 차단**: 오염된 코드는 전투 잠금(combat lockdown) 상태에서 보호된 툴팁(Tooltip) 프레임의 대부분 API를 호출할 수 없습니다.
*   **비밀 문자열 내 텍스처 마크업 제거 (Build 71330)**: 느슨한 파일(loose files)을 가리키는 `|T` 텍스처 마크업이 포함된 Secret 문자열은 파일 확장자가 없는 경우에도 해당 마크업이 제거됩니다.
*   **숫자 축약 브레이크포인트 검증 (Build 71509)**: `AbbreviateNumbers`와 `AbbreviateLargeNumbers`는 이제 `AbbreviateConfig` 객체에서 요구하던 것과 동일한 브레이크포인트(breakpoint) 검증을 적용합니다.
*   **포맷 문자열 오류 억제 (Build 71509)**: 오염된 코드가 `string.format` 또는 `FontString:SetFormattedText`를 호출할 때 인자 중 하나라도 Secret Value이면서 유효하지 않은 인자나 포맷 문자열을 전달하면, 더 이상 Lua 오류를 발생시키지 않고 결과 문자열을 `<invalid format string>`으로 조용히 대체합니다.

### 2.3 애드온 TOC 메타데이터 및 로드 수량 상한 (Build 71330)

Build 71330에서는 애드온 로딩 단계의 리소스 상한이 명시적으로 도입되었습니다. 대규모 애드온 팩이나 동적 모듈을 생성하는 환경에서는 이 제한을 초과하지 않도록 설계해야 합니다.

*   **TOC 메타데이터 상한**: 애드온 TOC 메타데이터는 전체 크기 최대 **16 KiB**, 변수 최대 **64개**로 제한됩니다.
*   **사용자 애드온 로드 상한**: 최대 **300개**의 사용자 애드온만 로드됩니다.
*   **로드 불가 사유 추가**: 상한 초과 시 반환할 수 있도록 `AddOnLoadableReason` 열거형에 `LoadLimitExceeded`가 추가되었습니다.

---

## 3. 핵심 시스템별 변경 사항 및 마이그레이션 가이드

세 차례의 블루 포스트(2026-12-03, 2026-12-08, 2026-12-15)를 통해 공개된 시스템별 동작 변경, 버그 수정, 신규 API 사양을 정리합니다.

### 3.1 스크립트 오류 처리 및 Lua 런타임 개선

12.2.0에서는 오류 핸들링 방식이 전역 핸들러 등록 방식에서 이벤트 프레임 제어 방식으로 전환되었으며, `C_ScriptErrors.Add`의 호출 규약과 Lua 코어 함수의 대량 데이터 처리 안정성이 개선되었습니다.

*   **`C_ScriptErrors.Add` 시그니처 변경 (Build 71330)**: 선행 인자였던 `errorType`이 제거되었습니다. 이제 시그니처는 `(message, stack, locals)` 형태를 취하며, 항상 `Enum.ScriptErrorType.Lua`로 기록됩니다.
*   **기본 오류 UI 비활성화 방식 변경 (Build 71330)**: 기존의 FrameXML 함수 `AddLuaErrorHandler`가 제거된 대신, 스크립트 오류 이벤트 프레임이 전역 변수 `ScriptErrorsEventFrame`으로 노출되었습니다. 오류 핸들러 애드온은 아래와 같이 이벤트를 해제하여 기본 오류 UI를 비활성화할 수 있습니다.

```lua
ScriptErrorsEventFrame:UnregisterEvent("SCRIPT_ERROR")
```

*   **Lua 오류 출력 순서 및 타입 정확도 개선**: 간헐적으로 Lua 오류가 보고 순서와 다르게 표시되던 버그가 수정되어 항상 보고된 순서대로 표시됩니다. 또한 함수가 아닌 값을 호출할 때 부정확하게 `"attempt to call a nil value"`로 출력되던 문제가 수정되어 `"attempt to call a table value"`처럼 실제 타입을 정확히 보고합니다.
*   **전투 중 오류 지연 및 경고 이벤트 정리**: 전투 중 Lua 오류 표시를 전투 종료 후까지 지연할지 결정하는 `scriptErrorsDeferredInCombat` CVar(기본값 `1`, Account 범위)가 추가되었고, `LUA_WARNING` 이벤트 및 `scriptWarnings` CVar는 제거되었습니다.
*   **`pcall` / `xpcall` 및 `table.removemulti` 개선 (Build 71509)**: `pcall`과 `xpcall`이 매우 많은 수의 반환값을 돌려주는 함수를 오류 없이 처리하도록 수정되었습니다. 또한 `table.removemulti`는 한 번에 50개 이상의 항목을 제거할 수 있게 되었으며, 0 이하(non-positive) 개수를 전달할 경우 오류를 내는 대신 아무것도 반환하지 않습니다.

### 3.2 TOC 지시자 및 애드온 로딩 개선

애드온의 저장 변수 격리, 단축키 파일 지정, 부트스트랩 로딩 시의 데이터 유지와 관련된 TOC 기능이 확장되었습니다.

*   **`PrivateSavedVariables` TOC 지시자 추가**: 애드온의 저장 변수를 전역 환경(`_G`)이 아닌 해당 애드온의 프라이빗 애드온 테이블(`local addonName, addonTable = ...`)에 로드하고 저장하는 지시자가 추가되었습니다.
*   **`BindingsFile` TOC 지시자 및 토큰 치환 복원**: 로드할 단축키 XML 파일을 지정하는 `BindingsFile` TOC 지시자가 추가되었으며, TOC 지시자에서 `Game`, `TextLocale`, `Family` 토큰 치환이 다시 지원됩니다. `BindingsFile` 지시자가 없는 애드온은 기존과 동일하게 기본적으로 `Bindings.xml`을 로드합니다.
*   **`Bootstrap` 부분 로딩 시 프라이빗 테이블 유지**: `Bootstrap` 부분 로딩을 사용하는 애드온이 전체 애드온을 로드할 때 동일한 프라이빗 애드온 테이블을 유지하므로, 부트스트랩 단계에서 저장한 데이터가 그대로 남아 있습니다.

### 3.3 주문(Spell), 오라(Aura), 치유 및 자원 예측 API

주문 정보 조회의 비동기 지연 문제가 해소되었고, 치유량 예측기와 자원 소모 예측기, 커스텀 오라 컨테이너에 다수의 신규 API와 성능 개선이 적용되었습니다.

*   **스펠 텍스트 비희소화(Non-sparse)**: 스펠 텍스트가 더 이상 희소(sparse) 데이터로 처리되지 않고 즉시 사용 가능해졌습니다. 이에 따라 `C_Spell.GetSpellDescription`, `C_Spell.GetSpellSubtext`, `C_SpellBook.GetSpellBookItemName`은 첫 요청 시에도 빈 문자열이나 플레이스홀더 텍스트를 반환하지 않습니다.
*   **신규 `C_Spell` API 및 문서 명확화**: 정적 주문 해제 유형(dispel type), 해제 유형 정보, 메커니즘, 최대 오라 중첩 수를 조회하는 API(`C_Spell.GetSpellDispelType`, `C_Spell.GetSpellDispelTypeInfo`, `C_Spell.GetSpellMechanic`, `C_Spell.GetSpellMaxApplications`)가 추가되었습니다. `C_Spell.GetSpellMaxCumulativeAuraApplications` 문서는 이 값이 수정자(modifier)가 반영된 값임을 명확히 하도록 갱신되었습니다. 단, 오염된 호출자가 Secret Value를 전달하는 것은 허용되지 않으며, 유효하지 않은 주문 ID에 대해서는 `nil`(최대 중첩 수는 `0`)을 반환합니다.
*   **`UnitHealPredictionCalculator` 확장**: `GetEffectiveHealth`, `GetEffectiveHealthPercent`, `EvaluateEffectiveHealthPercent`, `GetTotalModifiedMaxHealthPercent` 메서드가 추가되었으며, 예측 값 테이블(predicted values table)에 `totalModifiedMaxHealthPercent` 필드가 추가되고 수신 치유(incoming heals) 및 흡수량(absorbs)의 초과분(overflow)이 노출되었습니다.
*   **자원 소모 예측 API**: 플레이어, 소환수(pet), 탈것(vehicle) 유닛 토큰의 예측 자원 소모량을 계산하는 `UnitPredictedPowerCost`와 `UnitPowerAfterPredictedCost`가 추가되었습니다. 시전이나 자원이 비밀 상태인 경우 결과 역시 Secret Value가 될 수 있습니다.
*   **커스텀 오라 컨테이너 및 버튼 최적화**: 커스텀 오라 컨테이너는 초기화 콜백(initializer callbacks) 실행 중 오라 버튼 업데이트 처리를 억제하며, `hideOnPartyFrames` 후보 필터(Build 71330)가 추가되었습니다. 커스텀 오라 버튼은 인바운드 옵션 테이블의 2차 깊은 복사(deep copy)를 수행하지 않아 `ColorMixin` 객체 맵이 포함된 옵션에서 유리하며, Build 71330에서는 인바운드 인자에 대한 `securecopy` 깊은 복사도 제거되어 초기화 성능이 향상되었습니다.
*   **쿨다운 뷰어 및 버프 경고 변경**: `C_CooldownViewer.SetLayoutData`는 이제 UI 리로드 없이 쿨다운 매니저를 즉시 다시 로드합니다(단, 사용자 애드온의 경우 전투 중 사용이 제한됨). 또한 전역 변수 `BUFF_WARNING_TIME`이 제거되고, 버프 아이콘이 깜빡이며 사라지기 시작하는 잔여 시간(초)을 제어하는 `buffWarningTime` CVar(기본값 `31.000000`, Account 범위)가 추가되었습니다.

### 3.4 UI 위젯, 설정 패널, 애드온 통신 및 소환수 태세

입력 위젯의 읽기 전용 상태 제어, 프레임 생성 시점 버그, 크로스 클라이언트 애드온 통신 지원, 그리고 Build 71509의 소환수(Pet) 태세 API 변경이 포함됩니다.

*   **`EditBox` 읽기 전용 지원**: `EditBox:SetReadOnly`와 `EditBox:IsReadOnly` 메서드 및 XML 속성 `readonly`(기본값 `false`)가 추가되었습니다. 읽기 전용 `EditBox`는 타이핑, 잘라내기, 붙여넣기, 삭제를 차단하지만 텍스트 선택, 복사, `EditBox:SetText` 호출은 허용합니다.
*   **프레임 생성 및 설정 패널 오염 수정**: `CreateFrameWithOptions`에 `hidden` 옵션을 주어 프레임을 생성할 때 자식 프레임의 `OnShow` 스크립트가 생성 도중 실행되던 버그가 수정되었습니다. `securecallfunction` 반환 후 코드가 오염되던 버그와, 커스텀 설정·검색 태그·초기화기를 등록하는 애드온이 설정(Settings) 패널을 오염시켜 전투 중 단축키 변경 등 보호된 동작을 차단하던 버그도 함께 수정되었습니다.
*   **애드온 통신(`C_ChatInfo`) 확장**: `C_ChatInfo.SendAddonMessage`를 `SAY` 및 `YELL` 채널로 전송하는 기능이 WoW Forever를 포함한 모든 클라이언트 버전에서 지원되며, 개행 문자가 포함된 애드온 언어 메시지가 잘리던 버그가 수정되었습니다. 특정 채팅 유형에서 애드온 메시지 전송이 가능한지 확인하려면 신규 API `C_ChatInfo.IsSendableAddonMessageType`을 사용할 수 있습니다(예: Classic의 `CHANNEL`에서는 `false` 반환).
*   **소환수 태세 API 및 슬래시 명령어 변경 (Build 71509)**: Mainline(본섭)에서 `PetDefensiveMode`가 제거되었으며, 대신 `PetDefensiveAssistMode`를 사용해야 합니다. 또한 공격적 태세(aggressive mode) 지원 여부를 확인하는 `C_PetInfo.IsPetAggressiveAvailable()` API가 추가되었고, `/petdefensive` 및 `/petaggressive` 슬래시 명령어가 수정되었습니다.

---

## 4. 통합 API 변경 목록 (12.1.7 Build 71263 → 12.2.0 Build 71509)

아래 목록은 Warcraft Wiki의 통합 디프 기준(2026-12-15, `12.1.7 (71263)` → `PTR 12.2.0 (71509)`)으로 집계된 전체 심볼 변경 내역입니다. 코딩 AI가 존재하지 않는 함수를 호출하거나 제거된 이벤트/CVar를 참조하지 않도록 카테고리별 전체 목록을 제공합니다.

### 4.1 Global API (추가 95 / 제거 16)

패치 12.2.0에서는 하우징(Housing), 훈련장(Training Room), 신화+(Mythic+), PvP 시즌 여정, 게임 규칙, 이름 마스킹, 소환수 정보, 보안 유틸리티 관련 전역 API가 대거 추가되었으며, 구형 Battle.net, 하우징 그리드/외부 문 호버 API, `PetDefensiveMode`가 제거되었습니다.

#### 추가된 Global API (95개)

새로 추가된 API에는 신규 시스템 네임스페이스(`C_HousingShowcase`, `C_TrainingRoom`, `C_HousingGuestbook` 등)와 보안 관련 유틸리티(`hassecrettag`, `secretwrapwithtag`, `secureget`)가 포함됩니다.

*   **Battle.net, Chat, GameRules, NameUtil, Pet, Player & Security**: `C_BattleNet.IsSelf`, `C_BattleNet.SendBattleTagFriendInviteToRecentAlly`, `C_ChatInfo.IsSendableAddonMessageType`, `C_GameRules.IsHonorSystemEnabled`, `C_NameUtil.GetMaskedNameNumber`, `C_PetInfo.IsPetAggressiveAvailable`, `C_PlayerInfo.IsUnitSelfFound`, `C_ScriptErrors.Add`, `C_VoiceChat.IsTranscriptionAvailableAndEnabled`, `C_VoiceChat.ShouldShowVoiceTranscriptionFrame`, `hassecrettag`, `secretwrapwithtag`, `secureget`
*   **Spell, Unit, Item, KeyBindings, MultiSelect**: `C_Item.GetItemSetFlags`, `C_KeyBindings.SetOverrideBindingSignal`, `C_MultiSelect.OnMouseDown`, `C_MultiSelect.OnMouseUp`, `C_Spell.GetSpellDispelType`, `C_Spell.GetSpellDispelTypeInfo`, `C_Spell.GetSpellMaxApplications`, `C_Spell.GetSpellMechanic`, `GetNumBossTokens`, `UnitPowerAfterPredictedCost`, `UnitPredictedPowerCost`
*   **Mythic+, PvP, Season**: `C_MythicPlus.GetEstimatedPercentile`, `C_MythicPlus.GetEstimatedRatingThresholds`, `C_MythicPlus.GetSeasonRatingAchievements`, `C_MythicPlus.GetSeasonRatingRewards`, `C_PvP.GetCurrentPVPSeasonJourneyFactionID`, `C_PvP.IsFactionForAnyPVPSeasonJourney`, `C_PvP.IsFactionForCurrentPVPSeasonJourney`, `C_SeasonInfo.SeasonUsesPrimaryAffixScoring`
*   **Training Room (`C_TrainingRoom`)**: `C_TrainingRoom.CanControlTrainingRoomEncounter`, `C_TrainingRoom.EndTrainingRoomEncounter`, `C_TrainingRoom.GetTrainingRoomEncounterTimeRemaining`, `C_TrainingRoom.GetTrainingRoomItemLevel`, `C_TrainingRoom.GetTrainingRoomItemLevelRange`, `C_TrainingRoom.GetTrainingRoomSettings`, `C_TrainingRoom.GrantTrainingRoomClassBuffs`, `C_TrainingRoom.IsInTrainingRoom`, `C_TrainingRoom.ResetTrainingRoomCooldowns`, `C_TrainingRoom.SetTrainingRoomItemLevel`, `C_TrainingRoom.SetTrainingRoomSettings`, `C_TrainingRoom.StartTrainingRoomEncounter`
*   **Housing — 일반, 카탈로그, 장식(`C_Housing*`)**: `C_Housing.IsVisitCodeValid`, `C_Housing.RequestNewVisitCode`, `C_Housing.RequestVisitCodeInfo`, `C_Housing.VisitVisitCode`, `C_HousingBasicMode.IsAnythingSelected`, `C_HousingCatalog.GetBuyFromUIInfoForDecor`, `C_HousingCatalog.PurchaseDecor`, `C_HousingDecor.CanCopyTargetDecor`, `C_HousingDecor.CanSelectionBeGrouped`, `C_HousingDecor.CopyTargetDecor`, `C_HousingDecor.GetAllHoveredDecorGUIDs`, `C_HousingDecor.GetAllSelectedDecorGUIDs`, `C_HousingDecor.GetCopiedDecorDyeItems`, `C_HousingDecor.GetPlacedListInfoForDecor`, `C_HousingDecor.HasCopiedDecor`, `C_HousingDecor.IsDecorCopyPasteAvailable`, `C_HousingDecor.IsDecorGroupingAvailable`, `C_HousingDecor.IsDecorMultiselectAvailable`, `C_HousingDecor.IsGridEnabled`, `C_HousingDecor.IsGridSnapEnabled`, `C_HousingDecor.IsSelectionGrouped`, `C_HousingDecor.PasteCopiedDecor`, `C_HousingDecor.SetGridEnabled`, `C_HousingDecor.SetGridSnapEnabled`, `C_HousingDecor.ToggleGroupSelectedDecor`, `C_HousingDecor.UngroupDecor`, `C_HousingExpertMode.IsAnythingSelected`
*   **Housing — 방명록, 쇼케이스, 이웃 이니셔티브**: `C_HousingGuestbook.DeleteFromGuestbook`, `C_HousingGuestbook.GetGuestbookAvailability`, `C_HousingGuestbook.RequestGuestbookEntries`, `C_HousingGuestbook.SignGuestbook`, `C_HousingShowcase.ClaimShowcaseRewards`, `C_HousingShowcase.ConfirmPendingVote`, `C_HousingShowcase.DeletePlayerShowcaseSubmission`, `C_HousingShowcase.GetAllShowcaseNeighborhoods`, `C_HousingShowcase.GetAllShowcaseStyleTags`, `C_HousingShowcase.GetShowcaseEventTimeLeftSeconds`, `C_HousingShowcase.GetShowcaseInfo`, `C_HousingShowcase.LeaveShowcase`, `C_HousingShowcase.RequestActiveShowcaseEvents`, `C_HousingShowcase.RequestCheckShowcaseRewards`, `C_HousingShowcase.RequestPlayerShowcaseSubmission`, `C_HousingShowcase.RequestShowcaseEntries`, `C_HousingShowcase.RequestTestShowcaseEntries`, `C_HousingShowcase.ResetShowcaseData`, `C_HousingShowcase.SetShowcaseFilters`, `C_HousingShowcase.SubmitToShowcase`, `C_HousingShowcase.VisitShowcaseEntry`, `C_NeighborhoodInitiative.GetNeighborhoodInitiativeInfoByGUID`, `C_NeighborhoodInitiative.HouseHasRewards`, `C_NeighborhoodInitiative.IsActiveNeighborhood`

#### 제거된 Global API (16개)

제거된 API 중 `BNIsSelf`는 `C_BattleNet.IsSelf`로, `PetDefensiveMode`는 `PetDefensiveAssistMode`로 대체되었으며, 하우징 모드별 그리드/외부 문 호버 API가 정리되었습니다. 이와 별도로 블루 포스트에서 언급된 전역 상수 `BUFF_WARNING_TIME`도 제거되었습니다.

*   `BNIsSelf`
*   `C_Bank.ShouldUsePlayerBagsInBank`
*   `C_BattleNet.BNCheckBattleTagInviteToRecentAlly`
*   `C_BattleNet.SetCustomMessage`
*   `C_HousingBasicMode.IsGridSnapEnabled`
*   `C_HousingBasicMode.IsGridVisible`
*   `C_HousingBasicMode.SetGridSnapEnabled`
*   `C_HousingBasicMode.SetGridVisible`
*   `C_HousingCustomizeMode.IsHouseExteriorDoorHovered`
*   `C_HousingDecor.IsGridVisible`
*   `C_HousingDecor.IsHouseExteriorDoorHovered`
*   `C_HousingDecor.SetGridVisible`
*   `C_HousingExpertMode.IsGridVisible`
*   `C_HousingExpertMode.SetGridVisible`
*   `C_PvP.GetPVPSeasonRewardAchievementID`
*   `PetDefensiveMode`

---

### 4.2 FrameXML (추가 55 / 제거 18)

Blizzard 기본 UI(FrameXML) 유틸리티와 글로벌 헬퍼 함수들에서 계정 상점, 하우징, 친구 목록, 게임패드, 드레싱룸/수집품, 벤치마크 관련 함수들이 추가·교체되었습니다.

#### 추가된 FrameXML 심볼 (55개)

*   **`AccountStoreUtil`**: `AccountStoreUtil.AddCurrencyTotalTooltip`, `AccountStoreUtil.CloseStaticPopups`, `AccountStoreUtil.FormatCurrencyDisplay`, `AccountStoreUtil.FormatCurrencyDisplayWithWarning`, `AccountStoreUtil.IsCurrencyAtWarningThreshold`, `AccountStoreUtil.SetAccountStoreShown`, `AccountStoreUtil.ShowDisabledItemInfoTooltip`, `AccountStoreUtil.ToggleAccountStore`
*   **`Blizzard_HousingCatalogUtil` & `HousingFramesUtil`**: `Blizzard_HousingCatalogUtil.FormatBuyFromUIPrice`, `Blizzard_HousingCatalogUtil.ShowBuyFromUICurrencyTooltip`, `HousingFramesUtil.CopyTargetDecor`, `HousingFramesUtil.MakeDecorItemCountString`, `HousingFramesUtil.PasteCopiedDecor`, `HousingFramesUtil.SetGridEnabled`, `HousingFramesUtil.ShouldShowAdvancedTooltips`, `HousingFramesUtil.ToggleAdvancedTooltips`, `HousingFramesUtil.ToggleGroupSelectedDecor`
*   **`FriendsListUtil`**: `FriendsListUtil.BuildCharacterRuleSetOrServerAndLocationDisplayText`, `FriendsListUtil.BuildCharacterRuleSetOrServerDisplayText`, `FriendsListUtil.GetLocalizedFactionName`, `FriendsListUtil.HasCharacterRuleSet`, `FriendsListUtil.HasCharacterRuleSetOrServerToDisplay`, `FriendsListUtil.ShouldShowCharacterServer`
*   **`RenownRewardUtil` & `CooldownViewer` & `Settings` & `BenchmarkUtil`**: `BenchmarkUtil.RunBenchmarkWithWarmup`, `CooldownViewerDraggedItem_SetGamepadAnchor`, `CooldownViewerUtil.GetFirstItemInPool`, `CreateSettingsCheckboxCompositeData`, `RenownRewardUtil.CanPreviewRenownRewardInDressingRoom`, `RenownRewardUtil.PreviewRenownRewardInDressingRoom`, `RenownRewardUtil.UpdateDressingRoomPreviewCursor`, `SettingsBindingGroupUtil.Create`, `ToggleEncounterJournalToJourney`
*   **기타 FrameXML 글로벌 및 유틸리티**: `AddFavoriteButton`, `AddShowAvailableButton`, `AddViewAppearanceButton`, `BossFrameUtil.UseLegacyBossFrames`, `CollectionsJournal_UpdateTabPosition`, `CommentatorUtil.IsWinnerTied`, `ConquestFrame_UpdateJoinButtonVisibility`, `DressUpItemLocationValid`, `DumpGamepadInputStackToClipboard`, `DumpGamepadInputStackToPrint`, `EncounterJournal_GetDisplayedJourneyFactionID`, `GetBaseMetaKey`, `GetTimeSinceLastQuestProgress`, `InputDeviceIconSet_Shapes_SetBackIcons`, `InputScrollFrame_OnSizeChanged`, `IsStringAHexColorCode`, `ItemButtonGamepadUtil.CreatePromptedBindings`, `OpenDressingRoom`, `PVPQueueFrame_GetSeasonJourneyRewardDisplays`, `QuestFrameDetailPanel_OnFadingEnded`, `RegionUtil.GetDisplayName`, `TrainingRoom_LoadUI`, `WarbandSceneCollection_WarbandScenesAvailable`

#### 제거된 FrameXML 심볼 (18개)

`AddLuaErrorHandler`가 제거되어 `ScriptErrorsEventFrame` 기반으로 대체되었고, 구형 휘장(Tabard) 프레임 및 명령줄 유틸리티·게임패드 바인딩 덤프 함수들이 제거되었습니다.

*   `AddLuaErrorHandler`
*   `BNet_GetBroadcastTextSelf`
*   `CheckDisabledHelper`
*   `CommandLineUtil.BinaryInsert`
*   `CommandLineUtil.ScoreStrings`
*   `DumpGamepadBindingsToClipboard`
*   `DumpGamepadBindingsToWindow`
*   `FriendsListUtil.BuildTooltipBroadcastText`
*   `HouseEditorFrame_GetFrame`
*   `HouseEditorFrame_IsShown`
*   `HousingFramesUtil.SetGridVisible`
*   `QuestFrame_ActivateRewardsCursor`
*   `TabardCustomization_Left`
*   `TabardCustomization_Right`
*   `TabardFrame_OnEvent`
*   `TabardFrame_OnLoad`
*   `TabardFrame_UpdateButtons`
*   `TabardFrame_UpdateTextures`

---

### 4.3 ScriptObjects (추가 7 / 제거 0)

Build 71509 통합 디프부터 `ScriptObjects` 카테고리가 별도로 분리되어 집계되었습니다. 하우징 카탈로그 검색기(`HousingCatalogSearcher`)의 UI 구매 필터 메서드 3종과 치유량 예측기(`UnitHealPredictionCalculator`)의 유효 생명력 관련 메서드 4종이 추가되었습니다.

| 구분 | ScriptObject 메서드 | 설명 / 비고 |
| :--- | :--- | :--- |
| **Added** | `HousingCatalogSearcher:IsBuyFromUIOnlyActive` | UI에서 직접 구매 가능 항목만 필터링하는 옵션 활성 여부 조회 |
| **Added** | `HousingCatalogSearcher:SetBuyFromUIOnly` | UI에서 직접 구매 가능 항목만 필터링하는 옵션 설정 |
| **Added** | `HousingCatalogSearcher:ToggleBuyFromUIOnly` | UI에서 직접 구매 가능 항목만 필터링하는 옵션 토글 |
| **Added** | `UnitHealPredictionCalculator:EvaluateEffectiveHealthPercent` | 유효 생명력 백분율 평가 |
| **Added** | `UnitHealPredictionCalculator:GetEffectiveHealth` | 유효 생명력 조회 |
| **Added** | `UnitHealPredictionCalculator:GetEffectiveHealthPercent` | 유효 생명력 백분율 조회 |
| **Added** | `UnitHealPredictionCalculator:GetTotalModifiedMaxHealthPercent` | 총 수정된 최대 생명력 백분율 조회 |

---

### 4.4 Widgets (추가 6 / 제거 1)

위젯 메서드에서는 `GetWindow`가 `Frame`에서 상위 객체인 `ScriptRegion`으로 이동했고, 텍스처 슬라이스 축소 모드 및 `EditBox` 읽기 전용 메서드가 추가되었습니다.

| 구분 | 위젯 메서드 | 설명 / 비고 |
| :--- | :--- | :--- |
| **Added** | `ScriptRegion:GetWindow` | 기존 `Frame:GetWindow`에서 `ScriptRegion`으로 상향 이동 |
| **Added** | `ScriptRegion:Signal` | 신규 `ScriptRegion` 메서드 |
| **Added** | `TextureBase:GetTextureSliceShrinkMode` | 텍스처 9-slice 축소 모드 조회 |
| **Added** | `TextureBase:SetTextureSliceShrinkMode` | 텍스처 9-slice 축소 모드 설정 |
| **Added** | `EditBox:IsReadOnly` | 읽기 전용 여부 조회 |
| **Added** | `EditBox:SetReadOnly` | 읽기 전용 모드 설정 (XML `readonly` 속성 지원) |
| **Removed** | `Frame:GetWindow` | `ScriptRegion:GetWindow`로 대체 |

---

### 4.5 Events (추가 36 / 제거 5)

하우징 UI 구매 응답·다중 선택·붙여넣기 성공/실패·쇼케이스·방명록·데코 조작, 다중 선택 타겟 변경, 훈련장 진입/퇴장, `SCRIPT_ERROR`, 쿨다운 뷰어 데이터 저장 이벤트가 추가되었으며, Battle.net 커스텀 메시지 및 `LUA_WARNING` 등 5개 이벤트가 제거되었습니다.

#### 추가된 Events (36개)

소스 원문상 쇼케이스 관련 이벤트 3종(`ON_PLAYER_SHOWCASE_SUBMISSION_RECIEVED`, `ON_SHOWCASE_ENTRIES_RECIEVED`, `ON_SHOWCASE_EVENTS_RECIEVED`)은 `..._RECIEVED` 철자로 표기되어 있으므로 이벤트 등록 시 정확한 문자열 일치가 필요합니다.

*   **시스템, 오류, 쿨다운, 다중 선택, 훈련장, 신화+**: `ACCOUNT_USING_SD_MODELS_CHANGED`, `COOLDOWN_VIEWER_DATA_SAVED`, `ENTERED_TRAINING_ROOM`, `EXITED_TRAINING_ROOM`, `EXPERIENCE_PRESET_ACCOUNT_DATA_CHANGED`, `MULTI_SELECT_DRAG_STATUS_CHANGED`, `MULTI_SELECT_TARGET_ADDED`, `MULTI_SELECT_TARGET_REMOVED`, `MYTHIC_PLUS_RATING_REWARD_INFO_UPDATED`, `SCRIPT_ERROR`
*   **하우징 구매, 데코, 다중 선택, 방명록, 방문 코드**: `HOUSING_BUY_FROM_UI_RESPONSE`, `HOUSING_CURRENT_ROOM_CHANGED`, `HOUSING_DECOR_COPY_PASTE_AVAILABILITY_CHANGED`, `HOUSING_DECOR_COPY_RESPONSE`, `HOUSING_DECOR_GRID_STATUS_CHANGED`, `HOUSING_DECOR_GROUP_IDS_UPDATED`, `HOUSING_DECOR_GROUP_TOGGLED`, `HOUSING_DECOR_GROUPING_AVAILABILITY_CHANGED`, `HOUSING_DECOR_MULTISELECT_ADDED`, `HOUSING_DECOR_MULTISELECT_AVAILABILITY_CHANGED`, `HOUSING_DECOR_MULTISELECT_RELEASED`, `HOUSING_DECOR_MULTISELECT_REMOVED`, `HOUSING_DECOR_PASTE_FAILURE`, `HOUSING_DECOR_PASTE_SUCCESS`, `HOUSING_DECOR_ROOM_CHANGED`, `HOUSING_NEW_MULTISELECTED_DECOR_PLACE_COMPLETE`, `ON_GUESTBOOK_ENTRIES_RETRIEVED`, `VISIT_CODE_GENERATED`, `VISIT_CODE_INFO_RECEIVED`
*   **하우징 쇼케이스**: `ON_PLAYER_SHOWCASE_SUBMISSION_RECIEVED`, `ON_SHOWCASE_ENTRIES_RECIEVED`, `ON_SHOWCASE_EVENTS_RECIEVED`, `ON_SHOWCASE_REWARDS_UPDATED`, `SHOWCASE_DELETE_RESPONSE`, `SHOWCASE_SHOW_PENDING_VOTE_DIALOG`, `SHOWCASE_SUBMIT_RESPONSE`

#### 제거된 Events (5개)

*   `BN_CUSTOM_MESSAGE_CHANGED`
*   `BN_CUSTOM_MESSAGE_LOADED`
*   `HOUSING_DECOR_GRID_VISIBILITY_STATUS_CHANGED`
*   `LUA_WARNING`
*   `SETTINGS_HEADER_TEXT_UPDATE`

---

### 4.6 CVars (추가 19 / 제거 7)

콘솔 변수(CVar)는 버프 경고 시간, 게임패드 터치패드 커서/탭 제어 7종, 하드코어 사망 알림 스로틀링, 하우징 편집, 오류 지연, 스트리머 모드 채팅 유지, 레거시 보스 프레임 옵션을 제어하는 19개가 추가되었고, 조명·그리드·경고·스트리머 도킹 채팅 등 7개가 제거되었습니다.

#### 추가된 CVars (19개)

| CVar 이름 | 카테고리 | 기본값 | Scope | 설명 |
| :--- | :--- | :--- | :--- | :--- |
| `buffWarningTime` | Game | `31.000000` | Account | 잔여 시간이 이 값(초) 미만인 버프에 경고 깜빡임 표시 (전역 `BUFF_WARNING_TIME` 대체) |
| `GamePadTouchCursorAccel` | - | `1.000000` | - | 터치패드 제어 시 커서 가속도 |
| `GamePadTouchCursorMoveThreshold` | - | `0.060000` | - | 터치패드가 커서를 이동하기 전 변화 임계값 (값이 클수록 탭하기 쉬움) |
| `GamePadTouchCursorSpeed` | - | `1.000000` | - | 터치패드 제어 시 커서 속도 |
| `GamePadTouchTapButtons` | - | `0` | - | 터치 탭으로 TouchPad 버튼 누르기 활성화 여부 |
| `GamePadTouchTapMaxMs` | - | `350` | - | 터치가 탭/클릭으로 등록되기 위한 최대 시간(ms) |
| `GamePadTouchTapOnlyClick` | - | `1` | - | 탭을 커서 클릭에만 사용하고 탭 누르기에는 사용하지 않음 |
| `GamePadTouchTapRightClick` | - | `0` | - | 커서 클릭 시 탭을 좌클릭 대신 우클릭으로 처리 |
| `hardcoreDeathAlertThrottleCount` | Game | `20` | Account | 스로틀링 시 `replenishTime`당 최대 하드코어 사망 알림 수 (최소 1) |
| `hardcoreDeathAlertThrottleEnabled` | Game | `0` | Account | 하드코어 사망 알림 스로틀링 여부 (파티/공격대/길드/같은 샤드/60레벨 플레이어는 제외) |
| `hardcoreDeathAlertThrottleReplenishTimeSeconds` | Game | `60` | Account | 남은 하드코어 사망 알림 횟수가 완전히 충전되는 시간(초, 최소 1) |
| `housingAdvancedTooltips` | Game | `0` | Account | 활성화 시 하우징 내 특정 오브젝트 호버 시 항상 추가 툴팁 정보 표시 |
| `housingDecorDyeCopyConfirmationEnabled` | Game | `1` | Account | 염색된 장식 복사 시 확인 대화상자 활성화 여부 |
| `housingDecorDyeCopyConfirmationShown` | - | `0` | - | 현재 세션에서 염색된 장식 복사 확인 대화상자가 표시되었는지 여부 |
| `housingDecorGridEnabled` | Game | `1` | Account | 장식 편집 모드에서 그리드 활성화 여부 |
| `scriptErrorsDeferredInCombat` | Game | `1` | Account | 플레이어가 전투에서 벗어날 때까지 Lua 오류 표시를 지연할지 여부 |
| `streamerModeChatUnchanged` | - | `0` | - | 스트리머 모드에서 채팅 창을 변경하지 않고(마스킹하지 않고) 유지할지 여부 |
| `useLegacyBossFrames` | Game | `1` | - | `CompactUnitFrame` 기반 보스 프레임 대신 레거시 보스 대상 프레임 사용 여부 |
| `winePlatformTTSVersion` | Game | - | - | TTS 프로브가 `winePlatformTTS`를 설정한 Wine 버전 |

#### 제거된 CVars (7개)

| CVar 이름 | 카테고리 | 이전 기본값 | Scope | 설명 |
| :--- | :--- | :--- | :--- | :--- |
| `graphicsLightMode` | - | `2` | - | 그래픽 조명 모드 |
| `housingDecorGridVisible` | Game | `1` | Account | 장식 편집 모드에서 그리드 표시 여부 |
| `overrideArchive` | - | `0` | - | 클라이언트가 대체 데이터를 로드할지 여부 |
| `raidGraphicsLightMode` | - | `2` | - | 공격대 그래픽 조명 모드 |
| `scriptWarnings` | Debug | `0` | Account | UI가 Lua 경고를 표시할지 여부 |
| `showToastBroadcast` | Game | `0` | Account | 브로드캐스트에 대한 Battle.net 메시지 표시 여부 |
| `streamerModeDockedChat` | - | `0` | - | 스트리머 모드 기능이 도킹된 채팅 창에 영향을 줄지 여부 |
