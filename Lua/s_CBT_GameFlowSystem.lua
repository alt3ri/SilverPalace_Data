local s_CBT_GameFlowSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local COMMON_BATTLE_TEST_DEBUG_TABLE_TYPE = "C_CommonBattleTestDebugTable"
local COMMON_BATTLE_TEST_HANDLER_ROOT_PATH = "Module/MainModule_CommonBattleTest/BattleTestHandler/"
local COMMON_BATTLE_TEST_BASE_HANDLER_PATH = COMMON_BATTLE_TEST_HANDLER_ROOT_PATH .. "BattleTestHandler_Base"
local COMMON_BATTLE_TEST_HANDLER_LEVEL_NAMES = {
  dun_soullessone_p = "Dun_SoullessOne_P",
  traintest = "TrainTest",
  dun_crematorium01_pv1_0 = "Dun_Crematorium01_PV1_0"
}
local COMMON_BATTLE_TEST_DEBUG_PANEL_NAME = "CommonBattleTest"
local DEBUG_PANEL_INPUT_WIDTH = 500
local DEBUG_PANEL_CONTROL_PADDING_LEFT = 32
local DEBUG_PANEL_ROW_PADDING_TOP = 80
local BATTLE_AREA_START_RETRY_FRAME_INTERVAL = 30
local BATTLE_AREA_START_MAX_RETRY_COUNT = 20
local PLAYER_FRONT_SPAWN_GROUP = "CommonBattleTest_PlayerFront"
local NPC_DEBUG_SYSTEM_CONFIG_PATH = "/Game/LogicRes/DevelopGame/BattleDevelop/WorldConfig/System/NPCDebug/DA_NPCDebugSystemConfig.DA_NPCDebugSystemConfig"
local ELEMENT_STATE_TYPES_FOR_DEBUG = {
  UE.ESPElementStateType.Fire,
  UE.ESPElementStateType.Ice,
  UE.ESPElementStateType.Thunder,
  UE.ESPElementStateType.Gravity,
  UE.ESPElementStateType.Radiation,
  UE.ESPElementStateType.Silver,
  UE.ESPElementStateType.BlackIron
}

function s_CBT_GameFlowSystem:OnConstruct()
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.CurrentBattleTestConfig = nil
  self.DebugCreatedBattleAreaIDs = {}
  self.DebugBattleAreaID = nil
  self.DebugBattleAreaFinishHandle = nil
  self.DebugBattleAreaInBattleID = nil
  self.BattleFieldLoadHandle = nil
  self.BattleTestHandler = nil
  self.DebugInputRows = nil
  self.PendingBattleAreaStartConfig = nil
  self.BattleAreaStartRetryFrameCount = 0
  self.BattleAreaStartRetryCount = 0
  self.bPendingBattleFieldStart = false
  self.bConfiguredBattleFieldStartDeferred = false
  self.NPCDebugSystemEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.MonsterTrainingSystemEvent, self, self.OnNPCDebugSystemReady)
  self.NPCDebugBattleMonsterEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.BattleMonsterSystemEvent, self, self.OnNPCDebugBattleMonsterEvent)
  self.bNPCDebugBattleLevelLoading = false
  self.bNPCDebugBattleStarted = false
  self.PendingNPCDebugSpawnCommand = nil
  self.PendingNPCDebugTeamID = nil
  self.PendingNPCDebugTeamBirthPositions = nil
  self.NPCDebugBattleStartHandle = nil
  self.NPCDebugMonsterSkillsByArchetype = {}
  self.bElementAbnormalDisabledForDebug = false
  self.bElementAccumulationDisabledForDebug = false
  self:ResetNPCDebugMonsterUIDs(false)
end

function s_CBT_GameFlowSystem:OnInitialize(WaitingList)
  local BattleTestConfig = self:GetBattleTestConfig()
  self:LoadNPCDebugSystemData()
  self:RegisterDebugPanel(BattleTestConfig)
  if nil == BattleTestConfig then
    BattleTestConfig = self:CreateDefaultBattleTestConfig()
  end
  self.CurrentBattleTestConfig = BattleTestConfig
  self:CreateBattleTestHandler(BattleTestConfig)
  self:CallBattleTestHandlerFunction("OnInitialize", WaitingList)
  local SpotlightModule = _SP.ModuleManager:GetSubModule("SpotLight")
  if nil ~= SpotlightModule then
    local BattleTestConfigData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BattleEnvTestConfig)
    if nil ~= BattleTestConfigData and nil ~= BattleTestConfigData.SpotlightID then
      SpotlightModule:AddSpotLight(SpotlightModule.SubModuleConfig.SpotLightKey.CommonBattleTest, BattleTestConfigData.SpotlightID)
    end
  end
end

function s_CBT_GameFlowSystem:OnInitializeNetworkData(WaitingList)
  self:CallBattleTestHandlerFunction("OnInitializeNetworkData", WaitingList)
end

function s_CBT_GameFlowSystem:OnActive(WaitingList)
  self:RegisterDebugPanel(self.CurrentBattleTestConfig)
  if _SP.WorldStateSystem ~= nil then
    _SP.WorldStateSystem:OnBattleStartDirectly()
  end
  if nil ~= self.ParentSubModule then
    local RoleManagerSubModule = self.ParentSubModule:GetOtherSubModule("RoleManager")
    local NPCEnterBattle = self.ParentSubModule:GetOtherSubModule("NPCEnterBattle")
    if nil ~= RoleManagerSubModule and nil ~= NPCEnterBattle then
      local CharacterOperatorSystem = RoleManagerSubModule:GetSubModuleSystem("CharacterOperatorSystem")
      if nil ~= CharacterOperatorSystem then
        CharacterOperatorSystem:RefreshBattleAttributesToCharacters()
        CharacterOperatorSystem:InitCharacterAffix()
      end
      if nil == self.BattleTestHandler or nil == self.BattleTestHandler.CustomEnterBattle then
        NPCEnterBattle:NormalEnterBattle()
      end
    end
  end
  self:CallBattleTestHandlerFunction("OnActive", WaitingList)
  if self.CurrentBattleTestConfig == nil then
    return
  end
  local bBattleAreaStarted = self:TryStartBattleArea(self.CurrentBattleTestConfig)
  if nil ~= self.PendingBattleAreaStartConfig then
    self.bPendingBattleFieldStart = true
    return
  end
  local ConfiguredBattleAreaID = tonumber(self.CurrentBattleTestConfig.BattleAreaID)
  if nil ~= ConfiguredBattleAreaID and ConfiguredBattleAreaID > 0 and self:IsBattleAreaInProgress() then
    if true == bBattleAreaStarted then
      self:StartConfiguredBattleField()
    end
    return
  end
  if nil ~= ConfiguredBattleAreaID and ConfiguredBattleAreaID > 0 and true ~= bBattleAreaStarted then
    return
  end
  self:StartConfiguredBattleField()
end

function s_CBT_GameFlowSystem:OnClear(WaitingList)
  self:CallBattleTestHandlerFunction("OnClear", WaitingList)
  self:ClearNPCDebugSystem()
  self:ClearBattleRuntimeState()
end

function s_CBT_GameFlowSystem:OnUnInitialize()
  local SpotlightModule = _SP.ModuleManager:GetSubModule("SpotLight")
  if nil ~= SpotlightModule then
    SpotlightModule:RemoveSpotLight(SpotlightModule.SubModuleConfig.SpotLightKey.CommonBattleTest)
  end
  self:DestroyBattleTestHandler()
  self:ClearNPCDebugSystem()
  if nil ~= self.NPCDebugSystemEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.NPCDebugSystemEventID)
    self.NPCDebugSystemEventID = nil
  end
  if nil ~= self.NPCDebugBattleMonsterEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.NPCDebugBattleMonsterEventID)
    self.NPCDebugBattleMonsterEventID = nil
  end
  if nil ~= self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  self:ClearBattleRuntimeState()
end

function s_CBT_GameFlowSystem:OnCoreTick(DeltaTime)
  self:TryStartPendingBattleArea(false)
  self:RefreshNPCDebugMonsterUIDOptions()
  if self.bElementAbnormalDisabledForDebug == true or true == self.bElementAccumulationDisabledForDebug then
    self:RemoveSelectedNPCAllElementStates(false)
  end
  self:CallBattleTestHandlerFunction("OnCoreTick", DeltaTime)
end

function s_CBT_GameFlowSystem:ResetNPCDebugMonsterUIDs(bRefreshOptions)
  self.NPCDebugMonsterUIDs = {}
  self.bNPCDebugMonsterUIDsDirty = true == bRefreshOptions
end

function s_CBT_GameFlowSystem:ClearBattleFieldLoadState()
  self:UnregisterBattleFieldLoadDelegate()
  self.BattleFieldAssetLoadHandle = nil
end

function s_CBT_GameFlowSystem:RegisterNPCDebugBattleStartDelegate(BattleFieldModule)
  if self.NPCDebugBattleStartHandle ~= nil then
    return true
  end
  if nil == BattleFieldModule then
    return false
  end
  self.NPCDebugBattleStartHandle = BattleFieldModule:RegisterOnStartBattleField(self, self.OnNPCDebugBattleFieldStarted)
  return self.NPCDebugBattleStartHandle ~= nil
end

function s_CBT_GameFlowSystem:UnregisterNPCDebugBattleStartDelegate()
  if self.NPCDebugBattleStartHandle == nil then
    return
  end
  if nil ~= self.ParentSubModule then
    local BattleFieldModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
    if nil ~= BattleFieldModule then
      BattleFieldModule:UnregisterOnStartBattleField(self.NPCDebugBattleStartHandle)
    end
  end
  self.NPCDebugBattleStartHandle = nil
end

function s_CBT_GameFlowSystem:ClearBattleRuntimeState()
  self:ClearDebugBattleAreas()
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.Element.HideAbnormalAppearance 0")
  self:ClearBattleFieldLoadState()
  self.CurrentBattleTestConfig = nil
  self.DebugInputRows = nil
  self.PendingBattleAreaStartConfig = nil
  self.BattleAreaStartRetryFrameCount = 0
  self.BattleAreaStartRetryCount = 0
  self.bPendingBattleFieldStart = false
  self.bConfiguredBattleFieldStartDeferred = false
  self.bElementAbnormalDisabledForDebug = false
  self.bElementAccumulationDisabledForDebug = false
  self:ResetNPCDebugMonsterUIDs(false)
end

function s_CBT_GameFlowSystem:CreateDebugInput(HintText, Value)
  local Input = {
    type = "input",
    padding_left = DEBUG_PANEL_CONTROL_PADDING_LEFT,
    alignment_v = "Center",
    params = {
      hinttext = HintText,
      value = nil ~= Value and tostring(Value) or "",
      width = DEBUG_PANEL_INPUT_WIDTH
    }
  }
  
  function Input.params.onvaluechanged(ChangedValue)
    Input.params.value = ChangedValue
  end
  
  return Input
end

function s_CBT_GameFlowSystem:CreateDebugComboBox(Elements, bSearchBox, OnSelectionChanged)
  local ComboBox = {
    type = "gmcombobox",
    padding_left = DEBUG_PANEL_CONTROL_PADDING_LEFT,
    alignment_v = "Center",
    params = {
      elements = Elements,
      searchbox = false ~= bSearchBox
    }
  }
  ComboBox.params.clickobject = self
  
  function ComboBox.params.clickcallback(_, SelectedValue)
    ComboBox.params.value = SelectedValue
    if nil ~= OnSelectionChanged then
      OnSelectionChanged(self, SelectedValue)
    end
  end
  
  return ComboBox
end

function s_CBT_GameFlowSystem:CreateDebugCheckBox(Text, Callback, bEnabled)
  return {
    type = "checkbox",
    padding_left = DEBUG_PANEL_CONTROL_PADDING_LEFT,
    alignment_v = "Center",
    params = {
      clickobject = self,
      clickcallback = Callback,
      context = Text,
      value = true == bEnabled
    }
  }
end

