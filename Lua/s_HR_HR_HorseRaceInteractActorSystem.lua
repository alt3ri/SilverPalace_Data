local s_HR_HR_HorseRaceInteractActorSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_HR_HR_HorseRaceInteractActorSystem:OnConstruct()
  local ItemTypeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HorseRaceItemType)
  if not ItemTypeTable then
    _SP.Logger.LogCfgError("C_HorseRaceItemType", nil, nil, "HorseRaceLog [Item] OnConstruct C_HorseRaceItemType table not found")
  end
  self.ItemTypeToInteractingID = {}
  self.ItemTypeToBuffID = {}
  for k, v in ipairs(ItemTypeTable or {}) do
    self.ItemTypeToInteractingID[k] = v.InteractingObjectID
    self.ItemTypeToBuffID[k] = v.BuffID
  end
  self.LoadingHandle = {}
  self.GameplayID = 0
  self.WaitingLoadObjectIDs = {}
  self.ItemTypeToLoadHandle = {}
  self.ItemTypeToItemList = {}
  self.InteractingInstanceIDToItemType = {}
  self.InteractingInstanceIDToObjectHandle = {}
  self.AliveInteractingHandles = {}
  self.PlayerInstanceID = 0
  self.RaceCharacterManager = nil
  self.HorseRacingConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HorseRaceConfig)
  if not self.HorseRacingConfig then
    _SP.Logger.LogCfgError("C_HorseRaceConfig", nil, nil, "HorseRaceLog [Item] OnConstruct C_HorseRaceConfig table not found")
  end
  self.HurdleInstanceIDToObjectHandle = {}
  self.HurdleInstanceIDToHintArea = {}
  self.NPCHurdleInstanceIDToHintArea = {}
  self.bInHintArea = false
  self.NPCInstanceIDToInHintArea = {}
  self.Delegate_PlayerApplyItem = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_HintAreaStateChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.InteractingInstanceIDToItemID = {}
end

function s_HR_HR_HorseRaceInteractActorSystem:OnInitialize()
  self.RaceCharacterManager = self.ParentSubModule:GetOtherSubModule("RaceCharacterManager")
  if not self.RaceCharacterManager then
    _SP.Logger.LogError("HorseRaceLog [Item] OnInitialize not found RaceCharacterManager")
  end
  self.HorseRaceTrackSystem = self.ParentSubModule:GetSubModuleSystem("HorseRaceTrackSystem")
end

function s_HR_HR_HorseRaceInteractActorSystem:OnActive()
  local HorseRaceGameplaySystem = self.ParentSubModule:GetSubModuleSystem("HorseRaceGameplaySystem")
  if HorseRaceGameplaySystem then
    self.PlayerInstanceID = HorseRaceGameplaySystem.PlayerInstanceID
  end
end

function s_HR_HR_HorseRaceInteractActorSystem:OnUnInitialize()
  self:ClearAllInteractActor()
  self.ItemTypeToInteractingID = nil
  self.LoadingHandle = nil
  self.GameplayID = 0
  self.WaitingLoadObjectIDs = nil
  self.InteractingInstanceIDToItemType = nil
  self.ItemTypeToItemList = nil
  self.InteractingInstanceIDToObjectHandle = nil
  self.AliveInteractingHandles = nil
  self.ItemTypeTable = nil
  self.RaceCharacterManager = nil
  self.HorseRacingConfig = nil
  self.HurdleInstanceIDToObjectHandle = nil
  self.HurdleInstanceIDToHintArea = nil
  self.NPCHurdleInstanceIDToHintArea = nil
  self.bInHintArea = false
  self.NPCInstanceIDToInHintArea = nil
  self.Delegate_PlayerApplyItem = nil
  self.Delegate_HintAreaStateChanged = nil
  self.InteractingInstanceIDToItemID = nil
  self.HorseRaceTrackSystem = nil
end

