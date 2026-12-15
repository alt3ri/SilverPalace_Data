local c_UMG_SkinMysteryBox_Details_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local TAB_TEXT_ID_LIST = {
  1040500074,
  1040500075,
  1040500076
}

function c_UMG_SkinMysteryBox_Details_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  self.SwitchClickBind = {}
  self.CurrentTabIndex = -1
  self.bTabInitialized = false
  self.WidgetOpenedHandle = nil
  self.SysActiveHandle = nil
  self.PoolController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_SkinMysteryBox_Pool)
  if not self.PoolController then
    _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Details_Popup:OnInitialize() PoolController is nil")
  end
  self.ProbabilityController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_SkinMysteryBox_Probability)
  if not self.ProbabilityController then
    _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Details_Popup:OnInitialize() ProbabilityController is nil")
  end
  self.RecordController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_SkinMysteryBox_Record)
  if not self.RecordController then
    _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Details_Popup:OnInitialize() RecordController is nil")
  end
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1040500069)
end

function c_UMG_SkinMysteryBox_Details_Popup:OnUnInitialize()
  self:UnBindTabSwitchClickEvents()
  self:UnRegisterWidgetOpenedListen()
  self:UnRegisterSystemFunctionActiveListen()
  self:UnRegisterInputDeviceListen()
end

function c_UMG_SkinMysteryBox_Details_Popup:OnShow()
  self:InitTabSwitch()
  self:SwitchTab(0)
  self:RegisterWidgetOpenedListen()
  self:RegisterSystemFunctionActiveListen()
  self:RegisterInputDeviceListen()
  if _SP.GameSettingSystem:GetCurrentInputDevice() == UE.EHardwareDevicePrimaryType.Gamepad then
    self:FocusToTabPage(self.CurrentTabIndex)
  end
end

function c_UMG_SkinMysteryBox_Details_Popup:OnHidden()
  self:UnRegisterWidgetOpenedListen()
  self:UnRegisterSystemFunctionActiveListen()
  self:UnRegisterInputDeviceListen()
end

function c_UMG_SkinMysteryBox_Details_Popup:RegisterWidgetOpenedListen()
  if self.WidgetOpenedHandle then
    return
  end
  self.WidgetOpenedHandle = _SP.UIManager:RegisterListenOnWidgetOpened(self, self.OnAnyWidgetOpened)
end

function c_UMG_SkinMysteryBox_Details_Popup:UnRegisterWidgetOpenedListen()
  if not self.WidgetOpenedHandle then
    return
  end
  _SP.UIManager:UnRegisterListenOnWidgetOpened(self.WidgetOpenedHandle)
  self.WidgetOpenedHandle = nil
end

function c_UMG_SkinMysteryBox_Details_Popup:RegisterSystemFunctionActiveListen()
  if self.SysActiveHandle then
    return
  end
  self.SysActiveHandle = _SP.SystemFunctionController:RegisterOnSystemFunctionActive(self, self.OnAnySystemFunctionActive)
end

function c_UMG_SkinMysteryBox_Details_Popup:UnRegisterSystemFunctionActiveListen()
  if not self.SysActiveHandle then
    return
  end
  _SP.SystemFunctionController:UnRegisterOnSystemFunctionActive(self.SysActiveHandle)
  self.SysActiveHandle = nil
end

function c_UMG_SkinMysteryBox_Details_Popup:OnAnySystemFunctionActive(FunctionType, bIsActive)
  if not bIsActive then
    return
  end
  if FunctionType == _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Activity_SkinBlindBoxUI then
    return
  end
  self:CloseSelfWidget()
end

function c_UMG_SkinMysteryBox_Details_Popup:OnAnyWidgetOpened(ControllerID, WidgetPath)
  if ControllerID == self.ControllerID or not WidgetPath then
    return
  end
  if string.find(WidgetPath, "/SubModule_ActivitySkinMysteryBox/Popup/", 1, true) then
    return
  end
  if string.find(WidgetPath, "UMG_Popup_PropsTips", 1, true) then
    return
  end
  self:CloseSelfWidget()
