local _, ns = ...;
local Options_Default = {
    version = 260805,
    CombatAlphaChange = true,
    ShowTrinkets = false,
    TrinketSize = 28,
    ShowItems = true,
    ItemSize = 28,
    ShowSpells = true,
    SpellSize = 28,
    MillisecondsThreshold = 3,
    ShowHotKey = true,
};

local L = {
    CombatAlphaChange = "Adjusts transparency when out of combat.",
    ShowTrinkets = "Toggle display of trinket/racial cooldowns.",
    TrinketSize = "Icon size for trinket/racial cooldowns.",
    ShowItems = "Toggle display of potion/Healthstone cooldowns.",
    ItemSize = "Icon size for potion/Healthstone cooldowns.",
    ShowSpells = "Toggle display of skill cooldown tracking.",
    SpellSize = "Icon size for skill cooldown tracking.",
    ShowHotKey = "Display hotkey",
    MillisecondsThreshold =
    "The time threshold at which the remaining cooldown begins displaying in 0.1-second increments.",
    SpellList = "Defensive Spell List",
    SpellID = "Spell Id",
    Priority = "Priority",
    LoadDefault = "Load Default",
    Add = "Add",
    Remove = "Remove",
    CurrentSpec = "Specialization: ",
}


if GetLocale() == "koKR" then
    L = {
        ReadyAlertSize = "스킬 사용가능 알림 아이콘 크기",
        CombatAlphaChange = "비전투시 투명도 변경",
        ShowTrinkets = "장신구/종특 쿨 표시 여부",
        TrinketSize = "장신구/종특 쿨 사이즈",
        ShowItems = "물약/생석 쿨 표시 여부",
        ItemSize = "물약/생석 쿨 사이즈",
        ShowSpells = "스킬 쿨 추적 표시 여부",
        SpellSize = "스킬 쿨 추적 사이즈",
        ShowHotKey = "단축키 표시 여부",
        MillisecondsThreshold = "남은 쿨을 0.1초 단위로 보여줄 최소 시간",
        SpellList = "생존기 스킬 목록",
        SpellID = "스킬 번호(Spell Id)",
        Priority = "우선 순위",
        LoadDefault = "기본 설정",
        Add = "추가",
        Remove = "제거",
        CurrentSpec = "전문화: ",
    }
end
local Options_DefaultSpells = {

    -- Hunter
    [186265] = 3,
    [264735] = 2,
    [109304] = 1,

    --Warlock
    [6789] = 1,
    [108416] = 2,
    [104773] = 3,

    --Mage
    [55342] = 1,
    [342245] = 2,
    [11426] = 3,
    [235313] = 3,
    [235450] = 3,
    [45438] = 4,

    --Warrior
    [184364] = 3,
    [118038] = 3,
    [23920] = 2,
    [202168] = 1,

    --Rogue
    [185311] = 1,
    [1966] = 2,
    [31224] = 3,
    [5277] = 4,

    --DH
    [198589] = 1,
    [196718] = 2,

    --Druid

    [22842] = 1,
    [22812] = 2,
    [61336] = 3,

    --Shaman
    [108271] = 2,
    [198103] = 3,

    --DN
    [48743] = 1,
    [48707] = 2,
    [48792] = 3,
    [51052] = 4,

    --Paladin
    [642] = 4,
    [498] = 3,
    [403876] = 3,
    [633] = 2,
    [1022] = 1,

    --Evoker
    [374251] = 1,
    [363916] = 2,


    --Priest
    [19236] = 1,
    [47585] = 2,

    --Monk
    [122470] = 2,
    [115203] = 3,
}

ns.options = CopyTable(Options_Default);
ns.show_list = {};
ns.option_initialized = false;

local tempoption = {};

---@class ACDBBuffPanel : Frame
---@field title? FontString
---@field specText? FontString
---@field bufflisttext? FontString
---@field scrollframe? ScrollFrame
---@field scrollchild? Frame

ns.buffpanel = CreateFrame("Frame") --[[@as ACDBBuffPanel]]

function ns.get_current_spec_id()
    local specIndex = C_SpecializationInfo.GetSpecialization();
    if specIndex and specIndex > 0 then
        local specID = C_SpecializationInfo.GetSpecializationInfo(specIndex);
        if specID and specID > 0 then
            return specID;
        end
    end
    return 1;
end

function ns.get_current_spec_name()
    local specIndex = C_SpecializationInfo.GetSpecialization();
    if specIndex and specIndex > 0 then
        local _, name = C_SpecializationInfo.GetSpecializationInfo(specIndex);
        if name and name ~= "" then
            return name;
        end
    end
    return SPECIALIZATION or "Specialization";
