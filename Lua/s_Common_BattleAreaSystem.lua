local s_Common_BattleAreaSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local entity_Common_BattleArea = require("Module/CommonSubModule/SubModule_BattleArea/ModuleSystem/EntityClasses/entity_Common_BattleArea")

function s_Common_BattleAreaSystem:OnConstruct()
  _SP.Logger.Log(string.format("s_Common_BattleAreaSystem:OnConstruct"))
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.CurrentPlayBattleAreaID = 0
  self.CurrentPlayBattleFieldID = 0
  self._BattleAreaSystemUE = nil
  self.LevelBattleAreaList = {}
  local BattleAreaSystem = self:GetBattleAreaSystemUE()
  if nil == BattleAreaSystem then
    _SP.Logger.LogWarn(string.format("s_Common_BattleAreaSystem:OnConstruct, BattleAreaSystem is nil!"))
    return
  end
  self.LoadingStateChangeEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnBattleAreaLoadingStateChange, self, self.OnLoadingStateChange)
  self.BattleEndEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnBattleAreaEndBattle, self, self.OnBattleAreaEndOneBattle)
  self.BattleAreaStartByTaskEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnBattleAreaStartByTask, self, self.OnBattleAreaStartByTask)
  self.BattleAreaLoadFinishEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnBattleAreaLoadFinish, self, self.OnBattleAreaLoadFinish)
  self.CreateBattleAreaHandle = nil
  self.InitWaitingConfigHandle = nil
  self.StreamingState = {
    Unload = 0,
    Load = 1,
    Active = 2,
    Deactive = 3
  }
  self.PreloadBattleAreaIDs = {}
  self.LevelBattleAreaMap = {}
  self.UnloadInstanceList = {}
  self.LoadInstanceList = {}
  self.ActiveInstanceList = {}
  self.DeactiveInstanceList = {}
  self.bWaitBattleAreaLoadFinishForDungeon = false
  self.LoadBattleAreaForDungeonCallback = nil
  self.LoadedBattleAreaIDForDungeon = nil
  self.ReportInfoList_BattleAreaStart = {}
  local t = _SP.ReporterUtil:GetReportRowByEventType(_SP.DataManager.DataEnumTypeConfig.GlobalEventSub.GES_StartBattle)
  for k, v in pairs(t) do
    if nil ~= v.Args and nil ~= v.Args[1] then
      self.ReportInfoList_BattleAreaStart[math.floor(v.Args[1])] = v
    end
  end
end

function s_Common_BattleAreaSystem:OnInitializeNetworkData(WaitingList)
  _SP.Logger.Log(string.format("s_Common_BattleAreaSystem:OnInitializeNetworkData"))
  local BattleAreaSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGameBattleAreaSystem.StaticClass())
  if nil == BattleAreaSystem then
    _SP.Logger.LogWarn(string.format("s_Common_BattleAreaSystem:OnInitializeNetworkData not found"))
    return
  end
  self.MapID = 0
  local WorldRegion = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if nil ~= WorldRegion then
    self.MapID = WorldRegion:GetCurrentMapID()
  end
  BattleAreaSystem:InitForMap(self.MapID, self.ParentSubModule.SubModuleConfig.SystemConfigPath)
  self.InitWaitingConfigHandle = WaitingList:RegisterWaitingList("BattleAreaConfigLoad")
end

function s_Common_BattleAreaSystem:OnInitialize(WaitingList)
  _SP.Logger.Log(string.format("s_Common_BattleAreaSystem:OnInitialize"))
  local InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= InstanceSystem then
    self.SystemNameIndex = UE.ESPLESystemType.BattleAreaEditMode
    self.InstanceStateChangeBindID = InstanceSystem:RegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self, self.OnInstanceStateChange)
  end
  local BattleAreaSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGameBattleAreaSystem.StaticClass())
  if nil == BattleAreaSystem then
    _SP.Logger.LogWarn(string.format("s_Common_BattleAreaSystem:OnInitializeNetworkData not found"))
    return
  end
  BattleAreaSystem:StartCreateBattleArea()
  self.CreateBattleAreaHandle = WaitingList:RegisterWaitingList("BattleAreaCreate")
end

