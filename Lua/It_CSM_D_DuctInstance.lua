local It_CSM_D_DuctInstance = {}

function It_CSM_D_DuctInstance:OnConstruct_Base(InParentSubModule, InID, InInstanceData)
  self.ParentSubModule = InParentSubModule
  self.ID = InID
  self.InstanceData = InInstanceData
  self.DuctSystem = self.ParentSubModule.SubSystems.DuctSystem
  self.InteractingObjectLoadHandle = nil
  self.InteractingObjectHandle = nil
  self.OnCreateOverActiveState = false
  self.CreateOver = false
  self.ActiveState = nil
  self.DuctActorType = InInstanceData.DuctType
  self.bChangeCollision = self.DuctActorType and self.DuctSystem and self.DuctActorType ~= self.DuctSystem.HorizontalDuctType
  self.IsDuctUseCost = InInstanceData.CostID and InInstanceData.CostID > 0
  self.LockState = true
  self:CheckDuctState(false)
  self:ProcessInteractingObject()
  self:Construct()
end

function It_CSM_D_DuctInstance:Construct()
end

function It_CSM_D_DuctInstance:Init(InParentSubModule, InID, InInstanceData)
  self.ParentSubModule = InParentSubModule
  self.ID = InID
  self.InstanceData = InInstanceData
  self.DuctSystem = self.ParentSubModule.SubSystems.DuctSystem
  self.InteractingObjectLoadHandle = nil
  self.InteractingObjectHandle = nil
  self.OnCreateOverActiveState = false
  self.CreateOver = false
  self.ActiveState = nil
  self.DuctActorType = InInstanceData.DuctType
  self.bChangeCollision = self.DuctActorType and self.DuctSystem and self.DuctActorType ~= self.DuctSystem.HorizontalDuctType
  self.IsDuctUseCost = InInstanceData.CostID and InInstanceData.CostID > 0
  self.LockState = true
  self:CheckDuctState(false)
  self:ProcessInteractingObject()
  self:Construct()
end

function It_CSM_D_DuctInstance:Reset()
  self:Destroy()
  self.ParentSubModule = nil
  self.ID = 0
  self.InstanceData = {}
  self.DuctSystem = nil
  self.OnCreateOverActiveState = false
  self.CreateOver = false
  self.ActiveState = nil
  self.DuctActorType = nil
  self.bChangeCollision = false
  self.IsDuctUseCost = false
  self.LockState = true
end

function It_CSM_D_DuctInstance:GetTemplateInteractingObjectID()
  return self.InstanceData.InteractingEntityID
end

function It_CSM_D_DuctInstance:ProcessInteractingObject()
  local InteractingObjectSystem = self:GetInteractingObjectSystem()
  if nil == InteractingObjectSystem then
    return
  end
  local LoadingHandle = InteractingObjectSystem:LoadInteractingObject(self:GetTemplateInteractingObjectID(), self.ParentSubModule.SubModuleConfig.LoaderTag)
  LoadingHandle.OnLoadingOver:Bind(self, self.OnInteractingObjectLoadOver_Base)
  self.InteractingObjectLoadHandle = LoadingHandle
end

function It_CSM_D_DuctInstance:OnInteractingObjectLoadOver_Base(ID)
  self.InteractingObjectLoadHandle.OnLoadingOver:UnBind()
  local trans = _SP.TypeConversion.NewTransform(self.InstanceData.Location, self.InstanceData.Rotation)
  local StartState = 0
  if self.IsDuctUseCost and self.LockState then
    StartState = self.ParentSubModule.SubModuleConfig.DuctUseCostStartState
  end
  self.InteractingObjectHandle = self.InteractingObjectLoadHandle:CreateLoadedInteractingObject(trans, StartState, false)
  self.InteractingObjectHandle.Delegate_OnInteractingCreateOver:Bind(self, self.OnInteractingObjectCreateOver_Base)
  self.InteractingObjectHandle.Delegate_OnInteractingStateChange:Bind(self, self.OnInteractingObjectStateChange)
  self:OnInteractingObjectLoadOver(ID)
end

function It_CSM_D_DuctInstance:OnInteractingObjectLoadOver(ID)
end