function s_HR_HR_HorseRaceInteractActorSystem:RestartRace()
  if self.HurdleInstanceIDToObjectHandle then
    for _, Handle in pairs(self.HurdleInstanceIDToObjectHandle) do
      if Handle and true ~= Handle and Handle.SendLogicEvent then
        Handle:SendLogicEvent("LogicKey_Restar")
      end
    end
  end
  if self.HurdleInstanceIDToHintArea and self.HurdleInstanceIDToObjectHandle then
    for InstanceID, _ in pairs(self.HurdleInstanceIDToObjectHandle) do
      self:CacheHurdleHintArea(InstanceID)
    end
  end
end

function s_HR_HR_HorseRaceInteractActorSystem:InitInteractingObject(GameplayID)
  self.GameplayID = GameplayID
  local TableName = {
    "C_HR_GameplayItem_",
    self.GameplayID
  }
  local InteractingObjectList = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType[table.concat(TableName)])
  if not InteractingObjectList then
    _SP.Logger.LogWarn("HorseRaceLog [Item] InitInteractingObject cant find ItemTable GameplayID=%d", GameplayID)
    local HorseRaceGameplaySystem = self.ParentSubModule:GetSubModuleSystem("HorseRaceGameplaySystem")
    if HorseRaceGameplaySystem then
      HorseRaceGameplaySystem:OnInteractingObjectCreateOver()
    end
    return
  end
  for i, v in ipairs(InteractingObjectList) do
    self.WaitingLoadObjectIDs[self.ItemTypeToInteractingID[v.Type]] = false
    if not self.ItemTypeToItemList[v.Type] then
      self.ItemTypeToItemList[v.Type] = {}
    end
    self.ItemTypeToItemList[v.Type][#self.ItemTypeToItemList[v.Type] + 1] = v
  end
  local InteractingSubModule = self.ParentSubModule.MainModule:GetSubModule("InteractingObjectSubModule")
  if InteractingSubModule then
    local InteractingLoadSystem = InteractingSubModule:GetSubModuleSystem("ObjectLoaderSystem")
    if nil == InteractingLoadSystem then
      _SP.Logger.LogWarn("HorseRaceLog [Item] InitInteractingObject InteractingLoadSystem is nil")
      return
    end
    for k, _ in pairs(self.WaitingLoadObjectIDs) do
      local LoadingHandle = InteractingLoadSystem:LoadInteractingObject(k, "HorseRaceInteractActor")
      LoadingHandle.OnLoadingOver:Bind(self, self.OnInteractingObjectLoadOver)
      self.ItemTypeToLoadHandle[k] = LoadingHandle
    end
  else
    _SP.Logger.LogError("HorseRaceLog [Item] InitInteractingObject InteractingObjectSubModule not found")
  end
end

function s_HR_HR_HorseRaceInteractActorSystem:OnInteractingObjectLoadOver(InteractingObjectTemplateID)
  self.WaitingLoadObjectIDs[InteractingObjectTemplateID] = true
  local HorseRaceGamePlaySystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPHorseRaceGamePlaySystem.StaticClass())
  for Type, InteractingID in pairs(self.ItemTypeToInteractingID) do
    if InteractingID == InteractingObjectTemplateID and self.ItemTypeToItemList[Type] ~= nil then
      for i, v in ipairs(self.ItemTypeToItemList[Type]) do
        local ItemType = self.ItemTypeToInteractingID[v.Type]
        local ObjectTransformUE = _SP.TypeConversion.NewTransform(_SP.BaseType.FVector:new(v.Location.x, v.Location.y, v.Location.z), _SP.BaseType.FRotator:new(v.Rotation.pitch, v.Rotation.yaw, v.Rotation.roll))
        local ObjectHandle = self.ItemTypeToLoadHandle[ItemType]:CreateLoadedInteractingObject(ObjectTransformUE, 0)
        if HorseRaceGamePlaySystem then
          HorseRaceGamePlaySystem:SetInteractingObjectParam(ObjectHandle.InteractingObjectInstanceID, v.Param)
        else
          _SP.Logger.LogError("HorseRaceLog [Item] OnInteractingObjectLoadOver HorseRaceGamePlaySystem not found")
        end
        ObjectHandle.Delegate_OnInteractingCreateOver:Bind(self, self.OnInteractingObjectCreateOver)
        self.ItemTypeToLoadHandle[ItemType].OnLoadingOver:UnBind()
        self.InteractingInstanceIDToItemType[ObjectHandle.InteractingObjectInstanceID] = v.Type
        self.InteractingInstanceIDToObjectHandle[ObjectHandle.InteractingObjectInstanceID] = ObjectHandle
        self.AliveInteractingHandles[ObjectHandle.InteractingObjectInstanceID] = ObjectHandle
        self.InteractingInstanceIDToItemID[ObjectHandle.InteractingObjectInstanceID] = v.ID
        if 9 == v.Type or 10 == v.Type then
          self.HurdleInstanceIDToObjectHandle[ObjectHandle.InteractingObjectInstanceID] = ObjectHandle
        end
        ObjectHandle.Delegate_OnInteractingStateChange:Bind(self, self.OnInteractingObjectStateChange)
      end
    end
  end
  for k, v in pairs(self.WaitingLoadObjectIDs) do
    if false == v then
      return
    end
  end
  self.WaitingLoadObjectIDs = nil
  self.ItemTypeToLoadHandle = nil
  self.ItemTypeToInteractingID = nil
  self.ItemTypeToItemList = nil
  _SP.Logger.Log("HorseRaceLog [Item] InteractingObject LoadFinish")
