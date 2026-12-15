local s_Common_InitialCoordinator = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_Common_InitialCoordinator:OnConstruct(WaitingList)
  _SP.Logger.Log(string.format("s_Common_InitialCoordinator:OnInitialize"))
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.SpawnTransformList = {}
  self.bActive = false
  self.AutoStandUpExitTimer = nil
  self.PerformGameEffectID = nil
  self.bSavePointUseGameEffect = false
  self.BornType = nil
  self.bInitialSpawnResolved = false
end

function s_Common_InitialCoordinator:OnInitializeNetworkData(WaitingList)
  self:ClearInitializeNetworkDataWaiting()
  self.bInitialSpawnResolved = false
  if not _SP.NetWork:IsNetMode() then
    _SP.Logger.Log(string.format("s_Common_InitialCoordinator:OnInitializeNetworkData, Not NetMode, Skip"))
    self.bInitialSpawnResolved = true
    return
  end
  local FinishEnterMapMsg = self.ParentSubModule.SubSystems.EnterMapCore.FinishEnterMapMsg
  if nil == FinishEnterMapMsg then
    _SP.Logger.LogError(string.format("s_Common_InitialCoordinator:OnInitializeNetworkData, FinishEnterMapMsg is nil"))
    self.bInitialSpawnResolved = true
    return
  end
  self.PendingFinishEnterMapMsg = FinishEnterMapMsg
  self.InitializeNetworkDataWaitingHandle = WaitingList:RegisterWaitingList("InitialCoordinator_TaskPersistentData")
  local TaskModule = self:GetOtherSubModule("GameTaskSystem")
  local TaskInfoSystem = TaskModule and TaskModule:GetSubModuleSystem("TaskInfoSystem")
  self.InitialTaskInfoSystem = TaskInfoSystem
  if nil ~= TaskInfoSystem then
    self.OnGetTaskListBindID = TaskInfoSystem.MultiCastDelegate_OnGetTaskList:Register(self, self.TryCompleteInitializeNetworkData, WaitingList)
  end
  self:TryCompleteInitializeNetworkData(true, WaitingList)
end

function s_Common_InitialCoordinator:TryCompleteInitializeNetworkData(_, WaitingList)
  local FinishEnterMapMsg = self.PendingFinishEnterMapMsg
  if nil == FinishEnterMapMsg then
    return
  end
  local TaskInfoSystem = self.InitialTaskInfoSystem
  if nil ~= TaskInfoSystem and not TaskInfoSystem.bHaveGetTaskList then
    return
  end
  self.PendingFinishEnterMapMsg = nil
  self:PrepareInitialCoordinatorInitData(FinishEnterMapMsg)
  self.bInitialSpawnResolved = true
  _SP.Logger.Log(string.format("s_Common_InitialCoordinator:TryCompleteInitializeNetworkData, InitialSpawnResolved FinalSpawnTransform=%s", tostring(self.FinalSpawnTransform)))
  local RegionTransition = self:GetSubModuleOtherSystem("RegionTransition")
  RegionTransition:CorrectMapID(WaitingList)
  self:RefreshSubLevelInitInfo(WaitingList)
  local FinalSpawnTransform = self.FinalSpawnTransform
  if nil ~= FinalSpawnTransform then
    self.SpawnLocation = _SP.TypeConversion.toLuaVector(FinalSpawnTransform.Translation)
    self.SpawnRotator = _SP.TypeConversion.toLuaRotator(FinalSpawnTransform.Rotation:ToRotator())
  end
  if nil ~= FinalSpawnTransform and self.bActive then
    local RoleManager = self.ParentSubModule.MainModule.SubModules.RoleManager
    if RoleManager then
      RoleManager:SetCharacterTransform(FinalSpawnTransform)
    else
      _SP.Logger.LogWarn(string.format("Set Character Transform failed!"))
    end
  end
  local InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= InstanceSystem and nil ~= FinalSpawnTransform then
    InstanceSystem:UpdateSourcePosition(FinalSpawnTransform.Translation)
    InstanceSystem:UpdateSourceRotator(FinalSpawnTransform.Rotation:ToRotator())
  else
    _SP.Logger.Log(string.format("s_Common_InitialCoordinator:OnInitializeNetworkData, InstanceSystem not found"))
  end
  self:ClearInitializeNetworkDataWaiting()
end

