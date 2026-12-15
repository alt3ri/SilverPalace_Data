local s_Common_BattleMonsterSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local MAX_NUMBER_LIVING_MONSTERS = 20
local NUMBER_POP_PERF_CASE_CVAR = "SP.GymAutoFight.NumberPopPerfCase"
local NUMBER_POP_PERF_CASES = {
  [10] = true,
  [20] = true,
  [40] = true,
  [80] = true
}
local NUMBER_POP_PERF_LEVEL_NAME = "Gym_Battle_NumberPopPerf"
local INVALID_ID = -1

function s_Common_BattleMonsterSystem:GetConfiguredMaxMonsterNum()
  if UE.USPGameLuaFunctionLibrary.GetCurrentLevelName(_SP.GetWorld()) ~= NUMBER_POP_PERF_LEVEL_NAME then
    return MAX_NUMBER_LIVING_MONSTERS
  end
  local PerfCase = tonumber(UE.USPFunctionLibrary.GetCVar_CPP(NUMBER_POP_PERF_CASE_CVAR))
  if NUMBER_POP_PERF_CASES[PerfCase] then
    return PerfCase * 2
  end
  return MAX_NUMBER_LIVING_MONSTERS
end

local TOUCH_SCREEN_SETTING_ID = 170013
local PICK_MONSTER_MAX_DISTANCE = 20000.0
local PICK_DEBUG_CIRCLE_RADIUS = 5.0
local PICK_DEBUG_CIRCLE_DURATION = 2.0

function s_Common_BattleMonsterSystem:OnConstruct(StateWaitingList)
  self.InitWaitingHandle = nil
  self.EnableQuickTouch = true
  self.LoadingStateChangeEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnBattleMonsterConfigDataLoadFinish, self, self.OnLoadingStateChange)
  self.BattleMonsterSystemCPPEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.BattleMonsterSystemEvent, self, self.OnBattleMonsterSystemCPPEvent)
  self.InitWaitingHandle = nil
  self.MonsterIDMap = {}
  self.MonsterTypeMap = {}
  local MonsterTypeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MonsterTypeTable)
  for k, v in pairs(MonsterTypeTable) do
    self.MonsterTypeMap[v.ESP_MonsterType] = v.MonsterTier
  end
  self.MonsterInfoTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MonsterInfoTable)
  self.MonsterIconTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MonsterIconTable)
  self:InitMonsterTypeName()
  self.OnBattleMonsteSpawnDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnBattleMonsterDiedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnBattleMonsterDieEndDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.BattleMonsterSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleMonsterSystem.StaticClass())
  if nil == self.BattleMonsterSystem then
    _SP.Logger.LogWarn(string.format("s_Common_BattleMonsterSystem:OnInitializeNetworkData BattleMonsterSystem not found"))
    return
  end
  self.BattleMonsterSystem:SetMaxMonsterNum(self:GetConfiguredMaxMonsterNum())
  self.BattleMonsterSystem:AsyncLoadBattleMonsterSystemConfigData(self.ParentSubModule.SubModuleConfig.BattleMonsterSystemConfigPath)
  self.InitWaitingHandle = StateWaitingList:RegisterWaitingList("BattleMonsterConfigLoad")
end

function s_Common_BattleMonsterSystem:InitMonsterTypeName()
  self.MonsterType_ValToName = {}
  self.MonsterType_NameToVal = {}
  local maxVal = UE.ESP_MonsterType.GetMaxValue()
  for i = 0, maxVal - 1 do
    local name = UE.ESP_MonsterType.GetNameByValue(i)
    if name and "" ~= name then
      self.MonsterType_NameToVal[name] = i
      self.MonsterType_ValToName[i] = name
    end
  end
end

function s_Common_BattleMonsterSystem:OnInitializeNetworkData()
  self.WorldRegion = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
end

function s_Common_BattleMonsterSystem:OnClear(WaitingList)
  if self.BattleMonsterSystem ~= nil then
    self.BattleMonsterSystem:DestroyAllCachedMonsters()
  end
end

