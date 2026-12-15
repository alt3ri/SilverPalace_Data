local lt_Common_AffinityAssistant_Instance = {}

function lt_Common_AffinityAssistant_Instance:Construct()
end

function lt_Common_AffinityAssistant_Instance:Initialize(InParentSystem, InteractingEntityID, SpawnTransID, InPlotID)
  self.ParentSystem = InParentSystem
  self.SubModuleConfig = InParentSystem.ParentSubModule.SubModuleConfig
  self.InteractingEntityID = InteractingEntityID
  local AffinityAssistantPosTb = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AffinityAssistantPos)
  if not AffinityAssistantPosTb then
    _SP.Logger.LogCfgError("P_AffinityAssistantPos", nil, nil, "lt_Common_AffinityAssistant_Instance:Construct P_AffinityAssistantPos is nil")
    return false
  end
  local SpawnTransConfig = AffinityAssistantPosTb[SpawnTransID]
  if not SpawnTransConfig then
    _SP.Logger.LogWarn("lt_Common_AffinityAssistant_Instance:Initialize SpawnTransConfig is nil, SpawnTransID:%s", tostring(SpawnTransID))
    return false
  end
  local Loc = SpawnTransConfig.Position
  local Rot = SpawnTransConfig.Rotation
  self.SpawnTrans = _SP.TypeConversion.NewTransform(Loc, Rot)
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.InteractingSystem = nil
  self.InteractingObjectLoadHandle = nil
  self.bLoadFinish = false
  self.bCreate = false
  self.bCreateFinish = false
  self.CurrentState = self.SubModuleConfig.IdleState
  self.StartLookAtLength = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_AssiatantConfig, "StartLookAtLength")) or 400
  self.StartLookAtAngle = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_AssiatantConfig, "StartLookAtAngle")) or 100
  self.EndLookAtAngle = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_AssiatantConfig, "EndLookAtAngle")) or 100
  self.NPCLookAtSocketName = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_AssiatantConfig, "NPCLookAtSocketName") or ""
  self.bPlayerInLookAtRange = false
  self.bIsLookingAt = false
  self.PlotActorID = InPlotID
  self.PlotReplaceAnimStateInfo = {}
  local AssistantPlotTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AssiatantPlotTable)
  if AssistantPlotTable then
    for _, Row in pairs(AssistantPlotTable) do
      if Row.InteractingEntityID == self.InteractingEntityID and Row.SpawnTransID == SpawnTransID then
        if Row.PlotState and "" ~= Row.PlotState then
          self.PlotReplaceAnimStateInfo.StateIndex = 0
          self.PlotReplaceAnimStateInfo.MainState = Row.PlotState
        end
        break
      end
    end
  else
    _SP.Logger.LogWarn("lt_Common_AffinityAssistant_Instance:Initialize C_AssiatantPlotTable is nil")
  end
  self.bOccupancyHidden = false
  self.bDialogueHidden = InParentSystem.bDialogueHidden == true
  self.bIsTempAssistant = false
  self.bIsReqRemoved = false
  self.bWaitTransmitForRemoveCheck = false
  self.TransmitFinishBindIDForRemoveCheck = nil
  self.WaitTransmitForRemoveCheckTime = 0
  local AffinitySubModule = self.ParentSystem.AffinitySubModule
  if nil ~= AffinitySubModule then
    self.bIsTempAssistant = AffinitySubModule:IsTempAssistantNPC(InteractingEntityID)
  end
  if self.bIsTempAssistant then
    self:TryDeferRemoveCheckUntilTransmitEnd()
  end
  self:LoadInteractingObject()
  return true
end

function lt_Common_AffinityAssistant_Instance:Uninitialize()
  self:UnregisterTransmitFinishForRemoveCheck()
  self.bWaitTransmitForRemoveCheck = false
  self:ClearPlotItemTimers()
  self:DestroyPlotItem()
  self:AbandonPlotItemAsset()
  self:UnregisterBubble()
  self:UnregisterFromInstanceConflict()
  self:UnregisterOccupancyListener()
  self:RemoveIgnoreDither()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  if nil ~= self.InteractingObjectHandle then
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
  self.ParentSystem = nil
end

function lt_Common_AffinityAssistant_Instance:LoadInteractingObject()
  local InteractingObjectSystem = self:GetInteractingObjectSystem()
  if nil == InteractingObjectSystem then
    return
  end
  local LoadingHandle = InteractingObjectSystem:LoadInteractingObject(self.InteractingEntityID, "Assistant")
  if self.PlotActorID and self.PlotActorID > 0 then
    LoadingHandle.PlotActorID = self.PlotActorID
  end
  LoadingHandle.OnLoadingOver:Bind(self, self.OnInteractingObjectLoadOver)
  self.InteractingObjectLoadHandle = LoadingHandle
