local lt_HD_HomeDecorationGScenarioDispatcher = {}
lt_HD_HomeDecorationGScenarioDispatcher.__index = lt_HD_HomeDecorationGScenarioDispatcher
local SMC_HD_HomeDecoration = require("Module/MainModule_HomeDecoration/SM_HD_HomeDecoration/SMC_HD_HomeDecoration")
local G_SCENARIO_PROTAGONIST_SWITCH_GE = false

function lt_HD_HomeDecorationGScenarioDispatcher:New(MainModule, HomeDecorationSystem)
  return setmetatable({
    MainModule = MainModule,
    HomeDecorationSystem = HomeDecorationSystem,
    CurrentScenario = nil,
    Pending = nil,
    bProtagonistSwitched = false
  }, lt_HD_HomeDecorationGScenarioDispatcher)
end

function lt_HD_HomeDecorationGScenarioDispatcher:UnInitialize()
  self:CancelPendingScenario()
  if self.CurrentScenario ~= nil then
    self:ExitGScenario(self.CurrentScenario.ScenarioID)
  end
  self.CurrentScenario = nil
  self.HomeDecorationSystem = nil
  self.MainModule = nil
end

function lt_HD_HomeDecorationGScenarioDispatcher:_BeginPending(Scenario)
  local Pending = {
    Scenario = Scenario,
    LoadHandle = nil,
    PendingReleaseLoadHandle = nil,
    ObjectHandle = nil,
    TransitionID = nil,
    TickHandle = nil,
    ElapsedSeconds = 0
  }
  self.Pending = Pending
  self:_StartPendingTimeout(Pending)
  return Pending
end

function lt_HD_HomeDecorationGScenarioDispatcher:_FinishPending(Pending)
  if self.Pending ~= Pending then
    return
  end
  self:_StopPendingTimeout(Pending)
  self.Pending = nil
end

function lt_HD_HomeDecorationGScenarioDispatcher:CancelPendingScenario()
  local Pending = self.Pending
  if nil == Pending then
    return
  end
  self.Pending = nil
  self:_StopPendingTimeout(Pending)
  self:_DestroyObjectHandle(Pending.ObjectHandle)
  Pending.ObjectHandle = nil
  self:_ReleaseLoadHandle(Pending.Scenario.InteractID, Pending.LoadHandle)
  Pending.LoadHandle = nil
  self:_ReleaseLoadHandle(Pending.Scenario.InteractID, Pending.PendingReleaseLoadHandle)
  Pending.PendingReleaseLoadHandle = nil
  self:_StopBlackBoard(Pending, true)
  self:_SwitchOutProtagonist()
end

function lt_HD_HomeDecorationGScenarioDispatcher:_IsSlotMatched(Scenario)
  local HomeDecorationSystem = self.HomeDecorationSystem
  local Slot = HomeDecorationSystem and HomeDecorationSystem.SlotInstances[Scenario.SlotID] or nil
  return nil ~= Slot and Slot:GetCurrentDecorationItemID() == Scenario.DecorationItemID
end

function lt_HD_HomeDecorationGScenarioDispatcher:_GetRoleManager()
  local HomeDecorationSystem = self.HomeDecorationSystem
  return HomeDecorationSystem and HomeDecorationSystem.RoleManager or nil
end

function lt_HD_HomeDecorationGScenarioDispatcher:_IsProtagonistActive()
  local RoleManager = self:_GetRoleManager()
  if nil == RoleManager or nil == RoleManager.GetFunctionState then
    return false
  end
  return RoleManager:GetFunctionState(UE.ERoleFunctionalState.ProtagonistAct) == true
end

