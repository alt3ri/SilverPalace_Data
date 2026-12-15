local c_UMG_Team_SelectPanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Team_SelectPanel:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TeamSelect_Title = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamSelect_Details = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamSelect_ButtonType = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SortOrderIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    SortTypeVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SortTypeText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HasFilterIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    TeamSelect_NoSelectTip_1 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamSelect_NoSelectTip_2 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamSelect_OK = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GamepadVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DetailsBtnVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GamepadVisi1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GamepadVisi2 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GamepadVisi3 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TeamSelect_FilterGamepadTip = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self:SetVMDefaultValue()
  self.TeamUISystem = self.ParentSubModule.SubSystems.TeamUISystem
  self.bind = {}
  self.HoverBinds = {}
  self.btnSortBinds = {}
  self.btnHoveredSortBinds = {}
  self.btnUnhoveredSortBinds = {}
  self.ClickID = 0
  self.CharacterID = 0
  self.ShowSortType = false
  self.TeamUISystem.OnEventButtonTextChange:Bind(self, self.SetButtonText)
  self.TeamUISystem.OnEventCharacterMultiple:Bind(self, self.OnRefreshCharacterList)
  self.HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_Team_SelectPanel : PlayerDetailDataModule is nil")
    return
  end
  self.PlayerDetailSystem = PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.PlayerDetailSystem then
    _SP.Logger.LogWarn("c_UMG_Team_SelectPanel : PlayerDetailSystem is nil")
    return
  end
  self._inAnimationHandleID = self:RegisterCommonInAnimationEndDelegate(self, self._OnCommonInAnimationEnd)
end

function c_UMG_Team_SelectPanel:SetVMDefaultValue()
  self:SetWidgetLuaBindingValue("TeamSelect_FilterGamepadTip", "<img id=\"Gamepad_DPad_Down\"/>")
end

function c_UMG_Team_SelectPanel:OnUnInitialize()
  if self.HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.HandleInputDeviceChanged)
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self._inAnimationHandleID then
    self:UnRegisterCommonInAnimationEndDelegate(self._inAnimationHandleID)
    self._inAnimationHandleID = nil
  end
end

function c_UMG_Team_SelectPanel:_OnCommonInAnimationEnd()
  _SP.UIManager:EnableInput()
end