end

function lt_Common_AffinityAssistant_Instance:OnInteractingObjectLoadOver(ID)
  self.bLoadFinish = true
  _SP.Logger.Log("[AffinityAssistant][DEBUG] OnLoadOver, EntityID:%d", self.InteractingEntityID)
end

function lt_Common_AffinityAssistant_Instance:CreateInteractingObject()
  self.bCreate = true
  self._DeferredStage = lt_Common_AffinityAssistant_Instance.DeferredStage.WaitCreate
  _SP.Logger.Log("[AffinityAssistant][DEBUG] CreateInteractingObject -> WaitCreate, EntityID:%d", self.InteractingEntityID)
end

function lt_Common_AffinityAssistant_Instance:OnInteractingObjectCreateOver(ID)
  self.bCreateFinish = true
  self._DeferredStage = lt_Common_AffinityAssistant_Instance.DeferredStage.WaitCreateOver
  _SP.Logger.Log("[AffinityAssistant][DEBUG] OnCreateOver -> WaitCreateOver, EntityID:%d", self.InteractingEntityID)
  self:RefreshVisibility()
  if self.InteractingObjectHandle then
    local StateFlowItem = self.InteractingObjectHandle.StateFlowItem
    local InteractingActor = StateFlowItem and StateFlowItem.InteractingObjectActor
    _SP.Logger.LogFormat("[AffinityAssistant] OnCreateOver EntityID:%d ExpectedPlotID:%s ActualPlotID:%s", self.InteractingEntityID, tostring(self.PlotActorID), tostring(InteractingActor and InteractingActor.PlotActorID))
    self.InteractingObjectHandle:SetRainyWetness(false)
    if self.PlotReplaceAnimStateInfo and next(self.PlotReplaceAnimStateInfo) then
      self.InteractingObjectHandle:UpdatePlotAnimDataMainStateByState(self.PlotReplaceAnimStateInfo.StateIndex, self.PlotReplaceAnimStateInfo.MainState)
    end
    self.InteractingObjectHandle:SetAnimBodyActionInteractive(true)
  end
end

function lt_Common_AffinityAssistant_Instance:PreOrderPlotItemAsset()
  local PlotMgr = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == PlotMgr then
    _SP.Logger.LogError("[AffinityAssistant] PreOrderPlotItemAsset PlotMgr is nil")
    return
  end
  local ItemTypeID = 10127
  local bSuccess, OrderHandle = PlotMgr:PreOrderPlotItem(ItemTypeID, UE.EPlotActorCallerType.InteractNPC, 0)
  if not bSuccess then
    _SP.Logger.LogError("[AffinityAssistant] PreOrderPlotItemAsset failed, ItemTypeID:%d", ItemTypeID)
    return
  end
  self.PlotItemPreOrderHandle = OrderHandle
  self.PlotItemTypeID = ItemTypeID
end

lt_Common_AffinityAssistant_Instance.DeferredStage = {
  None = 0,
  WaitCreate = 1,
  WaitCreateOver = 2
}

function lt_Common_AffinityAssistant_Instance:OnCoreTick(DeltaTime)
  if self.bIsTempAssistant and self.bWaitTransmitForRemoveCheck then
    self:TickWaitTransmitForRemoveCheck(DeltaTime)
  end
  if self._DeferredStage and self._DeferredStage ~= lt_Common_AffinityAssistant_Instance.DeferredStage.None then
    self:ProcessDeferredStage()
    return
  end
  if self.bLoadFinish == true and self.bCreate == false then
    if self.InteractingObjectLoadHandle then
      self.InteractingObjectLoadHandle.OnLoadingOver:UnBind()
    end
    self:CreateInteractingObject()
  end
  if true == self.bCreateFinish and self.InteractingObjectHandle then
    if not self.bCreateOverUnbound then
      self.InteractingObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
      self.bCreateOverUnbound = true
    end
    self:ToggleLookAt()
  end
  if self.bIsTempAssistant and not self.bWaitTransmitForRemoveCheck then
    self:TickCheckRemoveTempAssistant()
  end
  self:TickPlotItemTimers(DeltaTime)
end

