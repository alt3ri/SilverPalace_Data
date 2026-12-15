local s_CSM_P_InputListenerSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_P_InputListenerSystem:OnConstruct(waitingList)
end

function s_CSM_P_InputListenerSystem:OnInitialize(waitingList)
  self.ViewModel = self.ParentSubModule:GetViewModel()
end

function s_CSM_P_InputListenerSystem:OnUnInitialize()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
end

function s_CSM_P_InputListenerSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_P_InputListenerSystem:OnActive()
  self:UpdateDeviceUI(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.UpdateDeviceUI)
end

function s_CSM_P_InputListenerSystem:OnClear(waitingList)
end

function s_CSM_P_InputListenerSystem:UpdateDeviceUI(DeviceType)
  self.DeviceType = DeviceType
  self:UpdateDialogButtonText()
  self:UpdateComposeTip()
end

function s_CSM_P_InputListenerSystem:UpdateDialogButtonText()
  local Dialog_Lua = self.ViewModel:GetWidgetLuaObject("UMG_Popup_Dialog")
  if Dialog_Lua then
    Dialog_Lua:UpdateButtonText()
  end
end

function s_CSM_P_InputListenerSystem:UpdateComposeTip()
  local Compose_Lua = self.ViewModel:GetWidgetLuaObject("UMG_Popup_Compose")
  if Compose_Lua then
    Compose_Lua:UpdateTips(self.DeviceType)
  end
end

return s_CSM_P_InputListenerSystem
