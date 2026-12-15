local s_CSM_FNPC_TeleportPointNPC = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_FNPC_TeleportPointNPC:OnConstruct(waitingList)
  _SP.Logger.Log(string.format("s_CSM_FNPC_TeleportPointNPC:OnConstruct"))
  self.ObjectPool = {}
  self.FunctionalNPCType = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.TeleportPoint
  self.ParentSubModule.SubModuleConfig.FunctionalNPCTemplateTableName[self.FunctionalNPCType] = _SP.DataManager.DBConfig.TableType.P_TeleportPointTemplateTable
  self.InteractingSystem = nil
  self.TeleportPointSystem = nil
  self.OnFunctionalNPCStateChangeHandle = self.ParentSubModule:RegisterFunctionalNPCStateChange(self.FunctionalNPCType, self, self.OnTeleportPointObjectStateChange)
  self.CurrentLiveTeleportPointObjects = {}
end

function s_CSM_FNPC_TeleportPointNPC:OnInitialize(waitingList)
  local LocationPointModule = _SP.ModuleManager:GetSubModule("LocationPointModule")
  if nil ~= LocationPointModule then
    self.TeleportPointSystem = LocationPointModule:GetSubModuleSystem("TeleportPoint")
  end
  if nil == self.TeleportPointSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_TeleportPointNPC:OnInitialize, TeleportPointSystem not found!"))
    return
  end
  self.WorldRegionModule = _SP.ModuleManager:GetSubModule("WorldRegionModule")
  if nil == self.WorldRegionModule then
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_TeleportPointNPC:OnInitialize, WorldRegionModule not found!"))
    return
  end
  self.OnTeleportPointUnlockHandle = LocationPointModule:RegisterTeleportPointStateChange(self, self.OnTeleportPointUnlocked)
  local FuncNpcInfoSystem = self:GetSubModuleOtherSystem("FuncNpcInfoSystem")
  if FuncNpcInfoSystem then
    FuncNpcInfoSystem:RegisterGetNPCInfoDelegates(self.FunctionalNPCType, self, self.GetNPCInfoID)
  end
end

function s_CSM_FNPC_TeleportPointNPC:OnInitializeNetworkData(waitingList)
end

function s_CSM_FNPC_TeleportPointNPC:OnActive()
end

function s_CSM_FNPC_TeleportPointNPC:OnClear(waitingList)
end

function s_CSM_FNPC_TeleportPointNPC:CreateObjectPool()
  for i = 1, self.ParentSubModule.SubModuleConfig.TeleportPointObjectPoolSize do
    local Object = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.TeleportPointNPCInstanceLuaTablePath).New()
    table.insert(self.ObjectPool, Object)
  end
end

function s_CSM_FNPC_TeleportPointNPC:GetLuaObjectFromPool()
  if #self.ObjectPool > 0 then
    return table.remove(self.ObjectPool)
  else
    return _SP.MakeClass(self.ParentSubModule.SubModuleConfig.TeleportPointNPCInstanceLuaTablePath).New()
  end
end