function c_UMG_Team_SelectPanel:OnShow()
  self:InitTrans()
  self.TeamUISystem:RefreshSelectedCharacterIDs()
  self:InitSortList()
  self:InitCharacterListInfo()
  self:SetTeamNameBoard()
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice(), true)
  if _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.CharacterShow) then
    self:SetWidgetLuaBindingValue("DetailsBtnVisi", UE.ESlateVisibility.Visible)
  else
    self:SetWidgetLuaBindingValue("DetailsBtnVisi", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Team_SelectPanel:InitTrans()
  self:SetWidgetLuaBindingLocalizedText("TeamSelect_Title", 1010800005)
  self:SetWidgetLuaBindingLocalizedText("TeamSelect_Details", 1010800006)
  self:SetWidgetLuaBindingLocalizedText("TeamSelect_OK", 1700000029)
  self:SetWidgetLuaBindingLocalizedText("TeamSelect_NoSelectTip_1", 1010800023)
  self:SetWidgetLuaBindingLocalizedText("TeamSelect_NoSelectTip_2", 1010800024)
end

function c_UMG_Team_SelectPanel:OnClickedSortTypeButton(Index, SortType)
  local SortList = self.WidgetBP.UMG_Common_FilterCombox.UMG_Common_ComboBoxWithSort_Up.UniFallView_OptionList
  local num = SortList:GetListItems()
  for i = 1, num do
    local widget = SortList:GetEntryWidgetFromItem(i - 1)
    if widget then
      widget.FrameFocus:SetVisibility(UE.ESlateVisibility.Collapsed)
      widget.CheckBox_State:SetIsChecked(self.SortInfo[i].sortType == SortType)
    end
  end
  self.TeamUISystem.SortData.sortType = SortType
  self.TeamUISystem:SaveSortInfo()
  self:InitCharacterListInfo()
  self:RefreshSortState()
  self:ChangeSortTypeListShowState(false)
  _SP.UIManager:SwitchFocus(self.WidgetBP.UMG_Common_FilterCombox.UMG_Common_ComboBoxWithSort_Up.Button_OpenOptionList)
  self.WidgetBP.UniFallView_CharacterList:BP_SetSelectedItem(0)
end

function c_UMG_Team_SelectPanel:OnHoveredSortTypeButton(Index, SortType)
  local SortList = self.WidgetBP.UMG_Common_FilterCombox.UMG_Common_ComboBoxWithSort_Up.UniFallView_OptionList
  local widget = SortList:GetEntryWidgetFromItem(Index - 1)
  if widget then
    widget.Image_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_Team_SelectPanel:OnUnhoveredSortTypeButton(Index, SortType)
  local SortList = self.WidgetBP.UMG_Common_FilterCombox.UMG_Common_ComboBoxWithSort_Up.UniFallView_OptionList
  local widget = SortList:GetEntryWidgetFromItem(Index - 1)
  if widget then
    widget.Image_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Team_SelectPanel:OnClickedSortOrderButton()
  self.TeamUISystem.SortData.sortOrder = self.TeamUISystem.SortData.sortOrder % 2 + 1
  self.TeamUISystem:SaveSortInfo()
  self:InitCharacterListInfo()
  self:RefreshSortState()
end

function c_UMG_Team_SelectPanel:RefreshSortState()
  for k, v in ipairs(self.SortInfo) do
    if v.sortType == self.TeamUISystem.SortData.sortType then
      self:SetWidgetLuaBindingLocalizedText("SortTypeText", v.transID)
    end
  end
  if self.TeamUISystem.SortData.sortOrder == _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder.Ascending then
    self:SetWidgetLuaBindingValue("SortOrderIndex", 1)
  elseif self.TeamUISystem.SortData.sortOrder == _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder.Descending then
    self:SetWidgetLuaBindingValue("SortOrderIndex", 0)
  end
end

function c_UMG_Team_SelectPanel:OnEntrySortInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  _SP.Logger.Log("c_UMG_Team_SelectPanel : OnEntrySortInitialized init " .. Index)
  if Widget then
    Widget.SPRichTextBlock_Option:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.SortInfo[Index].transID))
    Widget.CheckBox_State:SetIsChecked(self.SortInfo[Index].sortType == self.TeamUISystem.SortData.sortType)
    if self.btnSortBinds[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.btnSortBinds[Index])
    end
    self.btnSortBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Select.OnClicked, self, function()
      self:OnClickedSortTypeButton(Index, self.SortInfo[Index].sortType)
      _SP.Logger.Log("c_UMG_Team_SelectPanel : Button_Select OnClicked " .. Index .. " " .. self.SortInfo[Index].sortType)
    end)
    if self.btnHoveredSortBinds[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.btnHoveredSortBinds[Index])
    end
    self.btnHoveredSortBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Select.OnHovered, self, function()
      self:OnHoveredSortTypeButton(Index, self.SortInfo[Index].sortType)
      _SP.Logger.Log("c_UMG_Team_SelectPanel : Button_Select OnHovered " .. Index .. " " .. self.SortInfo[Index].sortType)
    end)
    if self.btnUnhoveredSortBinds[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.btnUnhoveredSortBinds[Index])
    end
    self.btnUnhoveredSortBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Select.OnUnhovered, self, function()
      self:OnUnhoveredSortTypeButton(Index, self.SortInfo[Index].sortType)
      _SP.Logger.Log("c_UMG_Team_SelectPanel : Button_Select OnUnhovered " .. Index .. " " .. self.SortInfo[Index].sortType)
    end)
    _SP.Logger.Log("c_UMG_Team_SelectPanel : OnEntrySortInitialized finish " .. Index)
  end
end

function c_UMG_Team_SelectPanel:OnEntrySortReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.btnSortBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnSortBinds[Index])
    self.btnSortBinds[Index] = nil
  end
  if self.btnHoveredSortBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnHoveredSortBinds[Index])
    self.btnHoveredSortBinds[Index] = nil
  end
  if self.btnUnhoveredSortBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnUnhoveredSortBinds[Index])
    self.btnUnhoveredSortBinds[Index] = nil
  end
end

