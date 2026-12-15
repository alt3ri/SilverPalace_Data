local SM_Common_Puzzle = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Puzzle.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/SMC_Common_Puzzle"):New()
SM_Common_Puzzle.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/SL_Common_Puzzle"):New()

function SM_Common_Puzzle:OnInitialize(MainModuleConfig)
  _SP.Logger.Log(string.format("SM_Common_Puzzle:OnInitialize"))
end

function SM_Common_Puzzle:OnUnInitialize()
  _SP.Logger.Log(string.format("SM_Common_Puzzle:OnUnInitialize"))
end

function SM_Common_Puzzle:NeedAutoTickSystem()
  return true
end

function SM_Common_Puzzle:IsPauseTypeEnabled(PauseType)
  local PauseTypes = self.SubModuleConfig.PauseTypes
  return nil ~= PauseTypes and true == PauseTypes[PauseType]
end

function SM_Common_Puzzle:ApplyGlobalPauseToSubSystems(bIsPause)
  for SystemName, SubSystem in pairs(self.SubSystems) do
    if SubSystem.SetGlobalPause ~= nil then
      SubSystem:SetGlobalPause(bIsPause)
    end
  end
end

function SM_Common_Puzzle:EnterPause(PauseType)
  if self.bGlobalPaused == true or not self:IsPauseTypeEnabled(PauseType) then
    return
  end
  self.bGlobalPaused = true
  self:ApplyGlobalPauseToSubSystems(true)
end

function SM_Common_Puzzle:ExitPause(PauseType)
  if self.bGlobalPaused ~= true or not self:IsPauseTypeEnabled(PauseType) then
    return
  end
  for Type in pairs(self.SubModuleConfig.PauseTypes) do
    if self:IsGlobalSystemPauseActive(Type) then
      return
    end
  end
  self.bGlobalPaused = nil
  self:ApplyGlobalPauseToSubSystems(false)
end

function SM_Common_Puzzle:CreatePuzzleInstance(PuzzleID)
  self.SubSystems.PuzzleManager:CreatePuzzleInstance(PuzzleID, self.SubModuleConfig.PuzzleInitStateType.Initialize)
end

function SM_Common_Puzzle:RegisterPuzzleCreateFinish(PuzzleID, LuaObject, Callback)
  local Instance = self.SubSystems.PuzzleManager:GetPuzzleInstance(PuzzleID)
  if nil == Instance then
    return nil
  end
  if Instance:IsPuzzleObjectsReady() then
    Callback(LuaObject)
    return nil
  end
  Instance.OnPuzzleObjectsReady = Instance.OnPuzzleObjectsReady or _SP.DeclarationUtil.LuaDelegate()
  return Instance.OnPuzzleObjectsReady:Bind(LuaObject, Callback)
end

function SM_Common_Puzzle:UnRegisterPuzzleCreateFinish(PuzzleID)
  local PuzzleInstance = self.SubSystems.PuzzleManager.CurrentPuzzleInstanceList[PuzzleID]
  if nil ~= PuzzleInstance and nil ~= PuzzleInstance.OnPuzzleObjectsReady then
    PuzzleInstance.OnPuzzleObjectsReady:UnBind()
  end
end

function SM_Common_Puzzle:DestroyPuzzleInstance(PuzzleID)
  local PuzzleInstance = self.SubSystems.PuzzleManager:GetPuzzleInstance(PuzzleID)
  if nil == PuzzleInstance then
    return false
  end
  return self.SubSystems.PuzzleLoadingSystem:RequestDestroy(PuzzleInstance.InstanceUID)
end

function SM_Common_Puzzle:PauseAllPuzzle()
  local PuzzleManager = self.SubSystems.PuzzleManager
  PuzzleManager:PauseAllPuzzle()
end

function SM_Common_Puzzle:ResumeAllPuzzle()
  local PuzzleManager = self.SubSystems.PuzzleManager
  PuzzleManager:ResumeAllPuzzle()
end

function SM_Common_Puzzle:PausePuzzle(PuzzleID)
  local PuzzleManager = self.SubSystems.PuzzleManager
  local PuzzleInstance = PuzzleManager:GetPuzzleInstance(PuzzleID)
  if PuzzleInstance then
    PuzzleManager:PausePuzzle(PuzzleInstance)
  end
