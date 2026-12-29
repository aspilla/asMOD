---@meta _
-- Supplemental LuaLS type definitions for WoW 12.2.0 APIs, widget extensions,
-- and common addon libraries not yet present in the generated WoW Lua stubs.

-- LibStub global library registry (also accessed via _G.LibStub)
---@class LibStub
---@field libs table<string, table>
---@field minors table<string, number>
---@field NewLibrary fun(self: LibStub, major: string, minor: number|string): table?, number?
---@field GetLibrary fun(self: LibStub, major: string, silent?: boolean): table?, number?
---@field IterateLibraries fun(self: LibStub): fun(): string, table
LibStub = {}

-- Standard WoW font path globals
---@type string
STANDARD_TEXT_FONT = ""
---@type string
UNIT_NAME_FONT = ""
---@type string
DAMAGE_TEXT_FONT = ""

-- Standard Blizzard frames & legacy compatibility globals
---@type Frame|any
TargetFrameToT = {}

---@type (fun(panel: Frame))?
InterfaceOptions_AddCategory = nil

-- WoW 12.2.0 SecretTag / SecretCapability global APIs
---@param value any
---@param tag any
---@return boolean
function hassecrettag(value, tag) end

---@param value any
---@param caps integer
---@return boolean
function hasallsecretcaps(value, caps) end

---@param value any
---@param caps integer
---@return boolean
function hasanysecretcaps(value, caps) end

---@param caps integer
---@param ... any
---@return any ...
function secretwrapwithcaps(caps, ...) end

-- WoW 12.2.0 AuraContainer enums (Blizzard_AuraContainerShared.lua)
---@enum AuraContainerSortMethod
AuraContainerSortMethod = {
    Default = 0,
    BigDefensive = 1,
    UnitFrameDebuff = 2,
    ImportantOnly = 3,
    Expiration = 4,
    ExpirationOnly = 5,
    Name = 6,
    NameOnly = 7,
    AuraInstanceIDOnly = 8,
}

---@enum AuraContainerSortDirection
AuraContainerSortDirection = {
    Normal = 0,
    Reverse = 1,
}

---@enum CustomAuraContainerAuraProcessingPolicy
CustomAuraContainerAuraProcessingPolicy = {
    None = 0,
    ProcessAura = 1,
}

-- GameTooltip methods (handled via TooltipDataProcessor in Retail)
---@class GameTooltip
local GameTooltip = {}

---@param spellID number
---@param isPet? boolean
---@param showSubtext? boolean
function GameTooltip:SetSpellByID(spellID, isPet, showSubtext) end

---@param itemID number
function GameTooltip:SetItemByID(itemID) end

-- NamePlateFrame fields provided by Blizzard_NamePlates
---@class NamePlateFrame
---@field UnitFrame any
---@field unitToken string?

-- WoW 12.2.0 AuraContainer & CustomAuraContainerTemplate
---@class AuraContainer : Frame
local AuraContainer = {}

---@return boolean
function AuraContainer:IsEnabled() end

---@param enabled boolean
function AuraContainer:SetEnabled(enabled) end

---@return string?
function AuraContainer:GetUnit() end

---@param unitToken string
function AuraContainer:SetUnit(unitToken) end

function AuraContainer:UpdateAllAuras() end

---@class CustomAuraContainerTemplate : AuraContainer
local CustomAuraContainerTemplate = {}

---@return any
function CustomAuraContainerTemplate:GetFlowLayoutAxis() end

---@param layoutAxis any
function CustomAuraContainerTemplate:SetFlowLayoutAxis(layoutAxis) end

---@return string
function CustomAuraContainerTemplate:GetFlowLayoutAnchorPoint() end

---@param anchorPoint FramePoint|string
function CustomAuraContainerTemplate:SetFlowLayoutAnchorPoint(anchorPoint) end

---@return any, any
function CustomAuraContainerTemplate:GetFlowLayoutGrowthDirection() end

---@param horizontalDirection any
---@param verticalDirection any
function CustomAuraContainerTemplate:SetFlowLayoutGrowthDirection(horizontalDirection, verticalDirection) end

---@return number, number, number, number
function CustomAuraContainerTemplate:GetFlowLayoutPadding() end

---@param left number
---@param right number
---@param top number
---@param bottom number
function CustomAuraContainerTemplate:SetFlowLayoutPadding(left, right, top, bottom) end

