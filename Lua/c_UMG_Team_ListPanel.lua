local c_UMG_Team_ListPanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Team_ListPanel:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TeamList_Title = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamList_FastFormation = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamList_BtnIsEnable = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamList_EnableButtonVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TeamList_FightButtonVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TeamList_LevelTipsVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TeamList_LevelTips = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamList_BtnIsEnable_Fight = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamList_Num = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GamepadVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GamepadVisi1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GamepadVisi2 = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:BindingKey2TargetKey()
  self:SetWidgetLuaBindingValue("GamepadVisi", UE.ESlateVisibility.Collapsed)
  self.TeamUISystem = self.ParentSubModule.SubSystems.TeamUISystem
  self.ItemClickHandle = {}
  self.ItemRenameHandle = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_Team_ListPanel : PlayerDetailDataModule is nil")
    return
  end
  self.PlayerDetailSystem = PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.PlayerDetailSystem then
    _SP.Logger.LogWarn("c_UMG_Team_ListPanel : PlayerDetailSystem is nil")
    return
  end
end

function c_UMG_Team_ListPanel:BindingKey2TargetKey()
  self.ViewModel:BindWidgetLuaBindingKeyToTargetKey(self.ControllerID, "GamepadVisi1", "GamepadVisi")
  self.ViewModel:BindWidgetLuaBindingKeyToTargetKey(self.ControllerID, "GamepadVisi2", "GamepadVisi")
end

function c_UMG_Team_ListPanel:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Team_ListPanel:RefreshTeamInfo(inTeamID, TeamName)
  local ItemsNum = self.WidgetBP.UniFallView_TeamUI:GetListItems()
  for i = 1, ItemsNum do
    local TeamID = self.AllTeamInfo[i].TeamID
    if inTeamID == TeamID then
      local Widget = self.WidgetBP.UniFallView_TeamUI:GetEntryWidgetFromItem(i - 1)
      if Widget then
        Widget.Text_Team:SetText(TeamName)
        return
      end
    end
  end
end

