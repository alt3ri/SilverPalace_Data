local SM_Common_ActivityTaskUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_ActivityTaskUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_ActivityTaskUI/SMC_Common_ActivityTaskUI"):New()
SM_Common_ActivityTaskUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_ActivityTaskUI/SL_Common_ActivityTaskUI"):New()

function SM_Common_ActivityTaskUI:OnInitialize(MainModuleConfig)
end

function SM_Common_ActivityTaskUI:OnUnInitialize()
end

function SM_Common_ActivityTaskUI:SetActivityID(ActivityID, TaskID, PreparedActivityData)
  local UIDataSystem = self:GetSubModuleSystem("ActivityTaskUIDataSystem")
  if UIDataSystem then
    UIDataSystem:SetActivityID(ActivityID, PreparedActivityData)
  end
end

return SM_Common_ActivityTaskUI
