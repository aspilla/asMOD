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
    ignored_wound_flags = {
        IMMUNE = true,
        MISS = true,
        DODGE = true,
        PARRY = true,
        EVADE = true,
        DEFLECT = true,
        REFLECT = true,
    },
    defense_labels = {
        ABSORB = COMBAT_TEXT_ABSORB or ABSORB or "Absorb",
        BLOCK = COMBAT_TEXT_BLOCK or BLOCK or "Block",
        RESIST = COMBAT_TEXT_RESIST or RESIST or "Resist",
        BLOCK_REDUCED = COMBAT_TEXT_BLOCK or BLOCK or "Block",
    },
};

local mask_physical = (Enum and Enum.Damageclass and Enum.Damageclass.MaskPhysical) or 1;
local issecretvalue = issecretvalue or function() return false; end;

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
    item.start_time = 0;
    item.base_y = 0;
    item.travel_height = 0;
    item.is_crit = false;

    item.anim_group:Stop();
    item.crit_group:Stop();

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

local function add_combat_text(amount, is_heal, r, g, b, is_crit, suffix_label)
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
        local progress = (now - existing.start_time) / configs.scrollduration;
        if progress < 0 then
            progress = 0;
        elseif progress > 1 then
            progress = 1;
        end
        local current_y = existing.base_y + (existing.travel_height * progress);
        if current_y < required_y then
            local push = required_y - current_y;
            existing.base_y = existing.base_y + push;
            existing.fs:SetPoint("BOTTOM", main_frame, "BOTTOM", 0, existing.base_y);
            required_y = required_y + existing.line_height;
        else
            break;
        end
    end

    local fs = item.fs;
    fs:SetTextHeight(is_crit and (font_size + 2) or font_size);
    fs:SetTextColor(r, g, b, 1);

    if suffix_label and not issecretvalue(amount) and (not amount or amount <= 0) then
        fs:SetText(suffix_label);
    else
        local formatted;
        if ns.options.AbbreviateNumber then
            formatted = AbbreviateLargeNumbers(amount);
        else
            formatted = BreakUpLargeNumbers(amount);
        end

        if suffix_label then
            fs:SetFormattedText("-%s - %s", formatted, suffix_label);
        else
            fs:SetFormattedText(is_heal and "+%s" or "-%s", formatted);
        end
    end

    fs:ClearAllPoints();
    fs:SetPoint("BOTTOM", main_frame, "BOTTOM", 0, 0);
    fs:SetAlpha(1);
    fs:Show();

    item.active = true;
    item.start_time = now;
    item.base_y = 0;
    item.travel_height = scroll_height;
    item.is_crit = is_crit;
    item.line_height = new_line_height;

    table.insert(active_list, item);

    item.trans:SetOffset(0, scroll_height);
    item.anim_group:Play();
    if is_crit then
        item.crit_group:Play();
    end
end

local function update_active_unit()
    if UnitHasVehicleUI("player") then
        active_unit = "vehicle";
    else
        active_unit = "player";
    end
end

local function get_damage_color(flag_text, school_mask)
    if flag_text == "BLOCK" or flag_text == "BLOCK_REDUCED" then
        return configs.blockdamagecolor;
    elseif school_mask and school_mask ~= 0 and school_mask ~= mask_physical then
        return configs.spelldamagecolor;
    end
    return configs.damagecolor;
end

local function on_event(self, event, ...)
    if event == "UNIT_COMBAT" then
        local unit_target, action, flag_text, amount, school_mask = ...;
        if unit_target ~= active_unit then
            return;
        end

        if action == "WOUND" then
            if flag_text and configs.ignored_wound_flags[flag_text] then
                return;
            end

            local suffix_label = flag_text and configs.defense_labels[flag_text] or nil;
            if not suffix_label and not issecretvalue(amount) and (not amount or amount <= 0) then
                return;
            end

            local is_crit = (flag_text == "CRITICAL" or flag_text == "CRUSHING");
            local color = get_damage_color(flag_text, school_mask);
            add_combat_text(amount, false, color[1], color[2], color[3], is_crit, suffix_label);
        elseif configs.defense_labels[action] then
            local color = get_damage_color(action, school_mask);
            add_combat_text(amount, false, color[1], color[2], color[3], false, configs.defense_labels[action]);
        elseif action == "HEAL" and ns.options.ShowHeal then
            if not issecretvalue(amount) and (not amount or amount <= 0) then
                return;
            end

            local is_crit = (flag_text == "CRITICAL");
            local color = configs.healcolor;
            add_combat_text(amount, true, color[1], color[2], color[3], is_crit);
        end
    elseif event == "UNIT_ENTERED_VEHICLE" then
        local unit, show_vehicle = ...;
        if unit == "player" then
            active_unit = show_vehicle and "vehicle" or "player";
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
                item.fs:SetTextHeight(item.is_crit and (font_size + 2) or font_size);
                item.line_height = (item.is_crit and (font_size + 2) or font_size) + configs.linepadding;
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

    main_frame:SetFrameStrata("LOW");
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

        local anim_group = fs:CreateAnimationGroup();
        anim_group:SetToFinalAlpha(false);

        local trans = anim_group:CreateAnimation("Translation"); ---@cast trans Translation
        trans:SetOrder(1);
        trans:SetDuration(configs.scrollduration);
        trans:SetOffset(0, scroll_height);
        trans:SetSmoothing("NONE");

        local fade_out = anim_group:CreateAnimation("Alpha"); ---@cast fade_out Alpha
        fade_out:SetOrder(1);
        fade_out:SetStartDelay(configs.fadestarttime);
        fade_out:SetDuration(fade_duration);
        fade_out:SetFromAlpha(1);
        fade_out:SetToAlpha(0);

        local crit_group = fs:CreateAnimationGroup();

        local scale_up = crit_group:CreateAnimation("Scale"); ---@cast scale_up Scale
        scale_up:SetOrder(1);
        scale_up:SetOrigin("CENTER", 0, 0);
        scale_up:SetDuration(configs.critscaletime);
        scale_up:SetScaleFrom(1, 1);
        scale_up:SetScaleTo(configs.critscale, configs.critscale);

        local scale_down = crit_group:CreateAnimation("Scale"); ---@cast scale_down Scale
        scale_down:SetOrder(2);
        scale_down:SetOrigin("CENTER", 0, 0);
        scale_down:SetDuration(crit_shrink_duration);
        scale_down:SetScaleFrom(configs.critscale, configs.critscale);
        scale_down:SetScaleTo(1, 1);

        local item = {
            fs = fs,
            anim_group = anim_group,
            trans = trans,
            crit_group = crit_group,
            active = false,
            start_time = 0,
            base_y = 0,
            travel_height = scroll_height,
            is_crit = false,
            line_height = font_size + configs.linepadding,
        };

        anim_group:SetScript("OnFinished", function()
            release_item(item);
        end);

        text_pool[i] = item;
    end

    local libasconfig = LibStub:GetLibrary("LibasConfig", true);
    if libasconfig then
        libasconfig.load_position(main_frame, "asFixCombatText", AFCT_Position);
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