function lt_HD_HomeDecorationGScenarioDispatcher:_SwitchInProtagonist()
  local RoleManager = self:_GetRoleManager()
  if nil == RoleManager or nil == RoleManager.TrySwitchToProtagonistWithGE then
    _SP.Logger.LogWarn("[HomeDecoration] lt_HD_HomeDecorationGScenarioDispatcher=>_SwitchInProtagonist  role manager is unavailable")
    return
  end
  local bAlreadyProtagonist = self:_IsProtagonistActive()
  if self.bProtagonistSwitched then
    if bAlreadyProtagonist then
      return
    end
    _SP.Logger.LogWarn("[HomeDecoration] lt_HD_HomeDecorationGScenarioDispatcher=>_SwitchInProtagonist  stale switch ownership cleared, previous switch out did not succeed")
    self.bProtagonistSwitched = false
  elseif bAlreadyProtagonist then
    _SP.Logger.LogWarn("[HomeDecoration] lt_HD_HomeDecorationGScenarioDispatcher=>_SwitchInProtagonist  already protagonist, skip switch in")
    return
  end
  if RoleManager:TrySwitchToProtagonistWithGE(G_SCENARIO_PROTAGONIST_SWITCH_GE) == true then
    self.bProtagonistSwitched = true
    return
  end
  _SP.Logger.LogWarn("[HomeDecoration] lt_HD_HomeDecorationGScenarioDispatcher=>_SwitchInProtagonist  switch to protagonist failed")
end

function lt_HD_HomeDecorationGScenarioDispatcher:_SwitchOutProtagonist()
  if not self.bProtagonistSwitched then
    return
  end
  local RoleManager = self:_GetRoleManager()
  if nil == RoleManager or nil == RoleManager.TrySwitchOutProtagonist then
    _SP.Logger.LogWarn("[HomeDecoration] lt_HD_HomeDecorationGScenarioDispatcher=>_SwitchOutProtagonist  role manager is unavailable")
    return
  end
  if RoleManager:TrySwitchOutProtagonist() ~= true then
    _SP.Logger.LogWarn("[HomeDecoration] lt_HD_HomeDecorationGScenarioDispatcher=>_SwitchOutProtagonist  switch out protagonist failed")
    return
  end
  self.bProtagonistSwitched = false
end

function lt_HD_HomeDecorationGScenarioDispatcher:_StartBlackBoard(Pending)
  local TransitionID = _SP.UIManager:StartTransition(SMC_HD_HomeDecoration.GScenarioBlackBoardStyleID, SMC_HD_HomeDecoration.GScenarioBlackBoardFadeInTime, "HomeDecorationGScenario")
  if nil == TransitionID then
    _SP.Logger.LogWarn("[HomeDecoration] lt_HD_HomeDecorationGScenarioDispatcher=>_StartBlackBoard  start transition failed")
  end
  Pending.TransitionID = TransitionID
end

function lt_HD_HomeDecorationGScenarioDispatcher:_StopBlackBoard(Pending, bImmediate)
  if nil == Pending then
    return
  end
  local TransitionID = Pending.TransitionID
  Pending.TransitionID = nil
  if nil == TransitionID then
    return
  end
  local Duration = bImmediate and 0 or SMC_HD_HomeDecoration.GScenarioBlackBoardFadeOutTime
  _SP.UIManager:EndTransition(TransitionID, Duration, "HomeDecorationGScenario:End")
end

function lt_HD_HomeDecorationGScenarioDispatcher:_StartPendingTimeout(Pending)
  local TimeoutSeconds = SMC_HD_HomeDecoration.GScenarioActorCreateTimeoutSeconds
  if nil == TimeoutSeconds or TimeoutSeconds <= 0 then
    return
  end
  Pending.ElapsedSeconds = 0
  Pending.TickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self._OnPendingTick)
end

function lt_HD_HomeDecorationGScenarioDispatcher:_StopPendingTimeout(Pending)
  if nil == Pending then
    return
  end
  if nil ~= Pending.TickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(Pending.TickHandle)
    Pending.TickHandle = nil
  end
  Pending.ElapsedSeconds = 0
end