function s_CBT_GameFlowSystem:IsDebugCheckBoxEnabled(CheckState)
  if type(CheckState) == "boolean" then
    return CheckState
  end
  if type(CheckState) == "number" then
    return 0 ~= CheckState
  end
  local CheckStateText = tostring(CheckState)
  return "true" == CheckStateText or "True" == CheckStateText or string.find(CheckStateText, "Checked") ~= nil
end

function s_CBT_GameFlowSystem:GetDebugInputValue(Input)
  if nil == Input then
    return nil
  end
  local InputWidget = Input.widget
  if nil ~= InputWidget and InputWidget:IsValid() and nil ~= InputWidget.EditableText_Para then
    return InputWidget.EditableText_Para:GetText()
  end
  if nil ~= Input.params then
    return Input.params.value
  end
  return nil
end

function s_CBT_GameFlowSystem:CreateDebugButton(Text, Callback)
  return {
    type = "button",
    padding_left = DEBUG_PANEL_CONTROL_PADDING_LEFT,
    alignment_v = "Center",
    params = {
      clickobject = self,
      clickcallback = Callback,
      childs = {
        {
          type = "text",
          params = {context = Text}
        }
      }
    }
  }
end

function s_CBT_GameFlowSystem:CreateDebugText(Text)
  return {
    type = "text",
    padding_left = DEBUG_PANEL_CONTROL_PADDING_LEFT,
    alignment_v = "Center",
    params = {context = Text}
  }
end

function s_CBT_GameFlowSystem:CreateDebugRow(Children)
  return {
    type = "horizontalbox",
    padding_top = DEBUG_PANEL_ROW_PADDING_TOP,
    padding_left = DEBUG_PANEL_CONTROL_PADDING_LEFT,
    params = {childs = Children}
  }
end

function s_CBT_GameFlowSystem:RegisterDebugPanel(BattleTestConfig)
  local DebugPanel = require("Module/CommonSubModule/SubModule_GM/Controller/c_UMG_Common_DebugPanel")
  if nil == DebugPanel then
    return
  end
  local MainTabTable = DebugPanel:GetOrAddMainTabTable(COMMON_BATTLE_TEST_DEBUG_PANEL_NAME)
  if nil == MainTabTable then
    return
  end
  self.DebugInputRows = {
    BattleAreaID = self:CreateDebugInput("BattleAreaID"),
    BattleFieldID = self:CreateDebugInput("BattleFieldID", BattleTestConfig and BattleTestConfig.BattleFieldID),
    MonsterArchetypeID = self:CreateDebugComboBox(self:GetMonsterArchetypeOptions()),
    MonsterLevel = self:CreateDebugInput("\230\128\170\231\137\169\231\173\137\231\186\167(\233\187\152\232\174\1641)"),
    SelectedNPCUID = self:CreateDebugComboBox(self:GetNPCDebugMonsterUIDOptions(), false, self.OnNPCDebugMonsterSelected),
    MonsterTeamID = self:CreateDebugInput("\230\128\170\231\137\169\229\176\143\233\152\159ID"),
    SelectedNPCSkillGroup = self:CreateDebugComboBox({}, true),
    MonsterSkillIndex = self:CreateDebugInput("\230\138\128\232\131\189\231\180\162\229\188\149(\233\187\152\232\174\1640)"),
    MonsterSkillLoopNum = self:CreateDebugInput("\229\190\170\231\142\175\230\172\161\230\149\176(\233\187\152\232\174\164\230\151\160\233\153\144)"),
    MonsterSkillLoopInterval = self:CreateDebugInput("\229\190\170\231\142\175\233\151\180\233\154\148(\233\187\152\232\174\1645\231\167\146)"),
    CharacterAttackAdditive = self:CreateDebugInput("\232\176\131\230\149\180\232\135\170\232\186\171\230\148\187\229\135\187\229\138\155"),
    CharacterDefenseAdditive = self:CreateDebugInput("\232\176\131\230\149\180\232\135\170\232\186\171\233\152\178\229\190\161\229\138\155")
  }
  local WidgetTable = {
    type = "scrollbox",
    savetype = "common_battle_test_control",
    title = "BattleControl",
    padding_top = DebugPanel.DefaultTopPadding,
    alignment_h = "Fill",
    params = {
      orientation = "vertical",
      thickness = {"30", "10"},
      childs = {
        self:CreateDebugRow({
          self:CreateDebugButton("RebuildStableGrid", self.OnRebuildStableGridFromDebug)
        }),
        self:CreateDebugRow({
          self.DebugInputRows.BattleFieldID,
          self:CreateDebugButton("StartBattleField", self.OnStartBattleFieldFromDebug),
          self:CreateDebugButton("StopBattleField", self.OnStopBattleFieldFromDebug)
        }),
        self:CreateDebugRow({
          self.DebugInputRows.MonsterArchetypeID,
          self.DebugInputRows.MonsterLevel,
          self:CreateDebugButton("\231\148\159\230\136\144\229\142\159\229\158\139\230\128\170", self.OnSpawnMonsterFromDebug),
          self:CreateDebugButton("\231\148\159\230\136\144\229\174\158\228\190\139\230\128\170", self.OnSpawnMonsterInstanceFromDebug)
        }),
        self:CreateDebugRow({
          self:CreateDebugText("\233\128\137\230\139\169NPC"),
          self.DebugInputRows.SelectedNPCUID
        }),
        self:CreateDebugRow({
          self:CreateDebugButton("\233\148\128\230\175\129\233\128\137\228\184\173NPC", self.OnDestroySelectedNPCFromDebug)
        }),
        self:CreateDebugRow({
          self.DebugInputRows.MonsterTeamID,
          self:CreateDebugButton("\231\148\159\230\136\144\229\176\143\233\152\159NPC", self.OnSpawnMonsterTeamFromDebug)
        }),
        self:CreateDebugRow({
          self:CreateDebugText("\233\128\137\230\139\169\230\138\128\232\131\189"),
          self.DebugInputRows.SelectedNPCSkillGroup,
          self.DebugInputRows.MonsterSkillIndex
        }),
        self:CreateDebugRow({
          self.DebugInputRows.MonsterSkillLoopNum,
          self.DebugInputRows.MonsterSkillLoopInterval,
          self:CreateDebugButton("\233\135\138\230\148\190\230\140\135\229\174\154\230\138\128\232\131\189", self.OnReleaseSelectedNPCSkillFromDebug)
        }),
        self:CreateDebugRow({
          self:CreateDebugCheckBox("\229\188\128\229\144\175\231\190\164\228\189\147AI", self.OnGroupAIEnabledChanged),
          self:CreateDebugCheckBox("\228\184\141\229\134\141\231\156\169\230\153\149", self.OnDisableStunChanged),
          self:CreateDebugCheckBox("\231\166\129\230\173\162\229\133\131\231\180\160\229\188\130\229\184\184", self.OnElementDisabledChanged, self.bElementAbnormalDisabledForDebug),
          self:CreateDebugCheckBox("\231\166\129\231\148\168\229\133\131\231\180\160\231\180\175\231\167\175", self.OnElementAccumulationDisabledChanged, self.bElementAccumulationDisabledForDebug),
          self:CreateDebugCheckBox("\228\184\128\229\136\128\230\150\169\230\157\128\230\128\170\231\137\169", self.OnOneHitKillEnabledChanged)
        }),
        self:CreateDebugRow({
          self.DebugInputRows.CharacterAttackAdditive,
          self:CreateDebugButton("\231\161\174\232\174\164\232\176\131\230\149\180\230\148\187\229\135\187\229\138\155", self.OnChangeCharacterAttackFromDebug)
        }),
        self:CreateDebugRow({
          self.DebugInputRows.CharacterDefenseAdditive,
          self:CreateDebugButton("\231\161\174\232\174\164\232\176\131\230\149\180\233\152\178\229\190\161\229\138\155", self.OnChangeCharacterDefenseFromDebug)
        })
      }
    }
  }
  if _SP.IsEditor == true then
    table.insert(WidgetTable.params.childs, 2, self:CreateDebugRow({
      self.DebugInputRows.BattleAreaID,
      self:CreateDebugButton("CreateBattleArea", self.OnCreateBattleAreaFromDebug),
      self:CreateDebugText("\228\187\165\231\142\169\229\174\182\228\189\141\231\189\174\228\184\186\228\184\173\229\191\131\239\188\140\229\136\155\229\187\186\229\144\142\231\171\139\229\141\179\229\144\175\231\148\168\231\169\186\230\176\148\229\162\153")
    }))
  end
  local CurrentTitleTable = DebugPanel:GetCurTitleTable(MainTabTable, WidgetTable.title)
  if nil ~= CurrentTitleTable then
    for Key in pairs(CurrentTitleTable) do
      CurrentTitleTable[Key] = nil
    end
    for Key, Value in pairs(WidgetTable) do
      CurrentTitleTable[Key] = Value
    end
  else
    MainTabTable.content[#MainTabTable.content + 1] = WidgetTable
  end
end

function s_CBT_GameFlowSystem:GetMapIDsByLevelName(LevelName)
  local MapIDs = {}
  if nil == LevelName or "" == LevelName then
    return MapIDs
  end
  local MapDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MapDataTable)
  if nil == MapDataTable then
    return MapIDs
  end
  LevelName = string.lower(LevelName)
  for MapID, MapData in pairs(MapDataTable) do
    local LevelPath = MapData.LevelPath
    local MapLevelName = nil ~= LevelPath and string.match(tostring(LevelPath), "([^%.]+)$") or nil
    local NumericMapID = tonumber(MapID)
    if nil ~= MapLevelName and string.lower(MapLevelName) == LevelName and nil ~= NumericMapID and NumericMapID > 0 then
      table.insert(MapIDs, NumericMapID)
    end
  end
  table.sort(MapIDs)
  return MapIDs
end

function s_CBT_GameFlowSystem:GetBattleAreaIDsByMapID(MapID, BattleFieldID)
  local BattleAreaIDs = {}
  if nil == MapID or MapID <= 0 then
    return BattleAreaIDs
  end
  local WorldID = math.floor(MapID / 1000000000)
  local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if nil == GameSystemManager then
    return BattleAreaIDs
  end
  local BattleAreaSystem = GameSystemManager:GetGameSystem(UE.USPGameBattleAreaSystem.StaticClass())
  if nil == BattleAreaSystem then
    return BattleAreaIDs
  end
  local BattleAreaDataTable = BattleAreaSystem.DT_BattleAreaDataTable
  if nil == BattleAreaDataTable then
    return BattleAreaIDs
  end
  local ConfiguredBattleFieldID = tonumber(BattleFieldID)
  local RowNameArray = UE.UDataTableFunctionLibrary.GetDataTableRowNames(BattleAreaDataTable, nil)
  local RowNames = nil ~= RowNameArray and RowNameArray:ToTable() or {}
  for _, RowName in ipairs(RowNames) do
    local RowStruct = BattleAreaDataTable.RowStruct()
    local bSuccess = UE.UDataTableFunctionLibrary.GetDataTableRowFromName(BattleAreaDataTable, RowName, RowStruct)
    local LocatedMapID = true == bSuccess and tonumber(RowStruct.LocatedMapID) or nil
    local BattleAreaBattleFieldID = true == bSuccess and tonumber(RowStruct.BattleFieldID) or nil
    local bBattleFieldMatched = nil == ConfiguredBattleFieldID or ConfiguredBattleFieldID <= 0 or BattleAreaBattleFieldID == ConfiguredBattleFieldID
    if true == bSuccess and (LocatedMapID == MapID or LocatedMapID == WorldID) and bBattleFieldMatched then
      local BattleAreaID = tonumber(RowStruct.BattleAreaID)
      if nil ~= BattleAreaID and BattleAreaID > 0 then
        table.insert(BattleAreaIDs, BattleAreaID)
      end
    end
  end
  table.sort(BattleAreaIDs)
  return BattleAreaIDs
end

