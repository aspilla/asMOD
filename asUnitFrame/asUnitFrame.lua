local _, ns = ...;
ASMOD_asUnitFrame = {};

---@class AUFFrameTemplate : Frame
---@field icon Texture

---@class AUFDebuffFrameTemplate : Frame
---@field portrait Texture
---@field border Texture


local configs = {
    updaterate = 0.1,

    xpoint = 225 + 20,
    ypoint = -196,
    buffcount = 4,
    buffsize = 25,
    buffsizerate = 0.8,
    font = STANDARD_TEXT_FONT,
    framelevel = 900,
    notinterruptcolor = CreateColor(0.6, 0.6, 0.6),
    lowhealthcolor = CreateColor(0.2, 0, 0.2),
    highhealthcolor = CreateColor(0.2, 0, 0.5),
    buttonwidthrate = 1.2,

};

local lust_debuffs = {
    [57723] = true,  --shaman (alliance)
    [57724] = true,  --shaman
    [80354] = true,  --mage
    [264689] = true, --hunter
    [390435] = true, --evoker
};

ns.isevoker = false;
ns.unit_player = "player";
ns.unit_pet = "pet";
ns.unitframes = {};

local region = GetCurrentRegion();

if region == 2 and GetLocale() ~= "koKR" then
    configs.font = "Fonts\\2002.ttf";
end


local borderoption = {
    showIcon = false,
    showWhenHarmful = true,
    showWhenHelpful = true,
    style = Enum.CustomAuraButtonDispelTypeTextureStyle.PreserveAsset,
};

local function create_aurabutton(width, fontsize)
    local formatter = C_StringUtil.CreateNumericRuleFormatter();
    if ns.options.MillisecondsThreshold then
        formatter:AddBreakpoint({
            threshold = 0,
            format = "%.1f",
            step = 0.1,
            rounding = 1,
        });
        formatter:AddBreakpoint({
            threshold = ns.options.MillisecondsThreshold,
            format = "%d",
            step = 1,
            rounding = 1,
        });
    else
        formatter:AddBreakpoint({
            threshold = 0,
            format = "%d",
            step = 1,
            rounding = 1,
        });
    end

    if GetLocale() == "koKR" then
        formatter:AddBreakpoint({
            threshold = 60,
            format = "%d분",
            components = {
                { div = 60, step = 1, rounding = 1 } },
        });
        formatter:AddBreakpoint({
            threshold = 3600,
            format = "%d시간",
            components = {
                { div = 3600, step = 1, rounding = 1 } },
        });
        formatter:AddBreakpoint({
            threshold = 86400,
            format = "%d일",
            components = {
                { div = 86400, step = 1, rounding = 1 } },
        });
    else
        formatter:AddBreakpoint({
            threshold = 60,
            format = "%dm",
            components = {
                { div = 60, step = 1, rounding = 1 } },
        });
        formatter:AddBreakpoint({
            threshold = 3600,
            format = "%dh",
            components = {
                { div = 3600, step = 1, rounding = 1 } },
        });
        formatter:AddBreakpoint({
            threshold = 86400,
            format = "%dd",
            components = {
                { div = 86400, step = 1, rounding = 1 } },
        });
    end
    return function(frame)
        frame.cooldown = CreateFrame("Cooldown", nil, frame, "CooldownFrameTemplate")
        frame.cooldown:SetAllPoints(frame);
        frame.cooldown:SetDrawSwipe(true);
        frame.cooldown:SetReverse(true);
        frame.cooldown:SetHideCountdownNumbers(true);

        frame.icon = frame:CreateTexture(nil, "BACKGROUND")
        frame.icon:SetAllPoints(frame);
        frame.icon:SetTexCoord(.08, .92, .16, .84);

        frame.overlay = CreateFrame("Frame", nil, frame);
        frame.overlay:SetFrameLevel(frame:GetFrameLevel() + 5);
        frame.overlay:SetAllPoints(frame);

        frame.borderb = frame.overlay:CreateTexture(nil, "BORDER");
        frame.borderb:SetTexture("Interface\\Addons\\asUnitFrame\\border.tga")
        frame.borderb:SetAllPoints(frame.overlay);
        frame.borderb:SetTexCoord(0.08, 0.08, 0.08, 0.92, 0.92, 0.08, 0.92, 0.92);
        frame.borderb:SetVertexColor(0, 0, 0);

        frame.border = frame.overlay:CreateTexture(nil, "ARTWORK");
        frame.border:SetTexture("Interface\\Addons\\asUnitFrame\\border.tga")
        frame.border:SetAllPoints(frame.overlay);
        frame.border:SetTexCoord(0.08, 0.08, 0.08, 0.92, 0.92, 0.08, 0.92, 0.92);
        frame.border:SetVertexColor(0, 0, 0);

        frame.count = frame.overlay:CreateFontString(nil, "OVERLAY");
        frame.count:SetFont(STANDARD_TEXT_FONT, fontsize, "OUTLINE")
        frame.count:ClearAllPoints();
        frame.count:SetPoint("CENTER", frame.overlay, "BOTTOM", 0, 1);
        frame.count:SetTextColor(0, 1, 0);

        frame.remain = frame.overlay:CreateFontString(nil, "OVERLAY");
        frame.remain:SetFont(STANDARD_TEXT_FONT, fontsize, "OUTLINE")
        frame.remain:ClearAllPoints();
        frame.remain:SetPoint("CENTER", frame.overlay, "TOP", 0, -1);
        frame.remain:SetTextColor(1, 1, 1);

        frame:SetWidth(width);
        frame:SetHeight(width * configs.buffsizerate);

        frame:EnableMouse(false);
        frame:SetMouseMotionEnabled(true);

        frame:SetIcon(frame.icon);
        frame:AddDispelTypeTexture(frame.border, borderoption);
        frame:SetDurationCooldown(frame.cooldown);
        frame:SetDurationText(frame.remain, {
            textFormat = {
                formatString = "{}",
                components = {
                    {
                        property = 0,
                        formatter = formatter
                    }
                }
            }
        });
        frame:SetApplicationCount(frame.count);
    end
end

