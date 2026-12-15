local c_UMG_BW_IIUI_HIdeUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_IIUI_HIdeUI:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.InspectItemUISystem = self:GetSubModuleSystem("InspectItemUISystem")
  self.CaseInspectInputSystem = self:GetSubModuleSystem("CaseInspectInput")
end

function c_UMG_BW_IIUI_HIdeUI:OnUnInitialize()
end

function c_UMG_BW_IIUI_HIdeUI:OnShow()
end

function c_UMG_BW_IIUI_HIdeUI:OnHidden()
end

function c_UMG_BW_IIUI_HIdeUI:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if self.CaseInspectInputSystem:CheckInput(bIsTrigger, UIInputEvent.InputLogicKey, 0, 0, UIInputEvent.AxisValue, UIInputEvent.NavInputKey) then
    return true
  end
  local CurrentInputDevice = _SP.GameSettingSystem:GetCurrentInputDevice()
  if 2 == CurrentInputDevice and self.CaseInspectInputSystem:CheckInputValidInPlatform(UIInputEvent.InputLogicKey) then
    if bIsTrigger then
      return true
    else
      self.InspectItemUISystem:ShowUI()
      return true
    end
  end
  if 1 == CurrentInputDevice and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape and bIsTrigger then
    self.InspectItemUISystem:ShowUI()
    return true
  end
  return false
end

return c_UMG_BW_IIUI_HIdeUI
