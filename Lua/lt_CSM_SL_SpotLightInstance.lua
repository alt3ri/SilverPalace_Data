local lt_CSM_SL_SpotLightInstance = {}
local State = {
  Pending = 1,
  Loading = 2,
  Creating = 3,
  Active = 4,
  Destroyed = 5
}

function lt_CSM_SL_SpotLightInstance:OnConstruct(Key, SpotLightID, CompleteObject, CompleteFunction, OwnerSystem)
  self.Key = Key
  self.SpotLightID = SpotLightID
  self.InteractingSystem = nil
  self.CompleteObject = CompleteObject
  self.CompleteFunction = CompleteFunction
  self.OwnerSystem = OwnerSystem
  self.State = State.Pending
  self.LoadingHandle = nil
  self.InteractingObjectHandle = nil
  self.bCompletionNotified = false
end

function lt_CSM_SL_SpotLightInstance:Start()
  if self.State ~= State.Pending then
    return
  end
  local InteractingSystem = self.OwnerSystem ~= nil and self.OwnerSystem:GetInteractingSystem() or nil
  if nil == InteractingSystem then
    _SP.Logger.LogWarn("[SpotLight] lt_CSM_SL_SpotLightInstance:Start, InteractingSystem is nil, Key=%s", tostring(self.Key))
    self:FinishCreate(false)
    return
  end
  self.InteractingSystem = InteractingSystem
  self.State = State.Loading
  local LoadingHandle = self.InteractingSystem:LoadInteractingObject(self.SpotLightID, "SpotLight")
  if nil == LoadingHandle then
    _SP.Logger.LogWarn("[SpotLight] lt_CSM_SL_SpotLightInstance:Start, LoadInteractingObject failed, " .. "Key=%s, SpotLightID=%s", tostring(self.Key), tostring(self.SpotLightID))
    self:FinishCreate(false)
    return
  end
  self.LoadingHandle = LoadingHandle
  LoadingHandle.OnLoadingOver:Bind(self, self.OnSpotLightObjectLoadOver)
  if nil ~= LoadingHandle.OnLoadingFailed then
    LoadingHandle.OnLoadingFailed:Bind(self, self.OnSpotLightObjectLoadFailed)
  end
end

function lt_CSM_SL_SpotLightInstance:OnSpotLightObjectLoadOver()
  if self.State ~= State.Loading or self.LoadingHandle == nil or not self:IsCurrentInstance() then
    return
  end
  self:UnbindLoadingHandle()
  local CurrentModule = _SP.ModuleManager.CurrentModule
  local RoleManagerSubModule = nil ~= CurrentModule and nil ~= CurrentModule.SubModules and CurrentModule.SubModules.RoleManager or nil
  local X, Y, Z
  if nil ~= RoleManagerSubModule then
    X, Y, Z = RoleManagerSubModule:GetCurrentCharacterFeetLocation()
  end
  if nil == X or nil == Y or nil == Z then
    _SP.Logger.LogWarn("[SpotLight] lt_CSM_SL_SpotLightInstance:OnSpotLightObjectLoadOver, initial location is invalid, " .. "Key=%s, SpotLightID=%s", tostring(self.Key), tostring(self.SpotLightID))
    self:FinishCreate(false)
    return
  end
  local InitialLocation = _SP.BaseType.FVector:new(X, Y, Z)
  local ObjectTransform = _SP.TypeConversion.NewTransform(InitialLocation, _SP.BaseType.FRotator:new(0, 0, 0))
  self.State = State.Creating
  local ObjectHandle = self.LoadingHandle:CreateLoadedInteractingObject(ObjectTransform, 0)
  if nil == ObjectHandle then
    _SP.Logger.LogWarn("[SpotLight] lt_CSM_SL_SpotLightInstance:OnSpotLightObjectLoadOver, CreateLoadedInteractingObject failed, " .. "Key=%s, SpotLightID=%s", tostring(self.Key), tostring(self.SpotLightID))
    self:FinishCreate(false)
    return
  end
  self.InteractingObjectHandle = ObjectHandle
  ObjectHandle.Delegate_OnInteractingCreateOver:Bind(self, self.OnSpotLightObjectCreateOver)
end