function c_UMG_Team_SelectPanel:InitSortList()
  self.SortInfo = {
    {
      sortType = _SP.DataManager.DataEnumTypeConfig.CharacterSortType.Level,
      transID = 1010700061
    },
    {
      sortType = _SP.DataManager.DataEnumTypeConfig.CharacterSortType.Rare,
      transID = 1010700060
    }
  }
  local SortList = self.WidgetBP.UMG_Common_FilterCombox.UMG_Common_ComboBoxWithSort_Up.UniFallView_OptionList
  if self.UniFallViewSortHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.UniFallViewSortHandle)
  end
  if self.UniFallViewSortReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.UniFallViewSortReleasedHandle)
  end
  self.UniFallViewSortHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(SortList.BP_OnEntryInitialized, self, self.OnEntrySortInitialized)
  self.UniFallViewSortReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(SortList.BP_OnEntryReleased, self, self.OnEntrySortReleased)
  SortList:BP_SetListItems(2)
  self:RefreshSortState()
end

function c_UMG_Team_SelectPanel:GetWidgetByCharacterID(CharacterID)
  if not self.AllCharacterInfo then
    return nil
  end
  for Index, v in pairs(self.AllCharacterInfo) do
    if v.data.character_id == CharacterID then
      local Widget = self.WidgetBP.UniFallView_CharacterList:GetEntryWidgetFromItem(Index - 1)
      self.WidgetBP.UniFallView_CharacterList:BP_SetSelectedItem(Index - 1)
      if Widget then
        return Widget
      else
        return nil
      end
    end
  end
  return nil
end

function c_UMG_Team_SelectPanel:OnEntryCharacterListAllInitialized()
  for i, v in ipairs(self.AllCharacterInfo) do
    if v and self.CharacterID == v.characterID then
      self.WidgetBP.UniFallView_CharacterList:BP_SetSelectedItem(i - 1)
      return
    end
  end
end