function lt_HD_HomeDecorationGScenarioDispatcher:_OnPendingTick(DeltaTime)
  local Pending = self.Pending
  if nil == Pending then
    return
  end
  Pending.ElapsedSeconds = Pending.ElapsedSeconds + (DeltaTime or 0)
  local TimeoutSeconds = SMC_HD_HomeDecoration.GScenarioActorCreateTimeoutSeconds
  if nil == TimeoutSeconds or TimeoutSeconds <= 0 or TimeoutSeconds > Pending.ElapsedSeconds then
    return
  end
  _SP.Logger.LogWarn(string.format("[HomeDecoration] lt_HD_HomeDecorationGScenarioDispatcher=>_OnPendingTick  skin actor create timeout, SkinID=%s, TimeoutSeconds=%s", tostring(Pending.Scenario.SkinID), tostring(TimeoutSeconds)))
  self:CancelPendingScenario()
end

function lt_HD_HomeDecorationGScenarioDispatcher:_ReleaseLoadHandle(InteractID, LoadingHandle)
  if nil == LoadingHandle then
    return
  end
  local HomeDecorationSystem = self.HomeDecorationSystem
  local ObjectLoaderSystem = HomeDecorationSystem and HomeDecorationSystem.ObjectLoaderSystem or nil
  if nil ~= ObjectLoaderSystem then
    local PendingLoadQueue = ObjectLoaderSystem.PendingLoadQueue
    if nil ~= PendingLoadQueue then
      for Index = #PendingLoadQueue, 1, -1 do
        if PendingLoadQueue[Index] == LoadingHandle then
          table.remove(PendingLoadQueue, Index)
        end
      end
    end
    if nil ~= InteractID and nil ~= ObjectLoaderSystem.LoadingHandleList and ObjectLoaderSystem.LoadingHandleList[InteractID] == LoadingHandle then
      ObjectLoaderSystem.LoadingHandleList[InteractID] = nil
    end
  end
  LoadingHandle:OnUnInitialize()
end

function lt_HD_HomeDecorationGScenarioDispatcher:_DestroyObjectHandle(ObjectHandle)
  if nil == ObjectHandle then
    return
  end
  if nil ~= ObjectHandle.Delegate_OnInteractingObjectReady then
    ObjectHandle.Delegate_OnInteractingObjectReady:UnBind()
  end
  if nil ~= ObjectHandle.DestroyInteractingObject then
    ObjectHandle:DestroyInteractingObject()
  end
end

function lt_HD_HomeDecorationGScenarioDispatcher:StartSkinActorLoad(Pending)
  local Scenario = Pending.Scenario
  local HomeDecorationSystem = self.HomeDecorationSystem
  local ConfigData = HomeDecorationSystem and HomeDecorationSystem.ConfigData or nil
  local ObjectLoaderSystem = HomeDecorationSystem and HomeDecorationSystem.ObjectLoaderSystem or nil
  local InteractID, PlotActorID
  if nil ~= ConfigData and nil ~= ConfigData.ResolveAffinityActorBySkinID then
    InteractID, PlotActorID = ConfigData:ResolveAffinityActorBySkinID(Scenario.SkinID)
  end
  if nil == InteractID or nil == PlotActorID or nil == ObjectLoaderSystem then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] lt_HD_HomeDecorationGScenarioDispatcher=>StartSkinActorLoad  skin actor config is invalid, SkinID=%s, InteractID=%s, PlotActorID=%s", tostring(Scenario.SkinID), tostring(InteractID), tostring(PlotActorID)))
    self:CancelPendingScenario()
    return false
  end
  self:_StartBlackBoard(Pending)
  local LoadingHandle = ObjectLoaderSystem:LoadInteractingObject(InteractID, SMC_HD_HomeDecoration.SoftLoaderModuleName)
  if nil == LoadingHandle then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] lt_HD_HomeDecorationGScenarioDispatcher=>StartSkinActorLoad  failed to start entry load, SkinID=%s, InteractID=%s", tostring(Scenario.SkinID), tostring(InteractID)))
    self:CancelPendingScenario()
    return false
  end
  Scenario.InteractID = InteractID
  Scenario.PlotActorID = PlotActorID
  LoadingHandle.PlotActorID = PlotActorID
  Pending.LoadHandle = LoadingHandle
  LoadingHandle.OnLoadingOver:Bind(self, self.OnSkinActorLoadOver, Pending, LoadingHandle)
  LoadingHandle.OnLoadingFailed:Bind(self, self.OnSkinActorLoadFailed, Pending, LoadingHandle)
  if LoadingHandle:GetIsLoadingFinish() then
    self:OnSkinActorLoadOver(LoadingHandle.InteractingObjectTemplateID, Pending, LoadingHandle)
  end
  return true
