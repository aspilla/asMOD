local _, ns = ...;

local options_default = {
    Version = 261228,
    FontSize = 14,
    Font = 1,
    ScrollHeight = 200,
    AbbreviateNumber = false,
    ShowHeal = false,
};

local option_order = {
    "FontSize",
    "Font",
    "ScrollHeight",
    "AbbreviateNumber",
    "ShowHeal",
};

local locale_text = {
    FontSize = "Font Size",
    Font = "Font",
    ScrollHeight = "Scroll Height",
    AbbreviateNumber = "Abbreviate Large Numbers",
    ShowHeal = "Show Incoming Heals",
};

if GetLocale() == "koKR" then
    locale_text = {
        FontSize = "폰트 크기",
        Font = "폰트",
        ScrollHeight = "스크롤 높이",
        AbbreviateNumber = "큰 숫자 축약 표시",
        ShowHeal = "받은 치유량 표시",
    };
end

ns.options = CopyTable(options_default);
local tempoption = {};

function ns.setup_option()
    local function on_setting_changed(_, setting, value)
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

    if AFCT_Options == nil or options_default.Version ~= AFCT_Options.Version then
        AFCT_Options = CopyTable(options_default);
    end

    if AFCT_Position == nil then
        AFCT_Position = {};
    end

    for variable, default_value in pairs(options_default) do
        if AFCT_Options[variable] == nil then
            AFCT_Options[variable] = default_value;
        end
    end

    ns.options = CopyTable(AFCT_Options);

    for _, variable in ipairs(option_order) do
        local cvar_name = "asFixCombatText_" .. variable;
        local tooltip = "";
        local default_value = options_default[variable];
        local current_value = AFCT_Options[variable];
        local label = locale_text[variable] or variable;

        if variable == "Font" then
            local function get_options()
                local container = Settings.CreateControlTextContainer();
                container:Add(1, "STANDARD_TEXT_FONT");
                container:Add(2, "UNIT_NAME_FONT");
                container:Add(3, "DAMAGE_TEXT_FONT");
                return container:GetData();
            end

            local setting = Settings.RegisterAddOnSetting(category, cvar_name, variable, tempoption,
                type(default_value), label, default_value);
            Settings.CreateDropdown(category, setting, get_options, tooltip);
            Settings.SetValue(cvar_name, current_value);
            Settings.SetOnValueChangedCallback(cvar_name, on_setting_changed);
        elseif variable == "FontSize" then
            local setting = Settings.RegisterAddOnSetting(category, cvar_name, variable, tempoption,
                type(default_value), label, default_value);
            local options = Settings.CreateSliderOptions(8, 40, 1);
            options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right);
            Settings.CreateSlider(category, setting, options, tooltip);
            Settings.SetValue(cvar_name, current_value);
            Settings.SetOnValueChangedCallback(cvar_name, on_setting_changed);
        elseif variable == "ScrollHeight" then
            local setting = Settings.RegisterAddOnSetting(category, cvar_name, variable, tempoption,
                type(default_value), label, default_value);
            local options = Settings.CreateSliderOptions(100, 400, 10);
            options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right);
            Settings.CreateSlider(category, setting, options, tooltip);
            Settings.SetValue(cvar_name, current_value);
            Settings.SetOnValueChangedCallback(cvar_name, on_setting_changed);
        else
            local setting = Settings.RegisterAddOnSetting(category, cvar_name, variable, tempoption,
                type(default_value), label, default_value);
            Settings.CreateCheckboxWithOptions(category, setting, nil, tooltip);
            Settings.SetValue(cvar_name, current_value);
            Settings.SetOnValueChangedCallback(cvar_name, on_setting_changed);
        end
    end

    Settings.RegisterAddOnCategory(category);
end