function s_CBT_GameFlowSystem:GetBattleAreaStartConfig(BattleTestConfig)
  local ConfiguredBattleAreaID = nil ~= BattleTestConfig and tonumber(BattleTestConfig.BattleAreaID) or nil
  if nil ~= ConfiguredBattleAreaID and ConfiguredBattleAreaID > 0 then
    return nil, ConfiguredBattleAreaID
  end
  local LevelName = nil ~= BattleTestConfig and BattleTestConfig.LevelName or self:GetCurrentLevelName()
  local MapIDs = self:GetMapIDsByLevelName(LevelName)
  if 1 ~= #MapIDs then
    return nil, nil
  end
  local MapID = MapIDs[1]
  local BattleAreaIDs = self:GetBattleAreaIDsByMapID(MapID)
  if 1 == #BattleAreaIDs then
    return MapID, BattleAreaIDs[1]
  end
  local BattleFieldID = nil ~= BattleTestConfig and BattleTestConfig.BattleFieldID or nil
  local MatchedBattleAreaIDs = self:GetBattleAreaIDsByMapID(MapID, BattleFieldID)
  if 1 == #MatchedBattleAreaIDs then
    return MapID, MatchedBattleAreaIDs[1]
  end
  return MapID, nil
end

function s_CBT_GameFlowSystem:IsBattleAreaInProgress()
  local BattleAreaSystem = _SP.GetSPGameSystem(UE.USPGameBattleAreaSystem)
  if nil == BattleAreaSystem then
    return false
  end
  local CurrentPlayBattleAreaID = tonumber(BattleAreaSystem.CurrentPlayBattleAreaID)
  return nil ~= CurrentPlayBattleAreaID and CurrentPlayBattleAreaID > 0
end

function s_CBT_GameFlowSystem:TryStartBattleArea(BattleTestConfig)
  local MapID, BattleAreaID = self:GetBattleAreaStartConfig(BattleTestConfig)
  if nil == BattleAreaID then
    return false
  end
  if nil ~= BattleTestConfig and tonumber(BattleTestConfig.BattleAreaID) == BattleAreaID then
    if self:IsBattleAreaInProgress() then
      return false
    end
    local BattleAreaModule = nil ~= self.ParentSubModule and self.ParentSubModule:GetOtherSubModule("BattleAreaSubModule") or nil
    if nil == BattleAreaModule then
      _SP.Logger.LogWarn("s_CBT_GameFlowSystem:TryStartBattleArea BattleAreaSubModule is nil")
      return false
    end
    local BattleFieldID = tonumber(BattleTestConfig.BattleFieldID)
    if nil == BattleFieldID or BattleFieldID <= 0 then
      BattleFieldID = BattleAreaModule:GetBattleFieldID(BattleAreaID)
    end
    if nil == BattleFieldID or BattleFieldID <= 0 then
      _SP.Logger.LogWarn("s_CBT_GameFlowSystem:TryStartBattleArea invalid BattleFieldID, BattleAreaID:%s", tostring(BattleAreaID))
      return false
    end
    if _SP.IsEditor == true then
      local bCreated, Message = self:CreateTestBattleArea(BattleAreaID, BattleFieldID)
      if true ~= bCreated then
        UE.UKismetSystemLibrary.PrintString(_SP.GetWorld(), Message, true, false, UE.FLinearColor(1, 0, 0, 1), 5, "CommonBattleTestCreateBattleArea")
        return false
      end
    else
      BattleAreaModule:CreateBattleAreaForDungeon(BattleAreaID, BattleFieldID)
    end
  end
  self.PendingBattleAreaStartConfig = self:BuildRuntimeBattleTestConfig(MapID, nil, BattleAreaID)
  self.BattleAreaStartRetryFrameCount = 0
  self.BattleAreaStartRetryCount = 0
  return self:TryStartPendingBattleArea(true)
end

function s_CBT_GameFlowSystem:TryStartPendingBattleArea(bForceTry)
  if self.PendingBattleAreaStartConfig == nil then
    return false
  end
  local ConfiguredBattleAreaID = nil ~= self.CurrentBattleTestConfig and tonumber(self.CurrentBattleTestConfig.BattleAreaID) or nil
  local bConfiguredBattleArea = nil ~= ConfiguredBattleAreaID and ConfiguredBattleAreaID > 0
  if bConfiguredBattleArea and self:IsBattleAreaInProgress() then
    self.PendingBattleAreaStartConfig = nil
    self.BattleAreaStartRetryFrameCount = 0
    self.BattleAreaStartRetryCount = 0
    self.bPendingBattleFieldStart = false
    return false
  end
  if true ~= bForceTry then
    self.BattleAreaStartRetryFrameCount = self.BattleAreaStartRetryFrameCount + 1
    if self.BattleAreaStartRetryFrameCount < BATTLE_AREA_START_RETRY_FRAME_INTERVAL then
      return false
    end
  end
  self.BattleAreaStartRetryFrameCount = 0
  local PendingConfig = self.PendingBattleAreaStartConfig
  local bSuccess, bShouldRetry = self:StartBattleArea(PendingConfig)
  if true ~= bSuccess then
    self.BattleAreaStartRetryCount = self.BattleAreaStartRetryCount + 1
    if true ~= bShouldRetry then
      _SP.Logger.LogWarn("s_CBT_GameFlowSystem:StartBattleArea failed and will not retry")
      self:FinishPendingBattleAreaStart(not bConfiguredBattleArea)
    elseif self.BattleAreaStartRetryCount >= BATTLE_AREA_START_MAX_RETRY_COUNT then
      _SP.Logger.LogWarn("s_CBT_GameFlowSystem:StartBattleArea retry limit reached, BattleAreaID:%s", tostring(PendingConfig.BattleAreaID))
      self:FinishPendingBattleAreaStart(not bConfiguredBattleArea)
    else
      _SP.Logger.LogWarn("s_CBT_GameFlowSystem:StartBattleArea retry %d/%d, BattleAreaID:%s", self.BattleAreaStartRetryCount, BATTLE_AREA_START_MAX_RETRY_COUNT, tostring(PendingConfig.BattleAreaID))
    end
    return false
  end
  self:FinishPendingBattleAreaStart()
  return true
end

function s_CBT_GameFlowSystem:FinishPendingBattleAreaStart(bStartBattleField)
  self.PendingBattleAreaStartConfig = nil
  self.BattleAreaStartRetryFrameCount = 0
  self.BattleAreaStartRetryCount = 0
  if false == bStartBattleField then
    self.bPendingBattleFieldStart = false
    return
  end
  if self.bPendingBattleFieldStart == true then
    self.bPendingBattleFieldStart = false
    self:StartConfiguredBattleField()
  end
end

function s_CBT_GameFlowSystem:DeferConfiguredBattleFieldStart()
  self.bConfiguredBattleFieldStartDeferred = true
end

function s_CBT_GameFlowSystem:CancelConfiguredBattleFieldStartDeferred()
  self.bConfiguredBattleFieldStartDeferred = false
end

function s_CBT_GameFlowSystem:ResumeConfiguredBattleFieldStart()
  if self.bConfiguredBattleFieldStartDeferred ~= true then
    return false
  end
  self.bConfiguredBattleFieldStartDeferred = false
  if self.PendingBattleAreaStartConfig ~= nil then
    self.bPendingBattleFieldStart = true
    return true
  end
  return self:StartConfiguredBattleField()
end

function s_CBT_GameFlowSystem:StartConfiguredBattleField()
  if self.bConfiguredBattleFieldStartDeferred == true then
    return false
  end
  if self.CurrentBattleTestConfig == nil then
    return false
  end
  if self:ShouldStartBattleField(self.CurrentBattleTestConfig) then
    return self:PreloadBattleField(self.CurrentBattleTestConfig)
  end
  self:StartBattleField(self.CurrentBattleTestConfig)
  return true
end

function s_CBT_GameFlowSystem:BuildRuntimeBattleTestConfig(MapID, BattleFieldID, BattleAreaID)
  local CurrentConfig = self.CurrentBattleTestConfig or {}
  return {
    LevelName = CurrentConfig.LevelName or self:GetCurrentLevelName(),
    MapID = nil ~= MapID and MapID or CurrentConfig.MapID,
    BattleFieldID = nil ~= BattleFieldID and BattleFieldID or CurrentConfig.BattleFieldID,
    BattleAreaID = nil ~= BattleAreaID and BattleAreaID or CurrentConfig.BattleAreaID,
    bUseConfiguredBattleArea = CurrentConfig.bUseConfiguredBattleArea == true,
    ActorTags = CurrentConfig.ActorTags,
    bBuildStableGrids = CurrentConfig.bBuildStableGrids,
    MonsterList = CurrentConfig.MonsterList
  }
end

function s_CBT_GameFlowSystem:StartBattleArea(BattleTestConfig)
  if nil == BattleTestConfig or nil == BattleTestConfig.BattleAreaID or BattleTestConfig.BattleAreaID <= 0 then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:StartBattleArea invalid BattleAreaID")
    return false, false
  end
  local ParentSubModule = self.ParentSubModule
  if nil == ParentSubModule then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:StartBattleArea ParentSubModule is nil")
    return false, false
  end
  if nil ~= BattleTestConfig.MapID and BattleTestConfig.MapID > 0 then
    local InstanceSystemModule = ParentSubModule:GetOtherSubModule("InstanceSystemModule")
    if nil == InstanceSystemModule then
      _SP.Logger.LogWarn("s_CBT_GameFlowSystem:StartBattleArea InstanceSystemModule is nil")
      return false, false
    end
    InstanceSystemModule:UpdateMapID(BattleTestConfig.MapID)
  end
  local BattleAreaModule = ParentSubModule:GetOtherSubModule("BattleAreaSubModule")
  if nil == BattleAreaModule then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:StartBattleArea BattleAreaSubModule is nil")
    return false, false
  end
  local BattleAreaParam = UE.FSPGameBattleAreaParam()
  if nil ~= BattleTestConfig.BattleFieldID and BattleTestConfig.BattleFieldID > 0 then
    BattleAreaParam.BattleLevelID = BattleTestConfig.BattleFieldID
  end
  if BattleAreaModule:StartBattleAreaWithParam(BattleTestConfig.BattleAreaID, BattleAreaParam) ~= true then
    return false, true
  end
  self.CurrentBattleTestConfig = BattleTestConfig
  return true, false
end

function s_CBT_GameFlowSystem:StartBattleFieldByID(BattleFieldID)
  if nil == BattleFieldID or BattleFieldID <= 0 then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:StartBattleFieldByID invalid BattleFieldID")
    return false
  end
  self:ClearNPCDebugSystem()
  local BattleTestConfig = self:BuildRuntimeBattleTestConfig(nil, BattleFieldID, nil)
  self.CurrentBattleTestConfig = BattleTestConfig
  local BattleFieldModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
  if nil == BattleFieldModule then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:StartBattleFieldByID BattleFieldModule is nil")
    return false
  end
  if BattleFieldModule:GetCurrentBattleFieldID() > 0 then
    BattleFieldModule:EndCurrentBattle()
    self:OnDebugBattleFieldEnded()
  end
  self:ClearBattleFieldLoadState()
  return self:PreloadBattleField(BattleTestConfig)
end

function s_CBT_GameFlowSystem:RebuildStableGrid()
  local RoleManagerSubModule = self.ParentSubModule:GetOtherSubModule("RoleManager")
  local _, _, StableGridOrigin = self:CreateDefaultBattleLevelSpawnPositions(RoleManagerSubModule, self.CurrentBattleTestConfig)
  if nil == StableGridOrigin then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:RebuildStableGrid failed to get stable grid origin")
    return false
  end
  self:SetupStableGrid(StableGridOrigin)
  return true
end