function s_Common_BattleAreaSystem:OnClear(WaitingList)
  _SP.Logger.Log(string.format("s_Common_BattleAreaSystem:OnClear"))
  local BattleAreaSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGameBattleAreaSystem.StaticClass())
  if 0 ~= self.MapID and nil ~= BattleAreaSystem then
    BattleAreaSystem:UninitForMap(self.MapID)
  end
  self.MapID = 0
end

function s_Common_BattleAreaSystem:OnUnInitialize()
  _SP.Logger.Log(string.format("s_Common_BattleAreaSystem:OnUnInitialize"))
  local InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= InstanceSystem and nil ~= self.InstanceStateChangeBindID then
    InstanceSystem:UnRegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self.InstanceStateChangeBindID)
    self.InstanceStateChangeBindID = nil
  end
  self.SwitchLevelEventHandle = nil
  _SP.CppEventCenter:UnRegisterCppEvent(self.LoadingStateChangeEventID)
  _SP.CppEventCenter:UnRegisterCppEvent(self.BattleEndEventID)
  _SP.CppEventCenter:UnRegisterCppEvent(self.BattleAreaStartByTaskEventID)
  _SP.CppEventCenter:UnRegisterCppEvent(self.BattleAreaLoadFinishEventID)
  self.LoadingStateChangeEventID = nil
  self.BattleEndEventID = nil
  self.BattleAreaStartByTaskEventID = nil
  self.BattleAreaLoadFinishEventID = nil
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
  self.CoreTickHandle = nil
  self.CurrentPlayBattleAreaID = 0
  self.CurrentPlayBattleFieldID = 0
  self._BattleAreaSystemUE = nil
  self.LevelBattleAreaList = {}
  self.CreateBattleAreaHandle = nil
  self.InitWaitingConfigHandle = nil
  self.PreloadBattleAreaIDs = {}
  self.LevelBattleAreaMap = {}
  self.UnloadInstanceList = {}
  self.LoadInstanceList = {}
  self.ActiveInstanceList = {}
  self.DeactiveInstanceList = {}
  self.bWaitBattleAreaLoadFinishForDungeon = false
  self.LoadBattleAreaForDungeonCallback = nil
end

function s_Common_BattleAreaSystem:OnCoreTick(DeltaTime)
  local BattleAreaSystemUE = self:GetBattleAreaSystemUE()
  if nil == BattleAreaSystemUE then
    return
  end
  for id, v in pairs(self.UnloadInstanceList) do
    if true == v and nil ~= self.LevelBattleAreaMap[id] then
      self.LevelBattleAreaMap[id]:Destroy()
      self.LevelBattleAreaMap[id] = nil
      BattleAreaSystemUE:DestroyBattleArea(id)
      self.LoadInstanceList[id] = false
      self.ActiveInstanceList[id] = false
      self.DeactiveInstanceList[id] = false
    end
    self.UnloadInstanceList[id] = nil
  end
  for id, v in pairs(self.DeactiveInstanceList) do
    if true == v and nil ~= self.LevelBattleAreaMap[id] then
      local BattleArea = self.LevelBattleAreaMap[id]
      if true == BattleArea.Active then
        BattleArea.Active = false
        BattleAreaSystemUE:DeactiveBattleArea(id)
      end
      self.ActiveInstanceList[id] = false
    end
    self.DeactiveInstanceList[id] = nil
  end
  for id, v in pairs(self.ActiveInstanceList) do
    if true == v then
      local BattleArea = self.LevelBattleAreaMap[id]
      if nil == BattleArea then
        self.LoadInstanceList[id] = true
        break
      end
      if true ~= BattleArea.Active then
        BattleAreaSystemUE:ActiveBattleArea(id)
        BattleArea.Active = true
      end
      self.ActiveInstanceList[id] = false
      break
    end
  end
  for id, v in pairs(self.LoadInstanceList) do
    if true == v and nil == self.LevelBattleAreaMap[id] then
      local NewBattleArea = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.BattleAreaEntityLuaPath).New(id)
      self.LevelBattleAreaMap[id] = NewBattleArea
      local bSuccess = BattleAreaSystemUE:CreateBattleArea(id)
      if true ~= bSuccess then
        self.ActiveInstanceList[id] = false
      end
    end
    self.LoadInstanceList[id] = nil
    break
  end
  if nil ~= self.LoadedBattleAreaIDForDungeon then
    self:OnDungeonBattleAreaLoadFinishInternal()
  end
