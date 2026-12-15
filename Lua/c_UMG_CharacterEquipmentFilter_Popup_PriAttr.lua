local c_UMG_CharacterEquipmentFilter_Popup_PriAttr = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_ButtonTip_Btn_2_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_ButtonTip_Btn_2_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_ButtonTip_Btn_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_ButtonTip_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_ButtonTip_Btn_1_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_ButtonTip_Btn_1_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_ButtonTip_Btn_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_ButtonTip_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Tab_UMG_InputPromp_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Tab_UMG_InputPromp_Left_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Tab_UMG_InputPromp_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Tab_UMG_InputPromp_Right_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.SelectTabBindIDList = {}
  self.SelectAttrCheckBoxBindIDList = {}
  self.InitTabListEntryID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Tab.UniFallView_TabList.BP_OnEntryInitialized, self, self.RefreshTabList)
  self.ReleasedTabListEntryID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Tab.UniFallView_TabList.BP_OnEntryReleased, self, self.ReleasedTabList)
  self.InitAttrListEntryID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self.RefreshAttrList)
  self.ReleasedAttrListEntryID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView.BP_OnEntryReleased, self, self.ReleasedAttrList)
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
end

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.InitTabListEntryID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.InitTabListEntryID)
    self.InitTabListEntryID = nil
  end
  if self.ReleasedTabListEntryID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ReleasedTabListEntryID)
    self.ReleasedTabListEntryID = nil
  end
  if self.InitAttrListEntryID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.InitAttrListEntryID)
    self.InitAttrListEntryID = nil
  end
  if self.ReleasedAttrListEntryID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ReleasedAttrListEntryID)
    self.ReleasedAttrListEntryID = nil
  end
  self.EquipmentFilterSys = nil
  self.OutsideAttributeModule = nil
  self.CurSelectTabIndex = nil
  self.SlotList = nil
  self:OnHidden()
  self.SelectTabBindIDList = nil
  self.SelectAttrCheckBoxBindIDList = nil
end

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:OnLoadData(PriAttrList, CurSlot)
  self.SlotList = {}
  local EquipmentSlotTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_EquipmentSlotTable) or {}
  for _, v in ipairs(EquipmentSlotTable) do
    if v.DisplayGroup == _SP.DataManager.DataEnumTypeConfig.EquipmentDisplayGroup.GroupA then
      table.insert(self.SlotList, v)
    end
  end
  self.PriAttrAllMap = self.EquipmentFilterSys and self.EquipmentFilterSys:GetEquipMainAttrFilterMap() or {}
  self.AttrToSlotMap = self.EquipmentFilterSys and self.EquipmentFilterSys:GetEquipAttrToSlotFilterMap() or {}
  self.PriAttrSelectMap = {}
  if PriAttrList then
    for _, SelectedAttr in pairs(PriAttrList) do
      for PartID, SlotAttrList in pairs(self.PriAttrAllMap) do
        for _, AttrInfo in pairs(SlotAttrList) do
          if AttrInfo.Attribute == SelectedAttr then
            self.PriAttrSelectMap[PartID] = self.PriAttrSelectMap[PartID] or {}
            self.PriAttrSelectMap[PartID][SelectedAttr] = true
          end
        end
      end
    end
  end
  if not CurSlot or CurSlot > #self.SlotList then
    CurSlot = 1
  end
  self.CurSelectTabIndex = CurSlot
  self.ViewModel:OpenWidget(self.WidgetName)
end

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:OnShow()
  self:InitContext()
  self:OnInitNavigation()
  self:SetTabSelectList()
  self:UpdateAttrSelectList()
end

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:OnHidden()
  for _, v in pairs(self.SelectTabBindIDList) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v.OnClicked)
    end
  end
  self.SelectTabBindIDList = {}
  for _, v in pairs(self.SelectAttrCheckBoxBindIDList) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v.OnClicked)
    end
  end
  self.SelectAttrCheckBoxBindIDList = {}
  self.CurSelectTabIndex = nil
  self.PriAttrSelectMap = nil
  self:OnInitNavigation()
end

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:InitContext()
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_ButtonTip_Btn_1_Text_Info_Text", 1011910003)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_ButtonTip_Btn_2_Text_Info_Text", 1011910002)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1011910004)
end

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:SetTabSelectList()
  local Num = _SP.SPUtil.CountTableNum(self.SlotList)
  self.WidgetBP.Tab.UniFallView_TabList:BP_SetListItems(Num)
