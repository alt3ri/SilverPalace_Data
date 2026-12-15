local lt_Common_PassiveObjectInstance = {}

function lt_Common_PassiveObjectInstance:OnConstruct(id, data, templateData, featureType, parentSystem)
  self.ID = id
  self.Data = data
  self.TemplateID = data.TemplateID
  self.TemplateData = templateData
  self.FeatureType = featureType
  self.InteractingEntityID = templateData and templateData.InteractingEntityID or 0
  self.Active = false
  self.State = 0
  self.LoadingHandle = nil
  self.ObjectHandle = nil
  self.Actor = nil
  self.ParentSystem = parentSystem
end

function lt_Common_PassiveObjectInstance:Reset()
  self.ID = 0
  self.Data = nil
  self.TemplateID = 0
  self.TemplateData = nil
  self.FeatureType = 0
  self.InteractingEntityID = 0
  self.Active = false
  self.State = 0
  self.LoadingHandle = nil
  self.ObjectHandle = nil
  self.Actor = nil
  self.ParentSystem = nil
end

function lt_Common_PassiveObjectInstance:StartLoading(ObjectLoaderSystem, ModuleName)
  local InstanceState = self.ParentSystem.SubModuleConfig.InstanceState
  local LoadingHandle = ObjectLoaderSystem:LoadInteractingObject(self.InteractingEntityID, ModuleName)
  if nil ~= LoadingHandle then
    self.LoadingHandle = LoadingHandle
    self.State = InstanceState.Loading
    LoadingHandle.OnLoadingOver:Bind(self, self.OnLoadingOver)
  else
    _SP.Logger.LogError(string.format("lt_Common_PassiveObjectInstance:StartLoading, LoadingHandle is nil, id=%d, InteractingEntityID=%d", self.ID, self.InteractingEntityID))
  end
end

function lt_Common_PassiveObjectInstance:OnLoadingOver(typeID)
  local InstanceState = self.ParentSystem.SubModuleConfig.InstanceState
  self.State = InstanceState.Loaded
  if self.LoadingHandle ~= nil then
    self.LoadingHandle.OnLoadingOver:UnBind()
  end
  if self.Active then
    self:CreateActor()
  end
end

function lt_Common_PassiveObjectInstance:CreateActor()
  if self.LoadingHandle == nil then
    _SP.Logger.LogError(string.format("lt_Common_PassiveObjectInstance:CreateActor, LoadingHandle is nil, id=%d", self.ID))
    return
  end
  local InstanceState = self.ParentSystem.SubModuleConfig.InstanceState
  local Transform = _SP.TypeConversion.NewTransform(self.Data.Position, self.Data.Rotation)
  local ObjectHandle = self.LoadingHandle:CreateLoadedInteractingObject(Transform, 0)
  if nil ~= ObjectHandle then
    self.ObjectHandle = ObjectHandle
    self.State = InstanceState.Creating
    ObjectHandle.Delegate_OnInteractingCreateOver:Bind(self, self.OnActorCreateOver)
  else
    _SP.Logger.LogError(string.format("lt_Common_PassiveObjectInstance:CreateActor, ObjectHandle is nil, id=%d", self.ID))
  end
end

function lt_Common_PassiveObjectInstance:OnActorCreateOver(interactingInstanceID)
  if self.ObjectHandle == nil then
    _SP.Logger.LogError(string.format("lt_Common_PassiveObjectInstance:OnActorCreateOver, ObjectHandle is nil, id=%d", self.ID))
    return
  end
  local InstanceState = self.ParentSystem.SubModuleConfig.InstanceState
  self.ObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
  local Actor = self.ObjectHandle:GetInteractingObjectActor()
  if nil == Actor then
    _SP.Logger.LogError(string.format("lt_Common_PassiveObjectInstance:OnActorCreateOver, Actor is nil, id=%d", self.ID))
    return
  end
  self.Actor = Actor
  self.State = InstanceState.Ready
  if self.Actor:IsA(UE.AInteractingPassiveActor.StaticClass()) then
    self.IsPassiveActor = true
  end
  if not self.Active then
    self.ObjectHandle:SetInteractingObjectDeActive()
    return
  end
  self.ParentSystem:OnInstanceReady(self.ID, self)
end

function lt_Common_PassiveObjectInstance:NotifyTimeChange(Hour, Minute)
  if self.IsPassiveActor ~= true then
    return
  end
  if self.Actor == nil then
    return
  end
  self.Actor:K2_OnTODTimeChanged(Hour, Minute)
end

function lt_Common_PassiveObjectInstance:Cleanup()
  if self.ObjectHandle ~= nil then
    self.ObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
    self.ObjectHandle:DestroyInteractingObject()
    self.ObjectHandle = nil
  end
  if nil ~= self.LoadingHandle then
    self.LoadingHandle.OnLoadingOver:UnBind()
    self.LoadingHandle:Cancel()
    self.LoadingHandle:OnUnInitialize()
    self.LoadingHandle = nil
  end
  self.Actor = nil
end

function lt_Common_PassiveObjectInstance:GetEnableDebug()
  if self.ParentSystem ~= nil then
    return self.ParentSystem:GetEnableDebug()
  end
  return false
end

return lt_Common_PassiveObjectInstance
