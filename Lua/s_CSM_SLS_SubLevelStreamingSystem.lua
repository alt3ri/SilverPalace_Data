local s_CSM_SLS_SubLevelStreamingSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SLS_SubLevelStreamingSystem:OnConstruct(WaitingList)
  self.CurrentMapID = 0
  self.IsMapSupport = false
  self.IsGameplayMap = false
  self.InTransmit = false
  self.InRequestUpdateMapID = false
  self.InRequestUpdateInitInfo = false
  self.RequestUpdateMapID = 0
  self.SubLevelIDMap = {}
  self.RegisterHandle_InitRegionLoaded = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnSubLevelInitRegionLoaded, self, self.OnSubLevelInitRegionLoaded)
  self.RegisterHandle_TransitionLoading = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnSubLevelTransitionLoading, self, self.OnSubLevelTransitionLoading)
  self.RegisterHandle_TransitionMakingVisible = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnSubLevelTransitionMakingVisible, self, self.OnSubLevelTransitionMakingVisible)
  self.RegisterHandle_TransitionHiding = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnSubLevelTransitionHiding, self, self.OnSubLevelTransitionHiding)
  self.RegisterHandle_TransitionUnloading = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnSubLevelTransitionUnloading, self, self.OnSubLevelTransitionUnloading)
  self.RegisterHandle_SubLevelVisible = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnSubLevelVisible, self, self.OnSubLevelVisible)
  self.RegisterHandle_SubLevelLoaded = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnSubLevelLoaded, self, self.OnSubLevelLoaded)
  self.RegisterHandle_SubLevelUnloaded = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnSubLevelUnloaded, self, self.OnSubLevelUnloaded)
  self.OnSubLevelTransitioned = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSubLevelTransitionFinish = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnUpdateMapSubLevelFinish = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnUpdateSubLevelInitInfoFinish = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self:InitSubLevelStreamingSystem(WaitingList)
  local TaskModule = self.ParentSubModule:GetOtherSubModule("GameTaskSystem")
  if nil ~= TaskModule then
    local TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
    self.OnTaskPersistentCreateBindID = TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:Register(self, self.OnTaskPersistentCreate)
    self.OnTaskPersistentDestroyBindID = TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:Register(self, self.OnTaskPersistentDestroy)
  end
end

function s_CSM_SLS_SubLevelStreamingSystem:OnInitialize()
  local TransmitModule = self:GetOtherSubModule("TransmitSystem")
  if TransmitModule then
    self.Handle_OnTransmitStateChangeDelegate = TransmitModule:RegisterOnTransmitSwitchStateChangeEvent(self, self.OnTransmitStateChanged)
  end
end

function s_CSM_SLS_SubLevelStreamingSystem:OnActive()
  self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] OnActive CurrentMapID=%d, IsMapSupport=%s", self.CurrentMapID, tostring(self.IsMapSupport)), true)
  if self.IsMapSupport == true then
    local SubLevelManager = self:GetSubLevelManager()
    if nil == SubLevelManager then
      return
    end
    self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] OnActive Set TickStrategy CurrentMapID=%d", self.CurrentMapID, tostring(self.IsMapSupport)), true)
    SubLevelManager:SetInitStageByLua(UE.ESPSubLevelStreamingInitStage.TickStrategy)
  end
end

function s_CSM_SLS_SubLevelStreamingSystem:OnClear()
  local SubLevelManager = self:GetSubLevelManager()
  if nil == SubLevelManager then
    return
  end
  SubLevelManager:DisableSystem()
end

function s_CSM_SLS_SubLevelStreamingSystem:OnUnInitialize()
  _SP.CppEventCenter:UnRegisterCppEvent(self.RegisterHandle_InitRegionLoaded)
  _SP.CppEventCenter:UnRegisterCppEvent(self.RegisterHandle_TransitionLoading)
  _SP.CppEventCenter:UnRegisterCppEvent(self.RegisterHandle_TransitionMakingVisible)
  _SP.CppEventCenter:UnRegisterCppEvent(self.RegisterHandle_TransitionHiding)
  _SP.CppEventCenter:UnRegisterCppEvent(self.RegisterHandle_TransitionUnloading)
  _SP.CppEventCenter:UnRegisterCppEvent(self.RegisterHandle_SubLevelVisible)
  _SP.CppEventCenter:UnRegisterCppEvent(self.RegisterHandle_SubLevelLoaded)
  _SP.CppEventCenter:UnRegisterCppEvent(self.RegisterHandle_SubLevelUnloaded)
  if self.Handle_OnTransmitStateChangeDelegate then
    local TransmitModule = self:GetOtherSubModule("TransmitSystem")
    if TransmitModule then
      TransmitModule:UnRegisterOnTransmitSwitchStateChangeEvent(self.Handle_OnTransmitStateChangeDelegate)
      self.Handle_OnTransmitStateChangeDelegate = nil
    end
  end
  local TaskModule = _SP.ModuleManager:GetSubModule("GameTaskSystem")
  if nil ~= TaskModule then
    local TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
    if nil ~= self.OnTaskPersistentCreateBindID then
      TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:UnRegister(self.OnTaskPersistentCreateBindID)
      self.OnTaskPersistentCreateBindID = nil
    end
    if nil ~= self.OnTaskPersistentDestroyBindID then
      TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:UnRegister(self.OnTaskPersistentDestroyBindID)
      self.OnTaskPersistentDestroyBindID = nil
    end
  end
  self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] OnUnInitialize cleanup: CurrentMapID=%d, IsMapSupport=%s", self.CurrentMapID, tostring(self.IsMapSupport)), true)
  self.CurrentMapID = 0
  self.IsMapSupport = false
  self.IsGameplayMap = false
  self.InTransmit = false
  self.InRequestUpdateMapID = false
  self.InRequestUpdateInitInfo = false
  self.RequestUpdateMapID = 0
  self.SubLevelIDMap = {}
  self.OnSubLevelTransitioned = nil
  self.OnSubLevelTransitionFinish = nil
  self.OnUpdateMapSubLevelFinish = nil
  self.OnUpdateSubLevelInitInfoFinish = nil
