local SM_Common_FunctionalNPC = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_FunctionalNPC.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_FunctionalNPC/SMC_Common_FunctionalNPC"):New()
SM_Common_FunctionalNPC.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_FunctionalNPC/SL_Common_FunctionalNPC"):New()

function SM_Common_FunctionalNPC:OnConstruct(MainModuleConfig)
end

function SM_Common_FunctionalNPC:OnInitialize(MainModuleConfig)
end

function SM_Common_FunctionalNPC:OnUnInitialize()
  if self.NPCNavigationPosResponseHandles then
    for ResponseHandle, _ in pairs(self.NPCNavigationPosResponseHandles) do
      _SP.NetWork:UnRegisterNetHandler(ResponseHandle)
    end
    self.NPCNavigationPosResponseHandles = nil
  end
end

function SM_Common_FunctionalNPC:IsPauseTypeEnabled(PauseType)
  local PauseTypes = self.SubModuleConfig.PauseTypes
  return nil ~= PauseTypes and true == PauseTypes[PauseType]
end

function SM_Common_FunctionalNPC:ApplyGlobalPauseToSubSystems(bIsPause)
  for _, SubSystem in pairs(self.SubSystems) do
    if SubSystem.SetGlobalPause ~= nil then
      SubSystem:SetGlobalPause(bIsPause)
    end
  end
end

function SM_Common_FunctionalNPC:EnterPause(PauseType)
  if self.bGlobalPaused == true or not self:IsPauseTypeEnabled(PauseType) then
    return
  end
  self.bGlobalPaused = true
  self:ApplyGlobalPauseToSubSystems(true)
end

function SM_Common_FunctionalNPC:ExitPause(PauseType)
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

function SM_Common_FunctionalNPC:RegisterFunctionalNPCStateChange(type, luaobject, callback, ...)
  if self.SubSystems.FunctionalNPC.FunctionalNPCNotifiedList[type] then
    return self.SubSystems.FunctionalNPC.FunctionalNPCNotifiedList[type]:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function SM_Common_FunctionalNPC:UnregisterFunctionalNPCStateChange(type, bindID)
  if self.SubSystems.FunctionalNPC.FunctionalNPCNotifiedList[type] then
    self.SubSystems.FunctionalNPC.FunctionalNPCNotifiedList[type]:UnRegister(bindID)
  end
end

function SM_Common_FunctionalNPC:ToggleExtraFunctionalNPC(NPCData, bAddOrRemove)
  if nil == NPCData then
    _SP.Logger.LogWarn(string.format("SM_Common_FunctionalNPC:ToggleExtraFunctionalNPC, NPCData is nil"))
    return
  end
  self.SubSystems.FunctionalNPC:ToggleExtraFunctionalNPC(NPCData, bAddOrRemove)
end

function SM_Common_FunctionalNPC:ToggleFunctionalNPCHide(NPCInstanceID, bHide, bOperateInteractingObject)
  local FuncNpcCommonFunctionSystem = self.SubSystems.FuncNpcCommonFunctionSystem
  if nil == FuncNpcCommonFunctionSystem then
    _SP.Logger.LogError("SM_Common_FunctionalNPC:ToggleFunctionalNPCHide, FuncNpcCommonFunctionSystem is nil")
    return
  end
  FuncNpcCommonFunctionSystem:ToggleHide(NPCInstanceID, bHide, bOperateInteractingObject)
end

function SM_Common_FunctionalNPC:RegisterFunctionalNPCInnerStateChange(InstanceID, luaobject, callback, ...)
  return self.SubSystems.FunctionalNPC:RegisterFunctionalNPCStateChange(InstanceID, luaobject, callback, ...)
end

function SM_Common_FunctionalNPC:UnregisterFunctionalNPCInnerStateChange(InstanceID, bindID)
  self.SubSystems.FunctionalNPC:UnregisterFunctionalNPCStateChange(InstanceID, bindID)
end

function SM_Common_FunctionalNPC:CustomInstanceStateChange(InstanceState, NPCData, Callback, ExtraInfo)
  self.SubSystems.FunctionalNPC:CustomInstanceStateChange(InstanceState, NPCData, Callback, ExtraInfo)
end

function SM_Common_FunctionalNPC:AddOverrideFunctionalNPCIcon(InstanceID, IconType, bHide)
  self.SubSystems.FunctionalNPC:AddOverrideFunctionalNPCIcon(InstanceID, IconType, bHide)
