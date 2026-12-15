local SM_Common_StaminaExchangeUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_StaminaExchangeUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_StaminaExchangeUI/SMC_Common_StaminaExchangeUI"):New()
SM_Common_StaminaExchangeUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_StaminaExchangeUI/SL_Common_StaminaExchangeUI"):New()

function SM_Common_StaminaExchangeUI:OnConstruct(MainModuleConfig)
end

function SM_Common_StaminaExchangeUI:OnInitialize(MainModuleConfig)
  self.StaminaExchange = self:GetOtherSubModule("StaminaExchange")
  self.Popup = self:GetOtherSubModule("Popup")
end

function SM_Common_StaminaExchangeUI:OnUnInitialize()
end

function SM_Common_StaminaExchangeUI:ShowToastWidget(content)
  if self.Popup == nil then
    _SP.Logger.LogError("SM_Common_StaminaExchangeUI:ShowToastWidget: Popup module not found")
    return
  end
  self.Popup:ShowToastWidget(content)
end

function SM_Common_StaminaExchangeUI:ShowToastWidgetByID(trans_index, localize_mark, ...)
  if self.Popup == nil then
    _SP.Logger.LogError("SM_Common_StaminaExchangeUI:ShowToastWidgetByID: Popup module not found")
    return
  end
  self.Popup:ShowToastWidgetByID(trans_index, localize_mark, ...)
end

return SM_Common_StaminaExchangeUI