function s_CBT_GameFlowSystem:StopBattleField()
  if self.bNPCDebugBattleLevelLoading == true or true == self.bNPCDebugBattleStarted then
    self:ClearNPCDebugSystem()
    return true
  end
  local ParentSubModule = self.ParentSubModule
  if nil == ParentSubModule then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:StopBattleField ParentSubModule is nil")
    return false
  end
  local BattleFieldModule = ParentSubModule:GetOtherSubModule("BattleFieldModule")
  if nil == BattleFieldModule then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:StopBattleField BattleFieldModule is nil")
    return false
  end
  self:ClearBattleFieldLoadState()
  BattleFieldModule:EndCurrentBattle()
  self:OnDebugBattleFieldEnded()
  return true
end

function s_CBT_GameFlowSystem:CreateTestBattleArea(BattleAreaID, BattleFieldID)
  if _SP.IsEditor ~= true then
    return false, "\228\187\133\230\148\175\230\140\129\231\188\150\232\190\145\229\153\168\230\181\139\232\175\149\229\156\186"
  end
  if nil == BattleAreaID or BattleAreaID <= 0 or 0 ~= BattleAreaID % 1 then
    return false, "\232\175\183\232\190\147\229\133\165\230\156\137\230\149\136\231\154\132BattleAreaID\230\173\163\230\149\180\230\149\176"
  end
  if self:IsBattleAreaInProgress() then
    return false, "\229\189\147\229\137\141\230\136\152\230\150\151\228\184\173\228\184\141\232\131\189\229\136\155\229\187\186\230\181\139\232\175\149\230\136\152\229\140\186"
  end
  local World = _SP.GetWorld()
  if nil == World then
    return false, "\229\189\147\229\137\141\228\184\150\231\149\140\228\184\141\229\143\175\231\148\168"
  end
  local PlayerPawn = UE.UGameplayStatics.GetPlayerPawn(World, 0)
  if nil == PlayerPawn or not PlayerPawn:IsValid() then
    return false, "\230\156\170\230\137\190\229\136\176\229\189\147\229\137\141\231\142\169\229\174\182"
  end
  local BattleAreaSystem = _SP.GetSPGameSystem(UE.USPGameBattleAreaSystem)
  if nil == BattleAreaSystem or nil == BattleAreaSystem.CreateBattleAreaForTest then
    return false, "\230\181\139\232\175\149\230\136\152\229\140\186\229\136\155\229\187\186\230\142\165\229\143\163\228\184\141\229\143\175\231\148\168"
  end
  if true ~= BattleAreaSystem:CreateBattleAreaForTest(BattleAreaID, BattleFieldID or 0, PlayerPawn:K2_GetActorLocation()) then
    return false, "\229\136\155\229\187\186\229\164\177\232\180\165\239\188\140\232\175\183\230\163\128\230\159\165ID\230\152\175\229\144\166\229\183\178\229\173\152\229\156\168\227\128\129\233\133\141\231\189\174\230\152\175\229\144\166\230\156\137\230\149\136\230\136\150\229\183\178\229\138\160\232\189\189"
  end
  if true ~= BattleAreaSystem:ActiveBattleArea(BattleAreaID) then
    BattleAreaSystem:DestroyBattleArea(BattleAreaID)
    return false, "\230\181\139\232\175\149\230\136\152\229\140\186\230\191\128\230\180\187\229\164\177\232\180\165"
  end
  BattleAreaSystem:BattleAreaWallStartByID(BattleAreaID)
  self.DebugCreatedBattleAreaIDs = self.DebugCreatedBattleAreaIDs or {}
  self.DebugCreatedBattleAreaIDs[BattleAreaID] = true
  return true, "BattleArea\229\183\178\229\136\155\229\187\186\229\185\182\229\144\175\231\148\168\231\169\186\230\176\148\229\162\153\239\188\154" .. tostring(BattleAreaID)
end

function s_CBT_GameFlowSystem:CreateBattleAreaFromDebug(BattleAreaID)
  local bCreated, Message = self:CreateTestBattleArea(BattleAreaID, 0)
  if true == bCreated then
    self.DebugBattleAreaID = BattleAreaID
  end
  return bCreated, Message
end

function s_CBT_GameFlowSystem:PrepareDebugBattleArea(BattleFieldID, BattleAreaParam)
  if self.DebugBattleAreaID == nil then
    return true
  end
  if self:IsBattleAreaInProgress() then
    return false
  end
  if nil == self.ParentSubModule then
    return false
  end
  local BattleAreaSystem = _SP.GetSPGameSystem(UE.USPGameBattleAreaSystem)
  local BattleAreaModule = self.ParentSubModule:GetOtherSubModule("BattleAreaSubModule")
  local BattleFieldModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
  if nil == BattleAreaSystem or nil == BattleAreaModule or nil == BattleFieldModule then
    return false
  end
  if nil == self.DebugBattleAreaFinishHandle then
    self.DebugBattleAreaFinishHandle = BattleFieldModule:RegisterOnFinishBattleField(self, self.OnDebugBattleFieldEnded)
    if nil == self.DebugBattleAreaFinishHandle then
      return false
    end
  end
  if BattleAreaSystem:ActiveBattleArea(self.DebugBattleAreaID) ~= true then
    return false
  end
  BattleAreaParam.BattleLevelID = BattleFieldID
  if true ~= BattleAreaModule:StartBattleAreaWithParam(self.DebugBattleAreaID, BattleAreaParam) then
    return false
  end
  self.DebugBattleAreaInBattleID = self.DebugBattleAreaID
  return true
end

function s_CBT_GameFlowSystem:OnDebugBattleFieldEnded()
  local BattleAreaID = self.DebugBattleAreaInBattleID
  self.DebugBattleAreaInBattleID = nil
  if nil == BattleAreaID then
    return
  end
  local BattleAreaSystem = _SP.GetSPGameSystem(UE.USPGameBattleAreaSystem)
  if nil ~= BattleAreaSystem and BattleAreaSystem:CheckBattleAreaState(BattleAreaID, UE.ESPGameBattleAreaState.InBattle) then
    BattleAreaSystem:OnBattleFieldEnd(BattleAreaID)
  end
end

function s_CBT_GameFlowSystem:ClearDebugBattleAreas()
  self:OnDebugBattleFieldEnded()
  if self.DebugBattleAreaFinishHandle ~= nil and nil ~= self.ParentSubModule then
    local BattleFieldModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
    if nil ~= BattleFieldModule then
      BattleFieldModule:UnregisterOnFinishBattleField(self.DebugBattleAreaFinishHandle)
    end
  end
  self.DebugBattleAreaFinishHandle = nil
  local BattleAreaSystem = _SP.GetSPGameSystem(UE.USPGameBattleAreaSystem)
  if nil ~= BattleAreaSystem then
    for BattleAreaID in pairs(self.DebugCreatedBattleAreaIDs or {}) do
      BattleAreaSystem:DestroyBattleArea(BattleAreaID)
    end
  end
  self.DebugCreatedBattleAreaIDs = {}
  self.DebugBattleAreaID = nil
end

function s_CBT_GameFlowSystem:OnCreateBattleAreaFromDebug()
  local BattleAreaID = tonumber(self:GetDebugInputValue(self.DebugInputRows and self.DebugInputRows.BattleAreaID))
  local bSuccess, Message = self:CreateBattleAreaFromDebug(BattleAreaID)
  UE.UKismetSystemLibrary.PrintString(_SP.GetWorld(), Message, true, false, bSuccess and UE.FLinearColor(0, 1, 0, 1) or UE.FLinearColor(1, 0, 0, 1), 5, "CommonBattleTestCreateBattleArea")
end

function s_CBT_GameFlowSystem:OnStartBattleFieldFromDebug()
  local BattleFieldID = tonumber(self:GetDebugInputValue(self.DebugInputRows and self.DebugInputRows.BattleFieldID))
  self:StartBattleFieldByID(BattleFieldID)
end

function s_CBT_GameFlowSystem:OnRebuildStableGridFromDebug()
  self:RebuildStableGrid()
end

function s_CBT_GameFlowSystem:OnStopBattleFieldFromDebug()
  self:StopBattleField()
end

function s_CBT_GameFlowSystem:GetNPCDebugSystem()
  local NPCDebugSystem = _SP.GetSPGameSystem(UE.USPNPCDebugSystem)
  if nil == NPCDebugSystem then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:GetNPCDebugSystem NPCDebugSystem is nil")
  end
  return NPCDebugSystem
end

function s_CBT_GameFlowSystem:LoadNPCDebugSystemData()
  local NPCDebugSystem = self:GetNPCDebugSystem()
  if nil == NPCDebugSystem then
    return false
  end
  NPCDebugSystem:LoadNPCDebugSystemData(NPC_DEBUG_SYSTEM_CONFIG_PATH)
  return true
end

function s_CBT_GameFlowSystem:StartNPCDebugBattleLevel()
  if self.bNPCDebugBattleLevelLoading or self.bNPCDebugBattleStarted then
    return
  end
  local NPCDebugSystem = self:GetNPCDebugSystem()
  if nil == NPCDebugSystem then
    return
  end
  self:ResetNPCDebugMonsterUIDs(true)
  self.bNPCDebugBattleLevelLoading = true
  NPCDebugSystem:LoadBattleLevel()
end

function s_CBT_GameFlowSystem:OnNPCDebugSystemReady()
  if self.bNPCDebugBattleLevelLoading ~= true then
    return
  end
  self.bNPCDebugBattleLevelLoading = false
  local NPCDebugSystem = self:GetNPCDebugSystem()
  if nil == NPCDebugSystem then
    return
  end
  local BattleFieldAssetLoadHandle = NPCDebugSystem:GetBattleFieldAssetLoadHandle()
  if nil == BattleFieldAssetLoadHandle or BattleFieldAssetLoadHandle < 0 then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:OnNPCDebugSystemReady BattleFieldAssetLoadHandle is invalid")
    return
  end
  if nil == self.ParentSubModule then
    return
  end
  local BattleFieldModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
  if nil == BattleFieldModule then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:OnNPCDebugSystemReady BattleFieldModule is nil")
    return
  end
  if nil ~= self.PendingNPCDebugTeamID and true ~= self:RegisterNPCDebugBattleStartDelegate(BattleFieldModule) then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:OnNPCDebugSystemReady failed to register battle start delegate")
    return
  end
  NPCDebugSystem:ActivateSystem()
  self.BattleFieldAssetLoadHandle = BattleFieldAssetLoadHandle
  BattleFieldModule:StartBattleFieldByHandle(BattleFieldAssetLoadHandle)
  self.bNPCDebugBattleStarted = true
  if nil ~= self.PendingNPCDebugSpawnCommand then
    NPCDebugSystem:HandlePlayerInput(self.PendingNPCDebugSpawnCommand)
    self.PendingNPCDebugSpawnCommand = nil
  end
end

function s_CBT_GameFlowSystem:OnNPCDebugBattleFieldStarted(BattleFieldID)
  if self.PendingNPCDebugTeamID == nil then
    return
  end
  self:SpawnNPCDebugMonsterTeamWithBirthPositions(self.PendingNPCDebugTeamID, self.PendingNPCDebugTeamBirthPositions)
  self.PendingNPCDebugTeamID = nil
  self.PendingNPCDebugTeamBirthPositions = nil
  self:UnregisterNPCDebugBattleStartDelegate()
end

function s_CBT_GameFlowSystem:ClearNPCDebugSystem()
  local bNPCDebugBattleStarted = self.bNPCDebugBattleStarted == true
  self:UnregisterNPCDebugBattleStartDelegate()
  self.bNPCDebugBattleLevelLoading = false
  self.bNPCDebugBattleStarted = false
  self.PendingNPCDebugSpawnCommand = nil
  self.PendingNPCDebugTeamID = nil
  self.PendingNPCDebugTeamBirthPositions = nil
  self:ResetNPCDebugMonsterUIDs(true)
  if bNPCDebugBattleStarted and nil ~= self.ParentSubModule then
    local BattleFieldModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
    if nil ~= BattleFieldModule then
      BattleFieldModule:EndCurrentBattle()
    end
  end
  self:ClearBattleFieldLoadState()
  local NPCDebugSystem = self:GetNPCDebugSystem()
  if nil ~= NPCDebugSystem then
    NPCDebugSystem:ResetData()
    NPCDebugSystem:DeactivateSystem()
  end
