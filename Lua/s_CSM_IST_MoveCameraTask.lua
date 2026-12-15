local PreInteractiveTaskBase = require("Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Interactive/s_CSM_IS_PreInteractiveTaskBase")
local MoveCameraTask = _SP.LuaClass(PreInteractiveTaskBase)

function MoveCameraTask:OnConstruct(InSystem, InPipeline)
  MoveCameraTask.Super.OnConstruct(self, InSystem, InPipeline)
  self.Name = "MoveCamera"
  if self.InteractiveSystem then
    self.FuncNpcCommonFunctionSystem = self.InteractiveSystem:GetSubModuleOtherSystem("FuncNpcCommonFunctionSystem")
  else
    _SP.Logger.LogError("MoveCameraTask:OnConstruct InteractiveSystem is nil")
  end
  self.RemainTime = 0
  self.PreparedInstanceID = nil
  self.PreparedCameraID = nil
  if not self.FuncNpcCommonFunctionSystem then
    _SP.Logger.LogError("MoveCameraTask:OnConstruct FuncNpcCommonFunctionSystem is nil")
  end
end

function MoveCameraTask:ShouldRun()
  if not self.FuncNpcCommonFunctionSystem then
    _SP.Logger.LogError("MoveCameraTask:ShouldRun FuncNpcCommonFunctionSystem is nil")
    return false
  end
  if not self.InteractiveSystem then
    _SP.Logger.LogError("MoveCameraTask:ShouldRun InteractiveSystem is nil")
    return false
  end
  local InstanceID = self.InteractiveSystem.ActiveBeInteractorInstanceID
  local Param, InteractingObjectHandle = self.FuncNpcCommonFunctionSystem:GetPreInteractiveFuncInfo(InstanceID, "MoveCamera")
  if nil == Param or false == Param or Param <= 0 or not InteractingObjectHandle then
    _SP.Logger.LogFormat("MoveCameraTask:ShouldRun Param invalid or no Handle, skip. Param=%s", tostring(Param))
    return false
  end
  local InteractingObjectSubModule = self.InteractiveSystem.InteractingObjectSubModule
  if not InteractingObjectSubModule then
    _SP.Logger.LogError("MoveCameraTask:ShouldRun InteractingObjectSubModule is nil")
    return false
  end
  if not InteractingObjectSubModule:GetInteractingObjectActor(InstanceID) then
    _SP.Logger.LogError("MoveCameraTask:ShouldRun InteractingObjectActor is nil")
    return false
  end
  if not (self.FuncNpcCommonFunctionSystem.ParentSubModule and self.FuncNpcCommonFunctionSystem.ParentSubModule.SubModuleConfig) or not self.FuncNpcCommonFunctionSystem.ParentSubModule.SubModuleConfig.FunctionalNPCConfig then
    _SP.Logger.LogError("MoveCameraTask:ShouldRun FunctionalNPCConfig is nil")
    return false
  end
  self.PreparedInstanceID = InstanceID
  self.PreparedCameraID = Param
  return true
end

function MoveCameraTask:OnStart()
  _SP.Logger.LogFormat("MoveCameraTask:OnStart CameraID=%s", tostring(self.PreparedCameraID))
  local InstanceID = self.PreparedInstanceID
  local Param = self.PreparedCameraID
  if not InstanceID then
    _SP.Logger.LogError("MoveCameraTask:OnStart PreparedInstanceID is nil, mark instant finish")
    self.RemainTime = 0
    return
  end
  if not self.FuncNpcCommonFunctionSystem then
    _SP.Logger.LogError("MoveCameraTask:OnStart FuncNpcCommonFunctionSystem is nil, mark instant finish")
    self.RemainTime = 0
    return
  end
  local InteractingObjectSubModule = self.InteractiveSystem and self.InteractiveSystem.InteractingObjectSubModule
  if not InteractingObjectSubModule then
    _SP.Logger.LogError("MoveCameraTask:OnStart InteractingObjectSubModule is nil, mark instant finish")
    self.RemainTime = 0
    return
  end
  local NPCConfig = self.FuncNpcCommonFunctionSystem.ParentSubModule.SubModuleConfig.FunctionalNPCConfig
  if not NPCConfig then
    _SP.Logger.LogError("MoveCameraTask:OnStart NPCConfig is nil, mark instant finish")
    self.RemainTime = 0
    return
  end
  local ObjectHeight, _ = self.FuncNpcCommonFunctionSystem:GetPreInteractiveFuncInfo(InstanceID, "MoveCameraHeight")
  local CameraData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_InteractiveCameraLoc, Param)
  if 1 ~= Param and not CameraData then
    _SP.Logger.LogCfgError("C_InteractiveCameraLoc", Param, nil, "MoveCameraTask:OnStart CameraData missing for CameraID=%s, fallback to (0,0,0)", tostring(Param))
  end
  local CameraLocation = not (1 ~= Param and CameraData) and _SP.BaseType.FVector:new(0, 0, 0) or CameraData.Position
  local MaxYaw = NPCConfig.IdealYaw
  local UpperPitch = NPCConfig.IdealUpperPitch
  local LowerPitch = NPCConfig.IdealLowerPitch
  InteractingObjectSubModule:ActivateInteractingObjectDialogueCamera(InstanceID, ObjectHeight or 160, NPCConfig.MoveCameraMaxHeight, NPCConfig.MoveCameraMinHeight, _SP.TypeConversion.toUEVector(CameraLocation), NPCConfig.ScenarioDitherRadius, MaxYaw, UpperPitch, LowerPitch)
  if self.Pipeline and self.Pipeline:HasActiveTask("FaceToFace") then
    self.RemainTime = 0
    _SP.Logger.Log("MoveCameraTask:OnStart FaceToFace active, RemainTime=0 (instant)")
  else
    self.RemainTime = 1.0
    _SP.Logger.Log("MoveCameraTask:OnStart FaceToFace inactive, RemainTime=1.0s")
  end
end

function MoveCameraTask:Update(DeltaTime)
  self.RemainTime = self.RemainTime - DeltaTime
end

function MoveCameraTask:IsFinished()
  return self.RemainTime <= 0
end

function MoveCameraTask:OnFinish()
  _SP.Logger.Log("MoveCameraTask:OnFinish")
  self.PreparedInstanceID = nil
end

return MoveCameraTask
