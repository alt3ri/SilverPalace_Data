local s_BS_BattleSandBoxSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local DEFAULT_REACTION_TYPE = 2
local DEFAULT_BATTLE_MONSTER_ID = 36002
local DEFAULT_ENTER_BATTLE_MODE = "Big"
local BATTLE_SANDBOX_MAP_ID = 995001001001
local DEFAULT_BATTLE_AREA_ID = 303001011
local PREFERRED_ENTER_BATTLE_CONFIG_ID = 100100401
local DEFAULT_PATROL_MONSTER_TYPE_ID = 35001
local PATROL_MONSTER_TYPE_TABLE_PATH = "/Game/LogicRes/DevelopGame/NPCMonster/DataTable/PatrolMonsterTypeTable.PatrolMonsterTypeTable"
local TOD_TIME_PERIOD_OPTIONS = {
  "\230\173\163\229\141\136",
  "\229\164\156\230\153\154",
  "\230\184\133\230\153\168"
}
local TOD_TIME_PERIOD_BY_OPTION = {
  ["\230\173\163\229\141\136"] = 2,
  ["\229\164\156\230\153\154"] = 4,
  ["\230\184\133\230\153\168"] = 1
}
local TOD_WEATHER_OPTIONS = {
  "\230\153\180\229\164\169",
  "\233\155\168\229\164\169",
  "\233\155\168\229\144\142",
  "\233\155\190\229\164\169"
}
local TOD_WEATHER_BY_OPTION = {
  ["\230\153\180\229\164\169"] = 1,
  ["\233\155\168\229\164\169"] = 2,
  ["\233\155\168\229\144\142"] = 3,
  ["\233\155\190\229\164\169"] = 4
}
local DEFAULT_TOD_TIME_PERIOD_OPTION = "\230\173\163\229\141\136"
local DEFAULT_TOD_WEATHER_OPTION = "\230\153\180\229\164\169"
local ENTER_BATTLE_OPTIONS = {"\229\164\167\229\133\165\231\171\153", "\229\176\143\229\133\165\231\171\153"}
local ENTER_BATTLE_OPTION_TO_MODE = {
  ["\229\164\167\229\133\165\231\171\153"] = "Big",
  ["\229\176\143\229\133\165\231\171\153"] = "Little"
}
local ENTER_BATTLE_MODE_TO_OPTION = {Big = "\229\164\167\229\133\165\231\171\153", Little = "\229\176\143\229\133\165\231\171\153"}
local REACTION_NAME_BY_VALUE = {
  [1] = "None",
  [2] = "Henshin",
  [4] = "Escape",
  [5] = "Taunt"
}

local function GetReactionOption(ReactionType)
  if nil == ReactionType then
    return nil
  end
  local ReactionName = REACTION_NAME_BY_VALUE[ReactionType] or "Unknown"
  return string.format("%s (%d)", ReactionName, ReactionType)
end

function s_BS_BattleSandBoxSystem:OnConstruct(waitingList)
  self.SelectedReactionType = DEFAULT_REACTION_TYPE
  self.SelectedBattleMonsterID = DEFAULT_BATTLE_MONSTER_ID
  self.SelectedEnterBattleMode = DEFAULT_ENTER_BATTLE_MODE
  self.SelectedTODTimePeriod = TOD_TIME_PERIOD_BY_OPTION[DEFAULT_TOD_TIME_PERIOD_OPTION]
  self.SelectedTODWeather = TOD_WEATHER_BY_OPTION[DEFAULT_TOD_WEATHER_OPTION]
  self.AppliedBattleMonsterID = nil
  self.PendingBattleMonsterID = nil
  self.QueuedBattleMonsterID = nil
  self.PendingBattleFieldID = nil
  self.PendingBattleFieldAssetLoadHandle = nil
  self.BattleMonsterLoadHandle = nil
  self.NPCEnterBattleConfigTable = nil
  self.RuntimeEnterBattleConfigID = nil
  self.RuntimeEnterBattleConfig = nil
  self.NPCEnterBattleAssetsInfoOriginal = nil
  self.NPCEnterBattleAssetsInfoOverride = nil
  self.LeaveBattleFinishHandle = nil
  self.IsInitializingBattleMonsterSelection = false
  self.SelectedPatrolMonsterTypeID = DEFAULT_PATROL_MONSTER_TYPE_ID
end

function s_BS_BattleSandBoxSystem:OnInitializeNetworkData(waitingList)
  local WorldRegion = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if nil == WorldRegion then
    _SP.Logger.LogCfgError("BattleSandbox", nil, nil, "[BattleSandbox] initialize MapID failed: WorldRegionModule is nil")
    return
  end
  local SubSystems = WorldRegion.SubSystems
  if nil == SubSystems then
    _SP.Logger.LogCfgError("BattleSandbox", nil, nil, "[BattleSandbox] initialize MapID failed: WorldRegionModule.SubSystems is nil")
    return
  end
  local EnterMapCore = SubSystems and SubSystems.EnterMapCore
  if nil == EnterMapCore then
    _SP.Logger.LogCfgError("BattleSandbox", nil, nil, "[BattleSandbox] initialize MapID failed: EnterMapCore is nil")
    return
  end
  EnterMapCore.LogicMapID = BATTLE_SANDBOX_MAP_ID
  local RegionTransition = SubSystems and SubSystems.RegionTransition
  if nil == RegionTransition then
    _SP.Logger.LogCfgError("BattleSandbox", nil, nil, "[BattleSandbox] initialize MapID failed: RegionTransition is nil")
    return
  end
  RegionTransition:ReceiveFinishEnterMapMsg(nil)
  _SP.Logger.Log("[BattleSandbox] initialized WorldRegion MapID=%s", tostring(BATTLE_SANDBOX_MAP_ID))