end

function s_CBT_GameFlowSystem:GetMonsterArchetypeOptions()
  local MonsterArchetypeOptions = {}
  self.NPCDebugMonsterSkillsByArchetype = {}
  local NPCDebugSystem = self:GetNPCDebugSystem()
  if nil == NPCDebugSystem then
    return MonsterArchetypeOptions
  end
  local MonsterConfigs = NPCDebugSystem:GetAllBattleMonsterConfig()
  if nil == MonsterConfigs then
    return MonsterArchetypeOptions
  end
  local MonsterConfigTable = MonsterConfigs:ToTable()
  if type(MonsterConfigTable) ~= "table" then
    return MonsterArchetypeOptions
  end
  for _, MonsterConfig in ipairs(MonsterConfigTable) do
    local MonsterArchetypeID = MonsterConfig.MonsterArcheTypeID
    if nil ~= MonsterArchetypeID and (MonsterArchetypeID < 9001 or MonsterArchetypeID > 9005) then
      table.insert(MonsterArchetypeOptions, MonsterArchetypeID .. "|" .. tostring(MonsterConfig.MonsterDes))
      local SkillOptions = {}
      local SkillGroupArr = MonsterConfig.SkillGroupArr
      if nil ~= SkillGroupArr then
        for Index = 1, SkillGroupArr:Length() do
          local SkillInfo = SkillGroupArr[Index]
          if nil ~= SkillInfo and nil ~= SkillInfo.ID then
            table.insert(SkillOptions, SkillInfo.ID .. "|" .. tostring(SkillInfo.Des))
          end
        end
      end
      self.NPCDebugMonsterSkillsByArchetype[MonsterArchetypeID] = SkillOptions
    end
  end
  return MonsterArchetypeOptions
end

function s_CBT_GameFlowSystem:GetDebugMonsterSpawnLocation()
  local World = _SP.GetWorld()
  if nil ~= World then
    local PlayerPawn = UE.UGameplayStatics.GetPlayerPawn(World, 0)
    if nil ~= PlayerPawn then
      local PlayerLocation = PlayerPawn:K2_GetActorLocation()
      local PlayerRotation = PlayerPawn:K2_GetActorRotation()
      if nil ~= PlayerLocation and nil ~= PlayerRotation then
        local ForwardVector = UE.UKismetMathLibrary.GetForwardVector(PlayerRotation)
        local X = PlayerLocation.X or PlayerLocation.x
        local Y = PlayerLocation.Y or PlayerLocation.y
        local Z = PlayerLocation.Z or PlayerLocation.z
        if nil ~= ForwardVector and nil ~= X and nil ~= Y and nil ~= Z then
          return UE.FVector(X + ForwardVector.X * 500, Y + ForwardVector.Y * 500, Z + ForwardVector.Z * 500)
        end
      end
    end
  end
  if nil ~= self.ParentSubModule then
    local RoleManagerSubModule = self.ParentSubModule:GetOtherSubModule("RoleManager")
    if nil ~= RoleManagerSubModule then
      local SpawnLocation = self:GetDefaultBattleSpawnTransform(RoleManagerSubModule)
      if nil ~= SpawnLocation then
        local X = SpawnLocation.X or SpawnLocation.x
        local Y = SpawnLocation.Y or SpawnLocation.y
        local Z = SpawnLocation.Z or SpawnLocation.z
        if nil ~= X and nil ~= Y and nil ~= Z then
          return UE.FVector(X, Y, Z)
        end
      end
    end
  end
  return nil
end

function s_CBT_GameFlowSystem:GetDebugComboBoxValue(ComboBox)
  if nil == ComboBox then
    return nil
  end
  local ComboBoxWidget = ComboBox.widget
  if nil ~= ComboBoxWidget and ComboBoxWidget:IsValid() and nil ~= ComboBoxWidget.ComboBox then
    return ComboBoxWidget.ComboBox:GetSelectedOption()
  end
  return ComboBox.params and ComboBox.params.value or nil
end

function s_CBT_GameFlowSystem:GetNPCDebugMonsterUIDOptions()
  local Options = {}
  for _, MonsterUID in ipairs(self.NPCDebugMonsterUIDs or {}) do
    table.insert(Options, tostring(MonsterUID))
  end
  return Options
end

function s_CBT_GameFlowSystem:OnNPCDebugBattleMonsterEvent(EventType)
  if nil == EventType or EventType <= 10 then
    return
  end
  local EventSubType = EventType % 10
  local MonsterUID = EventType - EventSubType
  if 1 == EventSubType then
    for _, ExistingMonsterUID in ipairs(self.NPCDebugMonsterUIDs) do
      if ExistingMonsterUID == MonsterUID then
        return
      end
    end
    table.insert(self.NPCDebugMonsterUIDs, MonsterUID)
    self.bNPCDebugMonsterUIDsDirty = true
  elseif 3 == EventSubType then
    for Index = #self.NPCDebugMonsterUIDs, 1, -1 do
      if self.NPCDebugMonsterUIDs[Index] == MonsterUID then
        table.remove(self.NPCDebugMonsterUIDs, Index)
        self.bNPCDebugMonsterUIDsDirty = true
        break
      end
    end
  end
end

function s_CBT_GameFlowSystem:RefreshNPCDebugMonsterUIDOptions()
  if self.bNPCDebugMonsterUIDsDirty ~= true then
    return
  end
  self.bNPCDebugMonsterUIDsDirty = false
  local ComboBox = self.DebugInputRows and self.DebugInputRows.SelectedNPCUID
  if nil == ComboBox then
    return
  end
  self:UpdateDebugComboBoxOptions(ComboBox, self:GetNPCDebugMonsterUIDOptions())
  self:RefreshNPCDebugMonsterSkillOptions()
end

function s_CBT_GameFlowSystem:UpdateDebugComboBoxOptions(ComboBox, Options)
  if nil == ComboBox then
    return
  end
  ComboBox.params.elements = Options
  local ComboBoxWidget = ComboBox.widget
  if nil == ComboBoxWidget or ComboBoxWidget:IsValid() == false or nil == ComboBoxWidget.ComboBox then
    return
  end
  local SelectedOption = ComboBoxWidget.ComboBox:GetSelectedOption()
  ComboBoxWidget.ComboBox:ClearOptions()
  for _, Option in ipairs(Options) do
    ComboBoxWidget.ComboBox:AddOption(Option)
  end
  ComboBoxWidget.ComboBox:AddOption("options")
  for _, Option in ipairs(Options) do
    if Option == SelectedOption then
      ComboBoxWidget.ComboBox:SetSelectedOption(SelectedOption)
      return
    end
  end
  ComboBoxWidget.ComboBox:SetSelectedOption("options")
end

function s_CBT_GameFlowSystem:OnNPCDebugMonsterSelected(SelectedOption)
  self:RefreshNPCDebugMonsterSkillOptions(tonumber(SelectedOption))
end

function s_CBT_GameFlowSystem:GetNPCDebugMonsterSkillOptions(MonsterUID)
  if nil == MonsterUID or MonsterUID <= 0 or nil == self.ParentSubModule then
    return {}
  end
  local BattleMonsterSubModule = self.ParentSubModule:GetOtherSubModule("BattleMonsterSubModule")
  if nil == BattleMonsterSubModule then
    return {}
  end
  local MonsterArchetypeID = BattleMonsterSubModule:GetBattleMonsterArcheTypeIDByUID(MonsterUID)
  if nil == MonsterArchetypeID or MonsterArchetypeID <= 0 then
    return {}
  end
  return self.NPCDebugMonsterSkillsByArchetype[MonsterArchetypeID] or {}
end

function s_CBT_GameFlowSystem:RefreshNPCDebugMonsterSkillOptions(MonsterUID)
  local SkillComboBox = self.DebugInputRows and self.DebugInputRows.SelectedNPCSkillGroup
  if nil == SkillComboBox then
    return
  end
  if nil == MonsterUID then
    local SelectedOption = self:GetDebugComboBoxValue(self.DebugInputRows and self.DebugInputRows.SelectedNPCUID)
    MonsterUID = tonumber(SelectedOption)
  end
  self:UpdateDebugComboBoxOptions(SkillComboBox, self:GetNPCDebugMonsterSkillOptions(MonsterUID))
end

function s_CBT_GameFlowSystem:GetSelectedNPCDebugMonsterUID(bLogWarn)
  local SelectedOption = self:GetDebugComboBoxValue(self.DebugInputRows and self.DebugInputRows.SelectedNPCUID)
  local MonsterUID = tonumber(SelectedOption)
  if nil == MonsterUID or MonsterUID <= 0 then
    if false ~= bLogWarn then
      _SP.Logger.LogWarn("s_CBT_GameFlowSystem:GetSelectedNPCDebugMonsterUID no NPC is selected")
    end
    return nil
  end
  return MonsterUID
end

function s_CBT_GameFlowSystem:SendNPCDebugCommand(CommandInfo)
  if nil == CommandInfo then
    return false
  end
  local bGroupAICommand = CommandInfo.CommandType == UE.ENPCDebugCommand.StartGroupAI or CommandInfo.CommandType == UE.ENPCDebugCommand.StopGroupAI
  if self.bNPCDebugBattleStarted ~= true and not bGroupAICommand then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:SendNPCDebugCommand NPCDebugBattle is not ready")
    return false
  end
  local NPCDebugSystem = self:GetNPCDebugSystem()
  if nil == NPCDebugSystem then
    return false
  end
  if self.bNPCDebugBattleStarted ~= true then
    local BattleFieldModule = nil ~= self.ParentSubModule and self.ParentSubModule:GetOtherSubModule("BattleFieldModule") or nil
    if nil == BattleFieldModule or BattleFieldModule:GetCurrentBattleFieldID() <= 0 then
      _SP.Logger.LogWarn("s_CBT_GameFlowSystem:SendNPCDebugCommand BattleField is not running")
      return false
    end
    NPCDebugSystem:ActivateSystem()
  end
  NPCDebugSystem:HandlePlayerInput(CommandInfo)
  return true
end

function s_CBT_GameFlowSystem:SendNPCDebugSpawnCommand(CommandInfo)
  local NPCDebugSystem = self:GetNPCDebugSystem()
  if nil == NPCDebugSystem then
    return false
  end
  if self.bNPCDebugBattleStarted == true then
    NPCDebugSystem:HandlePlayerInput(CommandInfo)
    return true
  end
  self.PendingNPCDebugSpawnCommand = CommandInfo
  self:StartNPCDebugBattleLevel()
  return true
end

function s_CBT_GameFlowSystem:OnDestroySelectedNPCFromDebug()
  local MonsterUID = self:GetSelectedNPCDebugMonsterUID()
  if nil == MonsterUID then
    return
  end
  local CommandInfo = UE.FSPCommandInfo()
  CommandInfo.CommandType = UE.ENPCDebugCommand.RecycleMonster
  CommandInfo.CommandParam.NPCIDs = {MonsterUID}
  self:SendNPCDebugCommand(CommandInfo)
end