end

function s_HR_HR_HorseRaceInteractActorSystem:OnInteractingObjectCreateOver(InteractingObjectID)
  self:CacheHurdleHintArea(InteractingObjectID)
  if self.InteractingInstanceIDToObjectHandle[InteractingObjectID] then
    self.InteractingInstanceIDToObjectHandle[InteractingObjectID].Delegate_OnInteractingCreateOver:UnBind()
    self.InteractingInstanceIDToObjectHandle[InteractingObjectID] = true
  end
  for k, v in pairs(self.InteractingInstanceIDToObjectHandle) do
    if true ~= v then
      return
    end
  end
  if self.WaitingLoadObjectIDs ~= nil then
    _SP.Logger.Log("HorseRaceLog [Item] OnInteractingObjectCreateOver WaitingLoadObjectIDs is nil")
    return
  end
  self.InteractingInstanceIDToObjectHandle = nil
  local HorseRaceGameplaySystem = self.ParentSubModule:GetSubModuleSystem("HorseRaceGameplaySystem")
  if HorseRaceGameplaySystem then
    HorseRaceGameplaySystem:OnInteractingObjectCreateOver()
  else
    _SP.Logger.LogError("HorseRaceLog [Item] OnInteractingObjectCreateOver not found HorseRaceGameplaySystem")
  end
end