end

function s_BS_BattleSandBoxSystem:OnInitialize(waitingList)
  local InstanceSystemModule = self:GetOtherSubModule("InstanceSystemModule")
  if nil == InstanceSystemModule then
    _SP.Logger.LogCfgError("BattleSandbox", nil, nil, "[BattleSandbox] initialize MapID failed: InstanceSystemModule is nil")
    return
  end
  InstanceSystemModule:UpdateMapID(BATTLE_SANDBOX_MAP_ID)
  local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if nil == GameSystemManager then
    _SP.Logger.LogCfgError("BattleSandbox", nil, nil, "[BattleSandbox] CreateBattleArea failed: GameSystemManager is nil")
    return
  end
  local BattleAreaSystem = GameSystemManager:GetGameSystem(UE.USPGameBattleAreaSystem.StaticClass())
  if nil == BattleAreaSystem then
    _SP.Logger.LogCfgError("BattleSandbox", nil, nil, "[BattleSandbox] CreateBattleArea failed: BattleAreaSystem is nil")
    return
  end
  if not BattleAreaSystem:CreateBattleArea(DEFAULT_BATTLE_AREA_ID) then
    _SP.Logger.LogCfgError("BattleSandbox", nil, nil, "[BattleSandbox] CreateBattleArea failed: BattleAreaID=%s", tostring(DEFAULT_BATTLE_AREA_ID))
    return
  end
  if not BattleAreaSystem:ActiveBattleArea(DEFAULT_BATTLE_AREA_ID) then
    _SP.Logger.LogCfgError("BattleSandbox", nil, nil, "[BattleSandbox] ActiveBattleArea failed: BattleAreaID=%s", tostring(DEFAULT_BATTLE_AREA_ID))
    return
  end
  _SP.Logger.Log("[BattleSandbox] created BattleArea, BattleAreaID=%s", tostring(DEFAULT_BATTLE_AREA_ID))
end

function s_BS_BattleSandBoxSystem:OnActive(waitingList)
  if not self:InitializeRuntimeEnterBattleConfig() then
    _SP.Logger.LogCfgError("BattleSandbox", nil, nil, "[BattleSandbox] activate failed: runtime enter battle config initialization failed")
    return
  end
  self:InstallBattleAssetsInfoOverride()
  local NPCFlowSystem = self:GetNPCFlowSystem()
  if nil ~= NPCFlowSystem then
    NPCFlowSystem:BeginDebugForceWolf()
  else
    _SP.Logger.LogCfgError("BattleSandbox", nil, nil, "[BattleSandbox] enable scene NPC force wolf failed: NPCFlowSystem is nil")
  end
  local NPCEnterBattleModule = self:GetOtherSubModule("NPCEnterBattle")
  if nil ~= NPCEnterBattleModule and nil == self.LeaveBattleFinishHandle then
    self.LeaveBattleFinishHandle = NPCEnterBattleModule:RegisterOnLeaveBattleFinish(self, self.OnLeaveBattleFinish)
    if nil == self.LeaveBattleFinishHandle then
      _SP.Logger.LogCfgError("BattleSandbox", nil, nil, "[BattleSandbox] register leave battle refresh callback failed")
    end
  end
  self:InitBattleSandBoxUI()
  self:RequestBattleMonsterPreload(self.SelectedBattleMonsterID)
end

function s_BS_BattleSandBoxSystem:OnClear(waitingList)
  self:DisableSceneNPCForceWolf()
  self:ClearGlobalNPCConfig()
end

function s_BS_BattleSandBoxSystem:OnUnInitialize()
  self:DisableSceneNPCForceWolf()
  self:ClearGlobalNPCConfig()
end