function lt_Common_AffinityAssistant_Instance:TickCheckRemoveTempAssistant()
  if self.bIsReqRemoved then
    return
  end
  local AffinitySubModule = self.ParentSystem.AffinitySubModule
  if nil == AffinitySubModule then
    return
  end
  if not self.InteractingObjectHandle then
    return
  end
  local StateFlowItem = self.InteractingObjectHandle.StateFlowItem
  if not StateFlowItem or not StateFlowItem.InteractingObjectActor then
    return
  end
  local InteractActor = StateFlowItem.InteractingObjectActor
  local Distance = InteractActor:GetActorDistanceToPlayer()
  if Distance > self.SubModuleConfig.RemoveTempAssistantDis then
    AffinitySubModule:ReqRemoveTempAssistantNPC()
    self.bIsReqRemoved = true
  end
end

function lt_Common_AffinityAssistant_Instance:GetSpawnDistanceToPlayer()
  local SpawnLoc = self.SpawnTrans and self.SpawnTrans.Translation
  if nil == SpawnLoc then
    return nil
  end
  local RoleManager = self.ParentSystem and self.ParentSystem:GetOtherSubModule("RoleManager") or nil
  if nil == RoleManager then
    return nil
  end
  local PlayerX, PlayerY, PlayerZ = RoleManager:GetCharacterLocation()
  if nil == PlayerX or nil == PlayerY or nil == PlayerZ then
    return nil
  end
  local DX = SpawnLoc.X - PlayerX
  local DY = SpawnLoc.Y - PlayerY
  local DZ = SpawnLoc.Z - PlayerZ
  return math.sqrt(DX * DX + DY * DY + DZ * DZ)
end

function lt_Common_AffinityAssistant_Instance:TryDeferRemoveCheckUntilTransmitEnd()
  local Distance = self:GetSpawnDistanceToPlayer()
  if nil == Distance then
    _SP.Logger.LogError("[AffinityAssistant] TryDeferRemoveCheckUntilTransmitEnd GetSpawnDistanceToPlayer invalid, EntityID:%d", self.InteractingEntityID)
    return
  end
  if Distance <= self.SubModuleConfig.RemoveTempAssistantDis then
    return
  end
  local TransmitModule = self.ParentSystem:GetOtherSubModule("TransmitSystem")
  if nil == TransmitModule then
    _SP.Logger.LogError("[AffinityAssistant] TryDeferRemoveCheckUntilTransmitEnd TransmitModule is nil, EntityID:%d", self.InteractingEntityID)
    return
  end
  self.TransmitFinishBindIDForRemoveCheck = TransmitModule:RegisterOnTransmitFinishWithData(self, self.OnTransmitFinishForRemoveCheck)
  if nil == self.TransmitFinishBindIDForRemoveCheck then
    _SP.Logger.LogError("[AffinityAssistant] TryDeferRemoveCheckUntilTransmitEnd RegisterOnTransmitFinishWithData failed, EntityID:%d", self.InteractingEntityID)
    return
  end
  self.bWaitTransmitForRemoveCheck = true
  self.WaitTransmitForRemoveCheckTime = 0
  _SP.Logger.LogWithGFrameNumber("[AffinityAssistant] TryDeferRemoveCheckUntilTransmitEnd defer remove check until transmit end, EntityID:%d, Distance:%f", self.InteractingEntityID, Distance)
end

function lt_Common_AffinityAssistant_Instance:OnTransmitFinishForRemoveCheck()
  if not self.bWaitTransmitForRemoveCheck then
    return
  end
  self:ResumeRemoveCheckAfterTransmit("TransmitFinish")
end

function lt_Common_AffinityAssistant_Instance:TickWaitTransmitForRemoveCheck(DeltaTime)
  local Distance = self:GetSpawnDistanceToPlayer()
  if nil ~= Distance and Distance <= self.SubModuleConfig.RemoveTempAssistantDis then
    self:ResumeRemoveCheckAfterTransmit("PlayerArrived")
    return
  end
  self.WaitTransmitForRemoveCheckTime = (self.WaitTransmitForRemoveCheckTime or 0) + DeltaTime
  if self.WaitTransmitForRemoveCheckTime < self.SubModuleConfig.WaitTransmitForRemoveCheckTimeoutSeconds then
    return
  end
  _SP.Logger.LogWarn("[AffinityAssistant] TickWaitTransmitForRemoveCheck wait transmit timeout, force resume remove check, EntityID:%d", self.InteractingEntityID)
  self:ResumeRemoveCheckAfterTransmit("Timeout")
end

function lt_Common_AffinityAssistant_Instance:ResumeRemoveCheckAfterTransmit(Reason)
  if not self.bWaitTransmitForRemoveCheck then
    return
  end
  self.bWaitTransmitForRemoveCheck = false
  self:UnregisterTransmitFinishForRemoveCheck()
  _SP.Logger.LogWithGFrameNumber("[AffinityAssistant] ResumeRemoveCheckAfterTransmit resume remove check, EntityID:%d, Reason:%s", self.InteractingEntityID, tostring(Reason))