function s_HR_HR_HorseRaceInteractActorSystem:CacheHurdleHintArea(InteractingObjectID)
  local ItemType = self.InteractingInstanceIDToItemType and self.InteractingInstanceIDToItemType[InteractingObjectID]
  if 9 ~= ItemType and 10 ~= ItemType then
    return
  end
  if not (self.HurdleInstanceIDToHintArea and self.NPCHurdleInstanceIDToHintArea and self.HurdleInstanceIDToObjectHandle) or not self.HorseRacingConfig then
    return
  end
  local HurdleHandle = self.HurdleInstanceIDToObjectHandle[InteractingObjectID]
  if not (HurdleHandle and true ~= HurdleHandle and HurdleHandle.StateFlowItem) or not HurdleHandle.StateFlowItem.InteractingObjectActor then
    return
  end
  local HintAreaDis, HintAreaLength, HintAreaWidth, NPCHintAreaDis, NPCHintAreaLength, NPCHintAreaWidth
  if 9 == ItemType then
    HintAreaDis = self.HorseRacingConfig.LowHurdlesHintAreaDis
    HintAreaLength = self.HorseRacingConfig.LowHurdlesHintAreaLength
    HintAreaWidth = self.HorseRacingConfig.LowHurdlesHintAreaWidth
    NPCHintAreaDis = self.HorseRacingConfig.NPCLowHurdlesHintAreaDis
    NPCHintAreaLength = self.HorseRacingConfig.NPCLowHurdlesHintAreaLength
    NPCHintAreaWidth = self.HorseRacingConfig.NPCLowHurdlesHintAreaWidth
  else
    HintAreaDis = self.HorseRacingConfig.HightHurdlesHintAreaDis
    HintAreaLength = self.HorseRacingConfig.HightHurdlesHintAreaLength
    HintAreaWidth = self.HorseRacingConfig.HightHurdlesHintAreaWidth
    NPCHintAreaDis = self.HorseRacingConfig.NPCHightHurdlesHintAreaDis
    NPCHintAreaLength = self.HorseRacingConfig.NPCHightHurdlesHintAreaLength
    NPCHintAreaWidth = self.HorseRacingConfig.NPCHightHurdlesHintAreaWidth
  end
  local HurdleActor = HurdleHandle.StateFlowItem.InteractingObjectActor
  local HurdleLocation = HurdleActor:K2_GetActorLocation()
  local HurdleRotation = HurdleActor:K2_GetActorRotation()
  local ForwardVec = UE.UKismetMathLibrary.GetForwardVector(HurdleRotation)
  local RightVec = UE.UKismetMathLibrary.GetRightVector(HurdleRotation)
  if HintAreaDis and HintAreaLength and HintAreaWidth then
    local HalfLength = HintAreaLength * 0.5
    local HalfWidth = HintAreaWidth * 0.5
    self.HurdleInstanceIDToHintArea[InteractingObjectID] = {
      CenterX = HurdleLocation.X - ForwardVec.X * HintAreaDis,
      CenterY = HurdleLocation.Y - ForwardVec.Y * HintAreaDis,
      CenterZ = HurdleLocation.Z,
      ForwardX = ForwardVec.X,
      ForwardY = ForwardVec.Y,
      RightX = RightVec.X,
      RightY = RightVec.Y,
      Yaw = HurdleRotation.Yaw,
      HalfLength = HalfLength,
      HalfWidth = HalfWidth,
      BroadPhaseRadiusSquared = HalfLength * HalfLength + HalfWidth * HalfWidth
    }
  end
  if NPCHintAreaDis and NPCHintAreaLength and NPCHintAreaWidth then
    local NPCHalfLength = NPCHintAreaLength * 0.5
    local NPCHalfWidth = NPCHintAreaWidth * 0.5
    self.NPCHurdleInstanceIDToHintArea[InteractingObjectID] = {
      CenterX = HurdleLocation.X - ForwardVec.X * NPCHintAreaDis,
      CenterY = HurdleLocation.Y - ForwardVec.Y * NPCHintAreaDis,
      CenterZ = HurdleLocation.Z,
      ForwardX = ForwardVec.X,
      ForwardY = ForwardVec.Y,
      RightX = RightVec.X,
      RightY = RightVec.Y,
      Yaw = HurdleRotation.Yaw,
      HalfLength = NPCHalfLength,
      HalfWidth = NPCHalfWidth,
      BroadPhaseRadiusSquared = NPCHalfLength * NPCHalfLength + NPCHalfWidth * NPCHalfWidth
    }
  end
end