local function create_container(parent, unit, filter, anchor, hdir, vdir, fontsize, width, max)
    local cfilters = {}

    if ns.options.HideBloodDebuff then
        cfilters.excludeSpellIDs = lust_debuffs;
    end
    local container = CreateFrame("AuraContainer", nil, parent, "CustomAuraContainerTemplate"); ---@type any
    container:SetFlowLayoutAnchorPoint(anchor);
    container:SetFlowLayoutGrowthDirection(hdir, vdir);

    container:AddAuraGroup("auras", filter,
        { maxFrameCount = max, initializeFrame = create_aurabutton(width, fontsize) });
    container:SetAuraGroupLayout("auras", { elementSpacingX = 0.1 });
    container:SetAuraGroupCandidateFilters("auras", cfilters);
    container:SetAuraProcessingPolicy(CustomAuraContainerAuraProcessingPolicy.ProcessAura);
    container:SetUnit(unit);
    container:SetEnabled(true);
    return container;
end

local function create_paurabutton(width, height, fontsize)
    return function(frame)
        frame.cooldown = CreateFrame("Cooldown", nil, frame, "CooldownFrameTemplate")
        frame.cooldown:SetAllPoints(frame);
        frame.cooldown:SetDrawSwipe(true);
        frame.cooldown:SetReverse(true);

        for _, r in next, { frame.cooldown:GetRegions() } do
            if r:GetObjectType() == "FontString" then
                ---@cast r FontString
                ---@diagnostic disable-next-line: undefined-field
                r:SetFont(STANDARD_TEXT_FONT, fontsize, "OUTLINE");
                r:ClearAllPoints();
                r:SetPoint("CENTER", 0, 0);
                r:SetDrawLayer("OVERLAY");
                break
            end
        end
        frame.icon = frame:CreateTexture(nil, "BACKGROUND")
        frame.icon:SetAllPoints(frame);
        frame.icon:SetTexCoord(.08, .92, .16, .84);

        frame.overlay = CreateFrame("Frame", nil, frame);
        frame.overlay:SetFrameLevel(frame:GetFrameLevel() + 5);
        frame.overlay:SetAllPoints(frame);

        frame.borderb = frame.overlay:CreateTexture(nil, "BORDER");
        frame.borderb:SetTexture("Interface\\Addons\\asUnitFrame\\border.tga")
        frame.borderb:SetAllPoints(frame.overlay);
        frame.borderb:SetTexCoord(0.08, 0.08, 0.08, 0.92, 0.92, 0.08, 0.92, 0.92);
        frame.borderb:SetVertexColor(0, 0, 0);

        frame.border = frame.overlay:CreateTexture(nil, "ARTWORK");
        frame.border:SetTexture("Interface\\Addons\\asUnitFrame\\border.tga")
        frame.border:SetAllPoints(frame.overlay);
        frame.border:SetTexCoord(0.08, 0.08, 0.08, 0.92, 0.92, 0.08, 0.92, 0.92);
        frame.border:SetVertexColor(0, 0, 0);

        frame:SetWidth(width);
        frame:SetHeight(height);

        frame:EnableMouse(false);
        frame:SetMouseMotionEnabled(true);

        frame:SetIcon(frame.icon);
        frame:SetDurationCooldown(frame.cooldown);
        frame:AddDispelTypeTexture(frame.border, borderoption);
    end
end

local function create_pcontainer(parent, unit, filter, anchor, hdir, vdir, height, width, fontsize)
    local cfilters = {}
    cfilters.nameplateShowAll = true;
    cfilters.maxDuration = 10;

    local container = CreateFrame("AuraContainer", nil, parent, "CustomAuraContainerTemplate"); ---@type any
    container:SetFlowLayoutAnchorPoint(anchor);
    container:SetFlowLayoutGrowthDirection(hdir, vdir);

    container:AddAuraGroup("auras", filter,
        {
            maxFrameCount = 1,
            initializeFrame = create_paurabutton(width, height, fontsize),
            sortMethod =
                AuraContainerSortMethod.Expiration,
            sortDirection = 1
        });
    container:SetAuraGroupLayout("auras", { elementSpacingX = 0.1 });
    container:SetAuraGroupCandidateFilters("auras", cfilters);
    container:SetAuraProcessingPolicy(CustomAuraContainerAuraProcessingPolicy.ProcessAura);
    container:SetUnit(unit);
    container:SetEnabled(true);
    return container;
end

local function update_totemanchor(frames, index, offsetX, right, parent, width)
    local button = frames[index];

    if (index == 1) then
        button:SetPoint("TOPRIGHT", parent, "BOTTOMRIGHT", 0, -2);
    else
        button:SetPoint("BOTTOMRIGHT", frames[index - 1], "BOTTOMLEFT", -offsetX, 0);
    end

    -- Resize
    button:SetWidth(width);
    button:SetHeight(width * configs.buffsizerate);
    button.Icon:SetWidth(width);
    button.Icon:SetHeight(width * configs.buffsizerate);
end

local function create_totemframes(parent, bright, fontsize, width, count)
    if parent.totembuttons == nil then
        parent.totembuttons = {};
    end

    for idx = 1, count do
        parent.totembuttons[idx] = CreateFrame("Button", nil, parent, "asTotemButtonTemplate");
        local button = parent.totembuttons[idx];
        local frame = button.Icon;

        frame.cooldown:SetDrawSwipe(true);
        if ns.options.MillisecondsThreshold then
            frame.cooldown:SetCountdownMillisecondsThreshold(ns.options.MillisecondsThreshold);
        end
        for _, r in next, { frame.cooldown:GetRegions() } do
            if r:GetObjectType() == "FontString" then
                ---@cast r FontString
                r:SetFont(STANDARD_TEXT_FONT, fontsize, "OUTLINE");
                r:ClearAllPoints();
                r:SetPoint("BOTTOM", 0, -5);
                r:SetDrawLayer("OVERLAY");
                break
            end
        end

        frame.icon:SetTexCoord(.08, .92, .16, .84);
        frame.icon:SetAlpha(1);

        frame.border:SetTexCoord(0.08, 0.08, 0.08, 0.92, 0.92, 0.08, 0.92, 0.92);
        frame.border:SetVertexColor(0, 0, 0);
        frame.border:SetAlpha(1);

        button:ClearAllPoints();
        update_totemanchor(parent.totembuttons, idx, 1, bright, parent, (width / 2 - 3) / count);
        frame:Show();
        button:SetAttribute("type", "destroytotem");
        button:SetAttribute("totem-slot", idx);
        button:SetAlpha(0);
        button:Show();

        if not button:GetScript("OnEnter") then
            button:SetScript("OnEnter", function(self)
                if self.totemslot then
                    GameTooltip_SetDefaultAnchor(GameTooltip, self);
                    ---@diagnostic disable-next-line: undefined-field
                    GameTooltip:SetTotem(self.totemslot)
                end
            end)
            button:SetScript("OnLeave", function()
                GameTooltip:Hide();
            end)
        end
    end
