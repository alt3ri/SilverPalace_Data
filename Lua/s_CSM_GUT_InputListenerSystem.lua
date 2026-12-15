local s_CSM_GUT_InputListenerSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GUT_InputListenerSystem:OnConstruct(waitingList)
end

function s_CSM_GUT_InputListenerSystem:OnInitialize(waitingList)
  self.ViewModel = self.ParentSubModule:GetViewModel()
  self.DeviceType = 1
  self.UISystem = self:GetSubModuleOtherSystem("UISystem")
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.UpdateDeviceUI)
end

function s_CSM_GUT_InputListenerSystem:OnUnInitialize()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
end

function s_CSM_GUT_InputListenerSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_GUT_InputListenerSystem:OnActive()
  if self.OnDeviceChangedHandle then
    self.DeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
    self:UpdateDeviceUI(self.DeviceType)
  end
end

function s_CSM_GUT_InputListenerSystem:OnClear(waitingList)
end

function s_CSM_GUT_InputListenerSystem:UpdateDeviceUI(DeviceType)
  self.DeviceType = DeviceType
  local Toast_BP = self.ViewModel:GetWidgetBlueprintObject("UMG_GuideUI_Toast")
  if Toast_BP and Toast_BP:GetVisibility() == UE.ESlateVisibility.SelfHitTestInvisible then
    local Toast_Lua = self.ViewModel:GetWidgetLuaObject("UMG_GuideUI_Toast")
    if Toast_Lua then
      Toast_Lua:UpdateText()
    end
  end
end

return s_CSM_GUT_InputListenerSystem
