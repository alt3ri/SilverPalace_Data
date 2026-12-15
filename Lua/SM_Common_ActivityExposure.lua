local SM_Common_ActivityExposure = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_ActivityExposure.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityExposure/SM_Common_ActivityExposure/SMC_Common_ActivityExposure"):New()
SM_Common_ActivityExposure.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityExposure/SM_Common_ActivityExposure/SL_Common_ActivityExposure"):New()

function SM_Common_ActivityExposure:OnInitialize(MainModuleConfig)
end

function SM_Common_ActivityExposure:OnUnInitialize()
end

function SM_Common_ActivityExposure:GetActivityExposureSystem()
  return self:GetSubModuleSystem("ActivityExposureSystem")
end

function SM_Common_ActivityExposure:GetActivityWidgetName()
  return self.SubModuleConfig.DefaultActivityWidgetName or ""
end

function SM_Common_ActivityExposure:GetActivityWidgetLuaObject()
  local ActivityWidgetName = self:GetActivityWidgetName()
  return self:GetViewModel():GetWidgetLuaObject(ActivityWidgetName)
end

function SM_Common_ActivityExposure:SetActivityID(ActivityID, TaskID, PreparedActivityData)
  self:GetActivityExposureSystem():SetActivityID(ActivityID, PreparedActivityData)
end

function SM_Common_ActivityExposure:GetActivityID()
  return self:GetActivityExposureSystem():GetActivityID()
end

function SM_Common_ActivityExposure:GM_PrintActivityExposureData(ActivityID)
  local ActivityExposureSystem = self:GetActivityExposureSystem()
  if not ActivityExposureSystem then
    _SP.Logger.LogWarn("SM_Common_ActivityExposure:GM_PrintActivityExposureData ActivityExposure system is unavailable! ActivityID:%d", tonumber(ActivityID) or 0)
    return false
  end
  return ActivityExposureSystem:GM_PrintActivityExposureData(ActivityID)
end

return SM_Common_ActivityExposure
