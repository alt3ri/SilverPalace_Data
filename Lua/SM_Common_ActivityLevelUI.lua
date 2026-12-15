local SM_Common_ActivityLevelUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_ActivityLevelUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_ActivityLevelUI/SMC_Common_ActivityLevelUI"):New()
SM_Common_ActivityLevelUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_ActivityLevelUI/SL_Common_ActivityLevelUI"):New()

function SM_Common_ActivityLevelUI:OnInitialize(MainModuleConfig)
end

function SM_Common_ActivityLevelUI:OnUnInitialize()
end

function SM_Common_ActivityLevelUI:SetActivityID(ActivityID, TaskID, PreparedActivityData)
  local UIDataSystem = self:GetSubModuleSystem("ActivityLevelUIDataSystem")
  if UIDataSystem then
    UIDataSystem:SetActivityID(ActivityID, PreparedActivityData)
  end
end

function SM_Common_ActivityLevelUI:RegisterActivityLevelDataUpdateUIDelegate(LuaObject, Callback, ...)
  return self:GetActivityLevelUISystem():RegisterActivityLevelDataUpdateUIDelegate(LuaObject, Callback, ...)
end

function SM_Common_ActivityLevelUI:UnRegisterActivityLevelDataUpdateUIDelegate(BindID)
  self:GetActivityLevelUISystem():UnRegisterActivityLevelDataUpdateUIDelegate(BindID)
end

function SM_Common_ActivityLevelUI:GetActivityLevelUISystem()
  return self:GetSubModuleSystem("ActivityLevelUIDataSystem")
end

function SM_Common_ActivityLevelUI:RegisterClaimActivityLevelRewardUIDelegate(LuaObject, Callback, ...)
  return self:GetActivityLevelUISystem():RegisterClaimActivityLevelRewardUIDelegate(LuaObject, Callback, ...)
end

function SM_Common_ActivityLevelUI:UnRegisterClaimActivityLevelRewardUIDelegate(BindID)
  self:GetActivityLevelUISystem():UnRegisterClaimActivityLevelRewardUIDelegate(BindID)
end

return SM_Common_ActivityLevelUI