end

function SM_Common_FunctionalNPC:RemoveOverrideFunctionalNPCIcon(InstanceID)
  self.SubSystems.FunctionalNPC:RemoveOverrideFunctionalNPCIcon(InstanceID)
end

function SM_Common_FunctionalNPC:GetFunctionalNPCIconWorldLocation(InstanceID, OutVec)
  return self.SubSystems.FunctionalNPC:GetFunctionalNPCIconWorldLocation(InstanceID, OutVec)
end

function SM_Common_FunctionalNPC:GetFunctionalNPCIconType(InstanceID)
  return self.SubSystems.FunctionalNPC:GetFunctionalNPCIconType(InstanceID)
end

function SM_Common_FunctionalNPC:GetFunctionalNPCIconTypeByComponentID(IconComponentID)
  return self.SubSystems.FunctionalNPC:GetFunctionalNPCIconTypeByComponentID(IconComponentID)
end

function SM_Common_FunctionalNPC:TryExecuteFunctionalNPCTaskCommonKey(InstanceID)
  self.SubSystems.FunctionalNPC:ExecuteCommonLogicEventKey(InstanceID)
end

function SM_Common_FunctionalNPC:SetNPCNavigation(NPCID, bRetainBefore)
  local NavModule = self:GetOtherSubModule("NavigationSubModule")
  if not NavModule then
    _SP.Logger.LogError("SM_Common_FunctionalNPC:SetNPCNavigation NavigationSubModule is nil")
    return
  end
  local NPCCfg = self.SubSystems.FunctionalNPC.RawFunctionalNPCTable[NPCID]
  if not NPCCfg or not NPCCfg.NPCInfoID then
    _SP.Logger.LogWarn(string.format("SM_Common_FunctionalNPC:SetNPCNavigation Config error, NPC has no NPCInfoID, NPCID: %d", NPCID))
    return
  end
  local FuncNpcInfoSystem = self:GetSubModuleSystem("FuncNpcInfoSystem")
  if not FuncNpcInfoSystem then
    _SP.Logger.LogError("SM_Common_FunctionalNPC:SetNPCNavigation Cant Find FunctionalNPCSystem")
    return
  end
  local NPCInfoCfg = FuncNpcInfoSystem:GetFunctionalNPCTrackIconInfoByNPCInstanceID(NPCID)
  if not NPCInfoCfg then
    _SP.Logger.LogWarn("SM_Common_FunctionalNPC:SetNPCNavigation Config warning, NPCInfoCfg not found, NPCID: %d, NPCInfoID: %d", NPCID, NPCCfg.NPCInfoID)
    return
  end
  if NPCCfg.Position then
    NavModule:SetNavigationPointByNPCIconInfo(NPCInfoCfg.NavType, UE.ESPLESystemType.WorldRegionEditMode, NPCID, NPCID, NPCCfg.MapID, NPCCfg.Position, NPCInfoCfg, bRetainBefore)
    return
  end
  local NavigationData = {
    NPCID = NPCID,
    NavType = NPCInfoCfg.NavType,
    SystemIndex = UE.ESPLESystemType.WorldRegionEditMode,
    InstanceID = NPCID,
    MapID = NPCCfg.MapID,
    NPCInfoCfg = NPCInfoCfg,
    bRetainBefore = bRetainBefore
  }
  self.NPCNavigationPosResponseHandles = self.NPCNavigationPosResponseHandles or {}
  NavigationData.ResponseHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_NPC_POS_BY_ID_RES.cmd, self, self.OnNPCNavigationPosByIDResponse, NavigationData)
  self.NPCNavigationPosResponseHandles[NavigationData.ResponseHandle] = true
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_NPC_POS_BY_ID_REQ, {
    npc_ids = {NPCID}
  }, false)
end