function s_HR_HR_HorseRaceInteractActorSystem:OnInteractingObjectStateChange(ID, LastState, CurrentState)
  local itemType = self.InteractingInstanceIDToItemType[ID]
  if 1 == CurrentState and (9 == itemType or 10 == itemType) and self.RaceCharacterManager then
    if not self.HorseRacingConfig then
      _SP.Logger.LogWarn(string.format("HorseRaceLog [Item] OnInteractingObjectStateChange HorseRacingConfig is nil ID=%d", ID))
      return
    end
    local hurdlesHeight
    if 9 == itemType then
      hurdlesHeight = tonumber(self.HorseRacingConfig.LowHurdlesHeight)
    else
      hurdlesHeight = tonumber(self.HorseRacingConfig.HightHurdlesHeight)
    end
    local InteractingSubModule = self.ParentSubModule.MainModule:GetSubModule("InteractingObjectSubModule")
    local hurdleTransform
    if InteractingSubModule then
      hurdleTransform = InteractingSubModule:GetInteractingObjectTransform(ID)
    end
    local TargetInstanceID = self.PlayerInstanceID
    local TargetHorseLocation = self.RaceCharacterManager:GetHurdleCheckPoint(TargetInstanceID)
    local TargetDistanceSq
    if TargetHorseLocation and hurdleTransform then
      local dx = TargetHorseLocation.X - hurdleTransform.Translation.X
      local dy = TargetHorseLocation.Y - hurdleTransform.Translation.Y
      local dz = TargetHorseLocation.Z - hurdleTransform.Translation.Z
      TargetDistanceSq = dx * dx + dy * dy + dz * dz
    end
    local HorseRaceModule = _SP.ModuleManager:GetSubModule("HorseRaceGameplay")
    if HorseRaceModule and hurdleTransform then
      local PlayerProcess = HorseRaceModule:GetAllPlayerRacePathProcess()
      for _, RacePathProcess in pairs(PlayerProcess) do
        if not RacePathProcess.IsPlayer then
          local NPCInstanceID = RacePathProcess.InstanceID
          local NPCHorseLocation = self.RaceCharacterManager:GetHurdleCheckPoint(NPCInstanceID)
          if NPCHorseLocation then
            local dx = NPCHorseLocation.X - hurdleTransform.Translation.X
            local dy = NPCHorseLocation.Y - hurdleTransform.Translation.Y
            local dz = NPCHorseLocation.Z - hurdleTransform.Translation.Z
            local NPCDistanceSq = dx * dx + dy * dy + dz * dz
            if not TargetDistanceSq or TargetDistanceSq > NPCDistanceSq then
              TargetInstanceID = NPCInstanceID
              TargetHorseLocation = NPCHorseLocation
              TargetDistanceSq = NPCDistanceSq
            end
          end
        end
      end
    end
    if TargetHorseLocation and hurdleTransform and hurdlesHeight then
      local horseHeight = TargetHorseLocation.Z - hurdleTransform.Translation.Z
      local hurdleHandle = self.HurdleInstanceIDToObjectHandle[ID]
      if hurdleHandle then
        if hurdlesHeight < horseHeight then
          hurdleHandle:SendLogicEvent("Logickey_SuccessCross")
          _SP.Logger.Log("HorseRaceLog [Item] OnInteractingObjectStateChange SuccessCross")
          self.HorseRaceTrackSystem:SendInteractive(self.InteractingInstanceIDToItemID[ID], self.InteractingInstanceIDToItemType[ID], 1)
        else
          local LocalHorseLoc = hurdleTransform:InverseTransformPositionNoScale(TargetHorseLocation)
          self.HorseRaceTrackSystem:SendInteractive(self.InteractingInstanceIDToItemID[ID], self.InteractingInstanceIDToItemType[ID], 0)
          _SP.Logger.Log("HorseRaceLog [Item] OnInteractingObjectStateChange FaildCross")
          if TargetInstanceID == self.PlayerInstanceID then
            if LocalHorseLoc.X > 0 then
              hurdleHandle:SendLogicEvent("Logickey_FaildCross_Back")
            else
              hurdleHandle:SendLogicEvent("Logickey_FaildCross_Front")
            end
          elseif LocalHorseLoc.X > 0 then
            hurdleHandle:SendLogicEvent("Logickey_FaildCross_Front")
          else
            hurdleHandle:SendLogicEvent("Logickey_FaildCross_Back")
          end
          if self.HurdleInstanceIDToHintArea then
            self.HurdleInstanceIDToHintArea[ID] = nil
          end
          if self.NPCHurdleInstanceIDToHintArea then
            self.NPCHurdleInstanceIDToHintArea[ID] = nil
          end
        end
        local HurdleResult = UE.FHurdleResult()
        HurdleResult.barrierHeight = hurdlesHeight
        HurdleResult.Result = hurdlesHeight < horseHeight
        self.RaceCharacterManager:NotifyHurdleResult(TargetInstanceID, HurdleResult)
      end
    end
    return
  end
  if (0 == LastState or 1 == LastState) and CurrentState >= 1 and self.InteractingInstanceIDToItemType[ID] and self.RaceCharacterManager and self.ItemTypeToBuffID[self.InteractingInstanceIDToItemType[ID]] > 0 then
    local InteractingSubModule = self.ParentSubModule.MainModule:GetSubModule("InteractingObjectSubModule")
    if not InteractingSubModule then
      _SP.Logger.LogError("HorseRaceLog [Item] OnInteractingObjectStateChange InteractingObjectSubModule not found")
      return
    end
    local InteractingObjectLocation = InteractingSubModule:GetInteractingObjectActorLocation(ID)
    local NearestInstanceID, NearestDistanceSquared
    local AllPlayerRacePathProcess = self.ParentSubModule:GetAllPlayerRacePathProcess()
    for _, RacePathProcess in pairs(AllPlayerRacePathProcess) do
      local InstanceID = RacePathProcess.InstanceID
      local RaceCharacterLocation = self.RaceCharacterManager:GetRaceCharacterLocation(InstanceID)
      if RaceCharacterLocation then
        local DeltaX = RaceCharacterLocation.X - InteractingObjectLocation.X
        local DeltaY = RaceCharacterLocation.Y - InteractingObjectLocation.Y
        local DeltaZ = RaceCharacterLocation.Z - InteractingObjectLocation.Z
        local DistanceSquared = DeltaX * DeltaX + DeltaY * DeltaY + DeltaZ * DeltaZ
        if not NearestDistanceSquared or NearestDistanceSquared > DistanceSquared then
          NearestInstanceID = InstanceID
          NearestDistanceSquared = DistanceSquared
        end
      end
    end
    if not NearestInstanceID then
      return
    end
    local ItemType = self.InteractingInstanceIDToItemType[ID]
    local BuffID = self.ItemTypeToBuffID[ItemType]
    _SP.Logger.Log(string.format("HorseRaceLog [Item] ApplyBuff InstanceID=%d BuffID=%d", NearestInstanceID, BuffID))
    self.RaceCharacterManager:ApplyBuff(NearestInstanceID, BuffID)
    if NearestInstanceID == self.PlayerInstanceID then
      self.Delegate_PlayerApplyItem:Broadcast(ItemType)
    end
    self.HorseRaceTrackSystem:SendInteractive(self.InteractingInstanceIDToItemID[ID], ItemType, 1)
  end