end

local function update_unitframe(unit)
    local frame = ns.unitframes[unit];
    if frame then
        ns.update_unithealth(frame, true);
        ns.update_unitframe_other(frame);
        ns.update_unitframe_event(frame);
        ns.update_auras(frame);
        ns.update_unitframe_portrait(frame);
    end
end

local function update_unitportait(unit)
    local frame = ns.unitframes[unit];
    if frame then
        ns.update_unitframe_portrait(frame);
    end
end

local function on_unitevent(self, event, arg1, arg2)
    if event == "PLAYER_TOTEM_UPDATE" then
        ns.update_totems(self);
    elseif event == "UNIT_ENTERED_VEHICLE" or event == "UNIT_EXITED_VEHICLE" then
        ns.update_playerunit();
        ns.update_unitframe_event(self);
        ns.update_unitframe_portrait(self);
        update_unitframe("pet");
    else
        ns.update_unitframe_event(self);
    end
end

local function create_unitframe(frame, unit, x, y, width, height, powerbarwidth, powerbarheight, fontsize, debuffupdate,
                                is_small)
    local FontOutline = "OUTLINE";


    frame:ClearAllPoints();
    frame:SetPoint("CENTER", UIParent, "CENTER", x, y);
    frame:SetSize(width, height)
    frame:SetFrameStrata("LOW");
    frame:SetFrameLevel(configs.framelevel);

    frame.range = frame:CreateTexture(nil, "ARTWORK");
    frame.range:SetColorTexture(0.8, 0, 0);
    frame.range:SetAlpha(0.3);
    frame.range:SetAllPoints(frame);
    frame.range:Hide();

    frame.healthbar = CreateFrame("StatusBar", nil, frame);
    frame.healthbar:SetStatusBarTexture("RaidFrame-Hp-Fill");
    frame.healthbar:SetFrameLevel(configs.framelevel - 20);
    frame.healthbar:GetStatusBarTexture():SetHorizTile(false)
    frame.healthbar:SetMinMaxValues(0, 100)
    frame.healthbar:SetValue(100)
    frame.healthbar:SetHeight(height);
    frame.healthbar:Show();

    if x < 0 then
        frame.healthbar:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0);
    else
        frame.healthbar:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0);
    end

    frame.targetborder = frame.healthbar:CreateTexture(nil, "BACKGROUND", nil, -8)
    frame.targetborder:SetPoint("TOPLEFT", frame, "TOPLEFT", -2, 2);
    frame.targetborder:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 2, -2);
    frame.targetborder:SetColorTexture(1, 1, 1)
    frame.targetborder:SetAlpha(1);
    frame.targetborder:Hide();

    local hwidth = width;

    frame.istargetframe = (unit == "target");
    frame.isplayerframe = (unit == "player");
    frame.ispetframe = (unit == "pet");
    frame.isfocusframe = (unit == "focus");
    if ns.options.ShowPortrait then
        hwidth = width - height * 1.1;

        frame.portrait = CreateFrame("Button", nil, frame, "AUFDebuffFrameTemplate");
        frame.portrait:SetFrameLevel(configs.framelevel - 20);
        local pframe = frame.portrait;
        pframe.portrait:SetTexCoord(.08, .92, .08, .92);
        pframe.portrait:SetAlpha(1);
        pframe.border:SetTexCoord(0.08, 0.08, 0.08, 0.92, 0.92, 0.08, 0.92, 0.92);
        pframe.border:SetVertexColor(0, 0, 0)
        pframe.border:SetAlpha(1);

        pframe:SetSize(height * 1.1, height + 2);

        if x < 0 then
            pframe:SetPoint("TOPRIGHT", frame.healthbar, "TOPLEFT", 0, 1);
        else
            pframe:SetPoint("TOPLEFT", frame.healthbar, "TOPRIGHT", 0, 1);
        end
        pframe.portrait:Show();
        pframe:Show();
        if frame.istargetframe or frame.isfocusframe then
            frame.pdebuffcontainer = create_pcontainer(frame, unit, ns.filters.helpful, "RIGHT",
                AnchorUtil.FlowDirection.Left,
                AnchorUtil.FlowDirection.Down, height + 1, height * 1.1, fontsize);

            frame.pdebuffcontainer:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0);
        end
    end

    frame.healthbar:SetWidth(hwidth);

    frame.healthbar.absorbBar = CreateFrame("StatusBar", nil, frame);
    frame.healthbar.absorbBar:SetFrameLevel(configs.framelevel - 15);
    frame.healthbar.absorbBar:SetStatusBarTexture("RaidFrame-Hp-Fill");
    frame.healthbar.absorbBar:SetMinMaxValues(0, 100)
    frame.healthbar.absorbBar:SetStatusBarColor(0.5, 0.5, 0.5, 0.5);
    frame.healthbar.absorbBar:SetValue(0)
    frame.healthbar.absorbBar:SetHeight(height);
    frame.healthbar.absorbBar:SetAllPoints(frame.healthbar);
    frame.healthbar.absorbBar:Show();

    frame.healthbar.healabsorbBar = CreateFrame("StatusBar", nil, frame);
    frame.healthbar.healabsorbBar:SetFrameLevel(configs.framelevel - 10);
    frame.healthbar.healabsorbBar:SetStatusBarTexture("RaidFrame-Hp-Fill");
    frame.healthbar.healabsorbBar:SetMinMaxValues(0, 100)
    frame.healthbar.healabsorbBar:SetStatusBarColor(0.7, 0.47, 0.05, 0.5);
    frame.healthbar.healabsorbBar:SetValue(0)
    frame.healthbar.healabsorbBar:SetHeight(height);
    frame.healthbar.healabsorbBar:SetAllPoints(frame.healthbar);
    frame.healthbar.healabsorbBar:Show();

    frame.healthbar.incominghealBar = CreateFrame("StatusBar", nil, frame);
    frame.healthbar.incominghealBar:SetFrameLevel(configs.framelevel - 5);
    frame.healthbar.incominghealBar:SetStatusBarTexture("RaidFrame-Hp-Fill");
    frame.healthbar.incominghealBar:SetMinMaxValues(0, 100)
    frame.healthbar.incominghealBar:SetStatusBarColor(0.3, 0.8, 0.3, 0.5);
    frame.healthbar.incominghealBar:SetValue(0)
    frame.healthbar.incominghealBar:SetHeight(height);
    frame.healthbar.incominghealBar:SetAllPoints(frame.healthbar);
    frame.healthbar.incominghealBar:Show();


    frame.healthbar.bg = frame.healthbar:CreateTexture(nil, "BACKGROUND");
    frame.healthbar.bg:SetPoint("TOPLEFT", frame.healthbar, "TOPLEFT", -1, 1);
    frame.healthbar.bg:SetPoint("BOTTOMRIGHT", frame.healthbar, "BOTTOMRIGHT", 1, -1);
    frame.healthbar.bg:SetColorTexture(0, 0, 0, 1);

    frame.pvalue = frame:CreateFontString(nil, "ARTWORK");
    frame.pvalue:SetFont(STANDARD_TEXT_FONT, fontsize + 2, FontOutline);
    frame.pvalue:SetTextColor(1, 1, 1, 1);

    frame.sperator = frame:CreateFontString(nil, "ARTWORK");
    frame.sperator:SetFont(STANDARD_TEXT_FONT, fontsize + 1, FontOutline);
    frame.sperator:SetTextColor(1, 1, 1, 1)
    frame.sperator:SetText("|");

    frame.hvalue = frame:CreateFontString(nil, "ARTWORK");
    frame.hvalue:SetFont(STANDARD_TEXT_FONT, fontsize - 1, FontOutline);
    frame.hvalue:SetTextColor(1, 1, 1, 1);

    frame.name = frame:CreateFontString(nil, "ARTWORK");
    frame.name:SetFont(configs.font, fontsize, FontOutline);
    frame.name:SetTextColor(1, 1, 1, 1)

    frame.aggro = frame.healthbar:CreateFontString(nil, "ARTWORK");
    frame.aggro:SetFont(STANDARD_TEXT_FONT, fontsize, FontOutline);
    frame.aggro:SetTextColor(1, 1, 1, 1)

    frame.classtext = frame.healthbar:CreateFontString(nil, "ARTWORK");
    frame.classtext:SetFont(STANDARD_TEXT_FONT, fontsize - 1, FontOutline);
    frame.classtext:SetTextColor(1, 1, 1, 1)

    frame.roleIcon = frame:CreateTexture(nil, "ARTWORK");
    frame.roleIcon:SetSize(fontsize + 2, fontsize + 2);

    frame.optionTable = {
        displayRaidRoleIcon = false,
        displayRoleIcon = true,
        textureMap = {
            VEHICLE = "RaidFrame-Icon-Vehicle",
            HEALER = "UI-Frame-HealerIcon",
            TANK = "UI-Frame-TankIcon",
            DAMAGER = "UI-Frame-DPSIcon",
        }
    }

    frame.combattext = frame.healthbar:CreateFontString(nil, "ARTWORK");
    frame.combattext:SetFont(STANDARD_TEXT_FONT, fontsize - 1, FontOutline);
    frame.combattext:SetTextColor(1, 1, 1, 1)

    frame.typetext = frame.healthbar:CreateFontString(nil, "ARTWORK");
    frame.typetext:SetFont(STANDARD_TEXT_FONT, fontsize - 1, FontOutline);
    frame.typetext:SetTextColor(1, 1, 1, 1)

    if not ns.options.ShowPortrait then
        if is_small then
            if x < 0 then
                frame.pvalue:SetPoint("RIGHT", frame.healthbar, "RIGHT", -4, 0);
                frame.sperator:SetPoint("RIGHT", frame.healthbar, "RIGHT", -(fontsize * 4), 0);
                frame.hvalue:SetPoint("RIGHT", frame.healthbar, "RIGHT", -(fontsize * 4 + 8), 0);
                frame.name:SetPoint("LEFT", frame, "LEFT", 4, 0);
                frame.classtext:SetPoint("BOTTOMRIGHT", frame, "TOPRIGHT", -2, 1);
                frame.roleIcon:SetPoint("BOTTOMRIGHT", frame.classtext, "BOTTOMLEFT", -1, 0);
                frame.combattext:SetPoint("BOTTOMRIGHT", frame.roleIcon, "BOTTOMLEFT", -1, 0);
                frame.typetext:SetPoint("BOTTOMRIGHT", frame.combattext, "BOTTOMLEFT", -1, 0);
                frame.aggro:SetPoint("BOTTOMRIGHT", frame.typetext, "BOTTOMLEFT", -1, 0);
            else
                frame.pvalue:SetPoint("LEFT", frame.healthbar, "LEFT", 4, 0);
                frame.sperator:SetPoint("LEFT", frame.healthbar, "LEFT", (fontsize * 4), 0);
                frame.hvalue:SetPoint("LEFT", frame.healthbar, "LEFT", (fontsize * 4 + 8), 0);
                frame.name:SetPoint("RIGHT", frame, "RIGHT", -4, 0);
                frame.classtext:SetPoint("BOTTOMLEFT", frame, "TOPLEFT", 2, 1);
                frame.roleIcon:SetPoint("BOTTOMLEFT", frame.classtext, "BOTTOMRIGHT", 1, 0);
                frame.combattext:SetPoint("BOTTOMLEFT", frame.roleIcon, "BOTTOMRIGHT", 1, 0);
                frame.typetext:SetPoint("BOTTOMLEFT", frame.combattext, "BOTTOMRIGHT", 1, 0);
                frame.aggro:SetPoint("BOTTOMLEFT", frame.typetext, "BOTTOMRIGHT", 1, 0);
            end
        else
            if x < 0 then
                frame.pvalue:SetPoint("BOTTOMRIGHT", frame.healthbar, "BOTTOMRIGHT", -4, 4);
                frame.sperator:SetPoint("BOTTOMRIGHT", frame.healthbar, "BOTTOMRIGHT", -(fontsize * 4), 4);
                frame.hvalue:SetPoint("BOTTOMRIGHT", frame.healthbar, "BOTTOMRIGHT", -(fontsize * 4 + 8), 4);
                frame.name:SetPoint("TOPLEFT", frame, "TOPLEFT", 4, -2);
                frame.classtext:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 4, 2);
                frame.roleIcon:SetPoint("BOTTOMLEFT", frame.classtext, "BOTTOMRIGHT", 1, 0);
                frame.combattext:SetPoint("BOTTOMLEFT", frame.roleIcon, "BOTTOMRIGHT", 1, 0);
                frame.typetext:SetPoint("BOTTOMLEFT", frame.combattext, "BOTTOMRIGHT", 1, 0);
                frame.aggro:SetPoint("BOTTOMLEFT", frame.typetext, "BOTTOMRIGHT", 1, 0);
            else
                frame.pvalue:SetPoint("BOTTOMLEFT", frame.healthbar, "BOTTOMLEFT", 4, 4);
                frame.sperator:SetPoint("BOTTOMLEFT", frame.healthbar, "BOTTOMLEFT", (fontsize * 4), 4);
                frame.hvalue:SetPoint("BOTTOMLEFT", frame.healthbar, "BOTTOMLEFT", (fontsize * 4 + 8), 4);
                frame.name:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -4, -2);
                frame.classtext:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -4, 2);
                frame.roleIcon:SetPoint("BOTTOMRIGHT", frame.classtext, "BOTTOMLEFT", -1, 0);
                frame.combattext:SetPoint("BOTTOMRIGHT", frame.roleIcon, "BOTTOMLEFT", -1, 0);
                frame.typetext:SetPoint("BOTTOMRIGHT", frame.combattext, "BOTTOMLEFT", -1, 0);
                frame.aggro:SetPoint("BOTTOMRIGHT", frame.typetext, "BOTTOMLEFT", -1, 0);
            end
        end
    else
        if x < 0 then
            frame.pvalue:SetPoint("RIGHT", frame.healthbar, "RIGHT", -4, 0);
            frame.sperator:SetPoint("RIGHT", frame.healthbar, "RIGHT", -(fontsize * 4 + 2), 0);
            frame.hvalue:SetPoint("RIGHT", frame.healthbar, "RIGHT", -(fontsize * 4 + 8), 0);
            frame.name:SetPoint("BOTTOMLEFT", frame, "TOPLEFT", 2, 1);
            frame.classtext:SetPoint("BOTTOMRIGHT", frame, "TOPRIGHT", -2, 1);
            frame.roleIcon:SetPoint("BOTTOMRIGHT", frame.classtext, "BOTTOMLEFT", -1, 0);
            frame.combattext:SetPoint("BOTTOMRIGHT", frame.roleIcon, "BOTTOMLEFT", -1, 0);
            frame.typetext:SetPoint("LEFT", frame.healthbar, "LEFT", 4, 0);
            frame.aggro:SetPoint("BOTTOMRIGHT", frame.combattext, "BOTTOMLEFT", -1, 0);
        else
            frame.pvalue:SetPoint("LEFT", frame.healthbar, "LEFT", 4, 0);
            frame.sperator:SetPoint("LEFT", frame.healthbar, "LEFT", (fontsize * 4 + 2), 0);
            frame.hvalue:SetPoint("LEFT", frame.healthbar, "LEFT", (fontsize * 4 + 8), 0);
            frame.name:SetPoint("BOTTOMRIGHT", frame, "TOPRIGHT", -2, 1);
            frame.classtext:SetPoint("BOTTOMLEFT", frame, "TOPLEFT", 2, 1);
            frame.roleIcon:SetPoint("BOTTOMLEFT", frame.classtext, "BOTTOMRIGHT", 1, 0);
            frame.combattext:SetPoint("BOTTOMLEFT", frame.roleIcon, "BOTTOMRIGHT", 1, 0);
            frame.typetext:SetPoint("RIGHT", frame.healthbar, "RIGHT", -4, 0);
            frame.aggro:SetPoint("BOTTOMLEFT", frame.combattext, "BOTTOMRIGHT", 1, 0);
        end
    end

    if is_small then
        frame.classtext:Hide();
        frame.roleIcon:Hide();
        frame.combattext:Hide();
        frame.aggro:Hide();
        frame.sperator:Hide();
        frame.hvalue:Hide();
        frame.typetext:Hide();
    else
        frame.typetext:Show();
    end
    frame.sperator:Hide();

    if ns.options.ShowAggroInfo == false then
        frame.aggro:Hide();
    end

    if ns.options.ShowClassInfo == false then
        frame.classtext:Hide();
    end

    if ns.options.ShowTypeInfo == false then
        frame.typetext:Hide();
    end

    if ns.options.ShowRoleInfo == false then
        frame.roleIcon:Hide();
    end

    if ns.options.ShowCombatInfo == false then
        frame.combattext:Hide();
    end

    frame.is_small = is_small;

    frame.mark = frame:CreateTexture(nil, "ARTWORK");
    frame.mark:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons");
    frame.mark:SetWidth(fontsize + 2);
    frame.mark:SetHeight(fontsize + 2);

    if not ns.options.ShowPortrait then
        if is_small then
            frame.mark:SetPoint("CENTER", frame.healthbar, "CENTER", 0, 0);
        else
            frame.mark:SetPoint("BOTTOM", frame.pvalue, "TOP", 0, 1);
        end
    else
        if x < 0 then
            frame.mark:SetPoint("LEFT", frame.healthbar, "LEFT", 10, 0);
        else
            frame.mark:SetPoint("RIGHT", frame.healthbar, "RIGHT", -10, 0);
        end
    end

    frame.powerbar = CreateFrame("StatusBar", nil, frame);
    frame.powerbar:SetStatusBarTexture("RaidFrame-Hp-Fill")
    frame.powerbar:GetStatusBarTexture():SetHorizTile(false)
    frame.powerbar:SetMinMaxValues(0, 100)
    frame.powerbar:SetValue(100)
    frame.powerbar:SetWidth(powerbarwidth);
    frame.powerbar:SetHeight(powerbarheight)
    frame.powerbar:SetPoint("CENTER", frame.healthbar, "BOTTOM", 0, 0);
    frame.powerbar:SetFrameLevel(configs.framelevel + 3);
    frame.powerbar:Show();

    frame.powerbar.bg = frame.powerbar:CreateTexture(nil, "BACKGROUND");
    frame.powerbar.bg:SetPoint("TOPLEFT", frame.powerbar, "TOPLEFT", -1, 1);
    frame.powerbar.bg:SetPoint("BOTTOMRIGHT", frame.powerbar, "BOTTOMRIGHT", 1, -1);
    frame.powerbar.bg:SetColorTexture(0, 0, 0, 1);

    frame.powerbar.value = frame.powerbar:CreateFontString(nil, "ARTWORK");
    frame.powerbar.value:SetFont(STANDARD_TEXT_FONT, fontsize - 2, FontOutline);
    frame.powerbar.value:SetTextColor(1, 1, 1, 1)
    frame.powerbar.value:SetPoint("CENTER", frame.powerbar, "CENTER", 0, 0);

    if not frame:GetScript("OnEnter") then
        frame:SetScript("OnEnter", function(self)
            if self.unit then
                GameTooltip_SetDefaultAnchor(GameTooltip, self);
                ---@diagnostic disable-next-line: undefined-field
                GameTooltip:SetUnit(self.unit);
            end
        end)
        frame:SetScript("OnLeave", function()
            GameTooltip:Hide();
        end)
    end

    local castbarheight = height - 5;

    frame.castbar = CreateFrame("Frame", nil, frame);
    frame.castbar:SetFrameLevel(configs.framelevel);
    frame.castbar:SetAlpha(1);
    frame.castbar:SetPoint("TOP", frame, "BOTTOM", 0, -3);
    frame.castbar:SetHeight(castbarheight)
    frame.castbar:SetWidth(width - 1);

    frame.castbar.bar = CreateFrame("StatusBar", nil, frame.castbar)
    frame.castbar.bar:SetStatusBarTexture("RaidFrame-Hp-Fill");
    local statustexture = frame.castbar.bar:GetStatusBarTexture();
    statustexture:SetHorizTile(false)
    frame.castbar.bar:SetMinMaxValues(0, 100)
    frame.castbar.bar:SetValue(100)
    frame.castbar.bar:SetHeight(castbarheight)
    frame.castbar.bar:SetWidth(width - castbarheight * configs.buttonwidthrate - 2); --unit frame보다 1px 큼
    frame.castbar.bar:SetStatusBarColor(1, 0.9, 0.9);
    frame.castbar.bar:SetPoint("RIGHT", frame.castbar, "RIGHT", 0, 0);

    frame.castbar.notinterruptable = frame.castbar.bar:CreateTexture(nil, "ARTWORK", "asUnitFrameNotInteruptTemplate", 1);
    frame.castbar.notinterruptable:SetParent(frame.castbar.bar);
    frame.castbar.notinterruptable:ClearAllPoints();
    frame.castbar.notinterruptable:SetPoint("TOPLEFT", statustexture, "TOPLEFT", 0, 0);
    frame.castbar.notinterruptable:SetPoint("BOTTOMRIGHT", statustexture, "BOTTOMRIGHT", 0, 0);
    frame.castbar.notinterruptable:SetVertexColor(configs.notinterruptcolor:GetRGB());
    frame.castbar.notinterruptable:SetAlpha(0);
    frame.castbar.notinterruptable:Show();


    frame.castbar.important = frame.castbar:CreateTexture(nil, "BACKGROUND");
    frame.castbar.important:SetDrawLayer("BACKGROUND", -6);
    frame.castbar.important:SetPoint("TOPLEFT", frame.castbar, "TOPLEFT", -2, 2);
    frame.castbar.important:SetPoint("BOTTOMRIGHT", frame.castbar, "BOTTOMRIGHT", 2, -2);
    frame.castbar.important:SetColorTexture(1, 0, 0, 1);
    frame.castbar.important:SetAlpha(0);
    frame.castbar.important:Show();

    frame.castbar.bg = frame.castbar.bar:CreateTexture(nil, "BACKGROUND")
    frame.castbar.bg:SetPoint("TOPLEFT", frame.castbar.bar, "TOPLEFT", -1, 1)
    frame.castbar.bg:SetPoint("BOTTOMRIGHT", frame.castbar.bar, "BOTTOMRIGHT", 1, -1)
    frame.castbar.bg:SetColorTexture(0, 0, 0, 1);
    frame.castbar.bg:Show();

    frame.castbar.name = frame.castbar.bar:CreateFontString(nil, "OVERLAY");
    frame.castbar.name:SetFont(configs.font, fontsize - 2);
    frame.castbar.name:SetPoint("LEFT", frame.castbar.bar, "LEFT", 3, 0);

    frame.castbar.time = frame.castbar.bar:CreateFontString(nil, "OVERLAY");
    frame.castbar.time:SetFont(configs.font, fontsize - 2);
    frame.castbar.time:SetPoint("RIGHT", frame.castbar.bar, "RIGHT", -3, 0);
    frame.castbar.castspellid = nil;


    if not frame.castbar:GetScript("OnEnter") then
        frame.castbar:SetScript("OnEnter", function(self)
            ---@cast self Frame|{ castspellid?: number }
            if self.castspellid then
                GameTooltip_SetDefaultAnchor(GameTooltip, self);
                GameTooltip:SetSpellByID(self.castspellid);
            end
        end)
        frame.castbar:SetScript("OnLeave", function()
            GameTooltip:Hide();
        end)
    end

    frame.castbar:EnableMouse(false);
    frame.castbar:SetMouseMotionEnabled(true);
    frame.castbar:Hide();

    frame.castbar.button = CreateFrame("Button", nil, frame.castbar, "AUFFrameTemplate");
    frame.castbar.button:SetPoint("LEFT", frame.castbar, "LEFT", 0, 0)
    frame.castbar.button:SetWidth(castbarheight * configs.buttonwidthrate);
    frame.castbar.button:SetHeight(castbarheight);
    frame.castbar.button:SetAlpha(1);
    frame.castbar.button:EnableMouse(false);
    frame.castbar.button.icon:SetTexCoord(.08, .92, .16, .84);
    frame.castbar.button.bg = frame.castbar.button:CreateTexture(nil, "BACKGROUND", nil, -7)
    frame.castbar.button.bg:SetPoint("TOPLEFT", frame.castbar.button, "TOPLEFT", -1, 1)
    frame.castbar.button.bg:SetPoint("BOTTOMRIGHT", frame.castbar.button, "BOTTOMRIGHT", 1, -1)
    frame.castbar.button.bg:SetColorTexture(0, 0, 0, 1);
    frame.castbar.button.bg:Show();
    frame.castbar.button:Show();

    frame.castbar.targetname = frame.castbar:CreateFontString(nil, "OVERLAY");
    frame.castbar.targetname:SetFont(configs.font, fontsize - 1);
    frame.castbar.targetname:SetPoint("TOPRIGHT", frame.castbar, "BOTTOMRIGHT", 0, -2);

    if debuffupdate and ns.options.ShowDebuff then
        frame.debuffcontainer = create_container(frame, unit, ns.filters.helpful, "LEFT", AnchorUtil.FlowDirection.Right,
            AnchorUtil.FlowDirection.Down, fontsize, width / 4, 4);
        frame.debuffcontainer:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", 0, -5);
    end


    if ns.options.ShowTotemBar and unit == "player" then
        create_totemframes(frame, true, fontsize, width, MAX_TOTEMS);
        frame:RegisterEvent("PLAYER_TOTEM_UPDATE");
    end

    frame.updatecount = 1;

    frame:RegisterUnitEvent("UNIT_FACTION", unit);
    frame:RegisterUnitEvent("UNIT_NAME_UPDATE", unit);
    frame:RegisterUnitEvent("UNIT_LEVEL", unit);
    frame:RegisterEvent("RAID_TARGET_UPDATE");

    if frame.isplayerframe or frame.istargetframe then
        frame:RegisterUnitEvent("UNIT_CLASSIFICATION_CHANGED", unit);
        frame:RegisterEvent("ROLE_CHANGED_INFORM");
        frame:RegisterEvent("PARTY_LEADER_CHANGED");
        frame:RegisterEvent("GROUP_ROSTER_UPDATE");
    end
    if frame.isplayerframe then
        frame:RegisterUnitEvent("UNIT_ENTERED_VEHICLE", unit);
        frame:RegisterUnitEvent("UNIT_EXITED_VEHICLE", unit);
    end

    if string.find(unit, "boss") then
        frame.updateCastBar = true;
        ns.register_castevents(frame.castbar, unit);
        if ns.options.ShowBossBuff then
            frame.buffcontainer = create_container(frame, unit, ns.filters.buff, "RIGHT", AnchorUtil.FlowDirection.Left,
                AnchorUtil.FlowDirection.Down, fontsize, configs.buffsize, configs.buffcount);
            frame.buffcontainer:SetPoint("RIGHT", frame, "LEFT", -2, 0);
        end
    else
        frame.updateCastBar = false;
    end


    frame.unit = unit;
    ns.unitframes[unit] = frame;

    SecureUnitButton_OnLoad(frame, unit);
    frame:SetAttribute("*type2", "togglemenu");
    frame:RegisterForClicks("AnyUp")
    Mixin(frame, PingableType_UnitFrameMixin);
    frame:SetAttribute("ping-receiver", true);

    if unit == "player" then
        frame:Show();
    else
        RegisterStateDriver(frame, "visibility", "[@" .. unit .. ",exists] show; hide");
    end

    if unit == "focus" or string.find(unit, "boss") then
        frame.bchecktarget = true;
    else
        frame.bchecktarget = false;
    end

    frame.callback = function()
        if not frame:IsShown() then
            return;
        end
        ns.update_unithealth(frame);
        if frame.updateCastBar then
            ns.update_castbar(frame.castbar);
        end
    end

    frame.callback2 = function()
        if not frame:IsShown() then
            return;
        end
        ns.update_unitframe_other(frame);
    end

    ns.update_auras(frame);
    ns.update_unitframe_event(frame);

    frame:SetScript("OnEvent", on_unitevent);
    C_Timer.NewTicker(configs.updaterate, frame.callback);
    C_Timer.NewTicker(configs.updaterate * 2, frame.callback2);
