local c_UMG_CharacterEquipmentFilter_Popup_SecAttr = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterEquipmentFilter_Popup_SecAttr:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_ButtonTip_Btn_2_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_ButtonTip_Btn_2_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_ButtonTip_Btn_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_ButtonTip_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_ButtonTip_Btn_1_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_ButtonTip_Btn_1_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_ButtonTip_Btn_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_ButtonTip_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Hint_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Quantity_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Reduce_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_LB_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_LB_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Quantity_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Increase_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_RB_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_RB_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.SelectTabBindIDList = {}
  self.SelcectSecAttrCheckBoxIDList = {}
  self.InitSecAttrListEntryID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self.RefreshSecAttrList)
  self.ReleasedSecAttrListEntryID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView.BP_OnEntryReleased, self, self.ReleasedSecAttrList)
  local EquipmentFilterModule = self:GetOtherSubModule("EquipmentFilterModule")
  if not EquipmentFilterModule then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipmentFilter_Popup_SetSelection:OnInitialize EquipmentFilterModule is nil")
    return
  end
  self.EquipmentFilterSys = EquipmentFilterModule:GetSubModuleSystem("CharacterEquipmentFilterSystem")
  if not self.EquipmentFilterSys then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipmentFilter_Popup_SetSelection:OnInitialize EquipmentFilterSys is nil")
    return
  end
  self.OutsideAttributeModule = self:GetOtherSubModule("OutsideAttribute")
  if not self.OutsideAttributeModule then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipmentFilter_Popup_SetSelection:OnInitialize OutsideAttributeModule is nil")
    return
  end
  self.SecAttrAllData = self.EquipmentFilterSys and self.EquipmentFilterSys:GetEquipSubAttrFilterList() or {}
  self.TabList = self.EquipmentFilterSys and self.EquipmentFilterSys:GetEquipSubAttrExcludeTabList() or {}
  self.MinNum = 1
  self.MaxNum = 4
end

function c_UMG_CharacterEquipmentFilter_Popup_SecAttr:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.InitSecAttrListEntryID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.InitSecAttrListEntryID)
    self.InitSecAttrListEntryID = nil
  end
  if self.ReleasedSecAttrListEntryID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ReleasedSecAttrListEntryID)
    self.ReleasedSecAttrListEntryID = nil
  end
  self.EquipmentFilterSys = nil
  self.OutsideAttributeModule = nil
  self.SecAttrAllData = nil
  self.MinNum = nil
  self.MaxNum = nil
  self.TabList = nil
  self:OnHidden()
  self.SelectTabBindIDList = nil
  self.SelcectSecAttrCheckBoxIDList = nil
end

function c_UMG_CharacterEquipmentFilter_Popup_SecAttr:OnLoadData(SecAttrList, IncludeNum, Exclude)
  self.IncludeNum = math.max(self.MinNum, math.min(IncludeNum or 1, self.MaxNum))
  self.IsInclude = not Exclude
  self.SecAttrSelectMap = {}
  self.SecAttrSelectMap[self.IsInclude] = {}
  for _, AttrName in pairs(SecAttrList or {}) do
    self.SecAttrSelectMap[self.IsInclude][AttrName] = true
  end
  self.CurSelectTabIndex = self.IsInclude and 1 or 2
  self.ViewModel:OpenWidget(self.WidgetName)
end

function c_UMG_CharacterEquipmentFilter_Popup_SecAttr:OnShow()
  self:InitContext()
  self:UpdateTabSelectList()
  self:SetSecAttrSelectList()
  self:OnInitNavigation()
end

function c_UMG_CharacterEquipmentFilter_Popup_SecAttr:OnHidden()
  for _, v in pairs(self.SelectTabBindIDList) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v.OnClicked)
    end
  end
  self.SelectTabBindIDList = {}
  for _, v in pairs(self.SelcectSecAttrCheckBoxIDList) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v.OnClicked)
    end
  end
  self.SelcectSecAttrCheckBoxIDList = {}
  self:OnUnInitNavigation()
end

function c_UMG_CharacterEquipmentFilter_Popup_SecAttr:InitContext()
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_ButtonTip_Btn_1_Text_Info_Text", 1011910003)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_ButtonTip_Btn_2_Text_Info_Text", 1011910002)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1011910005)
  self:UpdateTabContext()
end