end

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:UpdateTabSelectList()
  local len = self.WidgetBP.Tab.UniFallView_TabList:GetListItems()
  for i = 1, len do
    local Widget = self.WidgetBP.Tab.UniFallView_TabList:GetEntryWidgetFromItem(i - 1)
    if Widget then
      local IsExistSelect = self:GetIsExistSelect(i)
      Widget.Slot_Badge:SetVisibility(IsExistSelect and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:UpdateSelectTab(TabIndexList)
  for _, TabIndex in pairs(TabIndexList) do
    local TabWidget = self.WidgetBP.Tab.UniFallView_TabList:GetEntryWidgetFromItem(TabIndex - 1)
    if TabWidget then
      local IsExistSelect = self:GetIsExistSelect(TabIndex)
      TabWidget.Slot_Badge:SetVisibility(IsExistSelect and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:RefreshTabList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local SlotInfo = self.SlotList[LuaIndex]
  if not SlotInfo then
    return
  end
  local IconPath = SlotInfo and SlotInfo.Icon or "/Game/UI/Common/Atlas/Sprites/CommonSubModule/Task/Internal_Task/icon_task_all.icon_task_all'"
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadTabIcon, Index)
  if self.CurSelectTabIndex == LuaIndex then
    Widget:SetSelect(true)
  else
    Widget:SetSelect(false)
  end
  local IsExistSelect = self:GetIsExistSelect(LuaIndex)
  Widget.Slot_Badge:SetVisibility(IsExistSelect and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
  if self.SelectTabBindIDList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SelectTabBindIDList[LuaIndex].OnClicked)
  end
  self.SelectTabBindIDList[LuaIndex] = {}
  self.SelectTabBindIDList[LuaIndex].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Select.OnClicked, self, self.OnClickSelectTabEvent, LuaIndex, Widget)
end

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:OnLoadTabIcon(Object, Index)
  if Object then
    local Widget = self.WidgetBP.Tab.UniFallView_TabList:GetEntryWidgetFromItem(Index)
    if Widget then
      Widget.Img_Icon:SetBrushFromTexture(Object)
    end
  end
end

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:ReleasedTabList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  if self.SelectTabBindIDList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SelectTabBindIDList[LuaIndex].OnClicked)
    self.SelectTabBindIDList[LuaIndex] = nil
  end
end

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:OnClickSelectTabEvent(DelegateID, LuaIndex, Widget)
  if self.CurSelectTabIndex == LuaIndex then
    return
  end
  local OldWidget = self.WidgetBP.Tab.UniFallView_TabList:GetEntryWidgetFromItem(self.CurSelectTabIndex - 1)
  OldWidget:SetSelect(false)
  self.CurSelectTabIndex = LuaIndex
  Widget:SetSelect(true)
  self:UpdateAttrSelectList()
end

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:UpdateAttrSelectList()
  local SlotInfo = self.SlotList[self.CurSelectTabIndex]
  local PartID = SlotInfo and SlotInfo.ID
  if not PartID then
    return
  end
  local Num = _SP.SPUtil.CountTableNum(self.PriAttrAllMap[PartID])
  self.WidgetBP.UniFallView:BP_SetListItems(Num)
  self.WidgetBP.UniFallView:SetScrollOffset(0)
end

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:UpdateAttrWidgetList()
  local SlotInfo = self.SlotList[self.CurSelectTabIndex]
  local PartID = SlotInfo and SlotInfo.ID
  if not PartID then
    return
  end
  for i = 1, #self.PriAttrAllMap[PartID] do
    local Widget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(i - 1)
    if Widget then
      self:UpdateShowContent(i, Widget)
    end
  end
end

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:RefreshAttrList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  Widget:WBPSetState(0)
  self:UpdateShowContent(LuaIndex, Widget)
  if self.SelectAttrCheckBoxBindIDList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SelectAttrCheckBoxBindIDList[LuaIndex].OnClicked)
  end
  self.SelectAttrCheckBoxBindIDList[LuaIndex] = {}
  self.SelectAttrCheckBoxBindIDList[LuaIndex].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnClickSelectAttrEvent, LuaIndex, Widget)
end

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:UpdateShowContent(LuaIndex, Widget)
  local PartID = self.SlotList[self.CurSelectTabIndex].ID
  local AttrName = self.PriAttrAllMap[PartID][LuaIndex].Attribute
  local AttrEnum = self.OutsideAttributeModule:GetAttributeEnum(AttrName)
  local IconPath = self.OutsideAttributeModule:GetAttributeIconPath(AttrEnum)
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadAttrIcon, LuaIndex - 1)
  local name = self.OutsideAttributeModule:GetAttributeShowName(AttrEnum)
  Widget.Text_Filter:SetText(name)
  if self.PriAttrSelectMap[PartID] and self.PriAttrSelectMap[PartID][AttrName] then
    Widget.UMG_Common_CheckBox:WBPSetActive(true)
  else
    Widget.UMG_Common_CheckBox:WBPSetActive(false)
  end
