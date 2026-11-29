local _, ns = ...;
local Options_Default = {
    Version = 260805,
    MillisecondsThreshold = 3,
};

local L = {
    MillisecondsThreshold = "Remaining cooldown begins displaying in 0.1-second increments",
}


if GetLocale() == "koKR" then
    L = {
        MillisecondsThreshold = "남은 쿨을 0.1초 단위로 보여줄 최소 시간",
    }
end

ns.options = CopyTable(Options_Default);
local tempoption = {};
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
        ASBR_Options[variable] = value;
        ns.options[variable] = value;
        bupdated = true;
    end

    local category = Settings.RegisterVerticalLayoutCategory("asBattleRes")

    if not category then
        return;
    end

    if ASBR_Options == nil or Options_Default.Version ~= ASBR_Options.Version then
        ASBR_Options = {};
        ASBR_Options = CopyTable(Options_Default);
        ASBR_Position = {};
    end

    if ASBR_Position == nil then
        ASBR_Position = {};
    end

    ns.options = CopyTable(ASBR_Options);

    for variable, _ in pairs(Options_Default) do
        local name = variable;
        local cvar_name = "asBattleRes_" .. variable;
        local tooltip = ""
        if ASBR_Options[variable] == nil then
            ASBR_Options[variable] = Options_Default[variable];
            ns.options[variable] = Options_Default[variable];
        end
        local defaultValue = Options_Default[variable];
        local currentValue = ASBR_Options[variable];

        if name ~= "Version" then
            if name == "MillisecondsThreshold" then
                local setting = Settings.RegisterAddOnSetting(category, cvar_name, variable, tempoption,
                    type(defaultValue), L[name], defaultValue);
                local options = Settings.CreateSliderOptions(0, 10, 1);
                options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right);
                Settings.CreateSlider(category, setting, options, tooltip);
                Settings.SetValue(cvar_name, currentValue);
                Settings.SetOnValueChangedCallback(cvar_name, OnSettingChanged);
            elseif tonumber(defaultValue) ~= nil then
                local setting = Settings.RegisterAddOnSetting(category, cvar_name, variable, tempoption,
                    type(defaultValue), L[name], defaultValue);
                local options = Settings.CreateSliderOptions(0, 100, 1);
                options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right);
                Settings.CreateSlider(category, setting, options, tooltip);
                Settings.SetValue(cvar_name, currentValue);
                Settings.SetOnValueChangedCallback(cvar_name, OnSettingChanged);
            else
                local setting = Settings.RegisterAddOnSetting(category, cvar_name, variable, tempoption,
                    type(defaultValue), L[name], defaultValue);
                Settings.CreateCheckboxWithOptions(category, setting, nil, tooltip)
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
