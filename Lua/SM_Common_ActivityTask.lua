local SM_Common_ActivityTask = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_ActivityTask.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_ActivityTask/SMC_Common_ActivityTask"):New()
SM_Common_ActivityTask.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_ActivityTask/SL_Common_ActivityTask"):New()

function SM_Common_ActivityTask:OnConstruct(MainModuleConfig)
end

function SM_Common_ActivityTask:OnInitialize(MainModuleConfig)
end

function SM_Common_ActivityTask:OnUnInitialize()
end

function SM_Common_ActivityTask:NeedAutoTickSystem()
  return true
end

function SM_Common_ActivityTask:GetActivityTaskSystem()
  return self:GetSubModuleSystem("ActivityTask")
end

function SM_Common_ActivityTask:GetActivityTaskDatasByActivityID(InActivityID)
  return self:GetActivityTaskSystem():GetActivityTaskDatasByActivityID(InActivityID)
end

function SM_Common_ActivityTask:GetActivityDataByActivityID(InActivityID)
  return self:GetActivityTaskSystem():GetActivityDataByActivityID(InActivityID)
end

function SM_Common_ActivityTask:GetCurrentActivityData()
  return self:GetActivityTaskSystem():GetCurrentActivityData()
end

function SM_Common_ActivityTask:RequestActivityTaskData(InActivityID)
  return self:GetActivityTaskSystem():RequestActivityTaskData(InActivityID)
end

function SM_Common_ActivityTask:RequestActivityTaskReward(InTaskID)
  return self:GetActivityTaskSystem():RequestActivityTaskReward(InTaskID)
end

function SM_Common_ActivityTask:RequestActivityTaskAllReward(InActivityID)
  return self:GetActivityTaskSystem():RequestActivityTaskAllReward(InActivityID)
end

function SM_Common_ActivityTask:SetActivityID(InActivityID)
  return self:GetActivityTaskSystem():SetActivityID(InActivityID)
end

function SM_Common_ActivityTask:GetNextActivityTaskResetTime(InActivityID)
  return self:GetActivityTaskSystem():GetNextActivityTaskResetTime(InActivityID)
end

function SM_Common_ActivityTask:IsLastActivityTaskReset(InActivityID)
  return self:GetActivityTaskSystem():IsLastActivityTaskReset(InActivityID)
end

function SM_Common_ActivityTask:RegisterActivityTaskRewardDelegate(LuaObject, Callback)
  return self:GetActivityTaskSystem():RegisterActivityTaskRewardDelegate(LuaObject, Callback)
end

function SM_Common_ActivityTask:UnRegisterActivityTaskRewardDelegate(BindID)
  return self:GetActivityTaskSystem():UnRegisterActivityTaskRewardDelegate(BindID)
end

function SM_Common_ActivityTask:RegisterActivityTaskDataUpdateDelegate(LuaObject, Callback)
  return self:GetActivityTaskSystem():RegisterActivityTaskDataUpdateDelegate(LuaObject, Callback)
end

function SM_Common_ActivityTask:UnRegisterActivityTaskDataUpdateDelegate(BindID)
  return self:GetActivityTaskSystem():UnRegisterActivityTaskDataUpdateDelegate(BindID)
end

function SM_Common_ActivityTask:IsTaskFinished(InTaskID, InActivityID)
  return self:GetActivityTaskSystem():IsTaskFinished(InTaskID, InActivityID)
end

function SM_Common_ActivityTask:IsTaskClaimed(InTaskID, InActivityID)
  return self:GetActivityTaskSystem():IsTaskClaimed(InTaskID, InActivityID)
end

function SM_Common_ActivityTask:IsTaskRewardClaimable(InTaskID, InActivityID)
  return self:GetActivityTaskSystem():IsTaskRewardClaimable(InTaskID, InActivityID)
end

function SM_Common_ActivityTask:GM_PrintAllActivityTaskData()
  return self:GetActivityTaskSystem():GM_PrintAllActivityTaskData()
end

function SM_Common_ActivityTask:GM_PrintCurrentActivityTaskData()
  return self:GetActivityTaskSystem():GM_PrintCurrentActivityTaskData()
end

function SM_Common_ActivityTask:GetPreviewItemIDByActivityID(InActivityID)
  return self:GetActivityTaskSystem():GetPreviewItemIDByActivityID(InActivityID)
end

function SM_Common_ActivityTask:GetActivityTaskExtraParams(InActivityID)
  return self:GetActivityTaskSystem():GetActivityTaskExtraParams(InActivityID)
end

function SM_Common_ActivityTask:GetActivityExposureConfig(InActivityID)
  return self:GetActivityTaskSystem():GetActivityExposureConfig(InActivityID)
end

function SM_Common_ActivityTask:GetExtraDataBySystemFunctionType(InSystemFunctionType, ...)
  return self:GetActivityTaskSystem():GetExtraDataBySystemFunctionType(InSystemFunctionType, ...)
end

function SM_Common_ActivityTask:ShouldShowTotalRewardDescription(InActivityID)
  return self:GetActivityTaskSystem():ShouldShowTotalRewardDescription(InActivityID)
end

function SM_Common_ActivityTask:CalculateTotalRewardCount(InActivityID)
  return self:GetActivityTaskSystem():CalculateTotalRewardCount(InActivityID)
end

return SM_Common_ActivityTask
