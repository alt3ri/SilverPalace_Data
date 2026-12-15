local s_CSM_ObserveboardInfoSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_ObserveboardInfoSystem:OnConstruct()
  _SP.Logger.Log(string.format("s_CSM_ObserveboardInfoSystem:OnInitialize"))
  self.FunctionalNPCType = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.Observeboard
  self.ParentSubModule.SubModuleConfig.FunctionalNPCTemplateTableName[self.FunctionalNPCType] = _SP.DataManager.DBConfig.TableType.C_ObserveboardTable
  self.FunctionalNPCSystem = self.ParentSubModule.SubSystems.FunctionalNPC
  self.SystemNameIndex = UE.ESPLESystemType.WorldRegionEditMode
  self.ObserveboardList = {}
  self.ObserveboardTickList = {}
  self.ObserveboardStateTb = {}
  self.AllObserveboardPosTable = {}
  self.AllObserveboardTypeTable = {}
  self.TemplateDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ObserveboardTable)
  self.FunctionalNPCTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable)
  self:ParseTables()
  self.OnNotifyObserveboardSurveyStateChangedEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.ObserveboardInstanceTemplate = require(self.ParentSubModule.SubModuleConfig.ObserveboardInstanceLuaTablePath)
  self.ObjectPool = {}
  self:CreateObjectPool()
end

function s_CSM_ObserveboardInfoSystem:OnInitialize()
  self.WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if self.WorldRegionModule == nil then
    _SP.Logger.LogError("WorldRegionModule is nil")
    return
  end
  self.UrbanMemory = self:GetOtherSubModule("UrbanMemory")
  if nil == self.UrbanMemory then
    return
  end
  self.OnFunctionalNPCStateChangeHandle = self.ParentSubModule:RegisterFunctionalNPCStateChange(self.FunctionalNPCType, self, self.OnObserveboardStateChange)
  self.OnWorldStateChangeHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateChange)
  self.CollectionStateUpdateHandle = self.UrbanMemory:Register_Delegate_ObserveCollection_Update(self, self.OnCollectionStateUpdate)
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  if self.SystemStateObserver then
    self.SystemStateObserverHandle = self.SystemStateObserver:RegisterOnFunctionalStateChanged(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.Billboard, self, self.OnStateObserverChanged)
  end
  self.MapModule = self.ParentSubModule:GetOtherSubModule("MapSubModule")
  self.MapSystem = self.MapModule.SubSystems.Map
end

function s_CSM_ObserveboardInfoSystem:OnUnInitialize()
  self.ObjectPool = nil
  local MapModule = self.ParentSubModule:GetOtherSubModule("MapSubModule")
  if MapModule and self.MapSetTagBindID then
    MapModule:UnRegisterSystemSetTagNotify(self.SystemNameIndex, self.MapSetTagBindID)
    self.MapSetTagBindID = nil
  end
  if nil ~= self.CollectionStateUpdateHandle and nil ~= self.UrbanMemory then
    self.UrbanMemory:UnRegister_Delegate_ObserveCollection_Update(self.CollectionStateUpdateHandle)
  end
  if nil ~= self.ParentSubModule and nil ~= self.OnFunctionalNPCStateChangeHandle then
    self.ParentSubModule:UnregisterFunctionalNPCStateChange(self.FunctionalNPCType, self.OnFunctionalNPCStateChangeHandle)
    self.OnFunctionalNPCStateChangeHandle = nil
  end
  if nil ~= self.OnDoCullingCheckHandle and self.FunctionalNPCSystem.DoCullingCheckNotify then
    self.FunctionalNPCSystem.DoCullingCheckNotify:UnRegister(self.OnDoCullingCheckHandle)
  end
  self.OnDoCullingCheckHandle = nil
  if nil ~= self.OnWorldStateChangeHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateChangeHandle)
  end
  self.OnWorldStateChangeHandle = nil
  if nil ~= self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
  end
  self.OnCoreTickHandle = nil
  if nil ~= self.SystemStateObserverHandle then
    self.SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
    self.SystemStateObserver:UnRegisterOnFunctionalStateChanged(self.SystemStateObserverHandle)
    self.SystemStateObserverHandle = nil
  end