function SM_Common_FunctionalNPC:OnNPCNavigationPosByIDResponse(msg, NavigationData)
  if type(msg.npcs) ~= "table" then
    _SP.Logger.LogError(string.format("[FNPC_POS] INVALID_NAVIGATION_RESPONSE npc_id=%s reason=npcs_missing", tostring(NavigationData.NPCID)))
    return
  end
  local NPCInfo
  for _, ResponseNPCInfo in ipairs(msg.npcs) do
    if ResponseNPCInfo.id == NavigationData.NPCID then
      NPCInfo = ResponseNPCInfo
      break
    end
  end
  if not NPCInfo then
    _SP.Logger.LogError(string.format("[FNPC_POS] NAVIGATION_NPC_NOT_IN_RESPONSE npc_id=%s npc_count=%d", tostring(NavigationData.NPCID), #msg.npcs))
    return
  end
  _SP.NetWork:UnRegisterNetHandler(NavigationData.ResponseHandle)
  self.NPCNavigationPosResponseHandles[NavigationData.ResponseHandle] = nil
  local Position = NPCInfo.pos
  local Rotation = NPCInfo.rot
  if not (Position and Rotation) or type(Position.x) ~= "number" or "number" ~= type(Position.y) or "number" ~= type(Position.z) or type(Rotation.x) ~= "number" or "number" ~= type(Rotation.y) or "number" ~= type(Rotation.z) then
    _SP.Logger.LogError(string.format("[FNPC_POS] INVALID_NAVIGATION_NPC_DATA npc_id=%s reason=position_or_rotation_invalid", tostring(NavigationData.NPCID)))
    return
  end
  local NPCInfo = msg.npcs[1]
  local NPCCfg = self.SubSystems.FunctionalNPC.RawFunctionalNPCTable[NavigationData.NPCID]
  NPCCfg.Rotation = _SP.BaseType.FRotator:new(NPCInfo.rot.x / 100, NPCInfo.rot.y / 100, NPCInfo.rot.z / 100)
  NPCCfg.Position = _SP.BaseType.FVector:new(NPCInfo.pos.x / 100, NPCInfo.pos.y / 100, NPCInfo.pos.z / 100)
  local NavModule = self:GetOtherSubModule("NavigationSubModule")
  NavModule:SetNavigationPointByNPCIconInfo(NavigationData.NavType, NavigationData.SystemIndex, NavigationData.NPCID, NavigationData.InstanceID, NavigationData.MapID, NPCCfg.Position, NavigationData.NPCInfoCfg, NavigationData.bRetainBefore)
end

function SM_Common_FunctionalNPC:GetNormalConversationNPCObjectHandle(InteractingObjectInstanceID)
  local NPCInstance = self.SubSystems.NormalConversationNPC:GetNPCInstance(InteractingObjectInstanceID)
  return NPCInstance and NPCInstance.InteractingObjectHandle
end

function SM_Common_FunctionalNPC:GetNPCIconDataByObjectInstanceID(InteractingObjectInstanceID)
  local NPCInstance = self.SubSystems.NormalConversationNPC:GetNPCInstance(InteractingObjectInstanceID)
  local NPCIconData
  if NPCInstance then
    NPCIconData = self.SubSystems.FuncNpcInfoSystem:GetFunctionalNPCIconInfoByNPCInstanceID(NPCInstance.InstanceData.ID)
  end
  return NPCIconData
end

function SM_Common_FunctionalNPC:GetAdsorbedInfo(InteractingObjectInstanceID)
  return self.SubSystems.NormalConversationNPC:GetAdsorbedInfo(InteractingObjectInstanceID)
end

function SM_Common_FunctionalNPC:EnterInteractive(InteractingObjectInstanceID, ScenarioID)
  local InteractiveSystem = self.SubSystems.InteractiveSystem
  InteractiveSystem:EnterInteractive(InteractingObjectInstanceID, ScenarioID)
end

function SM_Common_FunctionalNPC:InInteractive()
  local InteractiveSystem = self.SubSystems.InteractiveSystem
  return InteractiveSystem:InInteractive()
end

function SM_Common_FunctionalNPC:InTrapInteractive()
  local InteractiveSystem = self.SubSystems.InteractiveSystem
  return nil ~= InteractiveSystem and InteractiveSystem:InTrapInteractive()
end

function SM_Common_FunctionalNPC:RegisterInteractiveStateChange(luaobject, callback, ...)
  return self.SubSystems.InteractiveSystem.OnInteractiveStateChange:Register(luaobject, callback, ...)
end

function SM_Common_FunctionalNPC:UnregisterInteractiveStateChange(BindID)
  if self.SubSystems.InteractiveSystem and self.SubSystems.InteractiveSystem.OnInteractiveStateChange then
    self.SubSystems.InteractiveSystem.OnInteractiveStateChange:UnRegister(BindID)
  end
end

function SM_Common_FunctionalNPC:StartNextLayerInteractive()
  local InteractiveSystem = self.SubSystems.InteractiveSystem
  InteractiveSystem:StartNextLayerInteractive()
end

function SM_Common_FunctionalNPC:EndNextLayerInteractive()
  local InteractiveSystem = self.SubSystems.InteractiveSystem
  InteractiveSystem:EndNextLayerInteractive()
end

function SM_Common_FunctionalNPC:GetObserveboardPos(TemplateIDTb)
  local ObserveboardInfoSystem = self.SubSystems.ObserveboardInfoSystem
  ObserveboardInfoSystem:GetObserveboardPos(TemplateIDTb)
end

function SM_Common_FunctionalNPC:InvokeInteractive(Type, Param1, Param2, InteractingObjectInstanceID)
  local InteractiveSystem = self.SubSystems.InteractiveSystem
  InteractiveSystem:InvokeAndFinishInteractive(Type, Param1, Param2, InteractingObjectInstanceID)
end

function SM_Common_FunctionalNPC:FinishInteractiveAtOne(InteractingObjectInstanceID)
  local InteractiveSystem = self.SubSystems.InteractiveSystem
  InteractiveSystem:FinishInteractiveAtOne(InteractingObjectInstanceID)
end

function SM_Common_FunctionalNPC:GetFunctionalNpcTemplateDataByWidgetCompID(WidgetCompID)
  return self.SubSystems.FunctionalNPC:GetFunctionalNpcTemplateDataByWidgetCompID(WidgetCompID)
end

function SM_Common_FunctionalNPC:GetBeInteractedInstanceID()
  local InteractiveSystem = self.SubSystems.InteractiveSystem
  local InteractingTemplateID = 0
  if InteractiveSystem.ActiveBeInteractorInstanceID ~= nil then
    local NormalConversationNPCSystem = self.SubSystems.NormalConversationNPC
    local NPCInstance = NormalConversationNPCSystem:GetNPCInstance(InteractiveSystem.ActiveBeInteractorInstanceID)
    if NPCInstance and NPCInstance.TemplateData then
      InteractingTemplateID = NPCInstance.TemplateData.InteractingEntityID
    end
  end
  return InteractingTemplateID
end

function SM_Common_FunctionalNPC:IsIDValid(FunctionNPCID)
  return self.SubSystems.FunctionalNPC:IsIDValid(FunctionNPCID)
end

function SM_Common_FunctionalNPC:GetNPCRowConfigByID(NPCID)
  local FunctionalNPCSystem = self.SubSystems.FunctionalNPC
  return FunctionalNPCSystem:GetNPCRowConfigByID(NPCID)
end

function SM_Common_FunctionalNPC:GetNPCWorldID(NPCID)
  local FunctionalNPCSystem = self.SubSystems.FunctionalNPC
  return FunctionalNPCSystem:GetNPCWorldID(NPCID)
end

function SM_Common_FunctionalNPC:GetFunctionNPCType(FunctionNPCID)
  return self.SubSystems.FunctionalNPC:GetFunctionNPCType(FunctionNPCID)
end

function SM_Common_FunctionalNPC:GetInteractingObjectInstanceID(FunctionalNPCInstanceID)
  return self.SubSystems.FunctionalNPC:GetInteractObjectInstanceIDByNPCInstanceID(FunctionalNPCInstanceID)
end

function SM_Common_FunctionalNPC:GetNPCInstanceIDByInteractingObjectID(InteractingObjectID)
  local FunctionalNPCInstances = self.SubSystems.FunctionalNPC.FunctionalNPCInstances
  for NPCInstanceID, NPCInstance in pairs(FunctionalNPCInstances) do
    local InteractingObjectHandle = NPCInstance.InteractingObjectHandle
    if InteractingObjectHandle and InteractingObjectHandle.InteractingObjectInstanceID == InteractingObjectID then
      return NPCInstanceID
    end
  end
  return nil
end

function SM_Common_FunctionalNPC:SendInteractingObjectLogicEvent(NPCInstanceID, LogicEventKey)
  local FunctionalNPCInstance = self.SubSystems.FunctionalNPC:GetFunctionalNPCInstance(NPCInstanceID)
  if nil == FunctionalNPCInstance then
    _SP.Logger.LogWarn(string.format("SM_Common_FunctionalNPC:SendInteractingObjectLogicEvent, instance not found, NPCInstanceID=%s, LogicEventKey=%s", tostring(NPCInstanceID), tostring(LogicEventKey)))
    return
  end
  local InteractingObjectHandle = FunctionalNPCInstance.InteractingObjectHandle
  if nil == InteractingObjectHandle then
    _SP.Logger.LogWarn(string.format("SM_Common_FunctionalNPC:SendInteractingObjectLogicEvent, InteractingObjectHandle is nil, NPCInstanceID=%s, LogicEventKey=%s", tostring(NPCInstanceID), tostring(LogicEventKey)))
    return
  end
  InteractingObjectHandle:SendLogicEvent(LogicEventKey)
end

function SM_Common_FunctionalNPC:GetTeleportPointIDByDungeonNPCID(DungeonNPCID)
  local FunctionNPCData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable, DungeonNPCID)
  if FunctionNPCData then
    local WorldDungeonNPCData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WorldDungeonNPCTable, FunctionNPCData.TemplateID)
    if WorldDungeonNPCData then
      return WorldDungeonNPCData.TeleportPointID
    end
  end
