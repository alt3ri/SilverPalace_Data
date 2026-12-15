local M = {}
local Util = require("Module/CommonSubModule/SubModule_GM/DebugModule/ScenarioPlay/DebugScenarioPlayUtil")
local FormatEntryLog = Util.FormatEntryLog
local GetScenarioSys = Util.GetScenarioSys
local DEFAULT_GM_TOD_PERIOD = 2
local DEFAULT_GM_TOD_WEATHER = 1
local FORCE_HIDE_POI_NAMES = {
  "NPCMonster",
  "NPCFlow",
  "Billboard",
  "CollectionObject",
  "Tram",
  "CableCar",
  "NPCBubble",
  "AirWall",
  "NPCInfo",
  "DungeonNPC",
  "TrafficFlow"
}
local POI_FUNCTIONAL_TYPE_NAMES = FORCE_HIDE_POI_NAMES

local function GetCatalog()
  return require("Module/CommonSubModule/SubModule_GM/DebugModule/ScenarioPlay/DebugScenarioPlayCatalog")
end

function M:CollectActiveVisiblePOITypes(Entry)
  local VisibleSet = {}
  local bHasOverride = false
  local bAll = false
  local Enum = self:GetPOIVisibilityEnum()
  local AllValue = Enum and Enum.All
  
  local function Merge(Kind)
    local List, bOverride = self:GetGraphPOIOverride(Entry, Kind)
    if not bOverride then
      return
    end
    bHasOverride = true
    local _, bListAll = self:CountVisiblePOIList(List)
    if bListAll then
      bAll = true
      return
    end
    if nil == List then
      return
    end
    for Key, Value in pairs(List) do
      local POIType
      if type(Value) == "number" then
        POIType = Value
      elseif true == Value and type(Key) == "number" then
        POIType = Key
      end
      if nil ~= POIType and (nil == AllValue or POIType ~= AllValue) then
        VisibleSet[POIType] = true
      end
    end
  end
  
  Merge("Normal")
  Merge("OneShotOut")
  return VisibleSet, bHasOverride, bAll
end

function M:GetPlayEnvironmentScenarioSys()
  return GetScenarioSys(self.DebugPanel) or GetScenarioSys(nil)
end

function M:GetSystemStateObserver()
  local Module = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  if Module and Module.GetSubModule then
    local Observer = Module:GetSubModule("SystemStateObserver")
    if nil ~= Observer then
      return Observer
    end
  end
  local ScenarioSys = self:GetPlayEnvironmentScenarioSys()
  return ScenarioSys and ScenarioSys.SystemStateObserver
end

local POI_DISABLE_REASON_GM = "DebugScenarioPlay"
local POI_DISABLE_REASON_SCENARIO = "s_Common_Scenario"
local POI_DISABLE_DRAIN_TIMES = 4

function M:GetPOIFuncEnum()
  return _SP.DataManager and _SP.DataManager.DataEnumTypeConfig and _SP.DataManager.DataEnumTypeConfig.GameFunctionalType
end

function M:PushPOIFunctionalState(bOff, Reason)
  local Observer = self:GetSystemStateObserver()
  local FuncEnum = self:GetPOIFuncEnum()
  if nil == Observer or nil == Observer.UpdateSystemDisableStateDirectly or nil == FuncEnum then
    return false
  end
  Reason = Reason or POI_DISABLE_REASON_GM
  for i = 1, #POI_FUNCTIONAL_TYPE_NAMES do
    local TypeId = FuncEnum[POI_FUNCTIONAL_TYPE_NAMES[i]]
    if nil ~= TypeId then
      Observer:UpdateSystemDisableStateDirectly(TypeId, bOff, Reason)
    end
  end
  return true
end

function M:DrainPOIFunctionalReasons()
  for _ = 1, POI_DISABLE_DRAIN_TIMES do
    self:PushPOIFunctionalState(false, POI_DISABLE_REASON_GM)
    self:PushPOIFunctionalState(false, POI_DISABLE_REASON_SCENARIO)
  end
  self.bPOIFunctionalDisabledByGM = false
end

