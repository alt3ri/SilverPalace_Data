local s_CSM_FNPC_FuncNpcCommonFunctionSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_FNPC_FuncNpcCommonFunctionSystem:OnConstruct()
  self.CurAllInstance = {}
  self.FunctionTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_FuncNpcCommonFunctionTable)
  self.FunctionalNPCInfoTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_FunctionalNPCInfo)
  self.NPCHaveBarrierAtTop = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_NPCHaveBarrierAtTop)
  self.NPCRunAwayBeforeBattle = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_NPCRunAwayBeforeBattle)
  self.OnWorldStateChangeHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.RoleManagerCharacterChangedHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnRoleManagerCharacterChanged, self, self.RefreshLookAt)
  self.UpdateTime = 0.2
  self.DeltaTime = 0
  self.RunAwayNPCList = {}
  self.RunAwayElapsedTime = 0
  self.CurLookAtNPC = {}
  self.PlotNPCList = {}
  self.CoreTickHandle = nil
  self.InteractiveLookAtNPC = {}
  self.CommonFunctionData = {}
  self.InteractingObjectIDToInstanceID = {}
  self.TemplateExtraDataCache = {}
  self.DialogueByTemplateID = nil
end

function s_CSM_FNPC_FuncNpcCommonFunctionSystem:OnInitialize()
  self.NPCInfoSystem = self:GetSubModuleOtherSystem("FuncNpcInfoSystem")
  self.NPCDialogueBubbleSystem = self:GetSubModuleOtherSystem("NPCDialogueBubbleSystem")
  self.RoleManagerSubModule = self:GetOtherSubModule("RoleManager")
  self.InteractiveSystem = self:GetSubModuleOtherSystem("InteractiveSystem")
  self.InteractingObjectSubModule = self:GetOtherSubModule("InteractingObjectSubModule")
  if self.CoreTickHandle == nil then
    self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  end
  self:GetAllStaticNPCComonFunctionData()
  self.SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  if self.SystemStateObserver then
    self.ConversationNPCEnableHandle = self.SystemStateObserver:RegisterOnFunctionalStateChanged(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.ConversationNPC, self, self.OnConversationNPCStateChanged)
  end
  local FunctionalNPCCollisionSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPFunctionalNPCCollisionSystem.StaticClass())
  if FunctionalNPCCollisionSystem then
    FunctionalNPCCollisionSystem:InitConfig(self.SubModuleConfig.CollisionMaterialPath, self.SubModuleConfig.AsyncTraceType, self.SubModuleConfig.FunctionalNPCConfig.BeHitCD)
  else
    _SP.Logger.LogError(string.format("s_Common_NormalConversationNPC:OnConstruct FunctionalNPCCollisionSystem not found"))
  end
end

function s_CSM_FNPC_FuncNpcCommonFunctionSystem:GetAllStaticNPCComonFunctionData()
  local FunctionalNPCTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable)
  local AllTemplateTableData = {}
  for i, NPCData in pairs(FunctionalNPCTable) do
    if not AllTemplateTableData[NPCData.Type] and self.ParentSubModule.SubModuleConfig.FunctionalNPCTemplateTableName[NPCData.Type] then
      AllTemplateTableData[NPCData.Type] = _SP.DataManager:GetTable(self.ParentSubModule.SubModuleConfig.FunctionalNPCTemplateTableName[NPCData.Type])
    end
    if AllTemplateTableData[NPCData.Type] and AllTemplateTableData[NPCData.Type][NPCData.TemplateID] then
      self:SetExtraFunctionData(i, NPCData.Type, AllTemplateTableData[NPCData.Type][NPCData.TemplateID], NPCData)
    end
  end
end

function s_CSM_FNPC_FuncNpcCommonFunctionSystem:OnUnInitialize()
  self.CurAllInstance = nil
  self.FunctionTable = nil
  self.FunctionalNPCInfoTable = nil
  if self.OnWorldStateChangeHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateChangeHandle)
    self.OnWorldStateChangeHandle = nil
  end
  if self.RoleManagerCharacterChangedHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.RoleManagerCharacterChangedHandle)
    self.RoleManagerCharacterChangedHandle = nil
  end
  self.NPCInfoSystem = nil
  self.NPCDialogueBubbleSystem = nil
  self.RoleManagerSubModule = nil
  self.InteractiveSystem = nil
  self.PlotNPCList = nil
  self.CurLookAtNPC = nil
  self.InteractiveLookAtNPC = nil
  self.InteractingObjectSubModule = nil
  self.NPCHaveBarrierAtTop = nil
  self.NPCRunAwayBeforeBattle = nil
  self.CommonFunctionData = nil
  self.InteractingObjectIDToInstanceID = nil
  self.TemplateExtraDataCache = nil
  self.DialogueByTemplateID = nil
  self.RunAwayNPCList = nil
  self.RunAwayElapsedTime = nil
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  if self.ConversationNPCEnableHandle then
    self.SystemStateObserver:UnRegisterOnFunctionalStateChanged(self.ConversationNPCEnableHandle)
    self.ConversationNPCEnableHandle = nil
  end
end

function s_CSM_FNPC_FuncNpcCommonFunctionSystem:SetGlobalPause(bIsPause)
  self.bGlobalPaused = bIsPause
end

