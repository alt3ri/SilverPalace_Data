local c_UMG_FoolProof_Pop = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_FoolProof_Pop:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.SubSystemConfig = self.ParentSubModule.SubModuleConfig
  self.ShowType = -1
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_FoolProof_Pop:OnUnInitialize()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_FoolProof_Pop:OnPause()
  if -1 ~= self.ShowType then
    self.ViewModel:CloseWidget("UMG_FoolProof_Pop")
  end
end

function c_UMG_FoolProof_Pop:OnResume()
  if -1 ~= self.ShowType then
    self.ViewModel:OpenWidget("UMG_FoolProof_Pop")
  end
end

function c_UMG_FoolProof_Pop:SetShowType(InType)
  if self.ShowType == InType then
    return
  end
  local ShowData = self.SubSystemConfig.FoolProof_PopData[InType]
  if nil == ShowData then
    self.ViewModel:CloseWidget("UMG_FoolProof_Pop")
    self.ShowType = -1
    return
  end
  self:UpdateShowDateByType(InType)
  if self.bIsShow then
    self:SwitchShowType(InType)
  else
    self.ViewModel:OpenWidget("UMG_FoolProof_Pop")
  end
end

function c_UMG_FoolProof_Pop:SwitchShowType(InType)
  self.GoalShowType = InType
  self:AnimEnd()
end

function c_UMG_FoolProof_Pop:AnimEnd()
  self:UpdateShowDateByType(self.GoalShowType)
end

function c_UMG_FoolProof_Pop:UpdateShowDateByType(InType)
  local ShowData = self.SubSystemConfig.FoolProof_PopData[InType]
  self.ShowType = InType
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:SetWidgetLuaBindingLocalizedText("Text_Tips_Text", ShowData.PopTextID)
end

function c_UMG_FoolProof_Pop:OnInputDeviceChanged(InputDevice)
  if self.SubSystemConfig.FoolProof_PopData[self.ShowType] == nil then
    return
  end
  if 2 == InputDevice then
    self:SetWidgetLuaBindingValue("Txt_Key_Text", self.SubSystemConfig.FoolProof_PopData[self.ShowType].HandleImgTextID)
  else
    self:SetWidgetLuaBindingLocalizedText("Txt_Key_Text", self.SubSystemConfig.FoolProof_PopData[self.ShowType].ImgTextID)
  end
end

return c_UMG_FoolProof_Pop