end

function lt_HD_HomeDecorationGScenarioDispatcher:OnSkinActorLoadOver(InteractingObjectTemplateID, Pending, LoadingHandle)
  if self.Pending ~= Pending or Pending.LoadHandle ~= LoadingHandle then
    return
  end
  Pending.LoadHandle = nil
  local Scenario = Pending.Scenario
  if not self:_IsSlotMatched(Scenario) then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] lt_HD_HomeDecorationGScenarioDispatcher=>OnSkinActorLoadOver  slot changed during skin actor load, SlotID=%s, DecorationItemID=%s", tostring(Scenario.SlotID), tostring(Scenario.DecorationItemID)))
    self:_ReleaseLoadHandle(Scenario.InteractID, LoadingHandle)
    self:CancelPendingScenario()
    return
  end
  local ObjectHandle = LoadingHandle:CreateLoadedInteractingObject(Scenario.ActorTransform, 0, true, Scenario.PlotActorID)
  Pending.PendingReleaseLoadHandle = LoadingHandle
  if nil == ObjectHandle then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] lt_HD_HomeDecorationGScenarioDispatcher=>OnSkinActorLoadOver  create actor failed, SkinID=%s, InteractingObjectTemplateID=%s, PlotActorID=%s", tostring(Scenario.SkinID), tostring(InteractingObjectTemplateID), tostring(Scenario.PlotActorID)))
    self:CancelPendingScenario()
    return
  end
  Pending.ObjectHandle = ObjectHandle
  if nil == ObjectHandle.Delegate_OnInteractingObjectReady then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] lt_HD_HomeDecorationGScenarioDispatcher=>OnSkinActorLoadOver  missing ready delegate, SkinID=%s, InteractingObjectTemplateID=%s", tostring(Scenario.SkinID), tostring(InteractingObjectTemplateID)))
    self:CancelPendingScenario()
    return
  end
  ObjectHandle.Delegate_OnInteractingObjectReady:Bind(self, self.OnSkinActorReady, Pending, ObjectHandle)
end

function lt_HD_HomeDecorationGScenarioDispatcher:OnSkinActorLoadFailed(InteractingObjectTemplateID, Pending, LoadingHandle)
  if self.Pending ~= Pending or Pending.LoadHandle ~= LoadingHandle then
    return
  end
  _SP.Logger.LogWarn(string.format("[HomeDecoration] lt_HD_HomeDecorationGScenarioDispatcher=>OnSkinActorLoadFailed  actor asset load failed, SkinID=%s, InteractingObjectTemplateID=%s", tostring(Pending.Scenario.SkinID), tostring(InteractingObjectTemplateID)))
  self:CancelPendingScenario()
end

function lt_HD_HomeDecorationGScenarioDispatcher:OnSkinActorReady(InteractingObjectInstanceID, Pending, ObjectHandle)
  if self.Pending ~= Pending or Pending.ObjectHandle ~= ObjectHandle then
    return
  end
  if ObjectHandle.Delegate_OnInteractingObjectReady ~= nil then
    ObjectHandle.Delegate_OnInteractingObjectReady:UnBind()
  end
  local Actor
  if nil ~= ObjectHandle.GetInteractingObjectActor then
    Actor = ObjectHandle:GetInteractingObjectActor()
  end
  local PlotActorInstanceID = nil ~= Actor and tonumber(Actor.PlotActorInstanceID) or nil
  if nil == PlotActorInstanceID or PlotActorInstanceID <= 0 then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] lt_HD_HomeDecorationGScenarioDispatcher=>OnSkinActorReady  skin actor is invalid, SkinID=%s, InteractingObjectInstanceID=%s", tostring(Pending.Scenario.SkinID), tostring(InteractingObjectInstanceID)))
    self:CancelPendingScenario()
    return
  end
  local Scenario = Pending.Scenario
  Pending.ObjectHandle = nil
  self:_ReleaseLoadHandle(Scenario.InteractID, Pending.PendingReleaseLoadHandle)
  Pending.PendingReleaseLoadHandle = nil
  self:_FinishPending(Pending)
  self:_StopBlackBoard(Pending)
  if not self:StartGScenario(Scenario, PlotActorInstanceID, ObjectHandle) then
    self:_DestroyObjectHandle(ObjectHandle)
    self:_SwitchOutProtagonist()
  end