---@return number
function CustomAuraContainerTemplate:GetFlowLayoutMaximumLineSize() end

---@param maximumLineSize? number
function CustomAuraContainerTemplate:SetFlowLayoutMaximumLineSize(maximumLineSize) end

function CustomAuraContainerTemplate:ResetFlowLayoutOptions() end

---@param groupKey string
---@param filterString string
---@param options? table
function CustomAuraContainerTemplate:AddAuraGroup(groupKey, filterString, options) end

---@param groupKey string
---@return boolean
function CustomAuraContainerTemplate:HasAuraGroup(groupKey) end

---@param groupKey string
---@param frameIndex integer
---@return Frame?
function CustomAuraContainerTemplate:GetAuraGroupFrame(groupKey, frameIndex) end

---@param groupKey string
---@return integer
function CustomAuraContainerTemplate:GetAuraGroupFrameCount(groupKey) end

---@param groupKey string
---@return boolean
function CustomAuraContainerTemplate:IsAuraGroupEnabled(groupKey) end

---@param groupKey string
---@param enabled boolean
function CustomAuraContainerTemplate:SetAuraGroupEnabled(groupKey, enabled) end

---@param groupKey string
---@param filterString string
function CustomAuraContainerTemplate:SetAuraGroupFilterString(groupKey, filterString) end

---@param groupKey string
---@param maxFrameCount number
function CustomAuraContainerTemplate:SetAuraGroupMaxFrameCount(groupKey, maxFrameCount) end

---@param groupKey string
---@param candidateFilters? table
function CustomAuraContainerTemplate:SetAuraGroupCandidateFilters(groupKey, candidateFilters) end

---@param groupKey string
---@param sortMethod any
---@param sortDirection any
function CustomAuraContainerTemplate:SetAuraGroupSortMethod(groupKey, sortMethod, sortDirection) end

---@param groupKey string
---@param layoutOptions? table
function CustomAuraContainerTemplate:SetAuraGroupLayout(groupKey, layoutOptions) end

---@param slotKey string
---@param filterString string
---@param options? table
---@return Frame
function CustomAuraContainerTemplate:AddAuraSlot(slotKey, filterString, options) end

---@param slotKey string
---@return Frame?
function CustomAuraContainerTemplate:GetAuraSlotFrame(slotKey) end

---@param slotKey string
---@return boolean
function CustomAuraContainerTemplate:IsAuraSlotEnabled(slotKey) end

---@param slotKey string
---@param enabled boolean
function CustomAuraContainerTemplate:SetAuraSlotEnabled(slotKey, enabled) end

---@param slotKey string
---@param filterString string
function CustomAuraContainerTemplate:SetAuraSlotFilterString(slotKey, filterString) end

---@param slotKey string
---@param candidateFilters? table
function CustomAuraContainerTemplate:SetAuraSlotCandidateFilters(slotKey, candidateFilters) end

---@param slotKey string
---@param sortMethod any
---@param sortDirection any
function CustomAuraContainerTemplate:SetAuraSlotSortMethod(slotKey, sortMethod, sortDirection) end

---@param itemEnchantmentSlot any
---@param options? table
---@return Frame
function CustomAuraContainerTemplate:AddItemEnchantment(itemEnchantmentSlot, options) end

---@param itemEnchantmentSlot any
---@return Frame?
function CustomAuraContainerTemplate:GetItemEnchantmentFrame(itemEnchantmentSlot) end

---@param itemEnchantmentSlot any
---@return boolean
function CustomAuraContainerTemplate:IsItemEnchantmentEnabled(itemEnchantmentSlot) end

---@param itemEnchantmentSlot any
---@param enabled boolean
function CustomAuraContainerTemplate:SetItemEnchantmentEnabled(itemEnchantmentSlot, enabled) end

---@param sortMethod any
---@param sortDirection any
function CustomAuraContainerTemplate:SetItemEnchantmentSortMethod(sortMethod, sortDirection) end

---@param layoutOptions? table
function CustomAuraContainerTemplate:SetItemEnchantmentLayout(layoutOptions) end

function CustomAuraContainerTemplate:ResetItemEnchantmentLayout() end

---@return any
function CustomAuraContainerTemplate:GetAuraProcessingPolicy() end

---@param policy any
---@param options? table
function CustomAuraContainerTemplate:SetAuraProcessingPolicy(policy, options) end
