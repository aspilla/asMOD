local _, ns = ...;

---@class asCooldownButtonFrameTemplate : Frame
---@field icon Texture
---@field icon_desaturated Texture
---@field border Texture
---@field cooldown Cooldown | CooldownFrameTemplate
---@field count FontString
---@field hotkey FontString


ns.tbuttons       = {};
ns.ibuttons       = {};
ns.sbuttons       = {};
ns.trinkets       = { 13, 14 };
ns.items          = { 241308, 241304, 5512 };
ns.racials        = { 26297, 265221, 357214, 20594, 58984, 202719, 20572, 20549, 274738, 59752, 256948, 312411, 7744, 255647, 287712, 312924, 68992, 69070, 291944, 1237885, 255654, 107079, 20589, 59542, 436344, 155145, 33697, 25046, 50613, 80483, 28730, 69179, 129597, 33702 };
ns.trackspells    = {};
ns.racial_spell   = nil;
ns.racial_charged = nil;
ns.isdemonstone   = false;
local configs     = {
    size = 28,
    fontsize_rate = 0.4,
    t_xpoint = -124 - 20,
    t_ypoint = -165,
    i_xpoint = -326 - 20,
    i_ypoint = -165,
    s_xpoint = 124 + 20,
    s_ypoint = -217,
    combatalpha = 1,
    normalalpha = 0.5,
    maxtrackspells = 10,
}

ns.hotkeys        = {};
ns.hotkeyslots    = {};


local main_frame = CreateFrame("Frame", nil, UIParent);

function ns.get_spellinfo(spellid)
    if not spellid then
        return nil;
    end

    local or_spellid = C_Spell.GetOverrideSpell(spellid)

    if or_spellid then
        spellid = or_spellid;
    end

    local spellInfo = C_Spell.GetSpellInfo(spellid);
    if spellInfo then
        return spellid, spellInfo.name, nil, spellInfo.iconID, spellInfo.castTime, spellInfo.minRange, spellInfo
            .maxRange,
            spellInfo.spellID, spellInfo.originalIconID;
    end
end

local function set_cooldownframe(cooldown, durationobject, enable)
    if enable and durationobject then
        cooldown:SetDrawEdge(nil);
        cooldown:SetCooldownFromDurationObject(durationobject);
    else
        cooldown:Clear();
    end
end

local function get_spellhotkey(spellid)
    if not spellid then
        return;
    end
    local text = ns.hotkeys[spellid];
    if text then
        return text;
    end

    local slots = C_ActionBar.FindSpellActionButtons(C_Spell.GetBaseSpell(spellid),
        Enum.ActionBarSet and Enum.ActionBarSet.Mkb);
    if slots and #slots > 0 then
        for _, slot in ipairs(slots) do
            local scanslot = slot
            if (slot > 72 and slot <= 132) or (slot > 12 and slot <= 24) then
                scanslot = (slot - 1) % 12 + 1;
            end

            text = ns.hotkeyslots[scanslot];
            if text then
                ns.hotkeys[spellid] = text;
                return text;
            end
        end
    end

    return nil;
end

