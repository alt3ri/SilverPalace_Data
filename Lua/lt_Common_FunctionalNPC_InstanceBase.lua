local lt_Common_FunctionalNPC_InstanceBase = {}
lt_Common_FunctionalNPC_InstanceBase.FinishInteractiveFlag = 99

function lt_Common_FunctionalNPC_InstanceBase:OnConstruct_Base(InParentSystem, InID, InInstanceData, InTemplateData, InExtraInfo)
  self.bIsLoaded = false
  self.bIsLoadedOver = false
  self.bIsCreated = false
  self.bIsCreatedOver = false
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.ParentSystem = InParentSystem
  self.ID = InID
  self.InstanceData = InInstanceData
  self.TemplateData = InTemplateData
  self.FunctionalNPCSystem = self.ParentSystem.ParentSubModule.SubSystems.FunctionalNPC
  self.InteractingObjectLoadHandle = nil
  self.InteractingObjectHandle = nil
  self.PendingInteractingObjectState = nil
  self.bCanActive = self.FunctionalNPCSystem.ActiveGateApprovedSet[self.ID] == true
  self.Active = false
  self.bHide = false
  self.bVisible = true
  if not self.OnIconChange then
    self.OnIconChange = _SP.DeclarationUtil.LuaDelegate()
  else
    self.OnIconChange:UnBind()
  end
  self.PendingObjectHandleParams = nil
  if InExtraInfo then
    self.InstanceInfo = InExtraInfo.InstanceInfo
    self.PendingObjectHandleParams = InExtraInfo.ObjectHandleParams
  end
  self.FunctionalNPCSystem:AddFunctionalNPCInstance(self.ID, self)
  self:ProcessInteractingObject()
  self:Construct()
  self.FuncNpcCommonFunctionSystem = self.ParentSystem:GetSubModuleOtherSystem("FuncNpcCommonFunctionSystem")
  if self.FuncNpcCommonFunctionSystem then
    self.FuncNpcCommonFunctionSystem:NPCInstanceCreate(self)
  else
    _SP.Logger.LogError("lt_Common_FunctionalNPC_InstanceBase:OnConstruct_Base, Cant find FuncNpcCommonFunctionSystem")
  end
end

function lt_Common_FunctionalNPC_InstanceBase:Construct()
end

function lt_Common_FunctionalNPC_InstanceBase:OnCoreTick()
  if self.bIsLoaded == true and self.bIsLoadedOver == false then
    self.bIsLoadedOver = true
    self.InteractingObjectLoadHandle.OnLoadingOver:UnBind()
    self.FunctionalNPCSystem:NotifyActorTypeResolved(self.ID)
    if true == self.bCanActive and self.InteractingObjectHandle == nil then
      self:DoCreateInteractingObject()
    elseif true ~= self.bCanActive then
    end
  end
  if true == self.bIsCreated and false == self.bIsCreatedOver then
    self.bIsCreatedOver = true
    self.InteractingObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
    if nil ~= self.PendingObjectHandleParams and nil ~= next(self.PendingObjectHandleParams) then
      self.InteractingObjectHandle:SetVariantParam(self.PendingObjectHandleParams)
      self.PendingObjectHandleParams = nil
    end
    self:OnInteractingObjectCreateOver()
    if self.CoreTickHandle then
      _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
      self.CoreTickHandle = nil
    end
  end
end

