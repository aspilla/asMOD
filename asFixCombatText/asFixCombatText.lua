local _, ns = ...;

local configs = {
    maxtexts = 10,
    scrollduration = 1.9,
    fadestarttime = 1.3,
    critscaletime = 0.06,
    critshrinktime = 0.22,
    critscale = 1.25,
    linepadding = 4,
    width = 120,
    xpoint = -250,
    ypoint = 550,
    fontoutline = "OUTLINE",
    damagecolor = { 1, 0.1, 0.1 },
    spelldamagecolor = { 0.79, 0.3, 0.85 },
    blockdamagecolor = { 1, 0.3, 0.3 },
    healcolor = { 0.1, 1, 0.1 },
    fonts = {
        [1] = STANDARD_TEXT_FONT,
        [2] = UNIT_NAME_FONT,
        [3] = DAMAGE_TEXT_FONT,
    },
};

local MASK_PHYSICAL = (Enum and Enum.Damageclass and Enum.Damageclass.MaskPhysical) or 1;
local issecretvalue = issecretvalue or function() return false; end;

local IGNORED_WOUND_FLAGS = {
    ABSORB = true,
    BLOCK = true,
    RESIST = true,
    IMMUNE = true,
    MISS = true,
    DODGE = true,
    PARRY = true,
    EVADE = true,
    DEFLECT = true,
    REFLECT = true,
};

local main_frame = CreateFrame("Frame", "asFixCombatTextFrame", UIParent);
local active_unit = "player";
local text_pool = {};
local active_list = {};

local function get_font_path()
    return configs.fonts[ns.options.Font] or STANDARD_TEXT_FONT;
end

local function release_item(item, active_index)
    if not item.active and not active_index then
        return;
    end

    item.active = false;
    item.startTime = 0;
    item.baseY = 0;
    item.travelHeight = 0;
    item.isCrit = false;

    item.animGroup:Stop();
    item.critGroup:Stop();

    local fs = item.fs;
    fs:Hide();
    fs:SetAlpha(0);
    if fs.ClearText then
        fs:ClearText();
    else
        fs:SetText("");
    end

    if active_index then
        table.remove(active_list, active_index);
    else
        for i = 1, #active_list do
            if active_list[i] == item then
                table.remove(active_list, i);
                break;
            end
        end
    end
end

local function acquire_item()
    if #active_list >= configs.maxtexts then
        local oldest = active_list[1];
        release_item(oldest, 1);
        return oldest;
    end

    for i = 1, configs.maxtexts do
        local item = text_pool[i];
        if not item.active then
            return item;
        end
    end

    return nil;
end

local function add_combat_text(amount, is_heal, r, g, b, is_crit)
    local item = acquire_item();
    if not item then
        return;
    end

    local now = GetTime();
    local font_size = ns.options.FontSize or 14;
    local scroll_height = ns.options.ScrollHeight or 200;
    local new_line_height = (is_crit and (font_size + 2) or font_size) + configs.linepadding;

    -- Prevent overlapping with existing texts by pushing their base anchor upward if needed
    local required_y = new_line_height;
    for i = #active_list, 1, -1 do
        local existing = active_list[i];
        local progress = (now - existing.startTime) / configs.scrollduration;
        if progress < 0 then
            progress = 0;
        elseif progress > 1 then
            progress = 1;
        end
        local current_y = existing.baseY + (existing.travelHeight * progress);
        if current_y < required_y then
            local push = required_y - current_y;
            existing.baseY = existing.baseY + push;
            existing.fs:SetPoint("BOTTOM", main_frame, "BOTTOM", 0, existing.baseY);
            required_y = required_y + existing.lineHeight;
        else
            break;
        end
    end

    local formatted;
    if ns.options.AbbreviateNumber then
        formatted = AbbreviateLargeNumbers(amount);
    else
        formatted = BreakUpLargeNumbers(amount);
    end

    local fs = item.fs;
    fs:SetTextHeight(is_crit and (font_size + 2) or font_size);
    fs:SetTextColor(r, g, b, 1);
    fs:SetFormattedText(is_heal and "+%s" or "-%s", formatted);
    fs:ClearAllPoints();
    fs:SetPoint("BOTTOM", main_frame, "BOTTOM", 0, 0);
    fs:SetAlpha(1);
    fs:Show();

    item.active = true;
    item.startTime = now;
    item.baseY = 0;
    item.travelHeight = scroll_height;
    item.isCrit = is_crit;
    item.lineHeight = new_line_height;

    table.insert(active_list, item);

    item.trans:SetOffset(0, scroll_height);
    item.animGroup:Play();
    if is_crit then
        item.critGroup:Play();
    end
