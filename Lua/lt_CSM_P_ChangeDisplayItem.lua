local VisibilityModule = require("Module.CommonSubModule.SubModule_FunctionalNPC.ModuleSystem.s_Common_FunctionalNPC").VisibilityModule
local lt_CSM_P_ChangeDisplayItem = {}

function lt_CSM_P_ChangeDisplayItem:InitItem(Widget, HostController)
  self.ChangeDisplayItemWidget = Widget
  self.HostController = HostController
  self:ClearDisplayInfo()
end

function lt_CSM_P_ChangeDisplayItem:RefreshDisplayInfo(CharacterID, Rare_Type, ConstellationLevel)
  if not (CharacterID and Rare_Type) or not ConstellationLevel then
    self:SetDisplayRelatedWidgets(false)
    return
  end
  self:SetDisplayRelatedWidgets(true)
  if self.ChangeDisplayItemWidget == nil then
    return
  end
  self.CurCharacterID = CharacterID
  local PlayerDetailDataModule = self.HostController:GetOtherSubModule("PlayerDetailDataModule")
  if nil ~= PlayerDetailDataModule then
    _SP.UIManager.UIIconManager:AsyncLoadImageFromPath(PlayerDetailDataModule:GetCharacterCardLargeIcon(PlayerDetailDataModule:GetInstIDByCharacterID(CharacterID)), self, self.OnCharacterLoadIcon, "Img_Item")
  end
  local CharacterRareToSwitchMap = {
    [4] = 0,
    [5] = 1
  }
  local CurLevelIconIndex = CharacterRareToSwitchMap[Rare_Type] or 0
  self.ChangeDisplayItemWidget.WidgetSwitcher_Level:SetActiveWidgetIndex(CurLevelIconIndex)
  self:SetCharacterBoxStarCount(ConstellationLevel)
end

function lt_CSM_P_ChangeDisplayItem:OnCharacterLoadIcon(Texture, WidgetName)
  local FinalWidget = self.ChangeDisplayItemWidget[WidgetName]
  if FinalWidget then
    FinalWidget:SetBrushFromTexture(Texture)
  end
end

function lt_CSM_P_ChangeDisplayItem:SetCharacterBoxStarCount(count)
  local constellation = count or 0
  local bHasStar = constellation > 0
  self.ChangeDisplayItemWidget.Overlay_Constellation:SetVisibility(bHasStar and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Hidden)
  for i = 1, 6 do
    local ConstellationImg = self.ChangeDisplayItemWidget[string.format("Img_Constellation%02d", i)]
    if ConstellationImg then
      ConstellationImg:SetVisibility(i <= constellation and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Hidden)
    end
  end
end

function lt_CSM_P_ChangeDisplayItem:SetDisplayRelatedWidgets(HasCharacter)
  self.ChangeDisplayItemWidget.Img_EmptyBg:SetVisibility(HasCharacter and UE.ESlateVisibility.Hidden or UE.ESlateVisibility.SelfHitTestInvisible)
  self.ChangeDisplayItemWidget.Img_Item:SetVisibility(HasCharacter and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Hidden)
  self.ChangeDisplayItemWidget.Overlay_Constellation:SetVisibility(HasCharacter and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Hidden)
  self.ChangeDisplayItemWidget.WidgetSwitcher_Level:SetVisibility(HasCharacter and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Hidden)
end

function lt_CSM_P_ChangeDisplayItem:ClearDisplayInfo()
  self:SetDisplayRelatedWidgets(false)
end

function lt_CSM_P_ChangeDisplayItem:Destroy()
end

return lt_CSM_P_ChangeDisplayItem