end



local function init_lowhealth()
    local _, class = UnitClass("player");
    local spec = C_SpecializationInfo.GetSpecialization();

    local lowhealthpercent = 0;
    local highhealthpercent = 0;
    do
        if (class == "MAGE") then
            if (C_SpellBook.IsSpellKnown(2948) or C_SpellBook.IsSpellKnown(450746)) then
                lowhealthpercent = 30;
            end

            if (C_SpellBook.IsSpellKnown(205026)) then
                highhealthpercent = 90;
            end
        end

        if (class == "HUNTER") then
            if (C_SpellBook.IsSpellKnown(466930) or C_SpellBook.IsSpellKnown(466932)) then
                highhealthpercent = 80;
                lowhealthpercent = 20;
            elseif (C_SpellBook.IsSpellKnown(53351)) then
                lowhealthpercent = 20;
            end
        end

        if (class == "WARRIOR") then
            if (C_SpellBook.IsSpellKnown(281001)) then
                lowhealthpercent = 35;
            else
                lowhealthpercent = 20;
            end
        end

        if (class == "PRIEST") then
            if (C_SpellBook.IsSpellKnown(32379)) then
                lowhealthpercent = 20;
            end
        end

        if (class == "DEATHKNIGHT") then
            if (C_SpellBook.IsSpellKnown(343294)) then
                lowhealthpercent = 35;
            end
        end

        if (class == "WARLOCK") then
            if (C_SpellBook.IsSpellKnown(17877)) then --어연
                lowhealthpercent = 20;
            end
        end
    end

    if highhealthpercent > 0 and lowhealthpercent > 0 then
        ns.colorcurve = C_CurveUtil.CreateColorCurve();
        ns.colorcurve:SetType(Enum.LuaCurveType.Step);
        ns.colorcurve:AddPoint(highhealthpercent / 100, configs.highhealthcolor);
        ns.colorcurve:AddPoint(lowhealthpercent / 100, CreateColor(0, 0, 0, 1));
        ns.colorcurve:AddPoint(0, configs.lowhealthcolor);
    elseif lowhealthpercent > 0 then
        ns.colorcurve = C_CurveUtil.CreateColorCurve();
        ns.colorcurve:SetType(Enum.LuaCurveType.Step);
        ns.colorcurve:AddPoint(lowhealthpercent / 100, CreateColor(0, 0, 0, 1));
        ns.colorcurve:AddPoint(0, configs.lowhealthcolor);
    elseif highhealthpercent > 0 then
        ns.colorcurve = C_CurveUtil.CreateColorCurve();
        ns.colorcurve:SetType(Enum.LuaCurveType.Step);
        ns.colorcurve:AddPoint(highhealthpercent / 100, configs.highhealthcolor);
        ns.colorcurve:AddPoint(0, CreateColor(0, 0, 0, 1));
    else
        ns.colorcurve = nil;
    end