function s_Common_BattleMonsterSystem:OnLoadingStateChange()
  if self.InitWaitingHandle ~= nil then
    self.InitWaitingHandle:OnWaitingOver()
  end
  self.InitWaitingHandle = nil
end

function s_Common_BattleMonsterSystem:OnActive(...)
  if self.BattleMonsterSystem == nil then
    _SP.Logger.LogWarn(string.format("s_Common_BattleMonsterSystem:OnActive BattleMonsterSystem not found"))
    return
  end
  self.BattleMonsterSystem:ActivateSystem()
  self:RegisterQuickTouchPick()
  self:RegisterTouchScreenSettingChanged()
end

function s_Common_BattleMonsterSystem:OnUnInitialize()
  self:UnRegisterQuickTouchPick()
  self:UnRegisterTouchScreenSettingChanged()
  if self.BattleMonsterSystem == nil then
    _SP.Logger.LogWarn(string.format("s_Common_BattleMonsterSystem:OnClear BattleMonsterSystem not found"))
    return
  end
  self.BattleMonsterSystem:DeactivateSystem()
  self.BattleMonsterSystem:UnloadBattleMonsterSystemConfigData()
  self.BattleMonsterSystem = nil
  _SP.CppEventCenter:UnRegisterCppEvent(self.LoadingStateChangeEventID)
  self.LoadingStateChangeEventID = nil
  _SP.CppEventCenter:UnRegisterCppEvent(self.BattleMonsterSystemCPPEventID)
  self.BattleMonsterSystemCPPEventID = nil
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
  self.CoreTickHandle = nil
  self.InitWaitingHandle = nil
  self.MonsterIDMap = nil
end

function s_Common_BattleMonsterSystem:RegisterQuickTouchPick()
  if self.QuickTouchPickHandle ~= nil then
    return
  end
  self.UIControllerSubModule = self.ParentSubModule:GetOtherSubModule("CommonUISubModule")
  if nil == self.UIControllerSubModule then
    _SP.Logger.LogWarn("s_Common_BattleMonsterSystem:RegisterQuickTouchPick UIController submodule not found")
    return
  end
  self.QuickTouchPickHandle = self.UIControllerSubModule:RegisterOnQuickTouchScreen(self, self.OnQuickTouchScreen)
end

function s_Common_BattleMonsterSystem:UnRegisterQuickTouchPick()
  if self.QuickTouchPickHandle ~= nil and nil ~= self.UIControllerSubModule and nil ~= self.UIControllerSubModule:GetViewModel() then
    self.UIControllerSubModule:UnRegisterOnQuickTouchScreen(self.QuickTouchPickHandle)
  end
  self.QuickTouchPickHandle = nil
  self.UIControllerSubModule = nil
end

function s_Common_BattleMonsterSystem:SetQuickTouchEnabled(Enabled)
  self.EnableQuickTouch = true == Enabled
end

function s_Common_BattleMonsterSystem:RegisterTouchScreenSettingChanged()
  if self.TouchScreenSettingChangedDelegateHandle ~= nil then
    return
  end
  self.TouchScreenSettingChangedDelegateHandle = _SP.GameSettingSystem:RegisterGameSettingChangedDelegate(self, self.OnTouchScreenSettingChanged)
  self:ApplyTouchScreenSettingValue()
end

function s_Common_BattleMonsterSystem:UnRegisterTouchScreenSettingChanged()
  if self.TouchScreenSettingChangedDelegateHandle ~= nil then
    _SP.GameSettingSystem:UnRegisterGameSettingChangedDelegate(self.TouchScreenSettingChangedDelegateHandle)
  end
  self.TouchScreenSettingChangedDelegateHandle = nil
end

function s_Common_BattleMonsterSystem:OnTouchScreenSettingChanged(changed_setting_id)
  for SettingID, bChanged in pairs(changed_setting_id) do
    if true == bChanged and SettingID == TOUCH_SCREEN_SETTING_ID then
      self:ApplyTouchScreenSettingValue()
    end
  end
end

