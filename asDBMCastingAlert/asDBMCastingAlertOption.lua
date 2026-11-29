local _, ns = ...;
local Options_Default = {
    Version = 261120,
    HideTarget = true,
    HideFocus = true,
    MaxShow = 3,
};

local L = {
    HideTarget = "Hides casting bars for your current target",
    HideFocus = "Hides casting bars for your focus target",
    MaxShow = "Maximum number of casting bars to display",
}

if GetLocale() == "koKR" then
    L = {
        HideTarget = "대상 시전 숨김",
        HideFocus = "주시 대상 시전 숨김",
        MaxShow = "최대 표시 개수",
    }
end

ns.options = CopyTable(Options_Default);
local tempoption = {};
local bupdated = false;

function ns.SetupOptionPanels()
    local function OnSettingChanged(_, setting, value)
        local function get_variable_from_cvar_name(cvar_name)
            local variable_start_index = string.find(cvar_name, "_") + 1
            local variable = string.sub(cvar_name, variable_start_index)
            return variable
        end

        local cvar_name = setting:GetVariable()
        local variable = get_variable_from_cvar_name(cvar_name)
        ADCA_Options[variable] = value;
        ns.options[variable] = value;
        bupdated = true;
    end

    local category = Settings.RegisterVerticalLayoutCategory("asDBMCastingAlert")

    if not category then
        return;
    end

    if ADCA_Options == nil or Options_Default.Version ~= ADCA_Options.Version then
        ADCA_Options = {};
        ADCA_Options = CopyTable(Options_Default);
        ADCA_Position = {};
    end

    if ADCA_Position == nil then
        ADCA_Position = {};
    end

    ns.options = CopyTable(ADCA_Options);

    for variable, _ in pairs(Options_Default) do
        local name = variable;
        local cvar_name = "asDBMCastingAlert_" .. variable;
        local tooltip = ""
        if ADCA_Options[variable] == nil then
            ADCA_Options[variable] = Options_Default[variable];
            ns.options[variable] = Options_Default[variable];
        end
        local defaultValue = Options_Default[variable];
        local currentValue = ADCA_Options[variable];

        if name ~= "Version" then
            local label = L[name] or name
            if tonumber(defaultValue) ~= nil then
                local setting = Settings.RegisterAddOnSetting(category, cvar_name, variable, tempoption,
                    type(defaultValue), label, defaultValue);
                local options = Settings.CreateSliderOptions(1, 10, 1);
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
    end

    Settings.RegisterAddOnCategory(category);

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