local function update_spellbutton(frame, spellid, charged)
    local or_spellid, _, _, icon = ns.get_spellinfo(spellid);
    if or_spellid == nil then
        or_spellid = spellid;
    end
    local usable, notenoughmana = C_Spell.IsSpellUsable(or_spellid);
    local durationobj = C_Spell.GetSpellCooldownDuration(or_spellid);
    local count = C_Spell.GetSpellDisplayCount(or_spellid);
    local chargeduration = C_Spell.GetSpellChargeDuration(or_spellid);
    local cd = C_Spell.GetSpellCooldown(or_spellid)

    frame.icon:SetTexture(icon);
    frame.icon_desaturated:SetTexture(icon);
    if (usable) then
        frame.icon:SetVertexColor(1.0, 1.0, 1.0);
    elseif (notenoughmana) then
        frame.icon:SetVertexColor(0.5, 0.5, 1.0);
    else
        frame.icon:SetVertexColor(0.4, 0.4, 0.4);
    end

    frame.spellid = or_spellid;
    frame.itemid = nil;

    frame.count:SetText(count);

    if ns.options.ShowHotKey then
        local keytext = get_spellhotkey(or_spellid);
        if keytext and keytext ~= "●" then
            frame.hotkey:SetText(keytext);
            frame.hotkey:Show();
        else
            frame.hotkey:Hide();
        end
    end

    if charged and chargeduration then
        set_cooldownframe(frame.cooldown, chargeduration, true);
        if cd and cd.isActive and not cd.isOnGCD then
            frame.icon_desaturated:SetAlpha(1);
        else
            frame.icon_desaturated:SetAlpha(0);
        end
    else
        if durationobj then
            set_cooldownframe(frame.cooldown, durationobj, true);
            if cd and cd.isActive and not cd.isOnGCD then
                frame.icon_desaturated:SetAlpha(1);
            else
                frame.icon_desaturated:SetAlpha(0);
            end
        else
            set_cooldownframe(frame.cooldown, durationobj, false);
            frame.icon_desaturated:SetAlpha(1);
        end
    end

    frame:Show()
end

local function update_itembutton(frame, itemid, istrinket, ishealthstone)
    local _, _, _, _, _, _, _, _, _, icon = C_Item.GetItemInfo(itemid)
    local start, duration, enable = C_Item.GetItemCooldown(itemid);
    local count = C_Item.GetItemCount(itemid, false, true, false, false);
    local durationobj = C_DurationUtil.CreateDuration();
    durationobj:SetTimeFromStart(start, duration);

    if istrinket then
        count = 0;
    end

    frame.icon:SetTexture(icon);
    frame.icon_desaturated:SetTexture(icon);
    set_cooldownframe(frame.cooldown, durationobj, enable);
    if duration > 2 or enable == false then
        frame.icon_desaturated:SetAlpha(1);
    else
        frame.icon_desaturated:SetAlpha(0);
    end
    if count > 0 then
        frame.count:SetText(count);
        frame.count:Show();
    else
        frame.count:Hide();
    end
    frame.itemid = itemid;
    frame.spellid = nil;
    if ishealthstone then
        if count > 0 then
            frame:Show();
        else
            frame:Hide();
        end
    else
        frame:Show()
    end
end

local function update_buttons(list, buttons, spellid, charged)
    local i = 1;

    for _, itemid in pairs(list) do
        local isusable = true;
        local istrinket = false;
        local ishealthstone = false;
        if itemid < 20 then
            itemid = GetInventoryItemID("player", itemid);
            if itemid then
                isusable = C_Item.IsUsableItem(itemid);
            end
            istrinket = true;
        elseif itemid == 5512 then
            if ns.isdemonstone then
                itemid = 224464;
            end
            ishealthstone = true;
        end

        if itemid and isusable then
            local frame = buttons[i];
            update_itembutton(frame, itemid, istrinket, ishealthstone);
            i = i + 1;
        end
    end

    if spellid then
        local frame = buttons[i];
        update_spellbutton(frame, spellid, charged);
        i = i + 1;
    end

    for j = i, #buttons do
        buttons[j]:Hide();
    end
end

local function update_spells(buttons, list)
    local i = 1;

    for _, value in pairs(list) do
        local frame = buttons[i];
        local spellid = value[1];
        local charged = value[3];
        update_spellbutton(frame, spellid, charged);
        i = i + 1;
    end

    for j = i, #buttons do
        buttons[j]:Hide();
    end
end

