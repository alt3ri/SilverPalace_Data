local lt_CSM_PUI_WP_HeroGemGroupItem = _SP.MakeClass("Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/lt_CSM_PUI_ControllerBase")
local MainControlGemNum = 3

function lt_CSM_PUI_WP_HeroGemGroupItem:OnConstruct_Extend(HeroIndex)
  self.MaxGemNumList = {}
  local WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  if WantedPosterGameplayModule then
    self.WantedPosterId = WantedPosterGameplayModule:GetWPEntryID() or 0
    local wpCfgData = WantedPosterGameplayModule:GetWantedPosterCfgData()
    if wpCfgData then
      self.MaxGemNumList = wpCfgData.GemLimit
    end
  end
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if self.PlayerDetailDataModule and self.WantedPosterId then
    self.HeroList = self.PlayerDetailDataModule:GetCurrentCharacterTeamIDsConst_Temp(_SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED, self.WantedPosterId)
    self.OnTmpTeamGemDataChangeHandle = self.PlayerDetailDataModule:RegisterOnTmpTeamGemDataChange(self, self.TeamGemChange)
  end
  self.WantedPosterGemSystemModule = self:GetOtherSubModule("WantedPosterGemSystem")
  self.TeamGemData = self:GetTeamGemList()
  self:SetHeroIndex(HeroIndex)
  self:SetIsSelected(false)
end

function lt_CSM_PUI_WP_HeroGemGroupItem:OnDestruct_Extend()
  if self.PlayerDetailDataModule then
    self.PlayerDetailDataModule:UnRegisterOnTmpTeamGemDataChange(self.OnTmpTeamGemDataChangeHandle)
  end
end

function lt_CSM_PUI_WP_HeroGemGroupItem:SetHeroIndex(InIndex)
  if not InIndex then
    return
  end
  self.HeroIndex = InIndex or 1
  self:SetSlotTypeStatic(1 == self.HeroIndex, self.MaxGemNumList[self.HeroIndex] or 1)
  self:UpdataAllDisplay()
end

function lt_CSM_PUI_WP_HeroGemGroupItem:SetSlotTypeStatic(IsMainController, MaxGemNum)
  if self.WidgetBP.Overlay_Main then
    self.WidgetBP.Overlay_Main:SetVisibility(IsMainController and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  for i = 1, MainControlGemNum do
    local Widget = self.WidgetBP["Dot_" .. i]
    if Widget then
      Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  for i = 1, MaxGemNum do
    local Widget = self:GetDotWidgetByIndex(i)
    if Widget then
      Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
end

function lt_CSM_PUI_WP_HeroGemGroupItem:SetIsSelected(bSelected)
  if self.WidgetBP.Select then
    self.WidgetBP.Select:SetVisibility(bSelected and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Hidden)
  end
end

function lt_CSM_PUI_WP_HeroGemGroupItem:SetGemPreviewByGemIndex(Index, bIsRemove)
  if self.TemporaryIndex then
    local Widget = self:GetDotWidgetByIndex(self.TemporaryIndex)
    if Widget then
      Widget:SetStatusStatic(self:GetGemStatus(self.TemporaryIndex))
    end
  end
  self.TemporaryIndex = Index
  local Widget = self:GetDotWidgetByIndex(self.TemporaryIndex)
  if Widget then
    if self.TeamGemData then
      if 0 ~= self.TeamGemData[self.HeroIndex][self.TemporaryIndex].GemID then
        if bIsRemove then
          self:SetDotState(Widget, 2)
        end
      else
        self:SetDotState(Widget, 1)
      end
    else
      self:SetDotState(Widget, 0)
    end
  end
end

function lt_CSM_PUI_WP_HeroGemGroupItem:ClearGemPreview()
  if self.TemporaryIndex then
    local Widget = self:GetDotWidgetByIndex(self.TemporaryIndex)
    if Widget then
      self:SetDotState(Widget, self:GetGemStatus(self.TemporaryIndex))
    end
    self.TemporaryIndex = nil
  end
end

function lt_CSM_PUI_WP_HeroGemGroupItem:PlayGetOutAnimation()
  if self.WidgetBP.Get_Out then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Get_Out)
  end