end

function s_CSM_SLS_SubLevelStreamingSystem:OnSubLevelInitRegionLoaded()
  self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] OnSubLevelInitRegionLoaded"), true)
  if self.InitRegionWaitingHandle ~= nil then
    self.InitRegionWaitingHandle:OnWaitingOver()
    self.InitRegionWaitingHandle = nil
    self:TryActive()
  end
  if nil ~= self.TransmitWaitingHandle and self.InTransmit == true then
    self.TransmitWaitingHandle:OnWaitingOver()
    self.TransmitWaitingHandle = nil
  end
  if true == self.InRequestUpdateMapID then
    self:RequestUpdateMapSubLevelFinish()
  end
  if true == self.InRequestUpdateInitInfo then
    self:_RegisterUpdateSubLevelInitInfoFinish()
  end
end

function s_CSM_SLS_SubLevelStreamingSystem:TryActive()
  self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] TryActive CurrentMapID=%d, IsMapSupport=%s, IsGameplayMap=%s", self.CurrentMapID, tostring(self.IsMapSupport), tostring(self.IsGameplayMap)), true)
  if self.IsMapSupport == false then
    return
  end
  if self.IsGameplayMap == false then
    return
  end
  local SubLevelManager = self:GetSubLevelManager()
  if nil == SubLevelManager then
    return
  end
  SubLevelManager:SetInitStageByLua(UE.ESPSubLevelStreamingInitStage.TickStrategy)
end

function s_CSM_SLS_SubLevelStreamingSystem:InitSubLevelStreamingSystem(WaitingList)
  local SubLevelManager = self:GetSubLevelManager()
  if nil == SubLevelManager then
    return
  end
  self.IsMapSupport, self.IsGameplayMap = self:InitMapData(SubLevelManager)
  if self.IsMapSupport == false then
    self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] IsMapSupport false : %d", self.CurrentMapID), true)
    return
  end
  if nil ~= WaitingList then
    self.InitRegionWaitingHandle = WaitingList:RegisterWaitingList("SubLevel_InitRegion")
  end
  local WorldRegionSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPWorldRegionSystem.StaticClass())
  local bIsValidSpawnInfo = WorldRegionSystemUE:IsSpawnInfoValid()
  if true == bIsValidSpawnInfo then
    local _, SpawnTransform = WorldRegionSystemUE:GetSpawnTransform()
    if nil ~= SpawnTransform then
      SubLevelManager:UpdateSpawnTransform(SpawnTransform.Translation)
    end
  end
  SubLevelManager:EnableSystem()
  self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] Init Finish : %d", self.CurrentMapID), true)
end

function s_CSM_SLS_SubLevelStreamingSystem:GetSubLevelManager()
  local SubLevelManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPSubLevelManager.StaticClass())
  if nil == SubLevelManager then
    self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] SubLevelManager is nil"), true)
  end
  return SubLevelManager
end