function s_CBT_GameFlowSystem:OnSpawnMonsterTeamFromDebug()
  local TeamID = tonumber(self:GetDebugInputValue(self.DebugInputRows and self.DebugInputRows.MonsterTeamID))
  if nil == TeamID or TeamID <= 0 then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:OnSpawnMonsterTeamFromDebug invalid TeamID")
    return
  end
  local PlayerStartLocation, PlayerStartRotation, PlayerStartSource
  local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if nil ~= GameSystemManager then
    local WorldRegionSystem = GameSystemManager:GetGameSystem(UE.USPWorldRegionSystem.StaticClass())
    if nil ~= WorldRegionSystem and WorldRegionSystem:IsSpawnInfoValid() == true then
      local _, PlayerStartTransform = WorldRegionSystem:GetSpawnTransform()
      if nil ~= PlayerStartTransform then
        PlayerStartLocation = PlayerStartTransform.Translation
        PlayerStartRotation = PlayerStartTransform.Rotation:ToRotator()
        PlayerStartSource = "WorldRegion"
      end
    end
  end
  if nil == PlayerStartLocation or nil == PlayerStartRotation then
    local World = _SP.GetWorld()
    local PlayerController = nil ~= World and UE.UGameplayStatics.GetPlayerController(World, 0) or nil
    local GameMode = nil ~= World and UE.UGameplayStatics.GetGameMode(World) or nil
    if nil ~= PlayerController and nil ~= GameMode then
      local bFindPlayerStartSucceeded, PlayerStart = pcall(function()
        return GameMode:FindPlayerStart(PlayerController)
      end)
      if true == bFindPlayerStartSucceeded and nil ~= PlayerStart then
        PlayerStartLocation = PlayerStart:K2_GetActorLocation()
        PlayerStartRotation = PlayerStart:K2_GetActorRotation()
        PlayerStartSource = "GameMode"
      end
    end
  end
  local ForwardVector = nil ~= PlayerStartRotation and UE.UKismetMathLibrary.GetForwardVector(PlayerStartRotation) or nil
  local RightVector = nil ~= PlayerStartRotation and UE.UKismetMathLibrary.GetRightVector(PlayerStartRotation) or nil
  local X = nil ~= PlayerStartLocation and (PlayerStartLocation.X or PlayerStartLocation.x) or nil
  local Y = nil ~= PlayerStartLocation and (PlayerStartLocation.Y or PlayerStartLocation.y) or nil
  local Z = nil ~= PlayerStartLocation and (PlayerStartLocation.Z or PlayerStartLocation.z) or nil
  if nil == ForwardVector or nil == RightVector or nil == X or nil == Y or nil == Z then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:OnSpawnMonsterTeamFromDebug failed to build Player Start positions")
    return
  end
  local BirthPositions = {}
  for Index = 0, 11 do
    local Row = math.floor(Index / 4)
    local Column = Index % 4 - 1.5
    BirthPositions[#BirthPositions + 1] = UE.FVector(X + ForwardVector.X * (500 + Row * 250) + RightVector.X * Column * 250, Y + ForwardVector.Y * (500 + Row * 250) + RightVector.Y * Column * 250, Z)
  end
  _SP.Logger.Log(string.format("s_CBT_GameFlowSystem:OnSpawnMonsterTeamFromDebug TeamID=%d PlayerStartSource=%s PlayerStart=(%.2f, %.2f, %.2f)", TeamID, tostring(PlayerStartSource), X, Y, Z))
  if true == self.bNPCDebugBattleStarted then
    self:SpawnNPCDebugMonsterTeamWithBirthPositions(TeamID, BirthPositions)
    return
  end
  self.PendingNPCDebugTeamID = TeamID
  self.PendingNPCDebugTeamBirthPositions = BirthPositions
  self:StartNPCDebugBattleLevel()
end

function s_CBT_GameFlowSystem:SpawnNPCDebugMonsterTeamWithBirthPositions(TeamID, BirthPositions)
  if nil == TeamID or nil == BirthPositions then
    return
  end
  local NPCDebugSystem = self:GetNPCDebugSystem()
  if nil == NPCDebugSystem or nil == NPCDebugSystem.SpawnMonsterTeamWithBirthPositions then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:SpawnNPCDebugMonsterTeamWithBirthPositions interface is unavailable")
    return
  end
  if NPCDebugSystem:SpawnMonsterTeamWithBirthPositions(TeamID, BirthPositions) ~= true then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:SpawnNPCDebugMonsterTeamWithBirthPositions failed TeamID=%d", TeamID)
  end
end

function s_CBT_GameFlowSystem:OnReleaseSelectedNPCSkillFromDebug()
  local MonsterUID = self:GetSelectedNPCDebugMonsterUID()
  local SkillOption = self:GetDebugComboBoxValue(self.DebugInputRows and self.DebugInputRows.SelectedNPCSkillGroup)
  local SkillGroupID = tonumber(string.match(tostring(SkillOption), "^(%d+)"))
  if nil == MonsterUID or nil == SkillGroupID or SkillGroupID <= 0 then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:OnReleaseSelectedNPCSkillFromDebug invalid parameters")
    return
  end
  local SkillIndex = tonumber(self:GetDebugInputValue(self.DebugInputRows and self.DebugInputRows.MonsterSkillIndex)) or 0
  local LoopNumText = self:GetDebugInputValue(self.DebugInputRows and self.DebugInputRows.MonsterSkillLoopNum)
  local LoopIntervalText = self:GetDebugInputValue(self.DebugInputRows and self.DebugInputRows.MonsterSkillLoopInterval)
  local bReleaseSkillLoop = nil == LoopNumText or "" == LoopNumText
  if false == bReleaseSkillLoop then
    local LoopNum = tonumber(LoopNumText)
    if nil == LoopNum or LoopNum <= 0 then
      _SP.Logger.LogWarn("s_CBT_GameFlowSystem:OnReleaseSelectedNPCSkillFromDebug invalid LoopNum")
      return
    end
    bReleaseSkillLoop = 1 ~= LoopNum
  end
  local CommandInfo = UE.FSPCommandInfo()
  local CommandParam = CommandInfo.CommandParam
  CommandInfo.CommandType = UE.ENPCDebugCommand.ReleaseSkill
  CommandParam.NPCIDs = {MonsterUID}
  CommandParam.SkillGroupID = SkillGroupID
  CommandParam.SkillIndex = SkillIndex
  CommandParam.bReleaseSkillLoop = bReleaseSkillLoop
  if nil ~= LoopIntervalText and "" ~= LoopIntervalText then
    local LoopInterval = tonumber(LoopIntervalText)
    if nil == LoopInterval or LoopInterval < 0 then
      _SP.Logger.LogWarn("s_CBT_GameFlowSystem:OnReleaseSelectedNPCSkillFromDebug invalid LoopInterval")
      return
    end
    CommandParam.ReleaseSkillLoopInterval = LoopInterval
  end
  self:SendNPCDebugCommand(CommandInfo)
end

function s_CBT_GameFlowSystem:OnSpawnMonsterFromDebug()
  local MonsterOption = self:GetDebugComboBoxValue(self.DebugInputRows and self.DebugInputRows.MonsterArchetypeID)
  local MonsterArchetypeID = tonumber(string.match(tostring(MonsterOption), "^(%d+)"))
  if nil == MonsterArchetypeID or MonsterArchetypeID <= 0 then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:OnSpawnMonsterFromDebug invalid MonsterArchetypeID")
    return
  end
  local SpawnLocation = self:GetDebugMonsterSpawnLocation()
  if nil == SpawnLocation then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:OnSpawnMonsterFromDebug failed to get spawn location")
    return
  end
  local MonsterLevel = tonumber(self:GetDebugInputValue(self.DebugInputRows and self.DebugInputRows.MonsterLevel)) or 1
  local CommandInfo = UE.FSPCommandInfo()
  local CommandParam = CommandInfo.CommandParam
  CommandInfo.CommandType = UE.ENPCDebugCommand.SpawnMonster
  CommandParam.NPCIDs = {MonsterArchetypeID}
  CommandParam.MonsterLevel = math.max(MonsterLevel, 1)
  CommandParam.bSpawnMonsterInstance = false
  CommandParam.BirthPositions = {SpawnLocation}
  CommandParam.bSetBirthPosition = true
  self:SendNPCDebugSpawnCommand(CommandInfo)
end

function s_CBT_GameFlowSystem:OnSpawnMonsterInstanceFromDebug()
  local MonsterOption = self:GetDebugComboBoxValue(self.DebugInputRows and self.DebugInputRows.MonsterArchetypeID)
  local MonsterArchetypeID = tonumber(string.match(tostring(MonsterOption), "^(%d+)"))
  if nil == MonsterArchetypeID or MonsterArchetypeID <= 0 then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:OnSpawnMonsterInstanceFromDebug invalid MonsterArchetypeID")
    return
  end
  local SpawnLocation = self:GetDebugMonsterSpawnLocation()
  if nil == SpawnLocation then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:OnSpawnMonsterInstanceFromDebug failed to get spawn location")
    return
  end
  local MonsterLevel = tonumber(self:GetDebugInputValue(self.DebugInputRows and self.DebugInputRows.MonsterLevel)) or 1
  local CommandInfo = UE.FSPCommandInfo()
  local CommandParam = CommandInfo.CommandParam
  CommandInfo.CommandType = UE.ENPCDebugCommand.SpawnMonster
  CommandParam.NPCIDs = {MonsterArchetypeID}
  CommandParam.MonsterLevel = math.max(MonsterLevel, 1)
  CommandParam.bSpawnMonsterInstance = true
  CommandParam.BirthPositions = {SpawnLocation}
  CommandParam.bSetBirthPosition = true
  self:SendNPCDebugSpawnCommand(CommandInfo)
end

function s_CBT_GameFlowSystem:OnGroupAIEnabledChanged(bEnabled)
  bEnabled = self:IsDebugCheckBoxEnabled(bEnabled)
  local CommandInfo = UE.FSPCommandInfo()
  CommandInfo.CommandType = bEnabled and UE.ENPCDebugCommand.StartGroupAI or UE.ENPCDebugCommand.StopGroupAI
  self:SendNPCDebugCommand(CommandInfo)
end

function s_CBT_GameFlowSystem:OnDisableStunChanged(bDisabled)
  bDisabled = self:IsDebugCheckBoxEnabled(bDisabled)
  local CommandInfo = UE.FSPCommandInfo()
  CommandInfo.CommandType = UE.ENPCDebugCommand.DisableStun
  CommandInfo.CommandParam.bDisableStun = bDisabled
  self:SendNPCDebugCommand(CommandInfo)
end

function s_CBT_GameFlowSystem:GetBattleAttributeDebugData()
  local ParentSubModule = self.ParentSubModule
  if nil == ParentSubModule then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:GetBattleAttributeDebugData ParentSubModule is nil")
    return nil
  end
  local BattleAttributeModule = ParentSubModule:GetOtherSubModule("BattleAttribute")
  if nil == BattleAttributeModule then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:GetBattleAttributeDebugData BattleAttributeModule is nil")
    return nil
  end
  local DebugDataSystem = BattleAttributeModule:GetSubModuleSystem("DebugData")
  if nil == DebugDataSystem then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:GetBattleAttributeDebugData DebugDataSystem is nil")
  end
  return DebugDataSystem
end

function s_CBT_GameFlowSystem:OnOneHitKillEnabledChanged(bEnabled)
  bEnabled = self:IsDebugCheckBoxEnabled(bEnabled)
  local DebugDataSystem = self:GetBattleAttributeDebugData()
  if nil == DebugDataSystem then
    return
  end
  if bEnabled then
    DebugDataSystem:Attribute_Debug_ChangeCharacterAttackToMAX()
  else
    DebugDataSystem:Attribute_Debug_RevertCharacterAttackToMAX()
  end
end

function s_CBT_GameFlowSystem:ChangeCurrentCharacterBattleAttribute(AttributeType, Input)
  local AdditiveValue = tonumber(self:GetDebugInputValue(Input))
  if nil == AdditiveValue then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:ChangeCurrentCharacterBattleAttribute invalid value")
    return
  end
  local ParentSubModule = self.ParentSubModule
  if nil == ParentSubModule then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:ChangeCurrentCharacterBattleAttribute ParentSubModule is nil")
    return
  end
  local RoleManagerSubModule = ParentSubModule:GetOtherSubModule("RoleManager")
  if nil == RoleManagerSubModule then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:ChangeCurrentCharacterBattleAttribute RoleManagerSubModule is nil")
    return
  end
  local CharacterID = RoleManagerSubModule:GetCurrentCharacterID()
  if nil == CharacterID or CharacterID <= 0 then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:ChangeCurrentCharacterBattleAttribute current character is invalid")
    return
  end
  local DebugDataSystem = self:GetBattleAttributeDebugData()
  if nil == DebugDataSystem then
    return
  end
  DebugDataSystem:Debug_ChangeCharacterBattleAttribute({
    character_id = CharacterID,
    AttributeType = AttributeType,
    Mod_Additive = AdditiveValue,
    Mod_Multi = 0
  })
end

function s_CBT_GameFlowSystem:OnChangeCharacterAttackFromDebug()
  self:ChangeCurrentCharacterBattleAttribute("ATK", self.DebugInputRows and self.DebugInputRows.CharacterAttackAdditive)
end

function s_CBT_GameFlowSystem:OnChangeCharacterDefenseFromDebug()
  self:ChangeCurrentCharacterBattleAttribute("DEF", self.DebugInputRows and self.DebugInputRows.CharacterDefenseAdditive)
end

function s_CBT_GameFlowSystem:RemoveSelectedNPCAllElementStates(bLogSkipped)
  if self.bNPCDebugBattleStarted ~= true then
    if true == bLogSkipped then
      _SP.Logger.LogWarn("s_CBT_GameFlowSystem:RemoveSelectedNPCAllElementStates NPCDebugBattle is not ready")
    end
    return false
  end
  local MonsterUID = self:GetSelectedNPCDebugMonsterUID(bLogSkipped)
  if nil == MonsterUID then
    return false
  end
  local NPCDebugSystem = _SP.GetSPGameSystem(UE.USPNPCDebugSystem)
  if nil == NPCDebugSystem then
    if true == bLogSkipped then
      _SP.Logger.LogWarn("s_CBT_GameFlowSystem:RemoveSelectedNPCAllElementStates NPCDebugSystem is nil")
    end
    return false
  end
  for _, ElementType in ipairs(ELEMENT_STATE_TYPES_FOR_DEBUG) do
    local CommandInfo = UE.FSPCommandInfo()
    CommandInfo.CommandType = UE.ENPCDebugCommand.RemoveElement
    CommandInfo.CommandParam.NPCIDs = {MonsterUID}
    CommandInfo.CommandParam.ElementType = ElementType
    NPCDebugSystem:HandlePlayerInput(CommandInfo)
  end
  return true
end

function s_CBT_GameFlowSystem:OnElementDisabledChanged(bDisabled)
  bDisabled = self:IsDebugCheckBoxEnabled(bDisabled)
  _SP.Logger.LogFormat("s_CBT_GameFlowSystem:OnElementDisabledChanged bDisabled=%s", tostring(bDisabled))
  self.bElementAbnormalDisabledForDebug = bDisabled
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.Element.HideAbnormalAppearance " .. (bDisabled and "1" or "0"))
  if bDisabled then
    self:RemoveSelectedNPCAllElementStates(true)
  end
end

function s_CBT_GameFlowSystem:OnElementAccumulationDisabledChanged(bDisabled)
  bDisabled = self:IsDebugCheckBoxEnabled(bDisabled)
  _SP.Logger.LogFormat("s_CBT_GameFlowSystem:OnElementAccumulationDisabledChanged bDisabled=%s", tostring(bDisabled))
  self.bElementAccumulationDisabledForDebug = bDisabled
  if bDisabled then
    self:RemoveSelectedNPCAllElementStates(true)
  end
end

function s_CBT_GameFlowSystem:GetCurrentLevelName()
  local World = _SP.GetWorld()
  if nil == World then
    return nil
  end
  return UE.USPGameLuaFunctionLibrary.GetCurrentLevelName(World)
end

function s_CBT_GameFlowSystem:GetBattleTestDebugTable()
  return _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType[COMMON_BATTLE_TEST_DEBUG_TABLE_TYPE])
