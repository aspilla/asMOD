local _, ns = ...;

function ns.update_power(asframe)
    if not ns.options.ShowPower then
        return;
    end
    local unit = asframe.unit;

    if UnitIsUnit(unit, "target") then
        local powerType, powerTypeString = UnitPowerType(unit);

        if powerType and powerType > 0 then
            local power = UnitPower(unit);
            local maxPower = UnitPowerMax(unit);

            asframe.powerbar:SetMinMaxValues(0, maxPower);
            asframe.powerbar:SetValue(power);
            asframe.powerbar.value:SetText(power);
            asframe.powerbar:Show();
        else
            asframe.powerbar:Hide();
        end
    else
        asframe.powerbar:Hide();
    end
end

local function update_barcolor(asframe, color)
    if color.r and color.g and color.b then
        asframe.coloroverlay:SetVertexColor(color.r, color.g, color.b);
        asframe.coloroverlay:Show();
    else
        asframe.coloroverlay:Hide();
    end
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

local function get_color(asframe)
    local unit = asframe.unit;

    if UnitIsPlayer(unit) then
        return nil;
    end

    local status = UnitThreatSituation("player", unit);
    local incombat = UnitAffectingCombat(unit);

    local nameplate = asframe.nameplate_base;
    local UnitFrame = nameplate.UnitFrame;

    if not UnitFrame or UnitFrame:IsForbidden() then
        return nil;
    end

    local debufflist = UnitFrame.AurasFrame.DebuffListFrame;

    --Target and Aggro High Priority
    if IsInGroup() and ns.options.ShowAggro and incombat then
        if ns.istanker then
            if status == nil or status == 0 then
                return ns.options.TankAggroLoseColor;
            end
        end
        if status and status > 0 then
            return ns.options.AggroColor;
        end
    end

    --Cast Color
    if asframe.casticon:IsShown() and ns.options.ShowCastColor then
        return ns.options.InterruptableColor;
    end


    --Debuff Color
    if ns.options.ShowDebuffColor then
        local activeDebuffs = get_auracount(debufflist);

        if activeDebuffs > 0 then
            return ns.options.DebuffColor;
        end
    end

    if status and ns.options.ShowCombat then
        return ns.options.CombatColor;
    end

    if ns.instype == ns.enums.party then
        if asframe.isboss and ns.options.ShowBossColor then
            return ns.options.BossColor;
        end

        if asframe.powertype ~= nil and asframe.powertype == 0 and ns.options.ShowCasterColor then
            return ns.options.QuestColor;
        end
    end

    if ns.instype == ns.enums.none and ns.options.ShowQuestColor and C_QuestLog.UnitIsRelatedToActiveQuest(unit) then
        return ns.options.QuestColor;
    end

    return nil;
end

function ns.update_color(asframe)
    if not asframe.unit or not asframe.checkcolor or not asframe.coloroverlay then
        return;
    end

    local color = get_color(asframe);

    if color then
        if color == ns.options.InterruptableColor then
            asframe.notinterruptable:Show();
        else
            asframe.notinterruptable:Hide();
        end

        update_barcolor(asframe, color);
    else
        asframe.notinterruptable:Hide();
        asframe.coloroverlay:Hide();
    end

    if ns.colorcurve and ns.options.ShowLowHealth then
        local color = UnitHealthPercent(asframe.unit, true, ns.colorcurve);

        asframe.border:SetColorTexture(color:GetRGBA());
    else
        asframe.border:SetColorTexture(0, 0, 0);
    end
end

function ns.update_cast(asframe)
    local unit                                                    = asframe.unit;
    local name, _, texture, _, _, _, _, notinterruptible, spellid = UnitCastingInfo(unit);
    if not name then
        name, _, texture, _, _, _, notinterruptible, spellid = UnitChannelInfo(unit);
    end
    if name then
        if ns.options.ShowCastIcon then
            asframe.casticon.icon:SetTexture(texture);
            asframe.casticon:Show();
        end

        if ns.options.ShowCastColor then
            local alpha = C_CurveUtil.EvaluateColorValueFromBoolean(notinterruptible, 1, 0);
            asframe.notinterruptable:SetAlpha(alpha);
        end

        if ns.options.AlertImportantSpell then
            local isimportant = C_Spell.IsSpellImportant(spellid);
            local alpha = C_CurveUtil.EvaluateColorValueFromBoolean(isimportant, 1, 0);
            asframe.important:SetAlpha(alpha);
        end
    else
        asframe.casticon:Hide();
        asframe.important:SetAlpha(0);
    end
end

function ns.update_target(asframe)
    if asframe.unit and UnitIsUnit(asframe.unit, "target") then
        asframe.casticon.border:SetVertexColor(1, 1, 1);
        asframe.casticon:SetAlpha(1);
        asframe.selected:SetVertexColor(1, 1, 1);
        asframe.selected:Show();
        ns.update_power(asframe);
    elseif asframe.unit and UnitIsUnit(asframe.unit, "focus") then
        asframe.selected:SetVertexColor(0, 1, 0);
        asframe.selected:Show();
    else
        asframe.casticon.border:SetVertexColor(0, 0, 0);
        asframe.casticon:SetAlpha(0.7);
        asframe.selected:Hide();
    end
end

function ns.update_mouseover(asframe)
    if UnitExists("mouseover") then
        if asframe.unit and UnitIsUnit(asframe.unit, "mouseover") then
            asframe.focused:Show();
            return;
        end
    end

    asframe.focused:Hide();
end

local targetedtexts = {};

targetedtexts[1] = CreateAtlasMarkup("QuestLegendary", 16, 16, 0, 0, 255, 0, 0);
targetedtexts[2] = CreateAtlasMarkup("QuestLegendary", 16, 16, 0, 0);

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

function ns.update_targeted(asframe)
    if not ns.options.ShowTargeted then
        return;
    end

    asframe.targetedindi:SetText(targetedtexts[asframe.targetedinditype]);
    asframe.targetedinditype = (asframe.targetedinditype + 1);

    if asframe.targetedinditype == 3 then
        asframe.targetedinditype = 1;
    end

    if not ns.istanker then
        if C_CurveUtil and C_CurveUtil.EvaluateColorValueFromBoolean then
            local istargeted = UnitIsUnit(asframe.unit .. "target", "player");
            asframe.targetedindi:SetAlpha(eval_targeted_alpha(istargeted));
        end
    elseif asframe.casticon:IsShown() then
        if C_CurveUtil and C_CurveUtil.EvaluateColorValueFromBoolean then
            local istargeted = UnitIsUnit(asframe.unit .. "target", "player");
            asframe.targetedindi:SetAlpha(eval_targeted_alpha(istargeted));
        end
    else
        asframe.targetedindi:SetAlpha(0);
    end

    if asframe.importantshowtype == 1 then
        asframe.important:Hide();
        asframe.importantshowtype = 2;
    elseif asframe.importantshowtype == 2 then
        asframe.importantshowtype = 0;
    else
        asframe.important:Show();
        asframe.importantshowtype = 1;
    end
end
