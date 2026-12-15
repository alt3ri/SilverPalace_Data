local c_UMG_Controller_Quit = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Controller_Quit:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMGQuitTip = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self:SetWidgetLuaBindingLocalizedText("UMGQuitTip", 1000012170)
end

function c_UMG_Controller_Quit:OnUnInitialize()
end

function c_UMG_Controller_Quit:OnShow()
end

function c_UMG_Controller_Quit:OnHidden()
end

function c_UMG_Controller_Quit:Button_Quit_OnButtonClicked()
  _SP.Logger.Log("c_UMG_Controller_Quit:Button_Quit_OnButtonClicked")
  local ConfirmAndPauseModule = self:GetOtherSubModule("ConfirmAndPause")
  if ConfirmAndPauseModule and ConfirmAndPauseModule:IsParamSet() then
    _SP.Logger.Log("c_UMG_Controller_Quit:Button_Quit_OnButtonClicked ConfirmAndPauseModule OpenPauseUI")
    ConfirmAndPauseModule:OpenPauseUI()
    return
  end
end

function c_UMG_Controller_Quit:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_Menu then
    local ConfirmAndPauseModule = self:GetOtherSubModule("ConfirmAndPause")
    if ConfirmAndPauseModule and ConfirmAndPauseModule:IsParamSet() then
      _SP.Logger.Log("c_UMG_Controller_Quit:OnKeyHappened_UIManager ConfirmAndPauseModule ParamSet, return false")
      return false
    end
    self:Button_Quit_OnButtonClicked()
    return true
  end
  return false
end

return c_UMG_Controller_Quit