function c_UMG_Team_SelectPanel:OnEntryCharacterListInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  _SP.Logger.Log("c_UMG_Team_SelectPanel : OnEntryCharacterListInitialized init " .. Index)
  if Widget then
    _SP.UIManager:SetNavigationContextId(Widget, 0, false, false)
    local HeadWidget = Widget
    local CharacterInfo = self.AllCharacterInfo[Index]
    HeadWidget.Switcher_Select:SetActiveWidgetIndex(0)
    HeadWidget.Image_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
    HeadWidget.Panel_Team:SetVisibility(UE.ESlateVisibility.Collapsed)
    if not CharacterInfo then
      return
    end
    if Index == self.ClickID or self.CharacterID == CharacterInfo.characterID then
      HeadWidget.Image_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    HeadWidget.Switcher_Team:SetActiveWidgetIndex(0)
    local roleBaseInfo = self.PlayerDetailSystem:GetCharacterBaseInfo(CharacterInfo.characterID)
    local level = roleBaseInfo.level
    local elementType = roleBaseInfo.Element_Type
    local rareType = roleBaseInfo.Rare_Type
    HeadWidget.Text_Level:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. tostring(level))
    local rareBgPath = self.TeamUISystem:GetCharacterRareBg(rareType)
    if rareBgPath then
      self.IconLoader:LoadIcon(rareBgPath, self, self.OnListLoadIcon, self.WidgetBP.UniFallView_CharacterList, Index, "Image_BG")
    end
    local elementIconPath = self.TeamUISystem:OnGetIconByElementType(elementType)
    if elementIconPath then
      self.IconLoader:LoadIcon(elementIconPath, self, self.OnListLoadIcon, self.WidgetBP.UniFallView_CharacterList, Index, "Image_Attribute")
      if self.ViewModel["CharacterElement" .. elementType] then
        HeadWidget.Image_Attribute:SetColorAndOpacity(_SP.TypeConversion.toUELinearColor(self.ViewModel["CharacterElement" .. elementType]))
      end
    end
    local HeadIconPath = self.PlayerDetailSystem:GetCharacterCardIcon(CharacterInfo.characterID)
    HeadWidget.Image_Head:SetVisibility(HeadIconPath and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    if HeadIconPath then
      self.IconLoader:LoadIcon(HeadIconPath, self, self.OnListLoadIcon, self.WidgetBP.UniFallView_CharacterList, Index, "Image_Head")
    end
    if CharacterInfo.inTeam then
      HeadWidget.Panel_Team:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      HeadWidget.Text_Multiple:SetText(tostring(Index))
    end
    if self.bind[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.bind[Index])
    end
    self.bind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(HeadWidget.Button_Click.OnClicked, self, function()
      self:OnClickCharacter(Index, self.AllCharacterInfo[Index])
    end)
    if self.HoverBinds[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.HoverBinds[Index])
      self.HoverBinds[Index] = nil
    end
    self.HoverBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(HeadWidget.Button_Click.OnHovered, self, function()
      self:OnHvoeredCharacter(Index, self.AllCharacterInfo[Index])
    end)
    _SP.Logger.Log("c_UMG_Team_SelectPanel : OnEntryCharacterListInitialized finish " .. Index)
  end
end

function c_UMG_Team_SelectPanel:OnEntryCharacterListReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.bind[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bind[Index])
    self.bind[Index] = nil
  end
end

function c_UMG_Team_SelectPanel:OnEntryCharacterListMultipleInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  _SP.Logger.Log("c_UMG_Team_SelectPanel : OnEntryCharacterListMultipleInitialized init " .. Index)
  if Widget then
    _SP.UIManager:SetNavigationContextId(Widget, 1, false, false)
    local HeadWidget = Widget
    HeadWidget.Switcher_Select:SetActiveWidgetIndex(0)
    HeadWidget.Image_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
    HeadWidget.Panel_Team:SetVisibility(UE.ESlateVisibility.Collapsed)
    local CharacterInfo = self.AllCharacterInfo[Index]
    if not CharacterInfo then
      return
    end
    if self.TeamUISystem.selectedInstIDs[CharacterInfo.characterID] then
      HeadWidget.Image_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      HeadWidget.Panel_Team:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      HeadWidget.Text_Multiple:SetText(tostring(self.TeamUISystem.selectedInstIDs[CharacterInfo.characterID]))
      HeadWidget.Switcher_Team:SetActiveWidgetIndex(1)
    end
    local roleBaseInfo = self.PlayerDetailSystem:GetCharacterBaseInfo(CharacterInfo.characterID)
    local level = roleBaseInfo.level
    local elementType = roleBaseInfo.Element_Type
    local rareType = roleBaseInfo.Rare_Type
    HeadWidget.Text_Level:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. tostring(level))
    local rareBgPath = self.TeamUISystem:GetCharacterRareBg(rareType)
    if rareBgPath then
      self.IconLoader:LoadIcon(rareBgPath, self, self.OnListLoadIcon, self.WidgetBP.UniFallView_CharacterList, Index, "Image_BG")
    end
    local elementIconPath = self.TeamUISystem:OnGetIconByElementType(elementType)
    if elementIconPath then
      self.IconLoader:LoadIcon(elementIconPath, self, self.OnListLoadIcon, self.WidgetBP.UniFallView_CharacterList, Index, "Image_Attribute")
      if self.ViewModel["CharacterElement" .. elementType] then
        HeadWidget.Image_Attribute:SetColorAndOpacity(_SP.TypeConversion.toUELinearColor(self.ViewModel["CharacterElement" .. elementType]))
      end
    end
    local HeadIconPath = self.PlayerDetailSystem:GetCharacterCardIcon(CharacterInfo.characterID)
    HeadWidget.Image_Head:SetVisibility(HeadIconPath and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    if HeadIconPath then
      self.IconLoader:LoadIcon(HeadIconPath, self, self.OnListLoadIcon, self.WidgetBP.UniFallView_CharacterList, Index, "Image_Head")
    end
    if self.bind[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.bind[Index])
    end
    self.bind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(HeadWidget.Button_Click.OnClicked, self, function()
      self:OnClickCharacterMultiple(Index, self.AllCharacterInfo[Index])
    end)
    _SP.Logger.Log("c_UMG_Team_SelectPanel : OnEntryCharacterListMultipleInitialized finish " .. Index)
  end
end

function c_UMG_Team_SelectPanel:OnEntryCharacterListMultipleReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.bind[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bind[Index])
    self.bind[Index] = nil
  end
end

function c_UMG_Team_SelectPanel:InitCharacterListInfo()
  local hasFilter, allCharacterInfo = self.TeamUISystem:GetAllCharacterList()
  self.AllCharacterInfo = allCharacterInfo
  self:SetWidgetLuaBindingValue("HasFilterIndex", hasFilter and 1 or 0)
  if self.UniFallViewHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.UniFallViewHandle)
  end
  if self.UniFallViewReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.UniFallViewReleasedHandle)
  end
  if self.UnifallViewFinishInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UnifallViewFinishInitHandle)
    self.UnifallViewFinishInitHandle = nil
  end
  for k, v in pairs(self.bind) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
      v = nil
    end
  end
  for k, v in pairs(self.HoverBinds) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
    v = nil
  end
  self.HoverBinds = {}
  self.bind = {}
  if self.TeamUISystem.bIsSingle then
    self.ClickID = 0
    self.CharacterID = self.TeamUISystem.InstID
    self.TeamUISystem:RefreshTempTeamInfoSingle()
    self.UniFallViewHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_CharacterList.BP_OnEntryInitialized, self, self.OnEntryCharacterListInitialized)
    self.UniFallViewReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_CharacterList.BP_OnEntryReleased, self, self.OnEntryCharacterListReleased)
  else
    self.TeamUISystem:RefreshTempTeamInfoMultiple()
    self.UniFallViewHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_CharacterList.BP_OnEntryInitialized, self, self.OnEntryCharacterListMultipleInitialized)
    self.UniFallViewReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_CharacterList.BP_OnEntryReleased, self, self.OnEntryCharacterListMultipleReleased)
  end
  self.UnifallViewFinishInitHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_CharacterList.BP_OnListInitFinished, self, self.OnEntryCharacterListAllInitialized)
  _SP.Logger.Log("c_UMG_Team_SelectPanel : InitCharacterListInfo Character num " .. #self.AllCharacterInfo)
  self.WidgetBP.UniFallView_CharacterList:BP_SetListItems(#self.AllCharacterInfo)
end

function c_UMG_Team_SelectPanel:OnRefreshCharacterList()
  local ItemsNum = self.WidgetBP.UniFallView_CharacterList:GetListItems()
  if self.TeamUISystem.bIsSingle then
    for j = 1, ItemsNum do
      local Widget = self.WidgetBP.UniFallView_CharacterList:GetEntryWidgetFromItem(j - 1)
      if Widget then
        self:OnEntryCharacterListInitialized(nil, j - 1, Widget)
      end
    end
  else
    for j = 1, ItemsNum do
      local Widget = self.WidgetBP.UniFallView_CharacterList:GetEntryWidgetFromItem(j - 1)
      if Widget then
        self:OnEntryCharacterListMultipleInitialized(nil, j - 1, Widget)
      end
    end
  end
end

function c_UMG_Team_SelectPanel:OnHidden()
  if self.UniFallViewHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.UniFallViewHandle)
    self.UniFallViewHandle = nil
  end
  if self.UniFallViewReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.UniFallViewReleasedHandle)
    self.UniFallViewReleasedHandle = nil
  end
  if self.UniFallViewSortHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.UniFallViewSortHandle)
    self.UniFallViewSortHandle = nil
  end
  if self.UniFallViewSortReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.UniFallViewSortReleasedHandle)
    self.UniFallViewSortReleasedHandle = nil
  end
  if self.UniFallViewGemHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewGemHandle)
    self.UniFallViewGemHandle = nil
  end
  if self.UniFallViewGemReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewGemReleasedHandle)
    self.UniFallViewGemReleasedHandle = nil
  end
  if self.UnifallViewFinishInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UnifallViewFinishInitHandle)
    self.UnifallViewFinishInitHandle = nil
  end
  self:ClearBtnBinds()
  self.TeamUISystem:RefreshSelectedCharacterIDs()
  self.ShowSortType = false
  self:SetWidgetLuaBindingValue("SortTypeVis", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Team_SelectPanel:ClearBtnBinds()
  for k, v in pairs(self.bind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
    v = nil
  end
  self.bind = {}
  for k, v in pairs(self.HoverBinds) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
    v = nil
  end
  self.HoverBinds = {}
  for k, v in pairs(self.btnSortBinds) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
    v = nil
  end
  self.btnSortBinds = {}
  for k, v in pairs(self.btnHoveredSortBinds) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
    v = nil
  end
  self.btnHoveredSortBinds = {}
  for k, v in pairs(self.btnUnhoveredSortBinds) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
    v = nil
  end
  self.btnUnhoveredSortBinds = {}
end

function c_UMG_Team_SelectPanel:OnHvoeredCharacter(index, CharacterInfo)
  if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  if 0 == self.WidgetBP.Switcher_Role:GetActiveWidgetIndex() then
    self:OnClickCharacter(index, CharacterInfo)
  end
end

function c_UMG_Team_SelectPanel:OnClickCharacter(index, CharacterInfo)
  if not CharacterInfo then
    _SP.Logger.LogFormat("c_UMG_Team_SelectPanel:OnClickCharacter index = %s  characterInfo is nil")
    return
  end
  _SP.Logger.LogFormat("c_UMG_Team_SelectPanel:OnClickCharacter index = %s  characterID = %s", index, CharacterInfo.characterID)
  if self.ClickID == index then
    return
  end
  self.TeamUISystem:OnClickCharacter(CharacterInfo.characterID)
  self.ClickID = index
  self.CharacterID = CharacterInfo.characterID
  self.TeamUISystem:RefreshTempTeamInfoSingle()
  self:OnRefreshCharacterList()
  self:SetTeamNameBoard()
  self.ParentSubModule:OnGuideAction("TeamGuide_Step3")
end

function c_UMG_Team_SelectPanel:OnClickCharacterMultiple(index, CharacterInfo)
  if not CharacterInfo then
    _SP.Logger.LogFormat("c_UMG_Team_SelectPanel:OnClickCharacterMultiple index = %s  characterInfo is nil")
    return
  end
  _SP.Logger.LogFormat("c_UMG_Team_SelectPanel:OnClickCharacterMultiple index = %s  characterID = %s", index, CharacterInfo.characterID)
  self.TeamUISystem:OnClickCharacter(CharacterInfo.characterID)
  self.TeamUISystem:RefreshTempTeamInfoMultiple()
  self:SetTeamNameBoard()
end

function c_UMG_Team_SelectPanel:OnGemEntryInitialized(DelegateID, Index, Widget, curCharacterIndex)
  Index = Index + 1
  _SP.Logger.Log("c_UMG_Team_SelectPanel : OnGemEntryInitialized init " .. curCharacterIndex .. " " .. Index)
  if Widget then
    local teamGemInfo = self.TeamUISystem:GetPresetTeamGemInfo()
    local characterGemInfo = teamGemInfo[curCharacterIndex]
    if not characterGemInfo then
      Widget.Image_JeweledIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
      return
    end
    local CharacterID = characterGemInfo.CharacterID
    local gemSlotInfo = characterGemInfo.GemSlotInfo[Index]
    local hasCharacter = true
    if 0 == CharacterID then
      hasCharacter = false
    end
    local gemIconM = Widget.Image_JeweledIcon:GetDynamicMaterial()
    Widget.Image_JeweledIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
    if gemSlotInfo.hasGem then
      local gemIconPath = self.TeamUISystem:GetGemIconPath(gemSlotInfo.GemData.ID)
      self.IconLoader:LoadIcon(gemIconPath.Icon, self, self.OnGemLoadIcon, Index)
    end
    if gemSlotInfo.canUse then
      gemIconM:SetScalarParameterValue("Desaturation", 0)
    else
      gemIconM:SetScalarParameterValue("Desaturation", 1)
    end
    _SP.Logger.Log("c_UMG_Team_SelectPanel : OnGemEntryInitialized finish " .. curCharacterIndex .. " " .. Index)
  end
end

function c_UMG_Team_SelectPanel:OnGemEntryReleased(DelegateID, Index, Widget, curCharacterIndex)
  Index = Index + 1
end

function c_UMG_Team_SelectPanel:OnGemLoadIcon(Texture, GemIndex)
  local GemWidget = self.WidgetBP.Team_NameBoard.UniFallView_JeweledList:GetEntryWidgetFromItem(GemIndex - 1)
  if not GemWidget then
    return
  end
  local gemIconM = GemWidget.Image_JeweledIcon:GetDynamicMaterial()
  gemIconM:SetTextureParameterValue("BaseTexture", Texture)
  GemWidget.Image_JeweledIcon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Team_SelectPanel:OnLoadIcon(Texture, ImgWidget)
  if not ImgWidget then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

function c_UMG_Team_SelectPanel:OnListLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  ImgWidget[WidgetName]:SetBrushFromTexture(Texture)
end

function c_UMG_Team_SelectPanel:OnInputDeviceChanged(DeviceType, bInit)
  if self.UniFallViewHandle == nil then
    return
  end
  self.WidgetBP.UMG_Common_FilterCombox.GamepadVisi = 2 ~= DeviceType and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
end

function c_UMG_Team_SelectPanel:SetTeamNameBoard()
  if self.TeamUISystem.bIsSingle then
    if 0 ~= self.CharacterID and self.CharacterID ~= nil then
      self.WidgetBP.Switcher_Role:SetActiveWidgetIndex(0)
    else
      self.WidgetBP.Switcher_Role:SetActiveWidgetIndex(1)
      return
    end
  else
    self.WidgetBP.Switcher_Role:SetActiveWidgetIndex(2)
    return
  end
  local name = self.PlayerDetailSystem:GetCharacterName(self.CharacterID)
  local curCharacterID = self.PlayerDetailSystem:GetCharacterIDByInstID(self.CharacterID)
  if 1001 == curCharacterID then
    local playerInfo = _SP.NetWork:GetPlayerInfo()
    if playerInfo then
      name = playerInfo.role_name
    end
  end
  local roleBaseInfo = self.PlayerDetailSystem:GetCharacterBaseInfo(self.CharacterID)
  local level = roleBaseInfo.level
  local identityType = roleBaseInfo.Identity_Type
  local elementType = roleBaseInfo.Element_Type
  local Widget = self.WidgetBP.Team_NameBoard
  if Widget then
    Widget:PlayAnimation(Widget.Common_In)
    Widget.Text_Level:SetText(tostring(level))
    Widget.Text_Name:SetText(tostring(name))
    local elementIconPath = self.TeamUISystem:OnGetIconByElementType(elementType)
    if elementIconPath then
      self.IconLoader:LoadIcon(elementIconPath, self, self.OnLoadIcon, Widget.Image_Attribute)
      if self.ViewModel["CharacterElement" .. elementType] then
        Widget.Image_Attribute:SetColorAndOpacity(_SP.TypeConversion.toUELinearColor(self.ViewModel["CharacterElement" .. elementType]))
      end
    end
    local identityIconPath = self.TeamUISystem:OnGetIconByIdentityType(identityType)
    if identityIconPath then
      self.IconLoader:LoadIcon(identityIconPath, self, self.OnLoadIcon, Widget.Image_Type)
    end
    if self.UniFallViewGemHandle then
      self:RefreshGemListInfo()
    else
      self.UniFallViewGemHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_JeweledList.BP_OnEntryInitialized, self, self.OnGemEntryInitialized, self.TeamUISystem.PositionID)
      self.UniFallViewGemReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_JeweledList.BP_OnEntryReleased, self, self.OnGemEntryReleased, self.TeamUISystem.PositionID)
      Widget.UniFallView_JeweledList:BP_SetListItems(3)
    end
  end