function s_Common_InitialCoordinator:RefreshSubLevelInitInfo(WaitingList)
  if self.FinalSpawnTransform == nil then
    return
  end
  if nil ~= self.OnUpdateMapSublevelFinishHandle then
    _SP.Logger.LogWarning("s_Common_InitialCoordinator:RefreshSubLevelInitInfo, OnUpdateMapSublevelFinishHandle is valid")
    self:ClearUpdateMapSublevelFinishHandle()
  end
  local SubLevelStreamingModule = _SP.ModuleManager:GetSubModule("SubLevelStreaming")
  if SubLevelStreamingModule then
    local MapID = self.ParentSubModule.SubSystems.EnterMapCore:GetCurrentMapID()
    local WaitingListHandle = WaitingList:RegisterWaitingList("WaitForUpdateSubLevel")
    self.OnUpdateMapSublevelFinishHandle = SubLevelStreamingModule:RegisterUpdateSubLevelInitInfoFinish(self, self.OnUpdateSubLevelInitInfoFinish, WaitingListHandle)
    SubLevelStreamingModule:RequestUpdateSubLevelInitInfo(MapID, self.FinalSpawnTransform)
  end
end

function s_Common_InitialCoordinator:OnUpdateSubLevelInitInfoFinish(InWaitingListHandle)
  _SP.Logger.Log("s_Common_RegionTransition:OnUpdateSubLevelInitInfoFinish")
  InWaitingListHandle:OnWaitingOver()
  self:ClearUpdateMapSublevelFinishHandle()
end

function s_Common_InitialCoordinator:ClearUpdateMapSublevelFinishHandle()
  local SubLevelStreamingModule = _SP.ModuleManager:GetSubModule("SubLevelStreaming")
  if SubLevelStreamingModule and self.OnUpdateMapSublevelFinishHandle ~= nil then
    SubLevelStreamingModule:UnregisterUpdateSubLevelInitInfoFinish(self.OnUpdateMapSublevelFinishHandle)
    self.OnUpdateMapSublevelFinishHandle = nil
  end
end

function s_Common_InitialCoordinator:ClearInitializeNetworkDataWaiting()
  self.PendingFinishEnterMapMsg = nil
  local TaskInfoSystem = self.InitialTaskInfoSystem
  if nil ~= TaskInfoSystem and nil ~= self.OnGetTaskListBindID then
    TaskInfoSystem.MultiCastDelegate_OnGetTaskList:UnRegister(self.OnGetTaskListBindID)
  end
  self.OnGetTaskListBindID = nil
  self.InitialTaskInfoSystem = nil
  local WaitingHandle = self.InitializeNetworkDataWaitingHandle
  self.InitializeNetworkDataWaitingHandle = nil
  if nil ~= WaitingHandle then
    WaitingHandle:OnWaitingOver()
  end
end

function s_Common_InitialCoordinator:OnClear(WaitingList)
  self:ClearInitializeNetworkDataWaiting()
end

function s_Common_InitialCoordinator:OnInitialize(WaitingList)
  if self.BornType == _SP.MsgEnum.EnmBornPosType.ENM_BORN_SAVE_POINT then
    local RoleManager = self.ParentSubModule.MainModule.SubModules.RoleManager
    if RoleManager and self.PerformGameEffectID ~= nil then
      RoleManager:RequestObserveGameEffectPreload(self.PerformGameEffectID)
      _SP.Logger.Log(string.format("s_Common_InitialCoordinator:OnInitialize, Preload GameEffect"))
    end
  end
  self.GlobalTimeModule = self:GetOtherSubModule("GlobalTime")
  self.bSpawnLITransitionPending = false
  if self.FinalSpawnTransform then
    local WorldRegionSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPWorldRegionSystem.StaticClass())
    if WorldRegionSystemUE then
      self.bSpawnLITransitionPending = WorldRegionSystemUE:TryBeginPlayerLITransitionWithParam(self.FinalSpawnTransform.Translation, true)
      _SP.Logger.Log(string.format("[SP_LI_GI]s_Common_InitialCoordinator:OnInitialize,bSpawnLITransitionPending : %s  Transform : %s", tostring(self.bSpawnLITransitionPending), tostring(self.FinalSpawnTransform.Translation)))
      if self.bSpawnLITransitionPending then
        _SP.Logger.Log(string.format("[SP_LI_GI]s_Common_InitialCoordinator:OnInitialize,CommitPlayerLITransition "))
        WorldRegionSystemUE:CommitPlayerLITransition(self.FinalSpawnTransform.Translation)
      end
    end
  end
  self.bSpawnLITransitionPending = false