end

function s_CSM_ObserveboardInfoSystem:CreateObjectPool()
  for i = 1, self.ParentSubModule.SubModuleConfig.ObserveboardPoolSize do
    local Object = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.ObserveboardInstanceLuaTablePath).New()
    table.insert(self.ObjectPool, Object)
  end
end

function s_CSM_ObserveboardInfoSystem:GetLuaObjectFromPool()
  if #self.ObjectPool > 0 then
    return table.remove(self.ObjectPool)
  else
    return _SP.MakeClass(self.ParentSubModule.SubModuleConfig.ObserveboardInstanceLuaTablePath).New()
  end
end

function s_CSM_ObserveboardInfoSystem:ReturnLuaObjectToPool(Object)
  self.ObjectPool[#self.ObjectPool + 1] = Object
end

function s_CSM_ObserveboardInfoSystem:SetGlobalPause(bIsPause)
  self.bGlobalPaused = bIsPause
end

function s_CSM_ObserveboardInfoSystem:OnCoreTick(DeltaTime)
  if self.bGlobalPaused then
    return
  end
  local key, ObserveboardInstance = next(self.ObserveboardTickList)
  if nil ~= key and nil ~= ObserveboardInstance then
    ObserveboardInstance:RefreshWidgetShow()
    self.ObserveboardTickList[key] = nil
  end
end

function s_CSM_ObserveboardInfoSystem:OnWorldStateChange(FromWorldState, ToWorldState)
  if ToWorldState.EWS == UE.EWorldState.EWS_Fight then
    self:SetAllObserveboardDisable(self.ObserveboardInstanceTemplate.EDisableReason.InBattle, true)
  elseif FromWorldState.EWS == UE.EWorldState.EWS_Fight then
    self:SetAllObserveboardDisable(self.ObserveboardInstanceTemplate.EDisableReason.InBattle, false)
  end
end

function s_CSM_ObserveboardInfoSystem:OnStateObserverChanged(bDisable)
  self:SetAllObserveboardDisable(self.ObserveboardInstanceTemplate.EDisableReason.SystemControl, bDisable)
end

function s_CSM_ObserveboardInfoSystem:OnCollectionStateUpdate()
  self.ObserveboardStateTb = self.UrbanMemory:GetAllObserveCollectionsState() or {}
  self:UpdateAllInstancesInvisableStates()
  self:SetAllInstanceMapTags()
end

function s_CSM_ObserveboardInfoSystem:SetAllObserveboardDisable(InReason, bInDisable)
  for _, ObserveboardInstance in pairs(self.ObserveboardList) do
    ObserveboardInstance:SetDisableShowReason(InReason, bInDisable)
  end
end

function s_CSM_ObserveboardInfoSystem:GetShouldSetMapTag(TemplateID)
  if self.AllObserveboardTypeTable[TemplateID] ~= _SP.DataManager.DataEnumTypeConfig.ObserveCollectionType.WithoutCondition and (self.ObserveboardStateTb[TemplateID] == self.UrbanMemory.SubModuleConfig.ObserveCollectionWatchState.NotReach_NotObserve or self.ObserveboardStateTb[TemplateID] == nil) then
    return false
  end
  if self.ObserveboardStateTb[TemplateID] == self.UrbanMemory.SubModuleConfig.ObserveCollectionWatchState.Reach_Observe then
    return false
  end
  return true
end

function s_CSM_ObserveboardInfoSystem:OnObserveboardStateChange(InstanceState, NPCData, Callback)
  local id = NPCData.ID
  local SwitchState = UE.ESPLEInstancesState
  if InstanceState == SwitchState.Load then
    if self.ObserveboardList[id] == nil then
      self.ObserveboardList[id] = self:SpawnObserveboardInstance(NPCData)
      if self:GetShouldSetMapTag(self.ObserveboardList[id]:GetTemplateID()) == true then
        local MapModule = self.ParentSubModule:GetOtherSubModule("MapSubModule")
        if nil ~= MapModule then
          MapModule:CallSetTagDelegate(self.SystemNameIndex, {id})
        end
      end
    end
  elseif InstanceState == SwitchState.Active then
    if self.ObserveboardList[id] ~= nil then
      self.ObserveboardList[id]:Activate()
    else
      _SP.Logger.LogWarn(string.format("s_CSM_ObserveboardInfoSystem:OnObserveboardStateChange, Active failed, NPC ID=%d, not found templateID=%d", NPCData.ID, NPCData.TemplateID))
    end
  elseif InstanceState == SwitchState.Deactive then
    if self.ObserveboardList[id] ~= nil then
      self.ObserveboardList[id]:Deactivate()
    else
      _SP.Logger.LogWarn(string.format("s_CSM_ObserveboardInfoSystem:OnObserveboardStateChange, Deactive failed, NPC ID=%d, not found templateID=%d", NPCData.ID, NPCData.TemplateID))
    end
  elseif InstanceState == SwitchState.Unload and self.ObserveboardList[id] ~= nil then
    self:RemoveMapTagNotify(self.ObserveboardList[id])
    self.ObserveboardList[id]:Destroy()
    self:ReturnLuaObjectToPool(self.ObserveboardList[id])
    self.ObserveboardList[id] = nil
  end
end

function s_CSM_ObserveboardInfoSystem:RemoveMapTagNotify(Instance)
  local MapModule = self:GetOtherSubModule("MapSubModule")
  if nil == MapModule then
    _SP.Logger.LogError(string.format("s_CSM_ObserveboardInfoSystem:RemoveMapTagNotify, MapModule is nil, Instance=%s", tostring(Instance)))
    return
  end
  local WorldID = self.WorldRegionModule:GetCurrentWorldID()
  self.MapSystem:RemoveTagData(WorldID, _SP.DataManager.DataEnumTypeConfig.MapTagType.UrbanMemory, Instance:GetInstanceID())
end

function s_CSM_ObserveboardInfoSystem:SpawnObserveboardInstance(InstanceData)
  local TemplateID = InstanceData.TemplateID
  if self.TemplateDataTable[TemplateID] == nil then
    _SP.Logger.LogError(string.format("s_Common_NormalConversationNPC:LoadNormalConversationNPC, NPC ID=%d, not found templateID=%d", InstanceData.ID, InstanceData.TemplateID))
    return nil
  end
  local FuncNpcCommonFunctionSystem = self:GetSubModuleOtherSystem("FuncNpcCommonFunctionSystem")
  if FuncNpcCommonFunctionSystem then
    FuncNpcCommonFunctionSystem:SetExtraFunctionData(InstanceData.ID, self.FunctionalNPCType, self.TemplateDataTable[TemplateID])
  end
  local NPCInstance = self:GetLuaObjectFromPool()
  NPCInstance:OnConstruct_Base(self, InstanceData.ID, InstanceData, self.TemplateDataTable[TemplateID])
  if self.AllObserveboardTypeTable[TemplateID] == _SP.DataManager.DataEnumTypeConfig.ObserveCollectionType.Invisible and (self.ObserveboardStateTb[TemplateID] == self.UrbanMemory.SubModuleConfig.ObserveCollectionWatchState.NotReach_NotObserve or nil == self.ObserveboardStateTb[TemplateID]) then
    NPCInstance:SetDisableShowReason(self.ObserveboardInstanceTemplate.EDisableReason.Lock, true)
  end
  return NPCInstance
end

function s_CSM_ObserveboardInfoSystem:UpdateAllInstancesInvisableStates()
  for _, Instance in pairs(self.ObserveboardList) do
    local TemplateID = Instance:GetTemplateID()
    if self.AllObserveboardTypeTable[TemplateID] == _SP.DataManager.DataEnumTypeConfig.ObserveCollectionType.Invisible then
      if self.ObserveboardStateTb[TemplateID] == self.UrbanMemory.SubModuleConfig.ObserveCollectionWatchState.NotReach_NotObserve or self.ObserveboardStateTb[TemplateID] == nil then
        Instance:SetDisableShowReason(self.ObserveboardInstanceTemplate.EDisableReason.Lock, true)
      else
        Instance:SetDisableShowReason(self.ObserveboardInstanceTemplate.EDisableReason.Lock, false)
      end
    end
  end
end

function s_CSM_ObserveboardInfoSystem:SetAllInstanceMapTags()
  for _, Instance in pairs(self.ObserveboardList) do
    local TemplateID = Instance:GetTemplateID()
    if self:GetShouldSetMapTag(TemplateID) == true then
      self.MapModule:CallSetTagDelegate(self.SystemNameIndex, {
        Instance:GetInstanceID()
      })
    else
      self:RemoveMapTagNotify(Instance)
    end
  end
end

function s_CSM_ObserveboardInfoSystem:DebugSetPrintState(bIsPrint)
end

function s_CSM_ObserveboardInfoSystem:DoCullingCheck()
  if self.FunctionalNPCSystem.VisibilityModule == nil then
    _SP.Logger.LogError(string.format("s_CSM_ObserveboardInfoSystem:DoCullingCheck, self.FunctionalNPCSystem.VisibilityModule is nil"))
    return
  end
  local VisibleFlag, CameraDistance
  for _, Instance in pairs(self.ObserveboardList) do
    if Instance and not Instance.InstanceData.Dynamic then
      VisibleFlag = false
      if Instance.bVisible then
        VisibleFlag, CameraDistance = self.FunctionalNPCSystem.VisibilityModule:CheckStaticObjectVisibility(Instance.InstanceData.ID, self.FunctionalNPCSystem.SystemNameIndex, Instance.InstanceData.Position.x, Instance.InstanceData.Position.y, Instance.InstanceData.Position.z, self.FunctionalNPCSystem.MaxVisibleDistanceOut)
        if VisibleFlag and CameraDistance > self.FunctionalNPCSystem.MaxVisibleDistanceOut then
          VisibleFlag = false
        end
      else
        VisibleFlag, CameraDistance = self.FunctionalNPCSystem.VisibilityModule:CheckStaticObjectVisibility(Instance.InstanceData.ID, self.FunctionalNPCSystem.SystemNameIndex, Instance.InstanceData.Position.x, Instance.InstanceData.Position.y, Instance.InstanceData.Position.z, self.FunctionalNPCSystem.MaxVisibleDistanceIn)
        if VisibleFlag and CameraDistance > self.FunctionalNPCSystem.MaxVisibleDistanceIn then
          VisibleFlag = false
        end
      end
      Instance:SetVisibility(VisibleFlag)
    end
  end
end

function s_CSM_ObserveboardInfoSystem:ParseTables()
  for id, v in pairs(self.FunctionalNPCTable) do
    if v.Type == _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.Observeboard then
      self.AllObserveboardPosTable[v.TemplateID] = v.Position
    end
  end
  local ObserveCollectionTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ObserveCollectionTable)
  for id, v in pairs(ObserveCollectionTable) do
    self.AllObserveboardTypeTable[id] = v.ObserveCollectionType
  end