end

function SM_Common_FunctionalNPC:IsTeleportPointUnlocked(TeleportPointID)
  local LocationPointModule = self:GetOtherSubModule("LocationPointModule")
  if nil == LocationPointModule then
    _SP.Logger.LogWarn("SM_Common_FunctionalNPC:IsTeleportPointUnlocked, LocationPointModule is nil")
    return false
  end
  local TeleportPointSystem = LocationPointModule:GetSubModuleSystem("TeleportPoint")
  if nil == TeleportPointSystem then
    _SP.Logger.LogWarn("SM_Common_FunctionalNPC:IsTeleportPointUnlocked, TeleportPointSystem is nil")
    return false
  end
  return nil ~= TeleportPointSystem.UnlockedTeleportPointList[TeleportPointID]
end

function SM_Common_FunctionalNPC:RegisterFunctionalNPCIconChange(luaobject, callback, ...)
  return self.SubSystems.FuncNpcInfoSystem.OnNPCInfoChange:Register(luaobject, callback, ...)
end

function SM_Common_FunctionalNPC:UnregisterFunctionalNPCIconChange(BindID)
  if self.SubSystems.FuncNpcInfoSystem and self.SubSystems.FuncNpcInfoSystem.OnNPCInfoChange then
    self.SubSystems.FuncNpcInfoSystem.OnNPCInfoChange:UnRegister(BindID)
  end
