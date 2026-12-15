local lt_CSM_HR_HouseItemInstance = {}
lt_CSM_HR_HouseItemInstance.StateType = {
  ShowFocusUIOnly = 1,
  ShowFocusUI = 2,
  ShowInfoUIOnly = 3,
  OutOfCD = 4
}
lt_CSM_HR_HouseItemInstance.EDisableReason = {
  None = 0,
  SystemControl = 1,
  Observe = 2,
  InBattle = 4
}

function lt_CSM_HR_HouseItemInstance:OnConstruct()
end

function lt_CSM_HR_HouseItemInstance:Initialize(InOwnerSystem, InItemData, InContainerInst)
  self.FunctionalNPCType = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.NormalConversationNPC
  self.OwnerSystem = InOwnerSystem
  self.ItemData = InItemData
  self.ContainerInst = InContainerInst
  self.bHasCreated = false
  self.bRegisteAfterCreated = false
  self.InteractingObjectInstanceID = 0
  self.PendingUpdateHouseStateInfo = nil
  self.PendingInteractiveStateInfo = nil
  self.bRefreshWidget = true
  self.DisableReasonValue = self.EDisableReason.None
  self:SpawnInteractObject()
end

function lt_CSM_HR_HouseItemInstance:Uninitialize()
  self:HidePointWidget()
  self:TryCloseHouseInfoWidget()
  self.bRefreshWidget = false
  self.PendingUpdateHouseStateInfo = nil
  self.PendingInteractiveStateInfo = nil
  local ItemInstanceId = self:GetInstanceId()
  local FunctionalNPCSystem = self.OwnerSystem:GetOtherSubModule("FunctionalNPCModule")
  if self.InnerStateChangeHandle then
    FunctionalNPCSystem:UnregisterFunctionalNPCInnerStateChange(ItemInstanceId, self.InnerStateChangeHandle)
    self.InnerStateChangeHandle = nil
  end
  self.InteractingObjectInstanceID = nil
  if nil ~= FunctionalNPCSystem then
    local NPCData = {
      ID = ItemInstanceId,
      Type = self.FunctionalNPCType
    }
    FunctionalNPCSystem:CustomInstanceStateChange(UE.ESPLEInstancesState.Unload, NPCData)
  end
end

function lt_CSM_HR_HouseItemInstance:SpawnInteractObject()
  local FunctionalNPCSystem = self.OwnerSystem:GetOtherSubModule("FunctionalNPCModule")
  if nil ~= FunctionalNPCSystem then
    local NPCData = {
      ID = self:GetInstanceId(),
      Position = self.ItemData.WorldLocation,
      Rotation = self.ItemData.WorldRotator,
      Type = self.FunctionalNPCType,
      TemplateID = self.ItemData.CfgId
    }
    local callback = {
      func = self.OnSpawnFinish,
      object = self
    }
    self.bIsNPCShowFinish = false
    local ExtraInfo = {
      InstanceInfo = {},
      ObjectHandleParams = {}
    }
    ExtraInfo.InstanceInfo.bCanBeAdsorbed = false
    if self:IsBillboard() then
      local function FormatVector(luaVector)
        return string.format("%f$%f$%f", luaVector.x, luaVector.y, luaVector.z)
      end
      
      local function FormatRotator(luaRotator)
        return string.format("%f$%f$%f", luaRotator.pitch, luaRotator.yaw, luaRotator.roll)
      end
      
      ExtraInfo.ObjectHandleParams.CollisionExtent = FormatVector(self.ItemData.CollisionExtent)
      ExtraInfo.ObjectHandleParams.CollisionLocation = FormatVector(self.ItemData.CollisionLocation)
      ExtraInfo.ObjectHandleParams.CollisionRotation = FormatRotator(self.ItemData.CollisionRotation)
    end
    FunctionalNPCSystem:CustomInstanceStateChange(UE.ESPLEInstancesState.Load, NPCData, callback, ExtraInfo)
    FunctionalNPCSystem:CustomInstanceStateChange(UE.ESPLEInstancesState.Active, NPCData, callback)
  end
end

