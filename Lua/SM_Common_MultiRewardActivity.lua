local SM_Common_MultiRewardActivity = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_MultiRewardActivity.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_MultiRewardActivity/SMC_Common_MultiRewardActivity"):New()
SM_Common_MultiRewardActivity.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_MultiRewardActivity/SL_Common_MultiRewardActivity"):New()

function SM_Common_MultiRewardActivity:OnConstruct(MainModuleConfig)
end

function SM_Common_MultiRewardActivity:OnInitialize(MainModuleConfig)
end

function SM_Common_MultiRewardActivity:OnUnInitialize()
end

function SM_Common_MultiRewardActivity:GetMultiRewardActivitySystem()
  return self:GetSubModuleSystem("MultiRewardActivity")
end

function SM_Common_MultiRewardActivity:SetActivityID(ActivityID, SelectTaskID, PreparedActivityData)
  local System = self:GetMultiRewardActivitySystem()
  if System then
    System:SetActivityID(ActivityID, SelectTaskID, PreparedActivityData)
  end
end

function SM_Common_MultiRewardActivity:GetMultiRewardActivityData(MultiRewardActivityPlayType, TargetID)
  local System = self:GetMultiRewardActivitySystem()
  if System then
    return System:GetMultiRewardActivityData(MultiRewardActivityPlayType, TargetID)
  end
  return nil
end

function SM_Common_MultiRewardActivity:RequestMultiRewardActivityData(MultiRewardActivityPlayType, TargetID)
  local System = self:GetMultiRewardActivitySystem()
  if System then
    System:RequestMultiRewardActivityData(MultiRewardActivityPlayType, TargetID)
  end
end

function SM_Common_MultiRewardActivity:RegisterMultiRewardActivityDataUpdateDelegate(LuaObject, Callback)
  local System = self:GetMultiRewardActivitySystem()
  if System then
    return System:RegisterMultiRewardActivityDataUpdateDelegate(LuaObject, Callback)
  end
  return nil
end

function SM_Common_MultiRewardActivity:UnRegisterMultiRewardActivityDataUpdateDelegate(BindID)
  local System = self:GetMultiRewardActivitySystem()
  if System then
    System:UnRegisterMultiRewardActivityDataUpdateDelegate(BindID)
  end
end

return SM_Common_MultiRewardActivity
