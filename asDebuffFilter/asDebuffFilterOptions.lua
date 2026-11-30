local _, ns = ...;

local Options_Default = {
    Version = 260805,
    PlayerDebuffRate = 1.3,
    CombatAlphaChange = true,
    MillisecondsThreshold = 3,
    ShowTarget = true,
    ShowPlayer = true,
    ShowPrivate2 = false,
    HideBloodDebuff = true,
};

ns.configs = {
    size = 32,
    sizerate = 0.8,
    target_xpoint = 125 + 20,
    target_ypoint = -120,
    player_xpoint = -125 - 20,
    player_ypoint = -115,
    private_xpoint = -125 - 20,
    private_ypoint = -120 + 50,
    max_debuffs = 6,
    max_private = 6,
    cool_fontsize_rate = 0.4, -- Cooldown Font Size
    count_fontsize_rate = 0.4, -- Count Font Size
    combat_alpha = 1,      -- 전투중 Alpha 값
    normal_alpha = 0.5,    -- 비 전투중 Alpha 값

};

local L = {
    PlayerDebuffRate = "Size scale of player debuffs",
    CombatAlphaChange = "Adjusts transparency when out of combat",
    MillisecondsThreshold = "Remaining cooldown begins displaying in 0.1-second increments",
    ShowTarget = "Show target's debuffs",
    ShowPlayer = "Show player's debuffs",
    ShowPrivate2 = "Show player's private auras",
    HideBloodDebuff = "Hide bloodlust debuffs",
}


if GetLocale() == "koKR" then
    L = {
        PlayerDebuffRate = "플레이어 디버프 크기 비율",
        CombatAlphaChange = "비전투중 투명도 변경 여부",
        MillisecondsThreshold = "0.1초 단위 표시 최소 시간",
        ShowTarget = "대상의 디버프를 표시",
        ShowPlayer = "플레이어의 디버프를 표시",
        ShowPrivate2 = "플레이어의 Private Aura를 표시",
        HideBloodDebuff = "블러드 디버프는 숨김",
    }
end
ns.options = CopyTable(Options_Default);
local tempoption = {};

function ns.setup_option()
    local function OnSettingChanged(_, setting, value)
        local function get_variable_from_cvar_name(cvar_name)
            local variable_start_index = string.find(cvar_name, "_") + 1
            local variable = string.sub(cvar_name, variable_start_index)
            return variable
        end

        local cvar_name = setting:GetVariable()
        local variable = get_variable_from_cvar_name(cvar_name)
        ADF_Options[variable] = value;
        ns.options[variable] = value;
    end

    local category = Settings.RegisterVerticalLayoutCategory("asDebuffFilter")

    if ADF_Options == nil or Options_Default.Version ~= ADF_Options.Version then
        ADF_Options = {};
        ADF_Options = CopyTable(Options_Default);
        ADF_Positions_1 = {};
        ADF_Positions_2 = {};
        ADF_Positions_3 = {};
    end

    if ADF_Positions_1 == nil then
        ADF_Positions_1 = {};
    end

    if ADF_Positions_2 == nil then
        ADF_Positions_2 = {};
    end

    if ADF_Positions_3 == nil then
        ADF_Positions_3 = {};
    end

    ns.options = CopyTable(ADF_Options);

    for variable, _ in pairs(Options_Default) do
        local name = variable;

        if name ~= "Version" then
            local cvar_name = "asDebuffFilter_" .. variable;
            local tooltip = ""
            if ADF_Options[variable] == nil then
                ADF_Options[variable] = Options_Default[variable];
                ns.options[variable] = Options_Default[variable];
            end
            local defaultValue = Options_Default[variable];
            local currentValue = ADF_Options[variable];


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
                local options = Settings.CreateSliderOptions(1, 2, 0.1);
                options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right);
                Settings.CreateSlider(category, setting, options, tooltip);
                Settings.SetValue(cvar_name, currentValue);
                Settings.SetOnValueChangedCallback(cvar_name, OnSettingChanged);
            else
                local setting = Settings.RegisterAddOnSetting(category, cvar_name, variable, tempoption,
                    type(defaultValue), L[name], defaultValue);

                Settings.CreateCheckboxWithOptions(category, setting, nil, tooltip);
                Settings.SetValue(cvar_name, currentValue);
                Settings.SetOnValueChangedCallback(cvar_name, OnSettingChanged);
            end
        end
    end

    Settings.RegisterAddOnCategory(category)
end
