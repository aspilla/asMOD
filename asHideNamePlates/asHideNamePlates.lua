local _, ns = ...;

---설정부
local configs = {
    updaterate = 0.2,
};

local globals = {
    istank = false,
    needtoupdate = false,
}

local usePlater = C_AddOns.LoadAddOn("Plater");

local function get_unitframe(nameplate)
    if usePlater then
        return nameplate.unitFrame
    else
        return nameplate.UnitFrame
    end
end

local function check_cast(unit)
    local name = UnitCastingInfo(unit);
    if not name then
        name = UnitChannelInfo(unit);
    end

    if name then
        return true;
    else
        return false;
    end
end



local function check_trigger(nameplate)
    local unit = nameplate.unitToken;

    if not UnitCanAttack("player", unit) then
        return false;
    end

    if UnitIsUnit(unit, "target") then
        return false;
    end

    if (UnitClassification(unit) == "minus") then
        return false;
    end

    local status = UnitThreatSituation("player", unit);

    if status then
        local bcasting = check_cast(unit);
        if bcasting then
            return true;
        end
    end

    return false;
end

-- Mouse Button 4 상태를 저장할 변수 추가
AHNP_ButtonPressed = false;

local function check_needtohide(nameplate)
    if not nameplate or nameplate:IsForbidden() then
        return false;
    end

    if not nameplate.UnitFrame or nameplate.UnitFrame:IsForbidden() then
        return false;
    end

    if ns.options.HideModifier == 1 then
        if AHNP_ButtonPressed then
            return true;
        else
            return false;
        end
    elseif ns.options.HideModifier < 6 then
        if (ns.options.HideModifier == 2 and IsAltKeyDown() and IsControlKeyDown()) or
            (ns.options.HideModifier == 3 and IsAltKeyDown()) or
            (ns.options.HideModifier == 4 and IsControlKeyDown()) or
            (ns.options.HideModifier == 5 and IsShiftKeyDown()) then
            return true;
        else
            return false;
        end
    end

    return check_trigger(nameplate);
end

local function get_auracount(list)
    local count = 0;
    if list:IsForbidden() then
        return count
    end
    local children = list:GetLayoutChildren()
    if #children == 0 then
        return count;
    end
    for _, child in ipairs(children) do
        if child.auraInstanceID then
            count = count + 1;
        end
    end

    return count;
end



local function is_mustshow(unit, unitframe)
    if UnitIsUnit(unit, "target") or UnitIsUnit(unit, "focus") then
        return true;
    end

    if ns.options.HideMinusMob and (UnitClassification(unit) == "minus") then
        return false;
    end

    if ns.options.ShowPlayers and UnitIsPlayer(unit) then
        return false;
    end

    local bcasting = check_cast(unit);
    local status = UnitThreatSituation("player", unit);

    if bcasting and status then
        return true;
    end

    if globals.istank and status and status < 2 then
        return true;
    end

    if ns.options.ShowBoss then
        local level = UnitLevel(unit);

        if level then
            if level < 0 or level > UnitLevel("player") then
                return true;
            end
        end
    end

    if ns.options.ShowNoDebuff and unitframe and unitframe.AurasFrame then
        local debufflist = unitframe.AurasFrame.DebuffListFrame

        local activeDebuffs = get_auracount(debufflist);

        if activeDebuffs == 0 then
            return true;
        end
    end

    return false;
end

local function hide_nameplates(nameplate, bshow)
    if not nameplate or nameplate:IsForbidden() then
        return;
    end

    if not nameplate.UnitFrame or nameplate.UnitFrame:IsForbidden() then
        return false;
    end

    local unit = nameplate.unitToken;

    if not UnitCanAttack("player", unit) then
        return;
    end

    local unitframe = get_unitframe(nameplate);

    if bshow then
        if ns.options.Alpha > 0 then
            unitframe:SetAlpha(1);
        else
            unitframe:Show();
        end
        return;
    end

    if is_mustshow(unit, unitframe) then
        if ns.options.Alpha > 0 then
            unitframe:SetAlpha(1);
        else
            unitframe:Show();
        end
    else
        if ns.options.Alpha > 0 then
            unitframe:SetAlpha(ns.options.Alpha);
        else
            unitframe:Hide();
        end
    end
end



local function on_update()
    if not globals.needtoupdate then
        return;
    end

    local needtohide = false;

    for _, nameplate in pairs(C_NamePlate.GetNamePlates()) do
        if (nameplate) then
            if check_needtohide(nameplate) then
                needtohide = true;
                break;
            end
        end
    end
    for _, nameplate in pairs(C_NamePlate.GetNamePlates()) do
        if (nameplate) then
            hide_nameplates(nameplate, (not needtohide));
        end
    end
end

local function on_event(self, event, ...)
    globals.istank = false;
    local assignedRole = UnitGroupRolesAssigned("player");

    if (assignedRole and not issecretvalue(assignedRole) and assignedRole == "TANK") then
        globals.istank = true;
    end

    globals.needtoupdate = false;

    if IsInGroup() then
        if IsInRaid() then
            if ns.options.WorkOnRaid then
                globals.needtoupdate = true;
            end
        else
            if ns.options.WorkOnParty then
                globals.needtoupdate = true;
            end
        end
    else
        if ns.options.WorkOnSolo then
            globals.needtoupdate = true;
        end
    end
end

local function init()
    ns.setup_option();
    AHNameP = CreateFrame("Frame", nil, UIParent)

    AHNameP:RegisterEvent("PLAYER_ENTERING_WORLD");
    AHNameP:RegisterEvent("TRAIT_CONFIG_UPDATED");
    AHNameP:RegisterEvent("TRAIT_CONFIG_LIST_UPDATED");
    AHNameP:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED");
    AHNameP:RegisterEvent("GROUP_ROSTER_UPDATE");
    AHNameP:RegisterEvent("ROLE_CHANGED_INFORM");

    AHNameP:SetScript("OnEvent", on_event);

    on_event();

    --주기적으로 Callback
    C_Timer.NewTicker(configs.updaterate, on_update);
end

BINDING_HEADER_ASMOD = "asMOD"
BINDING_NAME_AHNP_MODIFER_KEY = "asHideNamePlates Key"
C_Timer.After(1, init);