end

function c_UMG_SkinMysteryBox_Details_Popup:CloseSelfWidget()
  self:UnRegisterWidgetOpenedListen()
  self:UnRegisterSystemFunctionActiveListen()
  self.ViewModel:CloseWidget("UMG_SkinMysteryBox_Details_Popup")
end

function c_UMG_SkinMysteryBox_Details_Popup:InitTabSwitch()
  if self.bTabInitialized then
    return
  end
  self.bTabInitialized = true
  local TabList = self.WidgetBP.TabSwitch.List_Tab
  TabList:SetItemsNum(#TAB_TEXT_ID_LIST)
  for Index = 1, #TAB_TEXT_ID_LIST do
    local Widget = TabList:GetItemByIndex(Index - 1)
    if not Widget then
      _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Details_Popup:InitTabSwitch() tab widget is nil, Index:%d", Index)
      return
    end
    Widget.Txt_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TAB_TEXT_ID_LIST[Index]))
    Widget:WBPSetSelect(false)
    self.SwitchClickBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ButtonClickedEvent, self, self.OnTabSwitchClicked, Index - 1)
  end
end

function c_UMG_SkinMysteryBox_Details_Popup:UnBindTabSwitchClickEvents()
  for _, Handle in pairs(self.SwitchClickBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self.SwitchClickBind = {}
end

function c_UMG_SkinMysteryBox_Details_Popup:OnTabSwitchClicked(DelegateID, Index)
  self:SwitchTab(Index)
end

function c_UMG_SkinMysteryBox_Details_Popup:SwitchTab(Index)
  if self.CurrentTabIndex ~= Index then
    if self.CurrentTabIndex >= 0 then
      self:SetTabSelect(self.CurrentTabIndex, false)
    end
    self.CurrentTabIndex = Index
    self:SetTabSelect(Index, true)
    self:SetWidgetLuaBindingValue("WidgetSwitcher_ActiveWidgetIndex", Index)
  end
  if 0 == Index then
    self.PoolController:UpdateGrandPrizeInfo()
  elseif 1 == Index then
    self.ProbabilityController:UpdateProbabilityInfo()
  elseif 2 == Index then
    self.RecordController:UpdateRecordInfo()
  end
end

function c_UMG_SkinMysteryBox_Details_Popup:SetTabSelect(Index, bSelect)
  local Widget = self.WidgetBP.TabSwitch.List_Tab:GetItemByIndex(Index)
  if Widget then
    Widget:WBPSetSelect(bSelect)
  end
end

function c_UMG_SkinMysteryBox_Details_Popup:RegisterInputDeviceListen()
  if self.InputDeviceChangedHandle then
    return
  end
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_SkinMysteryBox_Details_Popup:UnRegisterInputDeviceListen()
  if not self.InputDeviceChangedHandle then
    return
  end
  _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  self.InputDeviceChangedHandle = nil
end

function c_UMG_SkinMysteryBox_Details_Popup:OnInputDeviceChanged(DeviceType)
  if DeviceType ~= UE.EHardwareDevicePrimaryType.Gamepad then
    return
  end
  self:FocusToTabPage(self.CurrentTabIndex)
end

function c_UMG_SkinMysteryBox_Details_Popup:FocusToTabPage(Index)
  local PageController = 0 == Index and self.PoolController or 1 == Index and self.ProbabilityController or 2 == Index and self.RecordController or nil
  if PageController then
    _SP.UIManager:SwitchFocus(PageController.WidgetBP, true, true)
  end
end

function c_UMG_SkinMysteryBox_Details_Popup:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:CloseSelfWidget()
end

function c_UMG_SkinMysteryBox_Details_Popup:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  self:CloseSelfWidget()
end

return c_UMG_SkinMysteryBox_Details_Popup