end

function s_Common_BattleAreaSystem:OnInstanceStateChange(InstanceState, SystemNameIndex, InstanceIDs)
  if SystemNameIndex ~= self.SystemNameIndex then
    return
  end
  _SP.Logger.Log(string.format("s_Common_BattleAreaSystem:OnInstanceStateChange, State=%d", InstanceState))
  local ValidInstanceIDs = {}
  for _, id in pairs(InstanceIDs) do
    local BattleAreaSystem = self:GetBattleAreaSystemUE()
    if BattleAreaSystem:GetBattleAreaIsManualLoad(id) == false then
      ValidInstanceIDs[#ValidInstanceIDs + 1] = id
      _SP.Logger.Log(string.format("s_Common_BattleAreaSystem:OnInstanceStateChange, id=%d", id))
    else
      _SP.Logger.Log(string.format("s_Common_BattleAreaSystem:OnInstanceStateChange, id=%d is ManualLoad", id))
    end
  end
  for _, id in pairs(ValidInstanceIDs) do
    if self.PreloadBattleAreaIDs[id] ~= true then
      if 0 == InstanceState then
        self.UnloadInstanceList[id] = true
        if self.LoadInstanceList[id] ~= nil then
          self.LoadInstanceList[id] = false
        end
        if nil ~= self.ActiveInstanceList[id] then
          self.ActiveInstanceList[id] = false
        end
        if nil ~= self.DeactiveInstanceList[id] then
          self.DeactiveInstanceList[id] = false
        end
      elseif 1 == InstanceState then
        self.LoadInstanceList[id] = true
        if self.UnloadInstanceList[id] ~= nil then
          self.UnloadInstanceList[id] = false
        end
        if nil ~= self.ActiveInstanceList[id] then
          self.ActiveInstanceList[id] = false
        end
        if nil ~= self.DeactiveInstanceList[id] then
          self.DeactiveInstanceList[id] = false
        end
      elseif 2 == InstanceState then
        self.ActiveInstanceList[id] = true
        if self.LoadInstanceList[id] ~= nil then
          self.LoadInstanceList[id] = false
        end
        if self.UnloadInstanceList[id] ~= nil then
          self.UnloadInstanceList[id] = false
        end
        if nil ~= self.DeactiveInstanceList[id] then
          self.DeactiveInstanceList[id] = false
        end
      elseif 3 == InstanceState then
        self.DeactiveInstanceList[id] = true
        if self.LoadInstanceList[id] ~= nil then
          self.LoadInstanceList[id] = false
        end
        if self.UnloadInstanceList[id] ~= nil then
          self.UnloadInstanceList[id] = false
        end
        if nil ~= self.ActiveInstanceList[id] then
          self.ActiveInstanceList[id] = false
        end
      end
    end
  end
end

function s_Common_BattleAreaSystem:OnLoadingStateChange()
  local BattleAreaSystem = self:GetBattleAreaSystemUE()
  local NewState = BattleAreaSystem:GetLoadingState()
  local BattleAreaLoadingStateType = UE.EBattleAreaLoadingStateType
  if NewState == BattleAreaLoadingStateType.End then
    _SP.Logger.Log(string.format("s_Common_BattleAreaSystem:OnLoadingStateChange, End"))
    if self.CreateBattleAreaHandle then
      self.CreateBattleAreaHandle:OnWaitingOver()
      self.CreateBattleAreaHandle = nil
    end
  elseif NewState == BattleAreaLoadingStateType.LoadConfigFinish then
    _SP.Logger.Log(string.format("s_Common_BattleAreaSystem:OnLoadingStateChange, LoadConfigFinish"))
    self.PreloadBattleAreaIDs = {}
    local PreloadIDs = BattleAreaSystem:GetPreloadBattleAreaIDs(self.MapID)
    for i = 1, PreloadIDs:Length() do
      local ID = PreloadIDs:Get(i)
      self.PreloadBattleAreaIDs[ID] = true
      _SP.Logger.Log(string.format("s_Common_BattleAreaSystem:OnLoadingStateChange, Preload ID = %d", ID))
    end
    if self.InitWaitingConfigHandle then
      self.InitWaitingConfigHandle:OnWaitingOver()
      self.InitWaitingConfigHandle = nil
    end
  end
end

function s_Common_BattleAreaSystem:GetBattleAreaSystemUE()
  if self._BattleAreaSystemUE ~= nil then
    return self._BattleAreaSystemUE
  end
  local BattleAreaSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGameBattleAreaSystem.StaticClass())
  if nil == BattleAreaSystem then
    _SP.Logger.LogWarn(string.format("s_Common_BattleAreaSystem:GetBattleAreaSystemUE not found"))
    return nil
  end
  self._BattleAreaSystemUE = BattleAreaSystem
  return self._BattleAreaSystemUE
