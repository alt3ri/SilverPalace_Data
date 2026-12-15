local It_CSM_PUI_WPHH_HeroGemSlotGroup = _SP.MakeClass("Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/lt_CSM_PUI_ControllerBase")
local MaxHeroNum = 4

function It_CSM_PUI_WPHH_HeroGemSlotGroup:OnConstruct_Extend()
  local WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  if WantedPosterGameplayModule then
    self.WantedPosterId = WantedPosterGameplayModule:GetWPEntryID() or 0
    local wpCfgData = WantedPosterGameplayModule:GetWantedPosterCfgData()
    if nil ~= wpCfgData then
      self.MaxGemNumList = wpCfgData.GemLimit or 0
    end
  end
  local PlayerModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerModule and self.WantedPosterId then
    self.HeroList = PlayerModule:GetCurrentCharacterTeamIDsConst_Temp(_SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED, self.WantedPosterId)
  end
  self.HilbertAvatarControllerList = {}
  for i = 1, MaxHeroNum do
    local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
    if PlatformUIModule then
      self.HilbertAvatarControllerList[i] = PlatformUIModule:GetWidgetController("WPHH_HilbertAvatarSlot", self.WidgetBP["UMG_WP_HilbertAvatarSlot_" .. i])
      self.HilbertAvatarControllerList[i]:SetHeroIndex(i)
    end
  end
  self.WantedPosterGemSystemModule = self:GetOtherSubModule("WantedPosterGemSystem")
end

function It_CSM_PUI_WPHH_HeroGemSlotGroup:OnDestruct_Extend()
  if self.SelectIndex then
    self:SetEmphasizeVisible(self.SelectIndex, false)
  end
  for _, controller in pairs(self.HilbertAvatarControllerList) do
    controller:Release()
  end
  self.HilbertAvatarControllerList = nil
end

function It_CSM_PUI_WPHH_HeroGemSlotGroup:TryGetGemPreviewByGemID(InGemID_1, bMearge)
  self:RemoveAllGemPreview()
  if not (self.HeroList and InGemID_1) or 0 == InGemID_1 then
    self:SwitchDisplayTargetByIndex()
    return
  end
  local Select, RehearsalData = self.WantedPosterGemSystemModule:GetGemEquipTargetCharacterIndex(InGemID_1, bMearge)
  self.RehearsalData = RehearsalData or {}
  local CanRemove = false
  for index, data in pairs(self.RehearsalData) do
    self.HilbertAvatarControllerList[data.HeroIndex]:TryGetRewardGemByIndex(data.GemIndex, CanRemove)
    CanRemove = true
  end
  self:SwitchDisplayTargetByIndex(Select)
end

function It_CSM_PUI_WPHH_HeroGemSlotGroup:RemoveAllGemPreview()
  if self.RehearsalData then
    for index, Data in pairs(self.RehearsalData) do
      self.HilbertAvatarControllerList[Data.HeroIndex]:ClearRewardGem()
    end
    self.RehearsalData = nil
  end
end

function It_CSM_PUI_WPHH_HeroGemSlotGroup:FindGemLocations(InGemID_1, InGemID_2)
  local locations = {
    GemLocation_1 = nil,
    GemLocation_2 = nil,
    NilLocation = nil
  }
  local needSecond = InGemID_2 and 0 ~= InGemID_2
  local teamGemsData = self:GetTeamGemList()
  for heroIndex, heroGemData in pairs(teamGemsData) do
    for gemIndex = 1, self.MaxGemNumList[heroIndex] do
      local gemData = heroGemData[gemIndex]
      if not locations.NilLocation and 0 == gemData.GemID then
        locations.NilLocation = {HeroIndex = heroIndex, GemIndex = gemIndex}
      end
      if 0 ~= InGemID_1 and not locations.GemLocation_1 and gemData.GemID == InGemID_1 then
        locations.GemLocation_1 = {HeroIndex = heroIndex, GemIndex = gemIndex}
      end
      if needSecond and not locations.GemLocation_2 and gemData.GemID == InGemID_2 then
        locations.GemLocation_2 = {HeroIndex = heroIndex, GemIndex = gemIndex}
      end
      if locations.GemLocation_1 and (not needSecond or locations.GemLocation_2) then
        break
      end
    end
    if locations.GemLocation_1 and (not needSecond or locations.GemLocation_2) then
      break
    end
  end
  return locations
end

function It_CSM_PUI_WPHH_HeroGemSlotGroup:BuildPreviewData(locations)
  local selectHeroIndex = 0
  local gem1 = locations.GemLocation_1
  local gem2 = locations.GemLocation_2
  local nilLoc = locations.NilLocation
  local RehearsalData = {}
  if gem1 and gem2 then
    if gem2.HeroIndex == gem1.HeroIndex then
      selectHeroIndex = gem1.HeroIndex
      table.insert(RehearsalData, {
        HeroIndex = gem1.HeroIndex,
        GemIndex = math.max(gem1.GemIndex, gem2.GemIndex)
      })
    else
      selectHeroIndex = gem1.HeroIndex
      table.insert(RehearsalData, {
        HeroIndex = gem1.HeroIndex,
        GemIndex = gem1.GemIndex
      })
      table.insert(RehearsalData, {
        HeroIndex = gem2.HeroIndex,
        GemIndex = gem2.GemIndex
      })
    end
  elseif gem1 or gem2 then
    local gem = gem1 or gem2
    selectHeroIndex = gem.HeroIndex
    table.insert(RehearsalData, {
      HeroIndex = gem.HeroIndex,
      GemIndex = gem.GemIndex
    })
  elseif nilLoc then
    selectHeroIndex = nilLoc.HeroIndex
    table.insert(RehearsalData, {
      HeroIndex = nilLoc.HeroIndex,
      GemIndex = nilLoc.GemIndex
    })
  end
  if 0 == self.HeroList[selectHeroIndex] then
    selectHeroIndex = 0
  end
  return selectHeroIndex, RehearsalData
end

function It_CSM_PUI_WPHH_HeroGemSlotGroup:SwitchDisplayTargetByIndex(Index)
  if self.SelectIndex then
    self:SetEmphasizeVisible(self.SelectIndex, false)
  end
  self.SelectIndex = Index
  if self.SelectIndex then
    self:SetEmphasizeVisible(self.SelectIndex, true)
  end
end

function It_CSM_PUI_WPHH_HeroGemSlotGroup:SetEmphasizeVisible(index, isVisible)
  if index > MaxHeroNum or index < 0 then
    return
  end
  if 0 == index then
    self.WidgetBP.UMG_WP_HilbertInputHint:SetVisibility(isVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Hidden)
  else
    self.HilbertAvatarControllerList[index]:SetEmphasisDisplay(isVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Hidden)
  end
end

function It_CSM_PUI_WPHH_HeroGemSlotGroup:GetTeamGemList()
  if self.WantedPosterGemSystemModule then
    return self.WantedPosterGemSystemModule:GetTmpTeamGemData_WantedPoster()
  end
  return {}
end

return It_CSM_PUI_WPHH_HeroGemSlotGroup