function lt_CSM_HR_HouseItemInstance:OnSpawnFinish(Id, InteractingObjectInstanceID)
  assert(self:GetInstanceId() == Id)
  self.bHasCreated = true
  self.InteractingObjectInstanceID = InteractingObjectInstanceID
end

function lt_CSM_HR_HouseItemInstance:OnCoreTick(Delta)
  if self.bHasCreated == true and self.bRegisteAfterCreated == false then
    self.bRegisteAfterCreated = true
    if self:IsBillboard() then
      local FunctionalNPCModule = self.OwnerSystem:GetOtherSubModule("FunctionalNPCModule")
      if nil ~= FunctionalNPCModule then
        local ItemInstanceId = self:GetInstanceId()
        self.InnerStateChangeHandle = FunctionalNPCModule:RegisterFunctionalNPCInnerStateChange(ItemInstanceId, self, self.OnNPCStateChange)
      end
    end
  end
  if nil ~= self.PendingUpdateHouseStateInfo and self.InteractingObjectInstanceID > 0 then
    self:UpdateHouseStateInternal(self.PendingUpdateHouseStateInfo.OldState, self.PendingUpdateHouseStateInfo.NewState)
    self.PendingUpdateHouseStateInfo = nil
  end
  if nil ~= self.PendingInteractiveStateInfo and self.bRefreshWidget and not self:DisableShow() and not self.OwnerSystem:IsPurchasing() then
    self.bRefreshWidget = false
    local CurrentState = self.PendingInteractiveStateInfo.CurrentState
    if CurrentState == lt_CSM_HR_HouseItemInstance.StateType.ShowInfoUIOnly then
      self:CreateHouseInfoWidget()
    else
      self:TryCloseHouseInfoWidget()
    end
    if CurrentState == lt_CSM_HR_HouseItemInstance.StateType.ShowFocusUIOnly or CurrentState == lt_CSM_HR_HouseItemInstance.StateType.ShowFocusUI or CurrentState == lt_CSM_HR_HouseItemInstance.StateType.OutOfCD then
      self:ShowPointWidget()
    else
      self:HidePointWidget()
    end
  end
end

function lt_CSM_HR_HouseItemInstance:OnNPCStateChange(LastState, CurrentState)
  self.PendingInteractiveStateInfo = {LastState = LastState, CurrentState = CurrentState}
  self.bRefreshWidget = true
end

function lt_CSM_HR_HouseItemInstance:CreateHouseInfoWidget()
  if self.WidgetCompId ~= nil then
    return
  end
  local WidgetType = self.OwnerSystem.SubModuleConfig.HouseInfoWidgetID
  local InstanceID = self.InteractingObjectInstanceID
  local SceneWidgetSubModule = self.OwnerSystem:GetOtherSubModule("SceneWidgetManager")
  self.WidgetCompId = SceneWidgetSubModule:CreateSceneWidget(WidgetType, UE.ESPActorType.e_at_Interacting, InstanceID)
  local WidgetOffset = self.ItemData.WidgetOffset
  SceneWidgetSubModule:SetSceneWidgetLocation(self.WidgetCompId, WidgetOffset.x, WidgetOffset.y, WidgetOffset.z)
  self.OwnerSystem:NotifyHouseItemFocusOn(self)
end

function lt_CSM_HR_HouseItemInstance:TryCloseHouseInfoWidget()
  if self.WidgetCompId == nil then
    return
  end
  local SceneWidgetSubModule = self.OwnerSystem:GetOtherSubModule("SceneWidgetManager")
  SceneWidgetSubModule:RequestDestroySceneWidget(self.WidgetCompId)
  self.WidgetCompId = nil
  self.OwnerSystem:NotifyHouseItemFocusOut()
end

function lt_CSM_HR_HouseItemInstance:ShowPointWidget()
  if self.PointWidgetID ~= nil then
    return
  end
  local SceneWidgetSubModule = self.OwnerSystem:GetOtherSubModule("SceneWidgetManager")
  if nil == SceneWidgetSubModule then
    _SP.Logger.LogError("lt_CSM_HR_HouseItemInstance:ShowIcon, SceneWidgetSubModule is nil")
    return
  end
  self.PointWidgetID = SceneWidgetSubModule:CreateSceneWidget(23, UE.ESPActorType.e_at_Interacting, self.InteractingObjectInstanceID)
  local InteractPointOffset = self.ItemData.InteractPointOffset
  SceneWidgetSubModule:SetSceneWidgetLocation(self.PointWidgetID, InteractPointOffset.x, InteractPointOffset.y, InteractPointOffset.z)
  SceneWidgetSubModule:SetSceneWidgetSize(self.PointWidgetID, self.ItemData.InteractPointSize.x, self.ItemData.InteractPointSize.y)
  SceneWidgetSubModule:UpdateSceneWidgetScale(self.PointWidgetID, UE.FVector(1.6, 1.6, 1.6))