end

function c_UMG_Team_SelectPanel:RefreshGemListInfo()
  local Widget = self.WidgetBP.Team_NameBoard
  local ItemsNum = Widget.UniFallView_JeweledList:GetListItems()
  for j = 1, ItemsNum do
    local Widget = Widget.UniFallView_JeweledList:GetEntryWidgetFromItem(j - 1)
    if Widget then
      self:OnGemEntryInitialized(nil, j - 1, Widget, self.TeamUISystem.PositionID)
    end
  end
end

function c_UMG_Team_SelectPanel:SetButtonText(TextType)
  local testID
  if TextType == self.ParentSubModule.SubModuleConfig.TextEnum.Join then
    testID = 1010800007
  elseif TextType == self.ParentSubModule.SubModuleConfig.TextEnum.Change then
    testID = 1010800008
  elseif TextType == self.ParentSubModule.SubModuleConfig.TextEnum.Quite then
    testID = 1010800009
  end
  if testID then
    self:SetWidgetLuaBindingLocalizedText("TeamSelect_ButtonType", testID)
  end
end

function c_UMG_Team_SelectPanel:Btn_Details_OnButtonClicked()
  if _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.CharacterShow) then
    self.TeamUISystem:ActiveCharacterShow(self.CharacterID)
  end
end