function s_CSM_SLS_SubLevelStreamingSystem:InitMapData(SubLevelManager)
  if _SP.NetWork:IsNetMode() and _SP.NetWork.TargetMapID ~= nil then
    self.CurrentMapID = _SP.NetWork.TargetMapID
  else
    self.CurrentMapID = 0
  end
  if self.CurrentMapID <= 0 then
    return false, false
  end
  local CurrentWorldID = self:GetFirstN(self.CurrentMapID, 3)
  local IsMapSupport = false
  local IsGameplayMap = false
  local SubLevelLoadStrategyType = _SP.DataManager.DataEnumTypeConfig.SubLevelLoadStrategyType
  self.SubLevelIDMap = {}
  self.DungeonSubLevelsDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_DungeonSubLevelsData)
  if nil ~= self.DungeonSubLevelsDataTable then
    local UESubLevelConfigMapArray = UE.TArray(UE.FDungeonSubLevelData)
    for Key, SubLevelData in pairs(self.DungeonSubLevelsDataTable) do
      if SubLevelData.MainWorldID == CurrentWorldID then
        IsMapSupport = true
        local UESubLevelConfig = UE.FDungeonSubLevelData()
        UESubLevelConfig.ID = SubLevelData.ID
        UESubLevelConfig.MainWorldID = SubLevelData.MainWorldID
        UESubLevelConfig.MainMapID = tostring(SubLevelData.MainMapID)
        if SubLevelData.StrategyType == SubLevelLoadStrategyType.Region then
          UESubLevelConfig.LoadStrategyType = UE.ESPSubLevelLoadStrategyType.OpenRegionStrategy
        elseif SubLevelData.StrategyType == SubLevelLoadStrategyType.Gameplay then
          UESubLevelConfig.LoadStrategyType = UE.ESPSubLevelLoadStrategyType.Gameplay
          IsGameplayMap = true
        else
          UESubLevelConfig.LoadStrategyType = UE.ESPSubLevelLoadStrategyType.FollowMap
        end
        UESubLevelConfig.SubLevelPath = SubLevelData.SubLevelPath
        UESubLevelConfig.bDefaultHide = SubLevelData.bDefaultHide
        UESubLevelConfig.bNeedAwakeActor = nil ~= SubLevelData.bNeedAwakeActor and 0 ~= SubLevelData.bNeedAwakeActor
        UESubLevelConfig.LODSubLevelPath = SubLevelData.LODSubLevelPath or ""
        UESubLevelConfigMapArray:Add(UESubLevelConfig)
        self.SubLevelIDMap[SubLevelData.ID] = true
      end
    end
    if IsMapSupport then
      local SubLevelIDCount = 0
      local SubLevelIDList = {}
      for k, _ in pairs(self.SubLevelIDMap) do
        SubLevelIDCount = SubLevelIDCount + 1
        SubLevelIDList[#SubLevelIDList + 1] = tostring(k)
      end
      self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] InitMapData SubLevelIDMap built: CurrentMapID=%d, WorldID=%d, Count=%d, IDs=[%s]", self.CurrentMapID, CurrentWorldID, SubLevelIDCount, table.concat(SubLevelIDList, ",")), true)
      SubLevelManager:UpdateMapInfo(self.CurrentMapID, UESubLevelConfigMapArray)
    end
  end
  return IsMapSupport, IsGameplayMap
end

function s_CSM_SLS_SubLevelStreamingSystem:OnSubLevelTransitionLoading(InSubLevelID)
  self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] Event OnSubLevelTransitionLoading : %d", InSubLevelID), false)
  self:NotifySubLevelTransition(UE.ESPStreamingTransitionType.Loading, InSubLevelID)
end

function s_CSM_SLS_SubLevelStreamingSystem:OnSubLevelTransitionMakingVisible(InSubLevelID)
  self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] Event OnSubLevelTransitionMakingVisible : %d", InSubLevelID), false)
  self:NotifySubLevelTransition(UE.ESPStreamingTransitionType.MakingVisible, InSubLevelID)
end

function s_CSM_SLS_SubLevelStreamingSystem:OnSubLevelTransitionHiding(InSubLevelID)
  self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] Event OnSubLevelTransitionHiding : %d", InSubLevelID), false)
  self:NotifySubLevelTransition(UE.ESPStreamingTransitionType.Hiding, InSubLevelID)
end

function s_CSM_SLS_SubLevelStreamingSystem:OnSubLevelTransitionUnloading(InSubLevelID)
  self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] Event OnSubLevelTransitionUnloading : %d", InSubLevelID), false)
  self:NotifySubLevelTransition(UE.ESPStreamingTransitionType.Unloading, InSubLevelID)
end

function s_CSM_SLS_SubLevelStreamingSystem:OnSubLevelVisible(InSubLevelID)
  self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] Event OnSubLevelVisible : %d", InSubLevelID), false)
  self:NotifySubLevelTransitionFinish(UE.ESPStreamingIntentStateType.Visible, InSubLevelID)
end

function s_CSM_SLS_SubLevelStreamingSystem:OnSubLevelLoaded(InSubLevelID)
  self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] Event OnSubLevelLoaded : %d", InSubLevelID), false)
  self:NotifySubLevelTransitionFinish(UE.ESPStreamingIntentStateType.Loaded, InSubLevelID)
end

function s_CSM_SLS_SubLevelStreamingSystem:OnSubLevelUnloaded(InSubLevelID)
  self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] Event OnSubLevelUnloaded : %d", InSubLevelID), false)
  self:NotifySubLevelTransitionFinish(UE.ESPStreamingIntentStateType.Unloaded, InSubLevelID)