function s_CSM_FNPC_FuncNpcCommonFunctionSystem:OnCoreTick(DeltaTime)
  if next(self.RunAwayNPCList) ~= nil and nil ~= self.RunAwayElapsedTime then
    self.RunAwayElapsedTime = self.RunAwayElapsedTime + DeltaTime
    if self.RunAwayElapsedTime >= self.ParentSubModule.SubModuleConfig.FunctionalNPCConfig.RunAwayTime then
      for ID, RunAwayData in pairs(self.RunAwayNPCList) do
        if not RunAwayData.bRestored then
          self.InteractingObjectSubModule:PlotFadeIn(RunAwayData.InteractingObjectInstanceID)
          self:ToggleHide(ID, true)
          RunAwayData.bRestored = true
        end
      end
      self.RunAwayElapsedTime = nil
    end
  end
  if self.bGlobalPaused then
    return
  end
  self.DeltaTime = self.DeltaTime + DeltaTime
  if self.DeltaTime >= self.UpdateTime then
    self.DeltaTime = 0
    for ID, NPCInstance in pairs(self.PlotNPCList) do
      local FuncData = self.CurAllInstance[ID] and self.CurAllInstance[ID].FunctionData
      if true ~= self.CurLookAtNPC[ID] and FuncData and 1 ~= FuncData.LookAtState and -1 ~= FuncData.LookAtState then
        self:ToggleLookAt(NPCInstance, true)
      end
    end
    for ID, _ in pairs(self.CurLookAtNPC) do
      if self.PlotNPCList[ID] and not self.InteractiveLookAtNPC[ID] then
        self:ToggleLookAt(self.PlotNPCList[ID], false)
      end
    end
    self:UpdateInteractiveLookAt()
  end
end

function s_CSM_FNPC_FuncNpcCommonFunctionSystem:ToggleLookAt(NPCInstance, bEnterLookAt)
  if not NPCInstance or not NPCInstance.InteractingObjectHandle then
    return
  end
  local StateFlowItem = NPCInstance.InteractingObjectHandle.StateFlowItem
  if not StateFlowItem or not StateFlowItem.InteractingObjectActor then
    return
  end
  local InteractActor = StateFlowItem.InteractingObjectActor
  local Dis = InteractActor:GetActorDistanceToPlayer()
  local Angle = InteractActor:GetAngleFromActorFrontToPlayer()
  Angle = math.abs(Angle)
  if bEnterLookAt then
    if Dis < self.ParentSubModule.SubModuleConfig.FunctionalNPCConfig.StartLookAtDis and Angle <= self.ParentSubModule.SubModuleConfig.FunctionalNPCConfig.StartLookAtAngle / 2 then
      InteractActor:SetLookAtTargetActor(self.ParentSubModule.SubModuleConfig.FunctionalNPCConfig.NPCLookAtSocketName)
      self.CurLookAtNPC[NPCInstance.ID] = true
    end
  else
    if not self.PlotNPCList[NPCInstance.ID] then
      return
    end
    local PlotNPC = self.PlotNPCList[NPCInstance.ID]
    if not PlotNPC.InteractingObjectHandle or not PlotNPC.InteractingObjectHandle.StateFlowItem then
      return
    end
    local PlotInteractActor = PlotNPC.InteractingObjectHandle.StateFlowItem.InteractingObjectActor
    if not PlotInteractActor then
      return
    end
    if Dis > self.ParentSubModule.SubModuleConfig.FunctionalNPCConfig.StartLookAtDis or Angle > self.ParentSubModule.SubModuleConfig.FunctionalNPCConfig.EndLookAtAngle / 2 then
      PlotInteractActor:ResetLookAt(false)
      self.CurLookAtNPC[NPCInstance.ID] = nil
    end
  end
end

function s_CSM_FNPC_FuncNpcCommonFunctionSystem:RefreshLookAt()
  for NPCInstanceID, _ in pairs(self.CurLookAtNPC) do
    local NPCInstance = self.PlotNPCList[NPCInstanceID]
    local StateFlowItem = NPCInstance and NPCInstance.InteractingObjectHandle and NPCInstance.InteractingObjectHandle.StateFlowItem
    local InteractActor = StateFlowItem and StateFlowItem.InteractingObjectActor
    if InteractActor then
      InteractActor:SetLookAtTargetActor(self.ParentSubModule.SubModuleConfig.FunctionalNPCConfig.NPCLookAtSocketName)
    end
  end
end

function s_CSM_FNPC_FuncNpcCommonFunctionSystem:NPCInstanceCreate(NPCInstance)
  if not NPCInstance then
    return
  end
  if not self.CommonFunctionData[NPCInstance.ID] then
    return
  end
  self.CurAllInstance[NPCInstance.ID] = {}
  self.CurAllInstance[NPCInstance.ID].Instance = NPCInstance
  self.CurAllInstance[NPCInstance.ID].Function = {}
  self.CurAllInstance[NPCInstance.ID].FunctionData = self.CommonFunctionData[NPCInstance.ID]
  self:InitFunction(NPCInstance, self.CurAllInstance[NPCInstance.ID].FunctionData)
  self.CurAllInstance[NPCInstance.ID].bWaitingCreateInteractingObject = true
  self.CurAllInstance[NPCInstance.ID].bHide = false
  self.CurAllInstance[NPCInstance.ID].HideStates = {}
  if self.CurAllInstance[NPCInstance.ID].FunctionData.HideStates and #self.CurAllInstance[NPCInstance.ID].FunctionData.HideStates > 0 then
    for _, value in pairs(self.CurAllInstance[NPCInstance.ID].FunctionData.HideStates) do
      if value == UE.EWorldState.EWS_PostFight or value == UE.EWorldState.EWS_Fight or value == UE.EWorldState.EWS_PreFight then
        self.CurAllInstance[NPCInstance.ID].HideAtFightState = true
      end
      self.CurAllInstance[NPCInstance.ID].HideStates[value] = true
    end
  end
  if not NPCInstance.InteractingObjectLoadHandle then
    return
  end
  if self.CurAllInstance[NPCInstance.ID].FunctionData.FaceToPlayer and self.CurAllInstance[NPCInstance.ID].FunctionData.FaceToPlayer > 0 then
    NPCInstance.InteractingObjectLoadHandle:SetPlotFaceToPlayer()
  end
