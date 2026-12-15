local s_CSM_BillboardInfoSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_BillboardInfoSystem:OnConstruct()
  _SP.Logger.Log(string.format("s_CSM_BillboardInfoSystem:OnInitialize"))
  self.FunctionalNPCType = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.Billboard
  self.ParentSubModule.SubModuleConfig.FunctionalNPCTemplateTableName[self.FunctionalNPCType] = _SP.DataManager.DBConfig.TableType.C_BillboardTable
  self.FunctionalNPCSystem = self.ParentSubModule.SubSystems.FunctionalNPC
  self.BillboardList = {}
  self.BillboardTickList = {}
  self.OnFunctionalNPCStateChangeHandle = self.ParentSubModule:RegisterFunctionalNPCStateChange(self.FunctionalNPCType, self, self.OnBillboardStateChange)
  self.OnWorldStateChangeHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateChange)
  self.TemplateDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BillboardTable)
  self.OnDoCullingCheckHandle = self.FunctionalNPCSystem.DoCullingCheckNotify:Register(self, self.DoCullingCheck)
  self.OnNotifyBillboardSurveyStateChangedEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.BillboardInstanceTemplate = require(self.ParentSubModule.SubModuleConfig.BillboardInstanceLuaTablePath)
  self.ObjectPool = {}
  self:CreateObjectPool()
end

function s_CSM_BillboardInfoSystem:OnInitialize()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  if self.SystemStateObserver then
    self.SystemStateObserverHandle = self.SystemStateObserver:RegisterOnFunctionalStateChanged(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.Billboard, self, self.OnStateObserverChanged)
  end
end

function s_CSM_BillboardInfoSystem:OnUnInitialize()
  self.ObjectPool = nil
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

function s_CSM_BillboardInfoSystem:CreateObjectPool()
  for i = 1, self.ParentSubModule.SubModuleConfig.BillboardPoolSize do
    local Object = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.BillboardInstanceLuaTablePath).New()
    table.insert(self.ObjectPool, Object)
  end
end

function s_CSM_BillboardInfoSystem:GetLuaObjectFromPool()
  if #self.ObjectPool > 0 then
    return table.remove(self.ObjectPool)
  else
    return _SP.MakeClass(self.ParentSubModule.SubModuleConfig.BillboardInstanceLuaTablePath).New()
  end
end

function s_CSM_BillboardInfoSystem:ReturnLuaObjectToPool(Object)
  self.ObjectPool[#self.ObjectPool + 1] = Object
end

function s_CSM_BillboardInfoSystem:SetGlobalPause(bIsPause)
  self.bGlobalPaused = bIsPause
end

function s_CSM_BillboardInfoSystem:OnCoreTick(DeltaTime)
  if self.bGlobalPaused then
    return
  end
  local key, BillboardInstance = next(self.BillboardTickList)
  if nil ~= key and nil ~= BillboardInstance then
    BillboardInstance:RefreshWidgetShow()
    self.BillboardTickList[key] = nil
  end
end

function s_CSM_BillboardInfoSystem:OnWorldStateChange(FromWorldState, ToWorldState)
  if ToWorldState.EWS == UE.EWorldState.EWS_Fight then
    self:SetAllBillboardDisable(self.BillboardInstanceTemplate.EDisableReason.InBattle, true)
  elseif FromWorldState.EWS == UE.EWorldState.EWS_Fight then
    self:SetAllBillboardDisable(self.BillboardInstanceTemplate.EDisableReason.InBattle, false)
  end
end

function s_CSM_BillboardInfoSystem:OnStateObserverChanged(bDisable)
  self:SetAllBillboardDisable(self.BillboardInstanceTemplate.EDisableReason.SystemControl, bDisable)
end

function s_CSM_BillboardInfoSystem:SetAllBillboardDisable(InReason, bInDisable)
  for _, BillboardInstance in pairs(self.BillboardList) do
    BillboardInstance:SetDisableShowReason(InReason, bInDisable)
  end
end

function s_CSM_BillboardInfoSystem:OnBillboardStateChange(InstanceState, NPCData, Callback)
  local id = NPCData.ID
  local SwitchState = UE.ESPLEInstancesState
  if InstanceState == SwitchState.Load then
    if self.BillboardList[id] == nil then
      self.BillboardList[id] = self:SpawnBillboardInstance(NPCData)
    end
  elseif InstanceState == SwitchState.Active then
    if self.BillboardList[id] ~= nil then
      self.BillboardList[id]:Activate()
    else
      _SP.Logger.LogWarn(string.format("s_CSM_BillboardInfoSystem:OnBillboardStateChange, Active failed, NPC ID=%d, not found templateID=%d", NPCData.ID, NPCData.TemplateID))
    end
  elseif InstanceState == SwitchState.Deactive then
    if self.BillboardList[id] ~= nil then
      self.BillboardList[id]:Deactivate()
    else
      _SP.Logger.LogWarn(string.format("s_CSM_BillboardInfoSystem:OnBillboardStateChange, Deactive failed, NPC ID=%d, not found templateID=%d", NPCData.ID, NPCData.TemplateID))
    end
  elseif InstanceState == SwitchState.Unload and self.BillboardList[id] ~= nil then
    self.BillboardList[id]:Destroy()
    self:ReturnLuaObjectToPool(self.BillboardList[id])
    self.BillboardList[id] = nil
  end
end

function s_CSM_BillboardInfoSystem:SpawnBillboardInstance(InstanceData)
  local id = InstanceData.TemplateID
  if self.TemplateDataTable[id] == nil then
    _SP.Logger.LogError(string.format("s_Common_NormalConversationNPC:LoadNormalConversationNPC, NPC ID=%d, not found templateID=%d", InstanceData.ID, InstanceData.TemplateID))
    return nil
  end
  local NPCInstance = self:GetLuaObjectFromPool()
  NPCInstance:OnConstruct_Base(self, InstanceData.ID, InstanceData, self.TemplateDataTable[id])
  return NPCInstance
end

function s_CSM_BillboardInfoSystem:DebugSetPrintState(bIsPrint)
end

function s_CSM_BillboardInfoSystem:DoCullingCheck()
  if self.FunctionalNPCSystem.VisibilityModule == nil then
    _SP.Logger.LogError(string.format("s_CSM_BillboardInfoSystem:DoCullingCheck, self.FunctionalNPCSystem.VisibilityModule is nil"))
    return
  end
  local VisibleFlag, CameraDistance
  for _, Instance in pairs(self.BillboardList) do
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

function s_CSM_BillboardInfoSystem:RegisterNotifyBillboardSurveyStateChangedEvent(LuaObject, LuaCallback)
  return self.OnNotifyBillboardSurveyStateChangedEvent:Register(LuaObject, LuaCallback)
end

function s_CSM_BillboardInfoSystem:UnregisterNotifyBillboardSurveyStateChangedEvent(BindID)
  self.OnNotifyBillboardSurveyStateChangedEvent:UnRegister(BindID)
end

function s_CSM_BillboardInfoSystem:NotifySurveyStateChange(BillboardInstance, LastSurveyType, CurSurveyType)
  self.OnNotifyBillboardSurveyStateChangedEvent:Broadcast(BillboardInstance, LastSurveyType, CurSurveyType)
end

return s_CSM_BillboardInfoSystem