function c_UMG_CharacterEquipmentFilter_Popup_SecAttr:UpdateTabContext()
  if self.IsInclude then
    self:SetWidgetLuaBindingLocalizedText("Text_Hint_Text", 1011910008, nil, self.IncludeNum)
    self:SetWidgetLuaBindingValue("Text_Quantity_Text", self.IncludeNum)
    if not self.WidgetBP.Quantity:IsVisible() then
      self:SetWidgetLuaBindingValue("Quantity_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    end
    if self.IncludeNum == self.MinNum then
      self.WidgetBP.Btn_Reduce:WBPSetDisable(true)
    else
      self.WidgetBP.Btn_Reduce:WBPSetDisable(false)
    end
    if self.IncludeNum == self.MaxNum then
      self.WidgetBP.Btn_Increase:WBPSetDisable(true)
    else
      self.WidgetBP.Btn_Increase:WBPSetDisable(false)
    end
  else
    self:SetWidgetLuaBindingLocalizedText("Text_Hint_Text", 1011910009, nil, self.IncludeNum)
    self:SetWidgetLuaBindingValue("Quantity_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterEquipmentFilter_Popup_SecAttr:UpdateTabSelectList()
  local Num = _SP.SPUtil.CountTableNum(self.TabList)
  self.WidgetBP.Tab_Switch.List_Tab:SetItemsNum(Num)
  for i = 1, Num do
    local widget = self.WidgetBP.Tab_Switch.List_Tab:GetItemByIndex(i - 1)
    if widget then
      self:RefreshTabList(i, widget)
    else
      _SP.Logger.LogError("c_UMG_CharacterEquipmentFilter_Popup_SecAttr:InitFillList widget is nil.")
    end
  end
end

function c_UMG_CharacterEquipmentFilter_Popup_SecAttr:RefreshTabList(LuaIndex, Widget)
  local name = self.TabList[LuaIndex].SubFilterName
  Widget.Txt_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(name))
  if self.CurSelectTabIndex == LuaIndex then
    Widget:WBPSetSelect(true)
  else
    Widget:WBPSetSelect(false)
  end
  if self.SelectTabBindIDList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SelectTabBindIDList[LuaIndex].OnClicked)
  end
  self.SelectTabBindIDList[LuaIndex] = {}
  self.SelectTabBindIDList[LuaIndex].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickSelectTabEvent, LuaIndex, Widget)
end

function c_UMG_CharacterEquipmentFilter_Popup_SecAttr:OnClickSelectTabEvent(DelegateID, LuaIndex, Widget)
  if self.CurSelectTabIndex == LuaIndex then
    return
  end
  self.SecAttrSelectMap[self.IsInclude] = {}
  self.IsInclude = not self.IsInclude
  self.CurSelectTabIndex = LuaIndex
  self:UpdateTabContext()
  self:UpdateTabSelectList()
  self:SetSecAttrSelectList()
end

function c_UMG_CharacterEquipmentFilter_Popup_SecAttr:SetSecAttrSelectList()
  local Num = _SP.SPUtil.CountTableNum(self.SecAttrAllData)
  self.WidgetBP.UniFallView:BP_SetListItems(Num)
  self.WidgetBP.UniFallView:SetScrollOffset(0)
end

function c_UMG_CharacterEquipmentFilter_Popup_SecAttr:UpdateSecAttrSelectList()
  local WidgetNum = self.WidgetBP.UniFallView:GetEntryListNum()
  for i = 1, WidgetNum do
    local Widget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(i - 1)
    if Widget then
      self:UpdateShowContent(i, Widget)
    else
      _SP.Logger.LogWarn("c_UMG_CharacterEquipmentFilter_Popup_SecAttr:InitFillList widget is nil.")
    end
  end
end

function c_UMG_CharacterEquipmentFilter_Popup_SecAttr:RefreshSecAttrList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  Widget:WBPSetState(0)
  self:UpdateShowContent(LuaIndex, Widget)
  if self.SelcectSecAttrCheckBoxIDList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SelcectSecAttrCheckBoxIDList[LuaIndex].OnClicked)
  end
  self.SelcectSecAttrCheckBoxIDList[LuaIndex] = {}
  self.SelcectSecAttrCheckBoxIDList[LuaIndex].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnClickSelectEvent, LuaIndex, Widget)
end

function c_UMG_CharacterEquipmentFilter_Popup_SecAttr:UpdateShowContent(LuaIndex, Widget)
  local AttrName = self.SecAttrAllData[LuaIndex]
  local AttrEnum = self.OutsideAttributeModule:GetAttributeEnum(AttrName)
  local IconPath = self.OutsideAttributeModule:GetAttributeIconPath(AttrEnum)
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadAttrIcon, LuaIndex - 1)
  local name = self.OutsideAttributeModule:GetAttributeShowName(AttrEnum)
  Widget.Text_Filter:SetText(name)
  if self.SecAttrSelectMap[self.IsInclude] and self.SecAttrSelectMap[self.IsInclude][AttrName] then
    Widget.UMG_Common_CheckBox:WBPSetActive(true)
  else
    Widget.UMG_Common_CheckBox:WBPSetActive(false)
  end
