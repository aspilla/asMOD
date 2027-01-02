# Change Logs

https://github.com/aspilla/asmod/blob/main/ChangeLogs.md

## 270102 Update

### asSkyRide
- Improved Skyriding detection using `C_PlayerInfo.GetGlidingInfo()` and gliding/mount events so the bar only appears while actually mounted on Skyriding (fixes false display during dungeon floating/flying mechanics and steady flight).
- Replaced always-running background tickers with a single ticker that runs only while Skyriding is active, and avoided redundant charge bar resets when max charges have not changed.

## 261230 Update

### Patch 12.2.0 Support
- **asCastingAlert**: Disabled the addon in 12.2.0+ because player spell-target detection (`UnitIsUnit` on compound tokens) can no longer be evaluated via `EvaluateColorValueFromBoolean`. Updated cooldown desaturation to use `cd.isActive` / `cd.isOnGCD`.
- **asNamePlates, asDBMCastingAlert, asTargetCastBar**: Disabled targeted-by-enemy indicator (`targetedindi`) updates in 12.2.0+ to avoid `SecretCapability` errors and reduce CPU usage.
- **asInterruptHelper**: Updated cooldown icon desaturation to use `cd.isActive` / `cd.isOnGCD` instead of passing a scalar curve result to `SetAlpha`.
- **asFirestarter**: Switched target health alpha curve from `CreateCurve` to `CreateColorCurve` (`:GetRGBA()`) to satisfy the `Color` capability requirement of `SetAlpha`.
- **asReady**: Switched interrupted spell icon lookup from `C_Spell.GetSpellInfo` to `C_Spell.GetSpellTexture` so secret spell IDs carry the `Asset` capability for `SetTexture`.
- **asInformation**: In 12.2.0+, kept primary stat (`UnitStat`) bar updates safe when secret while allowing secondary stat bars (Crit/Haste/Mastery/Versatility) to update normally.
- **asPowerBar**: Re-enabled charge-based spell bars (`GetSpellCharges`) in 12.2.0+ while keeping Vengeance Demon Hunter Soul Cleave (`228477`, `GetSpellCastCount`) disabled.
- **asCombatInfo**: Restored full functionality in 12.2.0+ following Blizzard's removal of `CooldownViewer` XML access restrictions.

## 261229 Update

### asFixCombatText
- Added display support for `ABSORB`, `BLOCK`, and `RESIST` events using default UI localized labels (`-<amount> - <label>`).
- Changed frame strata to `LOW`.

## 261228 Update

### asFixCombatText
- Rebuilt for Midnight (12.1.7 / 12.2.0) as an event-based (`UNIT_COMBAT`) addon without hooking the default Blizzard Combat Text UI.
- Uses WoW native `AnimationGroup` (zero `OnUpdate` overhead) with upward scrolling, anti-overlap spacing, and a fixed pool of up to 10 texts.
- Added `ShowHeal` option (default: Off), font/size/scroll height/number abbreviation options, `/asConfig` positioning, and a startup notice when default Floating Combat Text is enabled.

## 261227 Update

### asUnitFrame
- Fixed a Lua error caused by comparing secret `UnitPowerMax` values when displaying the vehicle unit (`playerpet`) on the player frame.

## 261225 Update

### asPremadeGroupsFilter
- Fixed a Lua error when a group member's specialization or role information is missing (`nil`) in Raid/Dungeon Finder.

## 261219 Update

### asCooldownButton
- Changed the Defensive Spell List (`ACDB_Spelllist`) to be managed separately per specialization.

## 261217 Update

### asCastBar, asTargetCastBar, asUnitFrame, asDBMCastingAlert
- Updated cast bars to display the spell's `displayName` instead of `name` when casting or channeling.

## 261209 Update

### asCooldownPulse
- Changed the `Include flyout spells` option to apply immediately without requiring a UI reload.

### asInformation
- Improved stat bars to automatically scale the maximum value when a stat's base value exceeds 100 (e.g., Mastery over 100%).

## 261207 Update

### asCooldownPulse
- Fixed an issue where flyout spells (e.g., Skyriding spells) were displayed after Patch 12.1.7, and added a new `Include flyout spells` option (Default: Off).