end

function s_CSM_FNPC_FuncNpcCommonFunctionSystem:InitFunction(NPCInstance, Data)
  if not NPCInstance then
    return
  end
  local InstanceData = self.CurAllInstance[NPCInstance.ID]
  local FuncData = InstanceData.FunctionData
  InstanceData.ObservePlot = {}
  InstanceData.ObservePlotDefault = {SubRegionID = -1, AvatarGroupID = -1}
  for GroupIndex = 1, 4 do
    local TargetState = FuncData["TargetState" .. GroupIndex]
    local FunctionType = FuncData["FunctionType" .. GroupIndex]
    if nil ~= TargetState and TargetState >= 0 and FunctionType and FunctionType > 0 then
      InstanceData.Function[TargetState] = {
        Type = FunctionType,
        Param1 = FuncData["Param" .. GroupIndex .. "1"],
        Param2 = FuncData["Param" .. GroupIndex .. "2"]
      }
    end
    local AvatarGroupID = FuncData["AvatarGroupID" .. GroupIndex]
    local SubRegionDataID = FuncData["SubRegionDataID" .. GroupIndex]
    if TargetState and AvatarGroupID and SubRegionDataID then
      InstanceData.ObservePlot[TargetState] = {AvatarGroupID = AvatarGroupID, SubRegionDataID = SubRegionDataID}
    end
  end
  local InteractiveSystem = self.ParentSubModule.SubSystems.InteractiveSystem
  if InteractiveSystem then
    for k, v in pairs(self.CurAllInstance[NPCInstance.ID].Function) do
      InteractiveSystem:InvokePreloadInteractive(v.Type, v.Param1, v.Param2)
    end
  end
end

function s_CSM_FNPC_FuncNpcCommonFunctionSystem:NPCInteractiveObjectCreate(NPCInstance)
  if not (NPCInstance and self.CurAllInstance[NPCInstance.ID]) or not self.CurAllInstance[NPCInstance.ID].Instance then
    return
  end
  if NPCInstance and NPCInstance.InteractingObjectHandle and NPCInstance.InteractingObjectHandle.StateFlowItem and NPCInstance.InteractingObjectHandle.StateFlowItem.InteractingObjectActor then
    local InteractingObjectActor = NPCInstance.InteractingObjectHandle.StateFlowItem.InteractingObjectActor
    if InteractingObjectActor:IsA(UE.AInteractingPlotActor.StaticClass()) then
      self.PlotNPCList[NPCInstance.ID] = NPCInstance
      if self.InteractingObjectSubModule then
        local ObserveInfo = self.InteractingObjectSubModule:GetObserveInfo(NPCInstance.InteractingObjectHandle.InteractingObjectInstanceID)
        if ObserveInfo then
          self.CurAllInstance[NPCInstance.ID].ObservePlotDefault.SubRegionID = ObserveInfo.SubRegionID
          self.CurAllInstance[NPCInstance.ID].ObservePlotDefault.AvatarGroupID = ObserveInfo.AvatarGroupID
        end
      end
    end
  end
  self.InteractingObjectIDToInstanceID[NPCInstance.InteractingObjectHandle.InteractingObjectInstanceID] = NPCInstance.ID
  self:AddCollision(NPCInstance)
  self.CurAllInstance[NPCInstance.ID].bWaitingCreateInteractingObject = nil
  self.NPCInfoSystem:ShowNPCInfoUI(NPCInstance)
  self:ToggleDialogueBubble(NPCInstance, false)
  local CurWorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  if self.CurAllInstance[NPCInstance.ID].HideStates[CurWorldState] and CurWorldState ~= UE.EWorldState.EWS_Dialogue then
    self:ToggleHide(NPCInstance.ID, true)
  end
  if self.bHideNPCByDialogue == true and self.CurAllInstance[NPCInstance.ID].HideStates[UE.EWorldState.EWS_Dialogue] then
    _SP.Logger.Log(string.format("s_CSM_FNPC_FuncNpcCommonFunctionSystem bHideNPCByDialogue  %d", NPCInstance.ID))
    self:ToggleHide(NPCInstance.ID, true)
  end
  if self.InteractingObjectSubModule then
    local HaveBarrierAtTopData = self.NPCHaveBarrierAtTop and self.NPCHaveBarrierAtTop[NPCInstance.ID]
    if HaveBarrierAtTopData then
      _SP.Logger.Log(string.format("s_CSM_FNPC_FuncNpcCommonFunctionSystem:SetRainyWetness, id = %d", NPCInstance.ID))
      self.InteractingObjectSubModule:SetRainyWetness(NPCInstance.InteractingObjectHandle.InteractingObjectInstanceID, false)
    end
  end