function s_Common_BattleMonsterSystem:ApplyTouchScreenSettingValue()
  local SettingValue = _SP.GameSettingSystem:GetSettingValue(TOUCH_SCREEN_SETTING_ID)
  if nil == SettingValue then
    return
  end
  local bEnabled = true == SettingValue or 1 == SettingValue
  self:SetQuickTouchEnabled(bEnabled)
  local PlayerController = UE.UGameplayStatics.GetPlayerController(_SP.GetWorld(), 0)
  if nil ~= PlayerController then
    PlayerController.bForceFeedbackEnabled = bEnabled
  end
end

function s_Common_BattleMonsterSystem:AbsoluteToViewportPixel(X, Y)
  local World = _SP.GetWorld()
  if nil == World then
    return nil, nil
  end
  local Geometry = UE.UWidgetLayoutLibrary.GetViewportWidgetGeometry(World)
  if nil == Geometry then
    return nil, nil
  end
  local LocalPosition = UE.USlateBlueprintLibrary.AbsoluteToLocal(Geometry, UE.FVector2D(X, Y))
  if nil == LocalPosition then
    return nil, nil
  end
  local Scale = UE.UWidgetLayoutLibrary.GetViewportScale(World)
  if nil == Scale or Scale <= 0 then
    Scale = 1
  end
  return LocalPosition.X * Scale, LocalPosition.Y * Scale
end

function s_Common_BattleMonsterSystem:OnQuickTouchScreen(Position)
  if not self.EnableQuickTouch then
    return
  end
  local PixelX, PixelY = self:AbsoluteToViewportPixel(Position.X, Position.Y)
  if nil == PixelX then
    return
  end
  local MonsterManageSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPMonsterManageSystem.StaticClass())
  if nil == MonsterManageSystem then
    return
  end
  local Candidates = MonsterManageSystem:GetHardLockableMonsters()
  local Target = UE.USPGameLuaFunctionLibrary.PickActorByScreenPosition(Candidates, UE.FVector2D(PixelX, PixelY), PICK_MONSTER_MAX_DISTANCE)
  if nil ~= Target then
    _SP.LockSystem:SetHardLockTarget(Target)
  end
end

function s_Common_BattleMonsterSystem:OnCoreTick(DeltaTime)
  local MaxNumberLivingMonsters = self:GetConfiguredMaxMonsterNum()
  if _SP.IsShipping == false and self.BattleMonsterSystem ~= nil and MaxNumberLivingMonsters < self.BattleMonsterSystem:GetCacheMonsterNum() then
    local BattleLevelID = 0
    local BattleFieldSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleFieldSystem.StaticClass())
    if nil ~= BattleFieldSystem then
      BattleLevelID = BattleFieldSystem:GetCurrentBattleFieldID()
    end
    _SP.UIManager:ShowErrorPanel(string.format("The maximum number of monsters alive has exceeded %d(BattleFieldID %d) Counter:%d", MaxNumberLivingMonsters, BattleLevelID, self.BattleMonsterSystem:GetCacheMonsterNum()), "")
  end
end

function s_Common_BattleMonsterSystem:OnBattleMonsterSystemCPPEvent(EventType)
  if EventType > 10 then
    local EventSubType = EventType % 10
    local MonsterUniqueID = EventType - EventSubType
    if 1 == EventSubType then
      self:OnBattleMonsterSpawned(MonsterUniqueID)
    elseif 2 == EventSubType then
      self:OnBattleMonsterDied(MonsterUniqueID)
    elseif 3 == EventSubType then
      self:OnBattleMonsterDieEnd(MonsterUniqueID)
    end
  end
end

function s_Common_BattleMonsterSystem:OnBattleMonsterSpawned(MonsterUniqueID)
  local MonsterHealthSystem = self.ParentSubModule:GetSubModuleSystem("MonsterHealthSystem")
  if nil ~= MonsterHealthSystem then
    MonsterHealthSystem:Register(MonsterUniqueID)
  end
  if nil ~= self.MonsterIDMap then
    local InstanceID = self.BattleMonsterSystem:GetBattleMonsterInstanceIDByUID(MonsterUniqueID)
    local ArchetypeID = self.BattleMonsterSystem:GetBattleMonsterArcheTypeIDByUID(MonsterUniqueID)
    self.MonsterIDMap[MonsterUniqueID] = {InstanceID = InstanceID, ArchetypeID = ArchetypeID}
    self.OnBattleMonsteSpawnDelegate:Broadcast(MonsterUniqueID, InstanceID, ArchetypeID)
    _SP.Logger.Log(string.format("s_Common_BattleMonsterSystem:OnBattleMonsterSpawned MonsterUniqueID:%d InstanceID:%d ArchetypeID:%d", MonsterUniqueID, InstanceID, ArchetypeID))
  end
