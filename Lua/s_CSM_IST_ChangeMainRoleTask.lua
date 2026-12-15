local PreInteractiveTaskBase = require("Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Interactive/s_CSM_IS_PreInteractiveTaskBase")
local ChangeMainRoleTask = _SP.LuaClass(PreInteractiveTaskBase)

function ChangeMainRoleTask:OnConstruct(InSystem, InPipeline)
  ChangeMainRoleTask.Super.OnConstruct(self, InSystem, InPipeline)
  self.Name = "ChangeMainRole"
  self.RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if self.InteractiveSystem then
    self.FuncNpcCommonFunctionSystem = self.InteractiveSystem:GetSubModuleOtherSystem("FuncNpcCommonFunctionSystem")
  else
    _SP.Logger.LogError("ChangeMainRoleTask:OnConstruct InteractiveSystem is nil")
  end
  self.bFinished = false
  self.OnFinishedCallback = nil
  if not self.RoleManagerModule then
    _SP.Logger.LogError("ChangeMainRoleTask:OnConstruct RoleManagerModule is nil")
  end
  if not self.FuncNpcCommonFunctionSystem then
    _SP.Logger.LogError("ChangeMainRoleTask:OnConstruct FuncNpcCommonFunctionSystem is nil")
  end
end

function ChangeMainRoleTask:ShouldRun()
  if not self.FuncNpcCommonFunctionSystem then
    _SP.Logger.LogError("ChangeMainRoleTask:ShouldRun FuncNpcCommonFunctionSystem is nil")
    return false
  end
  if not self.InteractiveSystem then
    _SP.Logger.LogError("ChangeMainRoleTask:ShouldRun InteractiveSystem is nil")
    return false
  end
  local Param, _ = self.FuncNpcCommonFunctionSystem:GetPreInteractiveFuncInfo(self.InteractiveSystem.ActiveBeInteractorInstanceID, "ChangeMainRole")
  if nil == Param or false == Param or Param <= 0 then
    _SP.Logger.LogFormat("ChangeMainRoleTask:ShouldRun Param invalid, skip. Param=%s", tostring(Param))
    return false
  end
  return true
end

function ChangeMainRoleTask:OnStart()
  _SP.Logger.Log("ChangeMainRoleTask:OnStart")
  self.bFinished = false
  local Result = self.RoleManagerModule:TrySwitchToProtagonist()
  _SP.Logger.LogFormat("ChangeMainRoleTask:OnStart TrySwitchToProtagonist Result=%s", tostring(Result))
  self:FinishStart(true)
  self.FuncNpcCommonFunctionSystem:RefreshLookAt()
end

function ChangeMainRoleTask:FinishStart(bSuccess)
  self.bFinished = true
  if self.OnFinishedCallback then
    local Cb = self.OnFinishedCallback
    self.OnFinishedCallback = nil
    Cb(bSuccess)
  end
end

function ChangeMainRoleTask:IsFinished()
  return self.bFinished == true
end

return ChangeMainRoleTask