end

function s_CSM_FNPC_FuncNpcCommonFunctionSystem:ToggleDialogueBubble(NPCInstance, bHide)
  local FuncData = self.CurAllInstance[NPCInstance.ID] and self.CurAllInstance[NPCInstance.ID].FunctionData
  if not (FuncData and FuncData.DialogueContentID) or #FuncData.DialogueContentID <= 0 then
    return
  end
  if self.NPCDialogueBubbleSystem and NPCInstance.InteractingObjectHandle then
    if not bHide then
      local CurState = NPCInstance.InteractingObjectHandle:GetCurrentInteractingObjectState() or nil
      self.NPCDialogueBubbleSystem:RegisterBubble(NPCInstance.ID, NPCInstance.InteractingObjectHandle.InteractingObjectInstanceID, NPCInstance.InstanceData.Position, FuncData, CurState)
    else
      self.NPCDialogueBubbleSystem:UnRegisterBubble(NPCInstance.InteractingObjectHandle.InteractingObjectInstanceID)
    end
  else
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_FuncNpcCommonFunctionSystem:ToggleDialogueBubble, missing bubble system or interacting object handle, NPCID=%s, bHide=%s, HasBubbleSystem=%s, HasHandle=%s", tostring(NPCInstance and NPCInstance.ID), tostring(bHide), tostring(self.NPCDialogueBubbleSystem ~= nil), tostring(NPCInstance and NPCInstance.InteractingObjectHandle ~= nil)))
  end
end

function s_CSM_FNPC_FuncNpcCommonFunctionSystem:AddCollision(NPCInstance)
  local FuncData = self.CurAllInstance[NPCInstance.ID] and self.CurAllInstance[NPCInstance.ID].FunctionData
  if not (FuncData and FuncData.CollisionHeight) or not FuncData.CollisionRadius then
    return
  end
  if FuncData.CollisionHeight <= 0 or FuncData.CollisionRadius <= 0 then
    return
  end
  local FunctionalNPCCollisionSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPFunctionalNPCCollisionSystem.StaticClass())
  if nil == FunctionalNPCCollisionSystem then
    _SP.Logger.LogWarn("s_CSM_FNPC_FuncNpcCommonFunctionSystem:AddCollision not found")
    return
  end
  FunctionalNPCCollisionSystem:AddCollision(NPCInstance.InteractingObjectHandle.InteractingObjectInstanceID, FuncData.CollisionHeight, FuncData.CollisionRadius)
end

function s_CSM_FNPC_FuncNpcCommonFunctionSystem:NPCInteractiveObjectDestroy(InstanceID)
  if self.CurAllInstance[InstanceID] then
    local Instance = self.CurAllInstance[InstanceID].Instance
    if Instance then
      self:ToggleDialogueBubble(Instance, true)
    end
    if self.NPCInfoSystem then
      self.NPCInfoSystem:DestroyNPCInfoUI(InstanceID)
    end
    local InteractiveSystem = self.ParentSubModule.SubSystems.InteractiveSystem
    if InteractiveSystem then
      for k, v in pairs(self.CurAllInstance[InstanceID].Function) do
        InteractiveSystem:InvokeUnloadInteractive(v.Type, v.Param1, v.Param2)
      end
    end
    self.CurAllInstance[InstanceID].Instance = nil
    self.PlotNPCList[InstanceID] = nil
    self.CurLookAtNPC[InstanceID] = nil
    self.InteractiveLookAtNPC[InstanceID] = nil
  else
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_FuncNpcCommonFunctionSystem:NPCInteractiveObjectDestroy, CurAllInstance cant find id = %d", InstanceID))
  end
end

function s_CSM_FNPC_FuncNpcCommonFunctionSystem:CallFunction(CurState, NPCInstance)
  if not NPCInstance then
    return
  end
  if not self.CurAllInstance[NPCInstance.ID] then
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_FuncNpcCommonFunctionSystem:CallFunction, CurAllInstance cant find id = %d", NPCInstance.ID))
    return
  end
  if not self.CurAllInstance[NPCInstance.ID].Function[CurState] then
    return
  end
  local InteractiveSystem = self.ParentSubModule.SubSystems.InteractiveSystem
  InteractiveSystem:InvokeAndFinishInteractive(self.CurAllInstance[NPCInstance.ID].Function[CurState].Type, self.CurAllInstance[NPCInstance.ID].Function[CurState].Param1, self.CurAllInstance[NPCInstance.ID].Function[CurState].Param2, NPCInstance.InteractingObjectHandle.InteractingObjectInstanceID, NPCInstance.ID)
end