end

local function migrate_spelllist()
    if type(ACDB_Spelllist) ~= "table" then
        ACDB_Spelllist = {};
        return;
    end

    local is_legacy = false;
    for _, v in pairs(ACDB_Spelllist) do
        if type(v) ~= "table" then
            is_legacy = true;
            break;
        end
    end

    if is_legacy then
        local legacy = CopyTable(ACDB_Spelllist);
        ACDB_Spelllist = {};
        local _, _, classID = UnitClass("player");
        if classID then
            local numSpecs = C_SpecializationInfo.GetNumSpecializationsForClassID(classID);
            for i = 1, numSpecs do
                local specID = GetSpecializationInfoForClassID(classID, i);
                if specID and specID > 0 then
                    ACDB_Spelllist[specID] = CopyTable(legacy);
                end
            end
        end
        local currSpecID = ns.get_current_spec_id();
        if not ACDB_Spelllist[currSpecID] then
            ACDB_Spelllist[currSpecID] = CopyTable(legacy);
        end
    end
end

function ns.get_spec_spelllist()
    local specID = ns.get_current_spec_id();
    if type(ACDB_Spelllist) ~= "table" then
        ACDB_Spelllist = {};
    end
    if type(ACDB_Spelllist[specID]) ~= "table" then
        ACDB_Spelllist[specID] = CopyTable(Options_DefaultSpells);
    end
    return ACDB_Spelllist[specID], specID;
end

function ns.load_spec_spelllist()
    local specList = ns.get_spec_spelllist();
    ns.show_list = CopyTable(specList);
    ns.refresh_list();
end

function ns.refresh_list()
    if ns.buffpanel.specText then
        local specName = ns.get_current_spec_name();
        ns.buffpanel.specText:SetText(L.CurrentSpec .. "|cffffd100" .. specName .. "|r");
    end
    if ns.buffpanel.bufflisttext then
        local text = "";
        for id, value in pairs(ns.show_list) do
            local _, name, _, icon = ns.get_spellinfo(id)

            if name then
                text = text .. value .. " |T" .. icon .. ":0|t " .. name .. " " .. id .. "\n";
            end
        end

        ns.buffpanel.bufflisttext:SetText(text);
    end
end