function s_BS_BattleSandBoxSystem:InstallBattleAssetsInfoOverride()
  local NPCEnterBattleModule = self:GetOtherSubModule("NPCEnterBattle")
  if nil == NPCEnterBattleModule or nil == self.RuntimeEnterBattleConfig then
    return
  end
  if nil ~= self.NPCEnterBattleAssetsInfoOverride then
    return
  end
  local OriginalFunc = NPCEnterBattleModule.GetBattleAssetsInfoByNPCInstance
  if nil == OriginalFunc then
    _SP.Logger.LogWarn("[BattleSandbox] install battle assets info override failed: interface unavailable")
    return
  end
  local System = self
  
  local function OverrideFunc(Module, NPCInstanceID)
    local RuntimeConfig = System.RuntimeEnterBattleConfig
    local BattleFieldID = nil ~= RuntimeConfig and tonumber(RuntimeConfig.OverrideBattleLevelID) or nil
    local BattleMonsterID = nil ~= RuntimeConfig and tonumber(RuntimeConfig.BattleMonsterID) or nil
    if nil == BattleFieldID or BattleFieldID <= 0 or nil == BattleMonsterID or BattleMonsterID <= 0 then
      return OriginalFunc(Module, NPCInstanceID)
    end
    local PreSpawnMonsterIDs = UE.TArray(0)
    PreSpawnMonsterIDs:Add(BattleMonsterID)
    _SP.Logger.Log("[BattleSandbox] override NPC battle assets info: BattleFieldID=%s, BattleMonsterID=%s, NPCInstanceID=%s", tostring(BattleFieldID), tostring(BattleMonsterID), tostring(NPCInstanceID))
    return BattleFieldID, PreSpawnMonsterIDs
  end
  
  self.NPCEnterBattleAssetsInfoOriginal = OriginalFunc
  self.NPCEnterBattleAssetsInfoOverride = OverrideFunc
  NPCEnterBattleModule.GetBattleAssetsInfoByNPCInstance = OverrideFunc
end

function s_BS_BattleSandBoxSystem:RestoreBattleAssetsInfoOverride()
  local NPCEnterBattleModule = self:GetOtherSubModule("NPCEnterBattle")
  if nil ~= NPCEnterBattleModule and nil ~= self.NPCEnterBattleAssetsInfoOverride and NPCEnterBattleModule.GetBattleAssetsInfoByNPCInstance == self.NPCEnterBattleAssetsInfoOverride then
    NPCEnterBattleModule.GetBattleAssetsInfoByNPCInstance = self.NPCEnterBattleAssetsInfoOriginal
  end
  self.NPCEnterBattleAssetsInfoOriginal = nil
  self.NPCEnterBattleAssetsInfoOverride = nil
end

function s_BS_BattleSandBoxSystem:InitializeRuntimeEnterBattleConfig()
  if self.RuntimeEnterBattleConfig ~= nil then
    return true
  end
  local NPCEnterBattleModule = self:GetOtherSubModule("NPCEnterBattle")
  if nil == NPCEnterBattleModule then
    _SP.Logger.LogCfgError("BattleSandbox", nil, nil, "[BattleSandbox] initialize runtime enter battle config failed: NPCEnterBattle module is nil")
    return false
  end
  local ConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_NPCEnterBattleConfigTable)
  if nil == ConfigTable then
    _SP.Logger.LogCfgError("BattleSandbox", nil, nil, "[BattleSandbox] initialize runtime enter battle config failed: config table is nil")
    return false
  end
  local MutableConfigTable = rawget(ConfigTable, "__protected") or ConfigTable
  local TemplateConfigID = PREFERRED_ENTER_BATTLE_CONFIG_ID
  local TemplateConfig = MutableConfigTable[TemplateConfigID]
  if nil == TemplateConfig then
    TemplateConfigID = nil
  end
  local MaxConfigID = 0
  for ConfigID, Config in pairs(MutableConfigTable) do
    if type(ConfigID) == "number" then
      MaxConfigID = math.max(MaxConfigID, ConfigID)
      local OverrideBattleLevelID = nil ~= Config and tonumber(Config.OverrideBattleLevelID) or nil
      if nil == TemplateConfig and nil ~= OverrideBattleLevelID and OverrideBattleLevelID > 0 and nil ~= Config.NPCMonsterShowInfoID and (nil == TemplateConfigID or ConfigID < TemplateConfigID) then
        TemplateConfigID = ConfigID
        TemplateConfig = Config
      end
    end
  end
  if nil == TemplateConfig then
    _SP.Logger.LogCfgError("BattleSandbox", nil, nil, "[BattleSandbox] initialize runtime enter battle config failed: valid template config not found")
    return false
  end
  local RuntimeConfigID = MaxConfigID + 1
  local RuntimeConfig = _SP.CopyTable(TemplateConfig, {})
  if nil == RuntimeConfig then
    _SP.Logger.LogCfgError("BattleSandbox", nil, nil, "[BattleSandbox] copy runtime enter battle config failed")
    return false
  end
  RuntimeConfig.ID = RuntimeConfigID
  RuntimeConfig.NPCExposeReactionType = self.SelectedReactionType
  MutableConfigTable[RuntimeConfigID] = RuntimeConfig
  local InstalledConfig = ConfigTable[RuntimeConfigID]
  if nil == InstalledConfig or InstalledConfig.ID ~= RuntimeConfigID or InstalledConfig.NPCExposeReactionType ~= self.SelectedReactionType then
    MutableConfigTable[RuntimeConfigID] = nil
    _SP.Logger.LogCfgError("BattleSandbox", nil, nil, "[BattleSandbox] install runtime enter battle config failed: ConfigID=%s", tostring(RuntimeConfigID))
    return false
  end
  self.NPCEnterBattleConfigTable = MutableConfigTable
  self.RuntimeEnterBattleConfigID = RuntimeConfigID
  self.RuntimeEnterBattleConfig = RuntimeConfig
  NPCEnterBattleModule:SetForceEnterBattleConfigID_GM(RuntimeConfigID)
  _SP.Logger.Log("[BattleSandbox] installed runtime enter battle config: TemplateConfigID=%s, RuntimeConfigID=%s, ReactionType=%s", tostring(TemplateConfigID), tostring(RuntimeConfigID), tostring(InstalledConfig.NPCExposeReactionType))
  return true