end

function lt_HD_HomeDecorationGScenarioDispatcher:StartGScenario(Scenario, PlotActorInstanceID, TemporaryObjectHandle)
  local HomeDecorationSystem = self.HomeDecorationSystem
  if not self:_IsSlotMatched(Scenario) then
    return false
  end
  local Slot = HomeDecorationSystem.SlotInstances[Scenario.SlotID]
  local Actor = Slot:GetCurrentActor()
  if nil == Actor then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] lt_HD_HomeDecorationGScenarioDispatcher=>StartGScenario  source actor is invalid, SlotID=%s, ScenarioID=%s", tostring(Scenario.SlotID), tostring(Scenario.ScenarioID)))
    return false
  end
  local bHiddenSlotActor = false
  if Scenario.bHideSlotActor ~= false then
    if Slot:SetVisibility(false) ~= true then
      return false
    end
    bHiddenSlotActor = true
  end
  self.CurrentScenario = {
    SlotID = Scenario.SlotID,
    DecorationItemID = Scenario.DecorationItemID,
    ScenarioID = Scenario.ScenarioID,
    ScenarioSystem = Scenario.ScenarioSystem,
    TemporaryObjectHandle = TemporaryObjectHandle,
    bHiddenSlotActor = bHiddenSlotActor
  }
  local PlayerParams = Scenario.ScenarioSystem:GetPlayerParams()
  PlayerParams.ScenarioInstanceIDs = {
    Scenario.ScenarioID
  }
  PlayerParams.OverrideClapperPos = _SP.TypeConversion.toLuaVector(Scenario.ActorTransform.Translation)
  local ActorRotator = Scenario.ActorTransform.Rotation:ToRotator()
  PlayerParams.OverrideClapperRot = _SP.TypeConversion.toLuaRotator(ActorRotator)
  PlayerParams.PlayReason = "HomeDecorationGScenario"
  PlayerParams.PlotActorTransMode = nil ~= PlotActorInstanceID and "Direct" or nil
  PlayerParams.PlotActorHandles = nil ~= PlotActorInstanceID and {PlotActorInstanceID} or nil
  PlayerParams.PlotActorSlots = nil ~= PlotActorInstanceID and {0} or nil
  PlayerParams.LuaObj = self
  PlayerParams.LuaCallBack = self.OnScenarioPlayOver
  HomeDecorationSystem:EnterRuntimeEditStateForSlots()
  Scenario.ScenarioSystem:ControllerPlay(PlayerParams)
  return true
end