local function SetupSubOption(panel, titlename)
    local curr_y = -15;
    local y_adder = -40;

    if panel.scrollframe then
        panel.scrollframe:Hide()
        panel.scrollframe:UnregisterAllEvents()
        panel.scrollframe = nil;
    end

    if not panel.title then
        panel.title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
        panel.title:SetPoint("TOP")
    end
    panel.title:SetText(titlename)

    if not panel.specText then
        panel.specText = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        panel.specText:SetPoint("TOP", panel.title, "BOTTOM", 0, -4)
    end

    panel.scrollframe = CreateFrame("ScrollFrame", nil, panel, "UIPanelScrollFrameTemplate")
    panel.scrollframe:SetPoint("TOPLEFT", 3, -40)
    panel.scrollframe:SetPoint("BOTTOMRIGHT", -27, 4)

    -- Create the scrolling child frame, set its width to fit, and give it an arbitrary minimum height (such as 1)
    panel.scrollchild = CreateFrame("Frame")
    panel.scrollframe:SetScrollChild(panel.scrollchild)
    panel.scrollchild:SetWidth(600)
    panel.scrollchild:SetHeight(1)

    local localeTexts = { L.SpellID, L.Priority };

    local x = 10;

    local title = panel.scrollchild:CreateFontString(nil, "ARTWORK", "GameFontNormal");
    title:SetPoint("TOPLEFT", x, curr_y);
    title:SetText(localeTexts[1]);

    x = 200;

    title = panel.scrollchild:CreateFontString(nil, "ARTWORK", "GameFontNormal");
    title:SetPoint("TOPLEFT", x, curr_y);
    title:SetText(localeTexts[2]);

    x = 350;

    local btn0 = CreateFrame("Button", nil, panel.scrollchild, "UIPanelButtonTemplate")
    btn0:SetPoint("LEFT", panel.scrollchild, "TOPLEFT", x, curr_y)
    btn0:SetText(L.LoadDefault)
    btn0:SetWidth(100)
    btn0:SetScript("OnClick", function()
        local _, specID = ns.get_spec_spelllist();
        ACDB_Spelllist[specID] = CopyTable(Options_DefaultSpells);
        ns.show_list = CopyTable(ACDB_Spelllist[specID]);
        ns.scan_spells();
        ns.refresh_list();
    end);


    curr_y = curr_y + y_adder;



    local x = 10;

    local editBox = CreateFrame("EditBox", nil, panel.scrollchild)
    do
        local editBoxLeft = editBox:CreateTexture(nil, "BACKGROUND")
        editBoxLeft:SetTexture(130959) --"Interface\\ChatFrame\\UI-ChatInputBorder-Left"
        editBoxLeft:SetHeight(32)
        editBoxLeft:SetWidth(32)
        editBoxLeft:SetPoint("LEFT", -14, 0)
        editBoxLeft:SetTexCoord(0, 0.125, 0, 1)
        local editBoxRight = editBox:CreateTexture(nil, "BACKGROUND")
        editBoxRight:SetTexture(130960) --"Interface\\ChatFrame\\UI-ChatInputBorder-Right"
        editBoxRight:SetHeight(32)
        editBoxRight:SetWidth(32)
        editBoxRight:SetPoint("RIGHT", 6, 0)
        editBoxRight:SetTexCoord(0.875, 1, 0, 1)
        local editBoxMiddle = editBox:CreateTexture(nil, "BACKGROUND")
        editBoxMiddle:SetTexture(130960) --"Interface\\ChatFrame\\UI-ChatInputBorder-Right"
        editBoxMiddle:SetHeight(32)
        editBoxMiddle:SetWidth(1)
        editBoxMiddle:SetPoint("LEFT", editBoxLeft, "RIGHT")
        editBoxMiddle:SetPoint("RIGHT", editBoxRight, "LEFT")
        editBoxMiddle:SetTexCoord(0, 0.9375, 0, 1)
    end

    --editBox:HookScript("OnTextChanged", function() end);
    editBox:SetHeight(32)
    editBox:SetWidth(150)
    editBox:SetPoint("LEFT", panel.scrollchild, "TOPLEFT", x, curr_y)
    editBox:SetFontObject("GameFontHighlight")
    editBox:SetMultiLine(false);
    editBox:SetMaxLetters(20);
    editBox:SetText("");
    editBox:SetAutoFocus(false);
    editBox:ClearFocus();
    editBox:SetTextInsets(0, 0, 0, 1);
    editBox:SetNumeric(true);
    editBox:Show();
    editBox:SetCursorPosition(0);
    x = x + 150;


    local dropDown = CreateFrame("Frame", nil, panel.scrollchild, "UIDropDownMenuTemplate")
    dropDown:SetPoint("LEFT", panel.scrollchild, "TOPLEFT", x, curr_y)
    UIDropDownMenu_SetWidth(dropDown, 100) -- Use in place of dropDown:SetWidth

    local dropdownOptions = {
        { text = "Priority 1", value = 1 },
        { text = "Priority 2", value = 2 },
        { text = "Priority 3", value = 3 },
        { text = "Priority 4", value = 4 },
        { text = "Priority 5", value = 5 },
    };


    UIDropDownMenu_Initialize(dropDown, function(self, level)
        for _, option in ipairs(dropdownOptions) do
            local info = UIDropDownMenu_CreateInfo()
            info.text = option.text
            info.value = option.value
            info.disabled = option.disabled
            local function Dropdown_OnClick()
                UIDropDownMenu_SetSelectedValue(dropDown, option.value);
            end
            info.func = Dropdown_OnClick;
            UIDropDownMenu_AddButton(info, level)
        end
        UIDropDownMenu_SetSelectedValue(dropDown, 0);
    end);

    x = x + 150;

    local btn = CreateFrame("Button", nil, panel.scrollchild, "UIPanelButtonTemplate")
    btn:SetPoint("LEFT", panel.scrollchild, "TOPLEFT", x, curr_y)
    btn:SetText(L.Add)
    btn:SetWidth(100)
    btn:SetScript("OnClick", function()
        local newspell = editBox:GetNumber();
        local newtype = tonumber(UIDropDownMenu_GetSelectedValue(dropDown)) or 0;
        if newspell and newspell > 0 then
            local specList = ns.get_spec_spelllist();
            specList[newspell] = newtype;
            ns.show_list[newspell] = newtype;
            ns.scan_spells();
            ns.refresh_list();
        end
    end);

    x = x + 120;

    local btn2 = CreateFrame("Button", nil, panel.scrollchild, "UIPanelButtonTemplate")
    btn2:SetPoint("LEFT", panel.scrollchild, "TOPLEFT", x, curr_y)
    btn2:SetText(L.Remove)
    btn2:SetWidth(100)
    btn2:SetScript("OnClick", function()
        local newspell = editBox:GetNumber();
        if newspell and newspell > 0 then
            local specList = ns.get_spec_spelllist();
            specList[newspell] = nil;
            ns.show_list[newspell] = nil;
            ns.scan_spells();
            ns.refresh_list();
        end
    end);


    curr_y = curr_y + y_adder;

    panel.bufflisttext = panel.scrollchild:CreateFontString(nil, "ARTWORK", "GameFontNormal");
    panel.bufflisttext:SetFont(STANDARD_TEXT_FONT, 20, "THICKOUTLINE");
    panel.bufflisttext:SetPoint("TOPLEFT", 10, curr_y);
    panel.bufflisttext:SetTextColor(1, 1, 1);
    panel.bufflisttext:SetJustifyH("LEFT");
    panel.bufflisttext:Show();

    panel:SetScript("OnShow", function()
        ns.load_spec_spelllist();
    end);

    ns.scan_spells();
    ns.refresh_list();