function M:SetAllPOIFunctionalDisabled(bDisabled)
  if true == bDisabled then
    self.bPOIFunctionalDisabledByGM = true
    return self:PushPOIFunctionalState(true, POI_DISABLE_REASON_GM)
  end
  self:DrainPOIFunctionalReasons()
  return true
end

function M:GetKeepVisiblePOIType()
  local Enum = self:GetPOIVisibilityEnum()
  return Enum and Enum.NormalConversationNPC
end

function M:GetInvisiblePOIOverlayList()
  if self._ForceHideOverlayList ~= nil then
    return self._ForceHideOverlayList
  end
  local List = {}
  local Enum = self:GetPOIVisibilityEnum()
  if nil == Enum then
    return List
  end
  for i = 1, #FORCE_HIDE_POI_NAMES do
    local POIType = Enum[FORCE_HIDE_POI_NAMES[i]]
    if nil ~= POIType then
      List[#List + 1] = POIType
    end
  end
  self._ForceHideOverlayList = List
  return List
end

function M:GetPlayPOIPhase(Entry)
  if self.GetPOIPhase then
    local Phase = self:GetPOIPhase(Entry and Entry.PlayType, "Normal")
    if nil ~= Phase then
      return Phase
    end
  end
  return self:GetBigWorldPOIPhase()
end

function M:BuildSwitchVisiblePOIs(Entry)
  if nil == Entry or nil == self.GetGraphPOIOverride then
    return nil
  end
  local List, bOverride = self:GetGraphPOIOverride(Entry, "Normal")
  if not bOverride then
    return nil
  end
  local Enum = self:GetPOIVisibilityEnum()
  local AllValue = Enum and Enum.All
  local Out = {}
  if nil == List then
    return Out
  end
  for Key, Value in pairs(List) do
    local POIType
    if type(Value) == "number" then
      POIType = Value
    elseif true == Value and type(Key) == "number" then
      POIType = Key
    end
    if nil ~= POIType then
      if nil ~= AllValue and POIType == AllValue then
        return {AllValue}
      end
      Out[#Out + 1] = POIType
    end
  end
  return Out
end

function M:EnableConversationNPCFunctional()
  local Observer = self:GetSystemStateObserver()
  local FuncEnum = _SP.DataManager and _SP.DataManager.DataEnumTypeConfig and _SP.DataManager.DataEnumTypeConfig.GameFunctionalType
  local TypeId = FuncEnum and FuncEnum.ConversationNPC
  if nil == Observer or nil == Observer.UpdateSystemDisableStateDirectly or nil == TypeId then
    return
  end
  for _ = 1, POI_DISABLE_DRAIN_TIMES do
    Observer:UpdateSystemDisableStateDirectly(TypeId, false, POI_DISABLE_REASON_GM)
    Observer:UpdateSystemDisableStateDirectly(TypeId, false, POI_DISABLE_REASON_SCENARIO)
  end
  local ScenarioSys = self:GetPlayEnvironmentScenarioSys()
  if ScenarioSys and ScenarioSys.GMForcePOIVisibility then
    ScenarioSys:GMForcePOIVisibility(false, self:GetInvisiblePOIOverlayList())
  end
  local Keep = self:GetKeepVisiblePOIType()
  if ScenarioSys and ScenarioSys.CurrentPOIVisibility and nil ~= Keep then
    ScenarioSys.CurrentPOIVisibility[Keep] = true
  end
end

function M:FillForceHideCurrentPOI(ScenarioSys, bVisible)
  local Current = ScenarioSys.CurrentPOIVisibility
  if nil == Current then
    Current = {}
    ScenarioSys.CurrentPOIVisibility = Current
  end
  local Overlay = self:GetInvisiblePOIOverlayList()
  for i = 1, #Overlay do
    Current[Overlay[i]] = bVisible
  end
  return Current
end

function M:GetBigWorldPOIPhase()
  local PhaseEnum = self:GetPOIPhaseEnum()
  return PhaseEnum and PhaseEnum.BigWorldNormal or 0
end

function M:ApplyPlayEnvironmentPOI(Entry)
  local ScenarioSys = self:GetPlayEnvironmentScenarioSys()
  if nil == ScenarioSys or nil == ScenarioSys.GMForcePOIVisibility then
    return
  end
  local Overlay = self:GetInvisiblePOIOverlayList()
  ScenarioSys:GMForcePOIVisibility(false, Overlay)
  if self.bPOIFunctionalDisabledByGM then
    self:DrainPOIFunctionalReasons()
  end
  self:EnableConversationNPCFunctional()
  self:SetAllPOIFunctionalDisabled(true)
  self:FillForceHideCurrentPOI(ScenarioSys, true)
  if ScenarioSys.SwitchPOIVisibility then
    local Phase = self:GetPlayPOIPhase(Entry)
    local VisiblePOIs = self:BuildSwitchVisiblePOIs(Entry)
    local VisibleText = "nil(\231\148\168\229\133\168\229\177\128)"
    if nil ~= VisiblePOIs then
      local Parts = {}
      for i = 1, #VisiblePOIs do
        Parts[i] = tostring(VisiblePOIs[i])
      end
      VisibleText = "{" .. table.concat(Parts, ",") .. "}"
    end
    self:LogConsole(string.format("[DebugScenarioPlay] POI\229\186\148\231\148\168 phase=%s visible=%s \230\188\148\229\135\186=%s", tostring(Phase), VisibleText, FormatEntryLog(Entry)))
    if nil ~= VisiblePOIs then
      ScenarioSys:SwitchPOIVisibility(Phase, VisiblePOIs)
    else
      ScenarioSys:SwitchPOIVisibility(Phase)
    end
  end
  self.bAppliedPlayEnvironmentPOI = true
  self.bPOIClosedForCurrentPlay = true
  self:LogConsole(string.format("[DebugScenarioPlay] \229\138\160\232\189\189\230\151\182\229\188\186\229\136\182\229\133\179\233\151\173\228\186\186\230\181\129\231\173\137\239\188\140\229\133\182\228\189\153\230\140\137\229\137\167\230\131\133 %s", FormatEntryLog(Entry)))
end

function M:ApplyPlayEnvironmentTOD(Entry)
  local ScenarioId = tonumber(Entry and Entry.Id) or Entry and Entry.Id
  local Catalog = GetCatalog()
  if Catalog.HasTODConfiguredById and Catalog.HasTODConfiguredById(ScenarioId) then
    self:LogConsole(string.format("[DebugScenarioPlay] \229\155\190\229\134\133\229\183\178\233\133\141\231\189\174TOD\239\188\140\232\183\179\232\191\135\233\187\152\232\174\164\230\173\163\229\141\136 %s", FormatEntryLog(Entry)))
    return
  end
  local Module = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local TODModule = Module and Module.SubModules and Module.SubModules.TODModule
  if nil == TODModule and _SP.ModuleManager and _SP.ModuleManager.GetSubModule then
    TODModule = _SP.ModuleManager:GetSubModule("TODModule")
  end
  if nil == TODModule or nil == TODModule.Debug_SetTOD then
    return
  end
  TODModule:Debug_SetTOD(DEFAULT_GM_TOD_PERIOD, DEFAULT_GM_TOD_WEATHER)
  self:LogConsole(string.format("[DebugScenarioPlay] \230\156\170\233\133\141\231\189\174TOD\239\188\140\228\188\160\233\128\129\229\144\142\233\187\152\232\174\164\230\173\163\229\141\136\230\153\180\229\164\169(%d,%d) %s", DEFAULT_GM_TOD_PERIOD, DEFAULT_GM_TOD_WEATHER, FormatEntryLog(Entry)))
end

function M:ApplyPlayEnvironmentDefaults(Entry)
  if nil == Entry or nil == Entry.Id then
    return
  end
  self:ApplyPlayEnvironmentTOD(Entry)
end

function M:TryApplyPlayEnvironmentPOIOnPlayStart(Entry, bPlaying)
  if not bPlaying or self.bPOIClosedForCurrentPlay then
    return
  end
  self:ApplyPlayEnvironmentPOI(Entry)
end

local SUBLEVEL_CONTROL_SYSTEM_TYPE = 13
local TASK_PERSISTENT_TABLE_NAMES = {
  "C_TaskPersistentTable_QuestMain",
  "P_TaskPersistentTable_QuestMain",
  "C_TaskPersistentTable_POIQuest",
  "P_TaskPersistentTable_POIQuest",
  "C_TaskPersistentTable_Wanted",
  "P_TaskPersistentTable_Wanted",
  "C_TaskPersistentTable_DailyTask",
  "P_TaskPersistentTable_DailyTask"
}
local TASK_LIST_TABLE_NAMES = {
  "P_TasksList_QuestMain",
  "P_TasksList_POIQuest",
  "P_TasksList_Wanted",
  "P_TasksList_DailyTask"
}

function M:GetTaskStepOrder(TaskId)
  local Id = tonumber(TaskId)
  if nil == Id then
    return nil
  end
  self.TaskStepOrderCache = self.TaskStepOrderCache or {}
  local Cached = self.TaskStepOrderCache[Id]
  if nil ~= Cached then
    if false == Cached then
      return nil
    end
    return Cached
  end
  local DataManager = _SP.DataManager
  for i = 1, #TASK_LIST_TABLE_NAMES do
    local TableType = DataManager.DBConfig.TableType[TASK_LIST_TABLE_NAMES[i]]
    if nil ~= TableType then
      local Ok, Table = pcall(DataManager.GetTable, DataManager, TableType)
      if Ok and nil ~= Table then
        local TaskConfig = Table[Id]
        if nil ~= TaskConfig and nil ~= TaskConfig.steps then
          local Order = {}
          for Index = 1, #TaskConfig.steps do
            local StepID = tonumber(TaskConfig.steps[Index])
            if nil ~= StepID then
              Order[StepID] = Index
            end
          end
          self.TaskStepOrderCache[Id] = Order
          return Order
        end
      end
    end
  end
  self.TaskStepOrderCache[Id] = false
  return nil
end

local function StageToWorldId(MapValue)
  local Id = tonumber(MapValue)
  if nil == Id or Id <= 0 then
    return nil
  end
  if Id >= 1000000 then
    return math.floor(Id / 1.0E9)
  end
  return Id
end

function M:GetStageLevelStreamingManager()
  local WorldRegion = self.GetWorldRegion and self:GetWorldRegion()
  local Manager = WorldRegion and WorldRegion.SubSystems and WorldRegion.SubSystems.LevelStreamingManager
  return Manager
end

function M:GetStageEntryKey(Entry)
  if nil == Entry or nil == Entry.Id then
    return nil
  end
  return tostring(Entry.Id) .. "|" .. tostring(Entry.PlayType or "")
end

function M:IsScenarioStageAppliedFor(Entry)
  local Key = self:GetStageEntryKey(Entry)
  return nil ~= Key and self.AppliedStageEntryKey == Key
end

function M:IsStageSubLevelLoaded(SubLevelID)
  local Manager = self:GetStageLevelStreamingManager()
  if nil == Manager or nil == SubLevelID then
    return false
  end
  local SubLevelData = Manager.SubLevelDataTable and Manager.SubLevelDataTable[SubLevelID]
  if nil ~= SubLevelData and nil ~= Manager.LoadInstances and nil ~= Manager.LoadInstances[SubLevelData.LevelPath] then
    return true
  end
  if nil ~= Manager.IsDeferredSubLevelLoaded then
    local Ok, bLoaded = pcall(Manager.IsDeferredSubLevelLoaded, Manager, SubLevelID)
    if Ok and true == bLoaded then
      return true
    end
  end
  return false
end

local function IsHoldOnEnd(Hold)
  if type(Hold) == "table" then
    for i = 1, #Hold do
      if 1 == tonumber(Hold[i]) then
        return true
      end
    end
    return false
  end
  if nil ~= Hold then
    local Text = tostring(Hold)
    if "1" == Text or nil ~= Text:find("%[1%]") or nil ~= Text:find("^%[1%],") then
      return true
    end
  end
  return false
end

local CLOSED_LI_TABLE_NAME = "C_WorldRegionSubLevels"

local function ToScopeVector(V)
  if nil == V then
    return nil, nil, nil
  end
  return tonumber(V.X or V.x), tonumber(V.Y or V.y), tonumber(V.Z or V.z)
end

function M:GetClosedScopeSubLevelsAtPos(Info)
  local Result = {}
  local X, Y, Z = tonumber(Info and Info.X), tonumber(Info and Info.Y), tonumber(Info and Info.Z)
  if nil == X or nil == Y or nil == Z then
    return Result
  end
  local DataManager = _SP.DataManager
  local TableType = DataManager.DBConfig.TableType[CLOSED_LI_TABLE_NAME]
  local Ok, Table = pcall(DataManager.GetTable, DataManager, TableType)
  if not Ok or nil == Table then
    return Result
  end
  for Key, Row in pairs(Table) do
    if type(Row) == "table" and Row.IsFullyClosed == true then
      local MinX, MinY, MinZ = ToScopeVector(Row.ScopeMin)
      local MaxX, MaxY, MaxZ = ToScopeVector(Row.ScopeMax)
      if nil ~= MinX and nil ~= MaxX and X >= MinX and X <= MaxX and Y >= MinY and Y <= MaxY and Z >= MinZ and Z <= MaxZ then
        Result[#Result + 1] = {Row = Row, Key = Key}
      end
    end
  end
  return Result
end

function M:AppendClosedScopeSubLevels(List, Info, World)
  if nil == List or nil == Info then
    return
  end
  local CurrentWorld = self.GetCurrentWorldId and self:GetCurrentWorldId() or nil
  if nil ~= World and nil ~= CurrentWorld and World ~= CurrentWorld then
    return
  end
  local ClosedRows = self:GetClosedScopeSubLevelsAtPos(Info)
  if 0 == #ClosedRows then
    return
  end
  local Seen = {}
  for i = 1, #List do
    Seen[List[i].SubLevelID] = true
  end
  for i = 1, #ClosedRows do
    local Row = ClosedRows[i].Row
    local SubLevelID = math.floor(tonumber(Row.ID or ClosedRows[i].Key) or 0)
    if SubLevelID > 0 and not Seen[SubLevelID] then
      Seen[SubLevelID] = true
      List[#List + 1] = {
        Row = Row,
        SubLevelID = SubLevelID,
        bLoad = true,
        bHold = true,
        bClosedScope = true,
        StartStep = nil,
        EndStep = nil,
        Data = {
          SystemType = SUBLEVEL_CONTROL_SYSTEM_TYPE,
          StartState = 1,
          ObjectParam = SubLevelID,
          ObjectParam2 = 1,
          ID = Row.ID
        }
      }
    end
  end
end

function M:IsStageSubLevelFullyLoaded(SubLevelID)
  local Manager = self:GetStageLevelStreamingManager()
  if nil == Manager or nil == SubLevelID then
    return false
  end
  if nil ~= Manager.IsDeferredSubLevelLoaded then
    local Ok, bLoaded = pcall(Manager.IsDeferredSubLevelLoaded, Manager, SubLevelID)
    if Ok then
      return true == bLoaded
    end
  end
  local Data = Manager.SubLevelDataTable and Manager.SubLevelDataTable[SubLevelID]
  local Instance = Data and Manager.LoadInstances and Manager.LoadInstances[Data.LevelPath]
  return nil ~= Instance and true == Instance.bIsLoaded
end

local STAGE_LOAD_WAIT_TIMEOUT = 20

function M:GetPendingStageLoadItems()
  local Pending = {}
  local List = self.AppliedStageSubLevels
  if nil == List then
    return Pending
  end
  for i = 1, #List do
    local Item = List[i]
    if Item.bLoad and nil ~= Item.SubLevelID and not self:IsStageSubLevelFullyLoaded(Item.SubLevelID) then
      Pending[#Pending + 1] = Item
    end
  end
  return Pending
end

function M:StopStageLoadWait()
  if self.StageLoadWaitTickHandle and _SP.LuaCoreTicker and _SP.LuaCoreTicker.UnRegisterLuaCoreTick_Global then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_Global(self.StageLoadWaitTickHandle)
  end
  self.StageLoadWaitTickHandle = nil
  self.StageLoadWaitElapsed = nil
end

function M:TryWaitStageLoadThenComplete(Entry, OnDone)
  if self.bStageLoadWaitFinished then
    return false
  end
  local Pending = self:GetPendingStageLoadItems()
  if 0 == #Pending then
    self.bStageLoadWaitFinished = true
    return false
  end
  if self.StageLoadWaitTickHandle == nil then
    if nil == _SP.LuaCoreTicker or nil == _SP.LuaCoreTicker.RegisterLuaCoreTick_Global then
      self.bStageLoadWaitFinished = true
      return false
    end
    self.StageLoadWaitElapsed = 0
    self.StageLoadWaitEntry = Entry
    self.StageLoadWaitOnDone = OnDone
    self:LogConsole(string.format("[DebugScenarioPlay] \231\189\174\230\153\175\229\138\160\232\189\189\228\184\173 %d \228\184\170\229\173\144\229\133\179\229\141\161\239\188\140\231\173\137\229\138\160\232\189\189\229\174\140\230\136\144\229\134\141\231\187\167\231\187\173", #Pending))
    self.StageLoadWaitTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_Global(self, self.OnStageLoadWaitTick)
  end
  return true
end

function M:OnStageLoadWaitTick(DeltaTime)
  self.StageLoadWaitElapsed = (self.StageLoadWaitElapsed or 0) + (DeltaTime or 0)
  local Pending = self:GetPendingStageLoadItems()
  local bTimeout = self.StageLoadWaitElapsed >= STAGE_LOAD_WAIT_TIMEOUT
  if #Pending > 0 and not bTimeout then
    return
  end
  self:StopStageLoadWait()
  self.bStageLoadWaitFinished = true
  if #Pending > 0 then
    self:LogConsole(string.format("[DebugScenarioPlay] \231\189\174\230\153\175\229\138\160\232\189\189\232\182\133\230\151\182\239\188\140\228\187\141\230\156\137 %d \228\184\170\230\156\170\229\138\160\232\189\189\239\188\140\229\133\136\231\187\167\231\187\173", #Pending))
  else
    self:LogConsole("[DebugScenarioPlay] \231\189\174\230\153\175\229\138\160\232\189\189\229\174\140\230\136\144")
  end
  local Entry = self.StageLoadWaitEntry or self.SelectedEntry
  local OnDone = self.StageLoadWaitOnDone
  self.StageLoadWaitEntry = nil
  self.StageLoadWaitOnDone = nil
  if nil ~= OnDone then
    OnDone()
  elseif self.NotifyPrepareComplete then
    self:NotifyPrepareComplete(Entry)
  end
end

function M:CollectStageSubLevelControls(Entry)
  local Result = {}
  local Info = self.GetTaskInfo and self:GetTaskInfo(Entry and Entry.Id) or nil
  local StepId = tonumber(Info and Info.StepId)
  local World = StageToWorldId(Info and (Info.MapId or Info.JumpMap))
  if nil == StepId or nil == World then
    return Result, Info, StepId, World
  end
  local TaskId = tonumber(Info and Info.TaskId)
  local StepOrder = nil ~= TaskId and self:GetTaskStepOrder(TaskId) or nil
  
  local function IsStepInWindow(StartStep, EndStep)
    if nil ~= StepOrder and nil ~= StepOrder[StepId] and nil ~= StepOrder[StartStep] and nil ~= StepOrder[EndStep] then
      return StepOrder[StartStep] <= StepOrder[StepId] and StepOrder[StepId] <= StepOrder[EndStep]
    end
    return StartStep <= StepId and EndStep >= StepId
  end
  
  local DataManager = _SP.DataManager
  local Seen = {}
  for i = 1, #TASK_PERSISTENT_TABLE_NAMES do
    local TableType = DataManager.DBConfig.TableType[TASK_PERSISTENT_TABLE_NAMES[i]]
    local OkTable, Table = pcall(DataManager.GetTable, DataManager, TableType)
    if OkTable and nil ~= Table then
      for _, Row in pairs(Table) do
        if type(Row) == "table" and tonumber(Row.SystemType) == SUBLEVEL_CONTROL_SYSTEM_TYPE then
          local StartStep = tonumber(Row.StepID_Start)
          local EndStep = tonumber(Row.StepID_End)
          if nil ~= StartStep and nil ~= EndStep and IsStepInWindow(StartStep, EndStep) and StageToWorldId(Row.MapID) == World and (nil == TaskId or nil == Row.TaskID or tonumber(Row.TaskID) == TaskId) then
            local SubLevelID = math.floor(tonumber(Row.ObjectParam) or 0)
            local RowId = tonumber(Row.ID)
            if SubLevelID > 0 and (nil == RowId or not Seen[RowId]) then
              if nil ~= RowId then
                Seen[RowId] = true
              end
              local bLoad = 1 == tonumber(Row.StartState)
              Result[#Result + 1] = {
                Row = Row,
                SubLevelID = SubLevelID,
                bLoad = bLoad,
                bHold = IsHoldOnEnd(Row.HoldOnEnd),
                StartStep = StartStep,
                EndStep = EndStep,
                Data = {
                  SystemType = SUBLEVEL_CONTROL_SYSTEM_TYPE,
                  StartState = bLoad and 1 or 0,
                  ObjectParam = SubLevelID,
                  ObjectParam2 = 1,
                  ID = Row.ID,
                  Index = Row.Index,
                  TaskID = Row.TaskID,
                  MapID = Row.MapID
                }
              }
            end
          end
        end
      end
    end
  end
  return Result, Info, StepId, World
end

function M:OnScenarioStagePlayOver(ScenarioInstanceID)
  local Id = tonumber(ScenarioInstanceID)
  local AppliedId = tonumber(self.AppliedStageScenarioId)
  if nil == AppliedId or nil == Id or Id ~= AppliedId then
    return
  end
  if self.bPlayRequested then
    return
  end
  self:LogConsole(string.format("[DebugScenarioPlay] \230\188\148\229\135\186\231\187\147\230\157\159 id=%s\239\188\140\230\129\162\229\164\141\231\189\174\230\153\175", tostring(Id)))
  self:RestoreScenarioStageSubLevels()
end

function M:BindScenarioStageRestore()
  if self.StageRestoreBindID ~= nil then
    return
  end
  local ScenarioSys = self:GetPlayEnvironmentScenarioSys()
  local Delegate = ScenarioSys and ScenarioSys.MultiCastDelegate_OnScenarioPlayOver
  if nil == Delegate or nil == Delegate.Register then
    return
  end
  self.StageRestoreScenarioSys = ScenarioSys
  self.StageRestoreBindID = Delegate:Register(self, self.OnScenarioStagePlayOver)
end

function M:UnbindScenarioStageRestore()
  local ScenarioSys = self.StageRestoreScenarioSys
  local BindID = self.StageRestoreBindID
  self.StageRestoreBindID = nil
  self.StageRestoreScenarioSys = nil
  if nil ~= BindID and nil ~= ScenarioSys and nil ~= ScenarioSys.MultiCastDelegate_OnScenarioPlayOver then
    ScenarioSys.MultiCastDelegate_OnScenarioPlayOver:UnRegister(BindID)
  end
end

function M:ApplyScenarioStageSubLevels(Entry)
  self:RestoreScenarioStageSubLevels()
  self.AppliedStageEntryKey = nil
  local Key = self:GetStageEntryKey(Entry)
  local Manager = self:GetStageLevelStreamingManager()
  if nil == Manager or nil == Manager.OnTaskPersistentCreate then
    self:LogConsole("[DebugScenarioPlay] \231\189\174\230\153\175\232\183\179\232\191\135\239\188\154LevelStreamingManager \228\184\141\229\143\175\231\148\168")
    return
  end
  local OkCollect, List, Info, StepId, World = pcall(self.CollectStageSubLevelControls, self, Entry)
  if not OkCollect or type(List) ~= "table" then
    self:LogConsole(string.format("[DebugScenarioPlay] \231\189\174\230\153\175\230\159\165\232\175\162\229\164\177\232\180\165 %s", FormatEntryLog(Entry)))
    return
  end
  local OkClosed = pcall(self.AppendClosedScopeSubLevels, self, List, Info, World)
  if not OkClosed then
    self:LogConsole(string.format("[DebugScenarioPlay] \229\176\129\233\151\173LI\229\133\156\229\186\149\229\164\177\232\180\165 %s", FormatEntryLog(Entry)))
  end
  if 0 == #List then
    self:LogConsole(string.format("[DebugScenarioPlay] \231\189\174\230\153\175\239\188\154step=%s world=%s \230\151\160\229\173\144\229\133\179\229\141\161\230\142\167\229\136\182 %s", tostring(StepId), tostring(World), FormatEntryLog(Entry)))
    self.AppliedStageEntryKey = Key
    return
  end
  local Applied = {}
  local CurrentWorld = self.GetCurrentWorldId and self:GetCurrentWorldId() or nil
  for i = 1, #List do
    local Item = List[i]
    local ItemWorld = StageToWorldId(Item.Data and Item.Data.MapID)
    if nil ~= CurrentWorld and nil ~= ItemWorld and ItemWorld ~= CurrentWorld then
      self:LogConsole(string.format("[DebugScenarioPlay] \231\189\174\230\153\175\232\183\179\232\191\135 sublevel=%d\239\188\136\229\189\147\229\137\141\228\184\150\231\149\140 %s != \231\155\174\230\160\135 %s\239\188\137", Item.SubLevelID, tostring(CurrentWorld), tostring(ItemWorld)))
    else
      Item.WasLoaded = self:IsStageSubLevelLoaded(Item.SubLevelID)
      local Ok = pcall(Manager.OnTaskPersistentCreate, Manager, Item.Data)
      self:LogConsole(string.format("[DebugScenarioPlay] \231\189\174\230\153\175\229\186\148\231\148\168 %s sublevel=%d step=%s~%s playStep=%s wasLoaded=%s ok=%s%s", Item.bLoad and "load" or "unload", Item.SubLevelID, tostring(Item.StartStep), tostring(Item.EndStep), tostring(StepId), tostring(Item.WasLoaded), tostring(Ok), Item.bClosedScope and "\239\188\136\229\176\129\233\151\173LI\230\140\137\228\189\141\231\189\174\239\188\137" or ""))
      if Ok then
        Applied[#Applied + 1] = Item
      end
    end
  end
  self.AppliedStageSubLevels = Applied
  self.AppliedStageEntryKey = Key
  self.AppliedStageScenarioId = tonumber(Entry and Entry.Id)
  self:BindScenarioStageRestore()
end

function M:RestoreScenarioStageSubLevels()
  local List = self.AppliedStageSubLevels
  self.AppliedStageSubLevels = nil
  self.AppliedStageEntryKey = nil
  self.AppliedStageScenarioId = nil
  self:UnbindScenarioStageRestore()
  if nil == List then
    return
  end
  local Manager = self:GetStageLevelStreamingManager()
  if nil == Manager or nil == Manager.OnTaskPersistentDestroy then
    return
  end
  for i = #List, 1, -1 do
    local Item = List[i]
    local ItemWorld = StageToWorldId(Item.Data and Item.Data.MapID)
    local CurrentWorld = self.GetCurrentWorldId and self:GetCurrentWorldId() or nil
    if nil ~= CurrentWorld and nil ~= ItemWorld and ItemWorld ~= CurrentWorld then
      self:LogConsole(string.format("[DebugScenarioPlay] \231\189\174\230\153\175\230\148\190\229\188\131\230\129\162\229\164\141 sublevel=%d\239\188\136\228\184\150\231\149\140\229\183\178\229\136\135\232\181\176\239\188\137", Item.SubLevelID))
    elseif Item.bHold then
      self:LogConsole(string.format("[DebugScenarioPlay] \231\189\174\230\153\175\228\191\157\230\140\129 sublevel=%d\239\188\136HoldOnEnd\239\188\137", Item.SubLevelID))
    else
      local bNeedRestore
      if Item.bLoad then
        bNeedRestore = Item.WasLoaded ~= true
      else
        bNeedRestore = Item.WasLoaded == true
      end
      if bNeedRestore then
        local Ok = pcall(Manager.OnTaskPersistentDestroy, Manager, Item.Data, false)
        self:LogConsole(string.format("[DebugScenarioPlay] \231\189\174\230\153\175\230\129\162\229\164\141 sublevel=%d %s ok=%s", Item.SubLevelID, Item.bLoad and "unload" or "load", tostring(Ok)))
      end
    end
  end
end

return M