end

function s_Common_BattleMonsterSystem:OnBattleMonsterDied(MonsterUniqueID)
  local InstanceID = 0
  local ArchetypeID = 0
  if self.MonsterIDMap and self.MonsterIDMap[MonsterUniqueID] ~= nil then
    InstanceID = self.MonsterIDMap[MonsterUniqueID].InstanceID
    ArchetypeID = self.MonsterIDMap[MonsterUniqueID].ArchetypeID
  end
  self.OnBattleMonsterDiedDelegate:Broadcast(MonsterUniqueID, InstanceID, ArchetypeID)
  _SP.Logger.Log(string.format("s_Common_BattleMonsterSystem:OnBattleMonsterDied MonsterUniqueID:%d InstanceID:%d ArchetypeID:%d", MonsterUniqueID, InstanceID, ArchetypeID))
end

function s_Common_BattleMonsterSystem:OnBattleMonsterDieEnd(MonsterUniqueID)
  _SP.Logger.Log(string.format("s_Common_BattleMonsterSystem:OnBattleMonsterDieEnd MonsterUniqueID:%d", MonsterUniqueID))
  local MonsterHealthSystem = self.ParentSubModule:GetSubModuleSystem("MonsterHealthSystem")
  if nil ~= MonsterHealthSystem then
    MonsterHealthSystem:UnRegister(MonsterUniqueID)
  end
  self.OnBattleMonsterDieEndDelegate:Broadcast(MonsterUniqueID)
end

function s_Common_BattleMonsterSystem:GetMonsterHealthWidgetType(MonsterUniqueID)
  if self.BattleMonsterSystem == nil then
    return 0
  end
  return self.BattleMonsterSystem:GetMonsterHealthWidgetType(MonsterUniqueID)
end

function s_Common_BattleMonsterSystem:GetBattleMonsterArcheTypeIDByInstanceID(InstanceID)
  if self.BattleMonsterSystem ~= nil then
    return self.BattleMonsterSystem:GetBattleMonsterArcheTypeIDByInstanceID(InstanceID)
  end
  return 0
end

function s_Common_BattleMonsterSystem:GetBattleMonsterArcheTypeIDByUID(UID)
  if self.BattleMonsterSystem ~= nil then
    return self.BattleMonsterSystem:GetBattleMonsterArcheTypeIDByUID(UID)
  end
  return 0
end

function s_Common_BattleMonsterSystem:GetDistrictLevelCorrectionID()
  if self.WorldRegion ~= nil then
    local SubRegionID = self.WorldRegion:GetCurrentMapID()
    local SubRegionConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubRegionData, SubRegionID)
    if SubRegionConfig then
      return SubRegionConfig.DistrictLevelCorrectionID or -1
    end
  end
  return -1
end

