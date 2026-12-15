local s_CSM_IV_InfoViewManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_IV_InfoViewManager:OnConstruct()
  self.ObjectLoaderSystem = nil
  self.SceneWidgetSubModule = nil
  self.InstanceIDToData = {}
  self.bStateObserverHideInGame = false
  self.Delegate_InfoViewStateChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_InfoViewHideInGame = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_IV_InfoViewManager:OnInitialize()
  local InteractingObjectSubModule = self:GetOtherSubModule("InteractingObjectSubModule")
  if InteractingObjectSubModule then
    local StateFlowSystem = InteractingObjectSubModule:GetSubModuleSystem("StateFlowSystem")
    if StateFlowSystem then
      self.InteractingObjectCreateFinishHandle = StateFlowSystem:RegisterInteractingObjectCreateFinishDelegate(self, self.OnInteractingObjectCreated)
      self.InteractingObjectPreDestroyHandle = StateFlowSystem:RegisterInteractingObjectPreDestroyDelegate(self, self.OnInteractingObjectDestroy)
    end
  end
  self.ActorStateChangetHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnInfoViewActorStateChange, self, self.OnSenceWidgetStateChange)
  self.SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  if self.SystemStateObserver then
    self.SystemStateObserverHandle = self.SystemStateObserver:RegisterOnFunctionalStateChanged(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.CollectionObject, self, self.OnStateObserverChanged)
  end
  self.ObjectLoaderSystem = nil
  self.SceneWidgetSubModule = nil
  self.InstanceIDToData = {}
  self.bStateObserverHideInGame = false
end

function s_CSM_IV_InfoViewManager:OnUnInitialize()
  local InteractingObjectSubModule = self:GetOtherSubModule("InteractingObjectSubModule")
  if InteractingObjectSubModule then
    local StateFlowSystem = InteractingObjectSubModule:GetSubModuleSystem("StateFlowSystem")
    if StateFlowSystem and self.InteractingObjectCreateFinishHandle then
      StateFlowSystem:UnregisterInteractingObjectCreateFinishDelegate(self.InteractingObjectCreateFinishHandle)
      self.InteractingObjectCreateFinishHandle = nil
      StateFlowSystem:UnregisterInteractingObjectPreDestroyDelegate(self.InteractingObjectPreDestroyHandle)
      self.InteractingObjectPreDestroyHandle = nil
    end
  end
  _SP.CppEventCenter:UnRegisterCppEvent(self.ActorStateChangetHandle)
  self.ActorStateChangetHandle = nil
  if nil ~= self.SystemStateObserverHandle then
    self.SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
    if self.SystemStateObserver then
      self.SystemStateObserver:UnRegisterOnFunctionalStateChanged(self.SystemStateObserverHandle)
    end
    self.SystemStateObserverHandle = nil
  end
  if self:GetSceneWidgetSubModule() == false then
    return
  end
  for _, InstanceData in pairs(self.InstanceIDToData) do
    self.SceneWidgetSubModule:RequestDestroySceneWidget(InstanceData.WidgetCompID)
  end
  self.InstanceIDToData = nil
end

function s_CSM_IV_InfoViewManager:OnInteractingObjectCreated(InstanceID, ObjectHandle)
  if self:GetSceneWidgetSubModule() == false then
    return
  end
  if self.InteractingSubModule == nil then
    self.InteractingSubModule = self.ParentSubModule.MainModule:GetSubModule("InteractingObjectSubModule")
    if self.InteractingSubModule == nil then
      _SP.Logger.LogWarn("s_CSM_IV_InfoViewManager:OnInteractingObjectCreated call find  ObjectLoaderSystem")
      return
    end
  end
  local InteractingObjectActor = self.InteractingSubModule:GetInteractingObjectActor(InstanceID)
  if not InteractingObjectActor then
    return
  end
  local InfoViewComp = InteractingObjectActor:GetComponentByClass(UE.UInfoViewComponent)
  if not InfoViewComp then
    return
  end
  local InfoViewRowData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_InfoViewData, InfoViewComp.InfoViewTableID)
  if nil == InfoViewRowData then
    _SP.Logger.Log(string.format("s_CSM_IV_InfoViewManager:OnInteractingObjectCreated GetTableRow Error  ID=%d    RowIndex=%d", InstanceID, InfoViewComp.InfoViewTableID))
    return
  end
  local NewData = {}
  NewData.RowData = InfoViewRowData
  NewData.InstanceID = InstanceID
  NewData.WidgetCompID = self.SceneWidgetSubModule:CreateSceneWidget(InfoViewRowData.SceneWidgetTypeID, UE.ESPActorType.e_at_Interacting, InstanceID)
  self.SceneWidgetSubModule:SetSceneWidgetLocation(NewData.WidgetCompID, InfoViewComp.RelativeLocation.X, InfoViewComp.RelativeLocation.Y, InfoViewComp.RelativeLocation.Z)
  NewData.CurState = InfoViewComp.CurState
  _SP.Logger.Log(string.format("s_CSM_IV_InfoViewManager:OnInteractingObjectCreated Success  ID=%d SceneTypeID = %d", InstanceID, InfoViewRowData.ID))
  self.InstanceIDToData[InstanceID] = NewData
  self.Delegate_InfoViewStateChange:Broadcast(NewData.WidgetCompID, NewData.CurState)
  if self:IsInfoViewHideInGame(NewData) then
    self.SceneWidgetSubModule:UpdateSceneWidgetVisibility(NewData.WidgetCompID, false)
  end
  if ObjectHandle and ObjectHandle.Delegate_OnInteractingObjectHideInGame then
    ObjectHandle.Delegate_OnInteractingObjectHideInGame:Bind(self, self.OnInteractingObjectHideInGame)
  end
