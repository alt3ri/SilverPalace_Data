local c_UMG_CharacterShow_CharList = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingControllerBase")

function c_UMG_CharacterShow_CharList:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Filter_Char_WBP_Common_Filter_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Filter_Char_WBP_Common_Sort_Txt_Option_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Filter_Menu_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Filter_Char_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Top_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.bindCharacterClick = {}
  self.redDotRegisterIDMap = {}
  self.btnSortBinds = {}
  self.ElementTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable)
end

function c_UMG_CharacterShow_CharList:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if nil ~= self.ParentSubModule.RedDotUI then
    for _, registerID in pairs(self.redDotRegisterIDMap) do
      self.ParentSubModule.RedDotUI:UnRegisterRedDotWidgetByRegisterID(registerID)
    end
  end
  _SP.SPUtil.ResetTable(self.redDotRegisterIDMap)
end

function c_UMG_CharacterShow_CharList:OnShow()
  self.IsFirstInitList = false
  self.ShowSortType = false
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
  self.CurIndex = 1
  self.CurCharacterIndex = 1
  self.ShowSortList = false
  self.SortType, self.SortOrder = self.PlayerDetailDataModule:GetCharacterSortData(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Character)
  self.OrderWidget = self.WidgetBP.Filter_Char.WBP_Common_Reverse_Cell
  self.FilterWidget = self.WidgetBP.Filter_Char.WBP_Common_Filter
  self.OrderWidget:WBPSetState(self.SortOrder - 1)
  self:SetWidgetLuaBindingValue("Filter_Menu_Group_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Filter_Char_WBP_Common_Sort_Txt_Option_Text", _SP.MultiLanguageManager:GetLanguageTransData(1010700061))
  self:SetWidgetLuaBindingLocalizedText("Top_Text_Title_Text", 1010900145)
  if self.UniFallViewSortHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.UniFallViewSortHandle)
    self.UniFallViewSortHandle = nil
  end
  local SortList = self.WidgetBP.Filter_Menu_Group.List_Option
  self.UniFallViewSortHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(SortList.BP_OnEntryInitialized, self, self.OnEntrySortInitialized)
  SortList:BP_SetListItems(2)
  self:CharFilter_CallBack()
  self:SetWidgetLuaBindingLocalizedText("Filter_Char_Key_Console_Txt_Key_Text", 1000001025)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Filter_Char, 5, false)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Filter_Menu_Group, 2, false)
end

function c_UMG_CharacterShow_CharList:OnEntrySortInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  _SP.Logger.Log("c_UMG_Character_SelectCharacter_Content : OnEntrySortInitialized init " .. Index)
  if not Widget then
    return
  end
  Widget.Txt_Option:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.SortInfo[Index].transID))
  Widget:WBPSetState(0)
  Widget.CheckBox_Single:WBPSetActive(Index == self.CurIndex)
  if self.btnSortBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnSortBinds[Index])
  end
  self.btnSortBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ButtonClickedEvent, self, self.OnClickedSortTypeButton, Index)
end

function c_UMG_CharacterShow_CharList:OnClickedSortTypeButton(DelegateID, Index)
  if Index == self.CurIndex then
    return
  end
  local Widget = self.WidgetBP.Filter_Menu_Group.List_Option:GetEntryWidgetFromItem(Index - 1)
  if Widget then
    Widget.CheckBox_Single:WBPSetActive(true)
  end
  local LastWidget = self.WidgetBP.Filter_Menu_Group.List_Option:GetEntryWidgetFromItem(self.CurIndex - 1)
  if LastWidget then
    LastWidget.CheckBox_Single:WBPSetActive(false)
  end
  self.CurIndex = Index
  self.SortType = self.SortInfo[Index].sortType
  self:SetWidgetLuaBindingValue("Filter_Char_WBP_Common_Sort_Txt_Option_Text", _SP.MultiLanguageManager:GetLanguageTransData(self.SortInfo[Index].transID))
  self:SetWidgetLuaBindingValue("Filter_Menu_Group_Visibility", UE.ESlateVisibility.Collapsed)
  self:OnCharacterSorted()
  self.ShowSortList = false
end

