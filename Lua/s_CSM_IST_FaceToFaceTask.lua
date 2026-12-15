local PreInteractiveTaskBase = require("Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Interactive/s_CSM_IS_PreInteractiveTaskBase")
local RestoreNPCFacingTask = require("Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Interactive/Tasks/s_CSM_IST_RestoreNPCFacingTask")
local lt_BW_InteractingObject_FaceToFace = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/ModuleSystem/lt_BW_InteractingObject_FaceToFace")
local FaceToFaceTask = _SP.LuaClass(PreInteractiveTaskBase)

function FaceToFaceTask:OnConstruct(InSystem, InPipeline)
  FaceToFaceTask.Super.OnConstruct(self, InSystem, InPipeline)
  self.Name = "FaceToFace"
  self.RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if self.InteractiveSystem then
    self.FuncNpcCommonFunctionSystem = self.InteractiveSystem:GetSubModuleOtherSystem("FuncNpcCommonFunctionSystem")
  else
    _SP.Logger.LogError("FaceToFaceTask:OnConstruct InteractiveSystem is nil")
  end
  self.FaceToFace = nil
  self.PreparedInstanceID = nil
  self.bNeedPlayerRotate = false
  self.bFinished = false
  if not self.RoleManagerModule then
    _SP.Logger.LogError("FaceToFaceTask:OnConstruct RoleManagerModule is nil")
  end
  if not self.FuncNpcCommonFunctionSystem then
    _SP.Logger.LogError("FaceToFaceTask:OnConstruct FuncNpcCommonFunctionSystem is nil")
  end
end

function FaceToFaceTask:_GetPendingRestoreFacing(InstanceID)
  local RestoreTask = self.InteractiveSystem.RestoreFacingTasks and self.InteractiveSystem.RestoreFacingTasks[InstanceID]
  if RestoreTask and RestoreTask.State == RestoreNPCFacingTask.EState.Restoring then
    return RestoreTask
  end
  return nil
end

function FaceToFaceTask:ShouldRun()
  if not self.FuncNpcCommonFunctionSystem then
    _SP.Logger.LogError("FaceToFaceTask:ShouldRun FuncNpcCommonFunctionSystem is nil")
    return false
  end
  if not self.InteractiveSystem then
    _SP.Logger.LogError("FaceToFaceTask:ShouldRun InteractiveSystem is nil")
    return false
  end
  local InstanceID = self.InteractiveSystem.ActiveBeInteractorInstanceID
  local FaceToPlayer, InteractingObjectHandle = self.FuncNpcCommonFunctionSystem:GetPreInteractiveFuncInfo(InstanceID, "FaceToPlayer")
  if not InteractingObjectHandle then
    _SP.Logger.LogFormat("FaceToFaceTask:ShouldRun no Handle, skip. FaceToPlayer=%s", tostring(FaceToPlayer))
    return false
  end
  local PlayerFaceToNPC = self.FuncNpcCommonFunctionSystem:GetPreInteractiveFuncInfo(InstanceID, "PlayerFaceToNPC")
  local InteractingObjectSubModule = self.InteractiveSystem.InteractingObjectSubModule
  if not InteractingObjectSubModule then
    _SP.Logger.LogError("FaceToFaceTask:ShouldRun InteractingObjectSubModule is nil")
    return false
  end
  local NPCConfig = self.InteractiveSystem.ParentSubModule.SubModuleConfig.FunctionalNPCConfig
  if not NPCConfig then
    _SP.Logger.LogError("FaceToFaceTask:ShouldRun NPCConfig is nil")
    return false
  end
  local Params = {
    LogTag = "FaceToFaceTask",
    InteractingObjectSubModule = InteractingObjectSubModule,
    InstanceID = InstanceID,
    NPCRotateLimit = NPCConfig.NPCRotateLimit,
    NPCRotateTime = NPCConfig and NPCConfig.NPCRotateTime or 1,
    NPCRotateBlendIn = NPCConfig.NPCRotateBlendIn or 0.25,
    NPCRotateBlendOut = NPCConfig.NPCRotateBlendOut or 0.25,
    bEnableNPCRotate = nil ~= FaceToPlayer and false ~= FaceToPlayer and FaceToPlayer > 0,
    bEnablePlayerRotate = nil ~= PlayerFaceToNPC and false ~= PlayerFaceToNPC and PlayerFaceToNPC > 0,
    PlayerRotateSource = "FaceToFaceTask",
    bOwnPlayerRotate = false,
    RestoreFacing = {
      GetPending = function(ID)
        return self:_GetPendingRestoreFacing(ID)
      end,
      OnNPCRotateStarted = function(ID)
        self.InteractiveSystem:AddOrReplaceRestoreFacingTask(ID)
      end
    }
  }
  self.FaceToFace = lt_BW_InteractingObject_FaceToFace.New(Params)
  if not self.FaceToFace then
    return false
  end
  if not self.FaceToFace:ShouldRun() then
    self.FaceToFace = nil
    return false
  end
  self.PreparedInstanceID = InstanceID
  self.bNeedPlayerRotate = self.FaceToFace.bNeedPlayerRotate
  self.InteractiveSystem.bNeedPlayerRotate = self.bNeedPlayerRotate
  _SP.Logger.LogFormat("FaceToFaceTask:ShouldRun FaceToPlayer=%s PlayerFaceToNPC=%s NeedNPC=%s NeedPlayer=%s", tostring(FaceToPlayer), tostring(PlayerFaceToNPC), tostring(self.FaceToFace.bNeedNPCRotate), tostring(self.FaceToFace.bNeedPlayerRotate))
  return true
end

function FaceToFaceTask:OnStart()
  self.bFinished = false
  if not self.FaceToFace then
    _SP.Logger.LogError("FaceToFaceTask:OnStart FaceToFace is nil, mark finished")
    self.bFinished = true
    return
  end
  self.FaceToFace:Start()
  self.InteractiveSystem.bNeedPlayerRotate = self.FaceToFace.bNeedPlayerRotate
end

function FaceToFaceTask:Update(DeltaTime)
  if self.bFinished then
    return
  end
  if not self.FaceToFace then
    _SP.Logger.LogWarn("FaceToFaceTask:Update FaceToFace is nil, mark finished")
    self.bFinished = true
    return
  end
  self.FaceToFace:Update(DeltaTime)
  if self.FaceToFace:IsFinished() then
    self.bFinished = true
  end
end

function FaceToFaceTask:IsFinished()
  return self.bFinished == true
end

function FaceToFaceTask:OnFinish()
  if self.FaceToFace then
    self.FaceToFace:Finish()
    self.FaceToFace = nil
  end
  self.PreparedInstanceID = nil
  self.bNeedPlayerRotate = false
end

return FaceToFaceTask