end

function s_CSM_SLS_SubLevelStreamingSystem:NotifySubLevelTransitionFinish(InTransitionType, InSubLevelID)
  if self.OnSubLevelTransitionFinish == nil then
    return
  end
  self.OnSubLevelTransitionFinish:Broadcast(InTransitionType, InSubLevelID)
end

function s_CSM_SLS_SubLevelStreamingSystem:RegisterSubLevelStateChange(luaObject, callback, ...)
  if self.OnSubLevelTransitionFinish == nil then
    return nil
  end
  return self.OnSubLevelTransitionFinish:Register(luaObject, callback, ...)
end

function s_CSM_SLS_SubLevelStreamingSystem:UnregisterSubLevelStateChange(bindID)
  if self.OnSubLevelTransitionFinish == nil then
    return
  end
  self.OnSubLevelTransitionFinish:UnRegister(bindID)
end

function s_CSM_SLS_SubLevelStreamingSystem:NotifySubLevelTransition(InTransitionType, InSubLevelID)
  if self.OnSubLevelTransitioned == nil then
    return
  end
  self.OnSubLevelTransitioned:Broadcast(InTransitionType, InSubLevelID)
end

function s_CSM_SLS_SubLevelStreamingSystem:RegisterSubLevelTransition(luaObject, callback, ...)
  if self.OnSubLevelTransitioned == nil then
    return nil
  end
  return self.OnSubLevelTransitioned:Register(luaObject, callback, ...)
end

function s_CSM_SLS_SubLevelStreamingSystem:UnregisterSubLevelTransition(bindID)
  if self.OnSubLevelTransitioned == nil then
    return
  end
  self.OnSubLevelTransitioned:UnRegister(bindID)
end

function s_CSM_SLS_SubLevelStreamingSystem:OnTransmitStateChanged(TransmitState, WaitingList)
  if TransmitState ~= UE.ESPTransmitState.OnFadeIn and TransmitState ~= UE.ESPTransmitState.BeforeTransmitEnd then
    return
  end
  self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] OnTransmitStateChanged : %s IsMapSupport: %s", tostring(TransmitState), tostring(self.IsMapSupport)), true)
  if self.IsMapSupport ~= true then
    return
  end
  local TransmitModule = self:GetOtherSubModule("TransmitSystem")
  if nil == TransmitModule then
    return
  end
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if nil == WorldRegionModule then
    return
  end
  local CurrentMapID = WorldRegionModule:GetCurrentMapID()
  local CurrentWorldID = WorldRegionModule:GetCurrentWorldID()
  local TargetMapID = TransmitModule:GetTargetMapID()
  local TargetWorldID = WorldRegionModule:GetWorldID(TargetMapID)
  self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] OnTransmitStateChanged, CurrentMapID : %s, TargetMapID : %s", tostring(CurrentMapID), tostring(TargetMapID)), true)
  if CurrentWorldID ~= TargetWorldID then
    return
  end
  if CurrentMapID ~= TargetMapID then
    if TransmitState == UE.ESPTransmitState.OnFadeIn then
      local TargetSpawnTransfrom = TransmitModule:GetTargetSpawnTransfrom()
      self.TransmitWaitingHandle = WaitingList:RegisterWaitingList("SubLevel_LoadTransmitMap")
      self:TransmitToMap(TargetMapID, TargetSpawnTransfrom)
    end
    if TransmitState == UE.ESPTransmitState.BeforeTransmitEnd then
      self:TransmitFinish()
    end
  else
    if true == self.IsGameplayMap then
      return
    end
    if TransmitState == UE.ESPTransmitState.OnFadeIn then
      local TargetSpawnTransfrom = TransmitModule:GetTargetSpawnTransfrom()
      self.TransmitWaitingHandle = WaitingList:RegisterWaitingList("SubLevel_LoadTransmitMap")
      self:TransmitToTransform(TargetSpawnTransfrom)
    end
    if TransmitState == UE.ESPTransmitState.BeforeTransmitEnd then
      self:TransmitFinish()
    end
  end
end

function s_CSM_SLS_SubLevelStreamingSystem:TransmitToMap(MapID, Transfrom)
  self.InTransmit = true
  local SubLevelManager = self:GetSubLevelManager()
  if nil == SubLevelManager then
    self:OnSubLevelInitRegionLoaded()
    return
  end
  self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] TransmitToMap, MapID : %s", tostring(MapID)), true)
  SubLevelManager:TransmitToMap(MapID, Transfrom)
end

function s_CSM_SLS_SubLevelStreamingSystem:TransmitToTransform(Transfrom)
  self.InTransmit = true
  local SubLevelManager = self:GetSubLevelManager()
  if nil == SubLevelManager then
    self:OnSubLevelInitRegionLoaded()
    return
  end
  self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] TransmitToTransform"), true)
  SubLevelManager:TransmitToTransform(Transfrom)
