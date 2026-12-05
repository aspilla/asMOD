local _, ns = ...;

local configs = {
    size = 40,
    xpoint = -60,
    ypoint = 0,
    alpha = 0.9,
    fontsize = 14,
}

---@class asNextSkillFrameTemplate : Frame
---@field icon Texture
---@field border Texture
---@field cooldown Cooldown | CooldownFrameTemplate
---@field keytext FontString
local main_frame = CreateFrame("Button", nil, UIParent, "asNextSkillFrameTemplate");
ns.main_frame = main_frame;

local function get_spellhotkey(spellid)
    spellid = C_Spell.GetBaseSpell(spellid);
    local text = ns.hotkeys[spellid];
    if text then
        return text;
    end

    local slots = C_ActionBar.FindSpellActionButtons(spellid, Enum.ActionBarSet and Enum.ActionBarSet.Mkb);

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
    ns.hotkeys[spellid] = "";
    return "";
end



local function set_cooldownframe(cooldown, durationobject, enable)
    if enable and durationobject then
        cooldown:SetDrawEdge(nil);
        cooldown:SetCooldownFromDurationObject(durationobject);
    else
        cooldown:Clear();
    end
end


local function on_update()
    local nextspellid = C_AssistedCombat.GetNextCastSpell(ns.options.AssistShowOnly);

    if nextspellid then
        local info = C_Spell.GetSpellInfo(nextspellid);
        if info then
            main_frame.icon:SetTexture(info.iconID);

            local durationobj = C_Spell.GetSpellCooldownDuration(nextspellid);
            if durationobj then
                main_frame.cooldown:Show();
                set_cooldownframe(main_frame.cooldown, durationobj, true);
            else
                main_frame.cooldown:Hide();
            end

            if ns.options.ShowHotKey then
                local keytext = get_spellhotkey(nextspellid);
                if keytext and keytext ~= "●" and keytext ~= "" then
                    main_frame.keytext:SetText(keytext)
                    main_frame.keytext:Show();
                else
                    main_frame.keytext:Hide();
                end
            else
                main_frame.keytext:Hide();
            end

            main_frame:Show();
        else
            main_frame:Hide();
        end
    end
end

local delayedupdate;
do
    local timer = nil;
    local function cp()
        timer = nil;
        ns.check_hotkeys();
    end
    delayedupdate = function()
        if timer then
            timer:Cancel();
        end

        timer = C_Timer.NewTimer(0.5, cp);
    end
end

local function on_event(self, event)
    if event == "UPDATE_BINDINGS" or event == "ACTIONBAR_SLOT_CHANGED" then
        delayedupdate();
    else
        wipe(ns.hotkeys);
    end
end

local function init()
    ns.setup_option();


    local libasConfig = LibStub:GetLibrary("LibasConfig", true);

    if libasConfig then
        libasConfig.load_position(main_frame, "asNextSkill", ASNS_Positions);
    end

    ns.main_frame:SetScale(ns.options.UIScale);

    ns.check_hotkeys();
    main_frame:RegisterEvent("PLAYER_ENTERING_WORLD");
    main_frame:RegisterEvent("TRAIT_CONFIG_UPDATED");
    main_frame:RegisterEvent("TRAIT_CONFIG_LIST_UPDATED");
    main_frame:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED");
    main_frame:RegisterEvent("UPDATE_BINDINGS");
    main_frame:RegisterEvent("ACTIONBAR_SLOT_CHANGED");

    main_frame:SetScript("OnEvent", on_event);
    C_Timer.NewTicker(0.2, on_update);
end

main_frame:SetFrameStrata("LOW");
main_frame.icon:SetTexCoord(.08, .92, .08, .92)
main_frame.icon:SetAlpha(configs.alpha);
main_frame.border:SetTexCoord(0.08, 0.08, 0.08, 0.92, 0.92, 0.08, 0.92, 0.92)
main_frame.border:SetVertexColor(0, 0, 0);

main_frame.cooldown:SetHideCountdownNumbers(false);
main_frame.cooldown:SetDrawSwipe(true);

if ns.options.MillisecondsThreshold then
    main_frame.cooldown:SetCountdownMillisecondsThreshold(ns.options.MillisecondsThreshold);
end

for _, r in next, { main_frame.cooldown:GetRegions() } do
    if r:GetObjectType() == "FontString" then
        ---@cast r FontString
        r:SetFont(STANDARD_TEXT_FONT, configs.fontsize, "OUTLINE");
        r:ClearAllPoints();
        r:SetPoint("TOP", 0, 5);
        r:SetDrawLayer("OVERLAY");
        break;
    end
end
main_frame.cooldown:Show();

main_frame.keytext:ClearAllPoints();
main_frame.keytext:SetPoint("CENTER", main_frame, "CENTER", 0, 0);
main_frame.keytext:SetFont(STANDARD_TEXT_FONT, configs.fontsize, "OUTLINE");
main_frame.keytext:SetTextColor(0, 1, 0);
main_frame.keytext:SetText("");
main_frame.keytext:Show();



main_frame:ClearAllPoints();
main_frame:SetPoint("CENTER", UIParent, "CENTER", configs.xpoint, configs.ypoint);
main_frame:SetSize(configs.size, configs.size * 0.9);
main_frame:SetAlpha(configs.alpha);
main_frame:EnableMouse(false);
main_frame:Show();

C_Timer.After(0.5, init);