end

function s_BS_BattleSandBoxSystem:InitBattleSandBoxUI()
  _SP.Logger.Log("[BattleSandbox] initialize BattleSandBox controls")
  self:InitWeatherUI()
  self:BuildBattleConfigOptions()
  self:SetGlobalEnterBattleMode(DEFAULT_ENTER_BATTLE_MODE)
  self.IsInitializingBattleMonsterSelection = true
  self:RefreshOverrideComboBoxes()
  self.IsInitializingBattleMonsterSelection = false
  self:InitPatrolMonsterUI()
  local RefreshNPCTitle = "\229\136\183\230\150\176NPC"
end

function s_BS_BattleSandBoxSystem:InitWeatherUI()
  local TimePeriodTitle = "\230\151\182\233\151\180\230\174\181"
  local WeatherTitle = "\229\164\169\230\176\148"
  local ApplyWeatherTitle = "\231\161\174\229\174\154"
end

function s_BS_BattleSandBoxSystem:InitPatrolMonsterUI()
  self:BuildPatrolMonsterOptions()
  local ComboBoxTitle = "\229\183\161\233\128\187\230\128\170\231\177\187\229\158\139"
  local SpawnButtonTitle = "\231\148\159\230\136\144\229\183\161\233\128\187\230\128\170"
  local DefaultOption = self.PatrolMonsterTypeIDToOption[self.SelectedPatrolMonsterTypeID]
end