function s_CSM_FNPC_FuncNpcCommonFunctionSystem:OnInteractingObjectStateChange(NPCInstance, CurState)
  if nil == NPCInstance then
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_FuncNpcCommonFunctionSystem:OnInteractingObjectStateChange, NPCInstance is nil, CurState=%s", tostring(CurState)))
    return
  end
  if nil == NPCInstance.InteractingObjectHandle then
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_FuncNpcCommonFunctionSystem:OnInteractingObjectStateChange, InteractingObjectHandle is nil, NPCID=%s, CurState=%s", tostring(NPCInstance.ID), tostring(CurState)))
    return
  end
  self:CallFunction(CurState, NPCInstance)
  if self.CurAllInstance[NPCInstance.ID] and self.InteractingObjectSubModule then
    local ObservePlot
    if self.CurAllInstance[NPCInstance.ID].ObservePlot and self.CurAllInstance[NPCInstance.ID].ObservePlot[CurState] then
      ObservePlot = self.CurAllInstance[NPCInstance.ID].ObservePlot[CurState]
    else
      ObservePlot = self.CurAllInstance[NPCInstance.ID].ObservePlotDefault
    end
    self.InteractingObjectSubModule:SetObserveInfoOverride(NPCInstance.InteractingObjectHandle.InteractingObjectInstanceID, ObservePlot.SubRegionDataID, ObservePlot.AvatarGroupID)
  end
  if self.NPCDialogueBubbleSystem and NPCInstance.InteractingObjectHandle then
    self.NPCDialogueBubbleSystem:OnInteractingObjectStateChange(NPCInstance.InteractingObjectHandle.InteractingObjectInstanceID, CurState)
  else
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_FuncNpcCommonFunctionSystem:OnInteractingObjectStateChange, missing bubble system or interacting object handle, NPCID=%s, CurState=%s, HasBubbleSystem=%s, HasHandle=%s", tostring(NPCInstance.ID), tostring(CurState), tostring(nil ~= self.NPCDialogueBubbleSystem), tostring(nil ~= NPCInstance.InteractingObjectHandle)))
  end
end

function s_CSM_FNPC_FuncNpcCommonFunctionSystem:OnEnterWorldState(FromWorldState, ToWorldState)
  local FightState = {
    UE.EWorldState.EWS_PostFight,
    UE.EWorldState.EWS_Fight,
    UE.EWorldState.EWS_PreFight
  }
  local Fighting = false
  for _, WorldState in ipairs(FightState) do
    if _SP.WorldStateSystem:IsContainsTargetState(WorldState) then
      Fighting = true
      break
    end
  end
  if not Fighting and next(self.RunAwayNPCList) ~= nil then
    for ID, RunAwayData in pairs(self.RunAwayNPCList) do
      self.InteractingObjectSubModule:PlotFadeOut(RunAwayData.InteractingObjectInstanceID)
      local RestoreTransform = UE.FTransform(UE.FQuat(RunAwayData.RotationX, RunAwayData.RotationY, RunAwayData.RotationZ, RunAwayData.RotationW), UE.FVector(RunAwayData.PositionX, RunAwayData.PositionY, RunAwayData.PositionZ), UE.FVector(1, 1, 1))
      self.InteractingObjectSubModule:SetPlotActorTransform(RunAwayData.InteractingObjectInstanceID, RestoreTransform)
      self:ToggleHide(ID, false)
    end
    self.RunAwayNPCList = {}
    self.RunAwayElapsedTime = 0
  end
  if ToWorldState.EWS == UE.EWorldState.EWS_Dialogue then
    return
  end
  for ID, InstanceData in pairs(self.CurAllInstance) do
    if Fighting then
      if self.NPCRunAwayBeforeBattle and self.NPCRunAwayBeforeBattle[ID] then
        self:RunAwayBeforeBattle(ID)
      elseif InstanceData.HideAtFightState then
        self:ToggleHide(ID, true)
      end
    elseif InstanceData.bWaitingCreateInteractingObject ~= true then
      if InstanceData.HideStates[ToWorldState.EWS] then
        self:ToggleHide(ID, true)
      else
        self:ToggleHide(ID, false)
      end
    end
  end
end

function s_CSM_FNPC_FuncNpcCommonFunctionSystem:RunAwayBeforeBattle(NPCInstanceID)
  if self.RunAwayNPCList[NPCInstanceID] then
    return
  end
  local InstanceData = self.CurAllInstance[NPCInstanceID]
  if InstanceData.bWaitingCreateInteractingObject == true then
    return
  end
  local NPCInstance = InstanceData.Instance
  if not NPCInstance then
    return
  end
  local InteractingObjectHandle = NPCInstance.InteractingObjectHandle
  if nil == InteractingObjectHandle or nil == InteractingObjectHandle.StateFlowItem or nil == InteractingObjectHandle.StateFlowItem.InteractingObjectActor then
    return
  end
  local InteractingObjectInstanceID = InteractingObjectHandle.InteractingObjectInstanceID
  local InteractingObjectActor = InteractingObjectHandle.StateFlowItem.InteractingObjectActor
  local RunAwayTransform, bFoundValidLocation = InteractingObjectActor:GetValidLocation(1000, -180)
  if not bFoundValidLocation then
    self:ToggleHide(NPCInstanceID, true)
    return
  end
  local ObserveInfo = self.InteractingObjectSubModule:GetObserveInfo(InteractingObjectInstanceID)
  if nil == ObserveInfo then
    return
  end
  if nil == next(self.RunAwayNPCList) or nil == self.RunAwayElapsedTime then
    self.RunAwayElapsedTime = 0
  end
  local WorldTransform = ObserveInfo.WorldTransform
  local WorldTranslation = WorldTransform.Translation
  local WorldRotation = WorldTransform.Rotation
  self.RunAwayNPCList[NPCInstanceID] = {
    InteractingObjectInstanceID = InteractingObjectInstanceID,
    PositionX = WorldTranslation.X,
    PositionY = WorldTranslation.Y,
    PositionZ = WorldTranslation.Z,
    RotationX = WorldRotation.X,
    RotationY = WorldRotation.Y,
    RotationZ = WorldRotation.Z,
    RotationW = WorldRotation.W,
    bRestored = false
  }
  self.InteractingObjectSubModule:RunAway(InteractingObjectInstanceID, RunAwayTransform, self.ParentSubModule.SubModuleConfig.FunctionalNPCConfig.RunAwayTime)