function c_UMG_Team_ListPanel:OnShow()
  self.RefreshTeamNameHandle = self.TeamUISystem.OnEventRefreshTeamName:Register(self, self.RefreshTeamInfo)
  self.RefreshPanelHandle = self.TeamUISystem.OnEventRefreshPanel:Register(self, self.OnRefreshPanel)
  self.AllTeamInfo = self.TeamUISystem.AllTeamInfo
  self:SetWidgetLuaBindingLocalizedText("TeamList_FastFormation", 1010800002)
  self:SetWidgetLuaBindingLocalizedText("TeamList_BtnIsEnable_Fight", 1010800022)
  self:SetWidgetLuaBindingLocalizedText("TeamList_Title", 1010800010)
  self:SetWidgetLuaBindingValue("TeamList_Num", self.TeamUISystem.PreviewTeamID .. "/" .. #self.AllTeamInfo)
  self.ItemSelectHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_TeamUI.BP_OnItemSelectionChanged, self, self.OnItemSelectionChanged)
  self.ItemInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_TeamUI.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.ItemReleasedHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_TeamUI.BP_OnEntryReleased, self, self.OnEntryReleased)
  self.WidgetBP.UniFallView_TeamUI:BP_SetListItems(#self.AllTeamInfo)
  self.WidgetBP.UniFallView_TeamUI:BP_SetSelectedItem(self.TeamUISystem.PreviewTeamID - 1)
  self.WidgetBP.UniFallView_TeamUI:BP_ScrollItemIntoView(self.TeamUISystem.PreviewTeamID - 1)
  self:PlayAnimation("Panel_In")
  self.HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_Team_ListPanel:OnRefreshPanel()
  self.AllTeamInfo = self.TeamUISystem.AllTeamInfo
  self:OnRefreshTeamInfo()
  self.WidgetBP.UniFallView_TeamUI:BP_SetSelectedItem(self.TeamUISystem.PreviewTeamID - 1)
  self.WidgetBP.UniFallView_TeamUI:BP_ScrollItemIntoView(self.TeamUISystem.PreviewTeamID - 1)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    _SP.UIManager:SetNextNavigationTo(self.WidgetBP.UniFallView_TeamUI, self.TeamUISystem.PreviewTeamID - 1)
  end
end

function c_UMG_Team_ListPanel:OnRefreshTeamInfo()
  local num = self.WidgetBP.UniFallView_TeamUI:GetListItems()
  for i = 1, num do
    local widget = self.WidgetBP.UniFallView_TeamUI:GetEntryWidgetFromItem(i - 1)
    if widget then
      self:OnRefreshTeamListItem(widget, self.AllTeamInfo[i], i)
    end
  end
end

function c_UMG_Team_ListPanel:OnRefreshTeamName()
  local num = self.WidgetBP.UniFallView_TeamUI:GetListItems()
  for i = 1, num do
    local widget = self.WidgetBP.UniFallView_TeamUI:GetEntryWidgetFromItem(i - 1)
    if widget then
      widget.Text_Team:SetText(self.TeamUISystem.AllTeamInfo[i].TeamName)
    end
  end
end

function c_UMG_Team_ListPanel:OnEntryInitialized(DelegateID, itemIndex, Item)
  local index = itemIndex + 1
  _SP.Logger.LogFormat("c_UMG_Team_ListPanel:OnEntryInitialized itemIndex:%s", itemIndex)
  self.BPItemList = {}
  local TeamID = self.AllTeamInfo[index].TeamID
  local Widget = Item
  if not Widget then
    return
  end
  if self.ItemClickHandle[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemClickHandle[index])
  end
  if self.ItemRenameHandle[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemRenameHandle[index])
  end
  self.ItemClickHandle[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnClicked, self, function()
    self:OnItemClicked(TeamID, itemIndex)
  end)
  self.ItemRenameHandle[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ChangeName.OnClicked, self, function()
    self:OnClickChangeName(TeamID)
  end)
  local AllTeamInfo = self.TeamUISystem.AllTeamInfo
  local TeamData = AllTeamInfo[TeamID]
  self:OnRefreshTeamListItem(Widget, TeamData, index)
  self:OnItemSelectionChanged()
  local TargetVisibility = UE.ESlateVisibility.Collapsed
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    TargetVisibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
  Widget.SPRichTextBlock_LeftKey:SetVisibility(TargetVisibility)
end

function c_UMG_Team_ListPanel:OnEntryReleased(DelegateID, itemIndex, Item)
  local index = itemIndex + 1
  if self.ItemClickHandle[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemClickHandle[index])
    self.ItemClickHandle[index] = nil
  end
  if self.ItemRenameHandle[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemRenameHandle[index])
    self.ItemRenameHandle[index] = nil
  end
end

function c_UMG_Team_ListPanel:OnItemClicked(TeamID, index)
  self.TeamUISystem:ChangePreviewTeam(TeamID)
  self.WidgetBP.UniFallView_TeamUI:BP_SetSelectedItem(index)
end

function c_UMG_Team_ListPanel:OnItemSelectionChanged()
  local ItemsNum = self.WidgetBP.UniFallView_TeamUI:GetListItems()
  for i = 1, ItemsNum do
    local Widget = self.WidgetBP.UniFallView_TeamUI:GetEntryWidgetFromItem(i - 1)
    if Widget then
      Widget.Panel_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  local has, selectedItems = self.WidgetBP.UniFallView_TeamUI:BP_GetSelectedItems()
  selectedItems = selectedItems:ToTable()
  local TeamID
  for k, v in pairs(selectedItems) do
    local Widget = self.WidgetBP.UniFallView_TeamUI:GetEntryWidgetFromItem(v)
    if Widget then
      Widget.Panel_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      TeamID = self.AllTeamInfo[v + 1].TeamID
      self:SetWidgetLuaBindingValue("TeamList_Num", v + 1 .. "/" .. #self.AllTeamInfo)
    end
  end
  if not TeamID then
    return
  end
  local AllTeamInfo = self.TeamUISystem.AllTeamInfo
  local TeamData = AllTeamInfo[tonumber(TeamID)]
  if TeamData.Characters ~= nil then
    self.WidgetBP.Btn_Enable:SetIsEnabled(true)
    self:SetWidgetLuaBindingLocalizedText("TeamList_BtnIsEnable", 1010800003)
  end
  if TeamData.TeamID == self.TeamUISystem.CurrentTeamID then
    self.WidgetBP.Btn_Enable:SetIsEnabled(false)
    self:SetWidgetLuaBindingLocalizedText("TeamList_BtnIsEnable", 1010800004)
  end
  if self.TeamUISystem.TmpTeamType > 0 then
    self:SetWidgetLuaBindingValue("TeamList_FightButtonVis", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("TeamList_EnableButtonVis", UE.ESlateVisibility.Collapsed)
    if self.TeamUISystem.TmpTeamData and self.TeamUISystem:GetAverageTeamLevel() < self.TeamUISystem.TmpTeamData.RecommendLevel then
      self:SetWidgetLuaBindingLocalizedText("TeamList_LevelTips", 1010800017)
      self:SetWidgetLuaBindingValue("TeamList_LevelTipsVis", UE.ESlateVisibility.SelfHitTestInvisible)
    else
      self:SetWidgetLuaBindingValue("TeamList_LevelTipsVis", UE.ESlateVisibility.Collapsed)
    end
    local TeamData = self.TeamUISystem:GetPreviewTeamInfo()
    local isNull = true
    for i = 1, 4 do
      if TeamData.Characters[i] and 0 ~= TeamData.Characters[i] then
        isNull = false
        break
      end
    end
    if isNull then
      self:SetWidgetLuaBindingValue("TeamList_LevelTipsVis", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue("TeamList_FightButtonVis", UE.ESlateVisibility.Collapsed)
    end
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false, false, false)
  else
    self:SetWidgetLuaBindingValue("TeamList_LevelTipsVis", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("TeamList_FightButtonVis", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("TeamList_EnableButtonVis", UE.ESlateVisibility.SelfHitTestInvisible)
    local TeamData = self.TeamUISystem:GetPreviewTeamInfo()
    local isNull = true
    for i = 1, 4 do
      if TeamData.Characters[i] and 0 ~= TeamData.Characters[i] then
        isNull = false
        break
      end
    end
    if isNull then
      self:SetWidgetLuaBindingValue("TeamList_EnableButtonVis", UE.ESlateVisibility.Collapsed)
    end
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, false, false, false)
  end
end

function c_UMG_Team_ListPanel:OnHidden()
  if self.ItemInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemInitHandle)
    self.ItemInitHandle = nil
  end
  if self.ItemReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemReleasedHandle)
    self.ItemReleasedHandle = nil
  end
  if self.ItemSelectHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemSelectHandle)
    self.ItemSelectHandle = nil
  end
  for _, v in pairs(self.ItemClickHandle) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.ItemClickHandle = {}
  for _, v in pairs(self.ItemRenameHandle) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.ItemRenameHandle = {}
  self.WidgetBP.UniFallView_TeamUI:BP_SetListItems(0)
  self.TeamUISystem.OnEventRefreshTeamName:UnRegister(self.RefreshTeamNameHandle)
  self.TeamUISystem.OnEventRefreshPanel:UnRegister(self.RefreshPanelHandle)
  if self.HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.HandleInputDeviceChanged)
  end