function lt_Common_FunctionalNPC_InstanceBase:DoCreateInteractingObject()
  local LoadingData = self.FunctionalNPCSystem.TaskNPCLoadingDataByID[self.ID]
  if nil ~= LoadingData and nil ~= LoadingData.CreateLoading and LoadingData.CreateLoading > 0 and not LoadingData.bFirstCreated and LoadingData.bCreateLoadingRequested and not LoadingData.bCreateLoadingReady then
    return
  end
  local StartState = 0
  if nil ~= self.InstanceData.StartState then
    StartState = self.InstanceData.StartState
  end
  local trans = _SP.TypeConversion.NewTransform(self.InstanceData.Position, self.InstanceData.Rotation)
  self.InteractingObjectHandle = self.InteractingObjectLoadHandle:CreateLoadedInteractingObject(trans, StartState)
  self.InteractingObjectHandle.Delegate_OnInteractingCreateOver:Bind(self, self.OnInteractingObjectCreateOver_Base)
  self.InteractingObjectHandle.Delegate_OnInteractingObjectReady:Bind(self, self.OnInteractingObjectReady_Base)
  self.InteractingObjectHandle.Delegate_OnInteractingStateChange:Bind(self, self.OnInteractingObjectStateChange_Base)
  self:OnInteractingObjectLoadOver()
end

function lt_Common_FunctionalNPC_InstanceBase:RequestTaskLoading(bDestroy)
  local FunctionalNPCSystem = self.FunctionalNPCSystem
  if bDestroy then
    FunctionalNPCSystem:RequestTaskDestroyLoading(self)
    return
  end
  FunctionalNPCSystem:RequestTaskCreateLoading(self.ID)
end

function lt_Common_FunctionalNPC_InstanceBase:OnTaskLoadingActiveStart()
  self.FunctionalNPCSystem.TaskLoadingDestroyInstanceIDSet[self.ID] = true
  self.FunctionalNPCSystem:DestroyTaskNPC(self.FunctionalNPCSystem.ExtraFunctionalNPCList[self.ID])
end

function lt_Common_FunctionalNPC_InstanceBase:TryCreateAfterTaskLoading()
  if self.bIsLoadedOver == true and true == self.bCanActive and self.InteractingObjectHandle == nil then
    _SP.Logger.Log(string.format("lt_Common_FunctionalNPC_InstanceBase:TryCreateAfterTaskLoading, CreateNow, InstanceID=%s", tostring(self.ID)))
    self:DoCreateInteractingObject()
  else
    _SP.Logger.Log(string.format("lt_Common_FunctionalNPC_InstanceBase:TryCreateAfterTaskLoading, Wait, InstanceID=%s, bIsLoadedOver=%s, bCanActive=%s", tostring(self.ID), tostring(self.bIsLoadedOver), tostring(self.bCanActive)))
  end
end

function lt_Common_FunctionalNPC_InstanceBase:NotifyQuantityGateApproved()
  self.bCanActive = true
  local bShouldCreateNow = true == self.bIsLoadedOver and self.bIsCreated == false and self.InteractingObjectHandle == nil
  if bShouldCreateNow then
    self:DoCreateInteractingObject()
  end
end

function lt_Common_FunctionalNPC_InstanceBase:GetShouldSetMapTag()
  return true
end

function lt_Common_FunctionalNPC_InstanceBase:GetTemplateInteractingObjectID()
  return self.TemplateData.InteractingEntityID
end

function lt_Common_FunctionalNPC_InstanceBase:GetTemplateID()
  return self.TemplateData.ID
end

function lt_Common_FunctionalNPC_InstanceBase:GetInstanceID()
  return self.ID
end

function lt_Common_FunctionalNPC_InstanceBase:ProcessInteractingObject()
  local InteractingObjectSystem = self:GetInteractingObjectSystem()
  if nil == InteractingObjectSystem then
    _SP.Logger.LogError(string.format("lt_Common_FunctionalNPC_InstanceBase:ProcessInteractingObject, InteractingObjectSystem is nil"))
    return
  end
  local modeName = self.FunctionalNPCSystem.ModeNameCache[self.InstanceData.Type] or "WorldRegionEditMode_" .. self.InstanceData.Type .. "_" .. self.ID
  local LoadingHandle = InteractingObjectSystem:LoadInteractingObject(self:GetTemplateInteractingObjectID(), modeName)
  if LoadingHandle then
    LoadingHandle.OnLoadingOver:Bind(self, self.OnInteractingObjectLoadOver_Base)
    self.InteractingObjectLoadHandle = LoadingHandle
  else
    _SP.Logger.LogWarn("lt_Common_FunctionalNPC_InstanceBase:ProcessInteractingObject is null id : %s  NPCID = %d", tostring(self:GetTemplateInteractingObjectID()), self.ID)
  end
