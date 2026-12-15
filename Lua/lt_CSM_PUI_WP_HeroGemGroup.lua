local lt_CSM_PUI_WP_HeroGemGroup = _SP.MakeClass("Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/lt_CSM_PUI_ControllerBase")
local MaxHeroNum = 4

function lt_CSM_PUI_WP_HeroGemGroup:OnConstruct_Extend()
  self.HeroItemControllerList = {}
  local WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  if WantedPosterGameplayModule then
    self.WantedPosterId = WantedPosterGameplayModule:GetWPEntryID()
  end
  local PlayerModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerModule and self.WantedPosterId then
    self.HeroList = PlayerModule:GetCurrentCharacterTeamIDsConst_Temp(_SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED, self.WantedPosterId)
  end
  for i = 1, MaxHeroNum do
    local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
    if PlatformUIModule then
      local EntryController = PlatformUIModule:GetWidgetController("WantedPoster_HeroGemGroupItem", self.WidgetBP["UMG_WP_HilbertAvatarSlot_" .. tostring(i)], i)
      if EntryController then
        self.HeroItemControllerList[i] = EntryController
      end
    end
  end
  self:SetIsSelected(0, false)
  self.WantedPosterGemSystemModule = self:GetOtherSubModule("WantedPosterGemSystem")
end

function lt_CSM_PUI_WP_HeroGemGroup:OnDestruct_Extend()
  for _, Controller in pairs(self.HeroItemControllerList) do
    Controller:Release()
  end
  self.HeroItemControllerList = {}
end

function lt_CSM_PUI_WP_HeroGemGroup:SetGemPreviewByGemID(GemID, bMerge)
  self:RemoveAllGemPreview()
  bMerge = bMerge or false
  local SelectIndex, GemSlotEquipInfoList = self.WantedPosterGemSystemModule:GetGemEquipTargetCharacterIndex(GemID, bMerge)
  for index, GemSlotEquipInfo in pairs(GemSlotEquipInfoList) do
    local EntryController = self:GetHeroItemControllerByIndex(GemSlotEquipInfo.HeroIndex)
    if EntryController then
      if 1 == index then
        EntryController:SetGemPreviewByGemIndex(GemSlotEquipInfo.GemIndex, false)
      else
        EntryController:SetGemPreviewByGemIndex(GemSlotEquipInfo.GemIndex, true)
      end
    end
  end
  self:SetCurSelectIndex(SelectIndex)
end

function lt_CSM_PUI_WP_HeroGemGroup:RemoveAllGemPreview()
  for index, EntryController in pairs(self.HeroItemControllerList) do
    EntryController:ClearGemPreview()
  end
end

function lt_CSM_PUI_WP_HeroGemGroup:GetCurSelectEntryOverlayCenter()
  if not self.SelectIndex then
    return nil
  end
  return self.WidgetBP["Overlay_Center_" .. tostring(self.SelectIndex)]
end

function lt_CSM_PUI_WP_HeroGemGroup:PlayGetOutAnimation()
  if not self.SelectIndex then
    return
  end
  if 0 == self.SelectIndex then
    if self.WidgetBP.Get_Out then
      self.WidgetBP:PlayAnimation(self.WidgetBP.Get_Out)
    end
  else
    local EntryController = self:GetHeroItemControllerByIndex(self.SelectIndex)
    if EntryController then
      EntryController:PlayGetOutAnimation()
    end
  end
end

function lt_CSM_PUI_WP_HeroGemGroup:GetHeroItemControllerByIndex(Index)
  if not Index then
    return
  end
  return self.HeroItemControllerList[Index]
end

function lt_CSM_PUI_WP_HeroGemGroup:SetCurSelectIndex(Index)
  if self.SelectIndex then
    self:SetIsSelected(self.SelectIndex, false)
  end
  self.SelectIndex = Index
  if self.SelectIndex then
    self:SetIsSelected(self.SelectIndex, true)
  end
end

function lt_CSM_PUI_WP_HeroGemGroup:SetIsSelected(index, bSelected)
  if 0 == index then
    if self.WidgetBP.Select then
      self.WidgetBP.Select:SetVisibility(bSelected and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Hidden)
    end
  else
    local EntryController = self:GetHeroItemControllerByIndex(index)
    if EntryController then
      EntryController:SetIsSelected(bSelected)
    end
  end
end

return lt_CSM_PUI_WP_HeroGemGroup