end

function SM_Common_FunctionalNPC:GetNPCInfoByNPCInstanceID(NPCInstanceID)
  return self.SubSystems.FuncNpcInfoSystem:GetFunctionalNPCIconInfoByNPCInstanceID(NPCInstanceID)
end

function SM_Common_FunctionalNPC:GetWorldDungeonGroupIDByDungeonNPCID(DungeonNPCID)
  local FunctionNPCData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable, DungeonNPCID)
  if FunctionNPCData then
    local WorldDungeonNPCData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WorldDungeonNPCTable, FunctionNPCData.TemplateID)
    if WorldDungeonNPCData then
      return WorldDungeonNPCData.DungeonGroupID
    end
  end
end

function SM_Common_FunctionalNPC:GetMonsterClusterIDByDungeonID(DungeonID)
  return self.SubSystems.WorldDungeonNPC:GetMonsterClusterIDByDungeonID(DungeonID)
end

function SM_Common_FunctionalNPC:GetGuideNPCSystem()
  return self:GetSubModuleSystem("GuideNPC")
end

function SM_Common_FunctionalNPC:DebugShowGuideNPCTaskScope()
  self:GetGuideNPCSystem():DebugDrawTaskActiveScope()
end

function SM_Common_FunctionalNPC:DebugResetAllGuideNPC()
  self:GetGuideNPCSystem():DebugResetAllGuideNPC()
end

function SM_Common_FunctionalNPC:DebugStartTrackingTask(TaskID)
  self:GetGuideNPCSystem():DebugStartTrackingTask(TaskID)
end

function SM_Common_FunctionalNPC:DebugStopTrackingTask()
  self:GetGuideNPCSystem():DebugStopTrackingTask()
end

function SM_Common_FunctionalNPC:GetSequencePlayerNPCSystem()
  return self:GetSubModuleSystem("SequencePlayer")
end