local function create_button(size)
    local fontsize = size * configs.fontsize_rate;
    local frame = CreateFrame("Button", nil, main_frame, "asCooldownButtonFrameTemplate");
    frame.cooldown:SetHideCountdownNumbers(false);
    frame.cooldown:SetDrawSwipe(true);
    frame.cooldown:Show();

    if ns.options.MillisecondsThreshold then
        frame.cooldown:SetCountdownMillisecondsThreshold(ns.options.MillisecondsThreshold);
    end

    ---@diagnostic disable: undefined-field
    for _, r in next, { frame.cooldown:GetRegions() } do
        if r:GetObjectType() == "FontString" then
            r:SetFont(STANDARD_TEXT_FONT, fontsize, "OUTLINE");
            r:SetDrawLayer("OVERLAY");
            break
        end
    end
    ---@diagnostic enable: undefined-field

    frame.icon:SetTexCoord(.08, .92, .08, .92);
    frame.icon_desaturated:SetTexCoord(.08, .92, .08, .92);
    frame.icon_desaturated:SetDesaturated(true);
    frame.border:SetTexCoord(0.08, 0.08, 0.08, 0.92, 0.92, 0.08, 0.92, 0.92);
    frame.border:SetVertexColor(0, 0, 0);

    frame.count:SetFont(STANDARD_TEXT_FONT, fontsize, "OUTLINE");
    frame.count:ClearAllPoints();
    frame.count:SetTextColor(0, 1, 0);
    frame.count:SetPoint("CENTER", frame, "BOTTOM", 0, 0);
    frame.count:Show();

    frame.hotkey:SetFont(STANDARD_TEXT_FONT, fontsize - 3, "OUTLINE");
    frame.hotkey:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -1, -1);
    frame.hotkey:SetTextColor(1, 1, 1, 1);

    frame.spellid = nil;
    frame.itemid = nil;
    frame:SetWidth(size);
    frame:SetHeight(size * 0.9);
    frame:Hide();

    ---@diagnostic disable: undefined-field
    if not frame:GetScript("OnEnter") then
        frame:SetScript("OnEnter", function(self)
            if self.spellid then
                GameTooltip_SetDefaultAnchor(GameTooltip, self);
                GameTooltip:SetSpellByID(self.spellid);
            elseif self.itemid then
                GameTooltip_SetDefaultAnchor(GameTooltip, self);
                GameTooltip:SetItemByID(self.itemid);
            end
        end)
        frame:SetScript("OnLeave", function()
            GameTooltip:Hide();
        end)
    end
    ---@diagnostic enable: undefined-field

    frame:EnableMouse(false);
    frame:SetMouseMotionEnabled(true);
    return frame;
end


local function create_buttons()
    local libasConfig = LibStub:GetLibrary("LibasConfig", true);

    local offset = 0;
    if ASMOD_asUnitFrame and ASMOD_asUnitFrame.is_simplemode then
        offset = 14;
    end

    for i = 1, #ns.trinkets + 1 do
        local frame = create_button(ns.options.TrinketSize);

        if i == 1 then
            frame:SetPoint("TOPLEFT", UIParent, "CENTER", configs.s_xpoint, configs.s_ypoint)

            if libasConfig then
                libasConfig.load_position(frame, "asCooldownButton(Trinkets)", ACDB_Positions_1);
            end
        else
            frame:SetPoint("LEFT", ns.tbuttons[i - 1], "RIGHT", -0.5, 0);
        end
        ns.tbuttons[i] = frame;
    end

    for i = 1, #ns.items do
        local frame = create_button(ns.options.ItemSize);

        if i == 1 then
            frame:SetPoint("BOTTOMLEFT", UIParent, "CENTER", configs.i_xpoint, configs.i_ypoint - offset)
            if libasConfig then
                libasConfig.load_position(frame, "asCooldownButton(Item)", ACDB_Positions_2);
            end
        else
            frame:SetPoint("LEFT", ns.ibuttons[i - 1], "RIGHT", -0.5, 0);
        end
        ns.ibuttons[i] = frame;
    end

    for i = 1, configs.maxtrackspells do
        local frame = create_button(ns.options.SpellSize);
        if i == 1 then
            frame:SetPoint("BOTTOMRIGHT", UIParent, "CENTER", configs.t_xpoint, configs.t_ypoint - offset)
            if libasConfig then
                libasConfig.load_position(frame, "asCooldownButton(Spell)", ACDB_Positions_3);
            end
        else
            frame:SetPoint("RIGHT", ns.sbuttons[i - 1], "LEFT", -0.5, 0);
        end
        ns.sbuttons[i] = frame;
    end