end

function SM_Common_Puzzle:ResumePuzzle(PuzzleID)
  local PuzzleManager = self.SubSystems.PuzzleManager
  local PuzzleInstance = PuzzleManager:GetPuzzleInstance(PuzzleID)
  if PuzzleInstance then
    PuzzleManager:ResumePuzzle(PuzzleInstance)
  end
end

function SM_Common_Puzzle:GetPuzzleInstance(PuzzleID)
  return self.SubSystems.PuzzleManager:GetPuzzleInstance(PuzzleID)
end

function SM_Common_Puzzle:GetPuzzleObjectCurrentState(PuzzleID, PuzzleObjectID)
  return self.SubSystems.PuzzleManager:GetPuzzleObjectCurrentState(PuzzleID, PuzzleObjectID)
end

function SM_Common_Puzzle:GetStaticPuzzleCompletion(PuzzleID)
  return self.SubSystems.PuzzleManager:GetStaticPuzzleCompletion(PuzzleID)
end

function SM_Common_Puzzle:GetPuzzleExternalState(PuzzleID)
  return self.SubSystems.PuzzleManager:GetPuzzleExternalState(PuzzleID)
end

function SM_Common_Puzzle:ActivatePuzzle(PuzzleID)
  self.SubSystems.PuzzleManager:StartPuzzle(PuzzleID)
end

function SM_Common_Puzzle:FinishPuzzle(PuzzleID, Result)
  self.SubSystems.PuzzleManager:FinishPuzzle(PuzzleID, Result)
end

function SM_Common_Puzzle:ResetPuzzle(PuzzleID)
  return self.SubSystems.PuzzleManager:ResetPuzzle(PuzzleID)
end

function SM_Common_Puzzle:RegisterPuzzleStateChange(luaobject, callback, ...)
  if self.SubSystems.PuzzleManager.OnPuzzleStateChange then
    return self.SubSystems.PuzzleManager.OnPuzzleStateChange:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function SM_Common_Puzzle:UnregisterPuzzleStateChange(bindID)
  if self.SubSystems.PuzzleManager.OnPuzzleStateChange then
    self.SubSystems.PuzzleManager.OnPuzzleStateChange:UnRegister(bindID)
  end
end

function SM_Common_Puzzle:RegisterPuzzleCustomEventBroadcast(luaobject, callback, ...)
  if self.SubSystems.PuzzleManager.OnPuzzleTriggerCustomEvent ~= nil then
    return self.SubSystems.PuzzleManager.OnPuzzleTriggerCustomEvent:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function SM_Common_Puzzle:UnregisterPuzzleCustomEventBroadcast(bindID)
  if self.SubSystems.PuzzleManager.OnPuzzleTriggerCustomEvent ~= nil then
    self.SubSystems.PuzzleManager.OnPuzzleTriggerCustomEvent:UnRegister(bindID)
  end
end

function SM_Common_Puzzle:RegisterPuzzleObjectStateChange(luaobject, callback, ...)
  local Delegate = self.SubSystems.PuzzleManager.OnPuzzleObjectStateChange
  if nil ~= Delegate then
    return Delegate:Register(luaobject, callback, ...)
  end
  return nil
end

function SM_Common_Puzzle:UnregisterPuzzleObjectStateChange(bindID)
  local Delegate = self.SubSystems.PuzzleManager.OnPuzzleObjectStateChange
  if nil ~= Delegate then
    Delegate:UnRegister(bindID)
  end
end

function SM_Common_Puzzle:GetHeadIconWorldLocation(InstanceID)
  return self.SubSystems.PuzzleManager:GetHeadIconWorldLocation(InstanceID)
end

function SM_Common_Puzzle:GetIconInfoByComponentID(InCompID)
  return self.SubSystems.PuzzleManager:GetIconInfoByComponentID(InCompID)
end

function SM_Common_Puzzle:GetPuzzleCountdown()
  return self.SubSystems.PuzzleDataSystem:GetCountdown()
end

function SM_Common_Puzzle:GetPuzzleProgressByInstanceID(InstanceID)
  return self.SubSystems.PuzzleManager:GetPuzzleProgressByInstanceID(InstanceID)
