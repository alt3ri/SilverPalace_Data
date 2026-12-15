local s_Common_PassiveObject = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local InstanceClass = require("Module/CommonSubModule/SubModule_PassiveObject/ModuleSystem/lt_Common_PassiveObjectInstance")

function s_Common_PassiveObject:OnConstruct()
  self.RawPassiveObjectTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_PassiveObject)
  self.RawTemplateTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_PassiveObjectTemplate)
  self.InstanceStateChangeBindID = nil
  self.SystemNameIndex = nil
  self.ObjectLoaderSystem = nil
  self.PassiveObjectInstances = {}
  self.LoadPendingList = {}
  self.Timer_LoadPending = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_LoadPending:Bind(self, self.OnProcessLoadPending)
  self:InitInstancePool()
  _SP.Logger.Log("s_Common_PassiveObject:OnConstruct")
end

function s_Common_PassiveObject:InitInstancePool()
  local PoolSize = self.SubModuleConfig.InstancePoolSize or 32
  self.InstancePool = {}
  for i = 1, PoolSize do
    local inst = setmetatable({}, {__index = InstanceClass})
    inst:Reset()
    self.InstancePool[#self.InstancePool + 1] = inst
  end
end

function s_Common_PassiveObject:GetInstanceFromPool()
  local count = #self.InstancePool
  if count > 0 then
    local inst = self.InstancePool[count]
    self.InstancePool[count] = nil
    return inst
  end
  local inst = setmetatable({}, {__index = InstanceClass})
  inst:Reset()
  return inst
end

function s_Common_PassiveObject:ReturnInstanceToPool(inst)
  inst:Reset()
  self.InstancePool[#self.InstancePool + 1] = inst
end

function s_Common_PassiveObject:OnInitialize()
  _SP.Logger.Log("s_Common_PassiveObject:OnInitialize")
  local InteractingSubModule = self.ParentSubModule.MainModule:GetSubModule("InteractingObjectSubModule")
  if nil ~= InteractingSubModule then
    self.ObjectLoaderSystem = InteractingSubModule:GetSubModuleSystem("ObjectLoaderSystem")
  end
  if nil == self.ObjectLoaderSystem then
    _SP.Logger.LogWarn("s_Common_PassiveObject:OnInitialize, ObjectLoaderSystem is nil, actors will not be loaded")
  end
  self:InitDynamicScale()
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  local InstanceEventSource = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= InstanceEventSource then
    self.SystemNameIndex = UE.ESPLESystemType.PassiveObjectEditMode
    self.InstanceStateChangeBindID = InstanceEventSource:RegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self, self.OnInstanceStateChange)
  else
    _SP.Logger.LogWarn("s_Common_PassiveObject:OnInitialize, InstanceEventSource is nil, streaming events will not be received")
  end
end

function s_Common_PassiveObject:InitDynamicScale()
  local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  local ScaleLevel = _SP.DynamicScaleSystem:GetCurrentScaleLevel()
  _SP.Logger.Log(string.format("s_Common_PassiveObject:InitDynamicScale %s %s", ScaleLevel, ScalePlatform))
  local LevelConfig
  local PlatformConfig = self.SubModuleConfig.DynamicScaleConfig[ScalePlatform]
  if nil ~= PlatformConfig then
    LevelConfig = PlatformConfig[ScaleLevel]
  end
  if nil == LevelConfig then
    LevelConfig = self.SubModuleConfig.DynamicScaleConfig[-1]
  end
  self.NearLoadRadius = LevelConfig.NearLoadRadius
  self.StaticItemUpdateTime = LevelConfig.StaticItemUpdateTime
end

function s_Common_PassiveObject:OnActive()
  _SP.Logger.Log("s_Common_PassiveObject:OnActive")
  self.Timer_LoadPending:Start(true, self.StaticItemUpdateTime)
end

function s_Common_PassiveObject:OnUnInitialize()
  for id, inst in pairs(self.PassiveObjectInstances) do
    inst:Cleanup()
  end
  self.PassiveObjectInstances = {}
  self.LoadPendingList = {}
  local InstanceEventSource = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= InstanceEventSource and nil ~= self.InstanceStateChangeBindID then
    InstanceEventSource:UnRegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self.InstanceStateChangeBindID)
    self.InstanceStateChangeBindID = nil
  end
  self.SystemNameIndex = nil
  self.ObjectLoaderSystem = nil
  self.RawPassiveObjectTable = nil
  self.RawTemplateTable = nil
  if nil ~= self.Timer_LoadPending then
    self.Timer_LoadPending:UnBind()
    self.Timer_LoadPending:Reset()
    self.Timer_LoadPending = nil
  end
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

function s_Common_PassiveObject:OnCoreTick(DeltaTime)
  if self.Timer_LoadPending ~= nil then
    self.Timer_LoadPending:TickEvent(DeltaTime)
  end
end

