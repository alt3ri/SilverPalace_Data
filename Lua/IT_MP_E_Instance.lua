local IT_MP_E_Instance = {}

function IT_MP_E_Instance:OnConstruct(ID, TargetState, OnCrackingState, InstanceData)
  self.InstanceID = ID
  self.TargetState = TargetState
  self.OnCrackingState = OnCrackingState
  self.ParentSubModule = nil
  self.EvidenceManager = nil
  self.InteractingObjectHandle = nil
  self.bValid = false
  self:InitInstanceData(InstanceData)
end

function IT_MP_E_Instance:InitInstanceData(InstanceData)
  self.InstanceData = InstanceData
  self.InteractingObjectID = InstanceData.InteractingObjectID
  self.EvidenceInstanceRotationUE = _SP.TypeConversion.toUERotator(self.InstanceData.Rotation)
  self.EvidenceInstanceLocationUE = _SP.TypeConversion.toUEVector(self.InstanceData.Position)
  self.EvidenceInstanceInvRotationUE = self.EvidenceInstanceRotationUE * -1
  self.bValid = true
end

function IT_MP_E_Instance:PackInteractingObjectTransform()
  local ObjectLocationLua = self.InstanceData.Position
  local ObjectRotationLua = self.InstanceData.Rotation
  local ObjectTransformUE = _SP.TypeConversion.NewTransform(ObjectLocationLua, ObjectRotationLua)
  return ObjectTransformUE
end

function IT_MP_E_Instance:CreateEvidence()
  local InteractingLoadSystem = self.EvidenceManager:GetInteractingSystem()
  if nil == InteractingLoadSystem then
    _SP.Logger.LogWarn(string.format("IT_MP_E_Instance:CreateEvidence, InteractingLoadSystem is nil"))
    return false
  end
  self.InteractingObjectLoadingHandle = nil
  local LoadingHandle = InteractingLoadSystem:LoadInteractingObject(self.InteractingObjectID, self.ParentSubModule.SubModuleConfig.ModuleName)
  LoadingHandle.OnLoadingOver:Bind(self, self.OnInteractingObjectLoadOver)
  self.InteractingObjectLoadingHandle = LoadingHandle
  return true
end

function IT_MP_E_Instance:Destroy()
  if self.InteractingObjectHandle ~= nil then
    self.InteractingObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
    self.InteractingObjectHandle:DestroyInteractingObject()
  end
  if nil ~= self.InteractingObjectLoadingHandle then
    self.InteractingObjectLoadingHandle.OnLoadingOver:UnBind()
    self.InteractingObjectLoadingHandle:Cancel()
    self.InteractingObjectLoadingHandle:OnUnInitialize()
    self.InteractingObjectLoadingHandle = nil
  end
  self.InteractingObjectHandle = nil
end

function IT_MP_E_Instance:OnInteractingObjectLoadOver(InteractingObjectID)
  if self.InteractingObjectLoadingHandle == nil then
    return
  end
  local LoadingHandle = self.InteractingObjectLoadingHandle
  if nil ~= LoadingHandle then
    LoadingHandle.OnLoadingOver:UnBind()
    self:CreateInteractingObject()
  end
end

function IT_MP_E_Instance:CreateInteractingObject()
  if self.InteractingObjectLoadingHandle == nil then
    _SP.Logger.LogError("IT_MP_E_Instance:CreateInteractingObject InteractingObjectLoadingHandle is nil")
    return
  end
  self.InteractingObjectHandle = nil
  local ObjectTransformUE = self:PackInteractingObjectTransform()
  local LoadingHandle = self.InteractingObjectLoadingHandle
  local ObjectHandle = LoadingHandle:CreateLoadedInteractingObject(ObjectTransformUE, self.TargetState)
  ObjectHandle.Delegate_OnInteractingCreateOver:Bind(self, self.OnInteractingObjectCreateOver, self.InteractingObjectID)
  self.InteractingObjectHandle = ObjectHandle
end

function IT_MP_E_Instance:OnInteractingObjectCreateOver(InteractingObjectInstanceID, ID)
  if self.InteractingObjectHandle == nil then
    return
  end
  local InteractingObjectHandle = self.InteractingObjectHandle
  if nil ~= InteractingObjectHandle then
    InteractingObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
    InteractingObjectHandle.Delegate_OnInteractingStateChange:Bind(self, self.OnInteractingObjectStateChange)
    self.EvidenceManager:OnEvidenceLoadedOver(self.InstanceID)
  end
end

function IT_MP_E_Instance:OnInteractingObjectStateChange(id, LastState, CurrentState)
  if CurrentState == self.OnCrackingState then
    self:OnUnlockEvidence()
  end
end

function IT_MP_E_Instance:ShowEvidence()
  if self.InteractingObjectHandle ~= nil then
    self.InteractingObjectHandle:SetInteractingObjectActive()
    self.InteractingObjectHandle:SetHideInGame(false, false)
  end
end

function IT_MP_E_Instance:HideEvidence()
  if self.InteractingObjectHandle ~= nil then
    self.InteractingObjectHandle:SetInteractingObjectDeActive()
    self.InteractingObjectHandle:SetHideInGame(true, false)
  end
end

function IT_MP_E_Instance:OnFoundEvidence()
end

function IT_MP_E_Instance:OnUnlockEvidence()
  self.EvidenceManager:OnUnlockEvidence(self.InstanceID)
end

function IT_MP_E_Instance:OnFinishEvidence()
  if self.InteractingObjectHandle ~= nil then
    self.InteractingObjectHandle:SendLogicEvent(self.EvidenceManager.CrackSuccessLogicKey)
  end
end

return IT_MP_E_Instance