end

function s_CBT_GameFlowSystem:BuildBattleTestConfig(TableRow)
  if nil == TableRow then
    return nil
  end
  return {
    LevelName = TableRow.LevelName,
    BattleFieldID = TableRow.BattleFieldID,
    BattleAreaID = TableRow.BattleAreaID,
    bUseConfiguredBattleArea = nil ~= tonumber(TableRow.BattleAreaID) and tonumber(TableRow.BattleAreaID) > 0,
    ActorTags = TableRow.ActorTags,
    bBuildStableGrids = TableRow.bBuildStableGrids,
    MonsterList = TableRow.MonsterList
  }
end

function s_CBT_GameFlowSystem:GetBattleTestConfigRowByLevelName(LevelName)
  if nil == LevelName then
    return nil
  end
  local BattleTestDebugTable = self:GetBattleTestDebugTable()
  if nil == BattleTestDebugTable then
    return nil
  end
  LevelName = string.lower(LevelName)
  for _, TableRow in pairs(BattleTestDebugTable) do
    if nil ~= TableRow.LevelName and string.lower(TableRow.LevelName) == LevelName then
      return TableRow
    end
  end
  return nil
end

function s_CBT_GameFlowSystem:GetBattleTestConfig()
  local CurrentLevelName = self:GetCurrentLevelName()
  local TableRow = self:GetBattleTestConfigRowByLevelName(CurrentLevelName)
  local BattleTestConfig = self:BuildBattleTestConfig(TableRow)
  if nil == BattleTestConfig then
    _SP.Logger.LogWarn(string.format("s_CBT_GameFlowSystem:GetBattleTestConfig config is nil, CurrentLevelName:%s", tostring(CurrentLevelName)))
  end
  return BattleTestConfig
end

function s_CBT_GameFlowSystem:CreateDefaultBattleTestConfig()
  return {
    LevelName = self:GetCurrentLevelName(),
    BattleFieldID = nil,
    ActorTags = nil,
    bBuildStableGrids = true
  }
end

function s_CBT_GameFlowSystem:ShouldStartBattleField(BattleTestConfig)
  if nil == BattleTestConfig or nil == BattleTestConfig.BattleFieldID or BattleTestConfig.BattleFieldID <= 0 then
    return false
  end
  return true
end

function s_CBT_GameFlowSystem:GetBattleTestHandlerPath(BattleTestConfig)
  local LevelName = nil ~= BattleTestConfig and BattleTestConfig.LevelName or nil
  if nil == LevelName or "" == LevelName then
    return COMMON_BATTLE_TEST_BASE_HANDLER_PATH
  end
  LevelName = COMMON_BATTLE_TEST_HANDLER_LEVEL_NAMES[string.lower(LevelName)] or LevelName
  return COMMON_BATTLE_TEST_HANDLER_ROOT_PATH .. "BattleTestHandler_" .. LevelName
end

function s_CBT_GameFlowSystem:CreateBattleTestHandlerByPath(HandlerPath, BattleTestConfig)
  if nil == HandlerPath or "" == HandlerPath then
    return nil
  end
  local bSuccess, HandlerClass = pcall(function()
    return _SP.LuaClass_CustomConstruct(require(HandlerPath), nil)
  end)
  if true ~= bSuccess or nil == HandlerClass then
    return nil
  end
  local Handler = HandlerClass.New()
  Handler:SetBattleTestContext(self, BattleTestConfig)
  Handler:OnConstruct_SubModuleSystemBase(self.ParentSubModule)
  return Handler
end

function s_CBT_GameFlowSystem:CreateBattleTestHandler(BattleTestConfig)
  self:DestroyBattleTestHandler()
  local HandlerPath = self:GetBattleTestHandlerPath(BattleTestConfig)
  local Handler = self:CreateBattleTestHandlerByPath(HandlerPath, BattleTestConfig)
  if nil == Handler then
    HandlerPath = COMMON_BATTLE_TEST_BASE_HANDLER_PATH
    Handler = self:CreateBattleTestHandlerByPath(HandlerPath, BattleTestConfig)
  end
  self.BattleTestHandler = Handler
  if nil == self.BattleTestHandler then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:CreateBattleTestHandler failed")
  end
end

function s_CBT_GameFlowSystem:DestroyBattleTestHandler()
  if self.BattleTestHandler ~= nil then
    self:CallBattleTestHandlerFunction("OnUnInitialize")
    self.BattleTestHandler = nil
  end
end

function s_CBT_GameFlowSystem:CallBattleTestHandlerFunction(FunctionName, ...)
  if self.BattleTestHandler == nil then
    return nil
  end
  local HandlerFunction = self.BattleTestHandler[FunctionName]
  if type(HandlerFunction) ~= "function" then
    return nil
  end
  return HandlerFunction(self.BattleTestHandler, ...)
end

function s_CBT_GameFlowSystem:UnregisterBattleFieldLoadDelegate()
  if self.BattleFieldLoadHandle ~= nil then
    local ParentSubModule = self.ParentSubModule
    local BattleFieldModule = nil ~= ParentSubModule and ParentSubModule:GetOtherSubModule("BattleFieldModule") or nil
    if nil ~= BattleFieldModule then
      BattleFieldModule:UnregisterBattleFieldAssetLoadFinishDelegate(self.BattleFieldLoadHandle)
    end
    self.BattleFieldLoadHandle = nil
  end
end

function s_CBT_GameFlowSystem:PreloadBattleField(BattleTestConfig)
  if self:ShouldStartBattleField(BattleTestConfig) == false then
    return true
  end
  local BattleFieldModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
  if nil == BattleFieldModule then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:PreloadBattleField BattleFieldModule is nil")
    return false
  end
  local bIsLoaded = false
  if nil ~= self.BattleFieldAssetLoadHandle then
    bIsLoaded = BattleFieldModule:IsBattleFieldAssetsLoaded(self.BattleFieldAssetLoadHandle)
  end
  if true == bIsLoaded then
    self:StartBattleField(BattleTestConfig)
    return true
  end
  self:UnregisterBattleFieldLoadDelegate()
  self.BattleFieldLoadHandle = BattleFieldModule:RegisterBattleFieldAssetLoadFinishDelegate(self, self.OnBattleFieldAssetLoadFinish)
  self.BattleFieldAssetLoadHandle = BattleFieldModule:LoadBattleFieldAssets(BattleTestConfig.BattleFieldID, true, BattleTestConfig.MonsterList, "CommonBattleTest")
  return true
end

function s_CBT_GameFlowSystem:OnBattleFieldAssetLoadFinish(AssetLoadHandle)
  if self.CurrentBattleTestConfig == nil or AssetLoadHandle ~= self.BattleFieldAssetLoadHandle then
    return
  end
  self:UnregisterBattleFieldLoadDelegate()
  self:StartBattleField(self.CurrentBattleTestConfig)
end

function s_CBT_GameFlowSystem:GetDefaultBattleSpawnCenter(RoleManagerSubModule)
  local World = _SP.GetWorld()
  if nil ~= World then
    local PlayerPawn = UE.UGameplayStatics.GetPlayerPawn(World, 0)
    if nil ~= PlayerPawn then
      local Location = PlayerPawn:K2_GetActorLocation()
      if nil ~= Location then
        local X = Location.x or Location.X
        local Y = Location.y or Location.Y
        local Z = Location.z or Location.Z
        if nil ~= X and nil ~= Y and nil ~= Z then
          return X, Y, Z
        end
      end
    end
  end
  if nil ~= RoleManagerSubModule then
    local X, Y, Z = RoleManagerSubModule:GetCurrentCharacterLocation()
    if nil ~= X and nil ~= Y and nil ~= Z then
      return X, Y, Z
    end
  end
  return nil, nil, nil
end

function s_CBT_GameFlowSystem:GetDefaultBattleSpawnTransform(RoleManagerSubModule)
  local CenterX, CenterY, CenterZ = self:GetDefaultBattleSpawnCenter(RoleManagerSubModule)
  if nil == CenterX or nil == CenterY or nil == CenterZ then
    return nil, nil
  end
  local CenterLocation = _SP.BaseType.FVector:new(CenterX, CenterY, CenterZ)
  local Yaw = 0
  if nil ~= RoleManagerSubModule then
    local _, CharacterYaw = RoleManagerSubModule:GetCharacterRotation()
    Yaw = CharacterYaw or 0
  end
  local SpawnDistance = 500
  local ForwardVector = UE.UKismetMathLibrary.GetForwardVector(UE.FRotator(0, Yaw, 0))
  local X = CenterX + ForwardVector.X * SpawnDistance
  local Y = CenterY + ForwardVector.Y * SpawnDistance
  local Z = CenterZ + ForwardVector.Z * SpawnDistance
  return _SP.BaseType.FVector:new(X, Y, Z), _SP.BaseType.FRotator:new(0, 0, 0), CenterLocation