end

function c_UMG_CharacterEquipmentFilter_Popup_SecAttr:OnLoadAttrIcon(Object, Index)
  if Object then
    local Widget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(Index)
    if Widget then
      Widget.Icon_Attr:SetBrushFromTexture(Object)
    end
  end
end

function c_UMG_CharacterEquipmentFilter_Popup_SecAttr:ReleasedSecAttrList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  if self.SelcectSecAttrCheckBoxIDList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SelcectSecAttrCheckBoxIDList[LuaIndex].OnClicked)
    self.SelcectSecAttrCheckBoxIDList[LuaIndex] = nil
  end
end

function c_UMG_CharacterEquipmentFilter_Popup_SecAttr:OnClickSelectEvent(DelegateID, LuaIndex, Widget)
  local AttrName = self.SecAttrAllData[LuaIndex]
  if self.SecAttrSelectMap[self.IsInclude] and self.SecAttrSelectMap[self.IsInclude][AttrName] then
    self.SecAttrSelectMap[self.IsInclude][AttrName] = nil
    Widget.UMG_Common_CheckBox:WBPSetActive(false)
  else
    self.SecAttrSelectMap[self.IsInclude] = self.SecAttrSelectMap[self.IsInclude] or {}
    self.SecAttrSelectMap[self.IsInclude][AttrName] = true
    Widget.UMG_Common_CheckBox:WBPSetActive(true)
  end
end

function c_UMG_CharacterEquipmentFilter_Popup_SecAttr:BindEvent_Btn_Reduce_ButtonClickedEvent()
  if not self.IsInclude then
    return
  end
  if self.IncludeNum <= self.MinNum then
    return
  end
  self.IncludeNum = self.IncludeNum - 1
  self:UpdateTabContext()
end

function c_UMG_CharacterEquipmentFilter_Popup_SecAttr:BindEvent_Btn_Increase_ButtonClickedEvent()
  if not self.IsInclude then
    return
  end
  if self.IncludeNum >= self.MaxNum then
    return
  end
  self.IncludeNum = self.IncludeNum + 1
  self:UpdateTabContext()
end

function c_UMG_CharacterEquipmentFilter_Popup_SecAttr:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_CharacterEquipmentFilter_Popup_SecAttr:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_CharacterEquipmentFilter_Popup_SecAttr:BindEvent_UMG_Popup_ButtonTip_Btn_2_ButtonClickedEvent()
  if 0 == _SP.SPUtil.CountTableNum(self.SecAttrSelectMap[self.IsInclude]) and 1 == self.IncludeNum then
    return
  end
  self.IncludeNum = 1
  self:UpdateTabContext()
  self.SecAttrSelectMap[self.IsInclude] = {}
  self:UpdateSecAttrSelectList()
end

function c_UMG_CharacterEquipmentFilter_Popup_SecAttr:BindEvent_UMG_Popup_ButtonTip_Btn_1_ButtonClickedEvent()
  local SecAttrList = {}
  for AttrName, State in pairs(self.SecAttrSelectMap[self.IsInclude]) do
    if State then
      table.insert(SecAttrList, AttrName)
    end
  end
  self.EquipmentFilterSys:UpdateEquipmentFilterWidgetBySubAttr(SecAttrList, self.IncludeNum, not self.IsInclude)
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_CharacterEquipmentFilter_Popup_SecAttr:OnInitNavigation()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_CharacterEquipmentFilter_Popup_SecAttr:OnUnInitNavigation()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  self.InputDeviceChangedHandle = nil
end

function c_UMG_CharacterEquipmentFilter_Popup_SecAttr:OnInputDeviceChanged(InputDeviceType)
  if 2 == InputDeviceType then
    self:SetWidgetLuaBindingValue("UMG_Popup_ButtonTip_Btn_1_Key_Console_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("UMG_Popup_ButtonTip_Btn_2_Key_Console_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("InputPrompt_LB_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("InputPrompt_RB_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Btn_Reduce_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Btn_Increase_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("UMG_Popup_ButtonTip_Btn_1_Key_Console_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_Popup_ButtonTip_Btn_2_Key_Console_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("InputPrompt_LB_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("InputPrompt_RB_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Btn_Reduce_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Btn_Increase_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

return c_UMG_CharacterEquipmentFilter_Popup_SecAttr