end

function s_Common_BattleAreaSystem:BattleAreaWallStart(RoleActor)
  local BattleAreaSystem = self:GetBattleAreaSystemUE()
  if nil == BattleAreaSystem then
    _SP.Logger.LogWarn(string.format("s_Common_BattleAreaSystem:BattleAreaWallStart, BattleAreaSystem is nil!"))
    return
  end
  BattleAreaSystem:BattleAreaWallStart(RoleActor)
end

function s_Common_BattleAreaSystem:IsTargetInBattleArea(InBattleAreaID, TargetLocation)
  local BattleAreaSystem = self:GetBattleAreaSystemUE()
  if nil == BattleAreaSystem then
    _SP.Logger.LogWarn(string.format("s_Common_BattleAreaSystem:IsTargetInBattleArea, BattleAreaSystem is nil!"))
    return false
  end
  local UEVector = _SP.TypeConversion.toUEVector(TargetLocation)
  return BattleAreaSystem:IsTargetInBattleArea(InBattleAreaID, UEVector)
end

function s_Common_BattleAreaSystem:IsBattleAreaActive(InBattleAreaID)
  local BattleAreaSystem = self:GetBattleAreaSystemUE()
  if nil == BattleAreaSystem then
    _SP.Logger.LogWarn(string.format("s_Common_BattleAreaSystem:IsBattleAreaActive, BattleAreaSystem is nil!"))
    return false
  end
  return BattleAreaSystem:IsBattleAreaActive_Lua(InBattleAreaID)
end

function s_Common_BattleAreaSystem:FindBattleAreaByLocation(TargetLocation, bPrintError)
  local BattleAreaSystem = self:GetBattleAreaSystemUE()
  if nil == BattleAreaSystem then
    _SP.Logger.LogWarn(string.format("s_Common_BattleAreaSystem:FindBattleAreaByLocation, BattleAreaSystem is nil!"))
    return 0
  end
  return BattleAreaSystem:FindValidBattleArea(TargetLocation, false ~= bPrintError)
end