end

function s_CSM_SLS_SubLevelStreamingSystem:CheckTransformReady(Transfrom)
  if self.IsMapSupport == false then
    return true
  end
  local SubLevelManager = self:GetSubLevelManager()
  if nil == SubLevelManager then
    return true
  end
  local bReady = SubLevelManager:CheckTransformReady(Transfrom)
  return bReady
end

function s_CSM_SLS_SubLevelStreamingSystem:CheckSubLevelReady(SubLevelID)
  if self.IsMapSupport == false then
    return false
  end
  local SubLevelManager = self:GetSubLevelManager()
  if nil == SubLevelManager then
    return false
  end
  local bReady = SubLevelManager:CheckSubLevelReady(SubLevelID)
  return bReady
end

function s_CSM_SLS_SubLevelStreamingSystem:TransmitFinish()
  self.InTransmit = false
  self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] TransmitFinish"), true)
  local SubLevelManager = self:GetSubLevelManager()
  if nil == SubLevelManager then
    return
  end
  SubLevelManager:SetTransmitFinish()
  SubLevelManager:SetInitStageByLua(UE.ESPSubLevelStreamingInitStage.TickStrategy)
end

function s_CSM_SLS_SubLevelStreamingSystem:GetFirstN(num, n)
  local s = tostring(num)
  return tonumber(string.sub(s, 1, n))
end

function s_CSM_SLS_SubLevelStreamingSystem:TryLoadSubLevel(SubLevelPath)
  local SubLevelManager = self:GetSubLevelManager()
  if nil ~= SubLevelManager then
    SubLevelManager:LoadSubLevel(SubLevelPath)
  end
end

function s_CSM_SLS_SubLevelStreamingSystem:TryUnLoadSubLevel(SubLevelPath)
  local SubLevelManager = self:GetSubLevelManager()
  if nil ~= SubLevelManager then
    SubLevelManager:UnloadSubLevel(SubLevelPath)
  end
end

function s_CSM_SLS_SubLevelStreamingSystem:RequestLoadSubLevel(SubLevelID)
  self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] RequestLoadSubLevel SubLevelID=%s, CurrentMapID=%s", tostring(SubLevelID), tostring(self.CurrentMapID)), true)
  if self:IsSubLevelIDValid(SubLevelID) == false then
    return false
  end
  local SubLevelManager = self:GetSubLevelManager()
  if nil == SubLevelManager then
    return false
  end
  return SubLevelManager:GameplayRequestLoad(SubLevelID)
end

function s_CSM_SLS_SubLevelStreamingSystem:RequestUnLoadSubLevel(SubLevelID)
  self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] RequestUnLoadSubLevel SubLevelID=%s, CurrentMapID=%s", tostring(SubLevelID), tostring(self.CurrentMapID)), true)
  if self:IsSubLevelIDValid(SubLevelID) == false then
    return false
  end
  local SubLevelManager = self:GetSubLevelManager()
  if nil == SubLevelManager then
    return false
  end
  return SubLevelManager:GameplayRequestUnload(SubLevelID)
end

function s_CSM_SLS_SubLevelStreamingSystem:RequestActiveSubLevel(SubLevelID)
  self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] RequestActiveSubLevel SubLevelID=%s, CurrentMapID=%s", tostring(SubLevelID), tostring(self.CurrentMapID)), true)
  if self:IsSubLevelIDValid(SubLevelID) == false then
    return false
  end
  local SubLevelManager = self:GetSubLevelManager()
  if nil == SubLevelManager then
    return false
  end
  return SubLevelManager:GameplayRequestActive(SubLevelID)
end

function s_CSM_SLS_SubLevelStreamingSystem:RequestDeActiveSubLevel(SubLevelID)
  self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] RequestDeActiveSubLevel SubLevelID=%s, CurrentMapID=%s", tostring(SubLevelID), tostring(self.CurrentMapID)), true)
  if self:IsSubLevelIDValid(SubLevelID) == false then
    return false
  end
  local SubLevelManager = self:GetSubLevelManager()
  if nil == SubLevelManager then
    return false
  end
  return SubLevelManager:GameplayRequestDeActive(SubLevelID)
end

function s_CSM_SLS_SubLevelStreamingSystem:RequestReleaseSubLevel(SubLevelID)
  self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] RequestReleaseSubLevel SubLevelID=%s, CurrentMapID=%s", tostring(SubLevelID), tostring(self.CurrentMapID)), true)
  if self:IsSubLevelIDValid(SubLevelID) == false then
    return false
  end
  local SubLevelManager = self:GetSubLevelManager()
  if nil == SubLevelManager then
    return false
  end
  SubLevelManager:GameplayClearRequest(SubLevelID)
  return true