end

function lt_Common_AffinityAssistant_Instance:UnregisterTransmitFinishForRemoveCheck()
  if self.TransmitFinishBindIDForRemoveCheck == nil then
    return
  end
  local TransmitModule = self.ParentSystem and self.ParentSystem:GetOtherSubModule("TransmitSystem") or nil
  if nil == TransmitModule then
    _SP.Logger.LogError("[AffinityAssistant] UnregisterTransmitFinishForRemoveCheck TransmitModule is nil, EntityID:%d", self.InteractingEntityID)
  else
    TransmitModule:UnRegisterOnTransmitFinishWithData(self.TransmitFinishBindIDForRemoveCheck)
  end
  self.TransmitFinishBindIDForRemoveCheck = nil
end

function lt_Common_AffinityAssistant_Instance:ProcessDeferredStage()
  local Stage = self._DeferredStage
  self._DeferredStage = lt_Common_AffinityAssistant_Instance.DeferredStage.None
  if Stage == lt_Common_AffinityAssistant_Instance.DeferredStage.WaitCreate then
    if not self.InteractingObjectLoadHandle then
      _SP.Logger.LogError("[AffinityAssistant][DEBUG] ProcessDeferredStage WaitCreate: LoadHandle is nil! EntityID:%d", self.InteractingEntityID)
      return
    end
    _SP.Logger.Log("[AffinityAssistant][DEBUG] ProcessDeferredStage WaitCreate: creating, EntityID:%d, PlotActorID:%s", self.InteractingEntityID, tostring(self.PlotActorID))
    self.InteractingObjectHandle = self.InteractingObjectLoadHandle:CreateLoadedInteractingObject(self.SpawnTrans, nil, nil, self.PlotActorID)
    if not self.InteractingObjectHandle then
      _SP.Logger.LogError("[AffinityAssistant][DEBUG] ProcessDeferredStage WaitCreate: CreateLoadedInteractingObject returned nil! EntityID:%d", self.InteractingEntityID)
      return
    end
    self.InteractingObjectHandle.Delegate_OnInteractingCreateOver:Bind(self, self.OnInteractingObjectCreateOver)
    self.InteractingObjectHandle.Delegate_OnInteractingStateChange:Bind(self, self.OnInteractingObjectStateChange)
    _SP.Logger.Log("[AffinityAssistant][DEBUG] ProcessDeferredStage WaitCreate: done, EntityID:%d", self.InteractingEntityID)
  elseif Stage == lt_Common_AffinityAssistant_Instance.DeferredStage.WaitCreateOver then
    _SP.Logger.Log("[AffinityAssistant][DEBUG] ProcessDeferredStage WaitCreateOver: finalizing, EntityID:%d", self.InteractingEntityID)
    self:AddIgnoreDither()
    self:RegisterActorTypePlotActorMapping()
    self:RegisterOccupancyListener()
    self:RegisterToInstanceConflict()
    self:RegisterBubble()
    self:PreOrderPlotItemAsset()
  end
end

function lt_Common_AffinityAssistant_Instance:OnInteractingObjectStateChange(ID, LastState, CurrentState)
  self.CurrentState = CurrentState
  self:NotifyBubbleStateChange(LastState, CurrentState)
  if LastState == self.SubModuleConfig.IdleState and CurrentState == self.SubModuleConfig.WelcomeState then
    local FunctionalNPCModule = self.ParentSystem:GetOtherSubModule("FunctionalNPCModule")
    if nil ~= FunctionalNPCModule then
      FunctionalNPCModule:InvokeInteractive(_SP.DataManager.DataEnumTypeConfig.NormalConversationFunctionType.OpenAffinityGift, {
        self.InteractingEntityID
      }, nil, self.InteractingObjectHandle.InteractingObjectInstanceID)
    end
  elseif CurrentState == self.SubModuleConfig.RomanticDateState then
    local AffinitySubModule = self.ParentSystem.AffinitySubModule
    if nil == AffinitySubModule then
      _SP.Logger.LogError("[AffinityAssistant] OnInteractingObjectStateChange AffinitySubModule is nil, InteractingEntityID:%d", self.InteractingEntityID)
      return
    end
    AffinitySubModule:OpenAffinityAnimationListUIByInteractID(self.InteractingEntityID, self.InteractingObjectHandle.InteractingObjectInstanceID)
  end
  if CurrentState == self.SubModuleConfig.ReturnGiftState then
    if not self.PlotItemTypeID then
      _SP.Logger.LogError("[AffinityAssistant] OnInteractingObjectStateChange PlotItemTypeID is nil, PreOrder may have failed, EntityID:%d", self.InteractingEntityID)
      return
    end
    local GiftConfig = self:GetGiftItemConfig()
    if GiftConfig then
      self:StartPlotItemTimers(self.PlotItemTypeID, GiftConfig)
    end
  elseif CurrentState ~= self.SubModuleConfig.InteractState then
    self:CancelAndDestroyPlotItem()
  end