function c_UMG_Team_SelectPanel:Btn_Join_OnButtonClicked()
  local GemIsInvalidList = self.TeamUISystem:GetGemIsInvalidList()
  if #GemIsInvalidList > 0 and #GemIsInvalidList <= 3 then
    self:PopGemLimitTips(GemIsInvalidList, function()
      self.TeamUISystem:OnClickSingleSave()
      self.ViewModel:CloseWidget("UMG_Team_Select")
    end)
  else
    self.TeamUISystem:OnClickSingleSave()
  end
  self.ParentSubModule:OnGuideAction("TeamGuide_Step4")
end

function c_UMG_Team_SelectPanel:Btn_OK_OnButtonClicked()
  local GemIsInvalidList = self.TeamUISystem:GetGemIsInvalidList()
  if #GemIsInvalidList > 0 and #GemIsInvalidList <= 3 then
    self:PopGemLimitTips(GemIsInvalidList, function()
      if self.TeamUISystem:OnClickMultiSave() then
        self.ViewModel:CloseWidget("UMG_Team_Select")
      end
    end)
  elseif self.TeamUISystem:OnClickMultiSave() then
    self.ViewModel:CloseWidget("UMG_Team_Select")
  end
end

function c_UMG_Team_SelectPanel:Btn_OpenOptionList_OnButtonClicked()
  self:ChangeSortTypeListShowState(not self.ShowSortType)