end

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:OnLoadAttrIcon(Object, Index)
  if Object then
    local Widget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(Index)
    if Widget then
      Widget.Icon_Attr:SetBrushFromTexture(Object)
    end
  end
end

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:ReleasedAttrList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  if self.SelectAttrCheckBoxBindIDList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SelectAttrCheckBoxBindIDList[LuaIndex].OnClicked)
    self.SelectAttrCheckBoxBindIDList[LuaIndex] = nil
  end
end

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:OnClickSelectAttrEvent(DelegateID, LuaIndex, Widget)
  local PartID = self.SlotList[self.CurSelectTabIndex].ID
  local AttrName = self.PriAttrAllMap[PartID][LuaIndex].Attribute
  for _, SlotID in pairs(self.AttrToSlotMap[AttrName]) do
    if self.PriAttrSelectMap[SlotID] and self.PriAttrSelectMap[SlotID][AttrName] then
      self.PriAttrSelectMap[SlotID][AttrName] = nil
      if PartID == SlotID then
        Widget.UMG_Common_CheckBox:WBPSetActive(false)
      end
    else
      self.PriAttrSelectMap[SlotID] = self.PriAttrSelectMap[SlotID] or {}
      self.PriAttrSelectMap[SlotID][AttrName] = true
      if PartID == SlotID then
        Widget.UMG_Common_CheckBox:WBPSetActive(true)
      end
    end
  end
  self:UpdateSelectTab(self.AttrToSlotMap[AttrName])
end

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:OnHoverSelectAttrEvent(DelegateID, LuaIndex, Widget)
  Widget:PlayAnimation(Widget.Hover)
end

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:OnUnHoverSelectAttrEvent(DelegateID, LuaIndex, Widget)
  Widget:PlayAnimationReverse(Widget.Hover)
end

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:OnPressedSelectAttrEvent(DelegateID, LuaIndex, Widget)
  Widget:PlayAnimation(Widget.Pressed)
end

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:OnUnOnReleasedSelectAttrEvent(DelegateID, LuaIndex, Widget)
  Widget:PlayAnimationReverse(Widget.Pressed)
end

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:BindEvent_UMG_Popup_ButtonTip_Btn_2_ButtonClickedEvent()
  if 0 == _SP.SPUtil.CountTableNum(self.PriAttrSelectMap) then
    return
  end
  self.PriAttrSelectMap = {}
  self:UpdateTabSelectList()
  self:UpdateAttrWidgetList()
end

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:BindEvent_UMG_Popup_ButtonTip_Btn_1_ButtonClickedEvent()
  local AttrNameList = {}
  local AttrNameMap = {}
  if self.PriAttrSelectMap then
    for _, AttrMap in pairs(self.PriAttrSelectMap) do
      for AttrName, State in pairs(AttrMap) do
        if State and not AttrNameMap[AttrName] then
          table.insert(AttrNameList, AttrName)
          AttrNameMap[AttrName] = true
        end
      end
    end
  end
  self.EquipmentFilterSys:UpdateEquipmentFilterWidgetByMainAttr(AttrNameList)
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:OnInitNavigation()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:OnUnInitNavigation()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  self.InputDeviceChangedHandle = nil
end

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:OnInputDeviceChanged(InputDeviceType)
  if 2 == InputDeviceType then
    self:SetWidgetLuaBindingValue("UMG_Popup_ButtonTip_Btn_1_Key_Console_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("UMG_Popup_ButtonTip_Btn_2_Key_Console_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Tab_UMG_InputPromp_Left_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Tab_UMG_InputPromp_Right_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("UMG_Popup_ButtonTip_Btn_1_Key_Console_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_Popup_ButtonTip_Btn_2_Key_Console_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Tab_UMG_InputPromp_Left_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Tab_UMG_InputPromp_Right_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterEquipmentFilter_Popup_PriAttr:GetIsExistSelect(Index)
  if not self.SlotList[Index] then
    return false
  end
  local PartID = self.SlotList[Index].ID
  local IsExistSelect = false
  if self.PriAttrSelectMap[PartID] then
    for _, State in pairs(self.PriAttrSelectMap[PartID]) do
      if State then
        IsExistSelect = true
        break
      end
    end
  end
  return IsExistSelect
end

return c_UMG_CharacterEquipmentFilter_Popup_PriAttr