end

local function update_active_unit()
    if UnitHasVehicleUI("player") then
        active_unit = "vehicle";
    else
        active_unit = "player";
    end
end

local function on_event(self, event, ...)
    if event == "UNIT_COMBAT" then
        local unitTarget, action, flagText, amount, schoolMask = ...;
        if unitTarget ~= active_unit then
            return;
        end

        if action == "WOUND" then
            if flagText and IGNORED_WOUND_FLAGS[flagText] then
                return;
            end
            if not issecretvalue(amount) and (not amount or amount <= 0) then
                return;
            end

            local is_crit = (flagText == "CRITICAL" or flagText == "CRUSHING");
            local color;
            if flagText == "BLOCK_REDUCED" then
                color = configs.blockdamagecolor;
            elseif schoolMask and schoolMask ~= 0 and schoolMask ~= MASK_PHYSICAL then
                color = configs.spelldamagecolor;
            else
                color = configs.damagecolor;
            end

            add_combat_text(amount, false, color[1], color[2], color[3], is_crit);
        elseif action == "HEAL" and ns.options.ShowHeal then
            if not issecretvalue(amount) and (not amount or amount <= 0) then
                return;
            end

            local is_crit = (flagText == "CRITICAL");
            local color = configs.healcolor;
            add_combat_text(amount, true, color[1], color[2], color[3], is_crit);
        end
    elseif event == "UNIT_ENTERED_VEHICLE" then
        local unit, showVehicle = ...;
        if unit == "player" then
            active_unit = showVehicle and "vehicle" or "player";
        end
    elseif event == "UNIT_EXITING_VEHICLE" or event == "UNIT_EXITED_VEHICLE" then
        local unit = ...;
        if unit == "player" then
            active_unit = "player";
        end
    else
        update_active_unit();
    end
end

function ns.update_options()
    local font_path = get_font_path();
    local font_size = ns.options.FontSize or 14;
    local scroll_height = ns.options.ScrollHeight or 200;

    main_frame:SetHeight(scroll_height);

    for i = 1, configs.maxtexts do
        local item = text_pool[i];
        if item and item.fs then
            item.fs:SetFont(font_path, font_size, configs.fontoutline);
            if item.active then
                item.fs:SetTextHeight(item.isCrit and (font_size + 2) or font_size);
                item.lineHeight = (item.isCrit and (font_size + 2) or font_size) + configs.linepadding;
            end
        end
    end
end

local test_toggle = false;
function ns.show_test_damage(is_heal)
    if is_heal then
        local color = configs.healcolor;
        add_combat_text(12345, true, color[1], color[2], color[3], false);
        return;
    end
    test_toggle = not test_toggle;
    local color = test_toggle and configs.damagecolor or configs.spelldamagecolor;
    add_combat_text(12345, false, color[1], color[2], color[3], test_toggle);
end

local function check_default_combattext()
    if C_CVar and C_CVar.GetCVarBool("enableFloatingCombatText") then
        if GetLocale() == "koKR" then
            DEFAULT_CHAT_FRAME:AddMessage("|cffff3399asFixCombatText|r: 와우 기본 전투 상황 알림 스크롤이 켜져 있습니다. 중복 표시를 피하려면 ESC > 설정 > 전투에서 '나에 대한 전투 상황 알림 스크롤'을 꺼주세요.");
        else
            DEFAULT_CHAT_FRAME:AddMessage("|cffff3399asFixCombatText|r: Default Floating Combat Text is enabled. To avoid duplicates, disable 'Scrolling Combat Text for Self' in ESC > Options > Combat.");
        end
    end