end

function s_HR_HR_HorseRaceInteractActorSystem:OnCoreTick()
  local bNewInHintArea = false
  if self.HurdleInstanceIDToHintArea and self.RaceCharacterManager then
    local horseCheckLocation = self.RaceCharacterManager:GetHurdleCheckPoint(self.PlayerInstanceID)
    if horseCheckLocation then
      for _, HintArea in pairs(self.HurdleInstanceIDToHintArea) do
        local DeltaX = horseCheckLocation.X - HintArea.CenterX
        local DeltaY = horseCheckLocation.Y - HintArea.CenterY
        local DistSquared2D = DeltaX * DeltaX + DeltaY * DeltaY
        if DistSquared2D <= HintArea.BroadPhaseRadiusSquared then
          local LocalForward = DeltaX * HintArea.ForwardX + DeltaY * HintArea.ForwardY
          local LocalRight = DeltaX * HintArea.RightX + DeltaY * HintArea.RightY
          if math.abs(LocalForward) <= HintArea.HalfLength and math.abs(LocalRight) <= HintArea.HalfWidth then
            bNewInHintArea = true
            break
          end
        end
      end
    end
  end
  if bNewInHintArea ~= self.bInHintArea then
    self.bInHintArea = bNewInHintArea
    if self.Delegate_HintAreaStateChanged then
      self.Delegate_HintAreaStateChanged:Broadcast(bNewInHintArea)
    end
  end
  local HorseRaceGameplaySystem = self.ParentSubModule:GetSubModuleSystem("HorseRaceGameplaySystem")
  if HorseRaceGameplaySystem and HorseRaceGameplaySystem.NPCInfoList and self.NPCHurdleInstanceIDToHintArea and self.RaceCharacterManager then
    for _, NPCInfo in ipairs(HorseRaceGameplaySystem.NPCInfoList) do
      if NPCInfo.InstanceID and 0 ~= NPCInfo.InstanceID then
        local bNPCInHintArea = false
        local NPCCheckLocation = self.RaceCharacterManager:GetHurdleCheckPoint(NPCInfo.InstanceID)
        if NPCCheckLocation then
          for _, HintArea in pairs(self.NPCHurdleInstanceIDToHintArea) do
            local DeltaX = NPCCheckLocation.X - HintArea.CenterX
            local DeltaY = NPCCheckLocation.Y - HintArea.CenterY
            local DistSquared2D = DeltaX * DeltaX + DeltaY * DeltaY
            if DistSquared2D <= HintArea.BroadPhaseRadiusSquared then
              local LocalForward = DeltaX * HintArea.ForwardX + DeltaY * HintArea.ForwardY
              local LocalRight = DeltaX * HintArea.RightX + DeltaY * HintArea.RightY
              if math.abs(LocalForward) <= HintArea.HalfLength and math.abs(LocalRight) <= HintArea.HalfWidth then
                bNPCInHintArea = true
                break
              end
            end
          end
        end
        local bLastNPCInHintArea = self.NPCInstanceIDToInHintArea[NPCInfo.InstanceID] or false
        if bLastNPCInHintArea ~= bNPCInHintArea then
          local NewSpaceState = UE.FRaceSpaceState()
          NewSpaceState.bInJumpArea = bNPCInHintArea
          self.RaceCharacterManager:UpdateRaceCharacterSpaceState(NPCInfo.InstanceID, NewSpaceState)
        end
        self.NPCInstanceIDToInHintArea[NPCInfo.InstanceID] = bNPCInHintArea
      end
    end
  end
  if self.bDebug == true and self.RaceCharacterManager and self.HorseRacingConfig then
    local horseCheckLocation = self.RaceCharacterManager:GetHurdleCheckPoint(self.PlayerInstanceID)
    if not horseCheckLocation then
      return
    end
    local PlayerCheckLocOffset = UE.FVector(0, 0, 0)
    local PlayerCheckRadius = 0
    PlayerCheckLocOffset.X = self.HorseRacingConfig.HorseHurdlesCheckCenterOffsetX
    PlayerCheckLocOffset.Y = self.HorseRacingConfig.HorseHurdlesCheckCenterOffsetY
    PlayerCheckLocOffset.Z = self.HorseRacingConfig.HorseHurdlesCheckCenterOffsetZ
    PlayerCheckRadius = tonumber(self.HorseRacingConfig.HorseHurdlesCheckRadius)
    local PlayerTransform = self.RaceCharacterManager:GetRaceCharacterTransform(self.PlayerInstanceID)
    if not PlayerTransform then
      return
    end
    local WorldOffset = PlayerTransform:TransformVectorNoScale(PlayerCheckLocOffset)
    horseCheckLocation = horseCheckLocation + WorldOffset
    UE.UKismetSystemLibrary.DrawDebugSphere(_SP.GetWorld(), horseCheckLocation, PlayerCheckRadius)
    if self.HurdleInstanceIDToObjectHandle and self.InteractingInstanceIDToItemType then
      local HighHurdleColor = UE.FLinearColor(0.0, 0.5, 1.0, 1.0)
      local LowHurdleColor = UE.FLinearColor(0.2, 1.0, 0.2, 1.0)
      local BoxHalfHeight = 50
      for InstanceID, ObjectHandle in pairs(self.HurdleInstanceIDToObjectHandle) do
        local ItemType = self.InteractingInstanceIDToItemType[InstanceID]
        if (9 == ItemType or 10 == ItemType) and nil ~= ObjectHandle and true ~= ObjectHandle and nil ~= ObjectHandle.StateFlowItem and nil ~= ObjectHandle.StateFlowItem.InteractingObjectActor then
          local HurdleActor = ObjectHandle.StateFlowItem.InteractingObjectActor
          local HurdleLocation = HurdleActor:K2_GetActorLocation()
          local HurdleRotation = HurdleActor:K2_GetActorRotation()
          local ForwardVec = UE.UKismetMathLibrary.GetForwardVector(HurdleRotation)
          local HintAreaDis, HintAreaLength, HintAreaWidth, HintColor
          if 9 == ItemType then
            HintAreaDis = tonumber(self.HorseRacingConfig.LowHurdlesHintAreaDis)
            HintAreaLength = self.HorseRacingConfig.LowHurdlesHintAreaLength
            HintAreaWidth = self.HorseRacingConfig.LowHurdlesHintAreaWidth
            HintColor = LowHurdleColor
          else
            HintAreaDis = tonumber(self.HorseRacingConfig.HightHurdlesHintAreaDis)
            HintAreaLength = self.HorseRacingConfig.HightHurdlesHintAreaLength
            HintAreaWidth = self.HorseRacingConfig.HightHurdlesHintAreaWidth
            HintColor = HighHurdleColor
          end
          if HintAreaDis and HintAreaLength and HintAreaWidth then
            local HintAreaCenter = HurdleLocation + -ForwardVec * HintAreaDis
            local HintAreaExtent = UE.FVector(HintAreaLength * 0.5, HintAreaWidth * 0.5, BoxHalfHeight)
            UE.UKismetSystemLibrary.DrawDebugBox(_SP.GetWorld(), HintAreaCenter, HintAreaExtent, HintColor, HurdleRotation, 0, 2)
          end
        end
      end
    end
    if self.HurdleInstanceIDToHintArea then
      local DetectionInsideColor = UE.FLinearColor(1.0, 0.2, 0.2, 1.0)
      local DetectionOutsideColor = UE.FLinearColor(1.0, 1.0, 0.2, 1.0)
      local DetectionHalfHeight = 500
      local DetectionColor
      if self.bInHintArea then
        DetectionColor = DetectionInsideColor
      else
        DetectionColor = DetectionOutsideColor
      end
      for _, HintArea in pairs(self.HurdleInstanceIDToHintArea) do
        local DetectionCenter = UE.FVector(HintArea.CenterX, HintArea.CenterY, HintArea.CenterZ)
        local DetectionExtent = UE.FVector(HintArea.HalfLength, HintArea.HalfWidth, DetectionHalfHeight)
        local DetectionRotation = UE.FRotator(0, HintArea.Yaw, 0)
        UE.UKismetSystemLibrary.DrawDebugBox(_SP.GetWorld(), DetectionCenter, DetectionExtent, DetectionColor, DetectionRotation, 0, 2)
      end
    end
  end
end

function s_HR_HR_HorseRaceInteractActorSystem:ClearAllInteractActor()
  if not self.AliveInteractingHandles then
    return
  end
  for _, ObjectHandle in pairs(self.AliveInteractingHandles) do
    if ObjectHandle.Delegate_OnInteractingStateChange then
      ObjectHandle.Delegate_OnInteractingStateChange:UnBind()
    end
    ObjectHandle:DestroyInteractingObject()
  end
  self.AliveInteractingHandles = nil
  self.InteractingInstanceIDToObjectHandle = nil
  self.HurdleInstanceIDToObjectHandle = nil
  self.HurdleInstanceIDToHintArea = nil
  self.NPCHurdleInstanceIDToHintArea = nil
end

return s_HR_HR_HorseRaceInteractActorSystem