end

function lt_Common_AffinityAssistant_Instance:GetGiftItemConfig()
  local ConfigRow
  local AffinityCharTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo)
  if AffinityCharTable then
    for _, Row in pairs(AffinityCharTable) do
      if Row.InteractID == self.InteractingEntityID then
        ConfigRow = Row
        break
      end
    end
  end
  if not ConfigRow then
    _SP.Logger.LogWarn("[AffinityAssistant] GetGiftItemConfig cant find ConfigRow with InteractID:%d, using defaults", self.InteractingEntityID)
    return {
      AppearTime = 0.1,
      DisapperTime = 2.0,
      AttachSocket = "Wp_Hand_L"
    }
  end
  local AppearTime = ConfigRow.GiftItemAppearTime
  local DisapperTime = ConfigRow.GiftItemDisapperTime
  local AttachSocket = ConfigRow.GiftItemAttachSocket
  if not AppearTime or AppearTime <= 0 then
    _SP.Logger.LogWarn("[AffinityAssistant] GetGiftItemConfig GiftItemAppearTime is nil or invalid, InteractingEntityID:%d", self.InteractingEntityID)
    AppearTime = 0.1
  end
  if not DisapperTime or DisapperTime <= 0 then
    _SP.Logger.LogWarn("[AffinityAssistant] GetGiftItemConfig GiftItemDisapperTime is nil or invalid, InteractingEntityID:%d", self.InteractingEntityID)
    DisapperTime = 2.0
  end
  if not AttachSocket or "" == AttachSocket then
    _SP.Logger.LogWarn("[AffinityAssistant] GetGiftItemConfig GiftItemAttachSocket is nil or empty, InteractingEntityID:%d", self.InteractingEntityID)
    AttachSocket = "Wp_Hand_L"
  end
  if DisapperTime > 0 and AppearTime >= DisapperTime then
    _SP.Logger.LogError("[AffinityAssistant] GetGiftItemConfig GiftItemAppearTime(%f) >= GiftItemDisapperTime(%f), InteractingEntityID:%d", AppearTime, DisapperTime, self.InteractingEntityID)
    return nil
  end
  local GiftItemPosition = ConfigRow.GiftItemPosition
  local GiftItemRotation = ConfigRow.GiftItemRotation
  return {
    AppearTime = AppearTime,
    DisapperTime = DisapperTime,
    AttachSocket = AttachSocket,
    GiftItemPosition = GiftItemPosition,
    GiftItemRotation = GiftItemRotation
  }
end

function lt_Common_AffinityAssistant_Instance:StartPlotItemTimers(ItemTypeID, GiftConfig)
  self:ClearPlotItemTimers()
  self.PlotItemSpawnTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent):New()
  self.PlotItemSpawnTimer:Bind(self, self.OnPlotItemSpawnTimerEnd, ItemTypeID, GiftConfig)
  self.PlotItemSpawnTimer:Start(false, GiftConfig.AppearTime)
  if GiftConfig.DisapperTime and GiftConfig.DisapperTime > 0 then
    self.PlotItemDestroyTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent):New()
    self.PlotItemDestroyTimer:Bind(self, self.OnPlotItemDestroyTimerEnd)
    self.PlotItemDestroyTimer:Start(false, GiftConfig.DisapperTime)
  end
end

function lt_Common_AffinityAssistant_Instance:CancelAndDestroyPlotItem()
  self:ClearPlotItemTimers()
  self:DestroyPlotItem()
end

function lt_Common_AffinityAssistant_Instance:ClearPlotItemTimers()
  if self.PlotItemSpawnTimer then
    self.PlotItemSpawnTimer:Reset()
    self.PlotItemSpawnTimer:UnBind()
    self.PlotItemSpawnTimer = nil
  end
  if self.PlotItemDestroyTimer then
    self.PlotItemDestroyTimer:Reset()
    self.PlotItemDestroyTimer:UnBind()
    self.PlotItemDestroyTimer = nil
  end
end

function lt_Common_AffinityAssistant_Instance:TickPlotItemTimers(DeltaTime)
  if self.PlotItemSpawnTimer then
    self.PlotItemSpawnTimer:TickEvent(DeltaTime)
  end
  if self.PlotItemDestroyTimer then
    self.PlotItemDestroyTimer:TickEvent(DeltaTime)
  end