end

function c_UMG_Team_ListPanel:OnClickChangeName(TeamID)
  self.ViewModel:OpenWidget("UMG_Team_Rename")
  local UMG_Team_Rename = self.ViewModel:GetWidgetLuaObject("UMG_Team_Rename")
  UMG_Team_Rename:SetSelfTeamID(TeamID)
end

function c_UMG_Team_ListPanel:OnRefreshTeamListItem(widget, TeamData, teamIndex)
  local text = _SP.MultiLanguageManager:GetLanguageTransData(1010800004)
  widget.Text_Enable:SetText(text)
  widget.Text_Team:SetText(TeamData.TeamName)
  widget.Panel_Enable:SetVisibility(UE.ESlateVisibility.Collapsed)
  if TeamData.TeamID == self.TeamUISystem.CurrentTeamID then
    widget.Panel_Enable:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  widget.FallView:SetShowItemCount(4)
  for i = 1, 4 do
    local HeadWidget = widget.FallView:GetAllContainerItem()[i]
    HeadWidget.Switcher_Select:SetActiveWidgetIndex(0)
    HeadWidget.Image_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
    HeadWidget.Panel_Team:SetVisibility(UE.ESlateVisibility.Collapsed)
    local characterID = TeamData.Characters[i]
    if 0 ~= characterID and nil ~= characterID then
      local roleBaseInfo = self.PlayerDetailSystem:GetCharacterBaseInfo(characterID)
      local level = roleBaseInfo.level
      local elementType = roleBaseInfo.Element_Type
      local rareType = roleBaseInfo.Rare_Type
      HeadWidget.Text_Level:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. tostring(level))
      local rareBgPath = self.TeamUISystem:GetCharacterRareBg(rareType)
      if rareBgPath then
        self.IconLoader:LoadIcon(rareBgPath, self, self.OnTeamListItemLoadIcon, self.WidgetBP.UniFallView_TeamUI, teamIndex, i, "Image_BG")
      end
      local elementIconPath = self.TeamUISystem:OnGetIconByElementType(elementType)
      if elementIconPath then
        self.IconLoader:LoadIcon(elementIconPath, self, self.OnTeamListItemLoadIcon, self.WidgetBP.UniFallView_TeamUI, teamIndex, i, "Image_Attribute")
        if self.ViewModel["CharacterElement" .. elementType] then
          HeadWidget.Image_Attribute:SetColorAndOpacity(_SP.TypeConversion.toUELinearColor(self.ViewModel["CharacterElement" .. elementType]))
        end
      end
      local HeadIconPath = self.PlayerDetailSystem:GetCharacterCardIcon(characterID)
      HeadWidget.Image_Head:SetVisibility(HeadIconPath and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
      if HeadIconPath then
        self.IconLoader:LoadIcon(HeadIconPath, self, self.OnTeamListItemLoadIcon, self.WidgetBP.UniFallView_TeamUI, teamIndex, i, "Image_Head")
      end
    else
      HeadWidget.Switcher_Select:SetActiveWidgetIndex(1)
    end
  end
end

function c_UMG_Team_ListPanel:Btn_Enable_OnButtonClicked()
  self.TeamUISystem:EnableTeam()
  self.ViewModel:CloseWidget("UMG_Team_List")
  self.TeamUISystem:OnBackToMain()
end

function c_UMG_Team_ListPanel:Btn_StartFight_OnButtonClicked()
  if self.TeamUISystem.TmpTeamType == _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_DUNGEON then
    local RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
    if RepeatableDungeonSystemModule then
      self.TeamUISystem:SetInBattle()
      RepeatableDungeonSystemModule:ReqEnterDungeon(self.TeamUISystem.TmpTeamID)
    end
  elseif self.TeamUISystem.TmpTeamType == _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED then
    local WantedPosterEnter = self:GetOtherSubModule("WantedPosterEnter")
    if WantedPosterEnter then
      self.TeamUISystem:SetInBattle()
      WantedPosterEnter:RequestEnterWP(self.TeamUISystem.TmpTeamData.WantedPosterID)
    end
  end
end

function c_UMG_Team_ListPanel:Btn_FastFormation_OnButtonClicked()
  self.TeamUISystem:SetIsSingle(false)
  self.ViewModel:CloseWidget("UMG_Team_List")
  self.ViewModel:CloseWidget("UMG_Team_Main")
  self.ViewModel:OpenWidget("UMG_Team_Select")
  local UMG_Team_Select = self.ViewModel:GetWidgetLuaObject("UMG_Team_Select")
  UMG_Team_Select:SetNotBeforeMain()
end

function c_UMG_Team_ListPanel:OnInputDeviceChanged(InputDeviceType)
  local TargetVisibility = UE.ESlateVisibility.Collapsed
  if 2 == InputDeviceType then
    TargetVisibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
  local ItemsNum = self.WidgetBP.UniFallView_TeamUI:GetListItems()
  for i = 1, ItemsNum do
    local Widget = self.WidgetBP.UniFallView_TeamUI:GetEntryWidgetFromItem(i - 1)
    if Widget then
      Widget.SPRichTextBlock_LeftKey:SetVisibility(TargetVisibility)
    end
  end
end

function c_UMG_Team_ListPanel:OnGamepadYKey()
  if self.ViewModel.TeamList_EnableButtonVis ~= UE.ESlateVisibility.Collapsed then
    self:Btn_Enable_OnButtonClicked()
  end
end

function c_UMG_Team_ListPanel:OnTeamListItemLoadIcon(Texture, ListWidget, Index, Slot, WidgetName)
  local EntryWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not EntryWidget then
    return
  end
  local HeadWidget = EntryWidget.FallView:GetAllContainerItem()[Slot]
  if HeadWidget then
    HeadWidget[WidgetName]:SetBrushFromTexture(Texture)
  end
end

return c_UMG_Team_ListPanel
