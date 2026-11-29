local _, ns = ...;

ns.UpdateRate = 0.25; -- 1회 Update 주기 (초) 작으면 작을 수록 Frame Rate 감소 가능, 크면 Update 가 느림
ns.ACRB_HealerManaBarHeight = 4;

local Options_Default = {
    version = 260825,
    BottomHealerManaBar = true, -- 힐러 마나바
    BottomTankPowerBar = true,  -- 탱커 Power 바
    ShowMark = true,
    ShowLeader = true,
    BuffColor = true,
    MillisecondsThreshold = 3,
    ShowRemain = true,
    ShowPandemicColor = true,
    RemainFontSize = 12,
    --RemoveGroupText = true,
};


local L = {
    BottomHealerManaBar = "[Bottom] Displays the healer mana bar",
    BottomTankPowerBar = "[Bottom] Displays the tank power bar",
    ShowMark = "[Left] Displays the marker icon",
    ShowLeader = "[Top Left] Displays the party/raid leader icon",
    BuffColor = "[Color] Change health color when HOT buffed",
    MillisecondsThreshold = "Remaining cooldown begins displaying in 0.1-second increments",
    ShowRemain = "[Left] Display the remain time of HOT buff",
    ShowPandemicColor = "[Color] Change health color when HOT pandemic time",
    RemainFontSize = "[Size] Remain font size",
}


if GetLocale() == "koKR" then
    L = {
        BottomHealerManaBar = "[하단] 힐러 마나 표시",
        BottomTankPowerBar = "[하단] 탱커 파워 표시",
        ShowMark = "[좌측] 징표 아이콘을 표시",
        ShowLeader = "[좌상] 파티/공격대 리더 표시",
        BuffColor = "[색상] 힐러 HOT 버프시 색상 변경",
        MillisecondsThreshold = "남은 쿨을 0.1초 단위로 보여줄 최소 시간",
        ShowRemain = "[좌측] 힐러 HOT 버프시 남은 시간을 표시",
        ShowPandemicColor = "[색상] 힐러 HOT 버프 Pandemic 시간에 색상 변경",
        RemainFontSize = "[크기] 남은 시간 글씨 크기",
    }
end

ns.ACRB_ShowList_MONK_2 = {
    [119611] = true, --소생의 안개

}
-- 신기
ns.ACRB_ShowList_PALADIN_1 = {
    [200025] = true, -- 고결의 봉화

}
-- 수사
ns.ACRB_ShowList_PRIEST_1 = {
    [194384] = true, -- 속죄
}

-- 신사
ns.ACRB_ShowList_PRIEST_2 = {
    [139] = true, -- 소생
}

ns.ACRB_ShowList_SHAMAN_3 = {
    [61295] = true, --성난 해일
}

ns.ACRB_ShowList_DRUID_4 = {
    [774] = true, --회복
}

ns.ACRB_ShowList_EVOKER_2 = {
    [364343] = true, --메아리
}

ns.ACRB_ShowList_EVOKER_3 = {
    [410089] = true, --예지
}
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
        ACRB_Options[variable] = value;
        ns.options[variable] = value;
        bupdated = true;
    end

    local category = Settings.RegisterVerticalLayoutCategory("asCompactRaidBuff")

    if ACRB_Options == nil or ACRB_Options.version ~= Options_Default.version then
        ACRB_Options = {};
        ACRB_Options = CopyTable(Options_Default);
    end
    ns.options = CopyTable(ACRB_Options);

    for variable, _ in pairs(Options_Default) do
        if variable ~= "version" then
            local name = variable;
            local cvar_name = "asCompactRaidBuff_" .. variable;
            local tooltip = ""
            if ACRB_Options[variable] == nil then
                ACRB_Options[variable] = Options_Default[variable];
                ns.options[variable] = Options_Default[variable];
            end
            local defaultValue = Options_Default[variable];
            local currentValue = ACRB_Options[variable];

            if tonumber(defaultValue) ~= nil then
                local setting = Settings.RegisterAddOnSetting(category, cvar_name, variable, tempoption,
                    type(defaultValue),
                    L[name], defaultValue);
                local options = Settings.CreateSliderOptions(0, 20, 1);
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