function lt_HD_HomeDecorationGScenarioDispatcher:PlayGScenario(SlotID, DecorationItemID, ScenarioID, SkinID, bHideSlotActor)
  if self.CurrentScenario ~= nil then
    self:ExitGScenario(self.CurrentScenario.ScenarioID)
  end
  self:CancelPendingScenario()
  SlotID = tonumber(SlotID)
  DecorationItemID = tonumber(DecorationItemID)
  ScenarioID = tonumber(ScenarioID)
  SkinID = tonumber(SkinID)
  if nil == bHideSlotActor then
    bHideSlotActor = true
  end
  if nil == SlotID or SlotID <= 0 or nil == DecorationItemID or DecorationItemID <= 0 then
    return nil
  end
  local Scenario = {
    SlotID = SlotID,
    DecorationItemID = DecorationItemID,
    ScenarioID = ScenarioID,
    ScenarioSystem = nil,
    SkinID = SkinID,
    ActorTransform = nil,
    bHideSlotActor = bHideSlotActor
  }
  if not self:_IsSlotMatched(Scenario) then
    return nil
  end
  if nil == ScenarioID or ScenarioID <= 0 then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] lt_HD_HomeDecorationGScenarioDispatcher=>PlayGScenario  G scenario has invalid ScenarioID, SlotID=%s, DecorationItemID=%s", tostring(SlotID), tostring(DecorationItemID)))
    return nil
  end
  local ScenarioModule = self.MainModule and self.MainModule:GetSubModule("ScenarioModule") or nil
  local ScenarioSystem = ScenarioModule and ScenarioModule:GetSubModuleSystem("ScenarioSys") or nil
  if nil == ScenarioSystem then
    return nil
  end
  local ScenarioType = ScenarioSystem:GetScenarioType(ScenarioID)
  local ScenarioTypeConfig = _SP.DataManager.DataEnumTypeConfig.ScenarioType
  if nil == ScenarioTypeConfig or ScenarioType ~= ScenarioTypeConfig.G then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] lt_HD_HomeDecorationGScenarioDispatcher=>PlayGScenario  G scenario type mismatch, SlotID=%s, ScenarioID=%s, ScenarioType=%s", tostring(SlotID), tostring(ScenarioID), tostring(ScenarioType)))
    return nil
  end
  local Actor = self.HomeDecorationSystem.SlotInstances[SlotID]:GetCurrentActor()
  if nil == Actor then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] lt_HD_HomeDecorationGScenarioDispatcher=>PlayGScenario  source actor is invalid, SlotID=%s, ScenarioID=%s", tostring(SlotID), tostring(ScenarioID)))
    return nil
  end
  Scenario.ScenarioSystem = ScenarioSystem
  Scenario.ActorTransform = Actor:GetTransform()
  self:_SwitchInProtagonist()
  if nil ~= SkinID and SkinID > 0 then
    local Pending = self:_BeginPending(Scenario)
    if not self:StartSkinActorLoad(Pending) then
      return nil
    end
    return ScenarioID
  end
  if not self:StartGScenario(Scenario, nil, nil) then
    self:_SwitchOutProtagonist()
    return nil
  end
  return ScenarioID
end

function lt_HD_HomeDecorationGScenarioDispatcher:OnScenarioPlayOver()
  if self.CurrentScenario ~= nil then
    self:ExitGScenario(self.CurrentScenario.ScenarioID, true)
  end
end

function lt_HD_HomeDecorationGScenarioDispatcher:ExitGScenario(ScenarioID, bScenarioEnded)
  ScenarioID = tonumber(ScenarioID)
  local PlayingScenario = self.CurrentScenario
  if nil == ScenarioID or nil == PlayingScenario or PlayingScenario.ScenarioID ~= ScenarioID then
    return false
  end
  self.CurrentScenario = nil
  if not bScenarioEnded and nil ~= PlayingScenario.ScenarioSystem then
    PlayingScenario.ScenarioSystem:StopPlayers({ScenarioID})
  end
  if nil ~= PlayingScenario.TemporaryObjectHandle then
    self:_DestroyObjectHandle(PlayingScenario.TemporaryObjectHandle)
  end
  if nil ~= self.HomeDecorationSystem then
    self.HomeDecorationSystem:ExitRuntimeEditStateForSlots()
  end
  local Slot = self.HomeDecorationSystem and self.HomeDecorationSystem.SlotInstances[PlayingScenario.SlotID] or nil
  if PlayingScenario.bHiddenSlotActor == true and nil ~= Slot and Slot:GetCurrentDecorationItemID() == PlayingScenario.DecorationItemID then
    Slot:SetVisibility(true)
  end
  self:_SwitchOutProtagonist()
  return true
end

return lt_HD_HomeDecorationGScenarioDispatcher
