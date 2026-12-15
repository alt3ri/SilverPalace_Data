local SM_Common_AccessPath = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_AccessPath.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_AccessPath/SMC_Common_AccessPath"):New()
SM_Common_AccessPath.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_AccessPath/SL_Common_AccessPath"):New()

function SM_Common_AccessPath:OnConstruct(MainModuleConfig)
  self.DataSystem = self:GetSubModuleSystem("Data")
end

function SM_Common_AccessPath:OnInitialize(MainModuleConfig)
end

function SM_Common_AccessPath:OnUnInitialize()
end

function SM_Common_AccessPath:GetAccessPathConfig(id, try)
  return self.DataSystem:GetAccessPathConfig(id, try)
end

function SM_Common_AccessPath:GetSystemJumpConfig(id, try)
  return self.DataSystem:GetSystemJumpConfig(id, try)
end

function SM_Common_AccessPath:GetUnlockConditionConfig(id, try)
  return self.DataSystem:GetUnlockConditionConfig(id, try)
end

function SM_Common_AccessPath:BuildAccessPathDataList(params, out_list)
  return self.DataSystem:BuildAccessPathDataList(params, out_list)
end

function SM_Common_AccessPath:GetAccessPathTitle(id, try)
  return self.DataSystem:GetAccessPathTitle(id, try)
end

function SM_Common_AccessPath:GetAccessPathOuterTitle(id, try)
  return self.DataSystem:GetAccessPathOuterTitle(id, try)
end

function SM_Common_AccessPath:GetAccessPathOuterTitleByParams(params)
  return self.DataSystem:GetAccessPathOuterTitleByParams(params)
end

function SM_Common_AccessPath:IsAccessPathValid(id)
  return self.DataSystem:IsAccessPathValid(id)
end

function SM_Common_AccessPath:CanAccessPathJump(id)
  return self.DataSystem:CanAccessPathJump(id)
end

function SM_Common_AccessPath:IsAccessPathJumpUnlocked(id)
  return self.DataSystem:IsAccessPathJumpUnlocked(id)
end

function SM_Common_AccessPath:GetAccessPathJumpLockedPerformance(id)
  return self.DataSystem:GetAccessPathJumpLockedPerformance(id)
end

function SM_Common_AccessPath:IsAccessPathUnlockConditionReached(id)
  return self.DataSystem:IsAccessPathUnlockConditionReached(id)
end

function SM_Common_AccessPath:ExecuteAccessPathJump(id)
  return self.DataSystem:ExecuteAccessPathJump(id)
end

return SM_Common_AccessPath