end

function c_UMG_Team_SelectPanel:ChangeSortTypeListShowState(isShow)
  self.ShowSortType = isShow
  local widget = self.WidgetBP.UMG_Common_FilterCombox.UMG_Common_ComboBoxWithSort_Up
  if self.ShowSortType then
    self:SetWidgetLuaBindingValue("SortTypeVis", UE.ESlateVisibility.SelfHitTestInvisible)
    widget:StopAnimation(widget.List_Out)
    widget:PlayAnimation(widget.List_In)
  elseif widget:IsAnimationPlaying(widget.List_In) then
    self:SetWidgetLuaBindingValue("SortTypeVis", UE.ESlateVisibility.Collapsed)
  else
    widget:PlayAnimation(widget.List_Out)
  end
end

function c_UMG_Team_SelectPanel:Btn_Order_OnButtonClicked()
  self:OnClickedSortOrderButton()
end

function c_UMG_Team_SelectPanel:CharFilter_CallBack()
  self.TeamUISystem:OnCharFilterChange()
  self:InitCharacterListInfo()
  self:SetTeamNameBoard()
end

function c_UMG_Team_SelectPanel:Btn_Filter_OnButtonClicked()
  local ParamData = {
    EntryType = _SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team,
    LuaObject = self,
    Function = self.CharFilter_CallBack
  }
  _SP.SystemFunctionController:SwitchGroupByUserOperation("CharacterFilterUI", ParamData)
end

function c_UMG_Team_SelectPanel:PopGemLimitTips(CharacterIDList, callback)
  local characterNameList = {}
  for _, CharacterID in pairs(CharacterIDList) do
    local name = self.PlayerDetailSystem:GetCharacterName(CharacterID)
    local curCharacterID = self.PlayerDetailSystem:GetCharacterIDByInstID(CharacterID)
    if 1001 == curCharacterID then
      local playerInfo = _SP.NetWork:GetPlayerInfo()
      if playerInfo then
        name = playerInfo.role_name
      end
    end
    characterNameList[#characterNameList + 1] = table.concat({
      "<S_Yellow24>",
      name,
      "</>"
    })
  end
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1700000025)
  if 1 == #characterNameList then
    args.content = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1700000028), characterNameList[1])
  elseif 2 == #characterNameList then
    args.content = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1700000027), characterNameList[1], characterNameList[2])
  elseif 3 == #characterNameList then
    args.content = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1700000026), characterNameList[1], characterNameList[2], characterNameList[3])
  end
  args.isNotShowClose = true
  args.confirmCallBack = callback
  
  function args.cancelCallBack()
  end
  
  self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):OnOpenDialog(args)
end

return c_UMG_Team_SelectPanel