end

local function init()
    ns.setup_option();

    main_frame:SetFrameStrata("MEDIUM");
    main_frame:SetSize(configs.width, ns.options.ScrollHeight or 200);
    main_frame:SetPoint("CENTER", UIParent, "BOTTOM", configs.xpoint, configs.ypoint);
    main_frame:Show();

    local font_path = get_font_path();
    local font_size = ns.options.FontSize or 14;
    local scroll_height = ns.options.ScrollHeight or 200;
    local fade_duration = configs.scrollduration - configs.fadestarttime;
    local crit_shrink_duration = configs.critshrinktime - configs.critscaletime;

    for i = 1, configs.maxtexts do
        local fs = main_frame:CreateFontString(nil, "OVERLAY");
        fs:SetFont(font_path, font_size, configs.fontoutline);
        fs:SetJustifyH("CENTER");
        fs:SetAlpha(0);
        fs:Hide();

        local animGroup = fs:CreateAnimationGroup();
        animGroup:SetToFinalAlpha(false);

        local trans = animGroup:CreateAnimation("Translation"); ---@cast trans Translation
        trans:SetOrder(1);
        trans:SetDuration(configs.scrollduration);
        trans:SetOffset(0, scroll_height);
        trans:SetSmoothing("NONE");

        local fadeOut = animGroup:CreateAnimation("Alpha"); ---@cast fadeOut Alpha
        fadeOut:SetOrder(1);
        fadeOut:SetStartDelay(configs.fadestarttime);
        fadeOut:SetDuration(fade_duration);
        fadeOut:SetFromAlpha(1);
        fadeOut:SetToAlpha(0);

        local critGroup = fs:CreateAnimationGroup();

        local scaleUp = critGroup:CreateAnimation("Scale"); ---@cast scaleUp Scale
        scaleUp:SetOrder(1);
        scaleUp:SetOrigin("CENTER", 0, 0);
        scaleUp:SetDuration(configs.critscaletime);
        scaleUp:SetScaleFrom(1, 1);
        scaleUp:SetScaleTo(configs.critscale, configs.critscale);

        local scaleDown = critGroup:CreateAnimation("Scale"); ---@cast scaleDown Scale
        scaleDown:SetOrder(2);
        scaleDown:SetOrigin("CENTER", 0, 0);
        scaleDown:SetDuration(crit_shrink_duration);
        scaleDown:SetScaleFrom(configs.critscale, configs.critscale);
        scaleDown:SetScaleTo(1, 1);

        local item = {
            fs = fs,
            animGroup = animGroup,
            trans = trans,
            critGroup = critGroup,
            active = false,
            startTime = 0,
            baseY = 0,
            travelHeight = scroll_height,
            isCrit = false,
            lineHeight = font_size + configs.linepadding,
        };

        animGroup:SetScript("OnFinished", function()
            release_item(item);
        end);

        text_pool[i] = item;
    end

    local libasConfig = LibStub:GetLibrary("LibasConfig", true);
    if libasConfig then
        libasConfig.load_position(main_frame, "asFixCombatText", AFCT_Position);
    end

    update_active_unit();

    main_frame:RegisterUnitEvent("UNIT_COMBAT", "player", "vehicle");
    main_frame:RegisterUnitEvent("UNIT_ENTERED_VEHICLE", "player");
    main_frame:RegisterUnitEvent("UNIT_EXITING_VEHICLE", "player");
    main_frame:RegisterUnitEvent("UNIT_EXITED_VEHICLE", "player");
    main_frame:RegisterEvent("PLAYER_ENTERING_WORLD");
    main_frame:SetScript("OnEvent", on_event);

    check_default_combattext();
end

C_Timer.After(0.5, init);