end

function SM_Common_Puzzle:GetPuzzleFailReasonByInstanceID(InstanceID)
  return self.SubSystems.PuzzleManager:GetPuzzleFailReasonByInstanceID(InstanceID)
end

function SM_Common_Puzzle:RegisterPuzzleCustomDataEnvet(luaObject, callback)
  return self.SubSystems.PuzzleManager.OnPuzzleCustomReportDataEvent:Register(luaObject, callback)
end

function SM_Common_Puzzle:UnregisterPuzzleCustomDataEnvet(bindID)
  self.SubSystems.PuzzleManager.OnPuzzleCustomReportDataEvent:UnRegister(bindID)
end

function SM_Common_Puzzle:RegisterRefreshCountdownUIEvent(luaObject, callback)
  return self.SubSystems.PuzzleDataSystem.OnRefreshCountdownUIEvent:Register(luaObject, callback)
end

function SM_Common_Puzzle:UnregisterRefreshCountdownUIEvent(bindID)
  self.SubSystems.PuzzleDataSystem.OnRefreshCountdownUIEvent:UnRegister(bindID)
end

function SM_Common_Puzzle:RegisterRefreshTipUIEvent(luaObject, callback)
  return self.SubSystems.PuzzleDataSystem.OnRefreshTipUIEvent:Register(luaObject, callback)
end

function SM_Common_Puzzle:UnregisterRefreshTipUIEvent(bindID)
  self.SubSystems.PuzzleDataSystem.OnRefreshTipUIEvent:UnRegister(bindID)
end

function SM_Common_Puzzle:RegisterUpdateParameterValuesEvent(ParameterFunctionType, luaObject, callback)
  return self.SubSystems.PuzzleDataSystem:RegisterUpdateParameterValuesEvent(ParameterFunctionType, luaObject, callback)
end

function SM_Common_Puzzle:UnregisterUpdateParameterValuesEvent(ParameterFunctionType, bindID)
  return self.SubSystems.PuzzleDataSystem:UnregisterUpdateParameterValuesEvent(ParameterFunctionType, bindID)
end

function SM_Common_Puzzle:ResetCurrentPuzzle()
  return self.SubSystems.PuzzleManager:ResetCurrentPuzzle()
end

function SM_Common_Puzzle:NotifyPuzzleMessage(ConditionName)
  UE.USPSystemFunctionLibrary.NotifyPuzzleMessage(_SP.GetWorld(), ConditionName, nil)
end

function SM_Common_Puzzle:CheckHasPlayed(PuzzleID)
  return self.SubSystems.PuzzleManager:CheckHasPlayed(PuzzleID)
end

function SM_Common_Puzzle:GetPuzzlePlayDuraion(PuzzleID)
  return self.SubSystems.PuzzleManager:PuzzlePlayDuration(PuzzleID)
end

function SM_Common_Puzzle:DeactivateDepthOfField()
  local PostProcessSystem = self.SubSystems.PuzzlePostProcess
  if nil ~= PostProcessSystem then
    PostProcessSystem:DeactivateDepthOfField()
  end
end

function SM_Common_Puzzle:Debug_PreparePuzzle(PuzzleID)
  self.SubSystems.PuzzleManager:CreatePuzzleInstance(PuzzleID)
end

function SM_Common_Puzzle:Debug_StartPuzzle(PuzzleID)
  self.SubSystems.PuzzleManager:StartPuzzle(PuzzleID)
end

function SM_Common_Puzzle:Debug_DestroyPuzzle(PuzzleID)
  self.SubSystems.PuzzleManager:DestroyPuzzle(PuzzleID)
end

function SM_Common_Puzzle:DebugDraw()
end

function SM_Common_Puzzle:SetDebugForceSpawn(bNewSet)
end

function SM_Common_Puzzle:GM_CreateInteractingPlotActor(ID)
  local InteractingObjectSubModule = _SP.ModuleManager:GetSubModule("InteractingObjectSubModule")
  if nil ~= InteractingObjectSubModule then
    local InteractingObjectSystem = InteractingObjectSubModule:GetSubModuleSystem("ObjectLoaderSystem")
    if nil ~= InteractingObjectSystem then
      self.PlotActorLoadHandle = InteractingObjectSystem:LoadInteractingObject(ID)
      self.PlotActorLoadHandle.OnLoadingOver:Bind(self, self.OnPlotActorLoadOver)
    end
  end