end

function lt_CSM_PUI_WP_HeroGemGroupItem:TeamGemChange()
  self.TeamGemData = self:GetTeamGemList()
  self:UpdataSlotGroupData()
end

function lt_CSM_PUI_WP_HeroGemGroupItem:GetDotWidgetByIndex(Index)
  if not self.MaxGemNumList then
    return self.WidgetBP["Dot_" .. Index]
  end
  local MaxGemNum = self.MaxGemNumList[self.HeroIndex]
  if 1 == MaxGemNum then
    if 1 == Index then
      return self.WidgetBP.Dot_2
    else
      return nil
    end
  elseif 2 == MaxGemNum then
    if 1 == Index then
      return self.WidgetBP.Dot_2
    elseif 2 == Index then
      return self.WidgetBP.Dot_3
    else
      return nil
    end
  elseif 3 == MaxGemNum then
    return self.WidgetBP["Dot_" .. Index]
  end
end

function lt_CSM_PUI_WP_HeroGemGroupItem:UpdataAllDisplay()
  self:UpdataHeroDisplay()
  self:UpdataSlotGroupData()
end

function lt_CSM_PUI_WP_HeroGemGroupItem:UpdataHeroDisplay()
  if 0 == self.HeroList[self.HeroIndex] then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    _SP.UIManager.UIIconManager:LoadCharacterHeadIcon(self.HeroList[self.HeroIndex], self, self.LoadHeroMaterialIcon)
    local CharacterData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, self.HeroList[self.HeroIndex])
    if CharacterData then
      local Quality = 0
      if CharacterData.Rare_Type ~= _SP.DataManager.DataEnumTypeConfig.ItemRare.Gold then
        Quality = 1
      end
      if self.WidgetBP.WidgetSwitcher_Quality then
        self.WidgetBP.WidgetSwitcher_Quality:SetActiveWidgetIndex(Quality)
      end
    end
  end
end

function lt_CSM_PUI_WP_HeroGemGroupItem:LoadHeroMaterialIcon(Texture)
  if self.WidgetBP.Img_Head then
    local headImageM = self.WidgetBP.Img_Head:GetDynamicMaterial()
    headImageM:SetTextureParameterValue("BaseTexture", Texture)
  end
end

function lt_CSM_PUI_WP_HeroGemGroupItem:UpdataSlotGroupData()
  self:ClearGemPreview()
  if self.WantedPosterGemSystemModule then
    self.TeamGemData = self.WantedPosterGemSystemModule:GetTmpTeamGemData_WantedPoster()
  end
  local MaxGemNum = self.MaxGemNumList[self.HeroIndex]
  if not self.TeamGemData then
    for i = 1, MaxGemNum do
      local Widget = self:GetDotWidgetByIndex(i)
      if Widget then
        self:SetDotState(Widget, 0)
      end
    end
  else
    for i = 1, MaxGemNum do
      local Widget = self:GetDotWidgetByIndex(i)
      if Widget then
        self:SetDotState(Widget, 0 ~= self.TeamGemData[self.HeroIndex][i].GemID and 1 or 0)
      end
    end
  end
end

function lt_CSM_PUI_WP_HeroGemGroupItem:GetGemStatus(index)
  if self.TeamGemData and index and self.TeamGemData[self.HeroIndex] then
    return 0 ~= self.TeamGemData[self.HeroIndex][index].GemID and 1 or 0
  else
    return 0
  end
end

function lt_CSM_PUI_WP_HeroGemGroupItem:GetTeamGemList()
  if self.WantedPosterGemSystemModule then
    return self.WantedPosterGemSystemModule:GetTmpTeamGemData_WantedPoster()
  end
  return {}
end

function lt_CSM_PUI_WP_HeroGemGroupItem:SetDotState(Widget, State)
  if not Widget or not Widget.WidgetSwitcher_Star then
    return
  end
  Widget.WidgetSwitcher_Star:SetActiveWidgetIndex(State)
end

return lt_CSM_PUI_WP_HeroGemGroupItem
