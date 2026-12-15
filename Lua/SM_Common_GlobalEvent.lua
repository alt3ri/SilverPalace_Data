local SM_Common_GlobalEvent = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_GlobalEvent.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_GlobalEvent/SMC_Common_GlobalEvent"):New()
SM_Common_GlobalEvent.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_GlobalEvent/SL_Common_GlobalEvent"):New()

function SM_Common_GlobalEvent:OnConstruct(MainModuleConfig)
end

function SM_Common_GlobalEvent:OnInitialize(MainModuleConfig)
end

function SM_Common_GlobalEvent:OnUnInitialize()
end

function SM_Common_GlobalEvent:IsFeatureUnlocked(FeatureID)
  return self:GetGlobalEventSystem():IsFeatureUnlocked(FeatureID)
end

function SM_Common_GlobalEvent:IsUnlockConditionReached(UnlockConditionID)
  return self:GetGlobalEventSystem():IsUnlockConditionReached(UnlockConditionID)
end

function SM_Common_GlobalEvent:GetUnlockConditionUnFinishDesc(UnlockConditionID, try)
  return self:GetGlobalEventSystem():GetUnlockConditionUnFinishDesc(UnlockConditionID, try)
end

function SM_Common_GlobalEvent:RegisterUnlockConditionChange(LuaObject, Callback, ...)
  return self:GetGlobalEventSystem().OnUnlockConditionChangeDelegate:Register(LuaObject, Callback, ...)
end

function SM_Common_GlobalEvent:UnregisterUnlockConditionChange(BindID)
  return self:GetGlobalEventSystem().OnUnlockConditionChangeDelegate:UnRegister(BindID)
end

function SM_Common_GlobalEvent:GetClientEventByType(SubType)
  return self:GetGlobalEventSystem():GetClientEventByType(SubType)
end

function SM_Common_GlobalEvent:GetGlobalEventSystem()
  return self:GetSubModuleSystem("GlobalEvent")
end

return SM_Common_GlobalEvent