function c_UMG_CharacterShow_CharList:OnShowCharacterDataList()
  if self.bindCharacterInit then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindCharacterInit)
    self.bindCharacterInit = nil
  end
  if self.bindCharacterRelease then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindCharacterRelease)
    self.bindCharacterRelease = nil
  end
  if self.bindCharacterFinished then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindCharacterFinished)
    self.bindCharacterFinished = nil
  end
  self.bindCharacterRelease = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Char.BP_OnEntryReleased, self, self.OnEntryCharacterListReleased)
  self.bindCharacterInit = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Char.BP_OnEntryInitialized, self, self.OnEntryCharacterInitialized)
  self.bindCharacterFinished = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_Char.BP_OnListInitFinished, self, self.OnEntryCharacterFinished)
  self.WidgetBP.UniFallView_Char:BP_SetListItems(#self.CharacterDataList)
end

function c_UMG_CharacterShow_CharList:OnEntryCharacterFinished()
  self.IsFirstInitList = true
end

function c_UMG_CharacterShow_CharList:OnEntryCharacterListReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.bindCharacterClick[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindCharacterClick[Index])
    self.bindCharacterClick[Index] = nil
  end
  if nil ~= self.ParentSubModule.RedDotUI and nil ~= self.redDotRegisterIDMap[Index] then
    self.ParentSubModule.RedDotUI:UnRegisterRedDotWidgetByRegisterID(self.redDotRegisterIDMap[Index])
    self.redDotRegisterIDMap[Index] = nil
  end
end

function c_UMG_CharacterShow_CharList:OnEntryCharacterInitialized(DelegateID, Index, Widget)
  if not Widget then
    return
  end
  Index = Index + 1
  local CharacterData = self.CharacterDataList[Index]
  if not CharacterData then
    return
  end
  if self.bindCharacterClick[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindCharacterClick[Index])
    self.bindCharacterClick[Index] = nil
  end
  Widget.Btn_ClickArea:SetVisibility(UE.ESlateVisibility.Visible)
  Widget:WBPSetDisable(false)
  Widget.Btn_ClickArea:SetIsEnabled(true)
  self.bindCharacterClick[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickCharacter, Index, Widget)
  local headIconName = CharacterData:GetCardIcon()
  if headIconName then
    self.IconLoader:LoadIcon(headIconName, self, self.OnLoadIcon, Index, "Img_Item")
  else
    _SP.Logger.LogWarn("c_UMG_CharacterShow_CharList:OnCharacterEntryInitialized headIconName is nil character_id:" .. CharacterData.character_id)
  end
  local bgPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, tonumber(CharacterData.Rare_Type))
  if bgPath then
    self.IconLoader:LoadIcon(bgPath, self, self.OnLoadIcon, Index, "Img_Bg_Quality")
  else
    _SP.Logger.LogWarn("c_UMG_CharacterShow_CharList:OnCharacterEntryInitialized bgPath is nil Rare_Type:" .. CharacterData.Rare_Type)
  end
  local curInstID = self:GetCurrentCharacterInstID()
  local InstID = CharacterData.inst_id
  Widget:WBPSetSelect(InstID == curInstID)
  Widget.Slot_CornerGroup:SetActiveByTag("CharacterIdentity")
  Widget.Slot_State:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
  local ElementType = CharacterData.Element_Type
  local ElementData = self.ElementTable[ElementType]
  if ElementData and ElementData.ElementIconColor then
    self.IconLoader:LoadIcon(ElementData.ElementIconColor, self, self.OnLoadElementIcon, Index)
  else
    _SP.Logger.LogWarn("c_UMG_CharacterShow_CharList:OnCharacterEntryInitialized ElementData or ElementIconColor is nil ElementType:" .. ElementType)
  end
  Widget.ItemContent.Txt_Num:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. CharacterData.level)
  local CharacterTypeWidget = Widget.Slot_CornerGroup:GetActiveChildWidget()
  if self.ParentSubModule:IsCharacterInTeam(InstID) then
    CharacterTypeWidget.Img_InFormation:SetVisibility(UE.ESlateVisibility.Visible)
  else
    CharacterTypeWidget.Img_InFormation:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local TempIconPath = CharacterData:GetCornerTagIconPath()
  if TempIconPath then
    CharacterTypeWidget.Overlay_TempChar:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.IconLoader:LoadIcon(TempIconPath, self, self.OnLoadTempIcon, CharacterTypeWidget.Img_TempChar)
  else
    CharacterTypeWidget.Overlay_TempChar:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.IsFirstInitList and 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    if 1 == Index then
      _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, true)
      _SP.UIManager:SetNavigationContextId(Widget, 2, true)
    end
  elseif InstID == curInstID then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, true)
    _SP.UIManager:SetNavigationContextId(Widget, 2, true)
  end
  if nil ~= self.ParentSubModule.RedDotUI then
    self.redDotRegisterIDMap[Index] = self.ParentSubModule.RedDotUI:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Character_Head_Tab, Widget.RedDot, InstID)
    Widget.RedDot:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.RedDot:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterShow_CharList:OnLoadTempIcon(Image, IconWidget)
  if not Image or not IconWidget then
    return
  end
  IconWidget:SetBrushFromTexture(Image)
end

function c_UMG_CharacterShow_CharList:OnLoadIcon(Image, Index, IconWidget)
  local Widget = self.WidgetBP.UniFallView_Char:GetEntryWidgetFromItem(Index - 1)
  if not Widget or not Image then
    return
  end
  local ItemWidget = Widget.ItemContent
  ItemWidget[IconWidget]:SetBrushFromTexture(Image)
end

