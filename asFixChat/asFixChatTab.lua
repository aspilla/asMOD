local orig_ChatEdit_CustomTabPressed = ChatEdit_CustomTabPressed

function ChatEdit_CustomTabPressed(self)
    if orig_ChatEdit_CustomTabPressed and orig_ChatEdit_CustomTabPressed(self) then
        return true;
    end

    local text = self:GetText();
    if text and strsub(text, 1, 1) == "/" then
        return; -- let default secure slash command completion handle it
    end

    local bBattle = false;
    local RTB_PVPType = C_PvP.GetZonePVPInfo();
    local bInstance, RTB_ZoneType = IsInInstance();
    local bRaid = (GetNumGroupMembers() > 0 and IsInRaid());
    bInstance = (IsInGroup(LE_PARTY_CATEGORY_INSTANCE) and IsInInstance());
    if RTB_PVPType == "combat" or RTB_ZoneType == "pvp" then
        bBattle = true;
    end

    -- SAY, PARTY, RAID, BATTLEGROUND, INSTANCE_CHAT, GUILD, WHISPER, BN_WHISFER

    local currchat = self:GetAttribute("chatType");

    if (currchat == "SAY") then
        if (GetNumSubgroupMembers() > 0) then
            self:SetAttribute("chatType", "PARTY")
        elseif (bRaid) then
            self:SetAttribute("chatType", "RAID")
        elseif (bBattle) then
            self:SetAttribute("chatType", "BATTLEGROUND")
        elseif (bInstance) then
            self:SetAttribute("chatType", "INSTANCE_CHAT")
        elseif (IsInGuild()) then
            self:SetAttribute("chatType", "GUILD")
        else
            return
        end
    elseif (currchat == "PARTY") then
        if (bRaid) then
            self:SetAttribute("chatType", "RAID")
        elseif (bBattle) then
            self:SetAttribute("chatType", "BATTLEGROUND")
        elseif (bInstance) then
            self:SetAttribute("chatType", "INSTANCE_CHAT")
        elseif (IsInGuild()) then
            self:SetAttribute("chatType", "GUILD")
        else
            self:SetAttribute("chatType", "SAY")
        end
    elseif (currchat == "RAID") then
        if (bBattle) then
            self:SetAttribute("chatType", "BATTLEGROUND")
        elseif (bInstance) then
            self:SetAttribute("chatType", "INSTANCE_CHAT")
        elseif (IsInGuild()) then
            self:SetAttribute("chatType", "GUILD")
        else
            self:SetAttribute("chatType", "SAY")
        end
    elseif (currchat == "BATTLEGROUND") then
        if (bInstance) then
            self:SetAttribute("chatType", "INSTANCE_CHAT")
        elseif (IsInGuild()) then
            self:SetAttribute("chatType", "GUILD")
        else
            self:SetAttribute("chatType", "SAY")
        end
    elseif (currchat == "INSTANCE_CHAT") then
        if (IsInGuild()) then
            self:SetAttribute("chatType", "GUILD")
        else
            self:SetAttribute("chatType", "SAY")
        end
    elseif (currchat == "GUILD") then
        self:SetAttribute("chatType", "SAY")
    else
        return;
    end

    ChatFrameEditBoxMixin.UpdateHeader(self);
    return true;
end