end

function s_CSM_FNPC_FuncNpcCommonFunctionSystem:OnConversationNPCStateChanged(bDisable)
  self.bHideNPCByDialogue = bDisable
  local Fighting = false
  if not bDisable then
    local FightState = {
      UE.EWorldState.EWS_PostFight,
      UE.EWorldState.EWS_Fight,
      UE.EWorldState.EWS_PreFight
    }
    for _, WorldState in ipairs(FightState) do
      if _SP.WorldStateSystem:IsContainsTargetState(WorldState) then
        Fighting = true
        break
      end
    end
  end
  for ID, InstanceData in pairs(self.CurAllInstance) do
    if InstanceData.bWaitingCreateInteractingObject ~= true then
      local bHasDialogueHideState = InstanceData.HideStates[UE.EWorldState.EWS_Dialogue]
      if bHasDialogueHideState then
        if bDisable then
          self:ToggleHide(ID, true, true)
        else
          local CurState = _SP.WorldStateSystem:GetCurrentWorldState()
          local bHide = CurState ~= UE.EWorldState.EWS_Dialogue and InstanceData.HideStates[CurState]
          if Fighting then
            bHide = true
          end
          self:ToggleHide(ID, bHide, true)
        end
      end
    end
  end
end

function s_CSM_FNPC_FuncNpcCommonFunctionSystem:ToggleHide(NPCInstanceID, bHide, bOperateInteractingObject)
  if not self.CurAllInstance[NPCInstanceID] then
    return
  end
  if self.CurAllInstance[NPCInstanceID].bHide == bHide then
    return
  end
  if not self.CurAllInstance[NPCInstanceID].Instance or not self.CurAllInstance[NPCInstanceID].Instance:CheckCanToggleHide(bHide) then
    return
  end
  local NPCInstance = self.CurAllInstance[NPCInstanceID].Instance
  local InteractingObjectHandle = NPCInstance and NPCInstance.InteractingObjectHandle
  if NPCInstance and nil ~= InteractingObjectHandle and InteractingObjectHandle:IsInteractingObjectCreated() then
    self.CurAllInstance[NPCInstanceID].bHide = bHide
    NPCInstance.bHide = bHide
    if bHide then
      self.NPCInfoSystem:SetNPCIconOverride(NPCInstanceID, nil, true)
      self:ToggleDialogueBubble(NPCInstance, true)
    else
      self.NPCInfoSystem:RemoveNPCIconOverride(NPCInstanceID)
      self:ToggleDialogueBubble(NPCInstance, false)
    end
    if bHide then
      if nil == bOperateInteractingObject or not bOperateInteractingObject then
        InteractingObjectHandle:SetInteractingObjectDeActive()
      end
    else
      InteractingObjectHandle:SetInteractingObjectActive()
    end
    InteractingObjectHandle:SetHideInGame(bHide, true)
  else
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_FuncNpcCommonFunctionSystem:ToggleHide, interacting object not ready, NPCInstanceID=%s, bHide=%s, bOperateInteractingObject=%s, HasInstance=%s, HasHandle=%s, bCreated=%s", tostring(NPCInstanceID), tostring(bHide), tostring(bOperateInteractingObject), tostring(nil ~= NPCInstance), tostring(nil ~= InteractingObjectHandle), tostring(nil ~= InteractingObjectHandle and InteractingObjectHandle:IsInteractingObjectCreated())))
  end
end

function s_CSM_FNPC_FuncNpcCommonFunctionSystem:FindNPCInstanceByInteractingObjectID(InteractingObjectInstanceID)
  for ID, InstanceData in pairs(self.CurAllInstance) do
    if InstanceData.Instance and InstanceData.Instance.InteractingObjectHandle and InstanceData.Instance.InteractingObjectHandle.InteractingObjectInstanceID == InteractingObjectInstanceID then
      return InstanceData.Instance
    end
  end
  return nil
end

function s_CSM_FNPC_FuncNpcCommonFunctionSystem:UpdateInteractiveLookAt()
  if not self.InteractiveSystem then
    return
  end
  local bInInteractive = self.InteractiveSystem:InInteractive()
  local ActiveInstanceID = self.InteractiveSystem.ActiveBeInteractorInstanceID
  local toRemove = {}
  for npcID, NPCInstance in pairs(self.InteractiveLookAtNPC) do
    if self.CurLookAtNPC[npcID] then
      self:ToggleLookAt(NPCInstance, false)
    end
    if not self.CurLookAtNPC[npcID] then
      toRemove[npcID] = true
    end
  end
  for npcID in pairs(toRemove) do
    self.InteractiveLookAtNPC[npcID] = nil
  end
  if not bInInteractive or not ActiveInstanceID then
    return
  end
  local NPCInstance = self:FindNPCInstanceByInteractingObjectID(ActiveInstanceID)
  if not NPCInstance then
    return
  end
  local npcID = NPCInstance.ID
  if not self.PlotNPCList[npcID] then
    return
  end
  if not self.CurAllInstance[npcID] or not self.CurAllInstance[npcID].FunctionData then
    return
  end
  local FuncData = self.CurAllInstance[npcID].FunctionData
  if not FuncData or 1 ~= FuncData.LookAtState then
    return
  end
  if not self.InteractiveLookAtNPC[npcID] then
    self.InteractiveLookAtNPC[npcID] = NPCInstance
  end
  if not self.CurLookAtNPC[npcID] then
    self:ToggleLookAt(NPCInstance, true)
  end
