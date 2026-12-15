local It_CSM_AW_AirWallInstance = {}

function It_CSM_AW_AirWallInstance:OnConstruct_Base(InParentSubModule, InID, InInstanceData)
  self.ParentSubModule = InParentSubModule
  self.ID = InID
  self.InstanceData = InInstanceData
  self.AirWallSystem = self.ParentSubModule.SubSystems.AirWallSystem
  self.InteractingObjectLoadHandle = nil
  self.InteractingObjectHandle = nil
  self.OnCreateOverActiveState = false
  self.CreateOver = false
  self:ProcessInteractingObject()
  self:Construct()
end

function It_CSM_AW_AirWallInstance:Construct()
end

function It_CSM_AW_AirWallInstance:GetTemplateInteractingObjectID()
  return self.InstanceData.InteractingEntityID
end

function It_CSM_AW_AirWallInstance:ProcessInteractingObject()
  local InteractingObjectSystem = self:GetInteractingObjectSystem()
  if nil == InteractingObjectSystem then
    return
  end
  local LoadingHandle = InteractingObjectSystem:LoadInteractingObject(self:GetTemplateInteractingObjectID(), self.ParentSubModule.SubModuleConfig.LoaderTag)
  LoadingHandle.OnLoadingOver:Bind(self, self.OnInteractingObjectLoadOver_Base)
  self.InteractingObjectLoadHandle = LoadingHandle
end

function It_CSM_AW_AirWallInstance:OnInteractingObjectLoadOver_Base(ID)
  self.InteractingObjectLoadHandle.OnLoadingOver:UnBind()
  local trans = _SP.TypeConversion.NewTransform(self.InstanceData.Location, self.InstanceData.Rotation)
  self.InteractingObjectHandle = self.InteractingObjectLoadHandle:CreateLoadedInteractingObject(trans, 0, true)
  self.InteractingObjectHandle.Delegate_OnInteractingCreateOver:Bind(self, self.OnInteractingObjectCreateOver_Base)
  self:OnInteractingObjectLoadOver(ID)
end

function It_CSM_AW_AirWallInstance:OnInteractingObjectLoadOver(ID)
end

function It_CSM_AW_AirWallInstance:OnInteractingObjectCreateOver_Base(ID)
  self.InteractingObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
  self:OnInteractingObjectCreateOver(ID)
end

function It_CSM_AW_AirWallInstance:OnInteractingObjectCreateOver(ID)
  self.CreateOver = true
  self.AirWallSystem:OnInteractingObjectCreateOver(ID, self.InstanceData.AirWallType, self.ID)
end

function It_CSM_AW_AirWallInstance:Destroy()
  self:Destroy_Base()
end

function It_CSM_AW_AirWallInstance:Destroy_Base()
  if self.InteractingObjectHandle ~= nil then
    self.InteractingObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
    self.InteractingObjectHandle:DestroyInteractingObject()
    self.InteractingObjectHandle = nil
  end
  if nil ~= self.InteractingObjectLoadHandle then
    self.InteractingObjectLoadHandle.OnLoadingOver:UnBind()
    self.InteractingObjectLoadHandle:Cancel()
    self.InteractingObjectLoadHandle:OnUnInitialize()
    self.InteractingObjectLoadHandle = nil
  end
  self.ID = nil
  self.InstanceData = nil
  self.AirWallSystem = nil
end

function It_CSM_AW_AirWallInstance:Active()
  if self.CreateOver == false then
    self.OnCreateOverActiveState = true
    return
  end
  if self.InteractingObjectHandle ~= nil then
    self.InteractingObjectHandle:SetInteractingObjectActive()
    if nil ~= self.InteractingObjectHandle.StateFlowItem then
      self.InteractingObjectHandle:SetHideInGame(false, false)
    end
  end
end

function It_CSM_AW_AirWallInstance:Deactive()
  if self.CreateOver == false then
    self.OnCreateOverActiveState = false
    return
  end
  if self.InteractingObjectHandle ~= nil then
    self.InteractingObjectHandle:SetInteractingObjectDeActive()
    if nil ~= self.InteractingObjectHandle.StateFlowItem then
      self.InteractingObjectHandle:SetHideInGame(true, false)
    end
  end
end

function It_CSM_AW_AirWallInstance:GetInteractingObjectSystem()
  local InteractingSubModule = self.ParentSubModule.MainModule:GetSubModule("InteractingObjectSubModule")
  if InteractingSubModule then
    self.InteractingSystem = InteractingSubModule:GetSubModuleSystem("ObjectLoaderSystem")
  end
  return self.InteractingSystem
end

return It_CSM_AW_AirWallInstance