function s_Common_BattleMonsterSystem:GetBattleMonsterFinalLevel(MonsterInstanceID, DistrictLevelCorrectionID, MonsterLevelIDByGameplay, BattleFieldID)
  if self.BattleMonsterSystem == nil then
    _SP.Logger.LogWarn(string.format("s_Common_BattleMonsterSystem:GetBattleMonsterFinalLevel BattleMonsterSystem not found"))
    return 0
  end
  if nil == DistrictLevelCorrectionID then
    DistrictLevelCorrectionID = self:GetDistrictLevelCorrectionID()
  end
  local WorldLevel = 1
  local netMode = _SP.NetWork:IsNetMode()
  if netMode then
    WorldLevel = _SP.NetWork:GetWorldLevelCur()
  end
  if nil == MonsterLevelIDByGameplay then
    MonsterLevelIDByGameplay = -1
  end
  local MonsterLevelIDByConfig = -1
  local bDistrictLevelEnabled = true
  if nil ~= BattleFieldID then
    local BattleFieldConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BattleFieldSystemTable, BattleFieldID)
    if nil ~= BattleFieldConfig then
      if nil ~= BattleFieldConfig.MonsterLevelID then
        MonsterLevelIDByConfig = BattleFieldConfig.MonsterLevelID
      end
      if nil ~= BattleFieldConfig.DistrictLevelEnabled then
        bDistrictLevelEnabled = BattleFieldConfig.DistrictLevelEnabled
      end
    end
  end
  if self.BattleMonsterSystem ~= nil then
    return self.BattleMonsterSystem:GetMonsterFinalLevel(MonsterInstanceID, DistrictLevelCorrectionID, WorldLevel, MonsterLevelIDByGameplay, MonsterLevelIDByConfig, bDistrictLevelEnabled)
  end
  return 1
end

function s_Common_BattleMonsterSystem:GetIsMonsterStunByInstanceID(MonsterInsID)
  return self.BattleMonsterSystem and self.BattleMonsterSystem:GetIsMonsterStunByInstanceID(MonsterInsID) or false
end

function s_Common_BattleMonsterSystem:GetIsMonsterWeakByInstanceID(MonsterInsID)
  return self.BattleMonsterSystem and self.BattleMonsterSystem:GetIsMonsterWeakByInstanceID(MonsterInsID) or false
end

function s_Common_BattleMonsterSystem:GetMonsterStunPercentByInstanceID(MonsterInsID)
  return self.BattleMonsterSystem and self.BattleMonsterSystem:GetMonsterStunPercentByInstanceID(MonsterInsID) or 0
end

function s_Common_BattleMonsterSystem:RegisterOnBattleMonsterSpawn(luaobject, callback, ...)
  return self.OnBattleMonsteSpawnDelegate:Register(luaobject, callback, ...)
end

function s_Common_BattleMonsterSystem:UnregisterOnBattleMonsterSpawn(bindID)
  self.OnBattleMonsteSpawnDelegate:UnRegister(bindID)
end

function s_Common_BattleMonsterSystem:RegisterOnBattleMonsterDied(luaobject, callback, ...)
  return self.OnBattleMonsterDiedDelegate:Register(luaobject, callback, ...)
end

function s_Common_BattleMonsterSystem:UnregisterOnBattleMonsterDied(bindID)
  self.OnBattleMonsterDiedDelegate:UnRegister(bindID)
end

function s_Common_BattleMonsterSystem:RegisterOnBattleMonsterDieEnd(luaobject, callback, ...)
  return self.OnBattleMonsterDieEndDelegate:Register(luaobject, callback, ...)
end

function s_Common_BattleMonsterSystem:UnregisterOnBattleMonsterDieEnd(bindID)
  self.OnBattleMonsterDieEndDelegate:UnRegister(bindID)
end

function s_Common_BattleMonsterSystem:GetMonsterInfoIDByInstanceID(MonsterInsID)
  return UE.USPBattleMonsterSystem.GetMonsterInfoIDByInstanceID_CPP(_SP.GetWorld(), MonsterInsID)
end

function s_Common_BattleMonsterSystem:GetMonsterTypeByInstanceID(MonsterInsID)
  return UE.USPBattleMonsterSystem.GetMonsterTypeByInstanceID_CPP(_SP.GetWorld(), MonsterInsID)
end

function s_Common_BattleMonsterSystem:GetMonsterTypeByArcheTypeID(MonsterArcheTypeID)
  return UE.USPBattleMonsterSystem.GetMonsterTypeByArcheTypeID_CPP(_SP.GetWorld(), MonsterArcheTypeID)
end

function s_Common_BattleMonsterSystem:GetHealthBarStyleIDByInstanceID(MonsterInsID)
  return UE.USPBattleMonsterSystem.GetHealthBarStyleIDByInstanceID_CPP(_SP.GetWorld(), MonsterInsID)
end