end

function SM_Common_Puzzle:OnPlotActorLoadOver()
  if self.PlotActorLoadHandle ~= nil then
    local RoleManagerSubModule = _SP.ModuleManager:GetSubModule("RoleManager")
    if nil == RoleManagerSubModule then
      return
    end
    local PlayerPosX, PlayerPosY, PlayerPosZ = RoleManagerSubModule:GetCurrentCharacterLocation()
    local SpawnLocation = _SP.BaseType.FVector:new(129686.234165, 16471.32742, 32812.154877511)
    local PlayerPitch, PlayerYaw, PlayerRaw = RoleManagerSubModule:GetCharacterRotation()
    local PlayerRotation = _SP.BaseType.FRotator:new(PlayerPitch, PlayerYaw, PlayerRaw)
    local SpawnTransform = _SP.TypeConversion.NewTransform(SpawnLocation, PlayerRotation)
    self.PlotActorCreateHandle = self.PlotActorLoadHandle:CreateLoadedInteractingObject(SpawnTransform, 0, true)
  end
end

function SM_Common_Puzzle:GM_InteractingPlotActor_PlayScenario(ScenarioID)
  if self.PlotActorCreateHandle == nil or nil == self.PlotActorCreateHandle.StateFlowItem or nil == self.PlotActorCreateHandle.StateFlowItem.InteractingObjectActor then
    return
  end
  local ScenarioSubModule = _SP.ModuleManager:GetSubModule("ScenarioModule")
  if nil == ScenarioSubModule then
    return
  end
  local ScenarioSystem = ScenarioSubModule:GetSubModuleSystem("ScenarioSys")
  if nil == ScenarioSystem then
    return
  end
  local Actor = self.PlotActorCreateHandle.StateFlowItem.InteractingObjectActor
  if Actor:IsA(UE.AInteractingPlotActor.StaticClass()) then
    local ActorTransformUE = self.PlotActorCreateHandle.StateFlowItem.SpawnTransform
    local PlayerParams = ScenarioSystem:GetPlayerParams()
    PlayerParams.ScenarioInstanceIDs = {ScenarioID}
    PlayerParams.PlayReason = "PuzzleAction_PlayScenarioWithParam"
    PlayerParams.bAllowCPlotActorReplace = true
    PlayerParams.PlotActorHandles = {
      Actor.PlotActorInstanceID
    }
    PlayerParams.PlotActorSlots = {1}
    PlayerParams.OverrideClapperPos = _SP.TypeConversion.toLuaVector(ActorTransformUE.Translation)
    PlayerParams.OverrideClapperRot = _SP.TypeConversion.toLuaRotator(ActorTransformUE.Rotation:ToRotator())
    _SP.Logger.Log(string.format("GM_InteractingPlotActor_PlayScenario:Pos,x:[%s],y:[%s],z:[%s]", PlayerParams.OverrideClapperPos.x, PlayerParams.OverrideClapperPos.y, PlayerParams.OverrideClapperPos.z))
    _SP.Logger.Log(string.format("GM_InteractingPlotActor_PlayScenario:Rot,pitch:[%s],yaw:[%s],roll:[%s]", PlayerParams.OverrideClapperRot.pitch, PlayerParams.OverrideClapperRot.yaw, PlayerParams.OverrideClapperRot.roll))
    ScenarioSystem:ControllerPlay(PlayerParams)
  end
end

function SM_Common_Puzzle:GM_DestroyPlotActor()
  if self.PlotActorCreateHandle ~= nil then
    self.PlotActorCreateHandle.Delegate_OnInteractingCreateOver:UnBind()
    self.PlotActorCreateHandle:DestroyInteractingObject()
    self.PlotActorCreateHandle = nil
  end
  if nil ~= self.PlotActorLoadHandle then
    self.PlotActorLoadHandle.OnLoadingOver:UnBind()
    self.PlotActorLoadHandle:Cancel()
    self.PlotActorLoadHandle:OnUnInitialize()
    self.PlotActorLoadHandle = nil
  end
end

return SM_Common_Puzzle