function lt_CSM_SL_SpotLightInstance:OnSpotLightObjectLoadFailed()
  if self.State ~= State.Loading or not self:IsCurrentInstance() then
    return
  end
  _SP.Logger.LogWarn("[SpotLight] lt_CSM_SL_SpotLightInstance:OnSpotLightObjectLoadFailed, " .. "Key=%s, SpotLightID=%s", tostring(self.Key), tostring(self.SpotLightID))
  self:FinishCreate(false)
end

function lt_CSM_SL_SpotLightInstance:OnSpotLightObjectCreateOver()
  if self.State ~= State.Creating or self.InteractingObjectHandle == nil or not self:IsCurrentInstance() then
    return
  end
  self.InteractingObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
  local InteractingActor = self.InteractingObjectHandle:GetInteractingObjectActor()
  if nil == InteractingActor then
    _SP.Logger.LogWarn("[SpotLight] lt_CSM_SL_SpotLightInstance:OnSpotLightObjectCreateOver, InteractingActor is nil, " .. "Key=%s, SpotLightID=%s", tostring(self.Key), tostring(self.SpotLightID))
    self:FinishCreate(false)
    return
  end
  InteractingActor:SetSignificanceEnabled(false, 0)
  local FollowComponentClass = UE.USPPlayerFeetFollowComponent
  local FollowComponent = nil ~= FollowComponentClass and FollowComponentClass.AddToActor(InteractingActor) or nil
  if nil == FollowComponent then
    _SP.Logger.LogWarn("[SpotLight] lt_CSM_SL_SpotLightInstance:OnSpotLightObjectCreateOver, " .. "failed to add player feet follow component, Key=%s, SpotLightID=%s", tostring(self.Key), tostring(self.SpotLightID))
    self:FinishCreate(false)
    return
  end
  self.State = State.Active
  self:FinishCreate(true)
end

function lt_CSM_SL_SpotLightInstance:FinishCreate(bSuccess)
  if self.bCompletionNotified then
    return
  end
  self.bCompletionNotified = true
  local OwnerSystem = self.OwnerSystem
  if not bSuccess then
    self.State = State.Destroyed
    if nil ~= OwnerSystem then
      OwnerSystem:RemoveFailedSpotLightInstance(self)
    end
    self:CleanupResources()
  end
  local CompleteObject = self.CompleteObject
  local CompleteFunction = self.CompleteFunction
  self.CompleteObject = nil
  self.CompleteFunction = nil
  if not bSuccess then
    self:ClearReferences()
  end
  if nil ~= CompleteFunction then
    CompleteFunction(CompleteObject, self.Key, bSuccess)
  end
end

function lt_CSM_SL_SpotLightInstance:Destroy()
  if self.State == State.Destroyed then
    return
  end
  if not self.bCompletionNotified then
    self:FinishCreate(false)
    return
  end
  self.State = State.Destroyed
  self:CleanupResources()
  self:ClearReferences()
end

function lt_CSM_SL_SpotLightInstance:CleanupResources()
  if self.InteractingObjectHandle ~= nil then
    self.InteractingObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
    self.InteractingObjectHandle:DestroyInteractingObject()
    self.InteractingObjectHandle = nil
  end
  if nil ~= self.LoadingHandle then
    self:UnbindLoadingHandle()
    self.LoadingHandle:Cancel()
    self.LoadingHandle:OnUnInitialize()
    self.LoadingHandle = nil
  end
end

function lt_CSM_SL_SpotLightInstance:UnbindLoadingHandle()
  if self.LoadingHandle == nil then
    return
  end
  self.LoadingHandle.OnLoadingOver:UnBind()
  if nil ~= self.LoadingHandle.OnLoadingFailed then
    self.LoadingHandle.OnLoadingFailed:UnBind()
  end
end

function lt_CSM_SL_SpotLightInstance:ClearReferences()
  self.InteractingSystem = nil
  self.CompleteObject = nil
  self.CompleteFunction = nil
  self.OwnerSystem = nil
end

function lt_CSM_SL_SpotLightInstance:IsCurrentInstance()
  return self.OwnerSystem ~= nil and self.OwnerSystem:GetSpotLightInstance(self.Key) == self
end

function lt_CSM_SL_SpotLightInstance:GetKey()
  return self.Key
end

function lt_CSM_SL_SpotLightInstance:IsActive()
  return self.State == State.Active
end

return lt_CSM_SL_SpotLightInstance
