local s_Common_SavePointNPC = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_Common_SavePointNPC:OnConstruct(WaitingList)
  _SP.Logger.Log(string.format("s_Common_SavePointNPC:OnConstruct"))
  self.ObjectPool = {}
  self.FunctionalNPCType = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.SavePoint
  self.FunctionalNPCSystem = self.ParentSubModule.SubSystems.FunctionalNPC
  self.InteractingSystem = nil
  self.SavePointSystem = nil
  self.OnFunctionalNPCStateChangeHandle = self.ParentSubModule:RegisterFunctionalNPCStateChange(self.FunctionalNPCType, self, self.OnSavePointObjectStateChange)
  self.CurrentLiveSavePointObjects = {}
end

function s_Common_SavePointNPC:OnInitializeNetworkData(WaitingList)
end

function s_Common_SavePointNPC:OnInitialize(WaitingList)
  self:CreateObjectPool()
  local LocationPointModule = self.ParentSubModule:GetOtherSubModule("LocationPointModule")
  if nil ~= LocationPointModule then
    self.SavePointSystem = LocationPointModule:GetSubModuleSystem("SavePoint")
  end
  if nil == self.SavePointSystem then
    _SP.Logger.LogWarn(string.format("s_Common_SavePointNPC:OnInitialize, SavePointSystem not found!"))
    return
  end
  self.WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if nil == self.WorldRegionModule then
    _SP.Logger.LogWarn(string.format("s_Common_SavePointNPC:OnInitialize, WorldRegionModule not found!"))
    return
  end
  self.ChosenSavePointID = self.WorldRegionModule:GetCharacterSpawnSavePointID()
  if nil ~= self.ChosenSavePointID then
    local ChosenSavePointData = self.SavePointSystem.SavePointInstanceTable[self.ChosenSavePointID]
    if nil ~= ChosenSavePointData then
      self:OnSavePointObjectStateChange(UE.ESPLEInstancesState.Active, ChosenSavePointData)
      _SP.Logger.Log(string.format("s_Common_SavePointNPC:OnInitialize, CreateSavePoint, ID=%d", self.ChosenSavePointID))
    end
  end
end

function s_Common_SavePointNPC:OnUnInitialize()
  _SP.Logger.Log(string.format("s_Common_SavePointNPC:OnUnInitialize"))
  self.ObjectPool = {}
  self.InteractingSystem = nil
  self.CurrentLiveSavePointObjects = nil
  if nil ~= self.OnFunctionalNPCStateChangeHandle then
    self.ParentSubModule:UnregisterFunctionalNPCStateChange(self.FunctionalNPCType, self.OnFunctionalNPCStateChangeHandle)
  end
  self.OnFunctionalNPCStateChangeHandle = nil
  if nil ~= self.OnDoCullingCheckHandle and self.FunctionalNPCSystem.DoCullingCheckNotify then
    self.FunctionalNPCSystem.DoCullingCheckNotify:UnRegister(self.OnDoCullingCheckHandle)
  end
  self.OnDoCullingCheckHandle = nil
end

function s_Common_SavePointNPC:CreateObjectPool()
  for i = 1, self.ParentSubModule.SubModuleConfig.SavePointObjectPoolSize do
    local Object = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.SavePointNPCInstanceLuaTablePath).New()
    table.insert(self.ObjectPool, Object)
  end
end

function s_Common_SavePointNPC:GetLuaObjectFromPool()
  if #self.ObjectPool > 0 then
    return table.remove(self.ObjectPool)
  else
    return _SP.MakeClass(self.ParentSubModule.SubModuleConfig.SavePointNPCInstanceLuaTablePath).New()
  end
end

function s_Common_SavePointNPC:ReturnLuaObjectToPool(Object)
  self.ObjectPool[#self.ObjectPool + 1] = Object
end

function s_Common_SavePointNPC:GetInteractingSystem()
  if self.InteractingSystem ~= nil then
    return self.InteractingSystem
  end
  local InteractingSubModule = self.ParentSubModule.MainModule:GetSubModule("InteractingObjectSubModule")
  if InteractingSubModule then
    self.InteractingSystem = InteractingSubModule:GetSubModuleSystem("ObjectLoaderSystem")
  end
  return self.InteractingSystem
end

function s_Common_SavePointNPC:OnSavePointObjectCreateOver(ID)
  _SP.Logger.Log(string.format("s_Common_SavePointNPC:OnSavePointObjectCreateOver, ID=%d", ID))
  if self.ChosenSavePointID ~= nil and ID == self.ChosenSavePointID then
    self.ChosenSavePointID = nil
    if nil ~= self.WaitChosenSavePointObjectCreatedHandle then
      self.WaitChosenSavePointObjectCreatedHandle:OnWaitingOver()
      self.WaitChosenSavePointObjectCreatedHandle = nil
    end
  end
end

function s_Common_SavePointNPC:OnSavePointObjectStateChange(InstanceState, NPCData)
  local InteractingSystem = self:GetInteractingSystem()
  if nil == InteractingSystem then
    _SP.Logger.LogWarn(string.format("s_Common_SavePointNPC:OnSavePointObjectStateChange, InteractingSystem is nil"))
    return
  end
  local id = NPCData.ID
  local SwitchState = UE.ESPLEInstancesState
  if InstanceState == SwitchState.Load then
    if nil == self.CurrentLiveSavePointObjects[id] then
      local InstanceData = self.SavePointSystem.SavePointInstanceTable[id]
      if nil ~= InstanceData then
        local TemplateData = self.SavePointSystem.SavePointTemplateTable[InstanceData.TemplateID]
        if nil ~= TemplateData then
          local SavePoint = self:GetLuaObjectFromPool()
          SavePoint:Init(self, id, InstanceData, TemplateData)
          self.CurrentLiveSavePointObjects[id] = SavePoint
          self.SavePointSystem.CurrentLiveSavePointObjects[id] = true
        end
      end
    end
  elseif InstanceState == SwitchState.Active then
    if nil == self.CurrentLiveSavePointObjects[id] then
      local InstanceData = self.SavePointSystem.SavePointInstanceTable[id]
      if nil ~= InstanceData then
        local TemplateData = self.SavePointSystem.SavePointTemplateTable[InstanceData.TemplateID]
        if nil ~= TemplateData then
          local SavePoint = self:GetLuaObjectFromPool()
          SavePoint:Init(self, id, InstanceData, TemplateData)
          self.CurrentLiveSavePointObjects[id] = SavePoint
          self.SavePointSystem.CurrentLiveSavePointObjects[id] = true
        end
      end
    end
  elseif InstanceState == SwitchState.Unload then
    local LiveObject = self.CurrentLiveSavePointObjects[id]
    if nil ~= LiveObject then
      LiveObject:Reset()
      self:ReturnLuaObjectToPool(LiveObject)
      self.CurrentLiveSavePointObjects[id] = nil
      self.SavePointSystem.CurrentLiveSavePointObjects[id] = nil
    end
  end
end

function s_Common_SavePointNPC:DoCullingCheck()
  if self.FunctionalNPCSystem.VisibilityModule == nil then
    _SP.Logger.LogError(string.format("s_Common_SavePointNPC:DoCullingCheck, self.FunctionalNPCSystem.VisibilityModule is nil"))
    return
  end
  local VisibleFlag, CameraDistance
  for _, Instance in pairs(self.CurrentLiveSavePointObjects) do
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

return s_Common_SavePointNPC
