local _, ns = ...;

--configurations
ns.configs  = {
    font        = STANDARD_TEXT_FONT,
    fontSize    = 12,
    fontOutline = "OUTLINE",
    width       = 238 + 40,
    xpoint      = 0,
    ypoint      = -180,
    height      = 6,
    comboheight = 4,
    combatalpha = 1,
    normalalpha = 0.5,
};

ns.frame    = CreateFrame("Frame", nil, UIParent);
ns.ready    = false;

local eventFrame = CreateFrame("Frame");
local updateTicker = nil;

function ns.is_skyriding()
    local isGliding, canGlide = C_PlayerInfo.GetGlidingInfo();
    return (canGlide or isGliding) and not UnitOnTaxi("player");
end

local function stop_updater()
    if updateTicker then
        updateTicker:Cancel();
        updateTicker = nil;
    end
end

local function update_all()
    if not ns.ready then
        return;
    end

    if not ns.is_skyriding() then
        ns.frame:Hide();
        stop_updater();
        return;
    end

    ns.frame:Show();
    ns.update_speed();
    ns.update_spell();
end

local function check_skyriding_state()
    if not ns.ready then
        return;
    end

    if ns.is_skyriding() then
        ns.frame:Show();
        ns.update_speed();
        ns.update_spell();
        if not updateTicker then
            updateTicker = C_Timer.NewTicker(0.2, update_all);
        end
    else
        ns.frame:Hide();
        stop_updater();
    end
end

local function init_addon()
    ns.setup_option();

    ns.frame:SetFrameStrata("LOW");
    ns.frame:SetPoint("BOTTOM", UIParent, "CENTER", ns.configs.xpoint, ns.configs.ypoint)
    ns.frame:SetWidth(ns.options.BarWidth)
    ns.frame:SetHeight(ns.options.PowerBarHeight)
    ns.frame:SetFrameLevel(9600);
    ns.frame:Hide();

    ns.bar = CreateFrame("StatusBar", nil, ns.frame)
    ns.bar:SetStatusBarTexture("RaidFrame-Hp-Fill")
    ns.bar:GetStatusBarTexture():SetHorizTile(false)
    ns.bar:SetMinMaxValues(0, 100)
    ns.bar:SetValue(100)
    ns.bar:SetWidth(ns.options.BarWidth)
    ns.bar:SetHeight(ns.options.PowerBarHeight)
    ns.bar:SetPoint("BOTTOM", ns.frame, "BOTTOM", 0, 0)
    ns.bar:Show();
    ns.bar:EnableMouse(false);

    ns.bar.bg = ns.bar:CreateTexture(nil, "BACKGROUND");
    ns.bar.bg:SetPoint("TOPLEFT", ns.bar, "TOPLEFT", -1, 1);
    ns.bar.bg:SetPoint("BOTTOMRIGHT", ns.bar, "BOTTOMRIGHT", 1, -1);
    ns.bar.bg:SetColorTexture(0, 0, 0, 1);

    ns.bar.text = ns.bar:CreateFontString(nil, "ARTWORK");
    ns.bar.text:SetFont(ns.configs.font, ns.options.FontSize, ns.configs.fontOutline);
    ns.bar.text:SetPoint("CENTER", ns.bar, "CENTER", 0, 0);
    ns.bar.text:SetTextColor(1, 1, 1, 1);

    ns.bar:SetStatusBarColor(1, 1, 0);
    ns.bar:Show();
    ns.combobars = {};
    ns.combobars[1] = {};
    local combobars = ns.combobars[1]

    for i = 1, 10 do
        combobars[i] = CreateFrame("StatusBar", nil, ns.frame);
        combobars[i]:SetStatusBarTexture("RaidFrame-Hp-Fill");
        combobars[i]:GetStatusBarTexture():SetHorizTile(false);
        combobars[i]:SetFrameLevel(9600);
        combobars[i]:SetMinMaxValues(0, 100);
        combobars[i]:SetValue(100);
        combobars[i]:SetHeight(ns.options.ComboBarHeight);
        combobars[i]:SetWidth(20);

        combobars[i].bg = combobars[i]:CreateTexture(nil, "BACKGROUND");
        combobars[i].bg:SetPoint("TOPLEFT", combobars[i], "TOPLEFT", -1, 1);
        combobars[i].bg:SetPoint("BOTTOMRIGHT", combobars[i], "BOTTOMRIGHT", 1, -1);
        combobars[i].bg:SetColorTexture(0, 0, 0, 1);

        if i == 1 then
            combobars[i]:SetPoint("BOTTOMLEFT", ns.bar, "TOPLEFT", 0, 1);
        else
            combobars[i]:SetPoint("LEFT", combobars[i - 1], "RIGHT", 1, 0);
        end

        combobars[i]:Hide();
        combobars[i]:SetStatusBarColor(0, 0.8, 0.8);
        combobars[i]:EnableMouse(false);
    end

    ns.combobars[2] = {};
    combobars = ns.combobars[2];

    for i = 1, 10 do
        combobars[i] = CreateFrame("StatusBar", nil, ns.frame);
        combobars[i]:SetStatusBarTexture("RaidFrame-Hp-Fill");
        combobars[i]:GetStatusBarTexture():SetHorizTile(false);
        combobars[i]:SetFrameLevel(9600);
        combobars[i]:SetMinMaxValues(0, 100);
        combobars[i]:SetValue(100);
        combobars[i]:SetHeight(ns.options.ComboBarHeight);
        combobars[i]:SetWidth(20);

        combobars[i].bg = combobars[i]:CreateTexture(nil, "BACKGROUND");
        combobars[i].bg:SetPoint("TOPLEFT", combobars[i], "TOPLEFT", -1, 1);
        combobars[i].bg:SetPoint("BOTTOMRIGHT", combobars[i], "BOTTOMRIGHT", 1, -1);
        combobars[i].bg:SetColorTexture(0, 0, 0, 1);

        if i == 1 then
            combobars[i]:SetPoint("BOTTOMLEFT", ns.combobars[1][1], "TOPLEFT", 0, 1);
        else
            combobars[i]:SetPoint("LEFT", combobars[i - 1], "RIGHT", 1, 0);
        end

        combobars[i]:Hide();
        combobars[i]:SetStatusBarColor(0.8, 0.5, 0);
        combobars[i]:EnableMouse(false);
    end

    if ASKYR_Positions == nil then
        ASKYR_Positions = {};
    end

    local libasConfig = LibStub:GetLibrary("LibasConfig", true);

    if libasConfig then
        libasConfig.load_position(ns.frame, "asSkyRide", ASKYR_Positions);
    end

    ns.ready = true;

    eventFrame:RegisterEvent("PLAYER_CAN_GLIDE_CHANGED");
    eventFrame:RegisterEvent("PLAYER_IS_GLIDING_CHANGED");
    eventFrame:RegisterEvent("PLAYER_MOUNT_DISPLAY_CHANGED");
    eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD");
    eventFrame:RegisterEvent("UPDATE_BONUS_ACTIONBAR");
    eventFrame:SetScript("OnEvent", check_skyriding_state);

    check_skyriding_state();
end

C_Timer.After(0.5, init_addon);
