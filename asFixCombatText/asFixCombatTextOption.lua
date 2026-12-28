local _, ns = ...;

local Options_Default = {
    Version = 261228,
    FontSize = 14,
    Font = 1,
    ScrollHeight = 200,
    AbbreviateNumber = false,
    ShowHeal = false,
};

local Option_Order = {
    "FontSize",
    "Font",
    "ScrollHeight",
    "AbbreviateNumber",
    "ShowHeal",
};

local L = {
    FontSize = "Font Size",
    Font = "Font",
    ScrollHeight = "Scroll Height",
    AbbreviateNumber = "Abbreviate Large Numbers",
    ShowHeal = "Show Incoming Heals",
};

if GetLocale() == "koKR" then
    L = {
        FontSize = "폰트 크기",
        Font = "폰트",
        ScrollHeight = "스크롤 높이",
        AbbreviateNumber = "큰 숫자 축약 표시",
        ShowHeal = "받은 치유량 표시",
    };
end

ns.options = CopyTable(Options_Default);
local tempoption = {};

function ns.setup_option()
    local function OnSettingChanged(_, setting, value)
        local cvar_name = setting:GetVariable();
        local variable_start_index = string.find(cvar_name, "_") + 1;
        local variable = string.sub(cvar_name, variable_start_index);
        AFCT_Options[variable] = value;
        ns.options[variable] = value;

        if ns.update_options then
            ns.update_options();
        end
        if ns.show_test_damage then
            ns.show_test_damage(variable == "ShowHeal" and value == true);
        end
    end

    local category = Settings.RegisterVerticalLayoutCategory("asFixCombatText");
    if not category then
        return;
    end

    if AFCT_Options == nil or Options_Default.Version ~= AFCT_Options.Version then
        AFCT_Options = CopyTable(Options_Default);
    end

    if AFCT_Position == nil then
        AFCT_Position = {};
    end

    for variable, defaultValue in pairs(Options_Default) do
        if AFCT_Options[variable] == nil then
            AFCT_Options[variable] = defaultValue;
        end
    end

    ns.options = CopyTable(AFCT_Options);

    for _, variable in ipairs(Option_Order) do
        local cvar_name = "asFixCombatText_" .. variable;
        local tooltip = "";
        local defaultValue = Options_Default[variable];
        local currentValue = AFCT_Options[variable];
        local label = L[variable] or variable;

        if variable == "Font" then
            local function GetOptions()
                local container = Settings.CreateControlTextContainer();
                container:Add(1, "STANDARD_TEXT_FONT");
                container:Add(2, "UNIT_NAME_FONT");
                container:Add(3, "DAMAGE_TEXT_FONT");
                return container:GetData();
            end

            local setting = Settings.RegisterAddOnSetting(category, cvar_name, variable, tempoption,
                type(defaultValue), label, defaultValue);
            Settings.CreateDropdown(category, setting, GetOptions, tooltip);
            Settings.SetValue(cvar_name, currentValue);
            Settings.SetOnValueChangedCallback(cvar_name, OnSettingChanged);
        elseif variable == "FontSize" then
            local setting = Settings.RegisterAddOnSetting(category, cvar_name, variable, tempoption,
                type(defaultValue), label, defaultValue);
            local options = Settings.CreateSliderOptions(8, 40, 1);
            options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right);
            Settings.CreateSlider(category, setting, options, tooltip);
            Settings.SetValue(cvar_name, currentValue);
            Settings.SetOnValueChangedCallback(cvar_name, OnSettingChanged);
        elseif variable == "ScrollHeight" then
            local setting = Settings.RegisterAddOnSetting(category, cvar_name, variable, tempoption,
                type(defaultValue), label, defaultValue);
            local options = Settings.CreateSliderOptions(100, 400, 10);
            options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right);
            Settings.CreateSlider(category, setting, options, tooltip);
            Settings.SetValue(cvar_name, currentValue);
            Settings.SetOnValueChangedCallback(cvar_name, OnSettingChanged);
        else
            local setting = Settings.RegisterAddOnSetting(category, cvar_name, variable, tempoption,
                type(defaultValue), label, defaultValue);
            Settings.CreateCheckboxWithOptions(category, setting, nil, tooltip);
            Settings.SetValue(cvar_name, currentValue);
            Settings.SetOnValueChangedCallback(cvar_name, OnSettingChanged);
        end
    end

    Settings.RegisterAddOnCategory(category);
end