end

function s_Common_InitialCoordinator:OnActive(WaitingList)
  local WorldRegionSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPWorldRegionSystem.StaticClass())
  if WorldRegionSystemUE then
    WorldRegionSystemUE:ClearSpawnInfo()
  end
  local bShouldPerformSavePointGetUp = self:ShouldPerformSavePointGetUp()
  if bShouldPerformSavePointGetUp then
    self:PrepareSavePointGameEffectTransform()
  end
  if bShouldPerformSavePointGetUp then
    _SP.Logger.Log("[WorldRegion] s_Common_InitialCoordinator:OnActive, Perform Begin")
    self:PlayPerformGameEffect()
    self.PerformGameEffectID = nil
  end
  if self.BornType == _SP.MsgEnum.EnmBornPosType.ENM_BORN_POSITION then
    _SP.CameraSystem:ResetCameraRotation()
  end
end

function s_Common_InitialCoordinator:OnUnInitialize()
  _SP.Logger.Log(string.format("s_Common_InitialCoordinator:OnUnInitialize"))
  self:ClearInitializeNetworkDataWaiting()
  self:ClearAutoStandUpExitTimer()
  self:ClearUpdateMapSublevelFinishHandle()
  self.SpawnTransformList = {}
  self.bActive = false
  self.PerformGameEffectID = nil
  self.bSavePointUseGameEffect = false
  self.bSpawnLITransitionPending = false
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
  self.CoreTickHandle = nil
  self.BornType = nil
  self.GlobalTimeModule = nil
end

function s_Common_InitialCoordinator:ShouldPerformSavePointGetUp()
  if self.BornType ~= _SP.MsgEnum.EnmBornPosType.ENM_BORN_SAVE_POINT then
    return false
  end
  local LocationPointModule = self.ParentSubModule:GetOtherSubModule("LocationPointModule")
  if nil == LocationPointModule or not LocationPointModule:HasSavePointLoginGameEffect(self.SavePointID) then
    return false
  end
  local CurrentMapData = self.ParentSubModule:GetCurrentMapData()
  if nil == CurrentMapData or 0 == CurrentMapData.bManipulateRole then
    return false
  end
  local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if nil ~= ScenarioModule then
    local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
    if nil ~= ScenarioSys and ScenarioSys.bInGameplaySystemControl then
      return false
    end
  end
  return true
end

function s_Common_InitialCoordinator:OnCoreTick(DeltaTime)
  local RawDeltaTime = DeltaTime
  if self.GlobalTimeModule then
    local a = self.GlobalTimeModule:QueryCurrentDilationValue()
    DeltaTime = DeltaTime * a
  end
  if self.PerformingTimer ~= nil then
    self.PerformingTimer:TickEvent(DeltaTime)
  end
  if nil ~= self.AutoStandUpExitTimer then
    self.AutoStandUpExitTimer:TickEvent(RawDeltaTime)
  end
end

function s_Common_InitialCoordinator:StartAutoStandUpExitTimer()
  self:ClearAutoStandUpExitTimer()
  self.AutoStandUpExitTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent):New()
  self.AutoStandUpExitTimer:Bind(self, self.OnAutoStandUpExitTimerFinished)
  self.AutoStandUpExitTimer:Start(true, 1.0)
end

function s_Common_InitialCoordinator:OnAutoStandUpExitTimerFinished()
  local RoleManager = self.ParentSubModule.MainModule.SubModules.RoleManager
  if nil == RoleManager then
    _SP.Logger.LogWarn("[WorldRegion][AutoStandUp] s_Common_InitialCoordinator:OnAutoStandUpExitTimerFinished, RoleManager is nil")
    return
  end
  _SP.Logger.LogFormat("[WorldRegion][AutoStandUp] s_Common_InitialCoordinator:OnAutoStandUpExitTimerFinished")
  local InteractionState = UE.USPSystemFunctionLibrary.GetPlayerInteractionState(_SP.OwningGameInstance)
  if InteractionState == UE.ECharacterInteractionState.SitChair then
    self:ClearAutoStandUpExitTimer()
    _SP.Logger.LogWithGFrameNumber("[WorldRegion][AutoStandUp] s_Common_InitialCoordinator:OnAutoStandUpExitTimerFinished: TryExitSitChair")
    RoleManager:TryExitSitChair()
  end