function s_BS_BattleSandBoxSystem:BuildBattleConfigOptions()
  local ConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_NPCEnterBattleConfigTable)
  if nil == ConfigTable then
    _SP.Logger.LogWarn("[BattleSandbox] C_NPCEnterBattleConfigTable is nil")
    return
  end
  local ReactionValues = {}
  local ReactionValueSet = {}
  local MonsterIDs = {}
  local MonsterIDSet = {}
  for _, ConfigRow in pairs(ConfigTable) do
    if nil ~= ConfigRow then
      local ReactionType = tonumber(ConfigRow.NPCExposeReactionType)
      if nil ~= ReactionType and ReactionType > 0 and true ~= ReactionValueSet[ReactionType] then
        ReactionValueSet[ReactionType] = true
        ReactionValues[#ReactionValues + 1] = ReactionType
      end
      local BattleMonsterID = tonumber(ConfigRow.BattleMonsterID)
      if nil ~= BattleMonsterID and BattleMonsterID > 0 and true ~= MonsterIDSet[BattleMonsterID] then
        MonsterIDSet[BattleMonsterID] = true
        MonsterIDs[#MonsterIDs + 1] = BattleMonsterID
      end
    end
  end
  table.sort(ReactionValues)
  table.sort(MonsterIDs)
  self.ReactionOptions = {}
  self.ReactionOptionToValue = {}
  for _, ReactionType in ipairs(ReactionValues) do
    local Option = GetReactionOption(ReactionType)
    self.ReactionOptions[#self.ReactionOptions + 1] = Option
    self.ReactionOptionToValue[Option] = ReactionType
  end
  self.MonsterOptions = {}
  self.MonsterOptionToID = {}
  self.MonsterIDToOption = {}
  local BattleMonsterSubModule = self:GetOtherSubModule("BattleMonsterSubModule")
  if nil == BattleMonsterSubModule then
    _SP.Logger.LogWarn("[BattleSandbox] BattleMonsterSubModule is nil, monster options will only show IDs")
  end
  for _, BattleMonsterID in ipairs(MonsterIDs) do
    local Option = tostring(BattleMonsterID)
    local MonsterInfo = nil ~= BattleMonsterSubModule and BattleMonsterSubModule:GetMonsterInfoByInstanceID(BattleMonsterID) or nil
    if nil ~= MonsterInfo and nil ~= MonsterInfo.Name then
      local MonsterName = _SP.MultiLanguageManager:GetLanguageTransData(MonsterInfo.Name)
      if nil ~= MonsterName and tostring(MonsterName) ~= "" then
        Option = string.format("%d %s", BattleMonsterID, tostring(MonsterName))
      end
    end
    self.MonsterOptions[#self.MonsterOptions + 1] = Option
    self.MonsterOptionToID[Option] = BattleMonsterID
    self.MonsterIDToOption[BattleMonsterID] = Option
  end
end

function s_BS_BattleSandBoxSystem:BuildPatrolMonsterOptions()
  self.PatrolMonsterOptions = {}
  self.PatrolMonsterOptionToTypeID = {}
  self.PatrolMonsterTypeIDToOption = {}
  self.PatrolMonsterTypeIDToBattleMonsterID = {}
  local LoadHandle = _SP.LoadManager:SyncLoadAsset(PATROL_MONSTER_TYPE_TABLE_PATH, "BattleSandbox")
  local PatrolMonsterTypeTable = nil ~= LoadHandle and _SP.LoadManager:GetLoadedAsset(LoadHandle) or nil
  if nil == PatrolMonsterTypeTable then
    _SP.Logger.LogCfgError("BattleSandbox", nil, nil, "[BattleSandbox] PatrolMonsterTypeTable load failed")
  else
    local RowNameArray = UE.UDataTableFunctionLibrary.GetDataTableRowNames(PatrolMonsterTypeTable, nil)
    local RowNames = nil ~= RowNameArray and RowNameArray:ToTable() or {}
    local PatrolMonsterRows = {}
    local TypeIDSet = {}
    for _, RowName in ipairs(RowNames) do
      local RowStruct = PatrolMonsterTypeTable.RowStruct()
      local Success = UE.UDataTableFunctionLibrary.GetDataTableRowFromName(PatrolMonsterTypeTable, RowName, RowStruct)
      local TypeID = Success and tonumber(RowStruct.TypeID) or nil
      local BattleMonsterID = Success and tonumber(RowStruct.BattleMonsterID) or nil
      if nil ~= TypeID and TypeID > 0 and nil ~= BattleMonsterID and BattleMonsterID > 0 and true ~= TypeIDSet[TypeID] then
        TypeIDSet[TypeID] = true
        PatrolMonsterRows[#PatrolMonsterRows + 1] = {
          TypeID = TypeID,
          BattleMonsterID = BattleMonsterID,
          Description = tostring(RowStruct.Description or "")
        }
      end
    end
    table.sort(PatrolMonsterRows, function(Left, Right)
      return Left.TypeID < Right.TypeID
    end)
    for _, PatrolMonsterRow in ipairs(PatrolMonsterRows) do
      local Option = tostring(PatrolMonsterRow.TypeID)
      if PatrolMonsterRow.Description ~= "" then
        Option = string.format("%d %s", PatrolMonsterRow.TypeID, PatrolMonsterRow.Description)
      end
      self.PatrolMonsterOptions[#self.PatrolMonsterOptions + 1] = Option
      self.PatrolMonsterOptionToTypeID[Option] = PatrolMonsterRow.TypeID
      self.PatrolMonsterTypeIDToOption[PatrolMonsterRow.TypeID] = Option
      self.PatrolMonsterTypeIDToBattleMonsterID[PatrolMonsterRow.TypeID] = PatrolMonsterRow.BattleMonsterID
    end
  end
  if self.PatrolMonsterTypeIDToOption[DEFAULT_PATROL_MONSTER_TYPE_ID] == nil then
    local DefaultOption = tostring(DEFAULT_PATROL_MONSTER_TYPE_ID)
    table.insert(self.PatrolMonsterOptions, 1, DefaultOption)
    self.PatrolMonsterOptionToTypeID[DefaultOption] = DEFAULT_PATROL_MONSTER_TYPE_ID
    self.PatrolMonsterTypeIDToOption[DEFAULT_PATROL_MONSTER_TYPE_ID] = DefaultOption
    self.PatrolMonsterTypeIDToBattleMonsterID[DEFAULT_PATROL_MONSTER_TYPE_ID] = DEFAULT_BATTLE_MONSTER_ID
  end
end

function s_BS_BattleSandBoxSystem:RefreshOverrideComboBoxes()
  local ReactionOption = GetReactionOption(self.SelectedReactionType)
  local MonsterOption = self.SelectedBattleMonsterID ~= nil and self.MonsterIDToOption[self.SelectedBattleMonsterID] or nil
  local EnterBattleOption = ENTER_BATTLE_MODE_TO_OPTION[self.SelectedEnterBattleMode]
  local EnterBattleTitle = "\229\133\165\231\171\153\231\177\187\229\158\139"
  local ReactionTitle = "\230\143\173\229\143\145\232\161\168\231\142\176"
  local BattleMonsterTitle = "\230\143\173\229\143\145\230\128\170\231\137\169ID"
end

function s_BS_BattleSandBoxSystem:OnSelectTODTimePeriod(Element, Index)
  local TimePeriod = TOD_TIME_PERIOD_BY_OPTION[tostring(Element)]
  if nil == TimePeriod then
    _SP.Logger.LogWarn("[BattleSandbox] invalid TOD time period option: %s", tostring(Element))
    return
  end
  self.SelectedTODTimePeriod = TimePeriod
end

function s_BS_BattleSandBoxSystem:OnSelectTODWeather(Element, Index)
  local Weather = TOD_WEATHER_BY_OPTION[tostring(Element)]
  if nil == Weather then
    _SP.Logger.LogWarn("[BattleSandbox] invalid TOD weather option: %s", tostring(Element))
    return
  end
  self.SelectedTODWeather = Weather
end

function s_BS_BattleSandBoxSystem:OnSelectPatrolMonsterType(Element, Index)
  local PatrolMonsterTypeID = self.PatrolMonsterOptionToTypeID[tostring(Element)]
  if nil == PatrolMonsterTypeID then
    _SP.Logger.LogWarn("[BattleSandbox] invalid patrol monster option: %s", tostring(Element))
    return
  end
  self.SelectedPatrolMonsterTypeID = PatrolMonsterTypeID
end

function s_BS_BattleSandBoxSystem:OnSelectEnterBattleMode(Element, Index)
  local EnterBattleMode = ENTER_BATTLE_OPTION_TO_MODE[tostring(Element)]
  if nil == EnterBattleMode then
    _SP.Logger.LogWarn("[BattleSandbox] invalid enter battle option: %s", tostring(Element))
    return
  end
  self:SetGlobalEnterBattleMode(EnterBattleMode)
end

function s_BS_BattleSandBoxSystem:OnSelectReactionType(Element, Index)
  local ReactionType = self.ReactionOptionToValue[tostring(Element)]
  if nil == ReactionType then
    _SP.Logger.LogWarn("[BattleSandbox] invalid expose reaction option: %s", tostring(Element))
    return
  end
  self.SelectedReactionType = ReactionType
  if nil == self.RuntimeEnterBattleConfig then
    _SP.Logger.LogWarn("[BattleSandbox] runtime enter battle config is nil")
    return
  end
  self.RuntimeEnterBattleConfig.NPCExposeReactionType = ReactionType
end

function s_BS_BattleSandBoxSystem:OnSelectBattleMonster(Element, Index)
  local BattleMonsterID = self.MonsterOptionToID[tostring(Element)]
  if nil == BattleMonsterID or BattleMonsterID <= 0 then
    _SP.Logger.LogWarn("[BattleSandbox] invalid battle monster option: %s", tostring(Element))
    return
  end
  self.SelectedBattleMonsterID = BattleMonsterID
  if self.IsInitializingBattleMonsterSelection then
    return
  end
  self:RequestBattleMonsterPreload(BattleMonsterID)
end

function s_BS_BattleSandBoxSystem:ApplyTODWeather()
  local TODModule = self:GetOtherSubModule("TODModule")
  if nil == TODModule then
    _SP.Logger.LogWarn("[BattleSandbox] TODModule is nil")
    return
  end
  if nil == self.SelectedTODTimePeriod or nil == self.SelectedTODWeather then
    _SP.Logger.LogWarn("[BattleSandbox] invalid TOD selection: TimePeriod=%s, Weather=%s", tostring(self.SelectedTODTimePeriod), tostring(self.SelectedTODWeather))
    return
  end
  TODModule:SetTOD(self.SelectedTODTimePeriod, self.SelectedTODWeather)
  local NPCFlowSystem = self:GetNPCFlowSystem()
  if nil == NPCFlowSystem then
    _SP.Logger.LogWarn("[BattleSandbox] apply NPC weather failed: NPCFlowSystem is nil")
    return
  end
  if nil == NPCFlowSystem.OnGameTimePeriodChange then
    _SP.Logger.LogWarn("[BattleSandbox] apply NPC weather failed: NPCFlow time/weather interface is unavailable")
    return
  end
  NPCFlowSystem:OnGameTimePeriodChange(self.SelectedTODTimePeriod, self.SelectedTODWeather)
  _SP.Logger.Log("[BattleSandbox] applied TOD: TimePeriod=%s, Weather=%s", tostring(self.SelectedTODTimePeriod), tostring(self.SelectedTODWeather))
end

function s_BS_BattleSandBoxSystem:RefreshNPCFlow()
  local NPCFlowSystem = self:GetNPCFlowSystem()
  if nil == NPCFlowSystem or nil == NPCFlowSystem.RefreshNPCFlow then
    _SP.Logger.LogWarn("[BattleSandbox] refresh NPC failed: NPCFlow refresh interface is unavailable")
    return
  end
  NPCFlowSystem:RefreshNPCFlow()
  _SP.Logger.Log("[BattleSandbox] refreshed NPCFlow")
end

function s_BS_BattleSandBoxSystem:OnLeaveBattleFinish()
  _SP.Logger.Log("[BattleSandbox] leave battle finished, refresh NPCFlow")
  self:RefreshNPCFlow()
end

function s_BS_BattleSandBoxSystem:SpawnPatrolMonster()
  local PatrolMonsterTypeID = self.SelectedPatrolMonsterTypeID
  if nil == PatrolMonsterTypeID or PatrolMonsterTypeID <= 0 then
    _SP.Logger.LogCfgError("BattleSandbox", nil, nil, "[BattleSandbox] spawn patrol monster failed: invalid PatrolMonsterTypeID=%s", tostring(PatrolMonsterTypeID))
    return
  end
  local BattleMonsterID = nil ~= self.PatrolMonsterTypeIDToBattleMonsterID and self.PatrolMonsterTypeIDToBattleMonsterID[PatrolMonsterTypeID] or nil
  if nil == BattleMonsterID or BattleMonsterID <= 0 then
    _SP.Logger.LogCfgError("BattleSandbox", nil, nil, "[BattleSandbox] spawn patrol monster failed: BattleMonsterID not found for PatrolMonsterTypeID=%s", tostring(PatrolMonsterTypeID))
    return
  end
  local BattleFieldID = self:GetBattleSandBoxBattleFieldID()
  if nil == BattleFieldID or BattleFieldID <= 0 then
    _SP.Logger.LogCfgError("BattleSandbox", nil, nil, "[BattleSandbox] spawn patrol monster failed: invalid BattleFieldID=%s", tostring(BattleFieldID))
    return
  end
  local NPCMonsterModule = self:GetOtherSubModule("NPCMonster")
  if nil == NPCMonsterModule then
    _SP.Logger.LogCfgError("BattleSandbox", nil, nil, "[BattleSandbox] spawn patrol monster failed: NPCMonster module is nil")
    return
  end
  local NPCMonsterSystem = NPCMonsterModule:GetSubModuleSystem("NPCMonsterManager")
  if nil == NPCMonsterSystem or nil == NPCMonsterSystem.CreateDebugPatrolMonster then
    _SP.Logger.LogCfgError("BattleSandbox", nil, nil, "[BattleSandbox] spawn patrol monster failed: CreateDebugPatrolMonster is unavailable")
    return
  end
  NPCMonsterSystem:CreateDebugPatrolMonster(BattleMonsterID, DEFAULT_BATTLE_AREA_ID, BattleFieldID)
  _SP.Logger.Log("[BattleSandbox] requested patrol monster spawn: TypeID=%s, BattleMonsterID=%s, BattleAreaID=%s, BattleFieldID=%s", tostring(PatrolMonsterTypeID), tostring(BattleMonsterID), tostring(DEFAULT_BATTLE_AREA_ID), tostring(BattleFieldID))
end

function s_BS_BattleSandBoxSystem:SetGlobalEnterBattleMode(EnterBattleMode)
  local NPCEnterBattleModule = self:GetOtherSubModule("NPCEnterBattle")
  if nil == NPCEnterBattleModule then
    _SP.Logger.LogWarn("[BattleSandbox] NPCEnterBattle module is nil")
    return
  end
  if "Big" == EnterBattleMode then
    NPCEnterBattleModule:SetForceLittlePassive(false)
    NPCEnterBattleModule:SetForceBigPassive(true)
  elseif "Little" == EnterBattleMode then
    NPCEnterBattleModule:SetForceBigPassive(false)
    NPCEnterBattleModule:SetForceLittlePassive(true)
  else
    _SP.Logger.LogWarn("[BattleSandbox] invalid enter battle mode: %s", tostring(EnterBattleMode))
    return
  end
  self.SelectedEnterBattleMode = EnterBattleMode
end

function s_BS_BattleSandBoxSystem:GetNPCFlowSystem()
  local NPCFlowModule = self:GetOtherSubModule("NPCFlow")
  if nil == NPCFlowModule then
    return nil
  end
  local NPCFlowSystem = NPCFlowModule:GetSubModuleSystem("NPCFlowManager")
  if nil == NPCFlowSystem then
    return nil
  end
  return NPCFlowSystem
end

function s_BS_BattleSandBoxSystem:GetBattleSandBoxBattleFieldID()
  local EnterBattleConfig = self.RuntimeEnterBattleConfig
  local OverrideBattleFieldID = nil ~= EnterBattleConfig and tonumber(EnterBattleConfig.OverrideBattleLevelID) or nil
  if nil ~= OverrideBattleFieldID and OverrideBattleFieldID > 0 then
    _SP.Logger.Log("[BattleSandbox] resolve preload BattleField from enter battle config: ConfigID=%s, BattleFieldID=%s", tostring(self.RuntimeEnterBattleConfigID), tostring(OverrideBattleFieldID))
    return OverrideBattleFieldID
  end
  _SP.Logger.LogWarn("[BattleSandbox] preload battle monster failed: ConfigID=%s OverrideBattleLevelID=%s", tostring(self.RuntimeEnterBattleConfigID), tostring(OverrideBattleFieldID))
  return nil
end

function s_BS_BattleSandBoxSystem:RequestBattleMonsterPreload(BattleMonsterID)
  if self.PendingBattleMonsterID ~= nil then
    self.QueuedBattleMonsterID = BattleMonsterID
    return
  end
  local BattleFieldID = self:GetBattleSandBoxBattleFieldID()
  local BattleFieldModule = self:GetOtherSubModule("BattleFieldModule")
  if nil == BattleFieldID then
    return
  end
  if nil == BattleFieldModule then
    _SP.Logger.LogWarn("[BattleSandbox] preload battle monster failed: BattleFieldModule is nil")
    return
  end
  self:ClearBattleMonsterLoadDelegate()
  self.PendingBattleMonsterID = BattleMonsterID
  self.PendingBattleFieldID = BattleFieldID
  self.BattleMonsterLoadHandle = BattleFieldModule:RegisterBattleFieldAssetLoadFinishDelegate(self, self.OnBattleMonsterPreloadFinish)
  if nil == self.BattleMonsterLoadHandle then
    _SP.Logger.LogWarn("[BattleSandbox] preload battle monster failed: register load delegate failed")
    self.PendingBattleMonsterID = nil
    self.PendingBattleFieldID = nil
    return
  end
  local PreSpawnMonsterIDs = UE.TArray(0)
  PreSpawnMonsterIDs:Add(BattleMonsterID)
  local AssetLoadHandle = BattleFieldModule:LoadBattleFieldAssets(BattleFieldID, true, PreSpawnMonsterIDs, "BattleSandbox")
  if nil == AssetLoadHandle or AssetLoadHandle <= 0 then
    _SP.Logger.LogCfgError("BattleSandbox", nil, nil, "[BattleSandbox] preload battle monster failed: invalid AssetLoadHandle=%s", tostring(AssetLoadHandle))
    self:ClearBattleMonsterLoadDelegate()
    self.PendingBattleMonsterID = nil
    self.PendingBattleFieldID = nil
    self.PendingBattleFieldAssetLoadHandle = nil
    return
  end
  self.PendingBattleFieldAssetLoadHandle = AssetLoadHandle
  _SP.Logger.Log("[BattleSandbox] preload battle monster started: BattleFieldID=%s, BattleMonsterID=%s, AssetLoadHandle=%s", tostring(BattleFieldID), tostring(BattleMonsterID), tostring(AssetLoadHandle))
end

function s_BS_BattleSandBoxSystem:OnBattleMonsterPreloadFinish(AssetLoadHandle)
  if self.PendingBattleFieldAssetLoadHandle ~= AssetLoadHandle or self.PendingBattleMonsterID == nil then
    return
  end
  local BattleFieldID = self.PendingBattleFieldID
  local LoadedBattleMonsterID = self.PendingBattleMonsterID
  local QueuedBattleMonsterID = self.QueuedBattleMonsterID
  self:ClearBattleMonsterLoadDelegate()
  self.PendingBattleMonsterID = nil
  self.PendingBattleFieldID = nil
  self.PendingBattleFieldAssetLoadHandle = nil
  self.QueuedBattleMonsterID = nil
  if nil ~= QueuedBattleMonsterID and QueuedBattleMonsterID ~= LoadedBattleMonsterID then
    self:RequestBattleMonsterPreload(QueuedBattleMonsterID)
    return
  end
  if nil == self.RuntimeEnterBattleConfig then
    _SP.Logger.LogWarn("[BattleSandbox] apply preloaded battle monster failed: runtime config is nil")
    return
  end
  self.AppliedBattleMonsterID = LoadedBattleMonsterID
  self.RuntimeEnterBattleConfig.BattleMonsterID = LoadedBattleMonsterID
  _SP.Logger.Log("[BattleSandbox] preload battle monster finished and applied: BattleFieldID=%s, BattleMonsterID=%s", tostring(BattleFieldID), tostring(LoadedBattleMonsterID))
end

function s_BS_BattleSandBoxSystem:ClearBattleMonsterLoadDelegate()
  if self.BattleMonsterLoadHandle == nil then
    return
  end
  local BattleFieldModule = self:GetOtherSubModule("BattleFieldModule")
  if nil ~= BattleFieldModule then
    BattleFieldModule:UnregisterBattleFieldAssetLoadFinishDelegate(self.BattleMonsterLoadHandle)
  end
  self.BattleMonsterLoadHandle = nil
end

function s_BS_BattleSandBoxSystem:DisableSceneNPCForceWolf()
  local NPCFlowSystem = self:GetNPCFlowSystem()
  if nil == NPCFlowSystem then
    return
  end
  NPCFlowSystem:EndDebugForceWolf()
end

function s_BS_BattleSandBoxSystem:RestoreRuntimeEnterBattleConfig()
  local NPCEnterBattleModule = self:GetOtherSubModule("NPCEnterBattle")
  if nil ~= NPCEnterBattleModule then
    NPCEnterBattleModule:SetForceEnterBattleConfigID_GM(0)
  end
  if nil ~= self.NPCEnterBattleConfigTable and nil ~= self.RuntimeEnterBattleConfigID then
    self.NPCEnterBattleConfigTable[self.RuntimeEnterBattleConfigID] = nil
  end
  self.NPCEnterBattleConfigTable = nil
  self.RuntimeEnterBattleConfigID = nil
  self.RuntimeEnterBattleConfig = nil
end

function s_BS_BattleSandBoxSystem:ClearGlobalNPCConfig()
  self:RestoreBattleAssetsInfoOverride()
  self:ClearBattleMonsterLoadDelegate()
  self.PendingBattleMonsterID = nil
  self.QueuedBattleMonsterID = nil
  self.PendingBattleFieldID = nil
  self.PendingBattleFieldAssetLoadHandle = nil
  self.AppliedBattleMonsterID = nil
  self:RestoreRuntimeEnterBattleConfig()
  local NPCEnterBattleModule = self:GetOtherSubModule("NPCEnterBattle")
  if nil ~= NPCEnterBattleModule then
    if nil ~= self.LeaveBattleFinishHandle then
      NPCEnterBattleModule:UnBindLeaveBattleFinishCallback(self.LeaveBattleFinishHandle)
    end
    NPCEnterBattleModule:SetForceBigPassive(false)
    NPCEnterBattleModule:SetForceLittlePassive(false)
  end
  self.LeaveBattleFinishHandle = nil
end

return s_BS_BattleSandBoxSystem