function s_Common_BattleMonsterSystem:GetAllBattleMonsterInstanceIDs()
  return UE.USPBattleMonsterSystem.GetAllMonsterInstanceIDs_CPP(_SP.GetWorld())
end

function s_Common_BattleMonsterSystem:GetBattleMonsterArcheTypeIDByActor(MonsterActor)
  local bSuccess, MonsterInstanceID, MonsterArcheTypeID = self:GetMonsterIDsByActor(MonsterActor)
  if bSuccess then
    return self.BattleMonsterSystem and self.BattleMonsterSystem:GetBattleMonsterArcheTypeIDByInstanceID(MonsterInstanceID)
  end
  return nil
end

function s_Common_BattleMonsterSystem:GetMonsterIDsByActor(MonsterActor)
  if not self.BattleMonsterSystem then
    return false, 0, 0
  end
  return self.BattleMonsterSystem:GetMonsterIDsByActor(MonsterActor)
end

function s_Common_BattleMonsterSystem:GetMonsterInfoByMonsterInfoID(MonsterInfoID)
  if not MonsterInfoID then
    _SP.Logger.LogWarn("s_Common_BattleMonsterSystem:GetMonsterInfoByMonsterInfoID error ! MonsterInfoID is nil!")
    return nil
  end
  if MonsterInfoID > 0 then
    return self.MonsterInfoTable[MonsterInfoID]
  else
    _SP.Logger.LogWarn("s_Common_BattleMonsterSystem:GetMonsterInfoByMonsterInfoID error ! MonsterInfoID is less than or equal to 0! MonsterInfoID is %q", MonsterInfoID)
  end
end

function s_Common_BattleMonsterSystem:GetMonsterInfoByInstanceID(MonsterInsID)
  local CurMonsterInfoID = self:GetMonsterInfoIDByInstanceID(MonsterInsID)
  if not CurMonsterInfoID then
    _SP.Logger.LogWarn("s_Common_BattleMonsterSystem:GetMonsterInfoByInstanceID error ! DT_BattleMonster and DT_BattleMonsterInstance Can not find MonsterInfoID!  MonsterInsID is %q", MonsterInsID)
    return
  end
  if CurMonsterInfoID <= 0 then
    _SP.Logger.LogWarn("s_Common_BattleMonsterSystem:GetMonsterInfoByInstanceID Warning ! DT_BattleMonster does not have MonsterInfoID!  MonsterInsID is %q", MonsterInsID)
    local ArcheTypeID = self:GetBattleMonsterArcheTypeIDByInstanceID(MonsterInsID)
    local MonsterInfo = self:GetMonsterInfoByMonsterInfoID(ArcheTypeID)
    if not MonsterInfo then
      ArcheTypeID = MonsterInsID
      MonsterInfo = self:GetMonsterInfoByMonsterInfoID(ArcheTypeID)
    end
    return MonsterInfo
  else
    return self.MonsterInfoTable[CurMonsterInfoID]
  end
  return nil
end

function s_Common_BattleMonsterSystem:GetMonsterTypeIDByMonsterTypeName(MonsterTypeName)
  return self.MonsterTypeMap[MonsterTypeName]
end

function s_Common_BattleMonsterSystem:GetMonsterIconPathByIconID(IconID)
  local IconInfo = self.MonsterIconTable and self.MonsterIconTable[IconID]
  if not IconInfo then
    _SP.Logger.LogWarn("s_Common_BattleMonsterSystem:GetMonsterIconPathByIconID error ! C_MonsterIconTable not have IconID!  IconID is %q", IconID)
  end
  return IconInfo and IconInfo.IconPath
end

function s_Common_BattleMonsterSystem:GetMonsterHealthPercent(MonsterUID)
  if self.BattleMonsterSystem then
    return self.BattleMonsterSystem:GetMonsterHealthPercent(MonsterUID)
  end
  return 0
end

function s_Common_BattleMonsterSystem:SetHiddenAllMonsterCharacters(bHidden)
  if self.BattleMonsterSystem ~= nil then
    self.BattleMonsterSystem:SetHiddenAllMonsterCharacters(bHidden)
  end
end

return s_Common_BattleMonsterSystem