end

function s_Common_InitialCoordinator:ClearAutoStandUpExitTimer()
  local AutoStandUpExitTimer = self.AutoStandUpExitTimer
  self.AutoStandUpExitTimer = nil
  if nil ~= AutoStandUpExitTimer then
    _SP.Logger.Log("[WorldRegion][AutoStandUp] s_Common_InitialCoordinator:ClearAutoStandUpExitTimer")
    AutoStandUpExitTimer:Reset()
    AutoStandUpExitTimer:UnBind()
  end
end

function s_Common_InitialCoordinator:PrepareSpawnTransform(InMsg)
  _SP.Logger.Log(string.format("s_Common_InitialCoordinator:PrepareSpawnTransform"))
  local LocationPointModule = self.ParentSubModule:GetOtherSubModule("LocationPointModule")
  local SavePointSystem = LocationPointModule:GetSubModuleSystem("SavePoint")
  local SavePointID = SavePointSystem:SelectStartSavePoint(InMsg)
  local SavePointSpawnTransform = SavePointSystem:GetSpawnTransformFromSavePoint(SavePointID)
  local TeleportPointSystem = LocationPointModule:GetSubModuleSystem("TeleportPoint")
  local TeleportPointID = InMsg.teleport_id
  local TeleportPointSpawnTransform = TeleportPointSystem:GetSpawnTransformFromTeleportPoint(TeleportPointID)
  self:SetBornType(InMsg.born_pos_type)
  self.SpawnTransformList[self.ParentSubModule.SubModuleConfig.SpawnTransformSourceType.SavePoint] = SavePointSpawnTransform
  self.SpawnTransformList[self.ParentSubModule.SubModuleConfig.SpawnTransformSourceType.TeleportPoint] = TeleportPointSpawnTransform
  self.SpawnTransformList[self.ParentSubModule.SubModuleConfig.SpawnTransformSourceType.LastPosition] = self:PackTransformFromServerPosition(InMsg.last_logout_location, InMsg.rotation)
  local MapData = self.ParentSubModule:GetMapDataForID(InMsg.map_id)
  self.SpawnTransformList[self.ParentSubModule.SubModuleConfig.SpawnTransformSourceType.MapDefault] = self:PackTransformFromMapData(MapData)
  local TargetSpawnTransform = self:GetSpawnTransform()
  return self.BornType, TargetSpawnTransform
end

