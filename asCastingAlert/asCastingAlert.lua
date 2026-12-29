local _, ns = ...;

local configs = {
    updaterate = 0.2,
    maxshow = 10,
    fontsize = 18,
    size = 35,
    xpoint = 0,
    ypoint = -30,
    baseframelevel = 1000,
    alpha = 1,
};

local function comparator(a, b)
    return a.level > b.level;
end

local main_frame = CreateFrame("Frame", nil, UIParent);
local showtable = TableUtil.CreatePriorityTable(comparator, TableUtil.Constants.AssociativePriorityTable);
ns.casts = {};

local function check_casting(unit)
    local istarget = UnitIsUnit(unit, "target");

    if not (not ns.options.ShowTarget and istarget) then
        local duration = nil;
        local name, _, texture, starttime, endtime, _, _, notInterruptible, spellid = UnitCastingInfo(unit);
        if not name then
            name, _, texture, starttime, endtime, _, notInterruptible, spellid = UnitChannelInfo(unit);
            duration = UnitChannelDuration(unit);
        else
            duration = UnitCastingDuration(unit);
        end

        if name then
            local level = UnitLevel(unit);

            if level < 0 then
                level = 1000;
            end

            if istarget then
                level = 0;
            end

            showtable[unit] = { level = level, duration = duration, texture = texture, spellid = spellid };
            return true;
        end
    end

    return false;
end


local function eval_targeted_alpha(istargeted)
    if not issecretvalue(istargeted) then
        return istargeted and 1 or 0;
    end
    if hasallsecretcaps and Enum.SecretCapability and Enum.SecretCapability.Toggle then
        if hasallsecretcaps(istargeted, Enum.SecretCapability.Toggle) then
            return C_CurveUtil.EvaluateColorValueFromBoolean(istargeted, 1, 0);
        end
        return 0;
    end
    return C_CurveUtil.EvaluateColorValueFromBoolean(istargeted, 1, 0);
end

local function show_castings()
    local currshow = 1;

    local function scan_table(unit, castinfo)
        local duration = castinfo.duration;
        local texture = castinfo.texture;
        local spellid = castinfo.spellid;
        local button = ns.casts[currshow];
        local helper = ns.helpers[currshow];

        button.icon:SetTexture(texture);
        if duration then
            button.cooldown:SetCooldownFromDurationObject(duration);
        end

        local isimportant = C_Spell.IsSpellImportant(spellid);
        local alpha = C_CurveUtil.EvaluateColorValueFromBoolean(isimportant, 1, 0);
        button.important:SetAlpha(alpha);

        local istargeted = UnitIsUnit(unit .. "target", "player");
        alpha = eval_targeted_alpha(istargeted);
        button:SetAlpha(alpha);

        if helper then
            ns.check_helper(helper);
            helper:SetAlpha(alpha);
        end

        button:Show();
        currshow = currshow + 1;

        if currshow > configs.maxshow then
            return true;
        end
        return false;
    end

    showtable:Iterate(scan_table);

    for i = currshow, configs.maxshow do
        ns.casts[i]:Hide();

        if ns.helpers[i] then
            ns.helpers[i]:Hide();
        end
    end
end

local function on_update()
    if not C_CurveUtil.EvaluateColorValueFromBoolean then
        return;
    end

    showtable:Clear();

    for _, nameplate in pairs(C_NamePlate.GetNamePlates()) do
        if nameplate and nameplate.unitToken then
            local unit = nameplate.unitToken;

            if unit and UnitExists(unit) and UnitClassification(unit) ~= "minus" and UnitThreatSituation("player", unit) then
                check_casting(unit);
            end
        end
    end

    show_castings();
end

local function init()
    for i = 1, configs.maxshow do
        ns.casts[i] = CreateFrame("Button", nil, main_frame, "asCastingAlertTemplate");
        local frame = ns.casts[i];
        frame:SetFrameLevel(configs.baseframelevel - i)
        frame.cooldown:SetDrawSwipe(true);


        for _, r in next, { frame.cooldown:GetRegions() } do
            if r:GetObjectType() == "FontString" then
                ---@cast r FontString
                r:SetFont(STANDARD_TEXT_FONT, configs.fontsize, "OUTLINE");
                r:SetDrawLayer("OVERLAY");
                r:SetTextColor(0, 1, 0);
                break;
            end
        end

        frame.icon:SetTexCoord(.08, .92, .16, .84);
        frame.border:SetTexCoord(0.08, 0.08, 0.08, 0.92, 0.92, 0.08, 0.92, 0.92);
        frame.border:SetVertexColor(0, 0, 0);
        frame.border:Show();
        frame.important:SetTexCoord(0.08, 0.08, 0.08, 0.92, 0.92, 0.08, 0.92, 0.92);
        frame.important:SetVertexColor(1, 1, 1);
        frame.important:SetAlpha(0);
        frame.important:Show();
        frame:SetPoint("CENTER", main_frame, "CENTER", 0, 0);
        frame:EnableMouse(false);
        frame:SetAlpha(0);
        frame:SetSize(configs.size, configs.size * 0.9)
        frame:Show();
    end

    main_frame:SetFrameStrata("LOW");
    main_frame:SetPoint("CENTER", UIParent, "CENTER", configs.xpoint, configs.ypoint);
    main_frame:SetAlpha(configs.alpha);
    main_frame:SetSize(1, 1);
    main_frame:EnableMouse(false);
    main_frame:Show();

    ns.setup_option();

    local libasConfig = LibStub:GetLibrary("LibasConfig", true);

    if libasConfig then
        libasConfig.load_position(main_frame, "asCastingAlert", ACTA_Positions);
    end

    ns.inithelper()

    C_Timer.NewTicker(configs.updaterate, on_update);
end

C_Timer.After(0.5, init);