end

function lt_Common_FunctionalNPC_InstanceBase:OnInteractingObjectLoadOver_Base(ID)
  self.bIsLoaded = true
end

function lt_Common_FunctionalNPC_InstanceBase:OnInteractingObjectLoadOver()
end

function lt_Common_FunctionalNPC_InstanceBase:OnInteractingObjectCreateOver_Base(ID)
  self.bIsCreated = true
  self.FuncNpcCommonFunctionSystem:NPCInteractiveObjectCreate(self)
  if self.bTaskCommonKeyExecute and self.InteractingObjectHandle ~= nil then
    if self.InteractingObjectHandle:IsInteractingObjectCreated() then
      self.InteractingObjectHandle:SendLogicEvent(self.ParentSystem.ParentSubModule.SubModuleConfig.FunctionalNPCConfig.CommonLogicEventKey)
      self.bTaskCommonKeyExecute = false
    else
      _SP.Logger.LogWarn(string.format("lt_Common_FunctionalNPC_InstanceBase:OnInteractingObjectCreateOver_Base, ID=%s, IsInteractingObjectCreated == false", tostring(self.InstanceData.ID)))
    end
  end
  local LoadingData = self.FunctionalNPCSystem.TaskNPCLoadingDataByID[self.ID]
  if nil ~= LoadingData and not LoadingData.bFirstCreated then
    LoadingData.bFirstCreated = true
  end
  if nil ~= LoadingData and LoadingData.bCreateLoadingReady then
    self.FunctionalNPCSystem:FinishTaskLoading(self.ID, false)
  end
end

function lt_Common_FunctionalNPC_InstanceBase:OnInteractingObjectReady_Base(ID)
  if self.PendingInteractingObjectState ~= nil then
    local TargetState = self.PendingInteractingObjectState
    self.PendingInteractingObjectState = nil
    self:SetInteractingObjectState(TargetState)
  end
end

function lt_Common_FunctionalNPC_InstanceBase:OnInteractingObjectCreateOver()
end

function lt_Common_FunctionalNPC_InstanceBase:OnInteractingObjectStateChange_Base(ID, LastState, CurrentState)
  if CurrentState == lt_Common_FunctionalNPC_InstanceBase.FinishInteractiveFlag then
    local InteractiveSystem = self.ParentSystem:GetSubModuleOtherSystem("InteractiveSystem")
    InteractiveSystem:FinishInteractiveAtOne(self.InteractingObjectHandle.InteractingObjectInstanceID)
  end
  self.FuncNpcCommonFunctionSystem:OnInteractingObjectStateChange(self, CurrentState)
  self:OnInteractingObjectStateChange(ID, LastState, CurrentState)
end

function lt_Common_FunctionalNPC_InstanceBase:OnInteractingObjectStateChange(ID, LastState, CurrentState)
end