end

function s_CSM_FNPC_FuncNpcCommonFunctionSystem:GetPreInteractiveFuncInfo(InteractingObjectInstanceID, FunctionName)
  if not self.CurAllInstance then
    return false
  end
  for ID, NPCInstanceData in pairs(self.CurAllInstance) do
    if NPCInstanceData.Instance and NPCInstanceData.Instance.InteractingObjectHandle and NPCInstanceData.Instance.InteractingObjectHandle.InteractingObjectInstanceID == InteractingObjectInstanceID then
      local FuncData = NPCInstanceData.FunctionData
      return FuncData and FuncData[FunctionName], NPCInstanceData.Instance.InteractingObjectHandle
    end
  end
  return false
end

function s_CSM_FNPC_FuncNpcCommonFunctionSystem:_GetDialogueByTemplateID(TemplateID)
  if self.DialogueByTemplateID == nil then
    self.DialogueByTemplateID = {}
    local Tbl = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_NormalConversationNPCDialogue)
    for _, v in pairs(Tbl) do
      self.DialogueByTemplateID[v.NPCTemplateID] = v
    end
    local Tbl_QD = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_NmConversationNPCDialogue_QD)
    for _, v in pairs(Tbl_QD) do
      self.DialogueByTemplateID[v.NPCTemplateID] = v
    end
  end
  return self.DialogueByTemplateID[TemplateID]
end