end

function lt_Common_AffinityAssistant_Instance:OnPlotItemSpawnTimerEnd(ItemTypeID, GiftConfig)
  self.PlotItemSpawnTimer:Reset()
  self.PlotItemSpawnTimer:UnBind()
  self.PlotItemSpawnTimer = nil
  self:DoSpawnPlotItem(ItemTypeID, GiftConfig)
end

function lt_Common_AffinityAssistant_Instance:OnPlotItemDestroyTimerEnd()
  self.PlotItemDestroyTimer:Reset()
  self.PlotItemDestroyTimer:UnBind()
  self.PlotItemDestroyTimer = nil
  self:DestroyPlotItem()
end

function lt_Common_AffinityAssistant_Instance:DoSpawnPlotItem(ItemTypeID, GiftConfig)
  local PlotMgr = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == PlotMgr then
    _SP.Logger.LogError("[AffinityAssistant] DoSpawnPlotItem PlotMgr is nil")
    return
  end
  local Actor = self.InteractingObjectHandle and self.InteractingObjectHandle.StateFlowItem and self.InteractingObjectHandle.StateFlowItem.InteractingObjectActor
  if nil == Actor or not Actor:IsA(UE.AInteractingPlotActor.StaticClass()) then
    _SP.Logger.LogError("[AffinityAssistant] DoSpawnPlotItem Actor is not AInteractingPlotActor")
    return
  end
  local PlotHandle = Actor.PlotActorInstanceID
  local AttachInfo = UE.FPlotItemAttachInfo()
  AttachInfo.OwnerPlotHandleID = PlotHandle
  AttachInfo.AttachSocketName = GiftConfig.AttachSocket
  local Position = GiftConfig.GiftItemPosition
  local Rotation = GiftConfig.GiftItemRotation
  if Position or Rotation then
    local Loc = _SP.BaseType.FVector:new(Position and Position.x or 0, Position and Position.y or 0, Position and Position.z or 0)
    local Rot = _SP.BaseType.FRotator:new(Rotation and Rotation.pitch or 0, Rotation and Rotation.yaw or 0, Rotation and Rotation.roll or 0)
    AttachInfo.AttachOffset = _SP.TypeConversion.NewTransform(Loc, Rot)
  else
    AttachInfo.AttachOffset = UE.FTransform.Identity
  end
  local bSuccess, ItemHandleID = PlotMgr:SpawnAndAttachItem(0, AttachInfo, ItemTypeID, UE.EPlotActorCallerType.InteractNPC)
  if not bSuccess then
    _SP.Logger.LogError("[AffinityAssistant] DoSpawnPlotItem SpawnAndAttachItem failed, ItemTypeID:%d", ItemTypeID)
    return
  end
  self.PlotItemHandleID = ItemHandleID
end

function lt_Common_AffinityAssistant_Instance:DestroyPlotItem()
  if self.PlotItemHandleID == nil then
    return
  end
  local PlotMgr = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if PlotMgr then
    PlotMgr:DestroyItem(self.PlotItemHandleID, UE.EPlotActorCallerType.InteractNPC)
  end
  self.PlotItemHandleID = nil
end

function lt_Common_AffinityAssistant_Instance:AbandonPlotItemAsset()
  if self.PlotItemTypeID == nil then
    return
  end
  local PlotMgr = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if PlotMgr then
    PlotMgr:AbandonPlotItem(self.PlotItemTypeID, UE.EPlotActorCallerType.InteractNPC)
  end
  self.PlotItemTypeID = nil
  self.PlotItemPreOrderHandle = nil
end

function lt_Common_AffinityAssistant_Instance:ToggleLookAt()
  if not self.InteractingObjectHandle then
    return
  end
  local StateFlowItem = self.InteractingObjectHandle.StateFlowItem
  if not StateFlowItem or not StateFlowItem.InteractingObjectActor then
    return
  end
  local InteractActor = StateFlowItem.InteractingObjectActor
  if self.CurrentState ~= self.SubModuleConfig.IdleState and self.CurrentState ~= self.SubModuleConfig.SayHiState then
    if self.bIsLookingAt == true then
      InteractActor:ResetLookAt(false)
      self.bIsLookingAt = false
    end
    return
  end
  local Dis = InteractActor:GetActorDistanceToPlayer()
  local Angle = InteractActor:GetAngleFromActorFrontToPlayer()
  Angle = math.abs(Angle)
  local bInRange = Dis < self.StartLookAtLength and Angle <= self.StartLookAtAngle / 2
  local bOutRange = Dis >= self.StartLookAtLength or Angle > self.EndLookAtAngle / 2
  if bInRange and not self.bPlayerInLookAtRange then
    self.bPlayerInLookAtRange = true
    local AffinitySubModule = self.ParentSystem:GetOtherSubModule("Affinity")
    if AffinitySubModule and AffinitySubModule:CanAssistantNPCGreet(self.InteractingEntityID) then
      AffinitySubModule:MarkAssistantNPCGreeted(self.InteractingEntityID)
      StateFlowItem:SendConditionLogicEvent("SayHi")
    end
    InteractActor:SetLookAtTargetActor(self.NPCLookAtSocketName)
    self.bIsLookingAt = true
  end
  if bOutRange and self.bPlayerInLookAtRange then
    self.bPlayerInLookAtRange = false
    InteractActor:ResetLookAt(false)
    self.bIsLookingAt = false
  end