end

function s_CBT_GameFlowSystem:AddBattleSpawnTransformsByActorTag(ActorTag, SpawnTransformList)
  if nil == ActorTag or "" == ActorTag then
    return
  end
  local World = _SP.GetWorld()
  if nil == World then
    return
  end
  local Actors = UE.TArray(UE.AActor)
  local bSuccess = pcall(function()
    UE.UGameplayStatics.GetAllActorsWithTag(World, tostring(ActorTag), Actors)
  end)
  if true ~= bSuccess or Actors:Length() <= 0 then
    return
  end
  for Index = 1, Actors:Length() do
    local SpawnActor = Actors:Get(Index)
    if nil ~= SpawnActor then
      local ActorLocation = SpawnActor:K2_GetActorLocation()
      local ActorRotation = SpawnActor:K2_GetActorRotation()
      if nil ~= ActorLocation and nil ~= ActorRotation then
        local LocationX = ActorLocation.x or ActorLocation.X
        local LocationY = ActorLocation.y or ActorLocation.Y
        local LocationZ = ActorLocation.z or ActorLocation.Z
        local RotationPitch = ActorRotation.pitch or ActorRotation.Pitch
        local RotationYaw = ActorRotation.yaw or ActorRotation.Yaw
        local RotationRoll = ActorRotation.roll or ActorRotation.Roll
        if nil ~= LocationX and nil ~= LocationY and nil ~= LocationZ then
          table.insert(SpawnTransformList, {
            Location = _SP.BaseType.FVector:new(LocationX, LocationY, LocationZ),
            Rotation = _SP.BaseType.FRotator:new(RotationPitch or 0, RotationYaw or 0, RotationRoll or 0),
            ActorTag = ActorTag
          })
        end
      end
    end
  end
end

function s_CBT_GameFlowSystem:GetBattleSpawnPoints(RoleManagerSubModule, BattleTestConfig)
  local ActorTags = nil ~= BattleTestConfig and BattleTestConfig.ActorTags or nil
  local SpawnTransformList = {}
  if type(ActorTags) ~= "table" then
    self:AddBattleSpawnTransformsByActorTag(ActorTags, SpawnTransformList)
  else
    for _, ActorTag in ipairs(ActorTags) do
      self:AddBattleSpawnTransformsByActorTag(ActorTag, SpawnTransformList)
    end
  end
  local ValidSpawnGroups = {}
  for _, SpawnTransform in ipairs(SpawnTransformList) do
    ValidSpawnGroups[SpawnTransform.ActorTag] = true
  end
  local MonsterSpawnGroups = {}
  local bNeedPlayerFrontSpawnPoint = 0 == #SpawnTransformList
  if nil ~= BattleTestConfig and nil ~= BattleTestConfig.MonsterList then
    for Index, _ in ipairs(BattleTestConfig.MonsterList) do
      local ActorTag = ActorTags
      if type(ActorTags) == "table" then
        ActorTag = ActorTags[Index]
      end
      if nil ~= ActorTag and true == ValidSpawnGroups[ActorTag] then
        MonsterSpawnGroups[Index] = ActorTag
      else
        MonsterSpawnGroups[Index] = PLAYER_FRONT_SPAWN_GROUP
        bNeedPlayerFrontSpawnPoint = true
      end
    end
  end
  local StableGridOrigin = #SpawnTransformList > 0 and SpawnTransformList[1].Location or nil
  if true == bNeedPlayerFrontSpawnPoint then
    local SpawnLocation, SpawnRotation, PlayerLocation = self:GetDefaultBattleSpawnTransform(RoleManagerSubModule)
    if nil == SpawnLocation then
      return nil
    end
    table.insert(SpawnTransformList, {
      Location = SpawnLocation,
      Rotation = SpawnRotation,
      ActorTag = PLAYER_FRONT_SPAWN_GROUP
    })
    StableGridOrigin = StableGridOrigin or PlayerLocation or SpawnLocation
  end
  return SpawnTransformList, StableGridOrigin, MonsterSpawnGroups
end

function s_CBT_GameFlowSystem:AddSpawnPositionList(SpawnPositions, SpawnTransformList)
  for _, SpawnTransform in ipairs(SpawnTransformList) do
    if SpawnTransform.Location ~= nil and nil ~= SpawnTransform.Rotation then
      SpawnPositions:Add(self:CreateBattleLevelSpawnPosition(SpawnTransform.Location, SpawnTransform.Rotation, SpawnTransform.ActorTag))
    end
  end
end

function s_CBT_GameFlowSystem:CreateBattleLevelSpawnPosition(SpawnLocation, SpawnRotation, ActorTag)
  local SpawnPosition = UE.FSPBattleMonsterSpawnPosition()
  SpawnPosition.SpawnTransform = _SP.TypeConversion.NewTransform(SpawnLocation, SpawnRotation)
  SpawnPosition.CapsuleRadius = 100
  SpawnPosition.MaxTimes = 1
  SpawnPosition.bFaceToPlayer = true
  SpawnPosition.SpawnCooldownSetting = 0
  SpawnPosition.FixSpawnLocation = true
  SpawnPosition.SpawnGroups = UE.TArray(UE.FSPMonsterSpawnGroupID())
  local SpawnGroupID = UE.FSPMonsterSpawnGroupID()
  SpawnGroupID.ID = ActorTag
  SpawnPosition.SpawnGroups:Add(SpawnGroupID)
  if "None" ~= ActorTag then
    local DefaultSpawnGroupID = UE.FSPMonsterSpawnGroupID()
    DefaultSpawnGroupID.ID = "None"
    SpawnPosition.SpawnGroups:Add(DefaultSpawnGroupID)
  end
  return SpawnPosition
end

function s_CBT_GameFlowSystem:CreateDefaultBattleLevelSpawnPositions(RoleManagerSubModule, BattleTestConfig)
  local SpawnTransformList, StableGridOrigin, MonsterSpawnGroups = self:GetBattleSpawnPoints(RoleManagerSubModule, BattleTestConfig)
  if nil == SpawnTransformList then
    return nil
  end
  local SpawnPositions = UE.TArray(UE.FSPBattleMonsterSpawnPosition())
  self:AddSpawnPositionList(SpawnPositions, SpawnTransformList)
  return SpawnPositions, SpawnTransformList[1].Location, StableGridOrigin, MonsterSpawnGroups
end

function s_CBT_GameFlowSystem:SetupStableGrid(StableGridOrigin)
  if self.ParentSubModule == nil or nil == self.ParentSubModule.SubModuleConfig then
    return
  end
  local StableGridConfig = self.ParentSubModule.SubModuleConfig.StableGridConfig
  if nil == StableGridConfig or nil == StableGridOrigin then
    return
  end
  local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if nil == GameSystemManager then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:SetupStableGrid GameSystemManager is nil")
    return
  end
  local StableGridSystem = GameSystemManager:GetGameSystem(UE.USPStableGridSystem.StaticClass())
  if nil == StableGridSystem then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:SetupStableGrid StableGridSystem is nil")
    return
  end
  local EmptyStableGrids = UE.TMap(UE.FSPGridIndex(), UE.FSPAISystemStableGrid())
  local EmptyStableGridCells = UE.TArray(UE.FBox2D())
  StableGridSystem:MarkStableGridDirty(_SP.TypeConversion.toUEVector(StableGridOrigin), StableGridConfig.GridSize, StableGridConfig.Resolution, EmptyStableGrids, EmptyStableGridCells, StableGridConfig.BuildingFilterMaxHeight, StableGridConfig.InBuildingFilterMinHeight, -1)
end

function s_CBT_GameFlowSystem:StartBattleField(BattleTestConfig)
  if nil == BattleTestConfig then
    return
  end
  if nil == self.ParentSubModule then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:StartBattleField ParentSubModule is nil")
    return
  end
  local RoleManagerSubModule = self.ParentSubModule:GetOtherSubModule("RoleManager")
  local bShouldStartBattleField = self:ShouldStartBattleField(BattleTestConfig)
  local SpawnPositions, _, StableGridOrigin, MonsterSpawnGroups = self:CreateDefaultBattleLevelSpawnPositions(RoleManagerSubModule, BattleTestConfig)
  if nil == SpawnPositions then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:StartBattleField failed to create battle spawn positions")
    return
  end
  local BattleAreaID = -1
  if nil ~= BattleTestConfig.BattleAreaID and BattleTestConfig.BattleAreaID > 0 then
    BattleAreaID = BattleTestConfig.BattleAreaID
  end
  if nil ~= self.DebugBattleAreaID then
    BattleAreaID = self.DebugBattleAreaID
  end
  local bIsTestBattleArea = nil ~= self.DebugCreatedBattleAreaIDs and self.DebugCreatedBattleAreaIDs[BattleAreaID] == true
  local bUseBattleAreaGrid = not bIsTestBattleArea and (nil ~= self.DebugBattleAreaID or true == BattleTestConfig.bUseConfiguredBattleArea)
  if BattleTestConfig.bBuildStableGrids ~= false and true ~= bUseBattleAreaGrid then
    self:SetupStableGrid(StableGridOrigin)
  end
  if false == bShouldStartBattleField then
    return
  end
  local BattleFieldModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
  if nil == BattleFieldModule then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:StartBattleField BattleFieldModule is nil")
    return
  end
  local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if nil == GameSystemManager then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:StartBattleField GameSystemManager is nil")
    return
  end
  local UEBattleFieldSystem = GameSystemManager:GetGameSystem(UE.USPBattleFieldSystem.StaticClass())
  if nil == UEBattleFieldSystem then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:StartBattleField UEBattleFieldSystem is nil")
    return
  end
  local BattleAreaParam = UE.FSPGameBattleAreaParam()
  UEBattleFieldSystem:SetBattleLevelSpawnPositions(SpawnPositions)
  local extraMonsterParams = {}
  if nil ~= BattleTestConfig.MonsterList and #BattleTestConfig.MonsterList > 0 then
    for i = 1, #BattleTestConfig.MonsterList do
      local monsterInfo = UE.FSPBattleMonsterParam()
      monsterInfo.MonsterID = BattleTestConfig.MonsterList[i]
      monsterInfo.MonsterBornMode = UE.ESPMonsterBornMode.InplaceBorn
      monsterInfo.UseTransform = false
      monsterInfo.SpawnGroup = MonsterSpawnGroups[i]
      table.insert(extraMonsterParams, monsterInfo)
    end
  end
  if #extraMonsterParams > 0 then
    for _, mp in ipairs(extraMonsterParams) do
      BattleAreaParam.MonsterParams:Add(mp)
    end
  end
  if nil == self.BattleFieldAssetLoadHandle then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:StartBattleField BattleFieldAssetLoadHandle is nil")
    return
  end
  if nil ~= self.DebugBattleAreaID then
    if true ~= self:PrepareDebugBattleArea(BattleTestConfig.BattleFieldID, BattleAreaParam) then
      UE.UKismetSystemLibrary.PrintString(_SP.GetWorld(), "\230\181\139\232\175\149\230\136\152\229\140\186\229\135\134\229\164\135\229\164\177\232\180\165\239\188\140\230\156\172\230\172\161\230\156\170\229\144\175\229\138\168\230\136\152\229\156\186", true, false, UE.FLinearColor(1, 0, 0, 1), 5, "CommonBattleTestCreateBattleArea")
      return
    end
    BattleAreaID = self.DebugBattleAreaID
  end
  UEBattleFieldSystem:SetBattleAreaParam(BattleAreaID, BattleTestConfig.BattleFieldID, true, BattleAreaParam)
  BattleFieldModule:StartBattleFieldByHandle(self.BattleFieldAssetLoadHandle)
end

return s_CBT_GameFlowSystem