function s_CSM_FNPC_FuncNpcCommonFunctionSystem:_BuildTemplateExtraData(Type, Data)
  local TemplateCommonData = {}
  local NPCType = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType
  if Type == NPCType.NormalConversationNPC or Type == NPCType.CompanionNPC then
    _SP.DeepCopyTable(Data, TemplateCommonData)
    local DialogueRow = self:_GetDialogueByTemplateID(Data.ID)
    if DialogueRow then
      TemplateCommonData.DialogueContentID = DialogueRow.DialogueContentID
      TemplateCommonData.TargetState = DialogueRow.TargetState
      TemplateCommonData.PlayTime = DialogueRow.PlayTime
      TemplateCommonData.NextPlayTime = DialogueRow.NextPlayTime
      TemplateCommonData.ShowDis = DialogueRow.ShowDis
      TemplateCommonData.ShowZOffset = DialogueRow.ShowZOffset
    end
    TemplateCommonData._TemplateNPCInfoID = TemplateCommonData.NPCInfoID
    TemplateCommonData.NPCInfoID = nil
  elseif Type == NPCType.HorseRaceNPC then
    TemplateCommonData.NPCInfoID = {}
    if Data.LockInfoID then
      TemplateCommonData.NPCInfoID[#TemplateCommonData.NPCInfoID + 1] = Data.LockInfoID
    end
    if Data.UnLockInfoID then
      TemplateCommonData.NPCInfoID[#TemplateCommonData.NPCInfoID + 1] = Data.UnLockInfoID
    end
    TemplateCommonData.HideStates = Data.HideStates
    if Data.StateList then
      local IndexToFunc = {
        [1] = _SP.DataManager.DataEnumTypeConfig.NormalConversationFunctionType.OpenHorseRaceUI,
        [2] = _SP.DataManager.DataEnumTypeConfig.NormalConversationFunctionType.PlayScenario,
        [3] = _SP.DataManager.DataEnumTypeConfig.NormalConversationFunctionType.EndInteractive
      }
      for i, v in ipairs(Data.StateList) do
        if 2 == i then
          if Data.PlayScenarioID and Data.PlayScenarioID > 0 then
            TemplateCommonData["TargetState" .. i] = v
            TemplateCommonData["FunctionType" .. i] = IndexToFunc[i]
            TemplateCommonData["Param" .. i .. "1"] = {
              Data.PlayScenarioID
            }
          end
        else
          TemplateCommonData["TargetState" .. i] = v
          TemplateCommonData["FunctionType" .. i] = IndexToFunc[i]
          if 1 == i then
            TemplateCommonData["Param" .. i .. "1"] = {
              Data.RacingTrackID
            }
          else
            TemplateCommonData["Param" .. i .. "1"] = {0}
          end
        end
        TemplateCommonData["Param" .. i .. "2"] = {0}
      end
    end
  elseif Type == NPCType.WorldDungeonNPC then
    TemplateCommonData.NPCInfoID = {}
    if Data.LockInfoID then
      TemplateCommonData.NPCInfoID[#TemplateCommonData.NPCInfoID + 1] = Data.LockInfoID
    end
    if Data.UnLockInfoID then
      TemplateCommonData.NPCInfoID[#TemplateCommonData.NPCInfoID + 1] = Data.UnLockInfoID
    end
  elseif Type == NPCType.TeleportPoint then
    TemplateCommonData.NPCInfoID = {}
    if Data.LockInfoID then
      TemplateCommonData.NPCInfoID[#TemplateCommonData.NPCInfoID + 1] = Data.LockInfoID
    end
    if Data.UnLockInfoID then
      TemplateCommonData.NPCInfoID[#TemplateCommonData.NPCInfoID + 1] = Data.UnLockInfoID
    end
  elseif Type == NPCType.MailBox then
    _SP.DeepCopyTable(Data, TemplateCommonData)
    TemplateCommonData._TemplateNPCInfoID = TemplateCommonData.NPCInfoID
    TemplateCommonData.NPCInfoID = nil
  elseif Type == NPCType.TaskNPC and nil ~= Data then
    _SP.DeepCopyTable(Data, TemplateCommonData)
  end
  return TemplateCommonData
end

function s_CSM_FNPC_FuncNpcCommonFunctionSystem:SetExtraFunctionData(InstanceID, Type, Data, FunctionalNPCData)
  if self.CommonFunctionData[InstanceID] or not Data then
    return
  end
  local CacheByType = self.TemplateExtraDataCache[Type]
  if nil == CacheByType then
    CacheByType = {}
    self.TemplateExtraDataCache[Type] = CacheByType
  end
  local Template = CacheByType[Data.ID]
  if nil == Template then
    Template = self:_BuildTemplateExtraData(Type, Data)
    CacheByType[Data.ID] = Template
  end
  local TemplateCommonData = {}
  for k, v in pairs(Template) do
    TemplateCommonData[k] = v
  end
  TemplateCommonData.ID = InstanceID
  TemplateCommonData.Type = Type
  TemplateCommonData.TemplateID = Data.ID
  local NPCType = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType
  if Type == NPCType.NormalConversationNPC or Type == NPCType.CompanionNPC or Type == NPCType.MailBox then
    local TemplateTableInfoID = TemplateCommonData._TemplateNPCInfoID
    TemplateCommonData._TemplateNPCInfoID = nil
    local NPCInfoID = {}
    if FunctionalNPCData and FunctionalNPCData.NPCInfoID and FunctionalNPCData.NPCInfoID > 0 then
      NPCInfoID[#NPCInfoID + 1] = FunctionalNPCData.NPCInfoID
    end
    if TemplateTableInfoID then
      NPCInfoID[#NPCInfoID + 1] = TemplateTableInfoID
    end
    TemplateCommonData.NPCInfoID = NPCInfoID
  elseif type(TemplateCommonData.NPCInfoID) == "table" then
    local Shared = TemplateCommonData.NPCInfoID
    local Copy = {}
    for i = 1, #Shared do
      Copy[i] = Shared[i]
    end
    TemplateCommonData.NPCInfoID = Copy
  end
  local FunctionNPCData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable, InstanceID)
  if FunctionNPCData and FunctionNPCData.NPCInfoID and FunctionNPCData.NPCInfoID > 0 then
    if not TemplateCommonData.NPCInfoID then
      TemplateCommonData.NPCInfoID = {}
    end
    TemplateCommonData.NPCInfoID[#TemplateCommonData.NPCInfoID + 1] = FunctionNPCData.NPCInfoID
  end
  self:GetFinalFunctionData(TemplateCommonData)
end

function s_CSM_FNPC_FuncNpcCommonFunctionSystem:GetFinalFunctionData(TemplateCommonFuncData)
  if not TemplateCommonFuncData then
    return
  end
  self.CommonFunctionData[TemplateCommonFuncData.ID] = TemplateCommonFuncData
  local StaticData = self.FunctionTable[TemplateCommonFuncData.ID]
  if not StaticData then
    return
  end
  if StaticData then
    for k, v in pairs(StaticData) do
      self.CommonFunctionData[TemplateCommonFuncData.ID][k] = v
    end
  end
end

function s_CSM_FNPC_FuncNpcCommonFunctionSystem:GetTemplateIDByInteractingObjectID(InteractingObjectID)
  if self.InteractingObjectIDToInstanceID[InteractingObjectID] and self.CurAllInstance[self.InteractingObjectIDToInstanceID[InteractingObjectID]] and self.CurAllInstance[self.InteractingObjectIDToInstanceID[InteractingObjectID]].FunctionData then
    return self.CurAllInstance[self.InteractingObjectIDToInstanceID[InteractingObjectID]].FunctionData.TemplateID
  end
  return 0
end

function s_CSM_FNPC_FuncNpcCommonFunctionSystem:ReportGlobalEvent_InteractiveNpc(InteractingObjectID)
  if not self.ReportInfoList_InteractiveNpc then
    self.ReportInfoList_InteractiveNpc = {}
    local t = _SP.ReporterUtil:GetReportRowByEventType(_SP.DataManager.DataEnumTypeConfig.GlobalEventSub.GES_TalkConversationNpcCount)
    for _, v in pairs(t) do
      if v.Args ~= nil and v.Args[1] ~= nil then
        self.ReportInfoList_InteractiveNpc[tonumber(v.Args[1])] = v
      end
    end
  end
  local TemplateID = self:GetTemplateIDByInteractingObjectID(InteractingObjectID)
  if self.ReportInfoList_InteractiveNpc[TemplateID] then
    _SP.ReporterUtil:ReportEvent(self.ReportInfoList_InteractiveNpc[TemplateID].SubType, self.ReportInfoList_InteractiveNpc[TemplateID].Args)
  end
end

return s_CSM_FNPC_FuncNpcCommonFunctionSystem