function s_CSM_FNPC_TeleportPointNPC:ReturnLuaObjectToPool(Object)
  self.ObjectPool[#self.ObjectPool + 1] = Object
end

function s_CSM_FNPC_TeleportPointNPC:OnUnInitialize()
  _SP.Logger.Log(string.format("s_CSM_FNPC_TeleportPointNPC:OnUnInitialize"))
  self.InteractingSystem = nil
  self.CurrentLiveTeleportPointObjects = nil
  if nil ~= self.OnFunctionalNPCStateChangeHandle then
    self.ParentSubModule:UnregisterFunctionalNPCStateChange(self.FunctionalNPCType, self.OnFunctionalNPCStateChangeHandle)
  end
  self.OnFunctionalNPCStateChangeHandle = nil
  if nil ~= self.OnTeleportPointUnlockHandle then
    local LocationPointModule = _SP.ModuleManager:GetSubModule("LocationPointModule")
    if LocationPointModule then
      LocationPointModule:UnregisterTeleportPointStateChange(self.OnTeleportPointUnlockHandle)
    end
    self.OnTeleportPointUnlockHandle = nil
  end
end

function s_CSM_FNPC_TeleportPointNPC:GetInteractingSystem()
  if self.InteractingSystem ~= nil then
    return self.InteractingSystem
  end
  local InteractingSubModule = self.ParentSubModule.MainModule:GetSubModule("InteractingObjectSubModule")
  if InteractingSubModule then
    self.InteractingSystem = InteractingSubModule:GetSubModuleSystem("ObjectLoaderSystem")
  end
  return self.InteractingSystem
end

function s_CSM_FNPC_TeleportPointNPC:OnTeleportPointObjectStateChange(InstanceState, NPCData)
  local InteractingSystem = self:GetInteractingSystem()
  if nil == InteractingSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_TeleportPointNPC:OnTeleportPointObjectStateChange, InteractingSystem is nil"))
    return
  end
  local id = NPCData.ID
  local SwitchState = UE.ESPLEInstancesState
  if InstanceState == SwitchState.Load then
    if nil == self.CurrentLiveTeleportPointObjects[id] then
      local InstanceData = self.TeleportPointSystem.TeleportPointInstTable[id]
      if nil ~= InstanceData and InstanceData.TemplateID ~= self.TeleportPointSystem.DefaultTeleportTemplateID then
        local TemplateData = self.TeleportPointSystem.TeleportPointTemplateTable[InstanceData.TemplateID]
        if nil ~= TemplateData then
          if self.TeleportPointSystem.UnlockedTeleportPointList[id] then
            InstanceData = _SP.CopyTable(self.TeleportPointSystem.TeleportPointInstTable[id], {})
            InstanceData.StartState = _SP.DataManager.DataEnumTypeConfig.TeleportPointState.Unlocked
          end
          local TeleportPoint = self:GetLuaObjectFromPool()
          local FuncNpcCommonFunctionSystem = self:GetSubModuleOtherSystem("FuncNpcCommonFunctionSystem")
          if FuncNpcCommonFunctionSystem then
            FuncNpcCommonFunctionSystem:SetExtraFunctionData(NPCData.ID, self.FunctionalNPCType, TemplateData)
          end
          TeleportPoint:Init(self, id, InstanceData, TemplateData)
          self.CurrentLiveTeleportPointObjects[id] = TeleportPoint
          self.TeleportPointSystem.CurrentLiveTeleportPointObjects[id] = true
        end
      end
    end
  elseif InstanceState == SwitchState.Active then
    if nil == self.CurrentLiveTeleportPointObjects[id] then
      local InstanceData = self.TeleportPointSystem.TeleportPointInstTable[id]
      if nil ~= InstanceData and InstanceData.TemplateID ~= self.TeleportPointSystem.DefaultTeleportTemplateID then
        local TemplateData = self.TeleportPointSystem.TeleportPointTemplateTable[InstanceData.TemplateID]
        if nil ~= TemplateData then
          if self.TeleportPointSystem.UnlockedTeleportPointList[id] then
            InstanceData = _SP.CopyTable(self.TeleportPointSystem.TeleportPointInstTable[id], {})
            InstanceData.StartState = _SP.DataManager.DataEnumTypeConfig.TeleportPointState.Unlocked
          end
          local TeleportPoint = self:GetLuaObjectFromPool()
          local FuncNpcCommonFunctionSystem = self:GetSubModuleOtherSystem("FuncNpcCommonFunctionSystem")
          if FuncNpcCommonFunctionSystem then
            FuncNpcCommonFunctionSystem:SetExtraFunctionData(NPCData.ID, self.FunctionalNPCType, TemplateData)
          end
          TeleportPoint:Init(self, id, InstanceData, TemplateData)
          self.CurrentLiveTeleportPointObjects[id] = TeleportPoint
          self.TeleportPointSystem.CurrentLiveTeleportPointObjects[id] = true
        end
      end
    end
  elseif InstanceState == SwitchState.Unload then
    local LiveObject = self.CurrentLiveTeleportPointObjects[id]
    if nil ~= LiveObject then
      LiveObject:Reset()
      self:ReturnLuaObjectToPool(LiveObject)
      self.CurrentLiveTeleportPointObjects[id] = nil
      self.TeleportPointSystem.CurrentLiveTeleportPointObjects[id] = nil
    end
  end
end

function s_CSM_FNPC_TeleportPointNPC:OnTeleportPointObjectCreateOver(ID)
  _SP.Logger.Log(string.format("s_CSM_FNPC_TeleportPointNPC:OnTeleportPointObjectCreateOver, ID=%d", ID))
end

function s_CSM_FNPC_TeleportPointNPC:OnTeleportPointUnlocked(FunctionalNPCInstanceID, state)
  _SP.Logger.Log(string.format("s_CSM_FNPC_TeleportPointNPC:OnTeleportPointUnlocked, FunctionalNPCInstanceID=%d, state=%d", FunctionalNPCInstanceID, state))
  if state == _SP.DataManager.DataEnumTypeConfig.TeleportPointState.Unlocked then
    local TeleportPointInstance = self.CurrentLiveTeleportPointObjects[FunctionalNPCInstanceID]
    if nil ~= TeleportPointInstance then
      TeleportPointInstance:Unlock()
    end
  end
end

function s_CSM_FNPC_TeleportPointNPC:GetNPCInfoID(InstanceID, OutNPCTemplateData)
  if self.TeleportPointSystem.UnlockedTeleportPointList[InstanceID] then
    OutNPCTemplateData.CurState = 2
  else
    OutNPCTemplateData.CurState = 1
  end
end

return s_CSM_FNPC_TeleportPointNPC
