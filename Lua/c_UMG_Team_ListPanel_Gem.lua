local c_UMG_Team_ListPanel_Gem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Team_ListPanel_Gem:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TeamList_Title = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamList_Num = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.TeamUISystem = self.ParentSubModule.SubSystems.GemUISystem
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.ItemClickHandle = {}
  self.ItemRenameHandle = {}
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_Team_ListPanel_Gem : PlayerDetailDataModule is nil")
    return
  end
  self.PlayerDetailSystem = PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.PlayerDetailSystem then
    _SP.Logger.LogWarn("c_UMG_Team_ListPanel_Gem : PlayerDetailSystem is nil")
    return
  end
end

function c_UMG_Team_ListPanel_Gem:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Team_ListPanel_Gem:RefreshTeamInfo(inTeamID, TeamName)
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

function c_UMG_Team_ListPanel_Gem:OnShow()
  self:SetWidgetLuaBindingLocalizedText("TeamList_Title", 1010800010)
  if not self.TeamUISystem then
    _SP.Logger.LogWarn("c_UMG_Team_ListPanel_Gem:OnShow GetOtherSubModule:TeamModule Fail~!!!!!!!!!!!!")
    return
  end
  self.RefreshPanelHandle = self.TeamUISystem.OnEventRefreshTeamListPanel:Register(self, self.OnRefreshPanel)
  self.AllTeamInfo = self.TeamUISystem.AllTeamInfo
  self:SetWidgetLuaBindingValue("TeamList_Num", self.TeamUISystem.PreviewTeamID .. "/" .. #self.AllTeamInfo)
  self.ItemSelectHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_TeamUI.BP_OnItemSelectionChanged, self, self.OnItemSelectionChanged)
  self.ItemInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_TeamUI.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.ItemReleasedHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_TeamUI.BP_OnEntryReleased, self, self.OnEntryReleased)
  self.WidgetBP.UniFallView_TeamUI:BP_SetListItems(#self.AllTeamInfo)
  self.WidgetBP.UniFallView_TeamUI:BP_SetSelectedItem(self.TeamUISystem.PreviewTeamID - 1)
  self.WidgetBP.UniFallView_TeamUI:BP_ScrollItemIntoView(self.TeamUISystem.PreviewTeamID - 1)
  self.HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_Team_ListPanel_Gem:OnRefreshPanel()
  self:OnRefreshTeamName()
  self.WidgetBP.UniFallView_TeamUI:BP_SetSelectedItem(self.TeamUISystem.PreviewTeamID - 1)
  self.WidgetBP.UniFallView_TeamUI:BP_ScrollItemIntoView(self.TeamUISystem.PreviewTeamID - 1)
end

function c_UMG_Team_ListPanel_Gem:OnRefreshTeamName()
  local num = self.WidgetBP.UniFallView_TeamUI:GetListItems()
  for i = 1, num do
    local widget = self.WidgetBP.UniFallView_TeamUI:GetEntryWidgetFromItem(i - 1)
    if widget then
      widget.Text_Team:SetText(self.TeamUISystem.AllTeamInfo[i].TeamName)
    end
  end
end

function c_UMG_Team_ListPanel_Gem:OnEntryInitialized(DelegateID, itemIndex, Item)
  _SP.Logger.LogFormat("c_UMG_Team_ListPanel_Gem:OnEntryInitialized itemIndex:%s", itemIndex)
  self.BPItemList = {}
  local TeamID = self.AllTeamInfo[itemIndex + 1].TeamID
  local Widget = Item
  if not Widget then
    return
  end
  if self.ItemClickHandle[itemIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemClickHandle[itemIndex])
  end
  if self.ItemRenameHandle[itemIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemRenameHandle[itemIndex])
  end
  self.ItemClickHandle[itemIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnClicked, self, self.OnItemClicked, TeamID, itemIndex)
  self.ItemRenameHandle[itemIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ChangeName.OnClicked, self, self.OnClickChangeName, TeamID)
  local TeamData = self.TeamUISystem.AllTeamInfo[TeamID]
  self:OnRefreshTeamListItem(Widget, TeamData, itemIndex + 1)
  self:OnItemSelectionChanged()
  local TargetVisibility = UE.ESlateVisibility.Collapsed
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    TargetVisibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
  Widget.SPRichTextBlock_LeftKey:SetVisibility(TargetVisibility)
end

function c_UMG_Team_ListPanel_Gem:OnEntryReleased(DelegateID, itemIndex, Item)
  if self.ItemClickHandle[itemIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemClickHandle[itemIndex])
    self.ItemClickHandle[itemIndex] = nil
  end
  if self.ItemRenameHandle[itemIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemRenameHandle[itemIndex])
    self.ItemRenameHandle[itemIndex] = nil
  end
end

function c_UMG_Team_ListPanel_Gem:OnItemClicked(DelegateID, TeamID, index)
  self.WidgetBP.UniFallView_TeamUI:BP_SetSelectedItem(index)
  self.TeamUISystem:ChangePreviewTeam(TeamID)
end

function c_UMG_Team_ListPanel_Gem:OnItemSelectionChanged()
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
end

function c_UMG_Team_ListPanel_Gem:OnClose()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Team_ListPanel_Gem:OnHidden()
  _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemInitHandle)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemReleasedHandle)
  for _, v in pairs(self.ItemClickHandle) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.ItemRenameHandle) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemSelectHandle)
  self.ItemClickHandle = {}
  self.ItemRenameHandle = {}
  self.WidgetBP.UniFallView_TeamUI:BP_SetListItems(0)
  self.TeamUISystem.OnEventRefreshTeamListPanel:UnRegister(self.RefreshPanelHandle)
  if self.HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.HandleInputDeviceChanged)
  end