end


local function on_update()
    if ns.options.ShowTrinkets then
        update_buttons(ns.trinkets, ns.tbuttons, ns.racial_spell, ns.racial_charged);
    end

    if ns.options.ShowItems then
        update_buttons(ns.items, ns.ibuttons);
    end

    if ns.options.ShowSpells then
        update_spells(ns.sbuttons, ns.trackspells);
    end
end

function ns.scan_spells()
    if C_SpellBook.IsSpellKnown(386689, 0) then
        ns.isdemonstone = true;
    else
        ns.isdemonstone = false;
    end

    ns.racial_spell = nil;
    for _, spellid in pairs(ns.racials) do
        if C_SpellBook.IsSpellKnown(spellid) then
            ns.racial_spell = spellid;
            local chinfo = C_Spell.GetSpellCharges(spellid);
            local max = 1;
            if chinfo and not issecretvalue(chinfo.maxCharges) then
                max = chinfo.maxCharges;
            end
            ns.racial_charged = (max > 1);
            break;
        end
    end

    local i = 1;

    wipe(ns.trackspells);
    for spellid, priority in pairs(ns.show_list) do
        if C_SpellBook.IsSpellKnown(spellid) then
            local chinfo = C_Spell.GetSpellCharges(spellid);
            local max = 1;
            if chinfo and not issecretvalue(chinfo.maxCharges) then
                max = chinfo.maxCharges;
            end
            table.insert(ns.trackspells, i, { spellid, priority, (max > 1) });
            i = i + 1;

            if i > configs.maxtrackspells then
                break;
            end
        end
    end

    table.sort(ns.trackspells, function(a, b)
        return a[2] > b[2]
    end)
end

local function check_name(name)
    name = string.gsub(name, "Num Pad ", "");
    name = string.gsub(name, "숫자패드 ", "");
    name = string.gsub(name, "Num Pad", "");
    name = string.gsub(name, "숫자패드", "");

    name = string.gsub(name, "Middle Mouse", "M3");
    name = string.gsub(name, "마우스 가운데 버튼", "M3");
    name = string.gsub(name, "Mouse Button (%d)", "M%1");
    name = string.gsub(name, "(%d)번 마우스 버튼", "M%1");
    name = string.gsub(name, "Mouse Wheel Up", "MU");
    name = string.gsub(name, "마우스 휠 위로", "MU");
    name = string.gsub(name, "Mouse Wheel Down", "MD");
    name = string.gsub(name, "마우스 휠 아래로", "MD");
    name = string.gsub(name, "^s%-", "S");
    name = string.gsub(name, "^a%-", "A");
    name = string.gsub(name, "^c%-", "C");
    name = string.gsub(name, "Delete", "Dt");
    name = string.gsub(name, "Page Down", "Pd");
    name = string.gsub(name, "Page Up", "Pu");
    name = string.gsub(name, "Insert", "In");
    name = string.gsub(name, "Del", "Dt");
    name = string.gsub(name, "Home", "Hm");
    name = string.gsub(name, "Capslock", "Ck");
    name = string.gsub(name, "Num Lock", "Nk");
    name = string.gsub(name, "Scroll Lock", "Sk");
    name = string.gsub(name, "Backspace", "Bs");
    name = string.gsub(name, "Spacebar", "Sb");
    name = string.gsub(name, "스페이스 바", "Sb");
    name = string.gsub(name, "End", "Ed");
    name = string.gsub(name, "Up Arrow", "^");
    name = string.gsub(name, "위 화살표", "^");
    name = string.gsub(name, "Down Arrow", "V");
    name = string.gsub(name, "아래 화살표", "V");
    name = string.gsub(name, "Right Arrow", ">");
    name = string.gsub(name, "오른쪽 화살표", ">");
    name = string.gsub(name, "Left Arrow", "<");
    name = string.gsub(name, "왼쪽 화살표", "<");

    return name;