function s_Common_BattleAreaSystem:CheckBattleAreaIsReady(BattleAreaID)
  _SP.Logger.Log(string.format("s_Common_BattleAreaSystem:CheckBattleAreaIsReady, BattleAreaID=%d", BattleAreaID))
  if nil == BattleAreaID or BattleAreaID <= 0 then
    _SP.Logger.LogWarn(string.format("s_Common_BattleAreaSystem:CheckBattleAreaIsReady, invalid BattleAreaID: %s", tostring(BattleAreaID)))
    return false
  end
  local BattleAreaSystemUE = self:GetBattleAreaSystemUE()
  if nil == BattleAreaSystemUE then
    _SP.Logger.LogWarn(string.format("s_Common_BattleAreaSystem:CheckBattleAreaIsReady, BattleAreaSystem is nil! BattleAreaID=%d", BattleAreaID))
    return false
  end
  if self.UnloadInstanceList[BattleAreaID] == true or true == self.DeactiveInstanceList[BattleAreaID] then
    _SP.Logger.Log(string.format("s_Common_BattleAreaSystem:CheckBattleAreaIsReady, BattleAreaID=%d is unload/deactive pending", BattleAreaID))
    return false
  end
  if true == BattleAreaSystemUE:IsBattleAreaActive_Lua(BattleAreaID) then
    _SP.Logger.Log(string.format("s_Common_BattleAreaSystem:CheckBattleAreaIsReady, BattleAreaID=%d is already active", BattleAreaID))
    return true
  end
  if true == self.ActiveInstanceList[BattleAreaID] then
    local BattleArea = self.LevelBattleAreaMap[BattleAreaID]
    if nil == BattleArea then
      self.LoadInstanceList[BattleAreaID] = true
      _SP.Logger.Log(string.format("s_Common_BattleAreaSystem:CheckBattleAreaIsReady, BattleAreaID=%d is not created yet", BattleAreaID))
    else
      if true ~= BattleArea.Active then
        BattleAreaSystemUE:ActiveBattleArea(BattleAreaID)
        BattleArea.Active = true
      end
      self.ActiveInstanceList[BattleAreaID] = false
      _SP.Logger.Log(string.format("s_Common_BattleAreaSystem:CheckBattleAreaIsReady, activate BattleArea ahead, BattleAreaID=%d", BattleAreaID))
    end
  end
  if true == self.LoadInstanceList[BattleAreaID] then
    if nil == self.LevelBattleAreaMap[BattleAreaID] then
      local NewBattleArea = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.BattleAreaEntityLuaPath).New(BattleAreaID)
      self.LevelBattleAreaMap[BattleAreaID] = NewBattleArea
      local bSuccess = BattleAreaSystemUE:CreateBattleArea(BattleAreaID)
      if true ~= bSuccess then
        self.ActiveInstanceList[BattleAreaID] = false
        _SP.Logger.LogWarn(string.format("s_Common_BattleAreaSystem:CheckBattleAreaIsReady, CreateBattleArea failed, BattleAreaID=%d", BattleAreaID))
      else
        if true == self.ActiveInstanceList[BattleAreaID] then
          if true ~= NewBattleArea.Active then
            BattleAreaSystemUE:ActiveBattleArea(BattleAreaID)
            NewBattleArea.Active = true
            _SP.Logger.Log(string.format("s_Common_BattleAreaSystem:CheckBattleAreaIsReady, activate BattleArea ahead, BattleAreaID=%d", BattleAreaID))
          end
          self.ActiveInstanceList[BattleAreaID] = false
        end
        _SP.Logger.Log(string.format("s_Common_BattleAreaSystem:CheckBattleAreaIsReady, create BattleArea ahead, BattleAreaID=%d", BattleAreaID))
      end
    end
    self.LoadInstanceList[BattleAreaID] = nil
  end
  local bIsReady = true == BattleAreaSystemUE:IsBattleAreaActive_Lua(BattleAreaID)
  local BattleArea = self.LevelBattleAreaMap[BattleAreaID]
  if nil ~= BattleArea and true == BattleArea.Active and not bIsReady then
    BattleArea.Active = false
    _SP.Logger.LogWarn(string.format("s_Common_BattleAreaSystem:CheckBattleAreaIsReady, C++ side has no active BattleAreaID=%d, reset Lua Active flag", BattleAreaID))
  end
  _SP.Logger.Log(string.format("s_Common_BattleAreaSystem:CheckBattleAreaIsReady, BattleAreaID=%d, bIsReady=%s", BattleAreaID, tostring(bIsReady)))
  return bIsReady
end

function s_Common_BattleAreaSystem:BattleAreaWallStartByID(BattleAreaID)
  local BattleAreaSystem = self:GetBattleAreaSystemUE()
  if nil == BattleAreaSystem then
    _SP.Logger.LogWarn(string.format("s_Common_BattleAreaSystem:BattleAreaWallStartByID, BattleAreaSystem is nil!"))
    return
  end
  BattleAreaSystem:BattleAreaWallStartByID(BattleAreaID)
end