end

function c_UMG_Team_ListPanel_Gem:OnClickChangeName(DelegateID, TeamID)
  self.ViewModel:OpenWidget("UMG_Team_Rename")
  local UMG_Team_Rename_Lua = self.ViewModel:GetWidgetLuaObject("UMG_Team_Rename")
  UMG_Team_Rename_Lua:SetSelfTeamID(TeamID)
end

function c_UMG_Team_ListPanel_Gem:OnRefreshTeamListItem(widget, TeamData, teamIndex)
  local EnableID = 1010800004
  local text = _SP.MultiLanguageManager:GetLanguageTransData(EnableID)
  if not text then
    _SP.Logger.LogError("c_UMG_Team_ListPanel_Gem:OnRefreshTeamListItem Trans EnableID Failed pls check:%s", tostring(EnableID))
    text = ""
  end
  widget.Text_Enable:SetText(text)
  local KeyID = 1000001009
  local GamePadText = _SP.MultiLanguageManager:GetLanguageTransData(KeyID)
  if not GamePadText then
    _SP.Logger.LogError("c_UMG_Team_ListPanel_Gem:OnRefreshTeamListItem Trans KeyID Failed pls check:%s", tostring(KeyID))
    GamePadText = ""
  end
  widget.SPRichTextBlock_LeftKey:SetText(GamePadText)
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
      if not roleBaseInfo then
        _SP.Logger.LogError("c_UMG_Team_ListPanel_Gem:OnRefreshTeamListItem roleBaseInfo is nil pls check")
        HeadWidget.Switcher_Select:SetActiveWidgetIndex(1)
      else
        local level = roleBaseInfo.level
        local elementType = roleBaseInfo.Element_Type
        local rareType = roleBaseInfo.Rare_Type
        HeadWidget.Text_Level:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. tostring(level))
        local rareBgPath = self.TeamUISystem:GetCharacterRareBg(rareType)
        if rareBgPath then
          self.IconLoader:LoadIcon(rareBgPath, self, self.OnTeamListItemLoadIcon, self.WidgetBP.UniFallView_TeamUI, teamIndex, i, "Image_BG")
        end
        local elementIconPath = self.TeamUISystem:OnGetIconColorByElementType(elementType)
        if elementIconPath then
          self.IconLoader:LoadIcon(elementIconPath, self, self.OnTeamListItemLoadIcon, self.WidgetBP.UniFallView_TeamUI, teamIndex, i, "Image_Attribute")
          if self.ViewModel["CharacterElement" .. elementType] then
            HeadWidget.Image_Attribute:SetColorAndOpacity(self.ViewModel["CharacterElement" .. elementType])
          end
        end
        local HeadIconPath = self.TeamUISystem:GetCharacterCardIcon(roleBaseInfo.character_id)
        HeadWidget.Image_Head:SetVisibility(HeadIconPath and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
        if HeadIconPath then
          self.IconLoader:LoadIcon(HeadIconPath, self, self.OnTeamListItemLoadIcon, self.WidgetBP.UniFallView_TeamUI, teamIndex, i, "Image_Head")
        end
      end
    else
      HeadWidget.Switcher_Select:SetActiveWidgetIndex(1)
    end
  end
end

function c_UMG_Team_ListPanel_Gem:OnInputDeviceChanged(InputDeviceType)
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

function c_UMG_Team_ListPanel_Gem:OnTeamListItemLoadIcon(Texture, ListWidget, Index, Slot, WidgetName)
  local EntryWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not EntryWidget then
    return
  end
  local HeadWidget = EntryWidget.FallView:GetAllContainerItem()[Slot]
  if HeadWidget then
    HeadWidget[WidgetName]:SetBrushFromTexture(Texture)
  end
end

return c_UMG_Team_ListPanel_Gem