end

function s_CSM_SLS_SubLevelStreamingSystem:SetMapToHold(MapID)
  local SubLevelManager = self:GetSubLevelManager()
  if nil == SubLevelManager then
    return false
  end
  self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] SetMapToHold MapID=%s", tostring(MapID)), true)
  SubLevelManager:SetMapToHold(MapID)
end

function s_CSM_SLS_SubLevelStreamingSystem:SetHoldMapToRelease(MapID)
  local SubLevelManager = self:GetSubLevelManager()
  if nil == SubLevelManager then
    return false
  end
  self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] SetHoldMapToRelease MapID=%s", tostring(MapID)), true)
  SubLevelManager:SetHoldMapToRelease()
end

function s_CSM_SLS_SubLevelStreamingSystem:RequestUpdateMapSubLevelByID(MapID)
  self.InRequestUpdateMapID = true
  self.RequestUpdateMapID = MapID
  local SubLevelManager = self:GetSubLevelManager()
  if nil == SubLevelManager then
    self:OnSubLevelInitRegionLoaded()
    return
  end
  self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] RequestUpdateMapSubLevelByID, MapID : %s", tostring(MapID)), true)
  local WorldRegionSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPWorldRegionSystem.StaticClass())
  local bIsValidSpawnInfo = WorldRegionSystemUE:IsSpawnInfoValid()
  if true == bIsValidSpawnInfo then
    local _, SpawnTransform = WorldRegionSystemUE:GetSpawnTransform()
    if nil ~= SpawnTransform then
      SubLevelManager:UpdateSpawnTransform(SpawnTransform.Translation)
    end
  end
  SubLevelManager:RequestUpdateMapID(MapID)
end

function s_CSM_SLS_SubLevelStreamingSystem:RequestUpdateMapSubLevelFinish()
  if self.InRequestUpdateMapID ~= true then
    return
  end
  self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] RequestUpdateMapSubLevelFinish"), true)
  local SubLevelManager = self:GetSubLevelManager()
  if nil ~= SubLevelManager then
    SubLevelManager:SetInitStageByLua(UE.ESPSubLevelStreamingInitStage.TickStrategy)
  end
  if nil ~= self.OnUpdateMapSubLevelFinish then
    self.OnUpdateMapSubLevelFinish:Broadcast(self.RequestUpdateMapID)
  end
  self.InRequestUpdateMapID = false
  self.RequestUpdateMapID = 0
end

function s_CSM_SLS_SubLevelStreamingSystem:RegisterUpdateMapSubLevelFinish(luaObject, callback, ...)
  if self.OnUpdateMapSubLevelFinish == nil then
    return nil
  end
  return self.OnUpdateMapSubLevelFinish:Register(luaObject, callback, ...)
end

function s_CSM_SLS_SubLevelStreamingSystem:UnregisterUpdateMapSubLevelFinish(bindID)
  if self.OnUpdateMapSubLevelFinish == nil then
    return
  end
  self.OnUpdateMapSubLevelFinish:UnRegister(bindID)
end

function s_CSM_SLS_SubLevelStreamingSystem:RequestUpdateSubLevelInitInfo(MapID, FinalSpawnTransform)
  self.InRequestUpdateInitInfo = true
  local SubLevelManager = self:GetSubLevelManager()
  if nil == SubLevelManager then
    self:OnSubLevelInitRegionLoaded()
    return
  end
  local FinalSpawnLocation = FinalSpawnTransform.Translation
  self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] RequestUpdateSubLevelInitInfo, MapID : %s, FinalSpawnLocation : %s", tostring(MapID), tostring(FinalSpawnLocation)), true)
  SubLevelManager:RequestUpdateSubLevelInitInfo(MapID, FinalSpawnLocation)
end

function s_CSM_SLS_SubLevelStreamingSystem:_RegisterUpdateSubLevelInitInfoFinish()
  if self.InRequestUpdateInitInfo ~= true then
    return
  end
  self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] _RegisterUpdateSubLevelInitInfoFinish"), true)
  local SubLevelManager = self:GetSubLevelManager()
  if nil ~= SubLevelManager then
    SubLevelManager:SetInitStageByLua(UE.ESPSubLevelStreamingInitStage.TickStrategy)
  end
  if nil ~= self.OnUpdateSubLevelInitInfoFinish then
    self.OnUpdateSubLevelInitInfoFinish:Broadcast()
  end
  self.InRequestUpdateInitInfo = false
end

function s_CSM_SLS_SubLevelStreamingSystem:RegisterUpdateSubLevelInitInfoFinish(luaObject, callback, ...)
  if self.OnUpdateSubLevelInitInfoFinish == nil then
    return nil
  end
  return self.OnUpdateSubLevelInitInfoFinish:Register(luaObject, callback, ...)
end