function c_UMG_CharacterShow_CharList:OnClickCharacter(DelegateID, Index, Widget)
  if not self.IsFirstInitList then
    return
  end
  local CharacterData = self.CharacterDataList[Index]
  if not CharacterData or not Widget then
    return
  end
  Widget:WBPSetSelect(true)
  local LastWidget = self.WidgetBP.UniFallView_Char:GetEntryWidgetFromItem(self.CurCharacterIndex - 1)
  if LastWidget then
    LastWidget:WBPSetSelect(false)
  end
  self.CurCharacterIndex = Index
  local curInstID = CharacterData.inst_id
  self.ParentSubModule:SwitchCharacter(curInstID)
end

function c_UMG_CharacterShow_CharList:OnLoadElementIcon(Image, Index)
  local Widget = self.WidgetBP.UniFallView_Char:GetEntryWidgetFromItem(Index - 1)
  if not Widget or not Image then
    return
  end
  local CharacterTypeWidget = Widget.Slot_CornerGroup:GetActiveChildWidget()
  CharacterTypeWidget.Img_Attribute:SetBrushFromTexture(Image)
end

function c_UMG_CharacterShow_CharList:OnCharacterSorted()
  self.ParentSubModule:SortCharacterDataList(self.SortType, self.SortOrder, self.CharacterDataList)
  self:OnShowCharacterDataList()
end

function c_UMG_CharacterShow_CharList:CharFilter_CallBack()
  local CharacterDataList = self.ParentSubModule:GetCharacterDataList({})
  local curTeamID = self.PlayerDetailDataModule:GetCurrentTeamID()
  if self.PlayerDetailDataModule:HasCharacterFilterMap(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Character) then
    local filterFunc = self.PlayerDetailDataModule:MakeCharacterFilter(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Character, curTeamID)
    local newCharacterList = {}
    for _, characterData in pairs(CharacterDataList) do
      if filterFunc(characterData) then
        newCharacterList[#newCharacterList + 1] = characterData
      end
    end
    self.CharacterDataList = newCharacterList
    self.FilterWidget:WBPSetActive(true)
  else
    self.FilterWidget:WBPSetActive(false)
    self.CharacterDataList = CharacterDataList
  end
  self:OnCharacterSorted()
  local FallViewLen = self.WidgetBP.UniFallView_Char:GetEntryListNum()
  if FallViewLen == #self.CharacterDataList then
    self.WidgetBP.UniFallView_Char:ResetAllItems()
  else
    self.WidgetBP.UniFallView_Char:BP_ResetItems(#self.CharacterDataList)
  end
  self.CurCharacterIndex = 1
  local curInstID = self:GetCurrentCharacterInstID()
  for index, characterData in ipairs(self.CharacterDataList) do
    if characterData.inst_id == curInstID then
      self.CurCharacterIndex = index
    end
  end
  self.WidgetBP.UniFallView_Char:BP_SetSelectedItem(self.CurCharacterIndex - 1)
end

function c_UMG_CharacterShow_CharList:OnExitKeyExecute()
  self.bExitFromKey = true
  self.ParentSubModule:SwitchLastFunction(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.Identity)
  return true
end

function c_UMG_CharacterShow_CharList:OnHidden()
  if self.bindCharacterInit then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindCharacterInit)
    self.bindCharacterInit = nil
  end
  if self.UniFallViewSortHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.UniFallViewSortHandle)
    self.UniFallViewSortHandle = nil
  end
  if self.bindCharacterRelease then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindCharacterRelease)
    self.bindCharacterRelease = nil
  end
  if self.bindCharacterFinished then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindCharacterFinished)
    self.bindCharacterFinished = nil
  end
  if _SP.SPUtil.CountTableNum(self.bindCharacterClick) > 0 then
    for _, v in pairs(self.bindCharacterClick) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
    self.bindCharacterClick = {}
  end
  if _SP.SPUtil.CountTableNum(self.btnSortBinds) > 0 then
    for _, v in pairs(self.btnSortBinds) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
    self.btnSortBinds = {}
  end
end

function c_UMG_CharacterShow_CharList:BindEvent_Filter_Char_WBP_Common_Filter_ButtonClickedEvent()
  local ParamData = {
    EntryType = _SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Character,
    LuaObject = self,
    Function = self.CharFilter_CallBack
  }
  _SP.SystemFunctionController:SwitchGroupByUserOperation("CharacterFilterUI", ParamData)
end

function c_UMG_CharacterShow_CharList:BindEvent_Filter_Char_WBP_Common_Sort_ButtonClickedEvent()
  self.ShowSortList = not self.ShowSortList
  local Visibility = self.ShowSortList and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("Filter_Menu_Group_Visibility", Visibility)
  if self.ShowSortList then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, true)
  else
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, true)
  end
end

function c_UMG_CharacterShow_CharList:BindEvent_Filter_Char_WBP_Common_Reverse_Cell_ButtonClickedEvent()
  self.SortOrder = self.SortOrder % 2 + 1
  self.OrderWidget:WBPSetState(self.SortOrder - 1)
  self:OnCharacterSorted()
end

function c_UMG_CharacterShow_CharList:BindEvent_Btn_Close_OnClicked()
  self:OnExitKeyExecute()
end

return c_UMG_CharacterShow_CharList