function SM_Common_FunctionalNPC:SequencePlayerNPC_PlaySeq(InstanceID, SequenceIndex, FinishCallback)
  local System = self:GetSequencePlayerNPCSystem()
  if nil ~= System then
    return System:PlaySequence(InstanceID, SequenceIndex, FinishCallback)
  end
  return false
end

function SM_Common_FunctionalNPC:GetTaskNPCSystem()
  return self:GetSubModuleSystem("TaskNPC")
end

function SM_Common_FunctionalNPC:Debug_TaskNPC_SwitchShowDistance()
  local System = self:GetTaskNPCSystem()
  if nil ~= System then
    System:Debug_TaskNPC_SwitchShowDistance()
  end
end

function SM_Common_FunctionalNPC:Debug_TaskNPC_ShowDistanceToPoint(X, Y, Z)
  local System = self:GetTaskNPCSystem()
  if nil ~= System then
    System:Debug_TaskNPC_ShowDistanceToPoint(X, Y, Z)
  end
end

function SM_Common_FunctionalNPC:Debug_Print_AllTaskNPCInfo()
  local System = self:GetTaskNPCSystem()
  if nil ~= System then
    System:Debug_Print_AllTaskNPCInfo()
  end
end

function SM_Common_FunctionalNPC:RegisterTaskNPCAccept(luaobject, callback, ...)
  local System = self:GetTaskNPCSystem()
  if nil ~= System then
    return System:RegisterTaskNPCAccept(luaobject, callback, ...)
  end
end

function SM_Common_FunctionalNPC:UnRegisterTaskNPCAccept(BindID)
  local System = self:GetTaskNPCSystem()
  if nil ~= System then
    return System:UnRegisterTaskNPCAccept(BindID)
  end
end

function SM_Common_FunctionalNPC:HasCompanionNPC(InstanceID)
  local CompanionNPCSystem = self:GetSubModuleSystem("CompanionNPCSystem")
  return CompanionNPCSystem:GetCompanionNPCInstance(InstanceID) ~= nil
end

function SM_Common_FunctionalNPC:StartCompanion(InstanceID)
  local CompanionNPCSystem = self:GetSubModuleSystem("CompanionNPCSystem")
  CompanionNPCSystem:StartCompanion(InstanceID)
end

function SM_Common_FunctionalNPC:StopCompanion(InstanceID)
  local CompanionNPCSystem = self:GetSubModuleSystem("CompanionNPCSystem")
  CompanionNPCSystem:StopCompanion(InstanceID)
end

function SM_Common_FunctionalNPC:RegisterArriveCompanionPoint(luaObject, luaCallback)
  local CompanionNPCSystem = self:GetSubModuleSystem("CompanionNPCSystem")
  return CompanionNPCSystem:RegisterOnPointReached(luaObject, luaCallback)
end

function SM_Common_FunctionalNPC:UnregisterArriveCompanionPoint(handle)
  local CompanionNPCSystem = self:GetSubModuleSystem("CompanionNPCSystem")
  CompanionNPCSystem:UnRegisterOnPointReached(handle)
end

function SM_Common_FunctionalNPC:RegisterFinishCompanionSpline(luaObject, luaCallback)
  local CompanionNPCSystem = self:GetSubModuleSystem("CompanionNPCSystem")
  return CompanionNPCSystem:RegisterOnPointFinished(luaObject, luaCallback)
end

function SM_Common_FunctionalNPC:UnregisterFinishCompanionSpline(handle)
  local CompanionNPCSystem = self:GetSubModuleSystem("CompanionNPCSystem")
  CompanionNPCSystem:UnRegisterOnPointFinished(handle)
end

function SM_Common_FunctionalNPC:IsDungeonClusterLoaded(DungeonID)
  return self.SubSystems.WorldDungeonNPC:IsDungeonClusterLoaded(DungeonID)
end

function SM_Common_FunctionalNPC:GetPlotInteractingEntityIDByTemplateID(templateID)
  local interactingEntityID = self.SubSystems.FunctionalNPC:GetPlotInteractingEntityIDByTemplateID(templateID)
  return interactingEntityID
end