end

local bupdated = false;
function ns.setup_option()
    local function OnSettingChanged(_, setting, value)
        local function get_variable_from_cvar_name(cvar_name)
            local variable_start_index = string.find(cvar_name, "_") + 1
            local variable = string.sub(cvar_name, variable_start_index)
            return variable
        end

        local cvar_name = setting:GetVariable()
        local variable = get_variable_from_cvar_name(cvar_name)
        ACDB_Options[variable] = value;
        ns.options[variable] = value;
        bupdated = true;
    end

    local category = Settings.RegisterVerticalLayoutCategory("asCooldownButton");
    local subcategory, subcategoryLayout = Settings.RegisterCanvasLayoutSubcategory(category, ns.buffpanel, L.SpellList);

    if ACDB_Options == nil or ACDB_Options.version ~= Options_Default.version then
        ACDB_Options = {};
        ACDB_Options = CopyTable(Options_Default);
        ACDB_Spelllist = {};
        ACDB_Positions_1 = {};
        ACDB_Positions_2 = {};
        ACDB_Positions_3 = {};
    end

    migrate_spelllist();

    if ACDB_Positions_1 == nil then
        ACDB_Positions_1 = {};
    end

    if ACDB_Positions_2 == nil then
        ACDB_Positions_2 = {};
    end

    if ACDB_Positions_3 == nil then
        ACDB_Positions_3 = {};
    end

    ns.options = CopyTable(ACDB_Options);
    ns.option_initialized = true;
    ns.load_spec_spelllist();

    for variable, _ in pairs(Options_Default) do
        if variable ~= "version" then
            local name = variable;
            local cvar_name = "asCooldownButton_" .. variable;
            local tooltip = ""
            if ACDB_Options[variable] == nil then
                ACDB_Options[variable] = Options_Default[variable];
                ns.options[variable] = Options_Default[variable];
            end
            local defaultValue = Options_Default[variable];
            local currentValue = ACDB_Options[variable];

            if name == "MillisecondsThreshold" then
                local setting = Settings.RegisterAddOnSetting(category, cvar_name, variable, tempoption,
                    type(defaultValue), L[name], defaultValue);
                local options = Settings.CreateSliderOptions(0, 10, 1);
                options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right);
                Settings.CreateSlider(category, setting, options, tooltip);
                Settings.SetValue(cvar_name, currentValue);
                Settings.SetOnValueChangedCallback(cvar_name, OnSettingChanged);
                Settings.SetOnValueChangedCallback(cvar_name, OnSettingChanged);
            elseif tonumber(defaultValue) ~= nil then
                local setting = Settings.RegisterAddOnSetting(category, cvar_name, variable, tempoption,
                    type(defaultValue), L[name], defaultValue);
                local options = Settings.CreateSliderOptions(0, 400, 1);
                options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right);
                Settings.CreateSlider(category, setting, options, tooltip);
                Settings.SetValue(cvar_name, currentValue);
                Settings.SetOnValueChangedCallback(cvar_name, OnSettingChanged);
            else
                local setting = Settings.RegisterAddOnSetting(category, cvar_name, variable, tempoption,
                    type(defaultValue),
                    L[name], defaultValue);
                Settings.CreateCheckboxWithOptions(category, setting, nil, tooltip);
                Settings.SetValue(cvar_name, currentValue);
                Settings.SetOnValueChangedCallback(cvar_name, OnSettingChanged);
            end
        end
    end

    Settings.RegisterAddOnCategory(category)

    SetupSubOption(ns.buffpanel, L.SpellList);
    EventRegistry:RegisterCallback("SettingsPanel.OnHide", function()
        if bupdated then
            if (GetLocale() == "koKR") then
                DEFAULT_CHAT_FRAME:AddMessage("asMOD 옵션이 변경 되었습니다. `/reload`로 UI 재시작 필요.");
            else
                DEFAULT_CHAT_FRAME:AddMessage("asMOD Options are changed. UI reload is required, using `/reload`.");
            end
        end

    end);
end