function s_Common_InitialCoordinator:PrepareInitialCoordinatorInitData(FinishEnterMapMsg)
  self.CurrentMapData = self.ParentSubModule.SubSystems.EnterMapCore:GetCurrentMapData()
  if self.CurrentMapData == nil then
    _SP.Logger.LogWarn(string.format("s_Common_InitialCoordinator:PrepareInitialCoordinatorInitData, CurrentMapData is nil"))
    return
  end
  local WorldRegionSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPWorldRegionSystem.StaticClass())
  if not WorldRegionSystemUE then
    _SP.Logger.LogWarn(string.format("s_Common_InitialCoordinator:PrepareInitialCoordinatorInitData, WorldRegionSystemUE is nil"))
    return
  end
  local bIsValidSpawnInfo = WorldRegionSystemUE:IsSpawnInfoValid()
  if true == bIsValidSpawnInfo then
    local _, BornType = WorldRegionSystemUE:GetBornType()
    local _, SpawnTransform = WorldRegionSystemUE:GetSpawnTransform()
    local _, SavePointID = WorldRegionSystemUE:GetSpawnSavePoint()
    local _, TeleportPointID = WorldRegionSystemUE:GetSpawnTeleportPoint()
    self.BornType = BornType
    self.FinalSpawnTransform = SpawnTransform
    self.SavePointID = SavePointID
    self.TeleportPointID = TeleportPointID
    _SP.Logger.Log(string.format("s_Common_InitialCoordinator:OnConstruct, BornType=%s, SavePointID=%s, SpawnTransform=%s", tostring(self.BornType), tostring(self.SavePointID), tostring(self.FinalSpawnTransform)))
    if 0 ~= self.CurrentMapData.bManipulateRole then
      self.bActive = true
    end
    local LocationPointModule = self.ParentSubModule:GetOtherSubModule("LocationPointModule")
    local SavePointSystem = LocationPointModule:GetSubModuleSystem("SavePoint")
    local ChosenSavePointData = SavePointSystem.SavePointInstanceTable[self.SavePointID]
    if nil ~= ChosenSavePointData then
      local SavePointTemplateData = SavePointSystem.SavePointTemplateTable[ChosenSavePointData.TemplateID]
      if nil ~= SavePointTemplateData then
        self:PreparePerformGameEffect(SavePointTemplateData.LoginGameEffectID, SavePointTemplateData.LoginGameEffectLength)
      end
    end
  end
  local ResetPointModule = self:GetOtherSubModule("ResetPoint")
  if nil ~= ResetPointModule then
    local ResetPointData = ResetPointModule:GetLastPersistentResetPointData()
    if ResetPointData then
      local bValid, Location, Rotation = ResetPointModule:QueryResetPoint(ResetPointData.ResetPointID)
      if bValid then
        _SP.Logger.LogFormat("s_Common_InitialCoordinator:PrepareInitialCoordinatorInitData, location:%s, roation:%s", tostring(Location), tostring(Rotation))
        self.FinalSpawnTransform = _SP.TypeConversion.NewTransform(Location, Rotation)
        self.BornType = _SP.MsgEnum.EnmBornPosType.ENM_BORN_POSITION
        local _, SavePointID = WorldRegionSystemUE:GetSpawnSavePoint()
        local _, TeleportPointID = WorldRegionSystemUE:GetSpawnTeleportPoint()
        WorldRegionSystemUE:SetSpawnInfo(SavePointID, TeleportPointID, self.FinalSpawnTransform, self.BornType)
      end
    end
  else
    _SP.Logger.Log("s_Common_InitialCoordinator:PrepareInitialCoordinatorInitData, ResetPointModule is nil")
  end
end

function s_Common_InitialCoordinator:PackTransformFromMapData(MapData)
  return _SP.TypeConversion.NewTransform(MapData.DefaultPos, MapData.DefaultRot)
end

function s_Common_InitialCoordinator:PackTransformFromServerPosition(Pos, Rot)
  local ServerPos = _SP.BaseType.FVector:new(0, 0, 0)
  local ServerRot = _SP.BaseType.FRotator:new(0, 0, 0)
  if nil ~= Pos then
    ServerPos = Pos
  end
  if nil ~= Rot then
    ServerRot = _SP.BaseType.FRotator:new(Rot.x, Rot.y, Rot.z)
  end
  return _SP.TypeConversion.NewTransform(ServerPos, ServerRot)
end

function s_Common_InitialCoordinator:UpdateSpawnTransform(InSpawnTransform, Type)
  self.SpawnTransformList[Type] = InSpawnTransform
  if self.bActive then
    local SpawnTransform = self:GetSpawnTransform()
    local RoleManager = self.ParentSubModule.MainModule.SubModules.RoleManager
    if RoleManager and SpawnTransform then
      RoleManager:SetCharacterTransform(SpawnTransform)
    else
      _SP.Logger.LogWarn(string.format("Set Character Transform failed!"))
    end
  end
end