end


local function init(framelist)
    ns.setup_option();

    framelist.is_simplemode = not ns.options.ShowPortrait;

    framelist.PlayerFrame = CreateFrame("Button", nil, UIParent, "AUFUnitButtonTemplate");
    framelist.TargetFrame = CreateFrame("Button", nil, UIParent, "AUFUnitButtonTemplate");
    framelist.FocusFrame = CreateFrame("Button", nil, UIParent, "AUFUnitButtonTemplate");
    framelist.PetFrame = CreateFrame("Button", nil, UIParent, "AUFUnitButtonTemplate");
    framelist.TargetTargetFrame = CreateFrame("Button", nil, UIParent, "AUFUnitButtonTemplate");
    framelist.FocusTargetFrame = CreateFrame("Button", nil, UIParent, "AUFUnitButtonTemplate");

    local offset = 0;
    local fontoffset = 0;
    if framelist.is_simplemode then
        offset = 5;
        fontoffset = 0;
    end

    create_unitframe(framelist.PlayerFrame, "player", -configs.xpoint, configs.ypoint, ns.options.Width,
        ns.options.Height,
        ns.options.PowerWidth, ns.options.PowerHeight, ns.options.FontSize - fontoffset, false,
        false);
    create_unitframe(framelist.TargetFrame, "target", configs.xpoint, configs.ypoint, ns.options.Width, ns.options
        .Height,
        ns.options.PowerWidth, ns.options.PowerHeight, ns.options.FontSize - fontoffset, false,
        false);
    create_unitframe(framelist.FocusFrame, "focus", configs.xpoint + ns.options.Width, configs.ypoint,
        ns.options.FocusWidth,
        ns.options.FocusHeight,
        ns.options.FocusPowerWidth, ns.options.FocusPowerHeight,
        ns.options.FocusFontSize - fontoffset,
        false, framelist.is_simplemode);
    create_unitframe(framelist.PetFrame, "pet", -configs.xpoint - 50, configs.ypoint - 40 + offset, ns.options.PetWidth,
        ns.options.PetHeight,
        ns.options.PetPowerWidth, ns.options.PetPowerHeight,
        ns.options.PetFontSize - fontoffset,
        true, true);
    create_unitframe(framelist.TargetTargetFrame, "targettarget", configs.xpoint + 50, configs.ypoint - 40 + offset,
        ns.options.PetWidth,
        ns.options.PetHeight,
        ns.options.PetPowerWidth, ns.options.PetPowerHeight, ns.options.PetFontSize - fontoffset, true, true);

    create_unitframe(framelist.FocusTargetFrame, "focustarget", configs.xpoint + ns.options.Width + 26,
        configs.ypoint - 40 + offset,
        ns.options.PetWidth,
        ns.options.PetHeight,
        ns.options.PetPowerWidth, ns.options.PetPowerHeight, ns.options.PetFontSize - fontoffset, true, true);

    framelist.BossFrames = {};
    if (MAX_BOSS_FRAMES) then
        for i = 1, MAX_BOSS_FRAMES do
            framelist.BossFrames[i] = CreateFrame("Button", nil, UIParent, "AUFUnitButtonTemplate");
            create_unitframe(framelist.BossFrames[i], "boss" .. i, configs.xpoint + 200, 140 - (i - 1) * 65,
                ns.options.FocusWidth, ns.options.FocusHeight,
                ns.options.FocusPowerWidth, ns.options.FocusPowerHeight, ns.options.FocusFontSize - fontoffset, false,
                framelist.is_simplemode);
        end
    end


    local libasConfig = LibStub:GetLibrary("LibasConfig", true);

    if libasConfig then
        libasConfig.load_position(framelist.PlayerFrame, "PlayerFrame", AUF_Positions.PlayerFrame);
        libasConfig.load_position(framelist.TargetFrame, "TargetFrame", AUF_Positions.TargetFrame);
        libasConfig.load_position(framelist.FocusFrame, "FocusFrame", AUF_Positions.FocusFrame);
        libasConfig.load_position(framelist.PetFrame, "PetFrame", AUF_Positions.PetFrame);
        libasConfig.load_position(framelist.TargetTargetFrame, "TargetTargetFrame", AUF_Positions.TargetTargetFrame);
        libasConfig.load_position(framelist.FocusTargetFrame, "FocusTargetFrame", AUF_Positions.FocusTargetFrame);

        if (MAX_BOSS_FRAMES) then
            for i = 1, MAX_BOSS_FRAMES do
                libasConfig.load_position(framelist.BossFrames[i], "BossFrame" .. i, AUF_Positions.BossFrames[i]);
            end
        end
    end

    local _, engclass = UnitClass("player");

    if engclass == "EVOKER" or engclass == "DEMONHUNTER" then
        ns.isevoker = true;
    end

    init_lowhealth();