function lt_Common_FunctionalNPC_InstanceBase:Destroy_Base()
  local LoadingData = self.FunctionalNPCSystem.TaskNPCLoadingDataByID[self.ID]
  if nil ~= LoadingData and LoadingData.bCreateLoadingReady then
    _SP.Logger.Log(string.format("lt_Common_FunctionalNPC_InstanceBase:Destroy_Base, FinishTaskLoading, InstanceID=%s, Reason=DestroyBeforeCreate", tostring(self.ID)))
    self.FunctionalNPCSystem:FinishTaskLoading(self.ID, false)
  end
  self.FuncNpcCommonFunctionSystem:NPCInteractiveObjectDestroy(self.ID)
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  self.FunctionalNPCSystem:RemoveFunctionalNPCInstance(self.ID)
  if nil ~= self.IconID then
    self:RemoveIcon()
  end
  if nil ~= self.InteractingObjectHandle then
    local InteractiveSystem = self.ParentSystem:GetSubModuleOtherSystem("InteractiveSystem")
    InteractiveSystem:FinishInteractiveAtOne(self.InteractingObjectHandle.InteractingObjectInstanceID)
    self.InteractingObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
    self.InteractingObjectHandle.Delegate_OnInteractingObjectReady:UnBind()
    self.InteractingObjectHandle.Delegate_OnInteractingStateChange:UnBind()
    self.InteractingObjectHandle:DestroyInteractingObject()
    self.InteractingObjectHandle = nil
  end
  if nil ~= self.InteractingObjectLoadHandle then
    self.InteractingObjectLoadHandle.OnLoadingOver:UnBind()
    self.InteractingObjectLoadHandle:OnUnInitialize()
    self.InteractingObjectLoadHandle = nil
  end
  self.bTaskCommonKeyExecute = nil
  self.PendingInteractingObjectState = nil
  self.ID = nil
  self.InstanceData = nil
  self.TemplateData = nil
  self.ParentSystem = nil
end

function lt_Common_FunctionalNPC_InstanceBase:GetInteractingObjectSystem()
  local InteractingSubModule = self.ParentSystem.ParentSubModule.MainModule:GetSubModule("InteractingObjectSubModule")
  if InteractingSubModule then
    self.InteractingSystem = InteractingSubModule:GetSubModuleSystem("ObjectLoaderSystem")
  end
  return self.InteractingSystem
end

function lt_Common_FunctionalNPC_InstanceBase:RefreshIcon(CurState)
  local FuncNPCInfoSystem = self.ParentSystem:GetSubModuleOtherSystem("FuncNpcInfoSystem")
  if FuncNPCInfoSystem then
    FuncNPCInfoSystem:NPCInfoStateChange(self.ID, CurState)
  end
end

function lt_Common_FunctionalNPC_InstanceBase:ShowIcon()
  if self.IconID ~= nil then
    return
  end
  local SceneWidgetSubModule = self.ParentSystem:GetOtherSubModule("SceneWidgetManager")
  if nil == SceneWidgetSubModule then
    _SP.Logger.LogError("lt_Common_FunctionalNPC_InstanceBase:ShowIcon, SceneWidgetSubModule is nil")
    return
  end
  self.IconID = SceneWidgetSubModule:CreateSceneWidget(13, UE.ESPActorType.e_at_Interacting, self.InteractingObjectHandle.InteractingObjectInstanceID)
  self.FunctionalNPCSystem:AddToInstanceBySceneWidgetCompID(self.IconID, self)
end

function lt_Common_FunctionalNPC_InstanceBase:RemoveIcon()
  if self.IconID == nil then
    _SP.Logger.LogWarn(string.format("lt_Common_FunctionalNPC_InstanceBase:RemoveIcon, self.IconID is nil"))
    return
  end
  local SceneWidgetSubModule = self.ParentSystem:GetOtherSubModule("SceneWidgetManager")
  if nil == SceneWidgetSubModule then
    _SP.Logger.LogError("lt_Common_FunctionalNPC_InstanceBase:ShowIcon, SceneWidgetSubModule is nil")
    return
  end
  SceneWidgetSubModule:RequestDestroySceneWidget(self.IconID)
  self.FunctionalNPCSystem:RemoveInstanceBySceneWidgetCompID(self.IconID)
  self.IconID = nil
end

