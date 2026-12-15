local PreInteractiveTaskBase = require("Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Interactive/s_CSM_IS_PreInteractiveTaskBase")
local TransitVehicleTask = _SP.LuaClass(PreInteractiveTaskBase)

function TransitVehicleTask:OnConstruct(InSystem, InPipeline)
  TransitVehicleTask.Super.OnConstruct(self, InSystem, InPipeline)
  self.Name = "TransitVehicle"
  self.RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if not self.RoleManagerModule then
    _SP.Logger.LogError("TransitVehicleTask:OnConstruct RoleManagerModule is nil")
  end
end

function TransitVehicleTask:ShouldRun()
  if not self.RoleManagerModule then
    _SP.Logger.LogError("TransitVehicleTask:ShouldRun RoleManagerModule is nil")
    return false
  end
  local bRun = self.RoleManagerModule:IsTransitingRidingState()
  _SP.Logger.LogFormat("TransitVehicleTask:ShouldRun result=%s", tostring(bRun))
  return bRun
end

function TransitVehicleTask:OnStart()
  _SP.Logger.Log("TransitVehicleTask:OnStart")
end

function TransitVehicleTask:IsFinished()
  if not self.RoleManagerModule then
    return true
  end
  if self.InteractiveSystem and self.InteractiveSystem:InInteractive() then
    return true
  end
  return self.RoleManagerModule:CanInteractVehicle() and not self.RoleManagerModule:IsTransitingRidingState()
end

function TransitVehicleTask:OnFinish()
  _SP.Logger.Log("TransitVehicleTask:OnFinish")
end

return TransitVehicleTask
