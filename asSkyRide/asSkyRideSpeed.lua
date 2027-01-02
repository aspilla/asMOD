local _, ns = ...;

function ns.update_speed()
    if not ns.ready then
        return;
    end

    local isGliding, _, forwardSpeed = C_PlayerInfo.GetGlidingInfo();
    local base = isGliding and forwardSpeed or GetUnitSpeed("player");

    if not issecretvalue(base) then
        local movespeed = Round(base / BASE_MOVEMENT_SPEED * 100);

        ns.bar:SetMinMaxValues(0, 1100);
        ns.bar:SetValue(movespeed, ns.bartype);
    end

    local durationinfo = C_Spell.GetSpellCooldownDuration(361584);

    if durationinfo then
        ns.bar.text:SetText(string.format("%.1f", durationinfo:GetRemainingDuration(0)));
    end
end