end

function lt_CSM_HR_HouseItemInstance:HidePointWidget()
  if self.PointWidgetID == nil then
    return
  end
  local SceneWidgetSubModule = self.OwnerSystem:GetOtherSubModule("SceneWidgetManager")
  if nil == SceneWidgetSubModule then
    _SP.Logger.LogError("lt_CSM_HR_HouseItemInstance:ShowIcon, SceneWidgetSubModule is nil")
    return
  end
  SceneWidgetSubModule:RequestDestroySceneWidget(self.PointWidgetID)
  self.PointWidgetID = nil
end

function lt_CSM_HR_HouseItemInstance:IsBillboard()
  return self.ItemData.bIsBillboard
end

function lt_CSM_HR_HouseItemInstance:GetInstanceId()
  return self.ContainerInst.InstanceId * 1000 + self.ItemData.Id
end

function lt_CSM_HR_HouseItemInstance:CanExist(InPhase)
  if self.ItemData then
    return self.ItemData:CanExist(InPhase)
  else
    return false
  end
end

function lt_CSM_HR_HouseItemInstance:UpdateHouseState(OldState, NewState)
  if self.InteractingObjectInstanceID > 0 then
    self:UpdateHouseStateInternal(OldState, NewState)
  else
    self.PendingUpdateHouseStateInfo = {OldState = OldState, NewState = NewState}
  end
end

function lt_CSM_HR_HouseItemInstance:UpdateHouseStateInternal(OldState, NewState)
  local FunctionalNPCModule = _SP.ModuleManager:GetSubModule("FunctionalNPCModule")
  local ObjectHandle = FunctionalNPCModule:GetNormalConversationNPCObjectHandle(self.InteractingObjectInstanceID)
  if ObjectHandle then
    local bCanInteractive = self.ItemData:CanInteractive(NewState)
    local EventName = bCanInteractive and "LogicEvent_EnterInteractive" or "LogicEvent_LeaveInteractive"
    ObjectHandle:SendLogicEvent(EventName)
  else
    _SP.Logger.LogError("lt_CSM_HR_HouseItemInstance:UpdateHouseStateInternal, empty object handle, container id:%d, item id:%d", self.ContainerInst.InstanceId, self.ItemData.Id)
  end
end

function lt_CSM_HR_HouseItemInstance:StartBuyHouse()
  if self:IsBillboard() then
    self.bRefreshWidget = false
  end
end

function lt_CSM_HR_HouseItemInstance:FinishBuyHouse()
  if self.OwnerSystem:IsPurchasing() then
    _SP.Logger.LogError("lt_CSM_HR_HouseItemInstance:FinishBuyHouse, house is purchasing")
    return
  end
  if self:IsBillboard() then
    self.bRefreshWidget = true
  end
end

function lt_CSM_HR_HouseItemInstance:DisableShow()
  return self.DisableReasonValue ~= lt_CSM_HR_HouseItemInstance.EDisableReason.None
end

function lt_CSM_HR_HouseItemInstance:SetDisableShowReason(InDisableReason, bAddOrRemove)
  if self:IsBillboard() then
    if bAddOrRemove then
      self.DisableReasonValue = self.DisableReasonValue | InDisableReason
    else
      self.DisableReasonValue = self.DisableReasonValue & ~InDisableReason
    end
    if self:DisableShow() then
      self:TryCloseHouseInfoWidget()
      self:HidePointWidget()
    end
    self.bRefreshWidget = not self:DisableShow()
  end
end

function lt_CSM_HR_HouseItemInstance:GetEnableDebug()
  return false
end

return lt_CSM_HR_HouseItemInstance