end

function s_CSM_ObserveboardInfoSystem:GetObserveboardPos(TemplateIDTb)
  local ObserveboardPosTb = {}
  for _, TemplateID in pairs(TemplateIDTb) do
    if self.AllObserveboardPosTable[TemplateID] ~= nil then
      ObserveboardPosTb[TemplateID] = self.AllObserveboardPosTable[TemplateID]
    end
  end
  return ObserveboardPosTb
end

function s_CSM_ObserveboardInfoSystem:RegisterNotifyObserveboardSurveyStateChangedEvent(LuaObject, LuaCallback)
  return self.OnNotifyObserveboardSurveyStateChangedEvent:Register(LuaObject, LuaCallback)
end

function s_CSM_ObserveboardInfoSystem:UnregisterNotifyObserveboardSurveyStateChangedEvent(BindID)
  self.OnNotifyObserveboardSurveyStateChangedEvent:UnRegister(BindID)
end

function s_CSM_ObserveboardInfoSystem:NotifySurveyStateChange(ObserveboardInstance, LastSurveyType, CurSurveyType)
  self.OnNotifyObserveboardSurveyStateChangedEvent:Broadcast(ObserveboardInstance, LastSurveyType, CurSurveyType)
end

return s_CSM_ObserveboardInfoSystem
