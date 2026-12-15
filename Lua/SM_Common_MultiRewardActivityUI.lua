local SM_Common_MultiRewardActivityUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_MultiRewardActivityUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ActivityUI/SubModule_MultiRewardActivityUI/SMC_Common_MultiRewardActivityUI"):New()
SM_Common_MultiRewardActivityUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ActivityUI/SubModule_MultiRewardActivityUI/SL_Common_MultiRewardActivityUI"):New()

function SM_Common_MultiRewardActivityUI:OnInitialize(MainModuleConfig)
end

function SM_Common_MultiRewardActivityUI:OnUnInitialize()
end

function SM_Common_MultiRewardActivityUI:GetMultiRewardActivityUISystem()
  return self:GetSubModuleSystem("MultiRewardActivityUISystem")
end

function SM_Common_MultiRewardActivityUI:GetActivityWidgetName()
  return self.SubModuleConfig.ActivityWidgetName or ""
end

function SM_Common_MultiRewardActivityUI:GetActivityWidgetLuaObject()
  local ViewModel = self:GetViewModel()
  if not ViewModel then
    _SP.Logger.LogWarn("SM_Common_MultiRewardActivityUI:GetActivityWidgetLuaObject ViewModel is unavailable")
    return nil
  end
  return ViewModel:GetWidgetLuaObject(self:GetActivityWidgetName())
end

function SM_Common_MultiRewardActivityUI:SetActivityID(ActivityID, SelectTaskID, PreparedActivityData)
  local System = self:GetMultiRewardActivityUISystem()
  if not System then
    _SP.Logger.LogWarn("SM_Common_MultiRewardActivityUI:SetActivityID UISystem is unavailable")
    return
  end
  System:SetActivityID(ActivityID, SelectTaskID, PreparedActivityData)
end

return SM_Common_MultiRewardActivityUI