end

function lt_Common_AffinityAssistant_Instance:GetInteractingEntityID()
  return self.InteractingEntityID
end

function lt_Common_AffinityAssistant_Instance:SetDialogueHidden(bHidden)
  self.bDialogueHidden = true == bHidden
  _SP.Logger.Log(string.format("[AffinityAssistant] SetDialogueHidden, EntityID:%d, bHidden=%s", self.InteractingEntityID, tostring(self.bDialogueHidden)))
  self:RefreshVisibility()
end

function lt_Common_AffinityAssistant_Instance:RefreshVisibility()
  local bVisible = not self.bDialogueHidden and not self.bOccupancyHidden
  _SP.Logger.Log(string.format("[AffinityAssistant] RefreshVisibility, EntityID:%d, bDialogueHidden=%s, bOccupancyHidden=%s, bVisible=%s", self.InteractingEntityID, tostring(self.bDialogueHidden), tostring(self.bOccupancyHidden), tostring(bVisible)))
  self:SetVisible(bVisible)
end

function lt_Common_AffinityAssistant_Instance:SetVisible(bVisible)
  if self.InteractingObjectHandle == nil then
    return
  end
  if bVisible then
    self.InteractingObjectHandle:SetInteractingObjectActive()
  else
    self.InteractingObjectHandle:SetInteractingObjectDeActive()
  end
  if self.InteractingObjectHandle.StateFlowItem then
    local Actor = self.InteractingObjectHandle.StateFlowItem.InteractingObjectActor
    if Actor and Actor:IsA(UE.AInteractingPlotActor.StaticClass()) then
      Actor:SetPlotActorVisibility(bVisible)
    end
  end
end

function lt_Common_AffinityAssistant_Instance:OnAssistantStateEventChange(EventName)
  if self.InteractingObjectHandle ~= nil and nil ~= self.InteractingObjectHandle.StateFlowItem then
    self.InteractingObjectHandle.StateFlowItem:SendConditionLogicEvent(EventName)
  end
end

function lt_Common_AffinityAssistant_Instance:GetInteractingObjectSystem()
  if self.InteractingSystem ~= nil then
    return self.InteractingSystem
  end
  local InteractingSubModule = self.ParentSystem:GetOtherSubModule("InteractingObjectSubModule")
  if InteractingSubModule then
    self.InteractingSystem = InteractingSubModule:GetSubModuleSystem("ObjectLoaderSystem")
  end
  return self.InteractingSystem
end

function lt_Common_AffinityAssistant_Instance:AddIgnoreDither()
  if self.InteractingObjectHandle == nil or nil == self.InteractingObjectHandle.StateFlowItem then
    return
  end
  local Actor = self.InteractingObjectHandle.StateFlowItem.InteractingObjectActor
  if nil == Actor or not Actor:IsA(UE.AInteractingPlotActor.StaticClass()) then
    return
  end
  local PlotMgr = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == PlotMgr then
    return
  end
  local PlotHandle = Actor.PlotActorInstanceID
  if PlotMgr:EnableScenarioDitherMode(PlotHandle, true) then
    self.IgnoreDitherPlotHandle = PlotHandle
  end
end

function lt_Common_AffinityAssistant_Instance:RemoveIgnoreDither()
  if self.IgnoreDitherPlotHandle == nil then
    return
  end
  local PlotMgr = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if PlotMgr then
    PlotMgr:RemoveIgnoreDitherActorByHandle(self.IgnoreDitherPlotHandle)
  end
  self.IgnoreDitherPlotHandle = nil
end

function lt_Common_AffinityAssistant_Instance:RegisterOccupancyListener()
  local ConflictModule = self.ParentSystem:GetOtherSubModule("InstanceConflict")
  if nil == ConflictModule then
    return
  end
  self.OccupancyBindID = ConflictModule:RegisterOnOccupancyChanged(self, self.OnOccupancyChanged)
end