function SM_Common_FunctionalNPC:GetObservePlotDataByPlotInstanceID(PlotInstanceID)
  local FuncNpcCommonFunctionSystem = self.SubSystems.FuncNpcCommonFunctionSystem
  for NPCInstanceID, NPCInstance in pairs(FuncNpcCommonFunctionSystem.PlotNPCList) do
    if NPCInstance.InteractingObjectHandle then
      local StateFlowItem = NPCInstance.InteractingObjectHandle.StateFlowItem
      if StateFlowItem.InteractingObjectActor and StateFlowItem.InteractingObjectActor.PlotActorInstanceID == PlotInstanceID and FuncNpcCommonFunctionSystem.CurAllInstance[NPCInstanceID] and FuncNpcCommonFunctionSystem.CurAllInstance[NPCInstanceID].ObservePlot then
        return FuncNpcCommonFunctionSystem.CurAllInstance[NPCInstanceID].ObservePlot[StateFlowItem.InteractingState]
      end
    end
  end
  return nil
end

function SM_Common_FunctionalNPC:GetPlotInteractingEntityIDByInstanceID(instanceID)
  local interactingEntityID, npcType = self.SubSystems.FunctionalNPC:GetPlotInteractingEntityIDByInstanceID(instanceID)
  return interactingEntityID, npcType
end

function SM_Common_FunctionalNPC:GetPlotInstanceIDByNPCInstanceID(NPCInstanceID)
  local FuncNpcCommonFunctionSystem = self.SubSystems.FuncNpcCommonFunctionSystem
  local NPCInstance = FuncNpcCommonFunctionSystem and FuncNpcCommonFunctionSystem.PlotNPCList and FuncNpcCommonFunctionSystem.PlotNPCList[NPCInstanceID]
  local StateFlowItem = NPCInstance and NPCInstance.InteractingObjectHandle and NPCInstance.InteractingObjectHandle.StateFlowItem
  local InteractingObjectActor = StateFlowItem and StateFlowItem.InteractingObjectActor
  return InteractingObjectActor and InteractingObjectActor.PlotActorInstanceID or 0
end

function SM_Common_FunctionalNPC:GetScenarioIDByDungeonID(DungeonID)
  return self.SubSystems.WorldDungeonNPC:GetScenarioIDByDungeonID(DungeonID)
end

function SM_Common_FunctionalNPC:ReportGlobalEvent_InteractiveNpc(InteractingObjectID)
  return self.SubSystems.FuncNpcCommonFunctionSystem:ReportGlobalEvent_InteractiveNpc(InteractingObjectID)
end

function SM_Common_FunctionalNPC:GetFunctionalNPCIconInfoByNPCInstanceID(NPCID)
  return self.SubSystems.FuncNpcInfoSystem:GetFunctionalNPCIconInfoByNPCInstanceID(NPCID)
end

function SM_Common_FunctionalNPC:GetFunctionalNPCTrackIconInfoByNPCInstanceID(NPCID)
  return self.SubSystems.FuncNpcInfoSystem:GetFunctionalNPCTrackIconInfoByNPCInstanceID(NPCID)
end

function SM_Common_FunctionalNPC:GetFunctionalNPCDebugSystem()
  return self:GetSubModuleSystem("FunctionalNPCDebugSystem")
end

function SM_Common_FunctionalNPC:SetNPCState(NPCInstanceID, TargetState)
  self.SubSystems.FunctionalNPC:SetNPCState(NPCInstanceID, TargetState)
end

function SM_Common_FunctionalNPC:GM_FunctionalNPC_Create(ID)
  local System = self:GetFunctionalNPCDebugSystem()
  if nil == System then
    return
  end
  System:GM_Create_NPC(ID)
end

function SM_Common_FunctionalNPC:GM_FunctionalNPC_Unload()
  local System = self:GetFunctionalNPCDebugSystem()
  if nil == System then
    return
  end
  System:GM_Unload_NPC()
end

function SM_Common_FunctionalNPC:GM_InteractableObject_Create(ID)
  local System = self:GetFunctionalNPCDebugSystem()
  if nil == System then
    return
  end
  System:GM_Create_InteractableObject(ID)
end

function SM_Common_FunctionalNPC:GM_InteractableObject_Unload(ObjectInstanceID)
  local System = self:GetFunctionalNPCDebugSystem()
  if nil == System then
    return
  end
  System:GM_Unload_Object(ObjectInstanceID)
end

function SM_Common_FunctionalNPC:GM_InteractableObject_TestFunc()
  local System = self:GetFunctionalNPCDebugSystem()
  if nil == System then
    return
  end
  System:GM_TestFunc_Object()
end

return SM_Common_FunctionalNPC