function s_CSM_SLS_SubLevelStreamingSystem:UnregisterUpdateSubLevelInitInfoFinish(bindID)
  if self.OnUpdateSubLevelInitInfoFinish == nil then
    return
  end
  self.OnUpdateSubLevelInitInfoFinish:UnRegister(bindID)
end

function s_CSM_SLS_SubLevelStreamingSystem:IsSubLevelIDValid(SubLevelID)
  if self.IsMapSupport ~= true then
    _SP.Logger.LogWarn(string.format("[s_CSM_SLS_SubLevelStreamingSystem] IsSubLevelIDValid failed: IsMapSupport is false, SubLevelID=%s, CurrentMapID=%s", tostring(SubLevelID), tostring(self.CurrentMapID)))
    return false
  end
  if self.SubLevelIDMap[SubLevelID] == nil then
    _SP.Logger.LogWarn(string.format("[s_CSM_SLS_SubLevelStreamingSystem] IsSubLevelIDValid failed: SubLevelID=%s not found in SubLevelIDMap, CurrentMapID=%s", tostring(SubLevelID), tostring(self.CurrentMapID)))
    return false
  end
  return true
end

function s_CSM_SLS_SubLevelStreamingSystem:Log(LogString, ForceLog)
  if self.ParentSubModule.bEnableDebug or ForceLog then
    _SP.Logger.Log(LogString)
  end
end

function s_CSM_SLS_SubLevelStreamingSystem:OnTaskPersistentCreate(Data)
  local SystemType = Data.SystemType
  if SystemType ~= _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.DungeonSubLevel then
    return
  end
  if self.IsMapSupport ~= true then
    return
  end
  local bLoadLevel = false
  local SubLevelID = math.floor(tonumber(Data.TemplateID))
  if Data.ObjectParam == "Load" or Data.ObjectParam == "load" then
    bLoadLevel = true
  elseif Data.ObjectParam == "UnLoad" or Data.ObjectParam == "unload" or Data.ObjectParam == "Unload" then
    bLoadLevel = false
  else
    _SP.Logger.LogWarn(string.format("[s_CSM_SLS_SubLevelStreamingSystem] OnTaskPersistentCreate Config Error, No Support ObjectParam : %s, TemplateID : %s", tostring(Data.ObjectParam), tostring(Data.TemplateID)))
    return
  end
  self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] OnTaskPersistentCreate ObjectParam : %s, TemplateID : %s", tostring(Data.ObjectParam), tostring(Data.TemplateID)), true)
  if bLoadLevel then
    self:RequestActiveSubLevel(SubLevelID)
  else
    self:RequestUnLoadSubLevel(SubLevelID)
  end
end

function s_CSM_SLS_SubLevelStreamingSystem:OnTaskPersistentDestroy(Data, bFromUnInitialize)
  local SystemType = Data.SystemType
  if SystemType ~= _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.DungeonSubLevel then
    return
  end
  if self.IsMapSupport ~= true then
    return
  end
  local bLoadLevel = false
  local SubLevelID = math.floor(tonumber(Data.TemplateID))
  if Data.ObjectParam == "Load" or Data.ObjectParam == "load" then
    bLoadLevel = true
  elseif Data.ObjectParam == "UnLoad" or Data.ObjectParam == "unload" or Data.ObjectParam == "Unload" then
    bLoadLevel = false
  else
    _SP.Logger.LogWarn(string.format("[s_CSM_SLS_SubLevelStreamingSystem] OnTaskPersistentDestroy Config Error, No Support ObjectParam : %s, TemplateID : %s", tostring(Data.ObjectParam), tostring(Data.TemplateID)))
    return
  end
  self:Log(string.format("[s_CSM_SLS_SubLevelStreamingSystem] OnTaskPersistentDestroy ObjectParam : %s, TemplateID : %s", tostring(Data.ObjectParam), tostring(Data.TemplateID)), true)
  self:RequestReleaseSubLevel(SubLevelID)
end

function s_CSM_SLS_SubLevelStreamingSystem:TryLoadByGMCode(GMLevelID, GMSubLevelID)
  local SubLevelPath = self:GetTempPath(GMLevelID, GMSubLevelID)
  if nil ~= SubLevelPath then
    self:TryLoadSubLevel(SubLevelPath)
  end
end

function s_CSM_SLS_SubLevelStreamingSystem:TryUnLoadByGMCode(GMLevelID, GMSubLevelID)
  local SubLevelPath = self:GetTempPath(GMLevelID, GMSubLevelID)
  if nil ~= SubLevelPath then
    self:TryUnLoadSubLevel(SubLevelPath)
  end
end

function s_CSM_SLS_SubLevelStreamingSystem:TryLoadRegionByGMCode(GMLevelID, GMSubRegionID)
  local SubLevelIDs = self:GetTempSubLevelID(GMLevelID, GMSubRegionID)
  if nil == SubLevelIDs then
    return
  end
  for _, SubLevelID in pairs(SubLevelIDs) do
    self:TryLoadByGMCode(GMLevelID, SubLevelID)
  end