function s_Common_PassiveObject:OnInstanceStateChange(InstanceState, SystemNameIndex, InstanceIDs)
  if SystemNameIndex ~= self.SystemNameIndex then
    return
  end
  local SwitchState = UE.ESPLEInstancesState
  for _, id in pairs(InstanceIDs) do
    local ObjectData = self.RawPassiveObjectTable[id]
    if nil ~= ObjectData then
      if InstanceState == SwitchState.Load then
        self:OnInstanceLoad(id, ObjectData)
      elseif InstanceState == SwitchState.Active then
        self:OnInstanceActive(id)
      elseif InstanceState == SwitchState.Deactive then
        self:OnInstanceDeactive(id)
      else
        if InstanceState == SwitchState.Unload then
          self:OnInstanceUnload(id)
        else
        end
      end
    end
  end
end

function s_Common_PassiveObject:OnInstanceLoad(id, ObjectData)
  if self.PassiveObjectInstances[id] ~= nil then
    return
  end
  local TemplateID = ObjectData.TemplateID
  local TemplateData
  local FeatureType = _SP.DataManager.DataEnumTypeConfig.PassiveObjectType.TOD
  if nil ~= TemplateID and nil ~= self.RawTemplateTable then
    TemplateData = self.RawTemplateTable[TemplateID]
    if nil ~= TemplateData then
      FeatureType = TemplateData.Type or FeatureType
    else
      _SP.Logger.LogWarn(string.format("s_Common_PassiveObject:OnInstanceLoad, TemplateData not found, id=%d, TemplateID=%d", id, TemplateID))
    end
  end
  local inst = self:GetInstanceFromPool()
  inst:OnConstruct(id, ObjectData, TemplateData, FeatureType, self)
  self.PassiveObjectInstances[id] = inst
  if nil == self.ObjectLoaderSystem then
    return
  end
  if 0 == inst.InteractingEntityID then
    return
  end
  if FeatureType ~= _SP.DataManager.DataEnumTypeConfig.PassiveObjectType.TOD then
    self:AddToLoadPendingList(id, inst)
  else
    inst:StartLoading(self.ObjectLoaderSystem, self.SubModuleConfig.PassiveObjectModuleName)
  end
end

function s_Common_PassiveObject:AddToLoadPendingList(id, inst)
  inst.State = self.SubModuleConfig.InstanceState.PendingLoad
  self.LoadPendingList[id] = inst
end

function s_Common_PassiveObject:OnProcessLoadPending()
  local VisibilityModule = self.ParentSubModule.MainModule:GetSubModule("VisibilityModule")
  if nil == VisibilityModule then
    return
  end
  for id, inst in pairs(self.LoadPendingList) do
    local IsVisibility, CameraDistance = VisibilityModule:CheckStaticObjectVisibility(id, self.SystemNameIndex, inst.Data.Position.x, inst.Data.Position.y, inst.Data.Position.z, self.NearLoadRadius)
    if IsVisibility then
      inst:StartLoading(self.ObjectLoaderSystem, self.SubModuleConfig.PassiveObjectModuleName)
      self.LoadPendingList[id] = nil
    end
  end
end

function s_Common_PassiveObject:OnInstanceActive(id)
  local inst = self.PassiveObjectInstances[id]
  if nil == inst then
    return
  end
  inst.Active = true
  local InstanceState = self.SubModuleConfig.InstanceState
  if inst.State == InstanceState.Loaded then
    inst:CreateActor()
  elseif inst.State == InstanceState.Ready and nil ~= inst.ObjectHandle then
    inst.ObjectHandle:SetInteractingObjectActive()
  end
end

function s_Common_PassiveObject:OnInstanceDeactive(id)
  local inst = self.PassiveObjectInstances[id]
  if nil == inst then
    return
  end
  inst.Active = false
  local InstanceState = self.SubModuleConfig.InstanceState
  if inst.State == InstanceState.Ready and nil ~= inst.ObjectHandle then
    inst.ObjectHandle:SetInteractingObjectDeActive()
  end
end

function s_Common_PassiveObject:OnInstanceUnload(id)
  local inst = self.PassiveObjectInstances[id]
  if nil == inst then
    return
  end
  inst:Cleanup()
  self.PassiveObjectInstances[id] = nil
  self.LoadPendingList[id] = nil
  self:ReturnInstanceToPool(inst)
end

function s_Common_PassiveObject:OnInstanceReady(id, inst)
  local TODFeature = self:GetSubModuleOtherSystem("TODFeature")
  if nil ~= TODFeature then
    TODFeature:OnInstanceReady(id, inst)
  end
end

function s_Common_PassiveObject:GetInstance(InstanceID)
  return self.PassiveObjectInstances[InstanceID]
end

function s_Common_PassiveObject:GetReadyInstancesByFeatureType(FeatureType)
  local InstanceState = self.SubModuleConfig.InstanceState
  local Result = {}
  for id, inst in pairs(self.PassiveObjectInstances) do
    if inst.FeatureType == FeatureType and inst.State == InstanceState.Ready then
      Result[id] = inst
    end
  end
  return Result
end

return s_Common_PassiveObject