function lt_Common_FunctionalNPC_InstanceBase:TaskCommonKeyExecute()
  local CommonKey = self.ParentSystem.ParentSubModule.SubModuleConfig.FunctionalNPCConfig.CommonLogicEventKey
  if nil ~= CommonKey and nil ~= self.InteractingObjectHandle then
    if self.InteractingObjectHandle:IsInteractingObjectCreated() then
      self.InteractingObjectHandle:SendLogicEvent(CommonKey)
    else
      self.bTaskCommonKeyExecute = true
    end
  else
    _SP.Logger.LogWarn(string.format("lt_Common_FunctionalNPC_InstanceBase:TaskCommonKeyExecute, CommonKey or InteractingObjectHandle is nil, ID=%s, CommonKey=%s, HasHandle=%s", tostring(self.InstanceData and self.InstanceData.ID), tostring(CommonKey), tostring(nil ~= self.InteractingObjectHandle)))
  end
end

function lt_Common_FunctionalNPC_InstanceBase:SetInteractingObjectState(TargetState)
  if self.InteractingObjectHandle == nil then
    _SP.Logger.LogWarn(string.format("lt_Common_FunctionalNPC_InstanceBase:SetInteractingObjectState, InteractingObjectHandle is nil, NPCInstanceID=%s, TargetState=%s", tostring(self.ID), tostring(TargetState)))
    self.PendingInteractingObjectState = TargetState
    return
  end
  if not self.InteractingObjectHandle:IsInteractingObjectCreated() then
    _SP.Logger.Log(string.format("lt_Common_FunctionalNPC_InstanceBase:SetInteractingObjectState, IsInteractingObjectCreated is false, NPCInstanceID=%s, TargetState=%s", tostring(self.ID), tostring(TargetState)))
    self.PendingInteractingObjectState = TargetState
    return
  end
  _SP.Logger.Log(string.format("lt_Common_FunctionalNPC_InstanceBase:SetInteractingObjectState NPCInstanceID=%s, TargetState=%s", tostring(self.ID), tostring(TargetState)))
  local InteractingObjectSubModule = self.ParentSystem.ParentSubModule.MainModule:GetSubModule("InteractingObjectSubModule")
  InteractingObjectSubModule:SetInteractingObjectState(self.InteractingObjectHandle, TargetState)
  self.PendingInteractingObjectState = nil
end

function lt_Common_FunctionalNPC_InstanceBase:ToggleHide(bHide)
  self.FuncNpcCommonFunctionSystem:ToggleHide(self.ID, bHide)
end

function lt_Common_FunctionalNPC_InstanceBase:CheckCanToggleHide(bHide)
  return true
end

function lt_Common_FunctionalNPC_InstanceBase:SetVisibility(InVisible)
  if nil == InVisible then
    return
  end
  if InVisible and self.bHide then
    return
  end
  if self.bVisible == InVisible then
    return
  end
  if nil ~= self.InteractingObjectHandle and nil ~= self.InteractingObjectHandle.StateFlowItem then
    if InVisible then
      if not self.InteractingObjectHandle.StateFlowItem:IsActive() then
        self.bVisible = InVisible
        self.InteractingObjectHandle:SetInteractingObjectActive()
        self:ProcessVisibility()
      else
        _SP.Logger.LogWarn(string.format("lt_Common_FunctionalNPC_InstanceBase:SetVisibility, skip activate because StateFlowItem is already active, ID=%s, InVisible=%s", tostring(self.ID), tostring(InVisible)))
      end
    elseif self.InteractingObjectHandle.StateFlowItem:IsActive() then
      self.bVisible = InVisible
      self.InteractingObjectHandle:SetInteractingObjectDeActive()
      self:ProcessVisibility()
    else
      _SP.Logger.LogWarn(string.format("lt_Common_FunctionalNPC_InstanceBase:SetVisibility, skip deactivate because StateFlowItem is not active, ID=%s, InVisible=%s", tostring(self.ID), tostring(InVisible)))
    end
  end
end

function lt_Common_FunctionalNPC_InstanceBase:ProcessVisibility()
end

function lt_Common_FunctionalNPC_InstanceBase:GetEnableDebug()
  return false
end

return lt_Common_FunctionalNPC_InstanceBase