function It_CSM_D_DuctInstance:OnInteractingObjectCreateOver_Base(ID)
  self.InteractingObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
  self:OnInteractingObjectCreateOver(ID)
end

function It_CSM_D_DuctInstance:OnInteractingObjectCreateOver(ID)
  self.CreateOver = true
  self.DuctSystem:OnInteractingObjectCreateOver(ID, self.InstanceData.DuctType, self.ID, self.LockState)
  if self.InteractingObjectHandle ~= nil then
    self.InteractingObjectHandle:SetHideInGame(true, self.bChangeCollision)
  end
  local Deactive = not self.OnCreateOverActiveState or self.DuctSystem == nil or self.DuctSystem.InFight
  if Deactive then
    self:Deactive()
  else
    self:Active()
  end
end

function It_CSM_D_DuctInstance:Destroy()
  self:Destroy_Base()
end

function It_CSM_D_DuctInstance:Destroy_Base()
  if self.InteractingObjectHandle ~= nil then
    self.InteractingObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
    self.InteractingObjectHandle.Delegate_OnInteractingStateChange:UnBind()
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
  self.DuctSystem = nil
end

function It_CSM_D_DuctInstance:Active()
  if self.CreateOver == false then
    self.OnCreateOverActiveState = true
    return
  end
  if true == self.ActiveState then
    return
  end
  self.ActiveState = true
  if self.DuctActorType == self.DuctSystem.HorizontalDuctType and self.LockState then
    return
  end
  if self.InteractingObjectHandle ~= nil then
    if self.IsDuctUseCost or not self.LockState then
      self.InteractingObjectHandle:SetInteractingObjectActive()
    end
    if nil ~= self.InteractingObjectHandle.StateFlowItem then
      self.InteractingObjectHandle:SetHideInGame(false, self.bChangeCollision)
    end
  end
end

function It_CSM_D_DuctInstance:Deactive()
  if self.CreateOver == false then
    self.OnCreateOverActiveState = false
    return
  end
  if false == self.ActiveState then
    return
  end
  self.ActiveState = false
  if self.InteractingObjectHandle ~= nil then
    self.InteractingObjectHandle:SetInteractingObjectDeActive()
    if nil ~= self.InteractingObjectHandle.StateFlowItem then
      self.InteractingObjectHandle:SetHideInGame(true, self.bChangeCollision)
    end
  end
end

function It_CSM_D_DuctInstance:GetInteractingObjectSystem()
  local InteractingSubModule = self.ParentSubModule.MainModule:GetSubModule("InteractingObjectSubModule")
  if InteractingSubModule then
    self.InteractingSystem = InteractingSubModule:GetSubModuleSystem("ObjectLoaderSystem")
  end
  return self.InteractingSystem
end

function It_CSM_D_DuctInstance:CheckDuctState(bNotifyToCPP)
  if self.InstanceData == nil then
    _SP.Logger.LogWarn(string.format("It_CSM_D_DuctInstance:CheckDuctState, not found InstanceData, DOInstanceID=%d", self.ID))
    return
  end
  if self.LockState then
    local Result = nil ~= self.DuctSystem.UnlockedDuctList[self.ID]
    if Result and self.LockState then
      self.LockState = false
      if nil ~= self.InteractingObjectHandle then
        self.InteractingObjectHandle:SetInteractingObjectActive()
        self.InteractingObjectHandle:SetHideInGame(false, self.bChangeCollision)
      end
      if bNotifyToCPP then
        self.DuctSystem:UnlockDuct(self.ID)
      end
    end
  end
end

function It_CSM_D_DuctInstance:OnInteractingObjectStateChange(ID, LastState, CurrentState)
  if CurrentState == self.ParentSubModule.SubModuleConfig.DuctUseCostOpenUI then
    if self.DuctSystem and self.DuctSystem.DuctUnlockUI then
      self.DuctSystem.DuctUnlockUI:OpenUnlockPanel(self.ID)
    end
    self.DuctSystem.CurrentCostDuctID = self.ID
  end
end

function It_CSM_D_DuctInstance:BroadcastInteractingObjectMessage(InMessage)
  if self.InteractingObjectHandle then
    self.InteractingObjectHandle:SendLogicEvent(InMessage)
  end
end

return It_CSM_D_DuctInstance
