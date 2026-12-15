local SM_Common_ActivityUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_ActivityUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_ActivityUI/SMC_Common_ActivityUI"):New()
SM_Common_ActivityUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_ActivityUI/SL_Common_ActivityUI"):New()

function SM_Common_ActivityUI:OnInitialize(MainModuleConfig)
end

function SM_Common_ActivityUI:OnUnInitialize()
end

function SM_Common_ActivityUI:GetActivityMainControllerCurrencyList()
  local ActivityMainController = self:GetViewModel():GetWidgetLuaObject("UMG_Activity_Main")
  if not ActivityMainController then
    return nil
  end
  return ActivityMainController:GetCurrencyWidgetBP()
end

return SM_Common_ActivityUI