end

local bfirst = true;
local function on_mainevent(self, event, ...)
    if bfirst then
        init(ASMOD_asUnitFrame);
        bfirst = false;
    end

    if event == "PLAYER_ENTERING_WORLD" then
        ns.hide_defaults();
        ns.update_playerunit();
        update_unitframe("player");
    elseif (event == "PLAYER_REGEN_ENABLED" or event == "PLAYER_REGEN_DISABLED") then
        update_unitframe("target");
        update_unitframe("targettarget");
    elseif event == "UNIT_TARGET" then
        local unit = ...;
        if unit == "target" then
            update_unitframe("targettarget");
        else
            update_unitframe("focustarget");
        end
    elseif event == "PLAYER_TARGET_CHANGED" then
        update_unitframe("target");
        update_unitframe("targettarget");
    elseif event == "UNIT_PORTRAIT_UPDATE" then
        local unit = ...;
        update_unitportait(unit);
    elseif event == "PORTRAITS_UPDATED" then
        for unit, _ in pairs(ns.unitframes) do
            update_unitportait(unit);
        end
    elseif event == "PLAYER_FOCUS_CHANGED" then
        update_unitframe("focus");
        update_unitframe("focustarget");
    elseif event == "UNIT_PET" then
        update_unitframe("pet");
    elseif (event == "INSTANCE_ENCOUNTER_ENGAGE_UNIT") then
        for i = 1, MAX_BOSS_FRAMES do
            local unit = "boss" .. i;
            update_unitframe(unit);
        end
    elseif event == "ACTIVE_TALENT_GROUP_CHANGED" or event == "TRAIT_CONFIG_UPDATED" or event == "TRAIT_CONFIG_LIST_UPDATED" then
        init_lowhealth();
    end
end
local main_frame = CreateFrame("Frame");
main_frame:SetScript("OnEvent", on_mainevent)
main_frame:RegisterEvent("PLAYER_ENTERING_WORLD");
main_frame:RegisterEvent("PLAYER_REGEN_ENABLED");
main_frame:RegisterEvent("PLAYER_REGEN_DISABLED");
main_frame:RegisterEvent("UNIT_PORTRAIT_UPDATE");
main_frame:RegisterEvent("PORTRAITS_UPDATED");
main_frame:RegisterEvent("PLAYER_FOCUS_CHANGED");
main_frame:RegisterEvent("INSTANCE_ENCOUNTER_ENGAGE_UNIT");
main_frame:RegisterUnitEvent("UNIT_TARGET", "target", "focus");
main_frame:RegisterUnitEvent("UNIT_PET", "player");
main_frame:RegisterEvent("PLAYER_TARGET_CHANGED");
main_frame:RegisterEvent("TRAIT_CONFIG_UPDATED");
main_frame:RegisterEvent("TRAIT_CONFIG_LIST_UPDATED");
main_frame:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED");