end

function s_CSM_IV_InfoViewManager:OnInteractingObjectDestroy(InstanceID)
  if not self.InstanceIDToData[InstanceID] then
    return
  end
  if self:GetSceneWidgetSubModule() == false then
    return
  end
  self.SceneWidgetSubModule:RequestDestroySceneWidget(self.InstanceIDToData[InstanceID].WidgetCompID)
  self.InstanceIDToData[InstanceID] = nil
end

function s_CSM_IV_InfoViewManager:OnInteractingObjectHideInGame(bIsHide, InteractingObjectInstanceID)
  if self:GetSceneWidgetSubModule() == false then
    return
  end
  if not self.InstanceIDToData[InteractingObjectInstanceID] then
    return
  end
  self.InstanceIDToData[InteractingObjectInstanceID].bInteractingObjectHideInGame = bIsHide
  local Show = not self:IsInfoViewHideInGame(self.InstanceIDToData[InteractingObjectInstanceID])
  self.SceneWidgetSubModule:UpdateSceneWidgetVisibility(self.InstanceIDToData[InteractingObjectInstanceID].WidgetCompID, Show)
end

function s_CSM_IV_InfoViewManager:OnStateObserverChanged(bDisable)
  self.bStateObserverHideInGame = bDisable
  self:RefreshAllInfoViewVisibility()
end

function s_CSM_IV_InfoViewManager:RefreshAllInfoViewVisibility()
  if self:GetSceneWidgetSubModule() == false then
    return
  end
  for _, InstanceData in pairs(self.InstanceIDToData) do
    self.SceneWidgetSubModule:UpdateSceneWidgetVisibility(InstanceData.WidgetCompID, not self:IsInfoViewHideInGame(InstanceData))
  end
end

function s_CSM_IV_InfoViewManager:IsInfoViewHideInGame(InstanceData)
  return self.bStateObserverHideInGame or InstanceData.bInteractingObjectHideInGame
end

function s_CSM_IV_InfoViewManager:OnSenceWidgetStateChange(InstanceID)
  if not self.InstanceIDToData[InstanceID] then
    _SP.Logger.LogWarn(string.format("s_CSM_IV_InfoViewManager:OnActorDestroy cant find Data  ID=%d ", InstanceID))
    return
  end
  if self.InteractingSubModule == nil then
    self.InteractingSubModule = self.ParentSubModule.MainModule:GetSubModule("InteractingObjectSubModule")
    if self.InteractingSubModule == nil then
      _SP.Logger.LogWarn("s_CSM_IV_InfoViewManager:OnSenceWidgetStateChange call find  ObjectLoaderSystem")
      return
    end
  end
  local InteractingObjectActor = self.InteractingSubModule:GetInteractingObjectActor(InstanceID)
  local InfoViewComp = InteractingObjectActor and InteractingObjectActor:GetComponentByClass(UE.UInfoViewComponent)
  if not InfoViewComp then
    return
  end
  local CurState = InfoViewComp.CurState
  if CurState ~= self.InstanceIDToData[InstanceID].CurState then
    self.InstanceIDToData[InstanceID].CurState = InfoViewComp.CurState
    self.Delegate_InfoViewStateChange:Broadcast(self.InstanceIDToData[InstanceID].WidgetCompID, self.InstanceIDToData[InstanceID].CurState)
    _SP.Logger.Log(string.format("s_CSM_IV_InfoViewManager:OnSenceWidgetStateChange StateChange  ID=%d State = %d", InstanceID, self.InstanceIDToData[InstanceID].CurState))
  end
end

function s_CSM_IV_InfoViewManager:GetSceneWidgetSubModule()
  if self.SceneWidgetSubModule == nil then
    self.SceneWidgetSubModule = self.ParentSubModule:GetOtherSubModule("SceneWidgetManager")
    if self.SceneWidgetSubModule == nil then
      _SP.Logger.Log("s_CSM_IV_InfoViewManager:GetSceneWidgetSubModule, SceneWidgetSubModule is nil")
      return false
    end
  end
  return self.SceneWidgetSubModule
end

function s_CSM_IV_InfoViewManager:GetTransInfoByWidgetCommpID(WidgetCompID)
  for _, v in pairs(self.InstanceIDToData) do
    if v.WidgetCompID == WidgetCompID then
      return v.RowData.Content
    end
  end
  return 0
end

return s_CSM_IV_InfoViewManager