end

function s_CSM_SLS_SubLevelStreamingSystem:TryUnLoadRegionByGMCode(GMLevelID, GMSubRegionID)
  local SubLevelIDs = self:GetTempSubLevelID(GMLevelID, GMSubRegionID)
  if nil == SubLevelIDs then
    return
  end
  for _, SubLevelID in pairs(SubLevelIDs) do
    self:TryUnLoadByGMCode(GMLevelID, SubLevelID)
  end
end

function s_CSM_SLS_SubLevelStreamingSystem:GetTempPath(GMLevelID, GMSubLevelID)
  if self.TempPathMap == nil then
    self.TempPathMap = {}
    local SubLevelMap = {}
    SubLevelMap[1] = "/Game/ArtRes/EnvRes/Dungeon/Factory/Levels/Dun_Factory_Env_Clinic"
    SubLevelMap[2] = "/Game/ArtRes/EnvRes/Dungeon/Factory/Levels/Dun_Factory_Env_Boss"
    SubLevelMap[3] = "/Game/ArtRes/EnvRes/Dungeon/Factory/Levels/Dun_Factory_Env_Dark"
    SubLevelMap[3.1] = "/Game/ArtRes/EnvRes/Dungeon/Factory/Levels/Dun_Factory_Env_Office"
    SubLevelMap[4] = "/Game/ArtRes/EnvRes/Dungeon/Factory/Levels/Dun_Factory_Env_Waste"
    SubLevelMap[5] = "/Game/ArtRes/EnvRes/Dungeon/Factory/Levels/Dun_Factory_Env_Bright"
    SubLevelMap[6] = "/Game/ArtRes/EnvRes/Dungeon/Factory/Levels/Dun_Factory_Env_Warehouse"
    SubLevelMap[10] = "/Game/ArtRes/EnvRes/Dungeon/Factory/Levels/Dun_Factory_TempLights"
    SubLevelMap[11] = "/Game/ArtRes/EnvRes/Dungeon/Factory/Levels/Dun_Factory_Blocker"
    SubLevelMap[12] = "/Game/ArtRes/EnvRes/Dungeon/Factory/Levels/Dun_Factory_Env"
    SubLevelMap[13] = "/Game/ArtRes/EnvRes/Dungeon/Factory/Levels/Dun_Factory_P"
    self.TempPathMap[1] = SubLevelMap
    SubLevelMap = {}
    SubLevelMap[1] = "/Game/ArtRes/EnvRes/Dungeon/Cemetery/Dun_Cemetery_LA_Env"
    SubLevelMap[2] = "/Game/ArtRes/EnvRes/Dungeon/Cemetery/Dun_Cemetery_LD_P"
    self.TempPathMap[2] = SubLevelMap
    SubLevelMap = {}
    SubLevelMap[1] = "/Game/ArtRes/EnvRes/Dungeon/Airship/Dun_Airship_Assets01"
    self.TempPathMap[3] = SubLevelMap
    SubLevelMap = {}
    SubLevelMap[1] = "/Game/TDDev/MTTest/WCTest/SubMap001"
    self.TempPathMap[3] = SubLevelMap
  end
  if self.TempPathMap[GMLevelID] ~= nil then
    return self.TempPathMap[GMLevelID][GMSubLevelID]
  end
  return nil
end

function s_CSM_SLS_SubLevelStreamingSystem:GetTempSubLevelID(GMLevelID, GMSubRegionID)
  if 1 ~= GMLevelID then
    return {GMSubRegionID}
  end
  if self.TempSubLevelGroup == nil then
    self.TempSubLevelGroup = {}
    self.TempSubLevelGroup[1] = {1, 2}
    self.TempSubLevelGroup[2] = {
      2,
      1,
      3,
      3.1
    }
    self.TempSubLevelGroup[3] = {
      3,
      3.1,
      2,
      4,
      6
    }
    self.TempSubLevelGroup[4] = {
      4,
      3,
      3.1,
      5
    }
    self.TempSubLevelGroup[5] = {
      5,
      6,
      4,
      3,
      3.1
    }
    self.TempSubLevelGroup[6] = {6, 5}
    self.TempSubLevelGroup[10] = {
      10,
      11,
      12,
      13
    }
    self.TempSubLevelGroup[99] = {
      1,
      2,
      3,
      3.1,
      4,
      5,
      6
    }
    self.TempSubLevelGroup[100] = {
      10,
      11,
      12,
      13,
      1,
      2,
      3,
      3.1,
      4,
      5,
      6
    }
  end
  return self.TempSubLevelGroup[GMSubRegionID]
end

return s_CSM_SLS_SubLevelStreamingSystem