## 261205 Update

### asCooldownButton, asNextSkill, asCombatInfo
- Code optimization

## 261203 Update

### asCooldownButton

- Display ability keybinds

### asCombatInfo, asNextSkill

- Fixed an issue where keybind changes were not updating properly

### asMOD

- Updated for Patch 12.1.7

## 261129 Update

- 12.1.7 support

## 261125 Update

### asCooldownPulse

- Bugfix

## 261124 Update

### asCooldownButton (New Addon)

- Separated trinket, defensive cooldown, and potion buttons out from `asCooldownPulse`.

### asCooldownPulse (New Feature)

- Separated trinket, defensive cooldown, and potion buttons into `asCooldownButton`.
- **Per-Specialization Blacklist Management:** Allows you to individually manage spell/item blacklists per specialization (Spec). Unchecking an item excludes it from alerts, and when the `Use Blacklist` option is enabled, the minimum cooldown duration setting is ignored so only non-blacklisted abilities trigger alerts.
  ![asCooldownPulse](https://media.forgecdn.net/attachments/2267/597/ascooldownblacklist-jpg.jpg)

### asMOD

- support 12.1.7

## 261120 Update

### asCastBar, asDBMCastingAlert, asTargetCastBar, asUnitFrame, asReady

- Bug Fix : Fixed an issue where the cast bar was not properly centered.

### asReady, asDBMCastingAlert

- Settings and frame positions will be reset due to frame repositioning changes.

## 261119 Update

### asCastBar, asDBMCastingAlert, asTargetCastBar, asUnitFrame

- Bug Fix : Fixed an issue where the cast bar was not properly centered.

## 261110 Update

### asCastingAlert

- Bugfix : Fixing error when turn off `vanish cooldown`

### asInterruptHelper

- Improving code

## 261109 Update

### asCastingAlert (New Function)

![asCastingAlert](https://media.forgecdn.net/attachments/2172/855/ascastingalert-jpg.jpg)

- Displays remaining cooldowns for vanish/fade utilities on the right side.
- Mage (`Invisibility`, `Greater Invisibility`), Hunter (`Feign Death`), Rogue (`Vanish`), Night Elf (`Shadowmeld`), Warrior (`Spell Reflection` — cannot distinguish whether it reflects magic).

### asCastingAlert, asInterruptHelper

- Bug Fix: Fixed an issue where the cooldown shadow animation/overlay was inverted.

### asMOD

- Support 12.1.7

## 261104 Update

### asCooldownPulse

- **Bug Fix:** Fixed an issue where the cooldown alert button could not be moved using `/asconfig`.

## 261031 Update

### asReady

- **Bug Fix:** Resolved an issue where cast bar icons would occasionally display as a black square.

## 261030 Update

### asCooldownPulse (New option)

- `Scale animation for alert button` (Default: On)

### asUnitFrame (New option)

- `Show aggro status` (Default: On)
- `Show type of creature` (Default Off)
- `Show elite class of mob/leader of party` (Default On)
- `Show role of players` (Default On)
- `Show combat/resting status` (Default On)

### asCastBar, asTargetCastBar, asDBMCastingAlert, asUnitFrame

- **Bug Fix:** Resolved an issue where cast bar icons would occasionally display as a black square.

## 261026 Update

### asPremadeGroupsFilter

- Resolved an issue that caused increasing memory usage over time.

## 261025 Update

### asNamePlates

- Changed the default setting for `Nameplate TopInset` (Nameplate Top Margin) back to World of Warcraft's default setting.
- **Developer Note:** When top-screen UI elements (such as invasion progress bars) appear, setting the inset to `4` can cause nameplates to get hidden. Therefore, the default configuration has been restored to the standard WoW margin.

## 261024 Update

### asUnitFrame

- Adjusted portrait stun debuff display to trigger for shorter cooldowns/durations of 10 seconds or less.

## 261023 Update

### asCastBar, asDBMCastingAlert, asReady, asTargetCastBar, asUnitFrame

- Adjusted cast bar icons to match the design consistency of the bars.

## 261020 Update

### asReady (New Addon)

- Reworked to track party member interrupts, updated with full support for Midnight.

## 261019 Update

### asCombatInfo

- Bugfix : Fixing error when play at level 1

### asStanceAlert

- Bugfix : Fixing error when play druid

## 261018 Update

### asStanceAlert (New Addon)

- Alerts for stealth, stances, and forms.

<iframe width="560" height="315" src="https://www.youtube.com/embed/x9i9i5ReSS8?si=Z7ZflciuIUbOPmhs" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>

#### Text type (Default)

![asStanceAlert](https://media.forgecdn.net/attachments/2070/505/asstancealert-jpg.jpg);

#### Button type (Configuration required)

![asStanceAlert](https://media.forgecdn.net/attachments/2070/506/asstancealert2-jpg.jpg);

#### Features

- **Druid**: Alerts when not in the current specialization's appropriate form.
- **Rogue**: Alerts when in `Stealth`.
- **Warrior**: Alerts when not in the current specialization's appropriate stance.
- **Shadow Priest**: Alerts when not in `Shadowform`.
- **Shaman**: Alerts when in `Ghost Wolf` form.

## 261017 Update

### asNamePlates (New Feature)

- Nameplate Top Inset: Set to `0.04` by default (Default WoW setting is `0.08`; entering `4` sets it to `0.04`, recommended setting is `5` if below max level).
  - **Note:** If you uninstall the addon, reset this value using the following command: `/run SetCVar("nameplateTopInset", "0.08")`

### asGCDBar

- Adjusted bar behavior to properly shrink based on remaining Global Cooldown (GCD) duration as originally intended.

## 261013 Update

### asCastBar, asTargetCastBar, asDBMCastingAlert, asUnitFrame

- Improved bar animations for smoother progress visual updates.
- Updated channeled cast bar colors to better match the default UI style.
- Changed setting behavior: closing the options window will now automatically `/reload` the UI to apply changes.

## 261012 update

### asCompactRaidBuff

- Bugfix : Fix an issue that HOT buff coloring is not working.

## 261011 update

- 12.1.5 Toc and API update

## 261005 Update

### asUnitFrame (New Feature)

- Displays 1 target/focus stun debuff on the portrait frame.
- Support for Patch 12.1.5.

## 261003 Update

### asCooldownPulse

- Fixed an issue where spells set for cooldown completion alerts were not triggering if their cooldown duration was short.

## 260929 Update

### asPowerInfusion (New Addon)

Displays Power Infusion status.

- Note: `Power Infusion` cast by the Priest themselves is also displayed.

![asPowerInfusion](https://media.forgecdn.net/attachments/1987/81/aspowerinfusion-jpg.jpg)

### asPetAlert (New Feature)

- Displays a `Pet Passive` icon in the center of the screen during combat if your pet is not actively attacking.
  - (Note: Requires the `Pet Passive` skill to be placed on your pet action bar to function.)

<iframe width="560" height="315" src="https://www.youtube.com/embed/uwxPIyvxujI?si=EG3pWy8DTC7gTxz6" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>

### asBattleRes

- Bugfix : Resolved an issue where the frame unexpectedly registered mouse clicks.

## 260928 Update

### asCombatInfo

- Bugfix: Fixed an issue that buff bar order changed when aligned options are on.

### asNextSkill

- Bugfix

### asFireStarter

- Add `asFireStarter` to asMOD Suit

## 260927 Update

### asCombatInfo

- Bugfix: Fixed an issue that button order occasionally changed.

## 260926 update

### asSpellRemain (New addon)

Spell Cooldown Remaining Time Tracker

![asSpellRemain](https://media.forgecdn.net/attachments/1974/898/asspellremain-jpg.jpg)

#### Features

- Tracks the remaining cooldown of 1 selected spell when it is on cooldown.

<iframe width="560" height="315" src="https://www.youtube.com/embed/u-HoGuD8Cdw?si=Z5s8PJ8PvEbcUdfm" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>

- Pre-registered movement abilities include:

![asSpellRemain](https://media.forgecdn.net/attachments/1974/899/asspellremain2-jpg.jpg)

## 260923 update

### asPowerBar

- Protection Warrior change : Ignore Pain stack and duration
- Developer Note: Added support because tracking Protection Warrior Ignore Pain stacks was difficult.
  ![asPowerBar](https://media.forgecdn.net/attachments/1967/345/iiei-2026-09-22-222428-png.png)

## 260920 update

### asInformation

- Adjusted bar and text colors to improve readability of percentage values.

## 260915 update

### asPremadeGroupsFilter

- New Feature: Applicant's specialization icons, class color bar.

![asPremadeGroupsFilter_app](https://media.forgecdn.net/attachments/1948/871/aspremadegroupfilter-jpg.jpg)

- Displays applicant specialization icons.
- Displays a small colored bar indicating the applicant's class.
- Option to display specialization icon/class color bar for Tanks (Optional, Default: false).
- Option to display specialization icon/class color bar for Healers (Optional, Default: false).

## 260913 update

### asDebuffFilter

- Improved alignment behavior so debuffs expand properly from the anchor when moving position.
- Changed Private Aura display to OFF by default to prevent redundant overlapping.

### asBuffFilter

- Improved alignment behavior so buffs expand properly from the anchor when moving position.

## 260912 update

### asDotFilter

- Displays all debuffs only when a friendly player is set as Focus.

### asDBMTimer

- Changed the large icon display setting to OFF by default.

1. **Show Large Icon**: Resizable (Default: Off)

### asUnitFrame

- Bug fixes.

### asMOD

- Adjusted Edit Mode Layout: modified Raid Warning position and default UI Boss Frame position.
- Fixed an issue where the Raid Warning position overlapped with the Boss Frame, and repositioned elements to eliminate redundant button information.
- Must be applied using the `/asmod` command.

## 260911 update

### asUnitFrame

- Performance improvements.

### asPowerBar

- [Shadow Priest] Removed Mind Blast cooldown tracking (Removed because Mind Blast is used at 1 charge and procs frequently).

### asFixUnitFrame

- Display class colors for players only

## 260907 update

### asCastBar

- Added and revised options: Added an option for updating every frame, as it may cause stuttering on lower-end PCs.
- Update bar every frame, increases CPU usage (Default: Off, recommended for high-performance PCs).
- Updates per second (Default: 20, active only when the "Update bar every frame" option is disabled).

### asPowerBar

- [Demonology Warlock] Displays Demonic Core stacks on the Imp Counter.
- Developer Note: Demonic Core stacks are important, so the display has been updated to show Demonic Core stacks on the Imp Counter instead.

## 260906 update

### asCastBar

- Added and revised options: Added an option for updating every frame, as it may cause stuttering on lower-end PCs.
- Update bar every frame, increases CPU usage (Default: Off, recommended for high-performance PCs).
- Updates per second (Default: 30, active only when the "Update bar every frame" option is disabled).

### asFixChat

- Reduced potential Taint errors.
- URL conversion no longer functions in whispers.

## 260905 update

### asCooldownPulse

- Changed skill cooldown voice notification to be OFF by default.
- Many users seemed to prefer not having voice notifications enabled by default. It is now OFF by default; if desired, enable the `Play Alert Sound on Skill Cooldown` option.

## 260904 update

### asCastBar

- Modified the bar to render smoothly (Added option).
- Smooth bar, comsume more CPU (Default: On).

### asCooldownPulse

- Added voice notification feature for skill cooldown alerts (Check documentation).
- **Voice Notifications**: Announces spell and item names via TTS voice. If you place a `SpellName.mp3` file inside the `SpellSound` folder in the addon directory and turn off the `Alert spell sound using TTS` option, you can customize sound alerts for specific skills.

## 260902/260903 update

### asCooldownPulse

- Bugfix

## 260901 update

### asCooldownPulse

- Bugfix: Fixed an issue where the cooldown for certain skills was not displayed.

### asBattleRes

- Displays available charges in green at the center, matching other asMOD addons; displays in gray when unavailable.

## 260827 update

### asUnitFrame, asTargetCastBar

- Display interrupter's class color

### asCompactRaidBuff

- Fixed an issue causing minor lag when party members change in Raid Finder.

## 260825 update

### asCompactRaidBuff (New feature)

![asCompactRaidBuff](https://media.forgecdn.net/attachments/1893/698/ascompactraidbuff-jpg.jpg)

- `[Left] Display the remain time of HOT buff` : (Default On)
- `[Color] Change health color when HOT pandemic time` : Red grey color (Default On)
- `[Size] Remain font size` : (Default 12)

<iframe width="560" height="315" src="https://www.youtube.com/embed/wQj2mbgynn4?si=T1uaYFFUNq8XyLrj" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>

## 260824 update

- asUnitFrame, asDebuffFilter, asBuffFilter, asDotFilter: Fixed an issue where debuffs from other players became visible when a mob transitioned from non-attackable to attackable.
- asNamePlates: Bug fix - Improved potential secret value references.

## 260823 update

- asDotFilter: Added options to track custom debuffs, including Hunter's Mark and Fire Mage debuffs.

## 260821 update

- asCooldownPulse : Alert only spells more than 10 seconds cooldown (Configurable)

## 260815_2 update

### asinterrupthelper

- fixed an issue where range and skill cooldowns were not being checked periodically.

## 260815 update

### ascombattimer

- fixed an issue where english options were not displayed.
- added an option to hide the background.

### ascastbar

- fixed an issue where english options were not displayed.

## 260814 update

- Bugfix asCooldownPulse, asFixChat, asInterruptHelper, asNextSkill, asPowerBar, asUnitFrame

## 260813 update

- asDebuffFilter (change private aura position)

## 260812 update

- Bugfix asBloodlustAlert, asBuffFilter, asCastBar, asDBMCastingAlert, asDebuffFilter, asDotFilter, asFixHotkey, asNamePlates, asSpamFilter, asUnitFrame

## 260811 Update (12.1.0, Season 2 Patch Support)

### Caution: This update will not function correctly on Season 1 client. Please download after the weekly maintenance.

### Layout Changes

- Added support for tracking trinkets and racial traits via the new `Cooldown Manager` feature. The number of primary central buttons has been increased from 6 to 8.
- Overall positions for asMOD layouts and addons have been updated.
- Reconfiguring your `Cooldown Manager` settings is highly recommended.

### Addon Settings Reset

- Due to the layout changes, all addon positions have been readjusted.
- If you have custom addon positions or options, you will need to re-adjust them manually.

### Addon Settings Enhanced & Descriptions Added

- Addon settings have been slightly expanded. However, keeping the default settings is strongly recommended.
- As a reminder, `asMOD` is not designed with custom configuration in mind.

### asPowerBar

- Enhanced tracking for essential class buffs/debuffs.
- Removed dependency on `Cooldown Manager`. Buffs/debuffs displayed on asPowerBar can now be safely removed from `Cooldown Manager`.
- Please refer to the manual for detailed instructions.

### asCooldownPulse

- Since trinket, racial trait, and potion cooldowns can now be tracked in `Cooldown Manager`, the previous trinket slots have been reassigned to Class Defensive Cooldowns.
- Trinket and racial tracking features are now OFF by default, but can be re-enabled in the options.
- Known Issue: Cooldown timers for certain skills are currently not displaying properly.

### asDebuffFilter, asUnitFrame

- Bloodlust / Heroism debuffs (Sated, Exhaustion, etc.) will no longer be displayed.

### asDotFilter, asDebuffFilter

- Major debuffs displayed on nameplates are now sorted alphabetically based on priority.

### asCompactRaidBuff

- Added functionality to configure desired buffs via `Cooldown Manager`. Additional setup is required.
- Please refer to the manual for detailed instructions.

### asBloodlustAlert

- Displays the remaining duration of Bloodlust/Heroism debuffs as a gray button.

### asCombatTimer

- Timer now displays down to tenths of a second (0.1s precision).

## 260719 update

### asPowerBar

- Added a new setting to allow turning Off the smooth bar animation.
- Improved combo points to fade out smoothly when they disappear.

### asDBMCastingAlert

- Improved new bars to update immediately when they are created.

## 260717 update

### asCountdown

- Bugfix

## 260715 update

### asInterruptHelper

- Monitors skill cooldowns and suggests alternative skills if the primary skill is currently on cooldown.
- Checks skill availability and displays alerts only when the skill is ready for use.
- Turns the skill icon red when the target is out of range.

### asDBMCastingAlert

- Bug fix

## 260714 update

### asUnitFrame, asCastBar, asDBMCastingAlert, asTargetCastBar

- Improved the responsiveness of the progress bars to quickly and accurately reflect sudden or large value changes.

## 260707 update

### asPremadeGroupFilter (new feature)

![aspremadegroupsfilter_raid](https://media.forgecdn.net/attachments/1777/967/aspremadegroupfilterraid-jpg.jpg)

- displays the count of each class within each role (tank, healer, melee damager, ranged damager) in the group. (for damager, show the total number of players )

## 260706 update

### asTargetCastBar

- Changed the focus target cast bar resizing method from scaling to direct width/height adjustment.
- Changing the scale factor now requires a `/reload`.

## 260702 update

### asCooldownPulse

- Add option for alerting asPowerBar spell (default 0n).
- If spell is overlayed, then alert overlayed spell.

### asDBMCastingAlert

- Performance Optimization

## 260630 update

### asCooldownPulse (New Feature)

- **Skill, Trinket, Potion, and Racial Ability Availability Alerts**: Displays an alert in the center of the screen when a registered skill on `cooldown manager`, an equipped trinket, a primary combat/survival potion, or a racial ability becomes available for use.
- This feature utilizes updated APIs implemented after the Midnight expansion; consequently, skills, which have the Global Cooldown (GCD), may experience slight notification delays.

<iframe width="560" height="315" src="https://www.youtube.com/embed/DDT9QemuJIE?si=OK1inMFZmvS6PdkW" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>

### asUnitFrame, asTargetCastBar, asCastBar

- Performance Optimization

## 260628 update

### asFireStarter

- When the `Scald` talent is selected, it displays the Scorch icon and the target's health percentage if the target is below 30% health.

### asUnitFrame/asNamePlats

- add `Scald` talent.

| Class | Low Health (Dark Purple) | High Health (Dark Blue) |
| ----- | ------------------------ | ----------------------- |
| Mage  | 30% for Scorch/Scald     | 90% for Firestarter     |

### asCountdown

- **Mythic+ Dungeon Start Timer Voice Alert**

### asCombatTimer

- Change default position, considering 30-man raid frame location.

## 260618 update

### asFixChat

- Fixed an issue where special characters such as `+` were being cut off in URLs.

## 260617 update

### asHealthText

- Add option
  Adjustable via **ESC > Options > AddOns > asHealthText**
- `Display Health Decimals` (Default: On)

### asDBMTimer

- Added role icon display.
  ![asDBMTimer](https://media.forgecdn.net/attachments/1738/743/asdbmtimer-jpg.jpg)

5. **Display Role Assignment Icons (Tank, etc.)**: Can be turned Off in the settings.

### asInterruptHelper

- Add Devourer `Void Nova`

## 260615 update

### asPremadeGroupFilter, asCPUProfile, asGCDBar, asInterruptHelper, asRangeDisplay, asTrueGCD, asFixHotkey, asHideActionBars, asHideBagsBar, asMisdirection, asSpamFilter, asFixChat, asActiveAlert, asBuffFilter, asDotFilter

- 12.0.7 Toc update

### asSkyRide

- Bug fix
- Showing `Whirling Surge` cooldown time with 0.1 second resolution.

### asCooldownPulse

- Add Orc warlock racial spell

## 260614 update

### asNamePlates

- Fixed an issue to prevent errors even if color settings are incorrectly configured.

### asUnitFrame

- Adjusted the health percentage to display down to one decimal place.
- Developer Note: Since the default API rounds down percentages, displaying decimal places should help improve accuracy.
- Fixed the raid target icon position on the small health bar when portraits are turned off.
- New Feature: **Changes the health bar background color for low health targets (`ShowLowHealth`)**

| Class               | Low Health (Dark Purple)      | High Health (Dark Blue) |
| ------------------- | ----------------------------- | ----------------------- |
| Hunter              | Kill Shot (Black Arrow) 20%   | Black Arrow 80%         |
| Warrior             | Execute 20% (35% with talent) |                         |
| Mage                | Scorch 30%                    | Firestarter 90%         |
| Priest              | Shadow Word: Death 20%        |                         |
| Death Knight        | Soul Reaper 35%               |                         |
| Destruction Warlock | Shadowburn 20%                |                         |

### asPowerBar

- Druid Updates: Adjusted combo points to only be visible while in Cat Form (Applies to all specializations).

### asHealthText

- Adjusted the health percentage to display down to one decimal place.
- Developer Note: Since the default API rounds down percentages, displaying decimal places should help improve accuracy.

## 260613 update

### asNamePlates

- Added Fire Mage's 90% Firestarter threshold to the "Display Low Health Background Color" feature.

## 260612 update

### asCompactRaidBuff

- Bug Fix: Fixed an issue where buffs were not being tracked properly when there were duplicate healers of the same class in the raid.

### asNamePlates (New Feature)

- **Changes the health bar background color for low health targets (`Display Low Health Background Color`)**
  ![sample](https://media.forgecdn.net/attachments/1729/195/asnameplates_lowcolor-jpg.jpg)

| Class               | Low Health (Dark Purple)                      | High Health (Dark Blue)           |
| ------------------- | --------------------------------------------- | --------------------------------- |
| Hunter              | 20% when Kill Shot (Black Arrow) is available | 80% when Black Arrow is available |
| Warrior             | 20% for Execute (35% with talent)             |                                   |
| Mage                | 30% for Scorch                                |                                   |
| Priest              | 20% for Shadow Word: Death                    |                                   |
| Death Knight        | 35% for Soul Reaper                           |                                   |
| Destruction Warlock | 20% for Shadowburn                            |                                   |

## 260611 update

### asCompactRaidBuff

- Performance improvement

## 260610 update

### asGearScoreLite

- Bug Fix: Fixed a conflict issue with other addons.

> ```lua
> Blizzard_InspectUI/InspectPVPFrame.lua:71: bad argument #1 to 'UnitFactionGroup' (Usage: local factionGroupTag, localized = UnitFactionGroup(unitName [, checkDisplayRace]))
> [string "=[C]"]: in function `UnitFactionGroup'
> [string "@Blizzard_InspectUI/InspectPVPFrame.lua"]:71: in function `InspectPVPFrame_Update'
> [string "@Blizzard_InspectUI/InspectPVPFrame.lua"]:60: in function <Blizzard_InspectUI/InspectPVPFrame.lua:58>
> ```

### asUnitFrame

- Performance improvement

## 260608 update

### asNamePlates

- Performance improvements.
- Bug Fix: Fixed an issue where minor mobs could not be selected when clicked.
- Added a new option

  > `[Feature] Display Combat Colors (If Off, only High aggro/Loss of aggro is displayed)` (Default: Off).

  > (Developer Note: Decided that mob type is more important than changing mob colors during combat.To retain the previous behavior, this option must be turned On).

#### New Addon: asCountdown

- Countdown Voice Alerts.
  > [Link](https://www.curseforge.com/wow/addons/ascountdown)

## 260605 update

### asCompactRaidBuff

- Bugfix, Performance improvement

## 260604 update

### asCastBar, asPetAlert

- Bugfix

## 260603 update

### asCompactRaidBuff

#### New feature

![asCompactRaidBuff](https://media.forgecdn.net/attachments/1713/782/ascompactraidbuff-jpg.jpg)

- The feature to change healer HoT colors will be disabled in the near future. It has been confirmed to work properly up to version 12.0.7.
- `[Color] Change health color when HOT buffed`: Not supporting to change buff (Default: On).

| Class               | Color Change     |
| ------------------- | ---------------- |
| Restoration Druid   | Regrowth         |
| Holy Paladin        | Beacon of Virtue |
| Discipline Priest   | Atonement        |
| Holy Priest         | Renew            |
| Preservation Evoker | Echo             |
| Restoration Shaman  | Riptide          |
| Mistweaver Monk     | Renewing Mist    |
| Augmentation Evoker | Prescience       |

## 260601 update

### asCombatInfo, asNextSkill

- performance improvement

### asScavenger

- bugfix

### asMOD

- 12.0.7 layout update