function s_Common_InitialCoordinator:GetSpawnTransform()
  local SavePointSpawnTransform = self.SpawnTransformList[self.ParentSubModule.SubModuleConfig.SpawnTransformSourceType.SavePoint]
  local TeleportPointSpawnTransform = self.SpawnTransformList[self.ParentSubModule.SubModuleConfig.SpawnTransformSourceType.TeleportPoint]
  local DefaultSpawnTransform = self.SpawnTransformList[self.ParentSubModule.SubModuleConfig.SpawnTransformSourceType.MapDefault]
  local LastPositionSpawnTransform = self.SpawnTransformList[self.ParentSubModule.SubModuleConfig.SpawnTransformSourceType.LastPosition]
  _SP.Logger.Log(string.format("s_Common_InitialCoordinator:GetSpawnTransform, born type=%s", self.BornType))
  if self.BornType == _SP.MsgEnum.EnmBornPosType.ENM_BORN_SAVE_POINT then
    if nil ~= SavePointSpawnTransform then
      _SP.Logger.Log(string.format("s_Common_InitialCoordinator:GetSpawnTransform, Use SavePoint Position, %s", tostring(SavePointSpawnTransform)))
      return SavePointSpawnTransform
    else
      self.BornType = _SP.MsgEnum.EnmBornPosType.ENM_BORN_DEFAULT_POS
      _SP.Logger.Log(string.format("s_Common_InitialCoordinator:GetSpawnTransform, SavePoint not valid, set to BORN_DEFAULT_POS"))
    end
  end
  if self.BornType == _SP.MsgEnum.EnmBornPosType.ENM_BORN_DEFAULT_POS then
    if nil ~= DefaultSpawnTransform then
      _SP.Logger.Log(string.format("s_Common_InitialCoordinator:GetSpawnTransform, Use Map Default Position, %s", tostring(DefaultSpawnTransform)))
      return DefaultSpawnTransform
    else
      self.BornType = _SP.MsgEnum.EnmBornPosType.ENM_BORN_POSITION
      _SP.Logger.Log(string.format("s_Common_InitialCoordinator:GetSpawnTransform, MapDefaultPosition not valid, set to BORN_POSITION"))
    end
  end
  if self.BornType == _SP.MsgEnum.EnmBornPosType.ENM_BORN_POSITION and nil ~= LastPositionSpawnTransform then
    _SP.Logger.Log(string.format("s_Common_InitialCoordinator:GetSpawnTransform, Use Last Position, %s", tostring(LastPositionSpawnTransform)))
    return LastPositionSpawnTransform
  end
  if self.BornType == _SP.MsgEnum.EnmBornPosType.ENM_BORN_TELEPORT then
    if nil ~= TeleportPointSpawnTransform then
      _SP.Logger.Log(string.format("s_Common_InitialCoordinator:GetSpawnTransform, Use Teleport Point Position, %s", tostring(TeleportPointSpawnTransform)))
      return TeleportPointSpawnTransform
    else
      _SP.Logger.LogWarn(string.format("s_Common_InitialCoordinator:GetSpawnTransform, TeleportPointSpawnTransform is nil"))
    end
  end
  _SP.Logger.LogWarn(string.format("s_Common_InitialCoordinator:GetSpawnTransform, no valid Spawn Transform"))
  return nil
end

function s_Common_InitialCoordinator:PreparePerformGameEffect(GameEffectID, Length)
  if nil == GameEffectID or nil == Length then
    _SP.Logger.Log(string.format("s_Common_InitialCoordinator:PreparePerformGameEffect, Invalid GameEffectID or Length"))
    return
  end
  _SP.Logger.Log(string.format("s_Common_InitialCoordinator:PreparePerformGameEffect, GameEffectID: %d", GameEffectID))
  self.PerformGameEffectID = GameEffectID
  self.PerformLength = Length
end

function s_Common_InitialCoordinator:PrepareSavePointGameEffectTransform()
  self.bSavePointUseGameEffect = false
  local SpawnTransform = self.FinalSpawnTransform
  if nil == SpawnTransform then
    _SP.Logger.LogWarn("[WorldRegion][AutoStandUp] s_Common_InitialCoordinator:PrepareSavePointGameEffectTransform, SpawnTransform is nil")
    return
  end
  local LocationPointModule = self.ParentSubModule:GetOtherSubModule("LocationPointModule")
  local SavePointSystem = LocationPointModule and LocationPointModule:GetSubModuleSystem("SavePoint") or nil
  local bUseGameEffect, GameEffectTransform = SavePointSystem:ResolveSavePointGameEffect(SpawnTransform)
  self.bSavePointUseGameEffect = bUseGameEffect and nil ~= GameEffectTransform and nil ~= self.PerformGameEffectID
  if not self.bSavePointUseGameEffect then
    return
  end
  self.FinalSpawnTransform = GameEffectTransform
  local RoleManager = self.ParentSubModule.MainModule.SubModules.RoleManager
  if nil ~= RoleManager then
    RoleManager:TeleportCurrentCharacter(GameEffectTransform, true, UE.ECameraResetMode.None)
  else
    _SP.Logger.LogWarn("[WorldRegion][AutoStandUp] s_Common_InitialCoordinator:PrepareSavePointGameEffectTransform, RoleManager is nil")
  end
end