end

local function scan_keys(name, total)
    for i = 1, total do
        local actionbutton = getglobal(name .. i);
        if not actionbutton then
            break
        end
        local hotkey = getglobal(actionbutton:GetName() .. "HotKey");
        if not hotkey then
            break
        end

        local text = hotkey:GetText();
        local slot = actionbutton.action;

        if name == "ActionButton" then
            slot = i;
        end

        if slot and text then
            local keytext = check_name(text);
            if keytext ~= "●" then
                if ns.hotkeyslots[slot] == nil then
                    ns.hotkeyslots[slot] = keytext;
                end
            end
        end
    end
end

local function check_hotkeys()
    if not ns.options.ShowHotKey then
        return;
    end
    wipe(ns.hotkeys);
    wipe(ns.hotkeyslots);
    scan_keys("ActionButton", 12);
    scan_keys("MultiBarBottomLeftButton", 12);
    scan_keys("MultiBarBottomRightButton", 12);
    scan_keys("MultiBarRightButton", 12);
    scan_keys("MultiBarLeftButton", 12);
    scan_keys("MultiBar5Button", 12);
    scan_keys("MultiBar6Button", 12);
    scan_keys("MultiBar7Button", 12);
end


local function on_event(self, event)
    if event == "PLAYER_REGEN_DISABLED" then
        if ns.options.CombatAlphaChange then
            main_frame:SetAlpha(configs.combatalpha);
        end
    elseif event == "PLAYER_REGEN_ENABLED" then
        if ns.options.CombatAlphaChange then
            main_frame:SetAlpha(configs.normalalpha);
        end
    elseif event == "PLAYER_ENTERING_WORLD" then
        if ns.options.CombatAlphaChange then
            if UnitAffectingCombat("player") then
                main_frame:SetAlpha(configs.combatalpha);
            else
                main_frame:SetAlpha(configs.normalalpha);
            end
        end
    elseif event == "UPDATE_BINDINGS" then
        check_hotkeys();
    else
        check_hotkeys();
        ns.scan_spells();
    end
end


local function init()
    ns.setup_option();
    create_buttons();
    C_Timer.After(1, check_hotkeys);
    ns.scan_spells();
    C_Timer.NewTicker(0.2, on_update);

    if ns.options.CombatAlphaChange then
        if UnitAffectingCombat("player") then
            main_frame:SetAlpha(configs.combatalpha);
        else
            main_frame:SetAlpha(configs.normalalpha);
        end
    else
        main_frame:SetAlpha(configs.combatalpha);
    end
end
main_frame:SetFrameStrata("LOW");
main_frame:RegisterEvent("TRAIT_CONFIG_UPDATED");
main_frame:RegisterEvent("TRAIT_CONFIG_LIST_UPDATED");
main_frame:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED");
main_frame:RegisterEvent("PLAYER_REGEN_DISABLED");
main_frame:RegisterEvent("PLAYER_REGEN_ENABLED");
main_frame:RegisterEvent("PLAYER_ENTERING_WORLD");
main_frame:RegisterEvent("UPDATE_BINDINGS");
main_frame:RegisterUnitEvent("UNIT_PET", "player");

main_frame:SetScript("OnEvent", on_event);
main_frame:EnableMouse(false);
main_frame:Show();
main_frame:SetSize(0, 0);

C_Timer.After(0.5, init);
