local SM_Common_TaskAcceptSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_TaskAcceptSystem.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskAcceptSystem/SMC_Common_TaskAcceptSystem"):New()
SM_Common_TaskAcceptSystem.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskAcceptSystem/SL_Common_TaskAcceptSystem"):New()

function SM_Common_TaskAcceptSystem:OnConstruct(MainModuleConfig)
  self.Delegate_OnTaskUnlock = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnTaskAccept = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function SM_Common_TaskAcceptSystem:OnInitialize(MainModuleConfig)
  self.TaskAcceptSys = self:GetSubModuleSystem("TaskAcceptSystem")
  self.TaskSubModule = self:GetOtherSubModule("GameTaskSystem")
end

function SM_Common_TaskAcceptSystem:OnUnInitialize()
  if self.Delegate_OnTaskUnlock then
    self.Delegate_OnTaskUnlock:RemoveAll()
    self.Delegate_OnTaskUnlock = nil
  end
  if self.Delegate_OnTaskAccept then
    self.Delegate_OnTaskAccept:RemoveAll()
    self.Delegate_OnTaskAccept = nil
  end
  self.TaskAcceptSys = nil
end

function SM_Common_TaskAcceptSystem:NeedAutoTickSystem()
  return true
end

function SM_Common_TaskAcceptSystem:IsTaskUnlock(taskType, taskID)
  if self.TaskAcceptSys ~= nil and nil ~= self.TaskAcceptSys.TaskAcceptObject and nil ~= self.TaskAcceptSys.TaskAcceptObject[taskType] and nil ~= self.TaskAcceptSys.TaskAcceptObject[taskType][taskID] then
    return true
  end
  return false
end

function SM_Common_TaskAcceptSystem:IsTaskAccept(taskType, taskID)
  if self.TaskSubModule == nil then
    return false
  end
  if self.TaskSubModule:IsTaskFinished(taskType, taskID) or self.TaskSubModule:IsTaskProcessing(taskType, taskID) then
    return true
  end
  return false
end

function SM_Common_TaskAcceptSystem:OnRegisterTaskUnlock(luaObject, callback)
  return self.Delegate_OnTaskUnlock:Register(luaObject, callback)
end

function SM_Common_TaskAcceptSystem:OnUnRegisterTaskUnlock(bindID)
  if self.Delegate_OnTaskUnlock ~= nil then
    self.Delegate_OnTaskUnlock:UnRegister(bindID)
  end
end

function SM_Common_TaskAcceptSystem:OnRegisterTaskAccept(luaObject, callback)
  return self.Delegate_OnTaskAccept:Register(luaObject, callback)
end

function SM_Common_TaskAcceptSystem:OnUnRegisterTaskAccept(bindID)
  if self.Delegate_OnTaskAccept ~= nil then
    self.Delegate_OnTaskAccept:UnRegister(bindID)
  end
end

return SM_Common_TaskAcceptSystem