function s_Common_InitialCoordinator:PlayPerformGameEffect()
  _SP.Logger.Log("[WorldRegion][AutoStandUp] s_Common_InitialCoordinator:PlayPerformGameEffect")
  local RoleManager = self.ParentSubModule.MainModule.SubModules.RoleManager
  if nil == RoleManager then
    _SP.Logger.Log("[WorldRegion][AutoStandUp] s_Common_InitialCoordinator:PlayPerformGameEffect, RoleManager is nil")
    return
  end
  local Route = self.bSavePointUseGameEffect and "GameEffect" or "AutoStandUp"
  _SP.Logger.LogFormat("[WorldRegion][AutoStandUp] s_Common_InitialCoordinator:PlayPerformGameEffect, Route=%s", Route)
  if self.bSavePointUseGameEffect then
    RoleManager:PlayerGetUpFromSavePoint(self.PerformGameEffectID)
  elseif RoleManager:RequestAutoStandUp(self.FinalSpawnTransform) then
    self:StartAutoStandUpExitTimer()
  end
end

function s_Common_InitialCoordinator:SetBornType(BornType)
  _SP.Logger.Log(string.format("s_Common_InitialCoordinator:SetBornType, BornType: %s", BornType))
  self.BornType = BornType
end

function s_Common_InitialCoordinator:GetConfiguredSavePointGameEffectID()
  if self.BornType ~= _SP.MsgEnum.EnmBornPosType.ENM_BORN_SAVE_POINT or self.SavePointID == nil or nil == self.FinalSpawnTransform then
    return nil
  end
  local LocationPointModule = self.ParentSubModule:GetOtherSubModule("LocationPointModule")
  local SavePointSystem = LocationPointModule and LocationPointModule:GetSubModuleSystem("SavePoint") or nil
  if nil == SavePointSystem then
    return nil
  end
  local ChosenSavePointData = SavePointSystem.SavePointInstanceTable[self.SavePointID]
  local SavePointTemplateData = ChosenSavePointData and SavePointSystem.SavePointTemplateTable[ChosenSavePointData.TemplateID] or nil
  if nil == SavePointTemplateData or nil == SavePointTemplateData.LoginGameEffectID then
    return nil
  end
  local bUseGameEffect, GameEffectTransform = SavePointSystem:ResolveSavePointGameEffect(self.FinalSpawnTransform)
  if not bUseGameEffect or nil == GameEffectTransform then
    return nil
  end
  return SavePointTemplateData.LoginGameEffectID, GameEffectTransform
end

function s_Common_InitialCoordinator:DebugPlayPerformGameEffect()
  _SP.Logger.Log(string.format("[AutoStandUp] s_Common_InitialCoordinator:DebugPlayPerformGameEffect"))
  local RoleManager = self.ParentSubModule.MainModule.SubModules.RoleManager
  if nil == RoleManager then
    _SP.Logger.LogWarn("[AutoStandUp] s_Common_InitialCoordinator:DebugPlayPerformGameEffect, RoleManager is nil")
    return
  end
  local GameEffectID, GameEffectTransform = self:GetConfiguredSavePointGameEffectID()
  if nil ~= GameEffectID and nil ~= GameEffectTransform then
    if not self:ShouldPerformSavePointGetUp() then
      _SP.Logger.LogWarn(string.format("[AutoStandUp] s_Common_InitialCoordinator:DebugPlayPerformGameEffect, play while ShouldPerformSavePointGetUp is false, bManipulateRole or scenario may block the result"))
    end
    _SP.Logger.Log(string.format("[AutoStandUp] s_Common_InitialCoordinator:DebugPlayPerformGameEffect, Route=GameEffect, GEID: %d", GameEffectID))
    RoleManager:TeleportCurrentCharacter(GameEffectTransform, true, UE.ECameraResetMode.None)
    RoleManager:RequestObserveGameEffectPreload(GameEffectID)
    RoleManager:PlayerGetUpFromSavePoint(GameEffectID)
    return
  end
  if nil == self.FinalSpawnTransform then
    _SP.Logger.LogWarn("[AutoStandUp] s_Common_InitialCoordinator:DebugPlayPerformGameEffect, FinalSpawnTransform is nil")
    return
  end
  _SP.Logger.Log("[AutoStandUp] s_Common_InitialCoordinator:DebugPlayPerformGameEffect, Route=AutoStandUp")
  if RoleManager:RequestAutoStandUp(self.FinalSpawnTransform) then
    self:StartAutoStandUpExitTimer()
  end
end

return s_Common_InitialCoordinator