function s_Common_BattleAreaSystem:StartBattleAreaWithParam(BattleAreaID, Param)
  local BattleAreaSystem = self:GetBattleAreaSystemUE()
  if nil == BattleAreaSystem then
    _SP.Logger.LogWarn(string.format("s_Common_BattleAreaSystem:StartBattleAreaWithParam, BattleAreaSystem is nil!"))
    return false
  end
  Param.WorldLevel = _SP.NetWork:GetWorldLevelCur()
  local BattleMonster = self.ParentSubModule:GetOtherSubModule("BattleMonsterSubModule")
  if nil ~= BattleMonster then
    Param.DistrictLevelCorrectionID = BattleMonster:GetDistrictLevelCorrectionID()
  end
  local bf_cache_module = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
  if nil ~= bf_cache_module then
    bf_cache_module:CacheBattleAreaFightParam(Param)
  end
  if BattleAreaSystem:StartBattleAreaWithParam(BattleAreaID, Param) then
    self.CurrentPlayBattleAreaID = BattleAreaID
    self.CurrentPlayBattleFieldID = self:GetBattleFieldID(self.CurrentPlayBattleAreaID)
    local bf_module = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
    if nil ~= bf_module then
      if nil ~= Param.BattleLevelID and Param.BattleLevelID > 0 then
        self.CurrentPlayBattleFieldID = Param.BattleLevelID
      end
      bf_module:OnBattlePreStart(self.CurrentPlayBattleFieldID, true)
      return true
    else
      _SP.Logger.LogWarn(string.format("s_Common_BattleAreaSystem:StartBattleAreaWithParam, bf_module is nil!"))
      return false
    end
  else
    _SP.Logger.LogWarn(string.format("s_Common_BattleAreaSystem:StartBattleAreaWithParam, StartBattleAreaWithParam return false!"))
    return false
  end
end

function s_Common_BattleAreaSystem:NotifyStartBattleField(InBattleAssetLoadHandle)
  local bf_module = self.ParentSubModule:GetOtherSubModule("GameplayFightModule")
  _SP.Logger.Log(string.format("s_Common_BattleAreaSystem:NotifyStartBattleField, BattleFieldID=%s, BattleAssetLoadHandle=%s", tostring(self.CurrentPlayBattleFieldID), tostring(InBattleAssetLoadHandle)))
  if nil ~= bf_module then
    if self.CurrentPlayBattleFieldID > 0 then
      bf_module:StartBattle(self.CurrentPlayBattleFieldID, InBattleAssetLoadHandle)
      local ReportInfo = self.ReportInfoList_BattleAreaStart[self.CurrentPlayBattleAreaID]
      if nil ~= ReportInfo then
        _SP.ReporterUtil:ReportEvent(ReportInfo.SubType, ReportInfo.Args)
      end
    else
      _SP.Logger.LogError("s_Common_BattleAreaSystem:OnEnterFight Start Battle Field failed with id " .. tostring(self.CurrentPlayBattleFieldID))
    end
  end
end

function s_Common_BattleAreaSystem:NotifyBattleFinishChangeState()
  local BattleAreaSystem = self:GetBattleAreaSystemUE()
  if nil == BattleAreaSystem then
    _SP.Logger.LogWarn(string.format("s_Common_BattleAreaSystem:OnBattleFieldPostFightCallback, BattleAreaSystem is nil!"))
    return false
  end
  BattleAreaSystem:OnBattleFieldEnd(self.CurrentPlayBattleAreaID)
end

function s_Common_BattleAreaSystem:OnBattleAreaEndOneBattle()
  local BattleAreaSystem = self:GetBattleAreaSystemUE()
  if nil == BattleAreaSystem then
    _SP.Logger.LogWarn(string.format("s_Common_BattleAreaSystem:OnBattleAreaEndOneBattle, BattleAreaSystem is nil!"))
    return false
  end
  self.CurrentPlayBattleAreaID = 0
  self.CurrentPlayBattleFieldID = 0
end

function s_Common_BattleAreaSystem:GetDefaultTransformForDebug(BattleAreaID)
  local ResultTransform = {}
  ResultTransform.location = _SP.BaseType.FVector:new(0, 0, 0)
  ResultTransform.rotator = _SP.BaseType.FRotator:new(0, 0, 0)
  ResultTransform.scale = _SP.BaseType.FVector:new(1, 1, 1)
  local BattleAreaSystem = self:GetBattleAreaSystemUE()
  if nil == BattleAreaSystem then
    _SP.Logger.LogWarn(string.format("s_Common_BattleAreaSystem:GetDefaultTransformForDebug, BattleAreaSystem is nil!"))
    return ResultTransform, nil
  end
  local UETrans = BattleAreaSystem:GetBattleAreaTransform(BattleAreaID)
  ResultTransform.location = _SP.TypeConversion.toLuaVector(UETrans.Translation)
  ResultTransform.rotator = _SP.TypeConversion.toLuaRotator(UETrans.Rotation)
  return ResultTransform, UETrans