function lt_Common_AffinityAssistant_Instance:UnregisterOccupancyListener()
  local ConflictModule = self.ParentSystem:GetOtherSubModule("InstanceConflict")
  if nil == ConflictModule then
    return
  end
  ConflictModule:UnregisterOnOccupancyChanged(self.OccupancyBindID)
  self.OccupancyBindID = nil
end

function lt_Common_AffinityAssistant_Instance:OnOccupancyChanged()
  local ConflictModule = self.ParentSystem:GetOtherSubModule("InstanceConflict")
  if nil == ConflictModule then
    return
  end
  local AnsParam = ConflictModule:QueryOccupancyWithPriority(self.InteractingEntityID, "AffinityAssistant")
  local bShouldHide = not AnsParam.canPreempt and not AnsParam.selfOccupied
  if bShouldHide and not self.bOccupancyHidden then
    self.bOccupancyHidden = true
    self:RefreshVisibility()
  elseif not bShouldHide and self.bOccupancyHidden then
    self.bOccupancyHidden = false
    self:RefreshVisibility()
  end
end

function lt_Common_AffinityAssistant_Instance:GetBubbleSystem()
  return self.ParentSystem.ParentSubModule:GetSubModuleSystem("AssistantDialogueBubbleSystem")
end

function lt_Common_AffinityAssistant_Instance:RegisterBubble()
  local BubbleSystem = self:GetBubbleSystem()
  if nil == BubbleSystem then
    return
  end
  if nil == self.InteractingObjectHandle then
    return
  end
  local InstanceID = self.InteractingObjectHandle.InteractingObjectInstanceID
  local Loc = self.SpawnTrans and {
    x = self.SpawnTrans.Translation.X,
    y = self.SpawnTrans.Translation.Y,
    z = self.SpawnTrans.Translation.Z
  } or {
    x = 0,
    y = 0,
    z = 0
  }
  BubbleSystem:OnAssistantCreated(self.InteractingEntityID, InstanceID, Loc, self.CurrentState)
end

function lt_Common_AffinityAssistant_Instance:UnregisterBubble()
  local BubbleSystem = self:GetBubbleSystem()
  if nil == BubbleSystem then
    return
  end
  if nil == self.InteractingObjectHandle then
    return
  end
  local InstanceID = self.InteractingObjectHandle.InteractingObjectInstanceID
  BubbleSystem:OnAssistantRemoved(InstanceID)
end

function lt_Common_AffinityAssistant_Instance:NotifyBubbleStateChange(LastState, CurrentState)
  local BubbleSystem = self:GetBubbleSystem()
  if nil == BubbleSystem then
    return
  end
  if nil == self.InteractingObjectHandle then
    return
  end
  local InstanceID = self.InteractingObjectHandle.InteractingObjectInstanceID
  BubbleSystem:OnAssistantStateChange(InstanceID, LastState, CurrentState)
end

function lt_Common_AffinityAssistant_Instance:RegisterToInstanceConflict()
  local ConflictModule = self.ParentSystem:GetOtherSubModule("InstanceConflict")
  if not ConflictModule then
    return
  end
  ConflictModule:SetOccupiedInfoByInteractingID("AffinityAssistant", self.InteractingEntityID)
end

function lt_Common_AffinityAssistant_Instance:RegisterActorTypePlotActorMapping()
  local ConflictModule = self.ParentSystem:GetOtherSubModule("InstanceConflict")
  if not ConflictModule then
    return
  end
  if self.PlotActorID and self.PlotActorID > 0 then
    local InteractingObjectModule = self.ParentSystem:GetOtherSubModule("InteractingObjectSubModule")
    if InteractingObjectModule then
      local actorTypeID = InteractingObjectModule:GetInteractingActorTypeIDByEntityID(self.InteractingEntityID)
      if actorTypeID and actorTypeID > 0 then
        ConflictModule:RegisterActorTypePlotActorMapping(actorTypeID, self.PlotActorID)
      end
    end
  end
end

function lt_Common_AffinityAssistant_Instance:UnregisterFromInstanceConflict()
  local ConflictModule = self.ParentSystem:GetOtherSubModule("InstanceConflict")
  if ConflictModule then
    ConflictModule:ClearOccupiedInfoByInteractingID(self.InteractingEntityID)
  end
end

function lt_Common_AffinityAssistant_Instance:GetInstanceActor()
  if self.InteractingObjectHandle == nil then
    return nil
  end
  if nil == self.InteractingObjectHandle.StateFlowItem then
    return nil
  end
  return self.InteractingObjectHandle.StateFlowItem.InteractingObjectActor
end

return lt_Common_AffinityAssistant_Instance