end

function s_Common_BattleAreaSystem:PreloadBattleAreaForDebug(BattleAreaID)
  local BattleAreaSystem = self:GetBattleAreaSystemUE()
  if nil == BattleAreaSystem then
    _SP.Logger.LogWarn(string.format("s_Common_BattleAreaSystem:PreloadBattleAreaForDebug, BattleAreaSystem is nil!"))
    return
  end
  BattleAreaSystem:DebugActiveBattleArea(BattleAreaID)
end

function s_Common_BattleAreaSystem:OnBattleAreaStartByTask()
  local BattleAreaSystem = self:GetBattleAreaSystemUE()
  if nil == BattleAreaSystem then
    _SP.Logger.LogWarn(string.format("s_Common_BattleAreaSystem:OnBattleAreaStartByTask, BattleAreaSystem is nil!"))
    return
  end
  self:StartBattleArea(BattleAreaSystem.CurrentPlayerActorByTask)
end

function s_Common_BattleAreaSystem:CreateBattleAreaForDungeon(BattleAreaID, BattleFieldID, Callback)
  local BattleAreaSystem = self:GetBattleAreaSystemUE()
  if nil == BattleAreaSystem then
    _SP.Logger.LogWarn(string.format("s_Common_BattleAreaSystem:LoadBattleAreaForDungeon, BattleAreaSystem is nil!"))
    return
  end
  if BattleAreaSystem:IsBattleAreaActive_Lua(BattleAreaID) then
    if nil ~= Callback then
      Callback.func(Callback.object, BattleAreaID)
    end
  else
    self.bWaitBattleAreaLoadFinishForDungeon = true
    self.LoadBattleAreaForDungeonCallback = Callback
    BattleAreaSystem:CreateBattleAreaForDungeon_Lua(BattleAreaID, BattleFieldID)
  end
end

function s_Common_BattleAreaSystem:OnBattleAreaLoadFinish(BattleAreaID)
  if self.bWaitBattleAreaLoadFinishForDungeon == true and self.LoadBattleAreaForDungeonCallback ~= nil and self.LoadBattleAreaForDungeonCallback.TargetID == BattleAreaID then
    self.LoadedBattleAreaIDForDungeon = BattleAreaID
  end
end

function s_Common_BattleAreaSystem:OnDungeonBattleAreaLoadFinishInternal()
  _SP.Logger.Log(string.format("s_Common_BattleAreaSystem:OnDungeonBattleAreaLoadFinishInternal, BattleAreaID=%d, TargetID=%d", self.LoadedBattleAreaIDForDungeon, self.LoadBattleAreaForDungeonCallback and self.LoadBattleAreaForDungeonCallback.TargetID or 0))
  if self.LoadBattleAreaForDungeonCallback ~= nil and nil ~= self.LoadBattleAreaForDungeonCallback.func then
    self.LoadBattleAreaForDungeonCallback.func(self.LoadBattleAreaForDungeonCallback.object, self.LoadedBattleAreaIDForDungeon)
  end
  self.bWaitBattleAreaLoadFinishForDungeon = false
  self.LoadBattleAreaForDungeonCallback = nil
  self.LoadedBattleAreaIDForDungeon = nil
end

function s_Common_BattleAreaSystem:DestroyBattleAreaForDungeon(BattleAreaID)
  local BattleAreaSystem = self:GetBattleAreaSystemUE()
  if nil == BattleAreaSystem then
    _SP.Logger.LogWarn(string.format("s_Common_BattleAreaSystem:LoadBattleAreaForDungeon, BattleAreaSystem is nil!"))
    return
  end
  BattleAreaSystem:DestroyBattleArea(BattleAreaID)
end

function s_Common_BattleAreaSystem:GetBattleFieldID(BattleAreaID)
  local BattleAreaSystem = self:GetBattleAreaSystemUE()
  if nil == BattleAreaSystem then
    _SP.Logger.LogWarn(string.format("s_Common_BattleAreaSystem:GetBattleFieldID, BattleAreaSystem is nil!"))
    return 0
  end
  return BattleAreaSystem:GetBattleFieldID(BattleAreaID)
end

return s_Common_BattleAreaSystem
