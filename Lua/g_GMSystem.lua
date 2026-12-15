local CPPUtil = require("Util.CPPUtil")
local State = require("Module.CommonSubModule.SubModule_Balatro.Logics.lc_B_ScorePlayer").State
local GMSystem = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")
local MAX_RECENT_NUM = 20
local MAX_PARAM_LENGTH = 20
local POI_TASK_REGION_EVENT_SUPPRESSION_GM_SOURCE_ID = "GM_POITaskRegionEventSuppression"
local GM_INSTANCE_FILTER_TASK_TYPE = 99
local GM_INSTANCE_FILTER_INDEX = 99
local PLAYER_DEATH_ATTACK_INFO_BGID_NET_INDEX = 304
local PLAYER_DEATH_BE_HIT_ATTACK_INFO_BGID_NET_INDEX = 306
local PLAYER_DEATH_KNOCKUP_ATTACK_INFO_BGID_NET_INDEX = 307
local GM_REDUCE_HP_ATTACK_INFO_BGID_NET_INDEX = 5014
local GachaCeremonyGMMode = {
  FollowConfig = 0,
  Video = 1,
  Scenario = 2
}
local SubMenu = {System = 1, Component = 2}
local PVRecordEPList = {
  "EP_IN_BATTLE_LOOK_INPUT",
  "EP_IN_BATTLE_STRAFE_LOOK_INPUT",
  "EP_EXPLORE_LOOK_INPUT",
  "EP_EXPLORE_STRAFE_LOOK_INPUT",
  "EP_ROLE_DYNAMIC_LOOK_INPUT",
  "EP_VEHICLE_EXPLORE_LOOK_INPUT",
  "EP_VEHICLE_EXPLORE_STRAFE_LOOK_INPUT",
  "EP_VEHICLE_EXPLORE_FLY_LOOK_INPUT",
  "EP_IN_BATTLE_FOCUS",
  "EP_IN_BATTLE_STRAFE_FOCUS",
  "EP_EXPLORE_FOCUS",
  "EP_VEHICLE_EXPLORE_FOCUS",
  "EP_IN_BATTLE_SMART_LOCK",
  "EP_IN_BATTLE_SOFT_LOCK",
  "EP_IN_BATTLE_HARD_LOCK"
}
local PVRecordModeCheckBoxKey = "TogglePVRecordMode"
local CoaxialTestGMText = {
  Enable2Plus2 = "\231\188\150\233\152\159\230\181\139\232\175\149 2+2",
  EnableNM = "\231\188\150\233\152\159\230\181\139\232\175\149 n+m",
  NMBackstage = {
    [1] = "n+m 1\229\143\183\228\189\141\229\144\142\229\143\176\230\148\175\230\143\180",
    [2] = "n+m 2\229\143\183\228\189\141\229\144\142\229\143\176\230\148\175\230\143\180",
    [3] = "n+m 3\229\143\183\228\189\141\229\144\142\229\143\176\230\148\175\230\143\180",
    [4] = "n+m 4\229\143\183\228\189\141\229\144\142\229\143\176\230\148\175\230\143\180"
  }
}
local LockDebugCVars = {
  ["sp.Lock.Debug.HeatMap"] = true,
  ["sp.Lock.Debug.SearchVisual"] = true,
  ["sp.Lock.Debug.TargetInfo"] = true,
  ["sp.Lock.Debug.StateMachine"] = true,
  ["sp.Lock.Debug.Input"] = true
}

local function GetGMController()
  local moduleManager = _SP.ModuleManager
  local currentModule = moduleManager and moduleManager.CurrentModule
  local subModules = currentModule and currentModule.SubModules
  local gmSubModule = subModules and subModules.GMSubModule
  local viewModel = gmSubModule and gmSubModule:GetViewModel()
  return viewModel and viewModel:GetWidgetLuaObject("UMG_Common_GMUI")
end

local function GetCurrentModule()
  return _SP.ModuleManager and _SP.ModuleManager.CurrentModule
end

local function GetClueBoardNewSubModule()
  local CurrentModule = GetCurrentModule()
  return CurrentModule and CurrentModule.SubModules and CurrentModule.SubModules.ClueBoardNew or nil
end

local function GetTaskInfoSystem()
  local CurrentModule = GetCurrentModule()
  local GameTaskSystem = CurrentModule and CurrentModule.SubModules and CurrentModule.SubModules.GameTaskSystem
  return GameTaskSystem and GameTaskSystem.SubSystems and GameTaskSystem.SubSystems.TaskInfoSystem
end

local function GetInstanceFilterSystem()
  local CurrentModule = GetCurrentModule()
  local InstanceSystemModule = CurrentModule and CurrentModule.SubModules and CurrentModule.SubModules.InstanceSystemModule
  return InstanceSystemModule and InstanceSystemModule.SubSystems and InstanceSystemModule.SubSystems.FilterSystem
end

local function GetTaskNavSystemPOI()
  local CurrentModule = GetCurrentModule()
  local TaskNavModule = CurrentModule and CurrentModule.SubModules and CurrentModule.SubModules.TaskNavModule
  return TaskNavModule and TaskNavModule.SubSystems and TaskNavModule.SubSystems.TaskNavSystem_POI
end

local function FindInstanceFilterRow(ColumnName, InstanceID)
  local DataManager = _SP.DataManager
  local TableType = DataManager.DBConfig.TableType.C_InstanceFilters
  local InstanceFiltersTable = DataManager:GetTable(TableType)
  if nil == InstanceFiltersTable then
    _SP.Logger.LogWarn("GMSystem:FindInstanceFilterRow C_InstanceFilters is nil")
    return nil, nil
  end
  local TargetID = math.floor(tonumber(InstanceID) or 0)
  for TemplateID, Row in pairs(InstanceFiltersTable) do
    local IDs = Row and Row[ColumnName]
    if nil ~= IDs then
      for Index = 1, #IDs do
        if math.floor(tonumber(IDs[Index]) or 0) == TargetID then
          return math.floor(tonumber(TemplateID) or 0), Row
        end
      end
    end
  end
  return nil, nil
end

local function TeleportToVector(Vector)
  if nil == Vector or nil == Vector.x or nil == Vector.y or nil == Vector.z then
    return false
  end
  local TransmitModule = _SP.ModuleManager.CurrentModule:GetSubModule("TransmitSystem")
  if nil == TransmitModule then
    _SP.Logger.LogWarn("[GM] GMSystem:TeleportToVector, TransmitSystem module is nil")
    return false
  end
  local TeleportPosition = _SP.BaseType.FVector:new(Vector.x, Vector.y, Vector.z)
  local Transform = _SP.TypeConversion.NewTransform(TeleportPosition, _SP.BaseType.FRotator:new(0, 0, 0))
  TransmitModule:TransmitByTransform(Transform)
  return true
end

local function FindTaskPersistentRowByInstanceID(TaskInfoSystem, InstanceID, ExpectedSystemType)
  if nil == TaskInfoSystem or nil == TaskInfoSystem.TaskPersistentData then
    return nil, nil, nil, nil
  end
  local TargetInstanceID = math.floor(tonumber(InstanceID) or 0)
  local TaskID, TaskType, Index = TaskInfoSystem:ParseInstanceID(TargetInstanceID)
  local TaskRowsByID = TaskInfoSystem.TaskPersistentData[TaskType]
  local TaskRows = TaskRowsByID and TaskRowsByID[TaskID]
  if nil == TaskRows then
    return nil, nil, nil, nil
  end
  for _, Row in pairs(TaskRows) do
    if math.floor(tonumber(Row.Index) or -1) == Index and (nil == ExpectedSystemType or Row.SystemType == ExpectedSystemType) then
      return Row, TaskID, TaskType, Index
    end
  end
  return nil, nil, nil, nil
end

local function EnsureTaskAtStep(TaskInfoSystem, TaskType, TaskID, StepID)
  if nil == TaskInfoSystem or nil == StepID then
    return nil
  end
  local TaskObject = TaskInfoSystem:GetTargetTaskLuaObject(TaskType, TaskID)
  if nil == TaskObject then
    local TaskInfo = {
      task_id = TaskID,
      current_step = {step_id = StepID},
      is_activated = true
    }
    local Success, Result = pcall(TaskInfoSystem.StartCreateTask, TaskInfoSystem, TaskType, TaskInfo, true)
    if not Success or true ~= Result then
      _SP.Logger.LogWarn("GMSystem:EnsureTaskAtStep StartCreateTask failed TaskType=%s TaskID=%s StepID=%s Error=%s", tostring(TaskType), tostring(TaskID), tostring(StepID), tostring(Result))
      return nil
    end
    TaskObject = TaskInfoSystem:GetTargetTaskLuaObject(TaskType, TaskID)
  end
  if nil == TaskObject then
    return nil
  end
  if TaskObject.CurrentStepID ~= StepID then
    TaskObject:SetCurrentStepID(StepID)
  end
  return TaskObject
end

local function GetInstanceFilterImpl()
  local FilterSystem = GetInstanceFilterSystem()
  if nil == FilterSystem or nil == FilterSystem.Impls then
    return nil
  end
  local InstanceFilterSystemType = _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.InstanceFilter
  for _, Impl in pairs(FilterSystem.Impls) do
    if Impl.SystemType == InstanceFilterSystemType then
      return Impl
    end
  end
  return FilterSystem.Impls[1]
end

local function GetSplineActorLocation(NPCFlowManager, SplineID, bFallbackToSplineTransform)
  local NativeNPCFlowManager = NPCFlowManager and NPCFlowManager:GetNPCFlowManager()
  if nil == NativeNPCFlowManager then
    return nil
  end
  local bReady, Location = NativeNPCFlowManager:GetSplineActorLocation(SplineID, true == bFallbackToSplineTransform)
  if true == bReady and nil ~= Location then
    return _SP.TypeConversion.toLuaVector(Location)
  end
  return nil
end

local function ToggleLockDebugCVar(self, Param2)
  local cmdInfo = Param2 and Param2.cmdInfo
  local defaultParams = cmdInfo and cmdInfo.DefaultParams
  local cvarName = defaultParams and defaultParams[1]
  if type(cvarName) ~= "string" or not LockDebugCVars[cvarName] then
    _SP.Logger.LogWarn("GMSystem:ToggleLockDebugCVar invalid CVar name")
    return
  end
  local bEnable = not UE.UKismetSystemLibrary.GetConsoleVariableBoolValue(cvarName)
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), cvarName .. (bEnable and " 1" or " 0"))
  local entryText = cmdInfo.Text
  if type(entryText) ~= "string" or "" == entryText then
    return
  end
  self.gmDebugConfig = self.gmDebugConfig or {}
  self.gmDebugConfig[entryText] = bEnable
  local controller = GetGMController()
  if controller then
    controller.debugConfig = controller.debugConfig or {}
    controller.debugConfig[entryText] = bEnable
    controller:RefreshMenuEntry()
    controller:RefreshRecentCommands()
  end
end

function GMSystem:OnInitialize()
  self.profileName = "g_GMSystem"
  self.currentCheckBoxValue = {}
  self.bPauseGameWhenAppDeactive = true
  self._GachaCeremonyModeOverride = GachaCeremonyGMMode.FollowConfig
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_Global(self, self.OnCoreTick)
  local fileTable = _SP.FileLoaderHelper.LoadJsonFile("GM/RecentGMCommandList.json", "GMSystem", _SP.PathUtil.DirectoryType.Saved) or {}
  local bRecentCommandListChanged = false
  for index = #fileTable, 1, -1 do
    local recentCommand = fileTable[index]
    local cmdInfo = type(recentCommand) == "table" and recentCommand[1]
    if type(cmdInfo) == "table" and cmdInfo.Text == "USPLockTargetSystem" and cmdInfo.ExecuteFunc == "SetEnableDebug" then
      table.remove(fileTable, index)
      bRecentCommandListChanged = true
    end
  end
  if bRecentCommandListChanged then
    _SP.FileLoaderHelper.SaveJsonFile("GM/RecentGMCommandList.json", fileTable, _SP.PathUtil.DirectoryType.Saved)
  end
  local GMConfigLoadingStartTime = os.time()
  self.remappingTable = _SP.FileLoaderHelper.LoadJsonFile("GM/RemappingMenu.Json", "GMSystem", _SP.PathUtil.DirectoryType.Saved)
  self.gmDebugConfig = _SP.FileLoaderHelper.LoadJsonFile("GM/DebugConfig.json", "GMSystem", _SP.PathUtil.DirectoryType.Saved) or {}
  self.gmDebugConfig["\228\188\164\229\174\179\229\189\149\229\136\182"] = false
  self:CoaxialTest_InitRuntimeConfig()
  self.gmDebugSave = _SP.FileLoaderHelper.LoadJsonFile("GM/GMDebugSave.json", "GMSystem", _SP.PathUtil.DirectoryType.Saved)
  self.gmFavorites = _SP.FileLoaderHelper.LoadJsonFile("GM/Favorites.json", "GMSystem", _SP.PathUtil.DirectoryType.Saved)
  if not self.gmFavorites then
    self.gmFavorites = {
      Menu = {},
      SubMenu = {},
      MenuEntry = {},
      DebugMainTab = {}
    }
  end
  self.gmFavorites.Menu = self.gmFavorites.Menu or {}
  self.gmFavorites.SubMenu = self.gmFavorites.SubMenu or {}
  self.gmFavorites.MenuEntry = self.gmFavorites.MenuEntry or {}
  self.gmFavorites.DebugMainTab = self.gmFavorites.DebugMainTab or {}
  local GMConfigLoadingEndTime = os.time()
  if GMConfigLoadingEndTime - GMConfigLoadingStartTime > 5 then
    _SP.Logger.LogWarn("Loading ReMappingMenu.Json file takes too much time, over 5 seconds. Please contact Chen Yiyun for more info.")
  end
  self.recentCommandList = fileTable
  self.debugPanelTick = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.SlomoDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.bGMPanelOpened = false
  self.GCManager = UE.USPGCManager.Get(_SP.GetWorld())
  self.GCStepValue = 100
  self.StartGCStep = false
  self.IsHideDebugText = false
  self.BWPDebugTimePeriodSwitchState = {
    Enable = false,
    IntervalSeconds = 0,
    ElapsedSeconds = 0,
    PeriodDataIndex = 0,
    LastSystem = nil
  }
  self.Handler = ""
  self.FeiShuTokenText = ""
  self.FeiShuUserIdText = ""
end

function GMSystem:OnUnInitialize()
  self:_StopOpenTruthReviewTick()
  self:BWP_Debug_DisableTimePeriodSwitchInternal(false)
  self:CharacterTeam_ClearRestoreFightStateAfterTeamChange()
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick_Global(self.CoreTickHandle)
  self.CoreTickHandle = nil
end

function GMSystem:OnCoreTick(DeltaTime)
  if self.MemReportTimer ~= nil then
    self.MemReportTimer:TickEvent(DeltaTime)
  end
  if nil ~= GMSystem.DebugTable and #GMSystem.DebugTable > 0 then
    self.debugPanelTick:Broadcast()
  end
  if self.StartGCStep == true then
    local isStepGCFinish = collectgarbage("step", self.GCStepValue)
    if isStepGCFinish then
      self.StartGCStep = false
    end
  end
  self:BWP_Debug_TimePeriodSwitchTick(DeltaTime)
  self:CharacterTeam_TickRestoreFightStateAfterTeamChange(DeltaTime)
  self:DrawLines(DeltaTime)
end

function GMSystem:GetTable(TableName)
  return _SP.DataManager:GetTable(TableName)
end

function GMSystem:CompareTable(t1, t2)
  if #t1 == #t2 then
    for i = 1, #t1 do
      if t1[i] ~= t2[i] then
        return false
      end
    end
  end
  return true
end

function GMSystem:AddRecentCommand(commandInfo, GMType, params)
  local bFindInRecent = false
  for i, v in pairs(self.recentCommandList) do
    if v[1].ExecuteFunc == commandInfo.ExecuteFunc and v[3] and v[3][1] and v[3][1] == params[1] and self:CompareTable(v[3], params) == true then
      table.remove(self.recentCommandList, i)
      table.insert(self.recentCommandList, 1, v)
      bFindInRecent = true
      break
    end
  end
  if not bFindInRecent then
    if #self.recentCommandList >= MAX_RECENT_NUM then
      table.remove(self.recentCommandList, MAX_RECENT_NUM)
    end
    if #params > MAX_PARAM_LENGTH then
      _SP.Logger.LogWarn("GMSystem:AddRecentCommand Param1 or Param1[1] is too long")
      return
    end
    table.insert(self.recentCommandList, 1, {
      commandInfo,
      GMType,
      params
    })
  end
  _SP.FileLoaderHelper.SaveJsonFile("GM/RecentGMCommandList.json", self.recentCommandList, _SP.PathUtil.DirectoryType.Saved)
end

function GMSystem:GetRecentCommandList()
  return self.recentCommandList
end

function GMSystem:GetRecentCommand(index)
  return self.recentCommandList[index]
end

function GMSystem:CoaxialTest_InitRuntimeConfig()
  self.CoaxialTest_2Plus2Enabled = self.gmDebugConfig[CoaxialTestGMText.Enable2Plus2] == true
  self.CoaxialTest_NMEnabled = true == self.gmDebugConfig[CoaxialTestGMText.EnableNM]
  if self.CoaxialTest_2Plus2Enabled and self.CoaxialTest_NMEnabled then
    self.CoaxialTest_NMEnabled = false
    self.gmDebugConfig[CoaxialTestGMText.EnableNM] = false
    _SP.FileLoaderHelper.SaveJsonFile("GM/DebugConfig.json", self.gmDebugConfig, _SP.PathUtil.DirectoryType.Saved)
  end
  self.CoaxialTest_NMBackstageOnly = {}
  self.currentCheckBoxValue[CoaxialTestGMText.Enable2Plus2] = self.CoaxialTest_2Plus2Enabled
  self.currentCheckBoxValue[CoaxialTestGMText.EnableNM] = self.CoaxialTest_NMEnabled
  for Slot = 1, 4 do
    local bBackstageOnly = true == self.gmDebugConfig[CoaxialTestGMText.NMBackstage[Slot]]
    self.CoaxialTest_NMBackstageOnly[Slot] = bBackstageOnly
    self.currentCheckBoxValue[CoaxialTestGMText.NMBackstage[Slot]] = bBackstageOnly
  end
end

function GMSystem:CoaxialTest_GetCheckBoxTargetValue(Param2)
  local Text = Param2 and Param2.cmdInfo and Param2.cmdInfo.Text
  if Text and self.gmDebugConfig and self.gmDebugConfig[Text] ~= nil then
    return self.gmDebugConfig[Text] == true
  end
  local CurrentValue = Text and self.currentCheckBoxValue and self.currentCheckBoxValue[Text]
  if nil ~= CurrentValue then
    return not CurrentValue
  end
  return not Param2 or true ~= Param2.CheckBoxSaveValue
end

function GMSystem:CoaxialTest_SetCheckBoxConfig(Text, bValue)
  if not Text then
    return
  end
  self.gmDebugConfig = self.gmDebugConfig or {}
  self.currentCheckBoxValue = self.currentCheckBoxValue or {}
  self.gmDebugConfig[Text] = true == bValue
  self.currentCheckBoxValue[Text] = true == bValue
  local Controller = GetGMController()
  if Controller then
    Controller.debugConfig = Controller.debugConfig or {}
    Controller.debugConfig[Text] = true == bValue
    Controller:RefreshMenuEntry()
    Controller:RefreshRecentCommands()
  end
  _SP.FileLoaderHelper.SaveJsonFile("GM/DebugConfig.json", self.gmDebugConfig, _SP.PathUtil.DirectoryType.Saved)
end

function GMSystem:CoaxialTest_GetRoleManagerSystem()
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local RoleManagerModule = CurrentModule and CurrentModule.SubModules and CurrentModule.SubModules.RoleManager
  local CharacterOperatorSystem = RoleManagerModule and RoleManagerModule.SubSystems and RoleManagerModule.SubSystems.CharacterOperatorSystem
  return CharacterOperatorSystem and CharacterOperatorSystem.RoleManager
end

function GMSystem:CoaxialTest_SyncNMRoleModesToRoleManager(RoleManager)
  RoleManager = RoleManager or self:CoaxialTest_GetRoleManagerSystem()
  if not RoleManager then
    return
  end
  self.CoaxialTest_NMBackstageOnly = self.CoaxialTest_NMBackstageOnly or {}
  for Slot = 1, 4 do
    RoleManager:CoaxialTest_SetNMRoleMode(Slot - 1, self.CoaxialTest_NMBackstageOnly[Slot] == true)
  end
end

function GMSystem:CoaxialTest_IsNMRoleBackstageOnly(Slot)
  return self.CoaxialTest_NMBackstageOnly and self.CoaxialTest_NMBackstageOnly[Slot] == true
end

function GMSystem:CoaxialTest_Enable2Plus2(Param1, Param2)
  local bEnable = self:CoaxialTest_GetCheckBoxTargetValue(Param2)
  self.CoaxialTest_2Plus2Enabled = bEnable
  self:CoaxialTest_SetCheckBoxConfig(CoaxialTestGMText.Enable2Plus2, bEnable)
  if bEnable then
    self.CoaxialTest_NMEnabled = false
    self:CoaxialTest_SetCheckBoxConfig(CoaxialTestGMText.EnableNM, false)
  end
end

function GMSystem:CoaxialTest_EnableNM(Param1, Param2)
  local bEnable = self:CoaxialTest_GetCheckBoxTargetValue(Param2)
  self.CoaxialTest_NMEnabled = bEnable
  self:CoaxialTest_SetCheckBoxConfig(CoaxialTestGMText.EnableNM, bEnable)
  if bEnable then
    self.CoaxialTest_2Plus2Enabled = false
    self:CoaxialTest_SetCheckBoxConfig(CoaxialTestGMText.Enable2Plus2, false)
  end
  self:CoaxialTest_SyncNMRoleModesToRoleManager()
end

function GMSystem:CoaxialTest_SetNMBackstageBySlot(Slot, bBackstageOnly)
  self.CoaxialTest_NMBackstageOnly = self.CoaxialTest_NMBackstageOnly or {}
  self.CoaxialTest_NMBackstageOnly[Slot] = true == bBackstageOnly
  self:CoaxialTest_SetCheckBoxConfig(CoaxialTestGMText.NMBackstage[Slot], true == bBackstageOnly)
  local RoleManager = self:CoaxialTest_GetRoleManagerSystem()
  if RoleManager then
    RoleManager:CoaxialTest_SetNMRoleMode(Slot - 1, true == bBackstageOnly)
  end
end

function GMSystem:CoaxialTest_SetNMBackstage1(Param1, Param2)
  self:CoaxialTest_SetNMBackstageBySlot(1, self:CoaxialTest_GetCheckBoxTargetValue(Param2))
end

function GMSystem:CoaxialTest_SetNMBackstage2(Param1, Param2)
  self:CoaxialTest_SetNMBackstageBySlot(2, self:CoaxialTest_GetCheckBoxTargetValue(Param2))
end

function GMSystem:CoaxialTest_SetNMBackstage3(Param1, Param2)
  self:CoaxialTest_SetNMBackstageBySlot(3, self:CoaxialTest_GetCheckBoxTargetValue(Param2))
end

function GMSystem:CoaxialTest_SetNMBackstage4(Param1, Param2)
  self:CoaxialTest_SetNMBackstageBySlot(4, self:CoaxialTest_GetCheckBoxTargetValue(Param2))
end

function GMSystem:SetPVRecordEPDebugIgnore(bEnable)
  for _, EPName in ipairs(PVRecordEPList) do
    if _SP.CameraDebuggerSystem then
      _SP.CameraDebuggerSystem:EnableEPDebugIgnoreByName(bEnable, EPName)
    else
      _SP.Logger.LogWarn(string.format("GMSystem:TogglePVRecordMode CameraDebuggerSystem is nil, skip EnableEPDebugIgnoreByName(%s, %s)", tostring(bEnable), EPName))
    end
  end
end

function GMSystem:TogglePVRecordMode(Param1, Param2)
  local bCurrent = self.currentCheckBoxValue[PVRecordModeCheckBoxKey] == true
  local bEnable = not bCurrent
  if nil ~= Param2 and nil ~= Param2.CheckBoxSaveValue then
    bEnable = not Param2.CheckBoxSaveValue
  end
  if bEnable == bCurrent then
    return
  end
  self.currentCheckBoxValue[PVRecordModeCheckBoxKey] = bEnable
  if nil ~= Param2 and nil ~= Param2.cmdInfo and nil ~= Param2.cmdInfo.Text and nil ~= self.gmDebugConfig then
    self.gmDebugConfig[Param2.cmdInfo.Text] = bEnable
  end
  if bEnable then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.DroneView.Open")
    self:SetPVRecordEPDebugIgnore(true)
  else
    self:SetPVRecordEPDebugIgnore(false)
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.DroneView.Close")
  end
end

function GMSystem:ToggleWantedPosterRoguePortal(Param1, Param2)
  local bCurrent = self.currentCheckBoxValue.ToggleWantedPosterRoguePortal == true
  local bEnable = not bCurrent
  if nil ~= Param2 and nil ~= Param2.CheckBoxSaveValue then
    bEnable = not Param2.CheckBoxSaveValue
  end
  self.currentCheckBoxValue.ToggleWantedPosterRoguePortal = bEnable
end

function GMSystem:IsWantedPosterRoguePortalEnabled()
  return self.currentCheckBoxValue.ToggleWantedPosterRoguePortal == true
end

function GMSystem:SwitchLockDebugHeatMap(Param1, Param2)
  local cmdInfo = Param2 and Param2.cmdInfo
  local defaultParams = cmdInfo and cmdInfo.DefaultParams
  local cvarName = defaultParams and defaultParams[1]
  if type(cvarName) ~= "string" or not LockDebugCVars[cvarName] then
    _SP.Logger.LogWarn("GMSystem:SwitchLockDebugHeatMap invalid CVar name")
    return
  end
  local HeatMapModeNames = {
    "Off",
    "Linear",
    "Quantile"
  }
  local curVal = UE.UKismetSystemLibrary.GetConsoleVariableIntValue(cvarName)
  local nextVal = (curVal + 1) % 3
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), cvarName .. " " .. tostring(nextVal))
  _SP.Logger.Log(string.format("Lock Debug HeatMap: %s (%d)", HeatMapModeNames[nextVal + 1], nextVal))
end

function GMSystem:ToggleLockDebugSearchVisual(Param1, Param2)
  ToggleLockDebugCVar(self, Param2)
end

function GMSystem:ToggleLockDebugTargetInfo(Param1, Param2)
  ToggleLockDebugCVar(self, Param2)
end

function GMSystem:ToggleLockDebugStateMachine(Param1, Param2)
  ToggleLockDebugCVar(self, Param2)
end

function GMSystem:ToggleLockDebugInput(Param1, Param2)
  ToggleLockDebugCVar(self, Param2)
end

function GMSystem:GM_Lockpicking_ToggleDebugScreenInput(Param1, Param2)
  local bCurrent = self.currentCheckBoxValue.GM_Lockpicking_ToggleDebugScreenInput == true
  local bEnable = not bCurrent
  if nil ~= Param2 and nil ~= Param2.CheckBoxSaveValue then
    bEnable = not Param2.CheckBoxSaveValue
  end
  self.currentCheckBoxValue.GM_Lockpicking_ToggleDebugScreenInput = bEnable
end

function GMSystem:IsLockpickingDebugScreenInputEnabled()
  return self.currentCheckBoxValue.GM_Lockpicking_ToggleDebugScreenInput == true
end

function GMSystem:GM_Lockpicking_ToggleDebugScreenGameplayState(Param1, Param2)
  local bCurrent = self.currentCheckBoxValue.GM_Lockpicking_ToggleDebugScreenGameplayState == true
  local bEnable = not bCurrent
  if nil ~= Param2 and nil ~= Param2.CheckBoxSaveValue then
    bEnable = not Param2.CheckBoxSaveValue
  end
  self.currentCheckBoxValue.GM_Lockpicking_ToggleDebugScreenGameplayState = bEnable
  local LockPickingGameplayModule = _SP.ModuleManager.CurrentModule:GetSubModule("LockpickingGameplay")
  if LockPickingGameplayModule then
    LockPickingGameplayModule:SetEnableDebug(bEnable)
  end
end

function GMSystem:IsLockpickingDebugScreenGameplayStateEnabled()
  return self.currentCheckBoxValue.GM_Lockpicking_ToggleDebugScreenGameplayState == true
end

function GMSystem:GM_Lockpicking_ToggleDebugScreenUISession(Param1, Param2)
  local bCurrent = self.currentCheckBoxValue.GM_Lockpicking_ToggleDebugScreenUISession == true
  local bEnable = not bCurrent
  if nil ~= Param2 and nil ~= Param2.CheckBoxSaveValue then
    bEnable = not Param2.CheckBoxSaveValue
  end
  self.currentCheckBoxValue.GM_Lockpicking_ToggleDebugScreenUISession = bEnable
end

function GMSystem:IsLockpickingDebugScreenUISessionEnabled()
  return self.currentCheckBoxValue.GM_Lockpicking_ToggleDebugScreenUISession == true
end

function GMSystem:GM_Lockpicking_Open(Param1)
  local LockInstanceID = tonumber(Param1 and Param1[1])
  if nil == LockInstanceID or LockInstanceID <= 0 or LockInstanceID ~= math.floor(LockInstanceID) then
    _SP.Logger.LogWarn("GMSystem:GM_Lockpicking_Open invalid LockInstanceID: %s", tostring(Param1 and Param1[1]))
    return
  end
  local ModuleManager = _SP.ModuleManager
  local CurrentModule = ModuleManager and ModuleManager.CurrentModule
  local SubModules = CurrentModule and CurrentModule.SubModules
  local LockpickingCommon = SubModules and SubModules.LockpickingCommon
  if nil == LockpickingCommon then
    _SP.Logger.LogWarn("GMSystem:GM_Lockpicking_Open LockpickingCommon is unavailable")
    return
  end
  local SwitcherHandle = LockpickingCommon:OpenLockpicking({LockInstanceID = LockInstanceID})
  if nil == SwitcherHandle then
    _SP.Logger.LogWarn("GMSystem:GM_Lockpicking_Open failed to switch LockpickingUI group")
  end
  return SwitcherHandle
end

function GMSystem:GM_Lockpicking_SetMaxRotationSpeedPC(Param1)
  local Speed = tonumber(Param1 and Param1[1])
  if nil == Speed or Speed <= 0 then
    _SP.Logger.LogWarn("GMSystem:GM_Lockpicking_SetMaxRotationSpeedPC invalid Speed: %s", tostring(Param1 and Param1[1]))
    return
  end
  local LockPickingGameplayModule = _SP.ModuleManager.CurrentModule:GetSubModule("LockpickingGameplay")
  if nil == LockPickingGameplayModule then
    _SP.Logger.LogWarn("GMSystem:GM_Lockpicking_SetMaxRotationSpeedPC LockpickingGameplayModule is unavailable")
    return
  end
  LockPickingGameplayModule:SetLockpickMaxRotationSpeedPC(Speed)
end

function GMSystem:GM_Lockpicking_SetMaxRotationSpeedMobile(Param1)
  local Speed = tonumber(Param1 and Param1[1])
  if nil == Speed or Speed <= 0 then
    _SP.Logger.LogWarn("GMSystem:GM_Lockpicking_SetMaxRotationSpeedMobile invalid Speed: %s", tostring(Param1 and Param1[1]))
    return
  end
  local LockPickingGameplayModule = _SP.ModuleManager.CurrentModule:GetSubModule("LockpickingGameplay")
  if nil == LockPickingGameplayModule then
    _SP.Logger.LogWarn("GMSystem:GM_Lockpicking_SetMaxRotationSpeedMobile LockpickingGameplayModule is unavailable")
    return
  end
  LockPickingGameplayModule:SetLockpickMaxRotationSpeedMobile(Speed)
end

function GMSystem:GM_Lockpicking_SetMaxRotationSpeedController(Param1)
  local Speed = tonumber(Param1 and Param1[1])
  if nil == Speed or Speed <= 0 then
    _SP.Logger.LogWarn("GMSystem:GM_Lockpicking_SetMaxRotationSpeedController invalid Speed: %s", tostring(Param1 and Param1[1]))
    return
  end
  local LockPickingGameplayModule = _SP.ModuleManager.CurrentModule:GetSubModule("LockpickingGameplay")
  if nil == LockPickingGameplayModule then
    _SP.Logger.LogWarn("GMSystem:GM_Lockpicking_SetMaxRotationSpeedController LockpickingGameplayModule is unavailable")
    return
  end
  LockPickingGameplayModule:SetLockpickMaxRotationSpeedController(Speed)
end

function GMSystem:GM_Lockpicking_SetLockViberateMaxAngle(Param1)
  local Angle = tonumber(Param1 and Param1[1])
  if nil == Angle or Angle < 0 then
    _SP.Logger.LogWarn("GMSystem:GM_Lockpicking_SetLockViberateMaxAngle invalid Angle: %s", tostring(Param1 and Param1[1]))
    return
  end
  local LockPickingGameplayModule = _SP.ModuleManager.CurrentModule:GetSubModule("LockpickingGameplay")
  if nil == LockPickingGameplayModule then
    _SP.Logger.LogWarn("GMSystem:GM_Lockpicking_SetLockViberateMaxAngle LockpickingGameplayModule is unavailable")
    return
  end
  LockPickingGameplayModule:SetLockViberateMaxAngle(Angle)
end

function GMSystem:GM_Lockpicking_SetLockViberateFrequency(Param1)
  local Frequency = tonumber(Param1 and Param1[1])
  if nil == Frequency or Frequency < 0 then
    _SP.Logger.LogWarn("GMSystem:GM_Lockpicking_SetLockViberateFrequency invalid Frequency: %s", tostring(Param1 and Param1[1]))
    return
  end
  local LockPickingGameplayModule = _SP.ModuleManager.CurrentModule:GetSubModule("LockpickingGameplay")
  if nil == LockPickingGameplayModule then
    _SP.Logger.LogWarn("GMSystem:GM_Lockpicking_SetLockViberateFrequency LockpickingGameplayModule is unavailable")
    return
  end
  LockPickingGameplayModule:SetLockViberateFrequency(Frequency)
end

function GMSystem:GM_Lockpicking_SetLockpickViberateMaxAngle(Param1)
  local Angle = tonumber(Param1 and Param1[1])
  if nil == Angle or Angle < 0 then
    _SP.Logger.LogWarn("GMSystem:GM_Lockpicking_SetLockpickViberateMaxAngle invalid Angle: %s", tostring(Param1 and Param1[1]))
    return
  end
  local LockPickingGameplayModule = _SP.ModuleManager.CurrentModule:GetSubModule("LockpickingGameplay")
  if nil == LockPickingGameplayModule then
    _SP.Logger.LogWarn("GMSystem:GM_Lockpicking_SetLockpickViberateMaxAngle LockpickingGameplayModule is unavailable")
    return
  end
  LockPickingGameplayModule:SetLockpickViberateMaxAngle(Angle)
end

function GMSystem:GM_Lockpicking_SetLockpickViberateFrequency(Param1)
  local Frequency = tonumber(Param1 and Param1[1])
  if nil == Frequency or Frequency < 0 then
    _SP.Logger.LogWarn("GMSystem:GM_Lockpicking_SetLockpickViberateFrequency invalid Frequency: %s", tostring(Param1 and Param1[1]))
    return
  end
  local LockPickingGameplayModule = _SP.ModuleManager.CurrentModule:GetSubModule("LockpickingGameplay")
  if nil == LockPickingGameplayModule then
    _SP.Logger.LogWarn("GMSystem:GM_Lockpicking_SetLockpickViberateFrequency LockpickingGameplayModule is unavailable")
    return
  end
  LockPickingGameplayModule:SetLockpickViberateFrequency(Frequency)
end

function GMSystem:ClearAllDebug()
  _SP.ModuleManager.CurrentModule.SubModules.GMSubModule:ClearAllDebug()
end

function GMSystem:ClearHistory()
  self.recentCommandList = {}
  _SP.FileLoaderHelper.SaveJsonFile("GM/RecentGMCommandList.json", self.recentCommandList, _SP.PathUtil.DirectoryType.Saved)
  _SP.ModuleManager.CurrentModule.SubModules.GMSubModule:ClearHistory()
end

function GMSystem:HideGMButton()
  _SP.ModuleManager.CurrentModule.SubModules.GMSubModule:HideGMButton()
end

function GMSystem:ShowGMButton()
  _SP.ModuleManager.CurrentModule.SubModules.GMSubModule:ShowGMButton()
end

function GMSystem:HideDebugText()
  _SP.GMSystem.IsHideDebugText = true
  _SP.ModuleManager.CurrentModule.SubModules.GMSubModule:HideDebugText()
end

function GMSystem:ShowDebugText()
  _SP.GMSystem.IsHideDebugText = false
  _SP.ModuleManager.CurrentModule.SubModules.GMSubModule:ShowDebugText()
end

function GMSystem:HideBottomPlayerInfo()
  _SP.UIManager:SetBottomPlayerInfoWidgetVisibility(false)
end

function GMSystem:ShowBottomPlayerInfo()
  _SP.UIManager:SetBottomPlayerInfoWidgetVisibility(true)
end

function GMSystem:OpenLogFile()
  local enableControll = _SP.CPPUtil.GetIniInfo("GMDebug.ini", "GMPanel", "EnableLogControl") == "True"
  if enableControll then
    UE.ULogVerbosityExt.Get():SetBlockSavedLogFile(false)
  end
end

function GMSystem:CloseLogFile()
  local enableControll = _SP.CPPUtil.GetIniInfo("GMDebug.ini", "GMPanel", "EnableLogControl") == "True"
  if enableControll then
    UE.ULogVerbosityExt.Get():SetBlockSavedLogFile(true)
  end
end

local StructComponentTypeNameMap = {
  FSPSCommandPoolComponent = "SPSCommandPoolComponent",
  FSPSReactor = "SPSReactor",
  FSPSAttributeComponentBase = "SPSAttributeComponentBase",
  FSPSWeaponComponent = "SPSWeaponComponent",
  FSPSSpecialStateComponent = "SPSSpecialStateComponent",
  FSPSDodgeComponent = "SPSDodgeComponent"
}

function GMSystem:SetEnableDebug(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if SubMenu.System == Param2.SubMenuID then
    local DebugTargetType = UE[Text]
    if DebugTargetType and DebugTargetType.StaticClass then
      local System = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(DebugTargetType.StaticClass())
      if System then
        if CurrentValue then
          System:SetDebugEnable(false)
          self.currentCheckBoxValue[Text] = false
          return
        else
          System:SetDebugEnable(true)
          self.currentCheckBoxValue[Text] = true
          return
        end
      end
    end
  elseif SubMenu.Component == Param2.SubMenuID then
    local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
    if nil == RoleManager then
      _SP.Logger.LogWarn(string.format("GMSystem:SetEnableDebug RoleManager is nil"))
      return
    end
    local CurrentCharacter = RoleManager:Ca_GetCurrentCharacter()
    if nil == CurrentCharacter then
      _SP.Logger.LogWarn(string.format("GMSystem:SetEnableDebug CurrentCharacter is nil"))
      return
    end
    local Component
    local StructComponentTypeName = StructComponentTypeNameMap[Text]
    if nil == StructComponentTypeName and string.sub(Text, 1, 4) == "FSPS" then
      StructComponentTypeName = string.sub(Text, 2)
    end
    if StructComponentTypeName then
      local Bridge = CurrentCharacter:GetComponentByClass(UE.USPStructComponentBridge)
      if Bridge then
        local NewValue = not CurrentValue
        Bridge:SetDebugEnable(StructComponentTypeName, NewValue)
        self.currentCheckBoxValue[Text] = NewValue
        return
      end
    else
      local DebugTargetType = UE[Text]
      if DebugTargetType and DebugTargetType.StaticClass then
        Component = CurrentCharacter:GetSPComponentByClass(DebugTargetType.StaticClass())
      end
    end
    if Component then
      if CurrentValue then
        Component:SetDebugEnable(false)
        self.currentCheckBoxValue[Text] = false
        return
      else
        Component:SetDebugEnable(true)
        self.currentCheckBoxValue[Text] = true
        return
      end
    end
  end
end

function GMSystem:SetTargetManagerDebugEnable(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text]
  if nil == CurrentValue then
    CurrentValue = Param2.CheckBoxSaveValue
  end
  local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if nil == GameSystemManager then
    _SP.Logger.LogWarn("GMSystem:SetTargetManagerDebugEnable GameSystemManager is nil")
    return
  end
  local RoleManager = GameSystemManager:GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManager then
    _SP.Logger.LogWarn("GMSystem:SetTargetManagerDebugEnable RoleManager is nil")
    return
  end
  local CurrentCharacter = RoleManager:Ca_GetCurrentCharacter()
  if nil == CurrentCharacter then
    _SP.Logger.LogWarn("GMSystem:SetTargetManagerDebugEnable CurrentCharacter is nil")
    return
  end
  local Bridge = CurrentCharacter:GetComponentByClass(UE.USPStructComponentBridge)
  if nil == Bridge then
    _SP.Logger.LogWarn("GMSystem:SetTargetManagerDebugEnable StructComponentBridge is nil")
    return
  end
  local NewValue = not CurrentValue
  Bridge:K2_SetTargetManagerDebugEnable(NewValue)
  self.currentCheckBoxValue[Text] = NewValue
end

function GMSystem:CloseLuaErrorPanel(Param1, Param2)
  if Param2.CheckBoxSaveValue == true then
    _SP.UIManager.bDisableErrorPanel = false
  else
    _SP.UIManager.bDisableErrorPanel = true
  end
end

function GMSystem:SetUIManagerDebug(Param1, Param2)
  if Param2.CheckBoxSaveValue == true then
    _SP.UIManager.bShowScreenSizeDebug = false
  else
    _SP.UIManager.bShowScreenSizeDebug = true
  end
end

function GMSystem:DoLua(Param1)
  local f = load(Param1[1])
  f()
end

function GMSystem:DebugShowMouseCursorState(Param1, Param2)
  if Param2.CheckBoxSaveValue == true then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.DumpMouseCursorShowState 0")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.DumpMouseCursorShowState 1")
  end
end

function GMSystem:DebugShowGameplaySensitivity(Param1, Param2)
  if Param2.CheckBoxSaveValue == true then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.DumpGameplaySensitivity 0")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.DumpGameplaySensitivity 1")
  end
end

function GMSystem:EnableGamepadSimulateTouch(Param1, Param2)
  if Param2.CheckBoxSaveValue == true then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.DebugGamepadStickSimula 0")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.DebugGamepadStickSimula 1")
  end
end

function GMSystem:DebugEnhancedInput(Param1, Param2)
  if Param2.CheckBoxSaveValue == true then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "ShowDebug Reset")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "ShowDebug EnhancedInput 1")
  end
end

function GMSystem:DebugSPInputDisplay(Param1, Param2)
  if Param2.CheckBoxSaveValue == true then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "ShowDebug Reset")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "ShowDebug SPInput")
  end
end

function GMSystem:DebugDrawTargetAimAssistPoints(Param1, Param2)
  if Param2.CheckBoxSaveValue == true then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "a.DebugDrawAimPoints 0")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "a.DebugDrawAimPoints 1")
  end
end

function GMSystem:DebugCameraViewInputAssist(Param1, Param2)
  if Param2.CheckBoxSaveValue == true then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.DebugInputAssistCameraView 0")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.DebugInputAssistCameraView 1")
  end
end

function GMSystem:DebugAimAssistOutFight(Param1, Param2)
  if Param2.CheckBoxSaveValue == true then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.DebugAimAssistOutFight 0")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.DebugAimAssistOutFight 1")
  end
end

function GMSystem:DebugAimAssistInFight(Param1, Param2)
  if Param2.CheckBoxSaveValue == true then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "a.AimAssistProDebug 0")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "a.AimAssistProDebug 1")
  end
end

function GMSystem:DebugAimLag(Param1, Param2)
  if Param2.CheckBoxSaveValue == true then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "a.AimLagDebug 0")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "a.AimLagDebug 1")
  end
end

function GMSystem:DebugBulletMagnetism(Param1, Param2)
  if Param2.CheckBoxSaveValue == true then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "a.BulletMagnetism 0")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "a.BulletMagnetism 1")
  end
end

function GMSystem:EnableSPMouseSmooth(Param1, Param2)
  if Param2.CheckBoxSaveValue == true then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.MouseSmoothEnable 0")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.MouseSmoothEnable 1")
  end
end

function GMSystem:DebugPostureMonitorAudioAction(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.USilverUtility.SetDebuggerInt32("SP.PostureMonitor.AudioAction", 0)
  else
    UE.USilverUtility.SetDebuggerInt32("SP.PostureMonitor.AudioAction", 1)
  end
end

function GMSystem:SetEnableDebug_LuaModule(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  local TargetSubModule = _SP.ModuleManager.CurrentModule:GetSubModule(Text)
  if nil ~= TargetSubModule then
    TargetSubModule:SetEnableDebug(not CurrentValue)
    self.currentCheckBoxValue[Text] = not CurrentValue
  end
end

function GMSystem:ToggleDebug_AreaCheck()
  local Mod = _SP.ModuleManager.CurrentModule:GetSubModule("AreaControl")
  Mod:SetEnableDebug(not Mod.bEnableDebug)
end

function GMSystem:GM_AreaControl_BlockInstance(Param1)
  local InstanceID = math.floor(tonumber(Param1 and Param1[1]) or 0)
  if InstanceID <= 0 then
    _SP.Logger.LogWarn("GMSystem:GM_AreaControl_BlockInstance invalid InstanceID: " .. tostring(Param1 and Param1[1]))
    return
  end
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local AreaControlModule = CurrentModule and CurrentModule:GetSubModule("AreaControl")
  local AreaControlSystem = AreaControlModule and AreaControlModule:GetSubModuleSystem("AreaControl")
  if not AreaControlSystem then
    _SP.Logger.LogWarn("GMSystem:GM_AreaControl_BlockInstance AreaControl system is unavailable, InstanceID: " .. tostring(InstanceID))
    return
  end
  if type(AreaControlSystem.DebugBlockAreaInstance) ~= "function" then
    _SP.Logger.LogWarn("GMSystem:GM_AreaControl_BlockInstance debug API is unavailable, InstanceID: " .. tostring(InstanceID))
    return
  end
  AreaControlSystem:DebugBlockAreaInstance(InstanceID)
end

function GMSystem:GM_AreaControl_UnblockInstance(Param1)
  local InstanceID = math.floor(tonumber(Param1 and Param1[1]) or 0)
  if InstanceID <= 0 then
    _SP.Logger.LogWarn("GMSystem:GM_AreaControl_UnblockInstance invalid InstanceID: " .. tostring(Param1 and Param1[1]))
    return
  end
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local AreaControlModule = CurrentModule and CurrentModule:GetSubModule("AreaControl")
  local AreaControlSystem = AreaControlModule and AreaControlModule:GetSubModuleSystem("AreaControl")
  if not AreaControlSystem then
    _SP.Logger.LogWarn("GMSystem:GM_AreaControl_UnblockInstance AreaControl system is unavailable, InstanceID: " .. tostring(InstanceID))
    return
  end
  if type(AreaControlSystem.DebugUnblockAreaInstance) ~= "function" then
    _SP.Logger.LogWarn("GMSystem:GM_AreaControl_UnblockInstance debug API is unavailable, InstanceID: " .. tostring(InstanceID))
    return
  end
  AreaControlSystem:DebugUnblockAreaInstance(InstanceID)
end

function GMSystem:SetEnableDebug_LuaModule_FromSave(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = Param2.CheckBoxSaveValue
  local TargetSubModule = _SP.ModuleManager.CurrentModule:GetSubModule(Text)
  if nil ~= TargetSubModule then
    TargetSubModule:SetEnableDebug(not CurrentValue)
    self.currentCheckBoxValue[Text] = not CurrentValue
  end
end

function GMSystem:Debug_EnableSpecialStateLog_Temp()
  local MonsterManageSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPMonsterManageSystem.StaticClass())
  if nil == MonsterManageSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:MonsterManageSystem is nil"))
    return
  end
  MonsterManageSystem:K2_Debug_EnableSpecialStateLog()
end

function GMSystem:DebugDrawHeightFieldComp(Param1, Param2)
  local CurrentValue = 0
  if Param2.CheckBoxSaveValue == true then
    CurrentValue = 0
  else
    CurrentValue = 1
  end
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "HeightfieldReadback.DebugDraw " .. CurrentValue)
end

function GMSystem:Slomo(Param1, Param2)
  if not Param1 or not Param1[1] then
    _SP.Logger.LogWarn("GMSystem:Slomo Param1 or Param1[1] is nil")
    return
  end
  local time = tonumber(Param1[1])
  if time and time > 0 then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "Slomo " .. time)
    self.SlomoDelegate:Broadcast(time)
  end
end

function GMSystem:IgnoreGenderAndRoleName(Param1, Param2)
  local main_module = _SP.ModuleManager and _SP.ModuleManager.CurrentModule or nil
  if nil == main_module then
    _SP.Logger.LogWarn("GMSystem:IgnoreGenderAndRoleName: Current main module not found !")
    return
  end
  local create_role_module = main_module:GetSubModule("CreateRole")
  if nil == create_role_module or not create_role_module:IsDuringCreateRoleFlow() then
    _SP.Logger.LogWithGFrameNumber("GMSystem:IgnoreGenderAndRoleName: Currently not in create role flow")
    return
  end
  local first_role_name = not _SP.SPUtil.IsNullOrEmpty(Param1[1]) and Param1[1] or nil
  if nil ~= first_role_name then
    local result, tips, log = create_role_module:LocalCheckName(first_role_name)
    if not result then
      if not _SP.SPUtil.IsNullOrEmpty(tips) then
        local popup_module = main_module:GetSubModule("Popup")
        if nil ~= popup_module then
          popup_module:GetSubModuleSystem("PopupSystem"):ShowToastWidget(tips)
        end
      end
      _SP.Logger.LogWarn("GMSystem:IgnoreGenderAndRoleName: Invalid first role name: " .. log)
      return
    end
  end
  local second_role_name = not _SP.SPUtil.IsNullOrEmpty(Param1[2]) and Param1[2] or nil
  if nil ~= second_role_name then
    local result, tips, log = create_role_module:LocalCheckName(second_role_name)
    if not result then
      if not _SP.SPUtil.IsNullOrEmpty(tips) then
        local popup_module = main_module:GetSubModule("Popup")
        if nil ~= popup_module then
          popup_module:GetSubModuleSystem("PopupSystem"):ShowToastWidget(tips)
        end
      end
      _SP.Logger.LogWarn("GMSystem:IgnoreGenderAndRoleName: Invalid second role name: " .. log)
      return
    end
  end
  local gender = tonumber(Param1[3])
  if nil ~= gender and gender ~= _SP.MsgEnum.EnmGender.ENM_GENDER_MALE and gender ~= _SP.MsgEnum.EnmGender.ENM_GENDER_FEMALE then
    _SP.Logger.LogWarn("GMSystem:IgnoreGenderAndRoleName: Invalid gender %s", tostring(gender))
    return
  end
  if gender == _SP.MsgEnum.EnmGender.ENM_GENDER_MALE then
    create_role_module.SubSystems.Data:SkipCreateRoleFlow(gender, second_role_name, first_role_name)
  else
    create_role_module.SubSystems.Data:SkipCreateRoleFlow(gender, first_role_name, second_role_name)
  end
end

function GMSystem:Slomo20(Param1, Param2)
  self:Slomo({20})
end

function GMSystem:Slomo1(Param1, Param2)
  self:Slomo({1})
end

function GMSystem:Slomo10Percent(Param1, Param2)
  self:Slomo({0.1})
end

function GMSystem:Slomo50Percent(Param1, Param2)
  self:Slomo({0.5})
end

function GMSystem:Slomo80Percent(Param1, Param2)
  self:Slomo({0.8})
end

function GMSystem:ConsoleCommand_SPSwitchCheatMove(Param1, Param2)
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SPSwitchCheatMove")
end

function GMSystem:ConsoleCommand_AdaptiveDifficultyToggleSystem(_, Param2)
  local cmdInfo = Param2 and Param2.cmdInfo
  if not cmdInfo or not cmdInfo.IsCheckBox then
    _SP.Logger.LogWarn("ConsoleCommand_AdaptiveDifficultyToggleSystem only supports checkbox toggle")
    return
  end
  local Text = cmdInfo.Text or "ConsoleCommand_AdaptiveDifficultyToggleSystem"
  local CurrentValue = self.currentCheckBoxValue[Text]
  if nil == CurrentValue then
    CurrentValue = Param2.CheckBoxSaveValue or false
  end
  local bSystemEnabled = not CurrentValue
  self.currentCheckBoxValue[Text] = bSystemEnabled
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AdaptiveDifficultySystem.ToggleSystem " .. (bSystemEnabled and "1" or "0"))
end

function GMSystem:ConsoleCommand_AdaptiveDifficultyChange(_, Param2)
  local cmdInfo = Param2 and Param2.cmdInfo
  if not cmdInfo or not cmdInfo.IsCheckBox then
    _SP.Logger.LogWarn("ConsoleCommand_AdaptiveDifficultyChange only supports checkbox toggle")
    return
  end
  local Text = cmdInfo.Text or "ConsoleCommand_AdaptiveDifficultyChange"
  local CurrentValue = self.currentCheckBoxValue[Text]
  if nil == CurrentValue then
    CurrentValue = Param2.CheckBoxSaveValue or false
  end
  local bSimplifiedMode = not CurrentValue
  self.currentCheckBoxValue[Text] = bSimplifiedMode
  local DifficultyLevel = bSimplifiedMode and 2 or 1
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AdaptiveDifficultySystem.ChangeAdaptiveDifficulty " .. tostring(DifficultyLevel))
end

function GMSystem:ApplyAdaptiveDifficultySetting(Text, Param2, ApplyFunc)
  local cmdInfo = Param2 and Param2.cmdInfo
  if not cmdInfo or not cmdInfo.IsCheckBox then
    _SP.Logger.LogWarn("ConsoleCommand_AdaptiveDifficultySetting only supports checkbox toggle")
    return
  end
  local CurrentValue = self.currentCheckBoxValue[Text]
  if nil == CurrentValue then
    CurrentValue = Param2.CheckBoxSaveValue or false
  end
  local bEnabled = not CurrentValue
  self.currentCheckBoxValue[Text] = bEnabled
  local AdaptiveDifficultySystem = _SP.GetSPGameSystem(UE.USPAdaptiveDifficultySystem.StaticClass())
  if nil == AdaptiveDifficultySystem then
    return
  end
  ApplyFunc(AdaptiveDifficultySystem, bEnabled)
end

function GMSystem:ConsoleCommand_AdaptiveDifficultyDefenseAssist(_, Param2)
  self:ApplyAdaptiveDifficultySetting("\232\190\133\229\138\169\229\140\150\232\167\163", Param2, function(System, Enabled)
    System:SetDefenseAssistEnabled(Enabled)
  end)
end

function GMSystem:ConsoleCommand_AdaptiveDifficultyOffensiveAssist(_, Param2)
  self:ApplyAdaptiveDifficultySetting("\232\191\155\230\148\187\232\190\133\229\138\169", Param2, function(System, Enabled)
    System:SetOffensiveAssistEnabled(Enabled)
  end)
end

function GMSystem:ConsoleCommand_AdaptiveDifficultyExecute(_, Param2)
  self:ApplyAdaptiveDifficultySetting("\232\135\170\229\138\168\233\135\138\230\148\190\229\164\132\229\134\179", Param2, function(System, Enabled)
    System:SetOffensiveAssistExecuteEnabled(Enabled)
  end)
end

function GMSystem:ConsoleCommand_AdaptiveDifficultyUltimate(_, Param2)
  self:ApplyAdaptiveDifficultySetting("\232\135\170\229\138\168\233\135\138\230\148\190\229\164\167\230\139\155", Param2, function(System, Enabled)
    System:SetOffensiveAssistUltimateEnabled(Enabled)
  end)
end

function GMSystem:ConsoleCommand_AdaptiveDifficultySwitchCharacter(_, Param2)
  self:ApplyAdaptiveDifficultySetting("\232\135\170\229\138\168\233\135\138\230\148\190\229\136\135\228\186\186", Param2, function(System, Enabled)
    System:SetOffensiveAssistSwitchCharacterEnabled(Enabled)
  end)
end

function GMSystem:ConsoleCommand_AdaptiveDifficultyFakeUpgradeData(Param1, Param2)
  local Command = "SP.AdaptiveDifficultySystem.FakeDifficultyUpgradeData"
  local Args = {}
  for i = 1, 3 do
    if Param1 and Param1[i] and "" ~= Param1[i] then
      Args[#Args + 1] = tostring(Param1[i])
    end
  end
  if #Args > 0 then
    Command = Command .. " " .. table.concat(Args, " ")
  end
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), Command)
end

function GMSystem:ConsoleCommand_AdaptiveDifficultySilenceSuggest(Param1, Param2)
  if not (Param1 and Param1[1]) or "" == Param1[1] then
    _SP.Logger.LogWarn("ConsoleCommand_AdaptiveDifficultySilenceSuggest need 1=silence or 0=restore")
    return
  end
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AdaptiveDifficultySystem.SilenceAdaptiveDifficultySuggest " .. tostring(Param1[1]))
end

function GMSystem:ChangeCheatMoveSpeed(Param1, Param2)
  if not Param1 or not Param1[1] then
    _SP.Logger.LogWarn("ChangeCheatMoveSpeed Param1 or Param1[1] is nil")
    return
  end
  local CheatMoveSpeed = tonumber(Param1[1])
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.CheatMove.CheatMoveSpeed " .. CheatMoveSpeed)
end

function GMSystem:SendServerGM(Param1, Param2)
  if not Param1 or not Param1[1] then
    _SP.Logger.LogWarn("GMSystem:ServerGM Param1 or Param1[1] is nil")
    return
  end
  local req = {
    cmd = Param1[1]
  }
end

function GMSystem:SkipToAshley(Param1, Param2)
  local req = {
    cmd = "skiptoashley"
  }
end

function GMSystem:SkipToWorld(Param1, Param2)
  local req = {
    cmd = "skiptoworld"
  }
end

function GMSystem:BackToStartUp(...)
  _SP.SceneManager:BackToStartUp()
end

function GMSystem:ForceReconnect()
  return _SP.NetWork:ForceReconnect()
end

function GMSystem:SendServerGM_AddCharacter(Param1, Param2)
  if not Param1 or not Param1[1] then
    _SP.Logger.LogWarn("GMSystem:SendServerGM_AddCharacter characterId is nil")
    return
  end
  local characterId = tonumber(Param1[1])
  local req = {
    cmd = "character add " .. tostring(characterId)
  }
end

function GMSystem:SetEnableCharacterServer(Param1, Param2)
  local PlayerDetailDataModule = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule
  if nil == PlayerDetailDataModule then
    return
  end
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    PlayerDetailDataModule.SubSystems.CharacterData.UseServer = false
    self.currentCheckBoxValue[Text] = false
    return
  else
    PlayerDetailDataModule.SubSystems.CharacterData.UseServer = true
    self.currentCheckBoxValue[Text] = true
    return
  end
end

function GMSystem:PrintCharacterList(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.CharacterData:GM_PrintCharacterList()
end

function GMSystem:PrintCharacterInfo(Param1, Param2)
  local id = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.CharacterData:GM_PrintCharacterInfo(id)
end

function GMSystem:PrintCharacterLevelUpInfo(Param1, Param2)
  local id = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.CharacterData:GM_PrintLevelUpInfo(id)
end

function GMSystem:CharacterLevelUp(Param1, Param2)
  local id = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.CharacterData:GM_LevelUp(id)
end

function GMSystem:PrintCharacterBreakUpInfo(Param1, Param2)
  local id = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.CharacterData:GM_PrintBreakUpInfo(id)
end

function GMSystem:CharacterBreakUp(Param1, Param2)
  local id = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.CharacterData:GM_BreakUp(id)
end

function GMSystem:PrintBattleSuggest(Param1, Param2)
  _SP.Logger.Log("[BattleSuggest] ===>PrintBattleSuggest")
  _SP.Logger.Log("[BattleSuggest] ModuleType=\229\133\187\230\136\144\230\168\161\229\157\151\231\177\187\229\158\139, 1=\232\167\146\232\137\178\231\173\137\231\186\167, 2=\230\173\166\229\153\168, 3=\232\163\133\229\164\135, 4=\230\138\128\232\131\189, 5=\232\130\137\233\184\189\229\164\169\232\181\139")
  _SP.Logger.Log("[BattleSuggest] Completion=\229\174\158\233\153\133\229\133\187\230\136\144\229\174\140\230\136\144\229\186\166\239\188\140\228\184\135\229\136\134\230\175\148")
  _SP.Logger.Log("[BattleSuggest] DisplayCompletion=\230\152\190\231\164\186\229\133\187\230\136\144\229\174\140\230\136\144\229\186\166\239\188\140\228\184\135\229\136\134\230\175\148")
  local BattleSuggest = _SP.ModuleManager.CurrentModule.SubModules.BattleSuggest
  if BattleSuggest then
    BattleSuggest:GetBattleSuggestResult()
  end
  _SP.Logger.Log("[BattleSuggest] ===>PrintBattleSuggest end")
end

function GMSystem:NPC_ReSpawnMonsters(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.NPCMonster.SubSystems.NPCMonsterManager:ReSpawnMonsters()
end

function GMSystem:RandomANPCToDodge(Param1, Param2)
  local dir = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.NPCFlow.SubSystems.NPCFlowManager:RandomANPCToDodge(dir)
end

function GMSystem:RandomANPCToCrush(Param1, Param2)
  local dir = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.NPCFlow.SubSystems.NPCFlowManager:RandomANPCToCrush(dir)
end

function GMSystem:NPC_ShowNPCFlowInfo(Param1, Param2)
  _SP.Logger.Log("===>NPCFlowInfo:", _SP.ModuleManager.CurrentModule.SubModules.NPCFlow.SubSystems.NPCFlowManager:GetNPCFlowCurrentRunningData())
end

function GMSystem:SwitchBagTab(Param1, Param2)
  local TabIndex = tonumber(Param1[1]) and tonumber(Param1[1]) or 1
  if not _SP.ModuleManager.CurrentModule.SubModules.BagModule then
    _SP.ModuleManager:StartSwitchSubModuleGroup({"BagShow"}, {
      "CommonUI",
      "CharacterShow"
    }, true)
    return
  end
  local BagShowSystem = _SP.ModuleManager.CurrentModule.SubModules.BagModule.SubSystems.BagShow
  BagShowSystem:SetMainFilterType(TabIndex)
  BagShowSystem:BroadcastRefreshPanel()
end

function GMSystem:PrintAllMotiveData(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.MotiveData:GM_PrintAllMotiveData()
end

function GMSystem:PrintAllCharacterMotiveData(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.MotiveData:GM_PrintAllCharacterMotiveData()
end

function GMSystem:EquipMotive(Param1, Param2)
  local targetCharacterID = tonumber(Param1[1]) and tonumber(Param1[1]) or -1
  local bind_id = tonumber(Param1[2]) and tonumber(Param1[2]) or -1
  if targetCharacterID < 0 then
    targetCharacterID = 1
  end
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.CharacterData:Request_EquipMotive(targetCharacterID, bind_id)
end

function GMSystem:UnEquipMotive(Param1, Param2)
  local targetCharacterID = tonumber(Param1[1]) and tonumber(Param1[1]) or -1
  if targetCharacterID < 0 then
    targetCharacterID = 1
  end
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.CharacterData:Request_UnEquipMotive(targetCharacterID)
end

function GMSystem:MotiveLevelUp(Param1, Param2)
  local motive_unique_id = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.MotiveData:GM_LevelUp(motive_unique_id)
end

function GMSystem:MotiveBreakUp(Param1, Param2)
  local motive_unique_id = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.MotiveData:GM_BreakUp(motive_unique_id)
end

function GMSystem:MotiveRefineUp(Param1, Param2)
  local target_unique_id = tonumber(Param1[1])
  local cost_unique_id_list = {}
  for i = 2, 5 do
    local cost_unique_id = tonumber(Param1[i])
    if nil ~= cost_unique_id then
      cost_unique_id_list[#cost_unique_id_list + 1] = cost_unique_id
    end
  end
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.MotiveData:GM_RefineUp(target_unique_id, cost_unique_id_list)
end

function GMSystem:MotiveLock(Param1, Param2)
  local motive_unique_id = tonumber(Param1[1])
  local lock_state = tonumber(Param1[2])
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.MotiveData:GM_Lock(motive_unique_id, lock_state)
end

function GMSystem:OpenMotivePreviewFrame(Param1, Param2)
  local Args = {}
  local MotiveTableID = tonumber(Param1[1] or "12051002") or 12051002
  Args.PreviewItemID = MotiveTableID
  local MotiveTableData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MotiveTable)
  local MotiveIDList = {}
  for k, v in pairs(MotiveTableData or {}) do
    MotiveIDList[#MotiveIDList + 1] = v.ID
  end
  Args.PreviewItemList = MotiveIDList
  _SP.SystemFunctionController:SwitchMutexGroup("CharacterMotivePreviewUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "CharacterMotivePreviewUI", Args)
end

function GMSystem:MotiveDecompose(Param1, Param2)
  local unique_id_list = {}
  for _, param in pairs(Param1) do
    local motive_unique_id = tonumber(param)
    if nil ~= motive_unique_id then
      unique_id_list[#unique_id_list + 1] = motive_unique_id
    end
  end
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.MotiveData:GM_Decompose(unique_id_list)
end

function GMSystem:MotiveChangeSkin(Param1, Param2)
  local motive_unique_id = tonumber(Param1[1])
  local skin_id = tonumber(Param1[2])
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.MotiveData:GM_ChangeSkin(motive_unique_id, skin_id)
end

function GMSystem:NewCharacter(Param1, Param2)
  local CID = tonumber(Param1[1])
  local CharacterData = {character_id = CID}
  local items = {}
  for i = 2, 3 do
    local item = Param1[i]
    if "" ~= item then
      local itemstr = _SP.SPUtil.split(item, ",")
      local itemId = tonumber(itemstr[1])
      local itemNum = tonumber(itemstr[2])
      local itemData = {item_id = itemId, count = itemNum}
      items[#items + 1] = itemData
    end
  end
  local CharacterData = {newCharacterData = CharacterData, itemData = items}
  _SP.SystemFunctionController:SwitchGroupBySystemLogic("CharacterAcquisitionUI", CharacterData, "CharacterData")
end

function GMSystem:PrintEquipmentData(Param1, Param2)
  local equipment_uid = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.EquipmentData:GM_PrintEquipmentData(equipment_uid)
end

function GMSystem:PrintAllEquipmentData(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.EquipmentData:GM_PrintAllEquipmentData()
end

function GMSystem:PrintCharacterEquipmentData(Param1, Param2)
  local character_inst_id = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.EquipmentData:GM_PrintCharacterEquipmentData(character_inst_id)
end

function GMSystem:WearEquipment(Param1, Param2)
  local equipment_uid = tonumber(Param1[1])
  local character_inst_id = tonumber(Param1[2])
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.EquipmentData:GM_WearEquipment(equipment_uid, character_inst_id)
end

function GMSystem:UnWearEquipment(Param1, Param2)
  local equipment_uid = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.EquipmentData:GM_UnWearEquipment(equipment_uid)
end

function GMSystem:AutoWearEquipment(Param1, Param2)
  local character_inst_id = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.EquipmentData:GM_AutoWearEquipment(character_inst_id)
end

function GMSystem:UnWearAllEquipment(Param1, Param2)
  local character_inst_id = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.EquipmentData:GM_UnWearAllEquipment(character_inst_id)
end

function GMSystem:LockEquipment(Param1, Param2)
  local equipment_uid = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.EquipmentData:GM_LockEquipment(equipment_uid)
end

function GMSystem:UnLockEquipment(Param1, Param2)
  local equipment_uid = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.EquipmentData:GM_UnLockEquipment(equipment_uid)
end

function GMSystem:RefineEquipment(Param1, Param2)
  local equipment_uid = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.EquipmentData:GM_RefineEquipment(equipment_uid)
end

function GMSystem:EnchantEquipment(Param1, Param2)
  local equipment_uid = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.EquipmentData:GM_EnchantEquipment(equipment_uid)
end

function GMSystem:ConfirmEnchant(Param1, Param2)
  local equipment_uid = tonumber(Param1[1])
  local enchant_slot = tonumber(Param1[2])
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.EquipmentData:GM_ConfirmEnchantEquipment(equipment_uid, enchant_slot)
end

local function GM_OutsideAttribute_GetSubModule(sub_module_name)
  local sub_module = _SP.ModuleManager.CurrentModule:GetSubModule(sub_module_name)
  if nil == sub_module then
    _SP.Logger.LogFormat("[OutsideAttribute] Module \"%s\" not found !\r\nCurrent main module: %s", sub_module_name, tostring(_SP.ModuleManager.CurrentModule.MainModulePath))
  end
  return sub_module
end

local function GM_OutsideAttribute_PrintCharacterData(data_source)
  local PlayerDetailDataModule = GM_OutsideAttribute_GetSubModule("PlayerDetailDataModule")
  if nil == PlayerDetailDataModule then
    return
  end
  local character_list = PlayerDetailDataModule:GetSortedCharacterList(data_source)
  for _, character_data in ipairs(character_list) do
    _SP.Logger.LogFormat("[Character] %s", character_data:__tostring())
  end
end

local function GM_OutsideAttribute_EachCharacterInstance(data_source, character_id, each_func, ...)
  local OutsideAttributeModule = GM_OutsideAttribute_GetSubModule("OutsideAttribute")
  if nil == OutsideAttributeModule then
    return
  end
  local PlayerDetailDataModule = GM_OutsideAttribute_GetSubModule("PlayerDetailDataModule")
  if nil == PlayerDetailDataModule then
    return
  end
  local character_data_list = PlayerDetailDataModule:FindCharacterData(data_source, character_id)
  if #character_data_list < 1 then
    _SP.Logger.LogFormat("[OutsideAttribute] No character found by character id = %s", character_id)
    return
  end
  for _, character_data in ipairs(character_data_list) do
    each_func(PlayerDetailDataModule:GetCharacterOutsideAttributeDataMap(character_data.inst_id, character_data.data_source), character_data:__tostring(), ...)
  end
end

local function GM_OutsideAttribute_PrintAttributeDataMap(attribute_data_map, title)
  local attribute_data_list = {}
  for _, attribute_data in pairs(attribute_data_map) do
    attribute_data_list[#attribute_data_list + 1] = attribute_data
  end
  table.sort(attribute_data_list, function(left, right)
    return left.ID < right.ID
  end)
  local section_list = {title}
  for _, attribute_data in ipairs(attribute_data_list) do
    section_list[#section_list + 1] = attribute_data:ToString()
  end
  _SP.Logger.LogFormat("[OutsideAttribute] %s", table.concat(section_list, "\r\n"))
end

local function GM_OutsideAttribute_PrintAttributeDataMap_Verbose(attribute_data_map, title)
  local attribute_data_list = {}
  for _, attribute_data in pairs(attribute_data_map) do
    attribute_data_list[#attribute_data_list + 1] = attribute_data
  end
  table.sort(attribute_data_list, function(left, right)
    return left.ID < right.ID
  end)
  local section_list = {title}
  for _, attribute_data in ipairs(attribute_data_list) do
    section_list[#section_list + 1] = "------------------------------"
    section_list[#section_list + 1] = attribute_data:ToDetailsString()
  end
  _SP.Logger.LogFormat("[OutsideAttribute] %s", table.concat(section_list, "\r\n"))
end

local function GM_OutsideAttribute_PrintAttributeData(attribute_data_map, title, attr_enum)
  local attribute_data = attribute_data_map[attr_enum]
  if nil ~= attribute_data then
    _SP.Logger.LogFormat("[OutsideAttribute] %s\r\n%s", title, attribute_data:ToDetailsString())
  else
    local attr_name = "Unknown"
    for key, value in pairs(_SP.DataManager.DataEnumTypeConfig.Attr_Enum) do
      if attr_enum == value then
        attr_name = key
        break
      end
    end
    _SP.Logger.LogFormat("[OutsideAttribute] %s\r\nAttribute data not found by attr_enum = %s(%s) !", title, attr_name, tostring(attr_enum))
  end
end

function GMSystem:CharacterOutsideAttribute_PrintCharacter(Param1, Param2)
  GM_OutsideAttribute_PrintCharacterData(_SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Server)
end

function GMSystem:CharacterOutsideAttribute_PrintAttribute(Param1, Param2)
  local character_id = tonumber(Param1[1])
  if nil == character_id then
    _SP.Logger.LogFormat("[OutsideAttribute] Param 1 should be character id !")
    return
  end
  local attr_enum = tonumber(Param1[2])
  if nil == attr_enum then
    GM_OutsideAttribute_EachCharacterInstance(_SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Server, character_id, GM_OutsideAttribute_PrintAttributeDataMap)
  else
    GM_OutsideAttribute_EachCharacterInstance(_SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Server, character_id, GM_OutsideAttribute_PrintAttributeData, attr_enum)
  end
end

function GMSystem:CharacterOutsideAttribute_PrintAttribute_Verbose(Param1, Param2)
  local character_id = tonumber(Param1[1])
  if nil == character_id then
    _SP.Logger.LogFormat("[OutsideAttribute] Param 1 should be character id !")
    return
  end
  local attr_enum = tonumber(Param1[2])
  if nil == attr_enum then
    GM_OutsideAttribute_EachCharacterInstance(_SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Server, character_id, GM_OutsideAttribute_PrintAttributeDataMap_Verbose)
  else
    GM_OutsideAttribute_EachCharacterInstance(_SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Server, character_id, GM_OutsideAttribute_PrintAttributeData, attr_enum)
  end
end

function GMSystem:CharacterOutsideAttribute_DisplayList(Param1, Param2)
  local character_id = tonumber(Param1[1])
  if nil == character_id then
    _SP.Logger.LogFormat("[OutsideAttribute] Param 1 should be character id !")
    return
  end
  local display_entry = tonumber(Param1[2]) or _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTotal
  local is_full = tonumber(Param1[3]) or 0
  _SP.SystemFunctionController:SwitchGroupByUserOperation("OutsideAttributeDisplayList", {
    TID = character_id,
    DisplayEntry = display_entry,
    IsFull = is_full
  }, "Character")
end

function GMSystem:PreviewCharacterOutsideAttribute_PrintCharacter(Param1, Param2)
  GM_OutsideAttribute_PrintCharacterData(_SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Preview)
end

function GMSystem:PreviewCharacterOutsideAttribute_PrintAttribute(Param1, Param2)
  local character_id = tonumber(Param1[1])
  if nil == character_id then
    _SP.Logger.LogFormat("[OutsideAttribute] Param 1 should be character id !")
    return
  end
  local attr_enum = tonumber(Param1[2])
  if nil == attr_enum then
    GM_OutsideAttribute_EachCharacterInstance(_SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Preview, character_id, GM_OutsideAttribute_PrintAttributeDataMap)
  else
    GM_OutsideAttribute_EachCharacterInstance(_SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Preview, character_id, GM_OutsideAttribute_PrintAttributeData, attr_enum)
  end
end

function GMSystem:PreviewCharacterOutsideAttribute_PrintAttribute_Verbose(Param1, Param2)
  local character_id = tonumber(Param1[1])
  if nil == character_id then
    _SP.Logger.LogFormat("[OutsideAttribute] Param 1 should be character id !")
    return
  end
  local attr_enum = tonumber(Param1[2])
  if nil == attr_enum then
    GM_OutsideAttribute_EachCharacterInstance(_SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Preview, character_id, GM_OutsideAttribute_PrintAttributeDataMap_Verbose)
  else
    GM_OutsideAttribute_EachCharacterInstance(_SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Preview, character_id, GM_OutsideAttribute_PrintAttributeData, attr_enum)
  end
end

function GMSystem:PreviewCharacterOutsideAttribute_DisplayList(Param1, Param2)
  local character_id = tonumber(Param1[1])
  if nil == character_id then
    _SP.Logger.LogFormat("[OutsideAttribute] Param 1 should be character id !")
    return
  end
  local display_entry = tonumber(Param1[2]) or _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTotal
  local is_full = tonumber(Param1[3]) or 0
  _SP.SystemFunctionController:SwitchGroupByUserOperation("OutsideAttributeDisplayList", {
    TID = character_id,
    DisplayEntry = display_entry,
    IsFull = is_full
  }, "PreviewCharacter")
end

function GMSystem:TempCharacterOutsideAttribute_PrintCharacter(Param1, Param2)
  GM_OutsideAttribute_PrintCharacterData(_SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Trial)
end

function GMSystem:TempCharacterOutsideAttribute_PrintAttribute(Param1, Param2)
  local character_id = tonumber(Param1[1])
  if nil == character_id then
    _SP.Logger.LogFormat("[OutsideAttribute] Param 1 should be character id !")
    return
  end
  local attr_enum = tonumber(Param1[2])
  if nil == attr_enum then
    GM_OutsideAttribute_EachCharacterInstance(_SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Trial, character_id, GM_OutsideAttribute_PrintAttributeDataMap)
  else
    GM_OutsideAttribute_EachCharacterInstance(_SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Trial, character_id, GM_OutsideAttribute_PrintAttributeData, attr_enum)
  end
end

function GMSystem:TempCharacterOutsideAttribute_PrintAttribute_Verbose(Param1, Param2)
  local character_id = tonumber(Param1[1])
  if nil == character_id then
    _SP.Logger.LogFormat("[OutsideAttribute] Param 1 should be character id !")
    return
  end
  local attr_enum = tonumber(Param1[2])
  if nil == attr_enum then
    GM_OutsideAttribute_EachCharacterInstance(_SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Trial, character_id, GM_OutsideAttribute_PrintAttributeDataMap_Verbose)
  else
    GM_OutsideAttribute_EachCharacterInstance(_SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Trial, character_id, GM_OutsideAttribute_PrintAttributeData, attr_enum)
  end
end

function GMSystem:TempCharacterOutsideAttribute_DisplayList(Param1, Param2)
  local character_id = tonumber(Param1[1])
  if nil == character_id then
    _SP.Logger.LogFormat("[OutsideAttribute] Param 1 should be character id !")
    return
  end
  local display_entry = tonumber(Param1[2]) or _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTotal
  local is_full = tonumber(Param1[3]) or 0
  _SP.SystemFunctionController:SwitchGroupByUserOperation("OutsideAttributeDisplayList", {
    TID = character_id,
    DisplayEntry = display_entry,
    IsFull = is_full
  }, "TempCharacter")
end

function GMSystem:SilverCreatureOutsideAttribute_PrintSilverCreature(Param1, Param2)
  local SilverCreatureSystem = GM_OutsideAttribute_GetSubModule("SilverCreatureSystem")
  if nil == SilverCreatureSystem then
    return
  end
  local creature_data_list = SilverCreatureSystem:GetOwnedSilverCreatureList()
  for _, creature_data in ipairs(creature_data_list) do
    _SP.Logger.LogFormat("[SilverCreature] TID: %s, UID: %s, SummonedID: %s, Quality: %s, Level: %s", tostring(creature_data.ID), tostring(creature_data.bind_id), tostring(creature_data.summonedID), tostring(creature_data.quality), tostring(creature_data.level))
  end
end

function GMSystem:SilverCreatureOutsideAttribute_PrintAttribute(Param1, Param2)
  local OutsideAttributeModule = GM_OutsideAttribute_GetSubModule("OutsideAttribute")
  if nil == OutsideAttributeModule then
    return
  end
  local silver_creature_id = tonumber(Param1[1])
  if nil == silver_creature_id then
    _SP.Logger.LogFormat("[OutsideAttribute] Param 1 should be silver creature unique id !")
    return
  end
  local attribute_data_map = OutsideAttributeModule:GetSilverCreatureAttributeDataMap(silver_creature_id)
  if nil == attribute_data_map then
    _SP.Logger.LogFormat("[OutsideAttribute] No silver creature attribute data found by id = %s", silver_creature_id)
    return
  end
  local attr_enum = tonumber(Param1[2])
  if nil == attr_enum then
    GM_OutsideAttribute_PrintAttributeDataMap(attribute_data_map, string.format("SilverCreature(%d)", silver_creature_id))
  else
    GM_OutsideAttribute_PrintAttributeData(attribute_data_map, string.format("SilverCreature(%d)", silver_creature_id), attr_enum)
  end
end

function GMSystem:SilverCreatureOutsideAttribute_PrintAttribute_Verbose(Param1, Param2)
  local OutsideAttributeModule = GM_OutsideAttribute_GetSubModule("OutsideAttribute")
  if nil == OutsideAttributeModule then
    return
  end
  local silver_creature_id = tonumber(Param1[1])
  if nil == silver_creature_id then
    _SP.Logger.LogFormat("[OutsideAttribute] Param 1 should be silver creature unique id !")
    return
  end
  local attribute_data_map = OutsideAttributeModule:GetSilverCreatureAttributeDataMap(silver_creature_id)
  if nil == attribute_data_map then
    _SP.Logger.LogFormat("[OutsideAttribute] No silver creature attribute data found by id = %s", silver_creature_id)
    return
  end
  local attr_enum = tonumber(Param1[2])
  if nil == attr_enum then
    GM_OutsideAttribute_PrintAttributeDataMap_Verbose(attribute_data_map, string.format("SilverCreature(%d)", silver_creature_id))
  else
    GM_OutsideAttribute_PrintAttributeData(attribute_data_map, string.format("SilverCreature(%d)", silver_creature_id), attr_enum)
  end
end

function GMSystem:SilverCreatureOutsideAttribute_DisplayList(Param1, Param2)
  local silver_creature_id = tonumber(Param1[1])
  if nil == silver_creature_id then
    _SP.Logger.LogFormat("[OutsideAttribute] Param 1 should be silver creature unique id !")
    return
  end
  local display_entry = tonumber(Param1[2]) or _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTotal
  local is_full = tonumber(Param1[3]) or 0
  _SP.SystemFunctionController:SwitchGroupByUserOperation("OutsideAttributeDisplayList", {
    UID = silver_creature_id,
    DisplayEntry = display_entry,
    IsFull = is_full
  }, "SilverCreature")
end

function GMSystem:WantedSilverCreatureOutsideAttribute_PrintSilverCreature(Param1, Param2)
  local WantedPosterCreature = GM_OutsideAttribute_GetSubModule("WantedPosterCreature")
  if nil == WantedPosterCreature then
    return
  end
  local creature_data_list = WantedPosterCreature:GetCreatureList()
  for _, creature_data in ipairs(creature_data_list) do
    local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterCreatureTable, creature_data.CreatureID)
    if nil ~= row then
      _SP.Logger.LogFormat("[SilverCreature] TID: %s, UID: %s, SilverCreatureID: %s, Quality: %s, Level: %s", tostring(creature_data.CreatureID), tostring(creature_data.CreatureUniqID), tostring(row.SilverCreatureID), tostring(row.Quality), tostring(WantedPosterCreature:GetLevel(creature_data.CreatureUniqID)))
    else
      _SP.Logger.LogFormat("[SilverCreature] P_WantedPosterCreatureTable row not found by id = %s", creature_data.CreatureID)
    end
  end
end

function GMSystem:WantedSilverCreatureOutsideAttribute_PrintAttribute(Param1, Param2)
  local OutsideAttributeModule = GM_OutsideAttribute_GetSubModule("OutsideAttribute")
  if nil == OutsideAttributeModule then
    return
  end
  local silver_creature_id = tonumber(Param1[1])
  if nil == silver_creature_id then
    _SP.Logger.LogFormat("[OutsideAttribute] Param 1 should be silver creature unique id !")
    return
  end
  local attribute_data_map = OutsideAttributeModule:GetWantedSilverCreatureAttributeDataMap(silver_creature_id)
  if nil == attribute_data_map then
    _SP.Logger.LogFormat("[OutsideAttribute] No silver creature attribute data found by id = %s", silver_creature_id)
    return
  end
  local attr_enum = tonumber(Param1[2])
  if nil == attr_enum then
    GM_OutsideAttribute_PrintAttributeDataMap(attribute_data_map, string.format("SilverCreature(%d)", silver_creature_id))
  else
    GM_OutsideAttribute_PrintAttributeData(attribute_data_map, string.format("SilverCreature(%d)", silver_creature_id), attr_enum)
  end
end

function GMSystem:WantedSilverCreatureOutsideAttribute_PrintAttribute_Verbose(Param1, Param2)
  local OutsideAttributeModule = GM_OutsideAttribute_GetSubModule("OutsideAttribute")
  if nil == OutsideAttributeModule then
    return
  end
  local silver_creature_id = tonumber(Param1[1])
  if nil == silver_creature_id then
    _SP.Logger.LogFormat("[OutsideAttribute] Param 1 should be silver creature unique id !")
    return
  end
  local attribute_data_map = OutsideAttributeModule:GetWantedSilverCreatureAttributeDataMap(silver_creature_id)
  if nil == attribute_data_map then
    _SP.Logger.LogFormat("[OutsideAttribute] No silver creature attribute data found by id = %s", silver_creature_id)
    return
  end
  local attr_enum = tonumber(Param1[2])
  if nil == attr_enum then
    GM_OutsideAttribute_PrintAttributeDataMap_Verbose(attribute_data_map, string.format("SilverCreature(%d)", silver_creature_id))
  else
    GM_OutsideAttribute_PrintAttributeData(attribute_data_map, string.format("SilverCreature(%d)", silver_creature_id), attr_enum)
  end
end

function GMSystem:WantedSilverCreatureOutsideAttribute_DisplayList(Param1, Param2)
  local silver_creature_id = tonumber(Param1[1])
  if nil == silver_creature_id then
    _SP.Logger.LogFormat("[OutsideAttribute] Param 1 should be silver creature unique id !")
    return
  end
  local display_entry = tonumber(Param1[2]) or _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTotal
  local is_full = tonumber(Param1[3]) or 0
  _SP.SystemFunctionController:SwitchGroupByUserOperation("OutsideAttributeDisplayList", {
    UID = silver_creature_id,
    DisplayEntry = display_entry,
    IsFull = is_full
  }, "WantedSilverCreature")
end

function GMSystem:TrackSystem_Debug_EnableTrackDebug(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    _SP.TrackSystem:SetTrackSystemDebugEnabled(false)
    self.currentCheckBoxValue[Text] = false
  else
    _SP.TrackSystem:SetTrackSystemDebugEnabled(true)
    self.currentCheckBoxValue[Text] = true
  end
end

function GMSystem:BattleSystem_Debug_EnableBattleLog(Param1, Param2)
  local AttackSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAttackSystem.StaticClass())
  if nil == AttackSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:AttackSystem is nil"))
    return
  end
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    AttackSystem:SetDebugEnable(false)
    self.currentCheckBoxValue[Text] = false
    return
  else
    AttackSystem:SetDebugEnable(true)
    self.currentCheckBoxValue[Text] = true
    return
  end
end

function GMSystem:BattleSystem_Debug_EnableReplayWrite(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.Replay.Enabled 0")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.Replay.WriteOnEnd 0")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.Replay.FlushInterval 0")
    self.currentCheckBoxValue[Text] = false
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.Replay.Enabled 1")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.Replay.WriteOnEnd 1")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.Replay.FlushInterval 15")
    self.currentCheckBoxValue[Text] = true
  end
end

function GMSystem:BattleSystem_Debug_EnableVerifyReportDebug(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local bEnable = not UE.UKismetSystemLibrary.GetConsoleVariableBoolValue("sp.Report.Debug")
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.Report.Debug " .. (bEnable and "1" or "0"))
  self.currentCheckBoxValue = self.currentCheckBoxValue or {}
  self.gmDebugConfig = self.gmDebugConfig or {}
  self.currentCheckBoxValue[Text] = bEnable
  self.gmDebugConfig[Text] = bEnable
  local Controller = GetGMController()
  if Controller then
    Controller.debugConfig = Controller.debugConfig or {}
    Controller.debugConfig[Text] = bEnable
    Controller:RefreshMenuEntry()
    Controller:RefreshRecentCommands()
  end
end

function GMSystem:BattleSystem_GetQARecorder(Operation)
  local GameInstance = _SP.OwningGameInstance
  if nil == GameInstance or not GameInstance:IsValid() then
    _SP.Logger.LogWarn(string.format("[QADamageGM] Operation=%s Reason=GameInstanceUnavailable", Operation))
    return nil
  end
  local Manager = UE.USPGameSystemManager.Get(GameInstance)
  if nil == Manager or not Manager:IsValid() then
    _SP.Logger.LogWarn(string.format("[QADamageGM] Operation=%s Reason=GameSystemManagerUnavailable", Operation))
    return nil
  end
  local Recorder = Manager:GetGameSystem(UE.USPBattleRecorder.StaticClass())
  if nil == Recorder or not Recorder:IsValid() then
    _SP.Logger.LogWarn(string.format("[QADamageGM] Operation=%s Reason=BattleRecorderUnavailable", Operation))
    return nil
  end
  return Recorder
end

function GMSystem:BattleSystem_UpdateDamageRecordingCheckBox(bEnabled)
  self.currentCheckBoxValue = self.currentCheckBoxValue or {}
  self.gmDebugConfig = self.gmDebugConfig or {}
  self.currentCheckBoxValue["\228\188\164\229\174\179\229\189\149\229\136\182"] = bEnabled
  self.gmDebugConfig["\228\188\164\229\174\179\229\189\149\229\136\182"] = bEnabled
  local Controller = GetGMController()
  if Controller then
    Controller.debugConfig = Controller.debugConfig or {}
    Controller.debugConfig["\228\188\164\229\174\179\229\189\149\229\136\182"] = bEnabled
    Controller:RefreshMenuEntry()
    Controller:RefreshRecentCommands()
  end
end

function GMSystem:BattleSystem_Debug_ToggleDamageRecording(Param1, Param2)
  local Recorder = self:BattleSystem_GetQARecorder("Toggle")
  if nil == Recorder then
    self:BattleSystem_UpdateDamageRecordingCheckBox(false)
    return
  end
  if Recorder:IsDamageRecording() then
    Recorder:StopDamageRecording()
  else
    Recorder:StartDamageRecording()
  end
  local bEnabled = Recorder:IsDamageRecording()
  self:BattleSystem_UpdateDamageRecordingCheckBox(bEnabled)
  _SP.Logger.Log(string.format("[QADamageGM] Operation=Toggle Enabled=%s", tostring(bEnabled)))
end

function GMSystem:BattleSystem_Debug_OpenDamageLogDirectory(Param1, Param2)
  local Recorder = self:BattleSystem_GetQARecorder("OpenDirectory")
  if nil == Recorder then
    return
  end
  Recorder:OpenDamageLogDirectory()
  _SP.Logger.Log("[QADamageGM] Operation=OpenDirectory")
end

function GMSystem:BattleSystem_Debug_EnableTrace(Param1, Param2)
  local AttackSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAttackSystem.StaticClass())
  if nil == AttackSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:AttackSystem is nil"))
    return
  end
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    AttackSystem:SetDrawDebugEnable(false)
    self.currentCheckBoxValue[Text] = false
    return
  else
    AttackSystem:SetDrawDebugEnable(true)
    self.currentCheckBoxValue[Text] = true
    return
  end
end

function GMSystem:BattleSystem_Debug_EnablePreSimulation(Param1, Param2)
  local AttackSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAttackSystem.StaticClass())
  if nil == AttackSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:AttackSystem is nil"))
    return
  end
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    AttackSystem:SetDrawDebugEnable_PreSimulation(false)
    self.currentCheckBoxValue[Text] = false
    return
  else
    AttackSystem:SetDrawDebugEnable_PreSimulation(true)
    self.currentCheckBoxValue[Text] = true
    return
  end
end

function GMSystem:BattleSystem_Debug_EnableAttackEffect(Param1, Param2)
  local AttackSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAttackSystem.StaticClass())
  if nil == AttackSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:AttackSystem is nil"))
    return
  end
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    AttackSystem:SetDrawDebugEnable_AttackEffect(false)
    self.currentCheckBoxValue[Text] = false
    return
  else
    AttackSystem:SetDrawDebugEnable_AttackEffect(true)
    self.currentCheckBoxValue[Text] = true
    return
  end
end

function GMSystem:JumpToScenario(Param1, Param2)
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManager then
    _SP.Logger.LogWarn(string.format("GMSystem:JumpToScenario RoleManager is nil"))
    return
  end
  local ScenarioID = tonumber(Param1[1])
  local ScenarioInstanceConfig = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys:GetScenarioInstanceConfig(ScenarioID)
  if not ScenarioInstanceConfig then
    return
  end
  local ClapperPosLua = ScenarioInstanceConfig.Position
  local Transform = _SP.TypeConversion.NewTransform(_SP.BaseType.FVector:new(ClapperPosLua.x, ClapperPosLua.y, ClapperPosLua.z), _SP.BaseType.FRotator:new(0, 0, 0))
  RoleManager:TeleportCurrentCharacter(Transform, true, UE.ECameraResetMode.ResetAndClearBlend)
end

function GMSystem:MakeScenarioFloor(Param1, Param2)
  local ScenarioID = tonumber(Param1[1])
  local ScenarioInstanceConfig = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys:GetScenarioInstanceConfig(ScenarioID)
  if not ScenarioInstanceConfig then
    return
  end
  local ClapperPosLua = ScenarioInstanceConfig.Position
  local World = _SP.GetWorld()
  local Transform = _SP.TypeConversion.NewTransform(_SP.BaseType.FVector:new(ClapperPosLua.x, ClapperPosLua.y, ClapperPosLua.z), _SP.BaseType.FRotator:new(0, 0, 0))
  local FloorClass = UE.LoadClass("/Game/ArtRes/Scenario/TemplateEditor/Scenario_Floor.Scenario_Floor_C")
  local NewFloor = World:SpawnActor(FloorClass, Transform, UE.ESpawnActorCollisionHandlingMethod.AlwaysSpawn, self, self)
  if nil == NewFloor then
    _SP.Logger.LogWarn("GMSystem:MakeScenarioFloor failed to spawn Floor copy")
    return
  end
  _SP.Logger.Log(string.format("GMSystem:MakeScenarioFloor spawned Floor at (%s, %s, %s) for ScenarioID: %s", tostring(ClapperPosLua.x), tostring(ClapperPosLua.y), tostring(ClapperPosLua.z), tostring(ScenarioID)))
end

function GMSystem:SwitchScenarioScaleLevel(Param1, Param2)
  local ShowLevel = tonumber(Param1[1])
  if ShowLevel then
    _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys:SwitchScenarioScaleLevel(ShowLevel)
  end
end

function GMSystem:ShowDScenarioBubble(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys:GMShowDBubble()
end

function GMSystem:TestScenarioDynamicUI(Param1, Param2)
  local Tester = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioTest/DynamicUITest").New(_SP.ModuleManager.CurrentModule.SubModules.ScenarioModule)
  local WidgetPanelList = {
    {
      WidgetName = "UMG_Scenario_Test",
      WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
      WidgetPath = "/Game/ArtRes/SeqRes/Chapter001/DynamicUI/Widget/UMG_Scenario_Test.UMG_Scenario_Test_C",
      ZOrder = 0,
      LuaFile = "Module/CommonSubModule/SubModule_Scenario/Controller/c_UMG_Scenario_Test",
      bAsyncLoad = false
    },
    {
      WidgetName = "UMG_Scenario_Chapter",
      WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
      WidgetPath = "/Game/ArtRes/SeqRes/Chapter001/DynamicUI/Widget/UMG_Scenario_Chapter.UMG_Scenario_Chapter_C",
      ZOrder = 0,
      LuaFile = "Module/CommonSubModule/SubModule_Scenario/Controller/c_UMG_Scenario_Chapter",
      bAsyncLoad = false
    },
    {
      WidgetName = "UMG_Scenario_QTETest",
      WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
      WidgetPath = "/Game/ArtRes/SeqRes/Chapter001/DynamicUI/Widget/UMG_Scenario_QTETest.UMG_Scenario_QTETest_C",
      ZOrder = 0,
      LuaFile = "Module/CommonSubModule/SubModule_Scenario/Controller/c_UMG_Scenario_QTETest",
      bAsyncLoad = false
    },
    {
      WidgetName = "UMG_Scenario_2DCG",
      WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
      WidgetPath = "/Game/ArtRes/SeqRes/Chapter001/DynamicUI/Widget/UMG_Scenario_2DCG.UMG_Scenario_2DCG_C",
      ZOrder = 0,
      LuaFile = "Module/CommonSubModule/SubModule_Scenario/Controller/c_UMG_Scenario_2DCG",
      bAsyncLoad = false
    },
    {
      WidgetName = "UMG_Scenario_BlackP",
      WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
      WidgetPath = "/Game/ArtRes/SeqRes/Chapter001/DynamicUI/Widget/UMG_Scenario_BlackP.UMG_Scenario_BlackP_C",
      ZOrder = 0,
      LuaFile = "Module/CommonSubModule/SubModule_Scenario/Controller/c_UMG_Scenario_BlackP",
      bAsyncLoad = false
    },
    {
      WidgetName = "UMG_Scenario_WhiteP",
      WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
      WidgetPath = "/Game/ArtRes/SeqRes/Chapter001/DynamicUI/Widget/UMG_Scenario_WhiteP.UMG_Scenario_WhiteP_C",
      ZOrder = 0,
      LuaFile = "Module/CommonSubModule/SubModule_Scenario/Controller/c_UMG_Scenario_WhiteP",
      bAsyncLoad = false
    }
  }
  Tester:LoadUserWidgets(WidgetPanelList)
end

function GMSystem:ControllerPlayScenario(Param1, Param2)
  local ScenarioSys = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys
  local Params = ScenarioSys:GetPlayerParams()
  Params.ScenarioInstanceIDs = {
    tonumber(Param1[1])
  }
  Params.PlayReason = "GMSystem:ControllerPlayScenario"
  ScenarioSys:ControllerPlay(Params)
end

function GMSystem:ControllerPlayScenarioWithPos(Param)
  local ScenarioSys = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys
  local Params = ScenarioSys:GetPlayerParams()
  Params.ScenarioInstanceIDs = {
    tonumber(Param[1])
  }
  Params.OverrideClapperPos = _SP.BaseType.FVector:new(tonumber(Param[2]) or 0, tonumber(Param[3]) or 0, tonumber(Param[4]) or 0)
  Params.PlayReason = "GMSystem:ControllerPlayScenarioWithPos"
  ScenarioSys:ControllerPlay(Params)
end

function GMSystem:PrepareAndPlayScenario(Param1, Param2, Param3)
  local ScenarioSys = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys
  local ScenarioInstanceID = tonumber(Param1[1])
  local TaskType = tonumber(Param2[1]) or 999
  local TaskIdInTaskType = tonumber(Param3[1]) or 9
  if not ScenarioInstanceID then
    return
  end
  self.DelegateHandle_AssetPrepare = ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:Register(self, self.OnScenarioAssetPrepared)
  ScenarioSys:PrepareTaskScenario(TaskType, TaskIdInTaskType, ScenarioInstanceID, true)
end

function GMSystem:OnScenarioAssetPrepared(ScenarioID)
  local ScenarioSys = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys
  ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(self.DelegateHandle_AssetPrepare)
  self.DelegateHandle_AssetPrepare = nil
  local PlayerParams = ScenarioSys:GetPlayerParams()
  PlayerParams.ScenarioInstanceIDs = {ScenarioID}
  PlayerParams.PlayReason = "GMSystem:PrepareAndPlayScenario"
  ScenarioSys:ControllerPlay(PlayerParams)
end

function GMSystem:ControllerPlayScenarioList(Param1, Param2)
  local ScenarioIDs = {}
  local ScenarioSys = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys
  for number in string.gmatch(Param1[1], "%d+") do
    local ScenarioID = tonumber(number)
    table.insert(ScenarioIDs, ScenarioID)
  end
  if #ScenarioIDs > 0 then
    local Params = ScenarioSys:GetPlayerParams()
    Params.ScenarioInstanceIDs = ScenarioIDs
    Params.PlayReason = "GMSystem:ControllerPlayScenarioList"
    ScenarioSys:ControllerPlay(Params)
  end
end

function GMSystem:PlayScenario(Param1, Param2)
  local ScenarioSys = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys
  local PlayParams = ScenarioSys.GetPlayerParams()
  PlayParams.ScenarioInstanceID = tonumber(Param1[1])
  ScenarioSys:PrepareAndPlay(PlayParams)
end

function GMSystem:PlayScenarioList(Param1, Param2)
  local ScenarioIDs = {}
  for number in string.gmatch(Param1[1], "%d+") do
    table.insert(ScenarioIDs, tonumber(number))
  end
  if #ScenarioIDs > 0 then
    local ScenarioSys = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys
    ScenarioSys:PlayList(ScenarioIDs)
  end
end

function GMSystem:PlayScenario(Param1, Param2)
  local ScenarioSys = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys
  local PlayParams = ScenarioSys.GetPlayerParams()
  PlayParams.ScenarioInstanceID = tonumber(Param1[1])
  ScenarioSys:PrepareAndPlay(PlayParams)
end

function GMSystem:LightWeightPlay(Param1, Param2)
  local ScenarioIDs = {}
  for number in string.gmatch(Param1[1], "%d+") do
    table.insert(ScenarioIDs, tonumber(number))
  end
  if #ScenarioIDs > 0 then
    local ScenarioSys = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys
    local PlayParams = ScenarioSys.GetPlayerParams()
    PlayParams.ScenarioInstanceIDs = ScenarioIDs
    ScenarioSys:LightWeightPlay(PlayParams)
  end
end

function GMSystem:PrepareAssets(Param1, Param2)
  local ScenarioSys = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys
  local PlayParams = ScenarioSys.GetPlayerParams()
  PlayParams.ScenarioInstanceID = tonumber(Param1[1])
  ScenarioSys:PrepareAssets(PlayParams)
end

function GMSystem:PauseOrResumeScenario(Param1, Param2)
  local ScenarioIDs = {}
  for number in string.gmatch(Param1[1], "%d+") do
    table.insert(ScenarioIDs, tonumber(number))
  end
  local bInstantly = Param1[2] and "0" ~= Param1[2] or false
  local ScenarioSys = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys
  ScenarioSys:PauseOrResumeGM(ScenarioIDs, bInstantly)
end

function GMSystem:StopScenario(Param1, Param2)
  local ScenarioIDs = {}
  for number in string.gmatch(Param1[1], "%d+") do
    table.insert(ScenarioIDs, tonumber(number))
  end
  local ScenarioSys = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys
  ScenarioSys:StopPlayers(ScenarioIDs)
end

function GMSystem:ToggleResetPhysicsOnPreClick(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys:GMToggleResetPhysicsOnPreClick()
end

function GMSystem:LookAtMulti(Param1, Param2)
  local cvarName = "SP.PlotLookAtMulti.DebugDraw"
  local bEnable = not UE.UKismetSystemLibrary.GetConsoleVariableBoolValue(cvarName)
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), cvarName .. (bEnable and " 1" or " 0"))
end

function GMSystem:TogglebChangeContentTime(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys:GMTogglebChangeContentTime()
end

function GMSystem:TogglePrintAudioTransStatus(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys:GMTogglePrintAudioTransStatus()
end

function GMSystem:TestPrepareAssets(Param1)
  for number in string.gmatch(Param1[1], "%d+") do
    local ScenarioID = tonumber(number)
    local ScenarioSys = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys
    local Params = {}
    Params.ScenarioInstanceID = ScenarioID
    Params.IsAutoPlay = false
    ScenarioSys:PrepareAssets(Params)
  end
end

function GMSystem:TestPrepareFullAssets(Param1)
  for number in string.gmatch(Param1[1], "%d+") do
    local ScenarioID = tonumber(number)
    local ScenarioSys = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys
    local Params = {}
    Params.ScenarioInstanceID = ScenarioID
    Params.IsAutoPlay = false
    ScenarioSys:PrepareFullAssetsForGM(Params)
  end
end

function GMSystem:TestResumeNextNode(Param1)
  local ScenarioSys = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys
  ScenarioSys:ResumeNextNode()
end

function GMSystem:PauseOrResumeVideo(Param1, Param2)
  local ScenarioID = tonumber(Param1[1])
  local ScenarioSys = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys
  ScenarioSys:PauseOrResumeVideo()
end

function GMSystem:BlockControllerPlayNonFScenario(Param1, Param2)
  local ScenarioSys = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys
  if not ScenarioSys then
    _SP.Logger.LogWarn("BlockControllerPlayNonFScenario: ScenarioSys is nil")
    return
  end
  local bBlock = true
  if Param2 and Param2.CheckBoxSaveValue ~= nil then
    bBlock = Param2.CheckBoxSaveValue ~= true
  elseif Param1 and nil ~= Param1[1] then
    bBlock = tostring(Param1[1]):lower() == "true" or 1 == tonumber(Param1[1])
  end
  ScenarioSys:SetBlockControllerPlayNonFScenario(bBlock)
end

function GMSystem:JumpToVideoTime(Param1, Param2)
  local Time = tonumber(Param1[1])
  local ScenarioSys = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys
  ScenarioSys:JumpVideoTime(Time)
end

function GMSystem:EnableAddViewLocation(Param1, Param2)
  local ScenarioPlayerManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UScenarioPlayerManager.StaticClass())
  if not ScenarioPlayerManager then
    _SP.Logger.LogWarn("EnableAddViewLocation: ScenarioPlayerManager is nil")
    return
  end
  local bEnable = "true" == Param1[1]
  ScenarioPlayerManager:DisableUpdateViewLocation(not bEnable)
  ScenarioPlayerManager:SetStreamingSourceDisable(not bEnable)
end

function GMSystem:EnableDPlayerSplitFrame(Param1, Param2)
  local ScenarioSys = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys
  if not ScenarioSys then
    _SP.Logger.LogWarn("EnableDPlayerSplitFrame: ScenarioSys is nil")
    return
  end
  local bEnalbe = "true" == Param1[1]
  ScenarioSys:EnableDPlayerSplitFrame(bEnalbe)
end

function GMSystem:EnableDPlayerVisualDebug(Param1, Param2)
  local ScenarioSys = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys
  if not ScenarioSys then
    _SP.Logger.LogWarn("EnableDPlayerVisualDebug: ScenarioSys is nil")
    return
  end
  local bEnalbe = "true" == Param1[1]
  ScenarioSys:EnableDPlayerVisualDebug(bEnalbe)
end

function GMSystem:SetPreviewScenarioGenderWithMale(Param1, Param2)
  local ScenarioSys = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys
  if ScenarioSys then
    ScenarioSys:SetPreviewGender(_SP.MsgEnum.EnmGender.ENM_GENDER_MALE)
  end
end

function GMSystem:SetPreviewScenarioGenderWithFemale(Param1, Param2)
  local ScenarioSys = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys
  if ScenarioSys then
    ScenarioSys:SetPreviewGender(_SP.MsgEnum.EnmGender.ENM_GENDER_FEMALE)
  end
end

function GMSystem:SetPreviewScenarioGenderWithPlayerInfoGender(Param1, Param2)
  local ScenarioSys = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys
  if ScenarioSys then
    ScenarioSys:SetPreviewGender(nil)
  end
end

function GMSystem:HideAllNPCFlow(Param1, Param2)
  local NPCModule = _SP.ModuleManager.CurrentModule.SubModules.NPCFlow
  if NPCModule then
    self.NPCFlowManager = NPCModule:GetSubModuleSystem("NPCFlowManager")
  end
  if self.NPCFlowManager then
    self.NPCFlowManager:AllNPCVisible(false)
  end
end

function GMSystem:ShowAllNPCFlow(Param1, Param2)
  local NPCModule = _SP.ModuleManager.CurrentModule.SubModules.NPCFlow
  if NPCModule then
    self.NPCFlowManager = NPCModule:GetSubModuleSystem("NPCFlowManager")
  end
  if self.NPCFlowManager then
    self.NPCFlowManager:AllNPCVisible(true)
  end
end

function GMSystem:RefreshNPCFlow(Param1, Param2)
  local NPCModule = _SP.ModuleManager.CurrentModule.SubModules.NPCFlow
  if NPCModule then
    self.NPCFlowManager = NPCModule:GetSubModuleSystem("NPCFlowManager")
  end
  if self.NPCFlowManager then
    self.NPCFlowManager:RefreshNPCFlow()
  end
end

function GMSystem:AddWatchSpline(Param1, Param2)
  local splineId = tonumber(Param1[1])
  local NPCModule = _SP.ModuleManager.CurrentModule.SubModules.NPCFlow
  if NPCModule then
    self.NPCFlowManager = NPCModule:GetSubModuleSystem("NPCFlowManager")
  end
  if self.NPCFlowManager then
    self.NPCFlowManager:AddWatchSpline(splineId)
  end
end

function GMSystem:GM_ActivateNPCFlowBySplineInstanceID(Param1)
  local SplineID = math.floor(tonumber(Param1 and Param1[1]) or 0)
  if SplineID <= 0 then
    _SP.Logger.LogWarn("GMSystem:GM_ActivateNPCFlowBySplineInstanceID invalid SplineID=%s", tostring(Param1 and Param1[1]))
    return
  end
  local CurrentModule = GetCurrentModule()
  local NPCModule = CurrentModule and CurrentModule.SubModules and CurrentModule.SubModules.NPCFlow
  local NPCFlowManager = NPCModule and NPCModule:GetSubModuleSystem("NPCFlowManager")
  if nil == NPCFlowManager then
    _SP.Logger.LogWarn("GMSystem:GM_ActivateNPCFlowBySplineInstanceID NPCFlowManager is nil")
    return
  end
  local TeleportLocation = GetSplineActorLocation(NPCFlowManager, SplineID, true)
  local bTeleported = nil ~= TeleportLocation and TeleportToVector(TeleportLocation)
  if not bTeleported then
    _SP.Logger.LogWarn("GMSystem:GM_ActivateNPCFlowBySplineInstanceID no valid actor position SplineID=%d", SplineID)
    return
  end
  NPCFlowManager:AddWatchSpline(SplineID)
  NPCFlowManager:SetSplineDebugDraw(true)
  NPCFlowManager:SetDebugEnable(true)
  _SP.Logger.LogFormat("GMSystem:GM_ActivateNPCFlowBySplineInstanceID success SplineID=%d", SplineID)
end

function GMSystem:SetDrawDebugScale(Param1, Param2)
  local scale = tonumber(Param1[1])
  local NPCModule = _SP.ModuleManager.CurrentModule.SubModules.NPCFlow
  if NPCModule then
    self.NPCFlowManager = NPCModule:GetSubModuleSystem("NPCFlowManager")
  end
  if self.NPCFlowManager then
    self.NPCFlowManager:SetDrawDebugScale(scale)
  end
end

function GMSystem:BeginDebugForceWolf(Param1, Param2)
  local NPCModule = _SP.ModuleManager.CurrentModule.SubModules.NPCFlow
  if NPCModule then
    self.NPCFlowManager = NPCModule:GetSubModuleSystem("NPCFlowManager")
  end
  if self.NPCFlowManager then
    self.NPCFlowManager:BeginDebugForceWolf()
  end
end

function GMSystem:EndDebugForceWolf(Param1, Param2)
  local NPCModule = _SP.ModuleManager.CurrentModule.SubModules.NPCFlow
  if NPCModule then
    self.NPCFlowManager = NPCModule:GetSubModuleSystem("NPCFlowManager")
  end
  if self.NPCFlowManager then
    self.NPCFlowManager:EndDebugForceWolf()
  end
end

function GMSystem:SpawnWolfAtTargetPos(Param1, Param2)
  local TargetPos = UE.FVector(tonumber(Param1[1]), tonumber(Param1[2]), tonumber(Param1[3]))
  local NPCModule = _SP.ModuleManager.CurrentModule.SubModules.NPCFlow
  if NPCModule then
    self.NPCFlowManager = NPCModule:GetSubModuleSystem("NPCFlowManager")
  end
  if self.NPCFlowManager then
    self.NPCFlowManager:SpawnWolfAtTargetPos(TargetPos)
  end
end

function GMSystem:ForceNPCFlowLOD(Param1, Param2)
  local TargetLOD = tonumber(Param1[1])
  local NPCModule = _SP.ModuleManager.CurrentModule.SubModules.NPCFlow
  if NPCModule then
    self.NPCFlowManager = NPCModule:GetSubModuleSystem("NPCFlowManager")
  end
  if self.NPCFlowManager then
    self.NPCFlowManager:ForceNPCFlowLOD(TargetLOD)
  end
end

function GMSystem:SetAllNPCMarkVisibility(Param1, Param2)
  local paramID = tonumber(Param1[1])
  local NPCModule = _SP.ModuleManager.CurrentModule.SubModules.NPCFlow
  if NPCModule then
    self.NPCFlowManager = NPCModule:GetSubModuleSystem("NPCFlowManager")
  end
  if self.NPCFlowManager then
    self.NPCFlowManager:SetAllNPCMarkVisibility(1 == paramID)
  end
end

function GMSystem:DebugShowGuideNPCTaskScope()
  local FunctionalNPCModule = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  if nil ~= FunctionalNPCModule then
    FunctionalNPCModule:DebugShowGuideNPCTaskScope()
  end
end

function GMSystem:ToggleFunctionalNPCInfo()
  local FunctionalNPCModule = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  if not FunctionalNPCModule then
    return
  end
  local FuncNpcInfoSystem = FunctionalNPCModule:GetSubModuleSystem("FuncNpcInfoSystem")
  if FuncNpcInfoSystem then
    FuncNpcInfoSystem:OnNPCInfoEnableStateChanged(not FuncNpcInfoSystem.bGloballyHidden)
  end
end

function GMSystem:ToggleFunctionalNPCDialogueBubble()
  local FunctionalNPCModule = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  if not FunctionalNPCModule then
    return
  end
  local NPCDialogueBubbleSystem = FunctionalNPCModule:GetSubModuleSystem("NPCDialogueBubbleSystem")
  if NPCDialogueBubbleSystem then
    NPCDialogueBubbleSystem:OnNPCBubbleEnableStateChanged(not NPCDialogueBubbleSystem.bGloballyHidden)
  end
end

function GMSystem:GM_SetJumpInteractiveCheck(bEnable)
  local FunctionalNPCModule = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  if not FunctionalNPCModule then
    _SP.Logger.LogWarn("GMSystem:GM_SetJumpInteractiveCheck FunctionalNPCModule is nil")
    return
  end
  local InteractiveSystem = FunctionalNPCModule:GetSubModuleSystem("InteractiveSystem")
  if not InteractiveSystem then
    _SP.Logger.LogWarn("GMSystem:GM_SetJumpInteractiveCheck InteractiveSystem is nil")
    return
  end
  InteractiveSystem.bJumpInteractiveCheck = bEnable
  _SP.Logger.LogFormat("GMSystem:GM_SetJumpInteractiveCheck bJumpInteractiveCheck=%s", tostring(bEnable))
end

function GMSystem:ResetAllGuideNPC()
  local FunctionalNPCModule = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  if nil ~= FunctionalNPCModule then
    FunctionalNPCModule:DebugResetAllGuideNPC()
  end
end

function GMSystem:DebugStartTrackingTask(Param)
  local TaskID = tonumber(Param[1])
  if nil == TaskID then
    return
  end
  local FunctionalNPCModule = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  if nil ~= FunctionalNPCModule then
    FunctionalNPCModule:DebugStartTrackingTask(TaskID)
  end
end

function GMSystem:DebugStopTrackingTask()
  local FunctionalNPCModule = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  if nil ~= FunctionalNPCModule then
    FunctionalNPCModule:DebugStopTrackingTask()
  end
end

function GMSystem:EnableCompanionNPCDebug(Param1, Param2)
  local FunctionalNPCModule = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  if FunctionalNPCModule then
    local CompanionNPCSystem = FunctionalNPCModule:GetSubModuleSystem("CompanionNPCSystem")
    if Param2.CheckBoxSaveValue == true then
      CompanionNPCSystem:SetEnableDebug(false)
    else
      CompanionNPCSystem:SetEnableDebug(true)
    end
  end
end

function GMSystem:SpawnCompanionNPC(Param1, Param2)
  if _SP.NetWork:IsNetMode() then
    return
  end
  local RoleManagerSubModule = _SP.ModuleManager:GetSubModule("RoleManager")
  local PlayerPosX, PlayerPosY, PlayerPosZ = RoleManagerSubModule:GetCurrentCharacterFeetLocation()
  local PlayerPosition = UE.FVector(PlayerPosX, PlayerPosY, PlayerPosZ)
  local PlayerRot = RoleManagerSubModule:GetCharacterTransform().Rotation:ToRotator()
  local SpawnLocation = PlayerPosition + PlayerRot:GetForwardVector() * 200
  SpawnLocation = _SP.BaseType.FVector:new(SpawnLocation.X, SpawnLocation.Y, SpawnLocation.Z)
  local SpawnRot = _SP.BaseType.FRotator:new(PlayerRot.Pitch, PlayerRot.Yaw + 180, PlayerRot.Roll)
  local TemplateID = tonumber(Param1[1])
  local TempNPCData = {}
  TempNPCData.TemplateID = TemplateID
  TempNPCData.ID = 99999999
  TempNPCData.StartState = 0
  TempNPCData.Position = SpawnLocation
  TempNPCData.Rotation = SpawnRot
  TempNPCData.Type = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.CompanionNPC
  local FunctionalNPC = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  local FunctionalNPCSystem = FunctionalNPC:GetSubModuleSystem("FunctionalNPC")
  FunctionalNPCSystem.ExtraFunctionalNPCList[99999999] = TempNPCData
  FunctionalNPCSystem:UpdateInstanceStateCache(99999999, UE.ESPLEInstancesState.Load)
  FunctionalNPCSystem:HandleSingleInstanceStateChange(UE.ESPLEInstancesState.Load, TempNPCData, false)
  FunctionalNPCSystem:UpdateInstanceStateCache(99999999, UE.ESPLEInstancesState.Active)
  FunctionalNPCSystem:HandleSingleInstanceStateChange(UE.ESPLEInstancesState.Active, TempNPCData, false)
end

function GMSystem:DestroyCompanionNPC(Param1, Param2)
  local TemplateID = tonumber(Param1[1])
  local TempNPCData = {}
  TempNPCData.TemplateID = TemplateID
  TempNPCData.ID = 99999999
  TempNPCData.StartState = 0
  TempNPCData.Type = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.CompanionNPC
  local FunctionalNPC = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  FunctionalNPC:CustomInstanceStateChange(UE.ESPLEInstancesState.Unload, TempNPCData)
end

function GMSystem:CompanionNPCStart(Param1, Param2)
  local InstanceID = tonumber(Param1[1])
  local FunctionalNPCModule = _SP.ModuleManager:GetSubModule("FunctionalNPCModule")
  FunctionalNPCModule:StartCompanion(InstanceID)
  local CompanionNPCSystem = FunctionalNPCModule:GetSubModuleSystem("CompanionNPCSystem")
  CompanionNPCSystem:SetEnableDebug(true)
end

function GMSystem:CompanionNPCEnd(Param1, Param2)
  local InstanceID = tonumber(Param1[1])
  local FunctionalNPCModule = _SP.ModuleManager:GetSubModule("FunctionalNPCModule")
  FunctionalNPCModule:StopCompanion(InstanceID)
end

function GMSystem:SpawnFollowAssistant(Param1, Param2)
  local InstanceID = tonumber(Param1[1])
  local FollowAssistantModule = _SP.ModuleManager.CurrentModule:GetSubModule("FollowAssistantModule")
  if nil == FollowAssistantModule then
    _SP.Logger.LogWarn("GMSystem:SpawnFollowAssistant, FollowAssistantModule not found")
    return
  end
  FollowAssistantModule:SpawnAssistant(InstanceID)
end

function GMSystem:DestroyFollowAssistant(Param1, Param2)
  local FollowAssistantModule = _SP.ModuleManager.CurrentModule:GetSubModule("FollowAssistantModule")
  if nil == FollowAssistantModule then
    _SP.Logger.LogWarn("GMSystem:DestroyFollowAssistant, FollowAssistantModule not found")
    return
  end
  local FollowAssistantSystem = FollowAssistantModule:GetSubModuleSystem("FollowAssistant")
  if nil == FollowAssistantSystem then
    _SP.Logger.LogWarn("GMSystem:DestroyFollowAssistant, FollowAssistantSystem not found")
    return
  end
  FollowAssistantSystem:Destroy()
end

function GMSystem:PlayFollowAssistantSequence(Param1, Param2)
  local FollowAssistantModule = _SP.ModuleManager.CurrentModule:GetSubModule("FollowAssistantModule")
  if nil == FollowAssistantModule then
    _SP.Logger.LogWarn("GMSystem:PlayFollowAssistantSequence, FollowAssistantModule not found")
    return
  end
  FollowAssistantModule:PlaySequence()
end

function GMSystem:HideAffinityAssistant(Param)
  local bHide = "0" ~= Param[1]
  local AffinityAssistantModule = _SP.ModuleManager.CurrentModule:GetSubModule("AffinityAssistant")
  if nil == AffinityAssistantModule then
    _SP.Logger.LogWarn("GMSystem:HideAffinityAssistant, AffinityAssistant not found")
    return
  end
  local System = AffinityAssistantModule:GetSubModuleSystem("AffinityAssistant")
  if nil == System then
    return
  end
  for _, Instance in pairs(System.AssistantInstances) do
    Instance:SetVisible(not bHide)
  end
end

function GMSystem:ExitHandHold(Param1, Param2)
  local FollowAssistantModule = _SP.ModuleManager.CurrentModule:GetSubModule("FollowAssistantModule")
  if nil == FollowAssistantModule then
    _SP.Logger.LogWarn("GMSystem:ExitHandHold, FollowAssistantModule not found")
    return
  end
  local FollowAssistantSystem = FollowAssistantModule:GetSubModuleSystem("FollowAssistant")
  if nil == FollowAssistantSystem then
    _SP.Logger.LogWarn("GMSystem:ExitHandHold, FollowAssistantSystem not found")
    return
  end
  FollowAssistantSystem:GM_ExitHandHold()
end

function GMSystem:Debug_NPCStateChangeEvent(Param)
  local FunctionalNPCModule = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  if nil ~= FunctionalNPCModule then
    local NPCID = tonumber(Param[1])
    local State = tonumber(Param[2])
    FunctionalNPCModule.SubSystems.FunctionalNPC.FunctionalNPCStateChangeDelegateList[NPCID]:Broadcast(0, State)
  end
end

function GMSystem:GM_FunctionalNPC_CreateNPC(Param)
  local ID = tonumber(Param[1])
  if nil == ID then
    return
  end
  local FunctionalNPCModule = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  if nil ~= FunctionalNPCModule then
    FunctionalNPCModule:GM_FunctionalNPC_Create(ID)
  end
end

function GMSystem:GM_FunctionalNPC_UnloadNPC()
  local FunctionalNPCModule = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  if nil ~= FunctionalNPCModule then
    FunctionalNPCModule:GM_FunctionalNPC_Unload()
  end
end

function GMSystem:GM_FunctionalNPC_CreateObject(Param)
  local ID = tonumber(Param[1])
  if nil == ID then
    return
  end
  local FunctionalNPCModule = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  if nil ~= FunctionalNPCModule then
    FunctionalNPCModule:GM_InteractableObject_Create(ID)
  end
end

function GMSystem:GM_FunctionalNPC_UnloadObject(Param)
  local ObjectInstanceID = tonumber(Param and Param[1])
  if nil == ObjectInstanceID then
    return
  end
  local FunctionalNPCModule = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  if nil ~= FunctionalNPCModule then
    FunctionalNPCModule:GM_InteractableObject_Unload(ObjectInstanceID)
  end
end

function GMSystem:GM_InteractableObject_TestFunc()
  local FunctionalNPCModule = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  if nil ~= FunctionalNPCModule then
    FunctionalNPCModule:GM_InteractableObject_TestFunc()
  end
end

function GMSystem:Debug_TaskNPC_SwitchShowDistance()
  local FunctionalNPCModule = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  if nil ~= FunctionalNPCModule then
    FunctionalNPCModule:Debug_TaskNPC_SwitchShowDistance()
  end
end

function GMSystem:Debug_TaskNPC_ShowDistanceToPoint(Param)
  local X = tonumber(Param[1])
  local Y = tonumber(Param[2])
  local Z = tonumber(Param[3])
  if nil == X or nil == Y or nil == Z then
    _SP.Logger.Log(string.format("g_GMSystem:Debug_TaskNPC_ShowDistanceToPoint, param invalid"))
    return
  end
  local FunctionalNPCModule = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  if nil ~= FunctionalNPCModule then
    FunctionalNPCModule:Debug_TaskNPC_ShowDistanceToPoint(X, Y, Z)
  end
end

function GMSystem:Debug_Print_AllTaskNPCInfo()
  local FunctionalNPCModule = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  if nil ~= FunctionalNPCModule then
    FunctionalNPCModule:Debug_Print_AllTaskNPCInfo()
  end
end

function GMSystem:RemoveWatchSpline(Param1, Param2)
  local splineId = tonumber(Param1[1])
  local NPCModule = _SP.ModuleManager.CurrentModule.SubModules.NPCFlow
  if NPCModule then
    self.NPCFlowManager = NPCModule:GetSubModuleSystem("NPCFlowManager")
  end
  if self.NPCFlowManager then
    self.NPCFlowManager:RemoveWatchSpline(splineId)
  end
end

function GMSystem:TestScenarioEscape(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys:DTypeStartToEscape()
end

function GMSystem:VAT_MultiTest_Preord()
  _SP.ModuleManager.CurrentModule.SubModules.SM_Common_VATSingleAvatar:PreOrderAllAvatarGroup()
end

function GMSystem:VAT_MultiTest_SpawnMatrix(Param1, Param2, Param3)
  local typeid = tonumber(Param1[1])
  local x = tonumber(Param1[2])
  local y = tonumber(Param1[3])
  local lod = tonumber(Param1[4])
  _SP.ModuleManager.CurrentModule.SubModules.SM_Common_VATSingleAvatar:SpawnPedestrianActorMatrix(typeid, x, y, lod, UE.FVector(0, 0, -50))
end

function GMSystem:VAT_MultiTest_SpawnMatrixDiff(Param1, Param2, Param3)
  local groupIDs = {
    901,
    902,
    903,
    904,
    905,
    906,
    907,
    908,
    9011,
    9021,
    9091,
    9092,
    9101,
    9102,
    9103,
    9111,
    9112,
    9121,
    9122,
    9123,
    916,
    9161,
    9162,
    9163,
    917,
    9171,
    9172
  }
  local x = tonumber(Param1[2])
  local y = tonumber(Param1[3])
  local lod = tonumber(Param1[4])
  _SP.ModuleManager.CurrentModule.SubModules.SM_Common_VATSingleAvatar:SpawnPedestrianActorMatrixDiff(groupIDs, x, y, lod, UE.FVector(0, 0, -50))
end

function GMSystem:VAT_MultiTest_SpawnMatrixDiffAll(Param1, Param2, Param3)
  local groupIDs = {
    901,
    902,
    903,
    904,
    905,
    906,
    907,
    908,
    9011,
    9021,
    9091,
    9092,
    9101,
    9102,
    9103,
    9111,
    9112,
    9121,
    9122,
    9123,
    916,
    9161,
    9162,
    9163,
    917,
    9171,
    9172
  }
  local x = tonumber(Param1[2])
  local y = tonumber(Param1[3])
  _SP.ModuleManager.CurrentModule.SubModules.SM_Common_VATSingleAvatar:SpawnPedestrianActorMatrixDiff(groupIDs, x, y, 0, UE.FVector(3000, -3000, -50))
  _SP.ModuleManager.CurrentModule.SubModules.SM_Common_VATSingleAvatar:SpawnPedestrianActorMatrixDiff(groupIDs, x, y, 1, UE.FVector(3000, 0, -50))
  _SP.ModuleManager.CurrentModule.SubModules.SM_Common_VATSingleAvatar:SpawnPedestrianActorMatrixDiff(groupIDs, x, y, 2, UE.FVector(3000, 3000, -50))
  _SP.ModuleManager.CurrentModule.SubModules.SM_Common_VATSingleAvatar:SpawnPedestrianActorMatrixDiff(groupIDs, x, y, 3, UE.FVector(0, -3000, -50))
  _SP.ModuleManager.CurrentModule.SubModules.SM_Common_VATSingleAvatar:SpawnPedestrianActorMatrix(1, x, y, 0, UE.FVector(0, 3000, -50))
  _SP.ModuleManager.CurrentModule.SubModules.SM_Common_VATSingleAvatar:SpawnPedestrianActorMatrix(1, x, y, 1, UE.FVector(-3000, -3000, -50))
  _SP.ModuleManager.CurrentModule.SubModules.SM_Common_VATSingleAvatar:SpawnPedestrianActorMatrix(1, x, y, 2, UE.FVector(-3000, 0, -50))
  _SP.ModuleManager.CurrentModule.SubModules.SM_Common_VATSingleAvatar:SpawnPedestrianActorMatrix(1, x, y, 3, UE.FVector(-3000, 3000, -50))
end

function GMSystem:SetVATForcePC(Param1, Param2)
  local VATSubModule = _SP.ModuleManager.CurrentModule.SubModules.SM_Common_VATSingleAvatar
  if VATSubModule then
    VATSubModule:SetForceMobilePlatform(false)
    _SP.Logger.Log("[GM] VAT\229\185\179\229\143\176\229\188\186\229\136\182\232\174\190\231\189\174\228\184\186: PC")
  end
end

function GMSystem:SetVATForceMobile(Param1, Param2)
  local VATSubModule = _SP.ModuleManager.CurrentModule.SubModules.SM_Common_VATSingleAvatar
  if VATSubModule then
    VATSubModule:SetForceMobilePlatform(true)
    _SP.Logger.Log("[GM] VAT\229\185\179\229\143\176\229\188\186\229\136\182\232\174\190\231\189\174\228\184\186: Mobile")
  end
end

function GMSystem:SpawnPedestrianActor(Param1, Param2)
  local typeid = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.SM_Common_VATSingleAvatar:SpawnPedestrianActor(typeid)
end

function GMSystem:SpawnPedestrianActorDeterministic(Param1, Param2)
  local typeid = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.SM_Common_VATSingleAvatar:SpawnPedestrianActorDeterministic(typeid)
end

function GMSystem:SpawnPedestrianActorDeterministicWithForcedLOD(Param1, Param2)
  local typeid = tonumber(Param1[1])
  local forcedLOD = tonumber(Param1[2]) or -1
  _SP.ModuleManager.CurrentModule.SubModules.SM_Common_VATSingleAvatar:SpawnPedestrianActorDeterministicWithForcedLOD(typeid, forcedLOD)
end

function GMSystem:PedestrianActorChange(Param1, Param2)
  local typeid = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.SM_Common_VATSingleAvatar:PedestrianActorChange(typeid)
end

function GMSystem:PedestrianAvatarChangeAppearance(Param1, Param2)
  local Appearanceid = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.SM_Common_VATSingleAvatar:PedestrianAvatarChangeAppearance(Appearanceid)
end

function GMSystem:PedestrianAvatarChangeClothColor(Param1, Param2)
  local ClothColor = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.SM_Common_VATSingleAvatar:PedestrianAvatarChangeClothColor(ClothColor)
end

function GMSystem:PedestrianAvatarChangeSkinColor(Param1, Param2)
  local SkinColor = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.SM_Common_VATSingleAvatar:PedestrianAvatarChangeSkinColor(SkinColor)
end

function GMSystem:SpawnAllAppearanceCombinations(Param1, Param2)
  local GroupID = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.SM_Common_VATSingleAvatar:SpawnAllAppearanceCombinations(GroupID)
end

function GMSystem:ClearAppearanceCombinations(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.SM_Common_VATSingleAvatar:ClearAppearanceCombinations()
end

function GMSystem:UnitTestActorRandomAnimation(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.SM_Common_VATSingleAvatar:UnitTestActorRandomAnimation()
end

function GMSystem:UnitTestActorSetShowSocketName(Param1, Param2)
  local str = tostring(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.SM_Common_VATSingleAvatar:UnitTestActorSetShowSocketName(str)
end

function GMSystem:UnitTestActorPlayQueueAnimation(Param1, Param2)
  local typeid = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.SM_Common_VATSingleAvatar:UnitTestActorPlayQueueAnimation(typeid)
end

function GMSystem:FinishCurrentNavTask(...)
  _SP.ModuleManager.CurrentModule.SubModules.TaskNavModule.SubSystems.TaskNavSystem:GM_FinishCurrentTask()
end

function GMSystem:FinishCurrentNavStep(...)
  _SP.ModuleManager.CurrentModule.SubModules.TaskNavModule.SubSystems.TaskNavSystem:GM_FinishCurrentStep()
end

function GMSystem:TaskActive(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.GameTaskSystem.SubSystems.TaskInfoSystem:RequestActivateTask(tonumber(Param1[1]), tonumber(Param1[2]))
end

function GMSystem:TaskReset(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.GameTaskSystem.SubSystems.TaskInfoSystem:RequestResetTask({
    {
      TaskType = tonumber(Param1[1]),
      TaskID = tonumber(Param1[2])
    }
  })
end

function GMSystem:GM_ActivatePOITaskRegionByInstanceID(Param1)
  local InstanceID = math.floor(tonumber(Param1 and Param1[1]) or 0)
  if InstanceID <= 0 then
    _SP.Logger.LogWarn("GMSystem:GM_ActivatePOITaskRegionByInstanceID invalid InstanceID=%s", tostring(Param1 and Param1[1]))
    return
  end
  local TemplateID, FilterRow = FindInstanceFilterRow("POITaskRegionInstanceIDs", InstanceID)
  if nil == TemplateID then
    _SP.Logger.LogWarn("GMSystem:GM_ActivatePOITaskRegionByInstanceID InstanceID=%d not found in C_InstanceFilters.POITaskRegionInstanceIDs", InstanceID)
    return
  end
  local TaskInfoSystem = GetTaskInfoSystem()
  local POITaskRegionSystemType = _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.POITaskRegion
  local ConfigRow = FindTaskPersistentRowByInstanceID(TaskInfoSystem, InstanceID, POITaskRegionSystemType)
  local TeleportPosition = ConfigRow and ConfigRow.Position or FilterRow and FilterRow.Position
  if not TeleportToVector(TeleportPosition) then
    _SP.Logger.LogWarn("GMSystem:GM_ActivatePOITaskRegionByInstanceID no valid teleport position InstanceID=%d TemplateID=%d", InstanceID, TemplateID)
    return
  end
  _SP.Logger.LogFormat("GMSystem:GM_ActivatePOITaskRegionByInstanceID teleport success InstanceID=%d TemplateID=%d", InstanceID, TemplateID)
end

function GMSystem:GM_TriggerInstanceFilterByTemplateID(Param1)
  local TemplateID = math.floor(tonumber(Param1 and Param1[1]) or 0)
  if TemplateID <= 0 then
    _SP.Logger.LogWarn("GMSystem:GM_TriggerInstanceFilterByTemplateID invalid TemplateID=%s", tostring(Param1 and Param1[1]))
    return
  end
  local EnableValue = Param1 and Param1[2]
  local DataManager = _SP.DataManager
  local TableType = DataManager.DBConfig.TableType.C_InstanceFilters
  local Row = DataManager:GetTableRowByID(TableType, TemplateID)
  if nil == Row then
    _SP.Logger.LogWarn("GMSystem:GM_TriggerInstanceFilterByTemplateID C_InstanceFilters row not found TemplateID=%d", TemplateID)
    return
  end
  local Impl = GetInstanceFilterImpl()
  if nil == Impl then
    _SP.Logger.LogWarn("GMSystem:GM_TriggerInstanceFilterByTemplateID filter impl is nil")
    return
  end
  self.GMInstanceFilterDataByTemplateID = self.GMInstanceFilterDataByTemplateID or {}
  local Data = self.GMInstanceFilterDataByTemplateID[TemplateID]
  local bEnable
  if nil == EnableValue or "" == EnableValue then
    bEnable = nil == Data
  else
    bEnable = "1" == EnableValue or string.lower(tostring(EnableValue)) == "true"
  end
  if nil == Data then
    Data = {
      SystemType = _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.InstanceFilter,
      TemplateID = TemplateID,
      TaskID = -TemplateID,
      TaskType = GM_INSTANCE_FILTER_TASK_TYPE,
      Index = GM_INSTANCE_FILTER_INDEX
    }
    self.GMInstanceFilterDataByTemplateID[TemplateID] = Data
  end
  if bEnable then
    Impl:OnTaskPersistentCreate(Data)
    _SP.Logger.Log("GMSystem:GM_TriggerInstanceFilterByTemplateID enabled TemplateID=%d", TemplateID)
  else
    Impl:OnTaskPersistentDestroy(Data, false)
    self.GMInstanceFilterDataByTemplateID[TemplateID] = nil
    _SP.Logger.Log("GMSystem:GM_TriggerInstanceFilterByTemplateID disabled TemplateID=%d", TemplateID)
  end
end

function GMSystem:GM_TriggerTaskPersistentByID(Param1)
  local TaskType = math.floor(tonumber(Param1 and Param1[1]) or 0)
  local TaskID = math.floor(tonumber(Param1 and Param1[2]) or 0)
  if TaskType <= 0 or TaskID <= 0 then
    _SP.Logger.LogWarn("GMSystem:GM_TriggerTaskPersistentByID invalid TaskType=%s TaskID=%s", tostring(Param1 and Param1[1]), tostring(Param1 and Param1[2]))
    return
  end
  local TaskInfoSystem = GetTaskInfoSystem()
  if nil == TaskInfoSystem then
    _SP.Logger.LogWarn("GMSystem:GM_TriggerTaskPersistentByID TaskInfoSystem is nil")
    return
  end
  local TaskObject = TaskInfoSystem:GetTargetTaskLuaObject(TaskType, TaskID)
  if nil == TaskObject then
    local StepID = math.floor(tonumber(Param1 and Param1[4]) or 0)
    if StepID <= 0 then
      _SP.Logger.LogWarn("GMSystem:GM_TriggerTaskPersistentByID TaskObject not found TaskType=%d TaskID=%d\239\188\155\232\161\165\231\172\172 4 \228\184\170\229\143\130\230\149\176 StepID \229\143\175\231\142\176\229\156\186\229\187\186\228\187\187\229\138\161", TaskType, TaskID)
      return
    end
    local TaskInfo = {
      task_id = TaskID,
      current_step = {
        step_id = StepID,
        actions = {}
      },
      is_activated = true
    }
    local CreateOk, CreateResult = pcall(TaskInfoSystem.StartCreateTask, TaskInfoSystem, TaskType, TaskInfo, true)
    if not CreateOk or true ~= CreateResult then
      _SP.Logger.LogWarn("GMSystem:GM_TriggerTaskPersistentByID StartCreateTask failed TaskType=%d TaskID=%d StepID=%d Error=%s", TaskType, TaskID, StepID, tostring(CreateResult))
      return
    end
    TaskObject = TaskInfoSystem:GetTargetTaskLuaObject(TaskType, TaskID)
    if nil == TaskObject then
      _SP.Logger.LogWarn("GMSystem:GM_TriggerTaskPersistentByID task created but lua object not ready TaskType=%d TaskID=%d StepID=%d\239\188\136\229\143\175\232\131\189\229\156\168\231\173\137\229\190\133\232\191\189\232\184\170\229\138\160\232\189\189\239\188\137", TaskType, TaskID, StepID)
      return
    end
  end
  local WorldID = 0
  if nil ~= TaskInfoSystem.WorldRegionModule then
    WorldID = TaskInfoSystem.WorldRegionModule:GetWorldID()
  end
  local CurrentStepID = TaskObject.CurrentStepID
  local StepIndex = TaskObject:GetStepIDInTaskIndex(CurrentStepID)
  _SP.Logger.LogFormat("GMSystem:GM_TriggerTaskPersistentByID Step=%s StepIndex=%s WorldID=%s", tostring(CurrentStepID), tostring(StepIndex), tostring(WorldID))
  local ConfigTbl = TaskObject.TaskPersistentObjectTable
  local InfoTbl = TaskObject.TaskPersistentObjectInfo
  for Index, StepRows in pairs(ConfigTbl or {}) do
    local ConfigRow = StepRows and StepRows[StepIndex]
    if nil ~= ConfigRow then
      local PersistentObjectInfo = InfoTbl and InfoTbl[Index]
      _SP.Logger.LogFormat("GMSystem:GM_TriggerTaskPersistentByID row Index=%s SystemType=%s TemplateID=%s MapID=%s StepID_Start=%s CreateByLA=%s bHaveCreated=%s MapIDMatch=%s", tostring(Index), tostring(ConfigRow.SystemType), tostring(ConfigRow.TemplateID), tostring(ConfigRow.MapID), tostring(ConfigRow.StepID_Start), tostring(ConfigRow.CreateByLA), tostring(PersistentObjectInfo and PersistentObjectInfo.bHaveCreated), tostring(ConfigRow.MapID == WorldID))
    end
  end
  local PersistentTableID = math.floor(tonumber(Param1 and Param1[3]) or 0)
  if PersistentTableID > 0 then
    local bCreated = TaskInfoSystem:CreatePersistentObjectByID(TaskType, TaskID, PersistentTableID, 0)
    _SP.Logger.LogFormat("GMSystem:GM_TriggerTaskPersistentByID CreatePersistentObjectByID TaskType=%d TaskID=%d PersistentTableID=%d Success=%s", TaskType, TaskID, PersistentTableID, tostring(bCreated))
  else
    TaskInfoSystem:CheckExecuteTask_OnPersistentStart(TaskType, TaskID, false)
    _SP.Logger.LogFormat("GMSystem:GM_TriggerTaskPersistentByID CheckExecuteTask_OnPersistentStart TaskType=%d TaskID=%d", TaskType, TaskID)
  end
  local Impl = GetInstanceFilterImpl()
  if nil == Impl then
    _SP.Logger.LogWarn("GMSystem:GM_TriggerTaskPersistentByID instance filter impl is nil")
    return
  end
  local BlockKeys = {}
  for Key, _ in pairs(Impl.TaskBlocks or {}) do
    table.insert(BlockKeys, Key)
  end
  table.sort(BlockKeys)
  local SysSummary = {}
  local FilterSystem = GetInstanceFilterSystem()
  if nil ~= FilterSystem and nil ~= FilterSystem.GlobalRefMap then
    for SysIdx, SubMap in pairs(FilterSystem.GlobalRefMap) do
      local Count = 0
      for _, _ in pairs(SubMap) do
        Count = Count + 1
      end
      table.insert(SysSummary, string.format("%s:%d", tostring(SysIdx), Count))
    end
  end
  _SP.Logger.LogFormat("GMSystem:GM_TriggerTaskPersistentByID Impl.TaskBlocks count=%d keys=[%s] GlobalRefMap=[%s]", #BlockKeys, table.concat(BlockKeys, ",", 1, math.min(#BlockKeys, 20)), table.concat(SysSummary, " "))
end

function GMSystem:StopTaskInfoSystem()
  _SP.ModuleManager.CurrentModule.SubModules.GameTaskSystem.SubSystems.TaskInfoSystem:PauseTaskInfoSystem()
end

function GMSystem:RestartTaskInfoSystem()
  _SP.ModuleManager.CurrentModule.SubModules.GameTaskSystem.SubSystems.TaskInfoSystem:ResumeTaskInfoSystem()
end

function GMSystem:SetTaskLocalVariable(Param1)
  _SP.ModuleManager.CurrentModule.SubModules.GameTaskSystem.SubSystems.TaskLocalVar:Req_TaskLocalVarUpdate(tonumber(Param1[1]), tonumber(Param1[2]), tonumber(Param1[3]), tonumber(Param1[4]), 1 == tonumber(Param1[5]))
end

function GMSystem:GM_DebugRollbackTaskToSavePoint(Param1)
  local taskType = tonumber(Param1 and Param1[1])
  local taskID = tonumber(Param1 and Param1[2])
  local module = _SP.ModuleManager.CurrentModule
  local taskModule = module and module.SubModules and module.SubModules.GameTaskSystem
  local taskSystem = taskModule and taskModule.SubSystems and taskModule.SubSystems.TaskArchiveTest
  if nil == taskSystem or _SP.SceneManager:IsLoading() or _SP.SceneManager:IsReturningToStartUp() then
    _SP.Logger.LogWarn("\228\187\187\229\138\161\229\173\152\230\161\163\230\181\139\232\175\149\239\188\154\229\189\147\229\137\141\230\151\160\230\179\149\229\155\158\233\128\128\228\187\187\229\138\161")
    return false
  end
  local accepted = taskSystem:DebugRollbackTaskToSavePoint(taskType, taskID)
  if not accepted then
    _SP.Logger.LogWarn("\228\187\187\229\138\161\229\173\152\230\161\163\230\181\139\232\175\149\239\188\154\229\155\158\233\128\128\232\175\183\230\177\130\232\162\171\230\139\146\231\187\157\239\188\140\231\177\187\229\158\139=%s\239\188\140\228\187\187\229\138\161=%s", tostring(taskType), tostring(taskID))
  end
  return accepted
end

function GMSystem:GM_DebugSimulateTaskStep31107004()
  local module = _SP.ModuleManager.CurrentModule
  local taskModule = module and module.SubModules and module.SubModules.GameTaskSystem
  local taskSystem = taskModule and taskModule.SubSystems and taskModule.SubSystems.TaskArchiveTest
  if nil == taskSystem or _SP.SceneManager:IsLoading() or _SP.SceneManager:IsReturningToStartUp() then
    _SP.Logger.LogWarn("\228\187\187\229\138\161\229\173\152\230\161\163\230\181\139\232\175\149\239\188\154\229\189\147\229\137\141\230\151\160\230\179\149\230\168\161\230\139\159\228\187\187\229\138\161\230\173\165\233\170\164")
    return false
  end
  local accepted = taskSystem:DebugSimulateTaskStep31107004()
  if not accepted then
    _SP.Logger.LogWarn("\228\187\187\229\138\161\229\173\152\230\161\163\230\181\139\232\175\149\239\188\154\230\168\161\230\139\159\228\187\187\229\138\161\230\173\165\233\170\164\232\162\171\230\139\146\231\187\157")
  end
  return accepted
end

function GMSystem:GetPersistentResetID(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.GameTaskSystem:GetTaskResetPointData(tonumber(Param1[1]), tonumber(Param1[2]))
end

function GMSystem:ShowPOITaskRegion()
  _SP.ModuleManager.CurrentModule.SubModules.LocationPointModule:Debug_ShowPOITaskRegion()
end

function GMSystem:AcquirePOITaskRegionEventSuppression()
  local LocationPointModule = _SP.ModuleManager.CurrentModule.SubModules.LocationPointModule
  if nil == LocationPointModule then
    _SP.Logger.LogWarn("GMSystem:AcquirePOITaskRegionEventSuppression LocationPointModule is nil")
    return
  end
  LocationPointModule:AcquirePOITaskRegionEventSuppression(POI_TASK_REGION_EVENT_SUPPRESSION_GM_SOURCE_ID)
end

function GMSystem:ReleasePOITaskRegionEventSuppression()
  local LocationPointModule = _SP.ModuleManager.CurrentModule.SubModules.LocationPointModule
  if nil == LocationPointModule then
    _SP.Logger.LogWarn("GMSystem:ReleasePOITaskRegionEventSuppression LocationPointModule is nil")
    return
  end
  LocationPointModule:ReleasePOITaskRegionEventSuppression(POI_TASK_REGION_EVENT_SUPPRESSION_GM_SOURCE_ID)
end

function GMSystem:DisablePOTTaslRegion()
  _SP.ModuleManager.CurrentModule.SubModules.LocationPointModule:Debug_DisablePOTTaslRegion()
end

function GMSystem:EnablePOTTaslRegion()
  _SP.ModuleManager.CurrentModule.SubModules.LocationPointModule:Debug_EnablePOTTaslRegion()
end

function GMSystem:Debug_OpenTaskPanelByTaskID(Param1)
  local TaskID = tonumber(Param1[1]) or 0
  _SP.SystemFunctionController:SwitchMutexGroup("TaskPanel", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "TaskID", TaskID)
end

function GMSystem:Debug_TaskPopupAnimation(Param1)
  local TaskID, TaskState = tonumber(Param1[1]), tonumber(Param1[2])
  if TaskID and TaskState then
    local TaskNavModule = _SP.ModuleManager.CurrentModule:GetSubModule("TaskNavModule")
    if TaskNavModule then
      TaskNavModule:Debug_TaskPopupAnimation(TaskID, TaskState)
    end
  end
end

function GMSystem:Debug_POITaskPopupAnimation(Parma1)
  local TaskID = tonumber(Parma1[1])
  if TaskID then
    local POITaskNavModule = _SP.ModuleManager.CurrentModule:GetSubModule("POITaskModule")
    if POITaskNavModule then
      POITaskNavModule:Debug_POITaskPopupAnimation(TaskID)
    end
  end
end

function GMSystem:Debug_PlayTaskPopupByLevelAction(Param1)
  local TaskType, TaskID, TaskPopupID = tonumber(Param1[1]), tonumber(Param1[2]), tonumber(Param1[3])
  if not (TaskType and TaskID) or not TaskPopupID then
    _SP.Logger.LogWarn("GMSystem:Debug_PlayTaskPopupByLevelAction Param is invalid, TaskType=%s TaskID=%s TaskPopupID=%s", tostring(Param1[1]), tostring(Param1[2]), tostring(Param1[3]))
    return
  end
  local TaskNavModule = _SP.ModuleManager.CurrentModule:GetSubModule("TaskNavModule")
  if TaskNavModule then
    TaskNavModule:PlayTaskPopupByLevelAction(TaskType, TaskID, TaskPopupID)
  else
    _SP.Logger.Log("TaskNavModule is nil")
  end
end

function GMSystem:TryShowTaskGuideLine(Param1)
  local LineID = tonumber(Param1[1])
  if LineID then
    local TaskGuideLineModule = _SP.ModuleManager.CurrentModule:GetSubModule("TaskGuideLine")
    if TaskGuideLineModule then
      TaskGuideLineModule:TryShowTaskGuideLine(LineID)
    end
  end
end

function GMSystem:TryHideTaskGuideLine()
  local TaskGuideLineModule = _SP.ModuleManager.CurrentModule:GetSubModule("TaskGuideLine")
  if TaskGuideLineModule then
    TaskGuideLineModule:TryHideTaskGuideLine()
  end
end

function GMSystem:OpenAllInterActingDebug(Param1, ExtraParam)
  if _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule ~= nil then
    _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule:ShowAllInteractingDebug(not ExtraParam.CheckBoxSaveValue)
  end
end

function GMSystem:CloseAsyncTraceDuringHolding(Param1, ExtraParam)
  if _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule ~= nil then
    _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule:CloseAsyncTraceDuringHolding(not ExtraParam.CheckBoxSaveValue)
  end
end

function GMSystem:OpenTargetTypeInteractingObjectDebug(Param1, ...)
  if _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule ~= nil then
    _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule:ShowInteractingDebugByTypeID(Param1)
  end
end

function GMSystem:OpenTargetTypeInteractingConditionDebug(Param1, ...)
  if _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule ~= nil then
    _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule:ShowInteractingDebugByConditionType(Param1)
  end
end

function GMSystem:ReplaceAllInteractingActor(Param1, ExtraParam)
  if _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule ~= nil then
    _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule:ReplaceAllInteractingActor(not ExtraParam.CheckBoxSaveValue)
  end
end

function GMSystem:CreateTemplateItem(Param1)
  local id = tonumber(Param1[1])
  if _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule == nil then
    return
  end
  local ProjectileSystem = _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule:GetSubModuleSystem("Projectile")
  if nil ~= ProjectileSystem then
    ProjectileSystem:CreateTemplateItem(id)
  end
end

function GMSystem:CreatePhysicsBaseItem()
  if _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule == nil then
    return
  end
  local ProjectileSystem = _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule:GetSubModuleSystem("Projectile")
  if nil ~= ProjectileSystem then
    ProjectileSystem:CreatePhysicsBaseItem()
  end
end

function GMSystem:CreatePhysicsPuzzleItem()
  if _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule == nil then
    return
  end
  local ProjectileSystem = _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule:GetSubModuleSystem("Projectile")
  if nil ~= ProjectileSystem then
    ProjectileSystem:CreatePhysicsPuzzleItem()
  end
end

function GMSystem:CreateUnPhysicsPuzzleItem()
  if _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule == nil then
    return
  end
  local ProjectileSystem = _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule:GetSubModuleSystem("Projectile")
  if nil ~= ProjectileSystem then
    ProjectileSystem:CreateUnPhysicsPuzzleItem()
  end
end

function GMSystem:ClearPhysicsItem()
  if _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule == nil then
    return
  end
  local ProjectileSystem = _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule:GetSubModuleSystem("Projectile")
  if nil ~= ProjectileSystem then
    ProjectileSystem:ClearPhysicsItem()
  end
end

function GMSystem:RemovePhysicsLimit(Param1)
  if _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule == nil then
    return
  end
  local StateFlowSystem = _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule:GetSubModuleSystem("StateFlowSystem")
  if nil ~= StateFlowSystem then
  end
end

function GMSystem:DebugPhysicsOccupy(Param1)
  if _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule == nil then
    return
  end
  local StateFlowSystem = _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule:GetSubModuleSystem("StateFlowSystem")
  if nil ~= StateFlowSystem then
    StateFlowSystem:DebugPhysicsOccupy()
  end
end

function GMSystem:CreateTestProjectile()
  if _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule == nil then
    return
  end
  local ProjectileSystem = _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule:GetSubModuleSystem("Projectile")
  if nil ~= ProjectileSystem then
    ProjectileSystem:CreateTestProjectile()
  end
end

function GMSystem:ChangeProjectileBySimulate()
  if _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule == nil then
    return
  end
  local ProjectileSystem = _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule:GetSubModuleSystem("Projectile")
  if nil ~= ProjectileSystem then
    ProjectileSystem:ChangeProjectileBySimulate()
  end
end

function GMSystem:ChangeProjectileByPhysics(state)
  if _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule == nil then
    return
  end
  local ProjectileSystem = _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule:GetSubModuleSystem("Projectile")
  if nil ~= ProjectileSystem then
    ProjectileSystem:ChangeProjectileByPhysics()
  end
end

function GMSystem:ProjectileTestApplyForce()
  if _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule == nil then
    return
  end
  local ProjectileSystem = _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule:GetSubModuleSystem("Projectile")
  if nil ~= ProjectileSystem then
    ProjectileSystem:TestApplyForce()
  end
end

function GMSystem:ProjectileTestOpenPhysics()
  if _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule == nil then
    return
  end
  local ProjectileSystem = _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule:GetSubModuleSystem("Projectile")
  if nil ~= ProjectileSystem then
    ProjectileSystem:TestOpenPhysics()
  end
end

function GMSystem:ProjectileTestClosePhysics()
  if _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule == nil then
    return
  end
  local ProjectileSystem = _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule:GetSubModuleSystem("Projectile")
  if nil ~= ProjectileSystem then
    ProjectileSystem:TestClosePhysics()
  end
end

function GMSystem:ProjectileTestOpenCCD()
  if _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule == nil then
    return
  end
  local ProjectileSystem = _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule:GetSubModuleSystem("Projectile")
  if nil ~= ProjectileSystem then
    ProjectileSystem:ProjectileTestOpenCCD()
  end
end

function GMSystem:ProjectileTestCloseCCD()
  if _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule == nil then
    return
  end
  local ProjectileSystem = _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule:GetSubModuleSystem("Projectile")
  if nil ~= ProjectileSystem then
    ProjectileSystem:ProjectileTestCloseCCD()
  end
end

function GMSystem:ProjectileSetSpeed(Param1)
  if _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule == nil then
    return
  end
  local speed = tonumber(Param1[1])
  local ProjectileSystem = _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule:GetSubModuleSystem("Projectile")
  if nil ~= ProjectileSystem then
    ProjectileSystem:ProjectileSetSpeed(speed)
  end
end

function GMSystem:ProjectileSetImpulse(Param1)
  if _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule == nil then
    return
  end
  local impulse = tonumber(Param1[1])
  local ProjectileSystem = _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule:GetSubModuleSystem("Projectile")
  if nil ~= ProjectileSystem then
    ProjectileSystem:ProjectileSetImpulse(impulse)
  end
end

function GMSystem:CreateProjectileComplexTestScene(Param1)
  if _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule == nil then
    return
  end
  local num = tonumber(Param1[1])
  local ProjectileSystem = _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule:GetSubModuleSystem("Projectile")
  if nil ~= ProjectileSystem then
    ProjectileSystem:CreateProjectileComplexTestScene(num)
  end
end

function GMSystem:ProjectileComplexTest_SinglePhysics(Param1)
  if _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule == nil then
    return
  end
  local num = tonumber(Param1[1])
  local ProjectileSystem = _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule:GetSubModuleSystem("Projectile")
  if nil ~= ProjectileSystem then
    ProjectileSystem:ProjectileComplexTest_SinglePhysics(num)
  end
end

function GMSystem:ProjectileComplexTest_MultiplePhysics(Param1)
  if _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule == nil then
    return
  end
  local num = tonumber(Param1[1])
  local ProjectileSystem = _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule:GetSubModuleSystem("Projectile")
  if nil ~= ProjectileSystem then
    ProjectileSystem:ProjectileComplexTest_MultiplePhysics(num)
  end
end

function GMSystem:ProjectileComplexTest_SingleKinematics(Param1)
  if _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule == nil then
    return
  end
  local num = tonumber(Param1[1])
  local ProjectileSystem = _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule:GetSubModuleSystem("Projectile")
  if nil ~= ProjectileSystem then
    ProjectileSystem:ProjectileComplexTest_SingleKinematics(num)
  end
end

function GMSystem:CreateAllInteractingObjectTest()
  if _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule == nil then
    return
  end
  local ProjectileSystem = _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule:GetSubModuleSystem("Projectile")
  if nil ~= ProjectileSystem then
    ProjectileSystem:CreateAllInteractingObjectTest()
  end
end

function GMSystem:ProjectileComplexTest_Clear(Param1)
  if _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule == nil then
    return
  end
  local num = tonumber(Param1[1])
  local ProjectileSystem = _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule:GetSubModuleSystem("Projectile")
  if nil ~= ProjectileSystem then
    ProjectileSystem:ProjectileComplexTest_Clear(num)
  end
end

function GMSystem:GMLoadTask(Param1, ...)
  local Sys = _SP.ModuleManager.CurrentModule.SubModules.GameTaskSystem.SubSystems.TaskLoad
  local List = {
    {TaskType = 1, TaskID = 31011}
  }
  if 0 == Param1 then
    Sys:RequestUnLoadTask(List)
  else
    Sys:RequestLoadTask(List)
  end
end

function GMSystem:GMSetMiniMapWidgetVis(Params1, Params2)
  local MiniMapMod = _SP.ModuleManager.CurrentModule.SubModules.SmallMapSubModule
  local Ctr = MiniMapMod:GetViewModel():GetWidgetLuaObject("UMG_MiniMap")
  local ParamList = _SP.SPUtil.split(Params1[1], ".", true)
  local TargetWidget = Ctr.WidgetBP
  for i, v in ipairs(ParamList) do
    TargetWidget = TargetWidget[v]
  end
  UE.USPUIFunctionLibrary.SetCanvasSlotZOrder()
  local bVis = "1" == Params1[2]
  TargetWidget:SetVisibility(bVis and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function GMSystem:GMLogAllTask(Param1, ...)
  local Sys = _SP.ModuleManager.CurrentModule.SubModules.GameTaskSystem.SubSystems.TaskDebugPanel
  Sys:LogAllTask()
end

function GMSystem:FinishTargetTask(Param1, ...)
  _SP.ModuleManager.CurrentModule.SubModules.GameTaskSystem.SubSystems.TaskInfoSystem:GM_FinishTargetTask(Param1)
end

function GMSystem:FinishTargetStep(Param1, ...)
  _SP.ModuleManager.CurrentModule.SubModules.GameTaskSystem.SubSystems.TaskInfoSystem:GM_FinishTargetStep(Param1)
end

function GMSystem:OpenTaskDebug(Param1, ExtraParam)
  if _SP.ModuleManager.CurrentModule.SubModules.GameTaskSystem == nil then
    return
  end
  _SP.ModuleManager.CurrentModule.SubModules.GameTaskSystem.SubSystems.TaskInfoSystem:OpenTaskDebug(not ExtraParam.CheckBoxSaveValue)
end

function GMSystem:OpenTaskNavDebug(Param1, ExtraParam)
  if _SP.ModuleManager.CurrentModule.SubModules.TaskNavModule == nil then
    return
  end
  _SP.ModuleManager.CurrentModule.SubModules.TaskNavModule.SubSystems.TaskNavSystem:OpenTaskDebug(not ExtraParam.CheckBoxSaveValue)
end

function GMSystem:StartTargetTask(TaskID, ExtraParam)
  _SP.ModuleManager.CurrentModule.SubModules.GameTaskSystem.SubSystems.TaskInfoSystem:StartTargetTask(TaskID)
end

function GMSystem:StartTargetStep(StepID, ExtraParam)
  _SP.ModuleManager.CurrentModule.SubModules.GameTaskSystem.SubSystems.TaskInfoSystem:StartTargetStep(StepID)
end

function GMSystem:ShowFPS(Param1, Param2)
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "stat fps")
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "stat unit")
end

function GMSystem:LimitFrame(Param1, Param2)
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "r.VSync 0")
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "t.MaxFPS 0")
end

function GMSystem:MemReport(Param1, Param2)
  _SP.CPPUtil.UploadMemInfo()
end

function GMSystem:ExecuteMemReport(Param1, Param2)
  if _SP.IsEditor then
    return
  end
  _SP.CPPUtil.ExecuteConsoleCommand("memreport -full")
end

function GMSystem:DumpSPLoad(_Param1, _Param2)
  if UE.USPPerfDebuggerSubsystem then
    local PerfDebugger = UE.USPPerfDebuggerSubsystem.Get(_SP.GetWorld())
    if nil ~= PerfDebugger then
      PerfDebugger:DumpSPLoad()
    end
  end
end

function GMSystem:StartDumpSPLoad(_Param1, _Param2)
  _SP.Logger.LogFormat("GMSystem:StartDumpSPLoad called, USPPerfDebuggerSubsystem=%s", tostring(UE.USPPerfDebuggerSubsystem ~= nil))
  if UE.USPPerfDebuggerSubsystem then
    local PerfDebugger = UE.USPPerfDebuggerSubsystem.Get(_SP.GetWorld())
    if nil ~= PerfDebugger then
      PerfDebugger:StartDumpSPLoad()
      _SP.Logger.Log("GMSystem:StartDumpSPLoad executed")
    else
      _SP.Logger.Log("GMSystem:StartDumpSPLoad skipped: PerfDebugger is nil")
    end
  end
end

function GMSystem:StopDumpSPLoad(_Param1, _Param2)
  _SP.Logger.LogFormat("GMSystem:StopDumpSPLoad called, USPPerfDebuggerSubsystem=%s", tostring(UE.USPPerfDebuggerSubsystem ~= nil))
  if UE.USPPerfDebuggerSubsystem then
    local PerfDebugger = UE.USPPerfDebuggerSubsystem.Get(_SP.GetWorld())
    if nil ~= PerfDebugger then
      PerfDebugger:StopDumpSPLoad()
      _SP.Logger.Log("GMSystem:StopDumpSPLoad executed")
    else
      _SP.Logger.Log("GMSystem:StopDumpSPLoad skipped: PerfDebugger is nil")
    end
  end
end

function GMSystem:SendPerfEvent(eventString)
  if nil == eventString or "" == eventString then
    _SP.Logger.Log("GMSystem:SendPerfEvent skipped: eventString is empty")
    return
  end
  _SP.Logger.LogFormat("GMSystem:SendPerfEvent called, event=%s, USPPerfDebuggerSubsystem=%s", tostring(eventString), tostring(nil ~= UE.USPPerfDebuggerSubsystem))
  if UE.USPPerfDebuggerSubsystem then
    local PerfDebugger = UE.USPPerfDebuggerSubsystem.Get(_SP.GetWorld())
    if nil ~= PerfDebugger then
      PerfDebugger:SendPerfEvent(eventString)
      _SP.Logger.LogFormat("GMSystem:SendPerfEvent executed: %s", tostring(eventString))
    else
      _SP.Logger.Log("GMSystem:SendPerfEvent skipped: PerfDebugger is nil")
    end
  end
end

function GMSystem:ShowWolf(Param1, Param2)
  _SP.CPPUtil.ExecuteConsoleCommand("p.NPCFlow.NPCFlowShowWolf 1")
end

function GMSystem:JumpToPoliceOffice(Param1, Param2)
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManager then
    _SP.Logger.LogWarn(string.format("GMSystem:JumpToPoliceOffice RoleManager is nil"))
    return
  end
  local Transform = _SP.TypeConversion.NewTransform(_SP.BaseType.FVector:new(128325, 94001, 32510), _SP.BaseType.FRotator:new(0, 0, 0))
  RoleManager:TeleportCurrentCharacter(Transform, true, UE.ECameraResetMode.ResetAndClearBlend)
end

function GMSystem:JumpToCafe(Param1, Param2)
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManager then
    _SP.Logger.LogWarn(string.format("GMSystem:JumpToCafe RoleManager is nil"))
    return
  end
  local Transform = _SP.TypeConversion.NewTransform(_SP.BaseType.FVector:new(137282, 33126, 32231), _SP.BaseType.FRotator:new(0, 0, 0))
  RoleManager:TeleportCurrentCharacter(Transform, true, UE.ECameraResetMode.ResetAndClearBlend)
end

function GMSystem:StartTrace(Param1, Param2)
  if _SP.IsEditor then
    return
  end
  _SP.Logger.Log("GMSystem:StartTrace")
  local currentDate = os.date("%Y%m%d_%H%M%S")
  local command = string.format("Trace.Start")
  _SP.CPPUtil.ExecuteConsoleCommand(command)
  if _SP.PerformanceCollectionSystem then
    _SP.PerformanceCollectionSystem:StartCollectPlayerLocation(currentDate)
  end
end

function GMSystem:StopTrace(Param1, Param2)
  if _SP.IsEditor then
    return
  end
  _SP.Logger.Log("GMSystem:StopTrace")
  _SP.CPPUtil.ExecuteConsoleCommand("Trace.Stop")
  if _SP.PerformanceCollectionSystem then
    _SP.PerformanceCollectionSystem:StopCollectPlayerLocation()
  end
end

function GMSystem:RecordLLMTimeStampStart(Param1, Param2)
  _SP.Logger.LogFormat("GMSystem:RecordLLMTimeStampStart called, PerformanceCollectionSystem=%s", tostring(_SP.PerformanceCollectionSystem ~= nil))
  if _SP.PerformanceCollectionSystem then
    _SP.PerformanceCollectionSystem:RecordLLMTimeStampStart()
    _SP.Logger.Log("GMSystem:RecordLLMTimeStampStart executed")
  else
    _SP.Logger.Log("GMSystem:RecordLLMTimeStampStart skipped: PerformanceCollectionSystem is nil")
  end
end

function GMSystem:RecordLLMTimeStampEnd(Param1, Param2)
  _SP.Logger.LogFormat("GMSystem:RecordLLMTimeStampEnd called, PerformanceCollectionSystem=%s", tostring(_SP.PerformanceCollectionSystem ~= nil))
  if _SP.PerformanceCollectionSystem then
    _SP.PerformanceCollectionSystem:RecordLLMTimeStampEnd()
    _SP.Logger.Log("GMSystem:RecordLLMTimeStampEnd executed")
  else
    _SP.Logger.Log("GMSystem:RecordLLMTimeStampEnd skipped: PerformanceCollectionSystem is nil")
  end
end

function GMSystem:StartProfiler(Param1, Param2)
  _SP.CPPUtil.ExecuteConsoleCommand("MLuaProfiler.Start")
end

function GMSystem:StopProfiler(Param1, Param2)
  _SP.CPPUtil.ExecuteConsoleCommand("MLuaProfiler.Stop")
end

function GMSystem:StartGCTrace(Param1, Param2)
  _SP.CPPUtil.ExecuteConsoleCommand("GCTrace.Start")
end

function GMSystem:StopCTrace(Param1, Param2)
  _SP.CPPUtil.ExecuteConsoleCommand("GCTrace.Stop")
end

function GMSystem:SetMemReportTimer()
  if self.MemReportTimer == nil then
    _SP.CPPUtil.RemoveDir("Profiling/MemReports/", _SP.PathUtil.DirectoryType.Saved)
    _SP.CPPUtil.ExecuteConsoleCommand("memreport -full")
    self.MemReportTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent):New()
    self.MemReportTimer:Bind(self, self.OnMemReportEnd)
    self.MemReportTimer:Start(false, 5.0)
  end
end

function GMSystem:RenderAfterLoginMemReport(Param1, Param2)
  if self.MemReportTimer == nil then
    self.MemReportModel = "FreeMode"
    self.MemReportTime = "AfterLogin"
    self:SetMemReportTimer()
  end
end

function GMSystem:RenderAfterEnterMapMemReport(Param1, Param2)
  if self.MemReportTimer == nil then
    self.MemReportModel = "FreeMode"
    self.MemReportTime = "AfterEnterMap"
    self:SetMemReportTimer()
  end
end

function GMSystem:RenderAfterPlayMemReport(Param1, Param2)
  if self.MemReportTimer == nil then
    self.MemReportModel = "FreeMode"
    self.MemReportTime = "AfterPlay"
    self:SetMemReportTimer()
  end
end

function GMSystem:BattleAfterLoginMemReport(Param1, Param2)
  if self.MemReportTimer == nil then
    self.MemReportModel = "Battle"
    self.MemReportTime = "AfterLogin"
    self:SetMemReportTimer()
  end
end

function GMSystem:BattleAfterEnterMapMemReport(Param1, Param2)
  if self.MemReportTimer == nil then
    self.MemReportModel = "Battle"
    self.MemReportTime = "AfterEnterMap"
    self:SetMemReportTimer()
  end
end

function GMSystem:BattleAfterPlayMemReport(Param1, Param2)
  if self.MemReportTimer == nil then
    self.MemReportModel = "Battle"
    self.MemReportTime = "AfterPlay"
    self:SetMemReportTimer()
  end
end

function GMSystem:OnMemReportEnd()
  if self.MemReportTimer ~= nil then
    self:UploadMemReport()
    self.MemReportTimer:UnBind()
    self.MemReportTimer = nil
    self.MemReportModel = nil
    self.MemReportTime = nil
  end
end

function GMSystem:UploadMemReport()
  local function GetFileName(path)
    local lastSlashPosition = string.match(path, ".*/()")
    
    if not lastSlashPosition then
      return path
    end
    return string.sub(path, lastSlashPosition)
  end
  
  local protoFilesStr = _SP.LoadManager:FindFiles("Profiling/MemReports/", "*.memreport", _SP.PathUtil.DirectoryType.Saved)
  local splitFlag = "*"
  local current_date = os.date("%Y-%m-%d")
  local args = current_date .. "!" .. tostring(_SP.VersionUpdateManager.Version) .. "!" .. self.MemReportModel .. "!" .. self.MemReportTime
  string.gsub(protoFilesStr, "[^" .. splitFlag .. "]+", function(w)
    local fileName = GetFileName(w)
    UE.FNetExtension.SendHttpPost_CPP(w, "http://10.160.70.93:5000/MemReport?arg=" .. args .. "!" .. fileName)
  end)
  _SP.CPPUtil.RemoveDir("Profiling/MemReports/", _SP.PathUtil.DirectoryType.Saved)
end

function GMSystem:SetNetLogState(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = Param2.CheckBoxSaveValue
  if _SP.NetWork.ConnectObj then
    if CurrentValue then
      _SP.NetWork.ConnectObj:SetLogState(false)
      self.currentCheckBoxValue[Text] = false
    else
      _SP.NetWork.ConnectObj:SetLogState(true)
      self.currentCheckBoxValue[Text] = true
    end
  end
end

function GMSystem:WriteTotalMemToFile(Param1, Param2)
  local currentDate = os.date("%d-%H.%M.%S")
  local fileName = currentDate .. ".txt"
  UE.USPGameLuaFunctionLibrary.WriteTotalMemToFile(fileName)
end

function GMSystem:PrivacyAuthorization(Param1, Param2)
  _SP.TrackSystem:ProcessPrivacy(true)
end

function GMSystem:GetGPUInfo(Param1, Param2)
  local gpu = UE.FCollInfoExtension.GetGPU_CPP()
  _SP.Logger.Log("GPU Info: \n", gpu)
end

function GMSystem:SetCustomAsyncLoadingTimeLimit(Param1, Param2)
  _SP.LoadManager:SetCustomAsyncLoadingTimeLimit(tonumber(Param1))
end

function GMSystem:ResetAsyncLoadingTimeLimit(Param1, Param2)
  _SP.LoadManager:ResetAsyncLoadingTimeLimit()
end

function GMSystem:DisableLuaGCAutomation(Param1, Param2)
  local old_value = collectgarbage("isrunning")
  collectgarbage("stop")
  local new_value = collectgarbage("isrunning")
  _SP.Logger.LogFormat("GMSystem: Lua auto gc running set = %s >>> %s", tostring(old_value), tostring(new_value))
end

function GMSystem:EnableLuaGCAutomation(Param1, Param2)
  local old_value = collectgarbage("isrunning")
  collectgarbage("restart")
  local new_value = collectgarbage("isrunning")
  _SP.Logger.LogFormat("GMSystem: Lua auto gc running set = %s >>> %s", tostring(old_value), tostring(new_value))
end

function GMSystem:SetLuaGCModeToIncremental(Param1, Param2)
  local current_pause_value = collectgarbage("setpause")
  local current_stepmul_value = collectgarbage("setstepmul")
  local current_step_value = 0
  local new_pause_value = tonumber(Param1[1])
  local new_stepmul_value = tonumber(Param1[2])
  local new_step_value = tonumber(Param1[3])
  if nil == new_pause_value then
    new_pause_value = current_pause_value
  end
  if nil == new_stepmul_value then
    new_stepmul_value = current_stepmul_value
  end
  if nil == new_step_value then
    new_step_value = current_step_value
  end
  collectgarbage("incremental", new_pause_value, new_stepmul_value, new_step_value)
  _SP.Logger.LogFormat("GMSystem: Lua gc mode set to %s", "incremental")
end

function GMSystem:SetLuaGCModeToGenerational(Param1, Param2)
  collectgarbage("generational")
  _SP.Logger.LogFormat("GMSystem: Lua gc mode set to %s", "generational")
end

function GMSystem:StartLuaGCStep(Param1, Param2)
  local current_pause_value = collectgarbage("setpause")
  local current_stepmul_value = collectgarbage("setstepmul")
  local current_step_value = self.GCStepValue
  local new_pause_value = tonumber(Param1[1])
  local new_stepmul_value = tonumber(Param1[2])
  local new_step_value = tonumber(Param1[3])
  if nil == new_pause_value then
    new_pause_value = current_pause_value
  end
  if nil == new_stepmul_value then
    new_stepmul_value = current_stepmul_value
  end
  if nil ~= new_step_value then
    self.GCStepValue = new_step_value
  end
  collectgarbage("setpause", new_pause_value)
  collectgarbage("setstepmul", new_stepmul_value)
  collectgarbage("restart")
  self.StartGCStep = true
end

function GMSystem:StopLuaGCStep(Param1, Param2)
  self.StartGCStep = false
  collectgarbage("stop")
end

function GMSystem:RunLuaGCNow(Param1, Param2)
  local LuaMemCount = collectgarbage("count")
  _SP.Logger.LogFormat("Before GC: %s", tostring(LuaMemCount))
  collectgarbage("collect")
  LuaMemCount = collectgarbage("count")
  _SP.Logger.LogFormat("After GC: %s", tostring(LuaMemCount))
end

function GMSystem:SetForceGCThreshold(Param1)
  local ThresholdValue = tonumber(Param1[1]) or 0
  self.GCManager:SetForceGCThreshold(ThresholdValue)
  _SP.Logger.LogFormat("SetForceGCThreshold: %d", ThresholdValue)
end

function GMSystem:GetCommonInfo(Param1, Param2)
  local commoon_info = _SP.TrackSystem:GetCommonInfo()
  _SP.Logger.Log("Common Info: \n", commoon_info)
end

function GMSystem:GetDeviceUdid(Param1, Param2)
  local udid = _SP.TrackSystem:GetDeviceUdid()
  _SP.Logger.Log("Device Udid: ", udid)
end

function GMSystem:CallGM(Param1, Param2)
  local body = {
    cmd = Param1[1],
    params = {
      Param1[2]
    }
  }
end

function GMSystem:HotReloadData(Param1, Param2)
  if "" == Param1[1] then
    local DataTableMap = {}
    for key, value in pairs(_SP.DataManager.DataTableMap) do
      _SP.DataManager:UnLoadTable(key)
      table.insert(DataTableMap, key)
    end
    for key, value in pairs(DataTableMap) do
      _SP.DataManager:LoadTable(value)
    end
  else
    local Table = Param1[1]
    _SP.DataManager:UnLoadTable(Table)
    _SP.DataManager:LoadTable(Table)
  end
end

function GMSystem:GetSubDirs(Param1, Param2)
  _SP.DataManager:InitPatchVersion()
end

function GMSystem:TestLuaBaseType(Param1, Param2)
  local luaArray = _SP.BaseType.TArray:new()
  luaArray:Add(10)
  luaArray:Add(20)
  luaArray:Add(30)
  _SP.Logger.Log("Lua TArray:", luaArray)
  local ueArray = _SP.TypeConversion.toUEIntArray(luaArray)
  _SP.Logger.Log("UE TArray:", ueArray)
  local convertedLuaArray = _SP.TypeConversion.toLuaTArray(ueArray)
  _SP.Logger.Log("Converted Lua TArray:", convertedLuaArray)
  _SP.BaseType.testTArray()
end

function GMSystem:CharacterTeleport(Param1, Param2)
  if "" == Param1[1] then
    return
  end
  local str = tostring(Param1[1])
  local x, y, z
  x, y, z = str:match("X=([%-%.%d]+),Y=([%-%.%d]+),Z=([%-%.%d]+)")
  if not x then
    x, y, z = str:match("([%-%.%d]+)%$([%-%.%d]+)%$([%-%.%d]+)")
  end
  if not x then
    x, y, z = str:match("^([%-%.%d]+),([%-%.%d]+),([%-%.%d]+)$")
  end
  self:CharacterTeleportByXYZ(tonumber(x) or 0, tonumber(y) or 0, tonumber(z) or 0)
end

function GMSystem:CharacterTeleportNew(Param1, Param2)
  local WorldRegion = _SP.ModuleManager.CurrentModule:GetSubModule("WorldRegionModule")
  if not WorldRegion then
    return
  end
  local Transform = _SP.TypeConversion.NewTransform(_SP.BaseType.FVector:new(tonumber(Param1[1]), tonumber(Param1[2]), tonumber(Param1[3])), _SP.BaseType.FRotator:new(tonumber(Param1[4]), tonumber(Param1[5]), tonumber(Param1[6])))
  local TransmitSystem = WorldRegion:GetSubModuleSystem("TransmitSystem")
  if TransmitSystem then
    TransmitSystem:DebugTransmit(Transform)
  end
end

function GMSystem:GMTransmitByTransform(Param1, Param2)
  local TransmitModule = _SP.ModuleManager.CurrentModule:GetSubModule("TransmitSystem")
  if not TransmitModule then
    return
  end
  local Transform = _SP.TypeConversion.NewTransform(_SP.BaseType.FVector:new(tonumber(Param1[1]), tonumber(Param1[2]), tonumber(Param1[3])), _SP.BaseType.FRotator:new(tonumber(Param1[4]), tonumber(Param1[5]), tonumber(Param1[6])))
  local TransmitSystem = TransmitModule:GetSubModuleSystem("TransmitSystem")
  if TransmitSystem then
    TransmitSystem:GMTransmitByTransform(Transform)
  end
end

function GMSystem:TeleportNearestCollectObj(Param1, Param2)
  local CollecObjModule = _SP.ModuleManager.CurrentModule:GetSubModule("CollectionObjectSystem")
  if nil ~= CollecObjModule then
    local Trans = CollecObjModule:GetNearestObjTransform()
    if nil ~= Trans then
      self:CharacterTeleportNew({
        Trans.translation.x,
        Trans.translation.y,
        Trans.translation.z
      })
    end
  else
    _SP.Logger.LogWarn(string.format("GMSystem:TeleportNearestCollectObj CollectionObjectSystem is nil"))
  end
end

function GMSystem:TeleportCollectObj(Param1, Param2)
  local LocateID = tonumber(Param1[1])
  local CollecObjModule = _SP.ModuleManager.CurrentModule:GetSubModule("CollectionObjectSystem")
  if nil ~= CollecObjModule then
    local Trans = CollecObjModule:GetObjTransform(LocateID)
    if nil ~= Trans then
      self:CharacterTeleportNew({
        Trans.translation.x,
        Trans.translation.y,
        Trans.translation.z
      })
    end
  else
    _SP.Logger.LogWarn(string.format("GMSystem:TeleportCollectObj CollectionObjectSystem is nil"))
  end
end

function GMSystem:LockAllCollectObj(Param1, Param2)
  local CollecObjModule = _SP.ModuleManager.CurrentModule:GetSubModule("CollectionObjectSystem")
  if nil ~= CollecObjModule then
    CollecObjModule:TryLockAllObjects()
  end
end

function GMSystem:UnlockAllCollectObj(Param1, Param2)
  local CollecObjModule = _SP.ModuleManager.CurrentModule:GetSubModule("CollectionObjectSystem")
  if nil ~= CollecObjModule then
    CollecObjModule:TryUnlockAllObjects()
  end
end

function GMSystem:SetShowCollectionObjectID(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  local CollectObjModule = _SP.ModuleManager.CurrentModule:GetSubModule("CollectionObjectSystem")
  if nil ~= CollectObjModule then
    CollectObjModule.bShowDebugCollectObjID = not CurrentValue
  else
    _SP.Logger.Log(string.format("GMSystem:SetShowCollectionObjectID CollectionObjectSystem is nil"))
  end
end

function GMSystem:SetForceStreamCollectionObj(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  local CollectObjModule = _SP.ModuleManager.CurrentModule:GetSubModule("CollectionObjectSystem")
  if nil ~= CollectObjModule then
    CollectObjModule:SetForceStreamCollectionObj(not CurrentValue)
  else
    _SP.Logger.Log("GMSystem:SetForceStreamCollectionObj CollectionObjectSystem is nil")
  end
end

function GMSystem:SpawnCollectObjDropChest(Param1, Param2)
  local ChestTemplateID = tonumber(Param1[1]) or nil
  local CollecObjModule = _SP.ModuleManager.CurrentModule:GetSubModule("CollectionObjectSystem")
  if nil ~= CollecObjModule then
    CollecObjModule:SpawnCollectObjDropChest(ChestTemplateID)
  else
    _SP.Logger.LogWarn("GMSystem:SpawnCollectObjDropChest CollectionObjectSystem is nil")
  end
end

function GMSystem:CharacterTeleportCenter(Param1, Param2)
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManager then
    _SP.Logger.LogWarn(string.format("GMSystem:CharacterTeleport RoleManager is nil"))
    return
  end
  local Transform = _SP.TypeConversion.NewTransform(_SP.BaseType.FVector:new(-32562, 40224, 233), _SP.BaseType.FRotator:new(0, 0, 0))
  RoleManager:TeleportCurrentCharacter(Transform, true, UE.ECameraResetMode.ResetAndClearBlend)
end

function GMSystem:CharacterTeleportCenter(Param1, Param2)
  self:CharacterTeleportByXYZ(138279, 47924, 32148)
end

function GMSystem:CharacterTeleportRushNPC(Param1, Param2)
  self:CharacterTeleportByXYZ(-19217.94, 36498, 387.05)
end

function GMSystem:CharacterTeleportThinkSpaceNPC(Param1, Param2)
  self:CharacterTeleportByXYZ(-15675, 50631, 160)
end

function GMSystem:Dungeon_Debug_TeleportToWorldDungeonNPC(Param1, Param2)
  local DungeonID = tonumber(Param1[1])
  if nil == DungeonID then
    _SP.Logger.LogError("GMSystem:Dungeon_Debug_TeleportToWorldDungeonNPC DungeonID is nil")
    return
  end
  local WorldDungeonNPCTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WorldDungeonNPCTable)
  if nil == WorldDungeonNPCTable then
    _SP.Logger.LogCfgError("C_WorldDungeonNPCTable", nil, nil, "GMSystem:Dungeon_Debug_TeleportToWorldDungeonNPC WorldDungeonNPCTable is nil")
    return
  end
  local WorldDungeonNPCData
  for _, Row in pairs(WorldDungeonNPCTable) do
    if DungeonID == Row.DungeonGroupID or DungeonID == Row.DungeonID or math.floor(DungeonID / 100) == Row.DungeonGroupID then
      WorldDungeonNPCData = Row
      break
    end
  end
  if nil == WorldDungeonNPCData then
    _SP.Logger.LogCfgError("C_WorldDungeonNPCTable", DungeonID, nil, "GMSystem:Dungeon_Debug_TeleportToWorldDungeonNPC WorldDungeonNPCData is nil, DungeonID=%s", tostring(DungeonID))
    return
  end
  local FunctionalNPCTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable)
  if nil == FunctionalNPCTable then
    _SP.Logger.LogCfgError("P_FunctionalNPCTable", nil, nil, "GMSystem:Dungeon_Debug_TeleportToWorldDungeonNPC FunctionalNPCTable is nil")
    return
  end
  local FunctionalNPCData
  for _, Row in pairs(FunctionalNPCTable) do
    if Row.TemplateID == WorldDungeonNPCData.ID then
      FunctionalNPCData = Row
      break
    end
  end
  if nil == FunctionalNPCData then
    _SP.Logger.LogCfgError("P_FunctionalNPCTable", WorldDungeonNPCData.ID, nil, "GMSystem:Dungeon_Debug_TeleportToWorldDungeonNPC FunctionalNPCData is nil, TemplateID=%s", tostring(WorldDungeonNPCData.ID))
    return
  end
  local Position = FunctionalNPCData.Position
  self:CharacterTeleportNew({
    Position.x,
    Position.y,
    Position.z
  })
end

function GMSystem:CharacterTeleportByXYZ(X, Y, Z)
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManager then
    _SP.Logger.LogWarn(string.format("GMSystem:CharacterTeleport RoleManager is nil"))
    return
  end
  local Transform = _SP.TypeConversion.NewTransform(_SP.BaseType.FVector:new(X, Y, Z), _SP.BaseType.FRotator:new(0, 0, 0))
  RoleManager:TeleportCurrentCharacter(Transform, true, UE.ECameraResetMode.ResetAndClearBlend)
end

function GMSystem:TeleportToFunctionalNPC(Param1, Param2)
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManager then
    _SP.Logger.LogWarn(string.format("GMSystem:TeleportToFunctionalNPC RoleManager is nil"))
    return
  end
  local WorldRegion = _SP.ModuleManager.CurrentModule:GetSubModule("WorldRegionModule")
  if nil == WorldRegion then
    _SP.Logger.LogWarn(string.format("GMSystem:TeleportToFunctionalNPC WorldRegionModule is nil"))
    return
  end
  local FunctionalNPCTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable)
  local NPCID = tonumber(Param1[1])
  local FunctionalNPCData = FunctionalNPCTable[NPCID]
  if nil == FunctionalNPCData then
    _SP.Logger.LogCfgError("P_FunctionalNPCTable", NPCID, nil, "GMSystem:TeleportToFunctionalNPC FunctionalNPCData is nil, ID=%s", tostring(NPCID))
    return
  end
  local CurrentWorldID = WorldRegion:GetCurrentWorldID()
  local NPCWorldID = WorldRegion:GetWorldID(FunctionalNPCData.MapID)
  if CurrentWorldID ~= NPCWorldID then
    _SP.Logger.Log(string.format("GMSystem:TeleportToFunctionalNPC, WorldID not equal, don't teleport"))
    return
  end
  local radius = 200
  local angle = math.random() * 2 * math.pi
  local X = radius * math.cos(angle)
  local Y = radius * math.sin(angle)
  local TargetLoc = FunctionalNPCData.Position + _SP.BaseType.FVector:new(X, Y, 0)
  local Transform = _SP.TypeConversion.NewTransform(TargetLoc, FunctionalNPCData.Rotation)
  RoleManager:TeleportCurrentCharacter(Transform, true, UE.ECameraResetMode.ResetAndClearBlend)
end

function GMSystem:TeleportToTeleportPoint(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input TeleportPointID"))
    return
  end
  local TeleportPointID = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.WorldRegionModule:TravelToTeleportPoint(TeleportPointID)
end

function GMSystem:SuicideNormal(Param1, Param2)
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil ~= RoleManager then
    RoleManager:K2_Debug_KillCurrentCharacter(PLAYER_DEATH_ATTACK_INFO_BGID_NET_INDEX)
  end
end

function GMSystem:SuicideBeHit(Param1, Param2)
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil ~= RoleManager then
    RoleManager:K2_Debug_KillCurrentCharacter(PLAYER_DEATH_BE_HIT_ATTACK_INFO_BGID_NET_INDEX)
  end
end

function GMSystem:SuicideKnockup(Param1, Param2)
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil ~= RoleManager then
    RoleManager:K2_Debug_KillCurrentCharacter(PLAYER_DEATH_KNOCKUP_ATTACK_INFO_BGID_NET_INDEX)
  end
end

function GMSystem:Debug_AddGMAffix(Param1, Param2)
  local CharacterID = tonumber(Param1[1])
  local AffixID = tonumber(Param1[2])
  if nil == CharacterID then
    CharacterID = _SP.ModuleManager.CurrentModule.SubModules.RoleManager.SubSystems.CharacterOperatorSystem:GetCurRoleID()
  end
  if nil == AffixID then
    _SP.Logger.LogWarn(string.format("GMSystem:Debug_AddGMAffix AffixID is nil"))
  end
  _SP.ModuleManager.CurrentModule.SubModules.Affix:Debug_AddGMAffix(CharacterID, AffixID)
  _SP.Logger.LogFormat("GMSystem:Debug_AddGMAffix CharacterID = %q, AffixID = %q", CharacterID, AffixID)
end

function GMSystem:Affinity_ReadStage(Param1)
  local CharacterUID = tonumber(Param1[1])
  local ReadStage = tonumber(Param1[2])
  if not CharacterUID or CharacterUID <= 0 then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_ReadStage invalid CharacterUID:%s", tostring(Param1[1]))
    return
  end
  self.AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  if not self.AffinityModule then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_ReadStage AffinityModule is nil")
    return
  end
  _SP.Logger.LogFormat("[AffinityGM] GMSystem:Affinity_ReadStage CharacterUID:%d ReadStage:%d", CharacterUID, ReadStage or 0)
  self.AffinityModule:ReqReadStage(CharacterUID, ReadStage or 0)
end

function GMSystem:Affinity_ReadIntel(Param1)
  local CharacterUID = tonumber(Param1[1])
  if not CharacterUID or CharacterUID <= 0 then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_ReadIntel invalid CharacterUID:%s", tostring(Param1[1]))
    return
  end
  local IntelIDs = {}
  for Index = 2, #Param1 do
    local ID = tonumber(Param1[Index])
    if ID then
      IntelIDs[#IntelIDs + 1] = ID
    end
  end
  self.AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  if not self.AffinityModule then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_ReadIntel AffinityModule is nil")
    return
  end
  _SP.Logger.LogFormat("[AffinityGM] GMSystem:Affinity_ReadIntel CharacterUID:%d count:%d", CharacterUID, #IntelIDs)
  self.AffinityModule:ReqReadIntel(CharacterUID, IntelIDs)
end

function GMSystem:Affinity_ReadVoice(Param1)
  local CharacterUID = tonumber(Param1[1])
  if not CharacterUID or CharacterUID <= 0 then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_ReadVoice invalid CharacterUID:%s", tostring(Param1[1]))
    return
  end
  local VoiceIDs = {}
  for Index = 2, #Param1 do
    local ID = tonumber(Param1[Index])
    if ID then
      VoiceIDs[#VoiceIDs + 1] = ID
    end
  end
  self.AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  if not self.AffinityModule then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_ReadVoice AffinityModule is nil")
    return
  end
  _SP.Logger.LogFormat("[AffinityGM] GMSystem:Affinity_ReadVoice CharacterUID:%d count:%d", CharacterUID, #VoiceIDs)
  self.AffinityModule:ReqReadVoice(CharacterUID, VoiceIDs)
end

function GMSystem:Affinity_ReadMemoirPhoto(Param1)
  local CharacterUID = tonumber(Param1[1])
  if not CharacterUID or CharacterUID <= 0 then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_ReadMemoirPhoto invalid CharacterUID:%s", tostring(Param1[1]))
    return
  end
  local MemoirPhotoIDs = {}
  for Index = 2, #Param1 do
    local ID = tonumber(Param1[Index])
    if ID then
      MemoirPhotoIDs[#MemoirPhotoIDs + 1] = ID
    end
  end
  self.AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  if not self.AffinityModule then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_ReadMemoirPhoto AffinityModule is nil")
    return
  end
  _SP.Logger.LogFormat("[AffinityGM] GMSystem:Affinity_ReadMemoirPhoto CharacterUID:%d count:%d", CharacterUID, #MemoirPhotoIDs)
  self.AffinityModule:ReqReadMemoirPhoto(CharacterUID, MemoirPhotoIDs)
end

function GMSystem:Affinity_ClearAppointmentRead()
  self.AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  if not self.AffinityModule then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_ClearAppointmentRead AffinityModule is nil")
    return
  end
  local bSuccess = self.AffinityModule:ClearAllAppointmentRead()
  _SP.Logger.LogFormat("[AffinityGM] GMSystem:Affinity_ClearAppointmentRead success:%s", tostring(bSuccess))
end

function GMSystem:Affinity_PrintRedPointInfo(Param1)
  local CharacterUID = tonumber(Param1[1])
  if not CharacterUID or CharacterUID <= 0 then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_PrintRedPointInfo invalid CharacterUID:%s", tostring(Param1[1]))
    return
  end
  self.AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  if not self.AffinityModule then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_PrintRedPointInfo AffinityModule is nil")
    return
  end
  local RedPointInfo = self.AffinityModule:GetAffinityRedPointInfo(CharacterUID)
  if not RedPointInfo then
    _SP.Logger.LogFormat("[AffinityGM] GMSystem:Affinity_PrintRedPointInfo CharacterUID:%d no RedPointInfo", CharacterUID)
    return
  end
  _SP.Logger.LogFormat("[AffinityGM] GMSystem:Affinity_PrintRedPointInfo CharacterUID:%d ReadStage:%d Intel:%s Voice:%s CoupleAction:%s Memoir:%s", CharacterUID, RedPointInfo.ReadStage or 0, table.concat(RedPointInfo.ReadIntelIDs or {}, ","), table.concat(RedPointInfo.ReadVoiceIDs or {}, ","), table.concat(RedPointInfo.CompletedCoupleActionIDs or {}, ","), table.concat(RedPointInfo.ReadMemoirPhotos or {}, ","))
end

function GMSystem:AffinityInvite_ClearAllLocationRead()
  local Invite = _SP.ModuleManager.CurrentModule:GetSubModule("AffinityInvite")
  if not Invite then
    _SP.Logger.LogWarn("[AffinityInviteGM] GMSystem:AffinityInvite_ClearAllLocationRead module unavailable")
    return false
  end
  local bSuccess = Invite:ClearAllInviteLocationRead()
  _SP.Logger.LogFormat("[AffinityInviteGM] ClearAllLocationRead success:%s", tostring(bSuccess))
  return bSuccess
end

function GMSystem:Affinity_ToggleRedDotDebugLog(Param1, Param2)
  local Text = Param2 and Param2.cmdInfo and Param2.cmdInfo.Text
  local CurrentValue = Text and self.currentCheckBoxValue[Text]
  local bEnable = not CurrentValue
  local AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  if not AffinityModule then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_ToggleRedDotDebugLog AffinityModule is nil")
    return
  end
  local RedDotSys = AffinityModule:GetSubModuleSystem("AffinityRedDot")
  if RedDotSys then
    RedDotSys:SetRedDotDebugLog(bEnable)
  end
end

function GMSystem:Affinity_RequestMemoirEventList()
  local AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  if not AffinityModule then
    _SP.Logger.LogWarn("[AffinityData][Memoir] Affinity module is nil")
    return
  end
  AffinityModule:ReqMemoirEventList()
  _SP.Logger.LogFormat("[AffinityData][Memoir] GM requested memoir event list")
end

function GMSystem:Affinity_ReadMemoirEvent(Param1)
  local CharacterUID = tonumber(Param1[1])
  local RecordID = tonumber(Param1[2])
  if not (CharacterUID and not (CharacterUID <= 0) and 0 == CharacterUID % 1 and RecordID) or RecordID <= 0 or 0 ~= RecordID % 1 then
    _SP.Logger.LogWarn("[AffinityData][Memoir] invalid read memoir event CharacterUID:%s RecordID:%s", tostring(Param1[1]), tostring(Param1[2]))
    return
  end
  local AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  if not AffinityModule then
    _SP.Logger.LogWarn("[AffinityData][Memoir] Affinity module is nil")
    return
  end
  AffinityModule:ReqReadMemoirEvent(CharacterUID, {RecordID})
  _SP.Logger.LogFormat("[AffinityData][Memoir] GM read memoir event CharacterUID:%d RecordID:%d", CharacterUID, RecordID)
end

function GMSystem:Affinity_SetMemoirFavorite(Param1)
  local CharacterUID = tonumber(Param1[1])
  local RecordID = tonumber(Param1[2])
  local Favorite = tonumber(Param1[3])
  if not (CharacterUID and not (CharacterUID <= 0) and 0 == CharacterUID % 1 and RecordID) or RecordID <= 0 or 0 ~= RecordID % 1 or 0 ~= Favorite and 1 ~= Favorite then
    _SP.Logger.LogWarn("[AffinityData][Memoir] invalid memoir favorite CharacterUID:%s RecordID:%s Favorite:%s", tostring(Param1[1]), tostring(Param1[2]), tostring(Param1[3]))
    return
  end
  local AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  if not AffinityModule then
    _SP.Logger.LogWarn("[AffinityData][Memoir] Affinity module is nil")
    return
  end
  AffinityModule:ReqMemoirFavorite(CharacterUID, RecordID, 1 == Favorite)
  _SP.Logger.LogFormat("[AffinityData][Memoir] GM memoir favorite CharacterUID:%d RecordID:%d Favorite:%d", CharacterUID, RecordID, Favorite)
end

function GMSystem:Affinity_LogMemoirEvent(Event)
  _SP.Logger.LogFormat("[AffinityData][Memoir] MemoirEvent CharacterUID:%d CharacterID:%d RecordID:%d EventType:%d Param:%d CreateTime:%d CompanionDays:%d TitleID:%d ContentID:%d Favorite:%s Read:%s", Event.CharacterUID or 0, Event.CharacterID or 0, Event.RecordID or 0, Event.EventType or 0, Event.Param or 0, Event.CreateTime or 0, Event.CompanionDays or 0, Event.TitleID or 0, Event.ContentID or 0, tostring(Event.bFavorite), tostring(Event.bRead))
end

function GMSystem:Affinity_PrintMemoirEvents(Param1)
  local CharacterUID = tonumber(Param1[1])
  if not CharacterUID or CharacterUID <= 0 or 0 ~= CharacterUID % 1 then
    _SP.Logger.LogWarn("[AffinityData][Memoir] invalid memoir CharacterUID:%s", tostring(Param1[1]))
    return
  end
  local AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  if not AffinityModule then
    _SP.Logger.LogWarn("[AffinityData][Memoir] Affinity module is nil")
    return
  end
  local Events = AffinityModule:GetMemoirEventsByCharacterUID(CharacterUID)
  _SP.Logger.LogFormat("[AffinityData][Memoir] memoir events CharacterUID:%d Count:%d Unread:%s", CharacterUID, #Events, tostring(AffinityModule:HasUnreadMemoirEvent(CharacterUID)))
  for _, Event in ipairs(Events) do
    self:Affinity_LogMemoirEvent(Event)
  end
end

function GMSystem:Affinity_PrintAllMemoirEvents()
  local AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  if not AffinityModule then
    _SP.Logger.LogWarn("[AffinityData][Memoir] Affinity module is nil")
    return
  end
  local AffinityDataMap = AffinityModule:GetAllAffinityDataMap()
  local CharacterCount = 0
  for CharacterUID in pairs(AffinityDataMap or {}) do
    CharacterCount = CharacterCount + 1
    self:Affinity_PrintMemoirEvents({CharacterUID})
  end
  _SP.Logger.LogFormat("[AffinityData][Memoir] printed memoir events for %d affinity characters", CharacterCount)
end

function GMSystem:Debug_AddGMAffix_Immediate(Param1, Param2)
  local AffixID = tonumber(Param1[1])
  if nil == AffixID then
    _SP.Logger.LogWarn(string.format("GMSystem:Debug_AddGMAffix_Immediate AffixID is nil"))
  end
  local RoleManagerSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManagerSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:EnableTaskLayerID RoleManagerSystem is nil"))
    return
  end
  if RoleManagerSystem:GM_ForceAddAffixToCurrentCharacter(AffixID) then
    _SP.Logger.LogFormat("GMSystem:Debug_AddGMAffix_Immediate success, AffixID = %q", AffixID)
  else
    _SP.Logger.LogWarn(string.format("GMSystem:Debug_AddGMAffix_Immediate Add Affix Failed!"))
  end
end

function GMSystem:Debug_ClearGMAffix(Param1, Param2)
  local CharacterID = tonumber(Param1[1])
  if nil == CharacterID then
    _SP.Logger.LogWarn(string.format("GMSystem:Debug_ClearGMAffix CharacterID is nil"))
  end
  _SP.ModuleManager.CurrentModule.SubModules.Affix:Debug_ClearGMAffix(CharacterID)
  _SP.Logger.LogFormat("GMSystem:Debug_ClearGMAffix CharacterID = %q", CharacterID)
end

function GMSystem:Attribute_ChangeCharacterBattleAttribute(Param1, Param2)
  if "" == Param1[1] then
    return
  end
  if _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModule.SubModules.BattleAttribute and _SP.ModuleManager.CurrentModule.SubModules.BattleAttribute.SubSystems.DebugData then
    local SplitArray = _SP.SPUtil.split(Param1[1], ",")
    local CharacterAttributeInfo = {
      character_id = tonumber(SplitArray[1]),
      AttributeType = SplitArray[2],
      Mod_Additive = tonumber(SplitArray[3]),
      Mod_Multi = tonumber(SplitArray[4])
    }
    _SP.ModuleManager.CurrentModule.SubModules.BattleAttribute.SubSystems.DebugData:Debug_ChangeCharacterBattleAttribute(CharacterAttributeInfo)
  end
end

function GMSystem:Attribute_MonsterStunToLimit(Param1, Param2)
  local MonsterManageSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPMonsterManageSystem.StaticClass())
  if nil == MonsterManageSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:MonsterManageSystem is nil"))
    return
  end
  MonsterManageSystem:K2_Debug_StunToLimit()
end

function GMSystem:Attribute_ChangeMonstersBattleAttribute(Param1, Param2)
  if "" == Param1[1] then
    return
  end
  local MonsterManageSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPMonsterManageSystem.StaticClass())
  if nil == MonsterManageSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:MonsterManageSystem is nil"))
    return
  end
  local SplitArray = _SP.SPUtil.split(Param1[1], ",")
  local AttributeType = SplitArray[1]
  local Mod_Additive = tonumber(SplitArray[2])
  local Mod_Multi = tonumber(SplitArray[3])
  MonsterManageSystem:K2_Debug_ChangeAttribute(AttributeType, Mod_Additive, Mod_Multi)
end

function GMSystem:Attribute_Debug_ChangeCharacterAttackToMAX(Param1, Param2)
  if _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModule.SubModules.BattleAttribute and _SP.ModuleManager.CurrentModule.SubModules.BattleAttribute.SubSystems.DebugData then
    _SP.ModuleManager.CurrentModule.SubModules.BattleAttribute.SubSystems.DebugData:Attribute_Debug_ChangeCharacterAttackToMAX()
  end
end

function GMSystem:Attribute_Debug_RevertCharacterAttackToMAX(Param1, Param2)
  if _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModule.SubModules.BattleAttribute and _SP.ModuleManager.CurrentModule.SubModules.BattleAttribute.SubSystems.DebugData then
    _SP.ModuleManager.CurrentModule.SubModules.BattleAttribute.SubSystems.DebugData:Attribute_Debug_RevertCharacterAttackToMAX()
  end
end

function GMSystem:DrawDebugSphereFromPlayer_Keep(Param1, Param2)
  if nil == Param1 then
    return
  end
  local Distance = tonumber(Param1[1] or 0)
  UE.USPGameDebugDrawHelper.DrawSphereToPlayerActor(_SP.GetWorld(), Distance, true, 0)
end

function GMSystem:DrawDebugSphereFromPlayer(Param1, Param2)
  if nil == Param1 then
    return
  end
  local Distance = tonumber(Param1[1] or 0)
  local Time = tonumber(Param1[2] or 0)
  UE.USPGameDebugDrawHelper.DrawSphereToPlayerActor(_SP.GetWorld(), Distance, false, Time)
end

function GMSystem:TraceEverythingFromCamera(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  UE.USPGameDebugDrawHelper.TraceEverythingFromCamera(_SP.GetWorld(), not CurrentValue)
end

function GMSystem:Attribute_Debug_RaiseCharacterAttack(Param1, Param2)
  local Value = tonumber(Param1[1])
  if nil == Value then
    Value = 500
  end
  if _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModule.SubModules.BattleAttribute and _SP.ModuleManager.CurrentModule.SubModules.BattleAttribute.SubSystems.DebugData and _SP.ModuleManager.CurrentModule.SubModules.RoleManager and _SP.ModuleManager.CurrentModule.SubModules.RoleManager.SubSystems.CharacterOperatorSystem then
    local CurrentRoleIndex = _SP.ModuleManager.CurrentModule.SubModules.RoleManager.SubSystems.CharacterOperatorSystem:GetCurRoleIndex()
    local teamData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData
    local CharacterIDs = teamData:GetCurrentTeamCharacterIDs()
    local CharacterID = CharacterIDs[CurrentRoleIndex]
    if CharacterID then
      _SP.ModuleManager.CurrentModule.SubModules.BattleAttribute.SubSystems.DebugData:Attribute_Debug_RaiseCharacterAttack(CharacterID, Value)
    else
      _SP.Logger.LogWarn(string.format("GMSystem:Attribute_Debug_RaiseCharacterAttack role index %q is nil", CurrentRoleIndex))
    end
  end
end

function GMSystem:Attribute_Debug_ReduceCharacterAttack(Param1, Param2)
  local Value = tonumber(Param1[1])
  if nil == Value then
    Value = 500
  end
  if _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModule.SubModules.BattleAttribute and _SP.ModuleManager.CurrentModule.SubModules.BattleAttribute.SubSystems.DebugData and _SP.ModuleManager.CurrentModule.SubModules.RoleManager and _SP.ModuleManager.CurrentModule.SubModules.RoleManager.SubSystems.CharacterOperatorSystem then
    local CurrentRoleIndex = _SP.ModuleManager.CurrentModule.SubModules.RoleManager.SubSystems.CharacterOperatorSystem:GetCurRoleIndex()
    local teamData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData
    local CharacterIDs = teamData:GetCurrentTeamCharacterIDs()
    local CharacterID = CharacterIDs[CurrentRoleIndex]
    if CharacterID then
      _SP.ModuleManager.CurrentModule.SubModules.BattleAttribute.SubSystems.DebugData:Attribute_Debug_ReduceCharacterAttack(CharacterID, Value)
    else
      _SP.Logger.LogWarn(string.format("GMSystem:Attribute_Debug_RaiseCharacterAttack role index %q is nil", CurrentRoleIndex))
    end
  end
end

function GMSystem:Attribute_Debug_RaiseCharacterHP(Param1, Param2)
  local Value = tonumber(Param1[1])
  if nil == Value then
    Value = 2000
  end
  if _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModule.SubModules.BattleAttribute and _SP.ModuleManager.CurrentModule.SubModules.BattleAttribute.SubSystems.DebugData and _SP.ModuleManager.CurrentModule.SubModules.RoleManager and _SP.ModuleManager.CurrentModule.SubModules.RoleManager.SubSystems.CharacterOperatorSystem then
    local CurrentRoleIndex = _SP.ModuleManager.CurrentModule.SubModules.RoleManager.SubSystems.CharacterOperatorSystem:GetCurRoleIndex()
    local teamData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData
    local CharacterIDs = teamData:GetCurrentTeamCharacterIDs()
    local CharacterID = CharacterIDs[CurrentRoleIndex]
    if CharacterID then
      _SP.ModuleManager.CurrentModule.SubModules.BattleAttribute.SubSystems.DebugData:Attribute_Debug_RaiseCharacterHP(CharacterID, Value)
    else
      _SP.Logger.LogWarn(string.format("GMSystem:Attribute_Debug_RaiseCharacterHP role index %q is nil", CurrentRoleIndex))
    end
  end
end

function GMSystem:Attribute_Debug_RaiseCharacterMAXHP(Param1, Param2)
  local Value = tonumber(Param1[1])
  if nil == Value then
    Value = 2000
  end
  if _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModule.SubModules.BattleAttribute and _SP.ModuleManager.CurrentModule.SubModules.BattleAttribute.SubSystems.DebugData and _SP.ModuleManager.CurrentModule.SubModules.RoleManager and _SP.ModuleManager.CurrentModule.SubModules.RoleManager.SubSystems.CharacterOperatorSystem then
    local CurrentRoleIndex = _SP.ModuleManager.CurrentModule.SubModules.RoleManager.SubSystems.CharacterOperatorSystem:GetCurRoleIndex()
    local teamData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData
    local CharacterIDs = teamData:GetCurrentTeamCharacterIDs()
    local CharacterID = CharacterIDs[CurrentRoleIndex]
    if CharacterID then
      _SP.ModuleManager.CurrentModule.SubModules.BattleAttribute.SubSystems.DebugData:Attribute_Debug_RaiseCharacterMAXHP(CharacterID, Value)
    else
      _SP.Logger.LogWarn(string.format("GMSystem:Attribute_Debug_RaiseCharacterMAXHP role index %q is nil", CurrentRoleIndex))
    end
  end
end

function GMSystem:Attribute_Debug_ReduceCharacterHP(Param1, Param2)
  local Value = tonumber(Param1[1])
  if nil == Value then
    Value = 2000
  end
  local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if nil == GameSystemManager then
    _SP.Logger.LogError("GMSystem:Attribute_Debug_ReduceCharacterHP GameSystemManager is nil")
    return
  end
  local RoleManager = GameSystemManager:GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManager then
    _SP.Logger.LogError("GMSystem:Attribute_Debug_ReduceCharacterHP RoleManager is nil")
    return
  end
  local CurrentCharacter = RoleManager:Ca_GetCurrentCharacter()
  if nil == CurrentCharacter then
    _SP.Logger.LogError("GMSystem:Attribute_Debug_ReduceCharacterHP CurrentCharacter is nil")
    return
  end
  RoleManager:K2_Debug_ReduceHP(CurrentCharacter, Value, GM_REDUCE_HP_ATTACK_INFO_BGID_NET_INDEX)
end

function GMSystem:Attribute_Debug_ChangeCharacterDEFToMAX(Param1, Param2)
  if _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModule.SubModules.BattleAttribute and _SP.ModuleManager.CurrentModule.SubModules.BattleAttribute.SubSystems.DebugData then
    _SP.ModuleManager.CurrentModule.SubModules.BattleAttribute.SubSystems.DebugData:Attribute_Debug_ChangeCharacterDEFToMAX()
  end
end

function GMSystem:SpawnFunctionalNPC(Params)
  local TemplateID = tonumber(Params[1])
  local NPCType = tonumber(Params[2])
  local NPCInfoID = tonumber(Params[3]) or 0
  local ID = tonumber(Params[4])
  local RoleManagerSubModule = _SP.ModuleManager.CurrentModule:GetSubModule("RoleManager")
  local X, Y, Z = RoleManagerSubModule:GetCurrentCharacterFeetLocation()
  local FootLocation = _SP.TypeConversion.toUEVector(_SP.BaseType.FVector:new(X, Y, Z))
  local PlayerRot = RoleManagerSubModule:GetCharacterTransform().Rotation:ToRotator()
  local SpawnLocation = FootLocation + PlayerRot:GetForwardVector() * 200
  SpawnLocation = _SP.BaseType.FVector:new(SpawnLocation.X, SpawnLocation.Y, SpawnLocation.Z)
  local SpawnRot = _SP.BaseType.FRotator:new(PlayerRot.Pitch, PlayerRot.Yaw + 180, PlayerRot.Roll)
  local TempNPCData = {}
  TempNPCData.TemplateID = TemplateID
  TempNPCData.ID = ID
  TempNPCData.StartState = 0
  TempNPCData.Position = SpawnLocation
  TempNPCData.Rotation = SpawnRot
  TempNPCData.Type = NPCType
  TempNPCData.NPCInfoID = NPCInfoID
  local FunctionalNPC = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  local FunctionalNPCSystem = FunctionalNPC:GetSubModuleSystem("FunctionalNPC")
  FunctionalNPCSystem.ExtraFunctionalNPCList[ID] = TempNPCData
  FunctionalNPCSystem:UpdateInstanceStateCache(ID, UE.ESPLEInstancesState.Load)
  FunctionalNPCSystem:HandleSingleInstanceStateChange(UE.ESPLEInstancesState.Load, TempNPCData, false)
  FunctionalNPCSystem:UpdateInstanceStateCache(ID, UE.ESPLEInstancesState.Active)
  FunctionalNPCSystem:HandleSingleInstanceStateChange(UE.ESPLEInstancesState.Active, TempNPCData, false)
end

function GMSystem:SetNPCState(Params)
  local NPCInstanceID = tonumber(Params[1])
  local TargetState = tonumber(Params[2])
  local FunctionalNPC = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  FunctionalNPC:SetNPCState(NPCInstanceID, TargetState)
end

function GMSystem:GetNPCDataByServer(Param1, Param2)
  local FunctionalNPC = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  if FunctionalNPC then
    FunctionalNPC.bNPCDataByServer = not Param2.CheckBoxSaveValue
  end
end

function GMSystem:GetNPCMonsterDataByServer(Param1, Param2)
  local NPCMonster = _SP.ModuleManager.CurrentModule:GetSubModule("NPCMonster")
  if NPCMonster then
    NPCMonster.bNPCDataByServer = not Param2.CheckBoxSaveValue
  end
end

function GMSystem:BillboardEnableDebug(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  local FunctionalNPC = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  FunctionalNPC.SubSystems.BillboardInfoSystem:DebugSetPrintState(CurrentValue)
end

function GMSystem:ShowRegionEffectDebug(Param1, Param2)
  local FunctionalNPC = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  FunctionalNPC.SubSystems.RegionEffectSystem.DrawDebugLine = not FunctionalNPC.SubSystems.RegionEffectSystem.DrawDebugLine
end

function GMSystem:EnableTaskLayerID(Params)
  self.RawFunctionalNPCTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable)
  local TaskLayerID = tonumber(Params[1])
  local CharacterIndex = tonumber(Params[2])
  if nil == CharacterIndex then
    CharacterIndex = -1
  end
  local RoleManagerSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManagerSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:EnableTaskLayerID RoleManagerSystem is nil"))
    return
  end
  RoleManagerSystem:K2_Debug_ChangeCharacterSkillTaskLayerID(TaskLayerID, CharacterIndex, true)
end

function GMSystem:DisableTaskLayerID(Params)
  self.RawFunctionalNPCTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable)
  local TaskLayerID = tonumber(Params[1])
  local CharacterIndex = tonumber(Params[2])
  if nil == CharacterIndex then
    CharacterIndex = -1
  end
  local RoleManagerSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManagerSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:EnableTaskLayerID RoleManagerSystem is nil"))
    return
  end
  RoleManagerSystem:K2_Debug_ChangeCharacterSkillTaskLayerID(TaskLayerID, CharacterIndex, false)
end

function GMSystem:Attribute_Debug_ChargeUltimate(Param1, Param2)
  local RoleManagerSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManagerSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:RoleManagerSystem is nil"))
    return
  end
  RoleManagerSystem:K2_Debug_ChargeUltimate()
end

function GMSystem:Attribute_Debug_SetUltimateEnergyRecoverMultiplier(Param1, Param2)
  local Multiplier = math.max(tonumber(Param1 and Param1[1]) or 1, 0)
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.Attack.UltimateEnergyRecoverMultiplier " .. tostring(Multiplier))
end

function GMSystem:Attribute_Debug_UnlimitedUltimate(Param1, Param2)
  local RoleManagerSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManagerSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:RoleManagerSystem is nil"))
    return
  end
  RoleManagerSystem:K2_Debug_UnlimitedUltimate(true)
end

function GMSystem:Attribute_Debug_RaiseCharacterStunAdd(Param1, Param2)
  local Value = tonumber(Param1[1])
  if nil == Value then
    Value = 90000
  end
  if _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModule.SubModules.BattleAttribute and _SP.ModuleManager.CurrentModule.SubModules.BattleAttribute.SubSystems.DebugData and _SP.ModuleManager.CurrentModule.SubModules.RoleManager and _SP.ModuleManager.CurrentModule.SubModules.RoleManager.SubSystems.CharacterOperatorSystem then
    local CurrentRoleIndex = _SP.ModuleManager.CurrentModule.SubModules.RoleManager.SubSystems.CharacterOperatorSystem:GetCurRoleIndex()
    local teamData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData
    local CharacterIDs = teamData:GetCurrentTeamCharacterIDs()
    local CharacterID = CharacterIDs[CurrentRoleIndex]
    if CharacterID then
      _SP.ModuleManager.CurrentModule.SubModules.BattleAttribute.SubSystems.DebugData:Attribute_Debug_RaiseCharacterStunAdd(CharacterID, Value)
    else
      _SP.Logger.LogWarn(string.format("GMSystem:Attribute_Debug_RaiseCharacterStunAdd role index %q is nil", CurrentRoleIndex))
    end
  end
end

function GMSystem:Attribute_Debug_ReduceCharacterStunAdd(Param1, Param2)
  local Value = tonumber(Param1[1])
  if nil == Value then
    Value = 90000
  end
  if _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModule.SubModules.BattleAttribute and _SP.ModuleManager.CurrentModule.SubModules.BattleAttribute.SubSystems.DebugData and _SP.ModuleManager.CurrentModule.SubModules.RoleManager and _SP.ModuleManager.CurrentModule.SubModules.RoleManager.SubSystems.CharacterOperatorSystem then
    local CurrentRoleIndex = _SP.ModuleManager.CurrentModule.SubModules.RoleManager.SubSystems.CharacterOperatorSystem:GetCurRoleIndex()
    local teamData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData
    local CharacterIDs = teamData:GetCurrentTeamCharacterIDs()
    local CharacterID = CharacterIDs[CurrentRoleIndex]
    if CharacterID then
      _SP.ModuleManager.CurrentModule.SubModules.BattleAttribute.SubSystems.DebugData:Attribute_Debug_ReduceCharacterStunAdd(CharacterID, Value)
    else
      _SP.Logger.LogWarn(string.format("GMSystem:Attribute_Debug_RaiseCharacterStunAdd role index %q is nil", CurrentRoleIndex))
    end
  end
end

function GMSystem:Debug_AllCharacterNearDeath(Param1, Param2)
  if _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule and _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData and _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.CharacterData then
    local teamData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData
    local CharacterIDs = teamData:GetCurrentTeamCharacterIDs()
    for _, CharacterID in pairs(CharacterIDs) do
      _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.CharacterData:SetCharacterHPPercentage(CharacterID, 10)
    end
  end
end

function GMSystem:SkillGrowth_Debug_UpdateSkillGroupLevel(Param1, Param2)
  Param1 = Param1 or {}
  local inst_id = tonumber(Param1[1])
  local skill_group_id = tonumber(Param1[2])
  local level = tonumber(Param1[3])
  if nil == skill_group_id or nil == level then
    local packed_params = Param1[1]
    if type(packed_params) == "string" and "" ~= packed_params then
      local split_array = _SP.SPUtil.split(packed_params, ",")
      if #split_array >= 3 then
        inst_id = tonumber(split_array[1])
        skill_group_id = tonumber(split_array[2])
        level = tonumber(split_array[3])
      end
    end
  end
  if nil == inst_id or nil == skill_group_id or nil == level then
    _SP.Logger.LogWarn("[SkillGrowth_Debug_UpdateSkillGroupLevel] \229\143\130\230\149\176\229\186\148\228\184\186 InstID\227\128\129SkillGroupID\227\128\129Level")
    return
  end
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local PlayerDetailDataModule = CurrentModule and CurrentModule.SubModules and CurrentModule.SubModules.PlayerDetailDataModule
  local TalentData = PlayerDetailDataModule and PlayerDetailDataModule.SubSystems and PlayerDetailDataModule.SubSystems.TalentData
  if nil == TalentData then
    _SP.Logger.LogWarn("[SkillGrowth_Debug_UpdateSkillGroupLevel] TalentData \228\184\141\229\173\152\229\156\168")
    return
  end
  TalentData:GM_UpdateSkillGroupLevel(inst_id, skill_group_id, level)
end

function GMSystem:Absorb_DrawTraceRange(Param1, ExtraParam)
  if _SP.ModuleManager.CurrentModule.SubModules.FocusSubModule == nil then
    return
  end
  _SP.ModuleManager.CurrentModule.SubModules.FocusSubModule:SetDebugEnable(not ExtraParam.CheckBoxSaveValue)
end

function GMSystem:PrintTalentNodeInfo(Param1, Param2)
  local id = tonumber(Param1[1])
  local node_id = tonumber(Param1[2])
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TalentData:GM_PrintTalentNodeInfo(id, node_id)
end

function GMSystem:RequestTalentNodeLevelUp(Param1, Param2)
  local id = tonumber(Param1[1])
  local node_id = tonumber(Param1[2])
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TalentData:GM_RequestTalentLevelUp(id, node_id)
end

function GMSystem:GMActiveConstellation(Param1)
  local character_id = tonumber(Param1[1])
  if type(character_id) ~= "number" or _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, character_id) == nil then
    _SP.Logger.LogCfgError("P_CharacterTable", character_id, nil, "[GMActiveConstellation] Param 1 should be a valid character id !")
    return
  end
  local point = tonumber(Param1[2])
  if type(point) ~= "number" or point < 0 or point > 6 then
    _SP.Logger.LogWarn("[GMActiveConstellation] Param 2 should be a valid character constellation value !")
    return
  end
  local PlayerDetailDataModule = _SP.ModuleManager.CurrentModule:GetSubModule("PlayerDetailDataModule")
  local InstID = PlayerDetailDataModule:GetInstIDByCharacterID(character_id)
  local ConstellationData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.ConstellationData
  if ConstellationData then
    ConstellationData:Request_ActiveConstellation(InstID, point)
  end
end

function GMSystem:GMQueryConstellation(Param1)
  local ConstellationData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.ConstellationData
  if ConstellationData then
    ConstellationData:Request_QueryConstellation()
  end
end

function GMSystem:PrintTempCharacterList(Param1)
  local CharacterTempData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.CharacterTempData
  if CharacterTempData then
    CharacterTempData:GM_PrintTempCharacterList()
  end
end

function GMSystem:Attribute_Debug_Role_ShowAttributeInitValue(Param1, Param2)
  local RoleManagerSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManagerSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:RoleManagerSystem is nil"))
    return
  end
  RoleManagerSystem:K2_Debug_ShowAttributeInitValue()
end

function GMSystem:Attribute_Debug_Role_ShowAttributeCurrentValue(Param1, Param2)
  local RoleManagerSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManagerSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:RoleManagerSystem is nil"))
    return
  end
  RoleManagerSystem:K2_Debug_ShowAttributeCurrentValue()
end

function GMSystem:Attribute_Debug_Monster_ShowAttributeInitValue(Param1, Param2)
  local MonsterManageSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPMonsterManageSystem.StaticClass())
  if nil == MonsterManageSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:MonsterManageSystem is nil"))
    return
  end
  MonsterManageSystem:K2_Debug_ShowAttributeInitValue()
end

function GMSystem:Attribute_Debug_Monster_ShowAttributeCurrentValue(Param1, Param2)
  local MonsterManageSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPMonsterManageSystem.StaticClass())
  if nil == MonsterManageSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:MonsterManageSystem is nil"))
    return
  end
  MonsterManageSystem:K2_Debug_ShowAttributeCurrentValue()
end

function GMSystem:Attribute_Debug_SCS_ShowAttributeInitValue(Param1, Param2)
  local SCSSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPSilverCreatureSummonedSystem.StaticClass())
  if nil == SCSSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:SCSSystem is nil"))
    return
  end
  SCSSystem:K2_Debug_ShowAttributeInitValue()
end

function GMSystem:Attribute_Debug_SCS_ShowAttributeCurrentValue(Param1, Param2)
  local SCSSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPSilverCreatureSummonedSystem.StaticClass())
  if nil == SCSSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:SCSSystem is nil"))
    return
  end
  SCSSystem:K2_Debug_ShowAttributeCurrentValue()
end

function GMSystem:Buff_PlayerApplyBuffToAllEnemy(Param1, Param2)
  if "" == Param1[1] then
    return
  end
  local BuffSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBuffSystem.StaticClass())
  if nil == BuffSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:BuffSystem is nil"))
    return
  end
  local SplitArray = _SP.SPUtil.split(Param1[1], ",")
  local Buff_ID = tonumber(SplitArray[1])
  local Level = tonumber(SplitArray[2])
  local OverrideTime = tonumber(SplitArray[3])
  BuffSystem:K2_PlayerApplyBuffToAllEnemy(Buff_ID, Level, OverrideTime)
end

function GMSystem:Buff_PlayerApplyBuffToSelf(Param1, Param2)
  if "" == Param1[1] then
    return
  end
  local BuffSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBuffSystem.StaticClass())
  if nil == BuffSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:BuffSystem is nil"))
    return
  end
  local SplitArray = _SP.SPUtil.split(Param1[1], ",")
  local Buff_ID = tonumber(SplitArray[1])
  local Level = tonumber(SplitArray[2])
  local OverrideTime = tonumber(SplitArray[3])
  BuffSystem:K2_PlayerApplyBuffToSelf(Buff_ID, Level, OverrideTime)
end

function GMSystem:Buff_PlayerApplyBuffToAll(Param1, Param2)
  if "" == Param1[1] then
    return
  end
  local BuffSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBuffSystem.StaticClass())
  if nil == BuffSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:BuffSystem is nil"))
    return
  end
  local SplitArray = _SP.SPUtil.split(Param1[1], ",")
  local Buff_ID = tonumber(SplitArray[1])
  local Level = tonumber(SplitArray[2])
  local OverrideTime = tonumber(SplitArray[3])
  BuffSystem:K2_PlayerApplyBuffToAll(Buff_ID, Level, OverrideTime)
end

function GMSystem:Buff_PlayerRemoveBuff(Param1, Param2)
  if "" == Param1[1] then
    return
  end
  local BuffSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBuffSystem.StaticClass())
  if nil == BuffSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:BuffSystem is nil"))
    return
  end
  local SplitArray = _SP.SPUtil.split(Param1[1], ",")
  local Buff_ID = tonumber(SplitArray[1])
  BuffSystem:K2_K2_PlayerRemoveBuff(Buff_ID)
end

function GMSystem:Buff_EnableAllTargetApplyBuffID(Param1, Param2)
  if "" == Param1[1] then
    return
  end
  local AttackSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAttackSystem.StaticClass())
  if nil == AttackSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:AttackSystem is nil"))
    return
  end
  local SplitArray = _SP.SPUtil.split(Param1[1], ",")
  local BuffApply_ID = tonumber(SplitArray[1])
  AttackSystem:K2_Debug_EnableAllTargetApplyBuffID(BuffApply_ID)
end

function GMSystem:Buff_EnableAllTargetApplyBuffID1(Param1, Param2)
  local AttackSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAttackSystem.StaticClass())
  if nil == AttackSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:AttackSystem is nil"))
    return
  end
  local SplitArray = _SP.SPUtil.split(Param1[1], ",")
  local BuffApply_ID = tonumber(SplitArray[1])
  AttackSystem:K2_Debug_EnableAllTargetApplyBuffID(1)
end

function GMSystem:Buff_EnableAllCauserApplyBuffID(Param1, Param2)
  if "" == Param1[1] then
    return
  end
  local AttackSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAttackSystem.StaticClass())
  if nil == AttackSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:AttackSystem is nil"))
    return
  end
  local SplitArray = _SP.SPUtil.split(Param1[1], ",")
  local BuffApply_ID = tonumber(SplitArray[1])
  AttackSystem:K2_Debug_EnableAllCauserApplyBuffID(BuffApply_ID)
end

function GMSystem:Buff_EnableAllCauserApplyBuffID2(Param1, Param2)
  local AttackSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAttackSystem.StaticClass())
  if nil == AttackSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:AttackSystem is nil"))
    return
  end
  local SplitArray = _SP.SPUtil.split(Param1[1], ",")
  local BuffApply_ID = tonumber(SplitArray[1])
  AttackSystem:K2_Debug_EnableAllCauserApplyBuffID(1)
end

function GMSystem:PrintSkillGrowthInfoWithCharacterID(Param1, Param2)
  if "" == Param1[1] then
    return
  end
  local SplitArray = _SP.SPUtil.split(Param1[1], ",")
  local character_id = tonumber(SplitArray[1])
  if _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModule.SubModules.SkillGrowth then
    _SP.ModuleManager.CurrentModule.SubModules.SkillGrowth:PrintSkillGrowthInfoWithCharacterID_GM(character_id)
  else
    _SP.Logger.LogWarn(string.format("GMSystem:PrintSkillGrowthInfoWithCharacterID SkillGrowth is nil"))
  end
end

function GMSystem:GetMaterialForLevelUpSkill(Param1, Param2)
  if "" == Param1[1] then
    return
  end
  local character_id = tonumber(Param1[1])
  local skillGroupIndex = tonumber(Param1[2])
  if not character_id or not skillGroupIndex then
    _SP.Logger.LogWarn(string.format("GMSystem:GetMaterialForLevelUpSkill: CharacterID or SkillGroupIndex is nil"))
    return
  end
  if _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModule.SubModules.SkillGrowth then
    local AllSkillsCost = _SP.ModuleManager.CurrentModule.SubModules.SkillGrowth:GetSkillGrowthCost(character_id)
    if AllSkillsCost and AllSkillsCost[skillGroupIndex] then
      local CostList = AllSkillsCost[skillGroupIndex]
      if CostList then
        local MaterialList = {}
        for i = 1, #CostList do
          local MaterialInfo = {}
          MaterialInfo.ItemID = CostList[i].ItemID
          MaterialInfo.ItemNum = CostList[i].ItemNum
          self:AddItem({
            MaterialInfo.ItemID,
            MaterialInfo.ItemNum
          })
        end
      else
        _SP.Logger.LogWarn(string.format("GMSystem:GetMaterialForLevelUpSkill: CharacterID %d, SkillGroupIndex %d, CostList is nil", character_id, skillGroupIndex))
      end
    else
      _SP.Logger.LogWarn(string.format("GMSystem:GetMaterialForLevelUpSkill Can't find SkillCost of character_id:%d, skillGroupIndex:%d", character_id, skillGroupIndex))
    end
  else
    _SP.Logger.LogWarn(string.format("GMSystem:PrintSkillGrowthInfoWithCharacterID SkillGrowth is nil"))
  end
end

function GMSystem:AddTeamRebirthCount(Param1, Param2)
  if "" == Param1[1] then
    return
  end
  local TeamResourcesManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPTeamResourcesManager.StaticClass())
  if nil == TeamResourcesManager then
    _SP.Logger.LogWarn(string.format("GMSystem:AddTeamRebirthCount TeamResourcesManager is nil"))
    return
  end
  TeamResourcesManager:AddRebirthTeamParam(1, tonumber(Param1[1]))
end

function GMSystem:AddFirstCharacterRebirthCount(Param1, Param2)
  if "" == Param1[1] then
    return
  end
  local TeamResourcesManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPTeamResourcesManager.StaticClass())
  if nil == TeamResourcesManager then
    _SP.Logger.LogWarn(string.format("GMSystem:AddTeamRebirthCount TeamResourcesManager is nil"))
    return
  end
  TeamResourcesManager:AddRebirthFirstCharacterParam(1, tonumber(Param1[1]))
end

function GMSystem:AddSingleCharacterRebirthCount(Param1, Param2)
  if "" == Param1[1] then
    return
  end
  local TeamResourcesManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPTeamResourcesManager.StaticClass())
  if nil == TeamResourcesManager then
    _SP.Logger.LogWarn(string.format("GMSystem:AddTeamRebirthCount TeamResourcesManager is nil"))
    return
  end
  TeamResourcesManager:AddRebirthSingleCharacterParam(tonumber(Param1[1]), 1, tonumber(Param1[2]))
end

function GMSystem:CharacterReset(Param1, Param2)
  local RoleManagerSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil ~= RoleManagerSystem then
    RoleManagerSystem:ResetCurrentCharacter()
  end
end

function GMSystem:SetCharacterShieldShowRate(Param1, Param2)
  if not Param1 then
    return
  end
  if not Param1[1] then
    return
  end
  local Rate = tonumber(Param1[1]) or 1
  local CommonUISM = _SP.ModuleManager.CurrentModule.SubModules.CommonUISubModule
  if not CommonUISM then
    _SP.Logger.LogWarn(string.format("GMSystem:SetCharacterShieldShowRate CommonUISubModule is nil"))
    return
  end
  local AttrSystem = CommonUISM:GetSubModuleSystem("AttributeSystem")
  if not AttrSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:SetCharacterShieldShowRate AttributeSystem is nil"))
    return
  end
  AttrSystem:SetCharacterShieldShowRate(Rate)
end

function GMSystem:ShowHideCurrentCharacter(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModule.SubModules.RoleManager then
    if CurrentValue then
      _SP.ModuleManager.CurrentModule.SubModules.RoleManager:ShowCurrentCharacter()
    else
      _SP.ModuleManager.CurrentModule.SubModules.RoleManager:HideCurrentCharacter()
    end
  end
end

local function GetControlSettingsSystem(GMName)
  local PlayerControl = _SP.ModuleManager:GetSubModule("PlayerControl")
  if nil == PlayerControl then
    _SP.Logger.LogWarn(string.format("GMSystem:%s PlayerControl module is nil", GMName))
    return nil
  end
  local ControlSettingsSystem = PlayerControl:GetSubModuleSystem("ControlSettingsSystem")
  if nil == ControlSettingsSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:%s ControlSettingsSystem is nil", GMName))
    return nil
  end
  return ControlSettingsSystem
end

function GMSystem:GM_PlayerControl_SetCharacterSprintToggle()
  local ControlSettingsSystem = GetControlSettingsSystem("GM_PlayerControl_SetCharacterSprintToggle")
  if ControlSettingsSystem then
    ControlSettingsSystem:SetCharacterSprintInputMode(UE.ESPExplicitInputMode.PressToggle)
  end
end

function GMSystem:GM_PlayerControl_SetCharacterSprintHold()
  local ControlSettingsSystem = GetControlSettingsSystem("GM_PlayerControl_SetCharacterSprintHold")
  if ControlSettingsSystem then
    ControlSettingsSystem:SetCharacterSprintInputMode(UE.ESPExplicitInputMode.Hold)
  end
end

function GMSystem:GM_PlayerControl_SetCharacterSprintHoldLatch()
  local ControlSettingsSystem = GetControlSettingsSystem("GM_PlayerControl_SetCharacterSprintHoldLatch")
  if ControlSettingsSystem then
    ControlSettingsSystem:SetCharacterSprintInputMode(UE.ESPExplicitInputMode.HoldLatch)
  end
end

function GMSystem:GM_PlayerControl_SetGroundVehicleSprintToggle()
  local ControlSettingsSystem = GetControlSettingsSystem("GM_PlayerControl_SetGroundVehicleSprintToggle")
  if ControlSettingsSystem then
    ControlSettingsSystem:SetGroundVehicleSprintInputMode(UE.ESPExplicitInputMode.PressToggle)
  end
end

function GMSystem:GM_PlayerControl_SetGroundVehicleSprintHold()
  local ControlSettingsSystem = GetControlSettingsSystem("GM_PlayerControl_SetGroundVehicleSprintHold")
  if ControlSettingsSystem then
    ControlSettingsSystem:SetGroundVehicleSprintInputMode(UE.ESPExplicitInputMode.Hold)
  end
end

function GMSystem:GM_PlayerControl_SetFlyingVehicleSprintToggle()
  local ControlSettingsSystem = GetControlSettingsSystem("GM_PlayerControl_SetFlyingVehicleSprintToggle")
  if ControlSettingsSystem then
    ControlSettingsSystem:SetFlyingVehicleSprintInputMode(UE.ESPExplicitInputMode.PressToggle)
  end
end

function GMSystem:GM_PlayerControl_SetFlyingVehicleSprintHold()
  local ControlSettingsSystem = GetControlSettingsSystem("GM_PlayerControl_SetFlyingVehicleSprintHold")
  if ControlSettingsSystem then
    ControlSettingsSystem:SetFlyingVehicleSprintInputMode(UE.ESPExplicitInputMode.Hold)
  end
end

function GMSystem:CharacterSkin_GetRoleManagerModule()
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local RoleManagerModule = CurrentModule and CurrentModule.SubModules and CurrentModule.SubModules.RoleManager
  if nil == RoleManagerModule then
    _SP.Logger.LogWarn("GMSystem:CharacterSkin_GetRoleManagerModule RoleManager module is nil")
    return nil
  end
  return RoleManagerModule
end

function GMSystem:CharacterSkin_IsPawnInCurrentTeam(PawnID)
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local PlayerDetailDataModule = CurrentModule and CurrentModule.SubModules and CurrentModule.SubModules.PlayerDetailDataModule
  if nil == PlayerDetailDataModule then
    _SP.Logger.LogWarn("GMSystem:CharacterSkin_IsPawnInCurrentTeam PlayerDetailData module is nil")
    return false
  end
  local CharacterDataMap = PlayerDetailDataModule:GetCharacterDataMap(PlayerDetailDataModule.CharacterDataSource.Server)
  if nil == CharacterDataMap then
    return false
  end
  for InstID, CharacterData in pairs(CharacterDataMap) do
    if nil ~= CharacterData and CharacterData.pawn_id == PawnID then
      return PlayerDetailDataModule:IsCharacterInCurrentTeam(InstID)
    end
  end
  return false
end

function GMSystem:CharacterSkin_ParseGMParams(Param1, FunctionName)
  local Params = type(Param1) == "table" and Param1 or {}
  local PawnID = tonumber(Params[1])
  if nil == PawnID or PawnID <= 0 or 0 ~= PawnID % 1 or PawnID > 2147483647 then
    _SP.Logger.LogWarn("GMSystem:%s PawnID must be a positive integer, value=%s", FunctionName, tostring(Params[1]))
    return nil, nil
  end
  local SkinID = tonumber(Params[2])
  if nil == SkinID or SkinID < 0 or 0 ~= SkinID % 1 or SkinID > 2147483647 then
    _SP.Logger.LogWarn("GMSystem:%s SkinID must be a non-negative integer, value=%s", FunctionName, tostring(Params[2]))
    return nil, nil
  end
  return PawnID, SkinID
end

function GMSystem:CharacterSkin_SetAssembleSkinID(Param1, Param2)
  local PawnID, AssembleSkinID = self:CharacterSkin_ParseGMParams(Param1, "CharacterSkin_SetAssembleSkinID")
  if nil == PawnID then
    return
  end
  local RoleManagerModule = self:CharacterSkin_GetRoleManagerModule()
  if nil == RoleManagerModule then
    return
  end
  RoleManagerModule:SetCharacterAssembleSkinID(PawnID, AssembleSkinID)
  if self:CharacterSkin_IsPawnInCurrentTeam(PawnID) then
    local CharacterIDOrSkinID = 999 == AssembleSkinID and PawnID or AssembleSkinID
    local CharacterOperatorSystem = RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem")
    if nil ~= CharacterOperatorSystem then
      CharacterOperatorSystem:GM_PreloadEnterExitBattleEffect(CharacterIDOrSkinID)
    end
  end
  local bAccepted = RoleManagerModule:ApplyCharacterSkin(PawnID, AssembleSkinID)
  _SP.Logger.LogFormat("[CharacterSkin][GM] Set assemble skin and request apply. PawnID=%d SkinID=%d Accepted=%s", PawnID, AssembleSkinID, tostring(bAccepted))
end

function GMSystem:CharacterSkin_ApplyRuntimeSkin(Param1, Param2)
  local PawnID, SkinID = self:CharacterSkin_ParseGMParams(Param1, "CharacterSkin_ApplyRuntimeSkin")
  if nil == PawnID then
    return
  end
  local RoleManagerModule = self:CharacterSkin_GetRoleManagerModule()
  if nil == RoleManagerModule then
    return
  end
  local bAccepted = RoleManagerModule:ApplyCharacterSkin(PawnID, SkinID)
  _SP.Logger.LogFormat("[CharacterSkin][GM] Request runtime skin. PawnID=%d SkinID=%d Accepted=%s", PawnID, SkinID, tostring(bAccepted))
end

function GMSystem:CharacterTeam_JumpToTeamSubModule(Param1, Param2)
  self.SwitcherHandle = _SP.SystemFunctionController:SwitchMutexGroup("MainMenu_TeamShow", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "MainMenu_TeamShow", {}, false)
end

function GMSystem:CharacterTeam_GetLittleGameTeam(Param1, Param2)
  if "" == Param1[1] then
    return
  end
  local TeamData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData
  local SrcID = {
    tonumber(Param1[1])
  }
  local Src = 2
  TeamData:QueryTmpTeam(Src, SrcID)
end

function GMSystem:CharacterTeam_SetLittleGameTeam(Param1, Param2)
  if "" == Param1[1] then
    return
  end
  local TeamData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData
  local GemDataSystem = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.GemData
  local SrcID = tonumber(Param1[1])
  local teamIndex = tonumber(Param1[2])
  local Src = 2
  TeamData:Debug_SetTmpGameTeam(SrcID, Src, teamIndex)
end

function GMSystem:CharacterTeam_SetLittleGameTeam_Gem(Param1, Param2)
  if "" == Param1[1] then
    return
  end
  local TeamData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData
  local GemData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.GemData
  local SrcID = tonumber(Param1[1])
  local teamids = tonumber(Param1[2])
  local slotIndex = tonumber(Param1[3])
  local gemID = tonumber(Param1[4])
  local Src = 2
  local const = GemData:GetTeamGemCost_Tmp(1)
  local cost = GemData:GetTeamGemCostAfterChangeByTeamIndex_Tmp(1, 1, slotIndex, gemID)
  GemData:ApplyGem(SrcID, teamids, slotIndex, gemID, 2)
end

function GMSystem:CharacterTeam_GetWantedPosterTeam(Param1, Param2)
  if "" == Param1[1] then
    return
  end
  local TeamData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData
  local SrcID = {
    tonumber(Param1[1])
  }
  local Src = 3
  TeamData:QueryTmpTeam(Src, SrcID)
end

function GMSystem:CharacterTeam_SetWantedPosterTeam(Param1, Param2)
  if "" == Param1[1] then
    return
  end
  local TeamData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData
  local SrcID = tonumber(Param1[1])
  local teamIndex = tonumber(Param1[2])
  local Src = 3
  TeamData:Debug_SetTmpGameTeam(SrcID, Src, teamIndex)
end

function GMSystem:CharacterTeam_SetWantedPosterTeam_Gem(Param1, Param2)
  if "" == Param1[1] then
    return
  end
  local TeamData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData
  local GemData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.GemData
  local SrcID = tonumber(Param1[1])
  local teamids = tonumber(Param1[2])
  local slotIndex = tonumber(Param1[3])
  local gemID = tonumber(Param1[4])
  local Src = 3
  GemData:ApplyGem(SrcID, teamids, slotIndex, gemID, 3)
end

function GMSystem:CharacterTeam_GetDeepGameTeam(Param1, Param2)
  if "" == Param1[1] then
    return
  end
  local TeamData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData
  local result = {}
  local SrcID = Param1[1]
  for num in string.gmatch(SrcID, "([^,]+)") do
    table.insert(result, tonumber(num))
  end
  local Src = 5
  TeamData:QueryTmpTeam(Src, result)
end

function GMSystem:CharacterTeam_SetDeepGameTeam(Param1, Param2)
  if "" == Param1[1] then
    return
  end
  local TeamData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData
  local SrcID = Param1[1]
  local teamIndex = Param1[2]
  local resultSrcID = {}
  for num in string.gmatch(SrcID, "([^,]+)") do
    table.insert(resultSrcID, tonumber(num))
  end
  local resultIndexID = {}
  for num in string.gmatch(teamIndex, "([^,]+)") do
    table.insert(resultIndexID, tonumber(num))
  end
  local Src = 5
  TeamData:Debug_SetDeepGameTeam(Src, resultSrcID, resultIndexID)
end

function GMSystem:CharacterTeam_SetDeepGameTeam_Gem(Param1, Param2)
  if "" == Param1[1] then
    return
  end
  local TeamData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData
  local GemData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.GemData
  local SrcID = tonumber(Param1[1])
  local teamids = tonumber(Param1[2])
  local slotIndex = tonumber(Param1[3])
  local gemID = tonumber(Param1[4])
  local Src = 5
  GemData:ApplyGem(SrcID, teamids, slotIndex, gemID, Src)
end

function GMSystem:CharacterTeam_SetMapTeam(Param1, Param2)
  self:CharacterTeam_ExecuteWithFightStateRestore(function()
    local TeamData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.PddTempTeam
    local Param = {src = 0, src_ext = 0}
    Param.src = 301001001001
    Param.src_ext = 10001001007
    TeamData:SwitchTempTeamFromLA(Param)
  end, true)
end

function GMSystem:CharacterTeam_SetWorldTeam(Param1, Param2)
  self:CharacterTeam_ExecuteWithFightStateRestore(function()
    local TeamData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.PddTempTeam
    local taskID = 1
    local tasktype = 2
    TeamData:UpdateParamData(1, _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WORLD, taskID, tasktype)
    TeamData:TrySwitchTempTeam()
  end, true)
end

function GMSystem:CharacterTeam_ChangeToNormalTeam(Param1, Param2)
  self:CharacterTeam_ExecuteWithFightStateRestore(function()
    local TeamData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.PddTempTeam
    TeamData:SwitchTempTeamToMainTeam()
  end, true)
end

function GMSystem:OpenGemChoice_GemRandom()
  _SP.SystemFunctionController:SwitchGroupByUserOperation("WantedPosterGemChoiceUI", {
    ChooseType = "GemRandom",
    GemRandomData = {
      IsGMOpen = true,
      [116] = {
        RewardID = 116,
        GemList = {
          [101] = {
            gem_id = 101,
            level = 0,
            triggered_bonus = false,
            boonus_level = 0,
            isNew = false
          },
          [102] = {
            gem_id = 102,
            level = 0,
            triggered_bonus = false,
            boonus_level = 0,
            isNew = false
          },
          [103] = {
            gem_id = 103,
            level = 0,
            triggered_bonus = false,
            boonus_level = 0,
            isNew = false
          }
        }
      }
    }
  }, "GemChoiceUI")
end

function GMSystem:OpenGemChoice_GemSynthesis()
  _SP.SystemFunctionController:SwitchGroupByUserOperation("WantedPosterGemChoiceUI", {
    ChooseType = "GemSynthesis",
    GemRandomData = {
      IsGMOpen = true,
      [121] = {
        material_gem_ids = {109, 113}
      },
      [122] = {
        material_gem_ids = {110, 114}
      },
      [123] = {
        material_gem_ids = {111, 115}
      }
    }
  }, "GemChoiceUI")
end

function GMSystem:OpenGemChoice_GemReinforcement()
  _SP.SystemFunctionController:SwitchGroupByUserOperation("WantedPosterGemChoiceUI", {
    ChooseType = "GemReinforcement",
    GemRandomData = {
      IsGMOpen = true,
      [101] = 117,
      [102] = 118,
      [103] = 119
    }
  }, "GemChoiceUI")
end

function GMSystem:OpenGemChoice_EnforceTheNextStep()
  if _SP.ModuleManager.CurrentModule.SubModules.WantedPosterUIDispatcher then
    _SP.ModuleManager.CurrentModule.SubModules.WantedPosterUIDispatcher:OnEventEnd()
  end
end

function GMSystem:GM_SetInteracviveData(Param1, Param2)
  local type = tonumber(Param1[1]) or 0
  local id = tonumber(Param1[2]) or 0
  local state = tonumber(Param1[3]) or 0
  _SP.ModuleManager.CurrentModule.SubModules.MapExplorationManger:SetInteractStateData(type, id, state)
end

function GMSystem:GM_CreateInteractingPlotActor(Param)
  local InteractingObjectID = tonumber(Param[1]) or 0
  _SP.ModuleManager.CurrentModule.SubModules.PuzzleModule:GM_CreateInteractingPlotActor(InteractingObjectID)
end

function GMSystem:GM_InteractingPlotActor_PlayScenario(Param)
  local ScenarioID = tonumber(Param[1]) or 0
  _SP.ModuleManager.CurrentModule.SubModules.PuzzleModule:GM_InteractingPlotActor_PlayScenario(ScenarioID)
end

function GMSystem:GM_DestroyPlotActor()
  _SP.ModuleManager.CurrentModule.SubModules.PuzzleModule:GM_DestroyPlotActor()
end

function GMSystem:GM_CI_LoadCaseInspectInstance(Param)
  local ID = tonumber(Param[1]) or 0
  _SP.ModuleManager.CurrentModule.SubModules.CaseInspectModule:GM_CI_LoadCaseInspectInstance(ID)
end

function GMSystem:GM_CI_StartCaseInspectInstance(Param)
  local ID = tonumber(Param[1]) or 0
  _SP.ModuleManager.CurrentModule.SubModules.CaseInspectModule:GM_CI_StartCaseInspectInstance(ID)
end

function GMSystem:GM_CI_UnloadCaseInspectInstance(Param)
  local ID = tonumber(Param[1]) or 0
  _SP.ModuleManager.CurrentModule.SubModules.CaseInspectModule:GM_CI_UnloadCaseInspectInstance(ID)
end

function GMSystem:GM_CI_EnableALSDebug()
  _SP.ModuleManager.CurrentModule.SubModules.CaseInspectModule:EnableAlternateLightDebug()
end

function GMSystem:GM_CI_DisableALSDebug()
  _SP.ModuleManager.CurrentModule.SubModules.CaseInspectModule:DisableAlternateLightDebug()
end

function GMSystem:GM_CI_EnableALS()
  _SP.ModuleManager.CurrentModule.SubModules.CaseInspectModule:OpenAlternateLight()
end

function GMSystem:GM_CI_DisableALS()
  _SP.ModuleManager.CurrentModule.SubModules.CaseInspectModule:CloseAlternateLight()
end

function GMSystem:GM_CI_SwitchALS()
  _SP.ModuleManager.CurrentModule.SubModules.CaseInspectModule:SwitchALS()
end

function GMSystem:GM_RegisterOnInteractiveDamaged()
  _SP.Logger.Log("GMSystem:GM_RegisterOnInteractiveDamaged")
  self.IDamageBindID = _SP.ModuleManager.CurrentModule.SubModules.InteractiveDamageSubModule:RegisterOnInteractiveDamaged(self, self.GM_OnInteractiveDamaged)
end

function GMSystem:GM_OnInteractiveDamaged(InLuaDamageInfo)
  _SP.Logger.Log("GMSystem:Receive OnInteractiveDamaged success, LuaDamageInfo:")
  _SP.SPUtil.print_r(InLuaDamageInfo)
  _SP.ModuleManager.CurrentModule.SubModules.InteractiveDamageSubModule:UnRegisterOnInteractiveDamaged(self.IDamageBindID)
  self.IDamageBindID = nil
end

function GMSystem:GM_GenerateSphereInteractiveDamage(Param1)
  local DamageInfo = self:GetDefaultTestInteractiveDamageInfo(Param1[1])
  DamageInfo.RangeType = UE.ESPIDamageRangeType.Sphere
  DamageInfo.DamageSrcType = tonumber(Param1[2]) or DamageInfo.DamageSrcType
  DamageInfo.DamageValueType = tonumber(Param1[3]) or DamageInfo.DamageValueType
  DamageInfo.DamageValue = tonumber(Param1[4]) or 1
  DamageInfo.RangeRadius = tonumber(Param1[5]) or 200
  _SP.ModuleManager.CurrentModule.SubModules.InteractiveDamageSubModule:GenerateInteractiveDamage(DamageInfo)
end

function GMSystem:GM_GenerateCylinderInteractiveDamage(Param1)
  local DamageInfo = self:GetDefaultTestInteractiveDamageInfo(Param1[1])
  DamageInfo.RangeType = UE.ESPIDamageRangeType.Cylinder
  DamageInfo.DamageSrcType = tonumber(Param1[2]) or DamageInfo.DamageSrcType
  DamageInfo.DamageValueType = tonumber(Param1[3]) or DamageInfo.DamageValueType
  DamageInfo.DamageValue = tonumber(Param1[4]) or 1
  DamageInfo.RangeRadius = tonumber(Param1[5]) or 200
  DamageInfo.RangeHalfHeight = tonumber(Param1[6]) or 100
  _SP.ModuleManager.CurrentModule.SubModules.InteractiveDamageSubModule:GenerateInteractiveDamage(DamageInfo)
end

function GMSystem:GM_GenerateBoxInteractiveDamage(Param1)
  local DamageInfo = self:GetDefaultTestInteractiveDamageInfo(Param1[1])
  DamageInfo.RangeType = UE.ESPIDamageRangeType.Box
  DamageInfo.DamageSrcType = tonumber(Param1[2]) or DamageInfo.DamageSrcType
  DamageInfo.DamageValueType = tonumber(Param1[3]) or DamageInfo.DamageValueType
  DamageInfo.DamageValue = tonumber(Param1[4]) or 1
  local SplitBoxArray = _SP.SPUtil.split(Param1[5], ",")
  local HalfX = tonumber(SplitBoxArray[1]) or 200
  local HalfY = tonumber(SplitBoxArray[2]) or 200
  local HalfZ = tonumber(SplitBoxArray[3]) or 200
  DamageInfo.RangeHalfExtent = _SP.BaseType.FVector:new(HalfX, HalfY, HalfZ)
  _SP.ModuleManager.CurrentModule.SubModules.InteractiveDamageSubModule:GenerateInteractiveDamage(DamageInfo)
end

function GMSystem:GetDefaultTestInteractiveDamageInfo(InRotString)
  local DamageInfo = {}
  DamageInfo.RangeType = UE.ESPIDamageRangeType.None
  DamageInfo.RangeCenter = _SP.BaseType.FVector:new(0, 0, 0)
  local Player = UE.UGameplayStatics.GetPlayerPawn(_SP.GetWorld(), 0)
  if nil ~= Player then
    local Pos = Player:K2_GetActorLocation()
    DamageInfo.RangeCenter.x = Pos.X
    DamageInfo.RangeCenter.y = Pos.Y
    DamageInfo.RangeCenter.z = Pos.Z
  end
  local SplitRotArray = _SP.SPUtil.split(InRotString, ",")
  DamageInfo.RangeRotation = _SP.BaseType.FRotator:new(0, 0, 0)
  DamageInfo.RangeRotation.roll = tonumber(SplitRotArray[1]) or 0
  DamageInfo.RangeRotation.pitch = tonumber(SplitRotArray[2]) or 0
  DamageInfo.RangeRotation.yaw = tonumber(SplitRotArray[3]) or 0
  DamageInfo.DamageValueType = UE.ESPIDamageValueType.Percent
  DamageInfo.DamageValue = 0
  DamageInfo.DamageSrcType = UE.ESPIDamageSrcType.InteractActor_Damage
  return DamageInfo
end

function GMSystem:CharacterTeam_ForceChangeToIdx(Param1, Param2)
  if nil == Param1 or nil == Param1[1] or "" == Param1[1] then
    return
  end
  local SplitArray = _SP.SPUtil.split(Param1[1], ",")
  local index = tonumber(SplitArray[1])
  if nil == index then
    return
  end
  local RoleManager = self:CharacterTeam_GetRoleManager()
  local CharacterOperatorSystem = RoleManager and RoleManager:GetSubModuleSystem("CharacterOperatorSystem")
  if nil == CharacterOperatorSystem then
    return
  end
  CharacterOperatorSystem:ForceChangeCharacter(index, true)
end

function GMSystem:CharacterTeam_ChangeToIdx1(Param1, Param2)
  if nil == Param1 or nil == Param1[1] or "" == Param1[1] then
    return
  end
  local SplitArray = _SP.SPUtil.split(Param1[1], ",")
  local Character_ID = tonumber(SplitArray[1])
  self:CharacterTeam_ChangeCurrentTeamCharacterBySlot(1, Character_ID)
end

function GMSystem:CharacterTeam_IsInFightState()
  return _SP.WorldStateSystem and _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Fight
end

function GMSystem:CharacterTeam_GetRoleManager()
  local CurrentModule = _SP.ModuleManager.CurrentModule
  return CurrentModule and CurrentModule.SubModules and CurrentModule.SubModules.RoleManager
end

function GMSystem:CharacterTeam_GetNPCEnterBattle()
  local CurrentModule = _SP.ModuleManager.CurrentModule
  if nil == CurrentModule or nil == CurrentModule.GetSubModule then
    return nil
  end
  return CurrentModule:GetSubModule("NPCEnterBattle")
end

function GMSystem:CharacterTeam_RegisterRestoreFightStateAfterTeamUp()
  self:CharacterTeam_UnRegisterRestoreFightStateAfterTeamUp()
  self.CharacterTeamRestoreFightStateHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnRoleManagerStateFinish, self, self.CharacterTeam_OnRoleManagerStateFinish)
end

function GMSystem:CharacterTeam_UnRegisterRestoreFightStateAfterTeamUp()
  if self.CharacterTeamRestoreFightStateHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.CharacterTeamRestoreFightStateHandle)
    self.CharacterTeamRestoreFightStateHandle = nil
  end
end

function GMSystem:CharacterTeam_ClearRestoreFightStateAfterTeamChange()
  self.CharacterTeamRestoreFightStatePending = nil
  self.CharacterTeamRestoreFightStateElapsed = 0
  self.CharacterTeamRestoreFightStateNeedRefreshBattleAttributes = nil
  self.CharacterTeamRestoreFightStateForceChangeIndex = nil
  self:CharacterTeam_UnRegisterRestoreFightStateAfterTeamUp()
end

function GMSystem:CharacterTeam_BeginRestoreFightStateAfterTeamChange()
  self:CharacterTeam_ClearRestoreFightStateAfterTeamChange()
  if not self:CharacterTeam_IsInFightState() then
    return false
  end
  self.CharacterTeamRestoreFightStatePending = true
  self.CharacterTeamRestoreFightStateElapsed = 0
  self:CharacterTeam_RegisterRestoreFightStateAfterTeamUp()
  return true
end

function GMSystem:CharacterTeam_BeginLocalFightStateRestoreForSlotChange()
  if _SP.NetWork and _SP.NetWork:IsNetMode() then
    return false
  end
  if not self:CharacterTeam_BeginRestoreFightStateAfterTeamChange() then
    return false
  end
  local NPCEnterBattle = self:CharacterTeam_GetNPCEnterBattle()
  if not NPCEnterBattle then
    _SP.Logger.LogWarn("GMSystem:CharacterTeam_BeginLocalFightStateRestoreForSlotChange NPCEnterBattle is nil")
    self:CharacterTeam_ClearRestoreFightStateAfterTeamChange()
    return false
  end
  self.CharacterTeamRestoreFightStateNeedRefreshBattleAttributes = true
  NPCEnterBattle:ForceExitBattleRole()
  return true
end

function GMSystem:CharacterTeam_EndRestoreFightStateAfterTeamChange()
  if not self.CharacterTeamRestoreFightStatePending then
    return
  end
  local RoleManager = self:CharacterTeam_GetRoleManager()
  if RoleManager and RoleManager.GetRoleOuterState and RoleManager:GetRoleOuterState() == UE.ESPRoleState.TeamUp then
    return
  end
  self:CharacterTeam_RestoreFightStateAfterTeamChange("immediately")
end

function GMSystem:CharacterTeam_RestoreFightStateAfterTeamChange(Reason)
  if not self.CharacterTeamRestoreFightStatePending then
    return
  end
  local bNeedRefreshBattleAttributes = self.CharacterTeamRestoreFightStateNeedRefreshBattleAttributes
  local ForceChangeIndex = self.CharacterTeamRestoreFightStateForceChangeIndex
  self:CharacterTeam_ClearRestoreFightStateAfterTeamChange()
  if not self:CharacterTeam_IsInFightState() then
    _SP.Logger.Log("GMSystem:CharacterTeam_RestoreFightStateAfterTeamChange skip restore fight state, current world state is not fight")
    return
  end
  local RoleManager = self:CharacterTeam_GetRoleManager()
  if not RoleManager then
    _SP.Logger.LogWarn("GMSystem:CharacterTeam_RestoreFightStateAfterTeamChange RoleManager is nil")
    return
  end
  _SP.Logger.Log(string.format("GMSystem:CharacterTeam_RestoreFightStateAfterTeamChange restore fight state, reason:%s", tostring(Reason)))
  if bNeedRefreshBattleAttributes then
    local CharacterOperatorSystem = RoleManager:GetSubModuleSystem("CharacterOperatorSystem")
    if CharacterOperatorSystem then
      CharacterOperatorSystem:RefreshBattleAttributesToCharacters()
      CharacterOperatorSystem:InitCharacterAffix()
    end
  end
  if ForceChangeIndex then
    self:CharacterTeam_ForceChangeToIdx({
      tostring(ForceChangeIndex)
    })
  end
  local NPCEnterBattle = self:CharacterTeam_GetNPCEnterBattle()
  if NPCEnterBattle then
    NPCEnterBattle:ForceEnterBattle()
  else
    _SP.Logger.LogWarn("GMSystem:CharacterTeam_RestoreFightStateAfterTeamChange NPCEnterBattle is nil")
  end
end

function GMSystem:CharacterTeam_TickRestoreFightStateAfterTeamChange(DeltaTime)
  if not self.CharacterTeamRestoreFightStatePending then
    return
  end
  self.CharacterTeamRestoreFightStateElapsed = (self.CharacterTeamRestoreFightStateElapsed or 0) + DeltaTime
  if self.CharacterTeamRestoreFightStateElapsed > 30 then
    local RoleManager = self:CharacterTeam_GetRoleManager()
    if RoleManager and RoleManager.GetRoleOuterState and RoleManager:GetRoleOuterState() == UE.ESPRoleState.TeamUp then
      self.CharacterTeamRestoreFightStateElapsed = 0
      _SP.Logger.LogWarn("GMSystem:CharacterTeam_TickRestoreFightStateAfterTeamChange still waiting TeamUp finish")
      return
    end
    _SP.Logger.LogWarn("GMSystem:CharacterTeam_TickRestoreFightStateAfterTeamChange timeout")
    self:CharacterTeam_RestoreFightStateAfterTeamChange("timeout")
  end
end

function GMSystem:CharacterTeam_ExecuteWithFightStateRestore(Action, bWaitTeamUp)
  local NeedRestoreFightState = self:CharacterTeam_BeginRestoreFightStateAfterTeamChange()
  Action()
  if NeedRestoreFightState and not bWaitTeamUp then
    self:CharacterTeam_EndRestoreFightStateAfterTeamChange()
  end
end

function GMSystem:CharacterTeam_OnRoleManagerStateFinish(StateType)
  if StateType ~= UE.ESPRoleState.TeamUp then
    return
  end
  self:CharacterTeam_RestoreFightStateAfterTeamChange("TeamUp finish")
end

function GMSystem:CharacterTeam_ChangeCurrentTeamCharacterBySlot(SlotIndex, Character_ID)
  if nil == SlotIndex or nil == Character_ID then
    return
  end
  if _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData then
    self:CharacterTeam_BeginLocalFightStateRestoreForSlotChange()
    local TeamData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData
    TeamData:SetCurrentTeamCharacterID_GM(SlotIndex, Character_ID)
    _SP.Logger.Log(string.format("GMSystem:CharacterTeam_ChangeToIdx%d Character_ID:%d", SlotIndex, Character_ID))
    TeamData.OnActiveTeamCharacterChange:Broadcast()
    local RoleManager = self:CharacterTeam_GetRoleManager()
    if RoleManager then
      RoleManager:ForceStartAssembleCharactersFromLua()
    else
      _SP.Logger.LogWarn("GMSystem:CharacterTeam_ChangeCurrentTeamCharacterBySlot RoleManager is nil")
    end
  end
end

function GMSystem:CharacterTeam_ChangeToIdx2(Param1, Param2)
  if "" == Param1[1] then
    return
  end
  local SplitArray = _SP.SPUtil.split(Param1[1], ",")
  local Character_ID = tonumber(SplitArray[1])
  self:CharacterTeam_ChangeCurrentTeamCharacterBySlot(2, Character_ID)
end

function GMSystem:CharacterTeam_ChangeToIdx3(Param1, Param2)
  if "" == Param1[1] then
    return
  end
  local SplitArray = _SP.SPUtil.split(Param1[1], ",")
  local Character_ID = tonumber(SplitArray[1])
  self:CharacterTeam_ChangeCurrentTeamCharacterBySlot(3, Character_ID)
end

function GMSystem:CharacterTeam_ChangeToIdx4(Param1, Param2)
  if "" == Param1[1] then
    return
  end
  local SplitArray = _SP.SPUtil.split(Param1[1], ",")
  local Character_ID = tonumber(SplitArray[1])
  self:CharacterTeam_ChangeCurrentTeamCharacterBySlot(4, Character_ID)
end

function GMSystem:CharacterTeam_SwitchTeam(Param1, Param2)
  if "" == Param1[1] then
    return
  end
  local SplitArray = _SP.SPUtil.split(Param1[1], ",")
  local TeamIndex = tonumber(SplitArray[1])
  if _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData then
    local TeamData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData
    local bMaySwitchTeam = TeamData.GetCurrentTeamID == nil or TeamData:GetCurrentTeamID() ~= TeamIndex
    local bWaitTeamUp = _SP.NetWork and _SP.NetWork:IsNetMode()
    if bMaySwitchTeam then
      self:CharacterTeam_ExecuteWithFightStateRestore(function()
        TeamData:TrySwitchTeam(TeamIndex)
        _SP.Logger.Log(string.format("GMSystem:CharacterTeam_SwitchTeam TeamIndex:%d", TeamIndex))
      end, bWaitTeamUp)
    else
      TeamData:TrySwitchTeam(TeamIndex)
      _SP.Logger.Log(string.format("GMSystem:CharacterTeam_SwitchTeam TeamIndex:%d", TeamIndex))
    end
  end
end

function GMSystem:CharacterTeam_ChangeTeamName(Param1, Param2)
  if "" == Param1[1] then
    return
  end
  local teamID = tonumber(Param1[1])
  if not teamID then
    _SP.Logger.LogWarn(string.format("GMSystem:CharacterTeam_SetTeam teamID is nil"))
    return
  end
  local NewTeamName = tostring(Param1[2])
  if _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData then
    local TeamData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData
    TeamData:ChangeTeamName(TeamData:GetCurrentTeamID(), NewTeamName)
    _SP.Logger.Log(string.format("GMSystem:CharacterTeam_ChangeTeamName TeamName:%s", NewTeamName))
  end
end

function GMSystem:CharacterTeam_PrintCurrentTeam(Param1, Param2)
  if _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData then
    local TeamData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData
    local currentTeam = TeamData:GetCurrentTeam()
    local teamName = currentTeam.name
    local characters = currentTeam.characters
    _SP.Logger.Log(string.format("GMSystem:CharacterTeam_PrintCurrentTeam TeamName:%s, Characters:", teamName))
    local charactersString = ""
    for i, v in ipairs(characters) do
      charactersString = charactersString .. v .. ","
    end
    _SP.Logger.Log(string.format("GMSystem:CharacterTeam_PrintCurrentTeam Characters:%s", charactersString))
  else
    _SP.Logger.LogWarn(string.format("GMSystem:CharacterTeam_PrintCurrentTeam TeamData is nil"))
  end
end

function GMSystem:CharacterTeam_PrintAllTeam(Param1, Param2)
  if _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData then
    local TeamData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData
    local allTeam = TeamData:GetAllTeamList()
    for i, v in ipairs(allTeam) do
      local name = v.name
      local characters = v.characters
      _SP.Logger.Log(string.format("GMSystem:CharacterTeam_PrintAllTeam TeamName:%s, Characters:", name))
      local charactersString = ""
      for j, k in ipairs(characters) do
        charactersString = charactersString .. k .. ","
      end
      _SP.Logger.Log(string.format("GMSystem:CharacterTeam_PrintAllTeam Characters:%s", charactersString))
    end
  else
    _SP.Logger.LogWarn(string.format("GMSystem:CharacterTeam_PrintAllTeam TeamData is nil"))
  end
end

function GMSystem:CharacterTeam_SetTeam(Param1, Param2)
  if "" == Param1[1] then
    return
  end
  local teamID = tonumber(Param1[1])
  if not teamID then
    _SP.Logger.LogWarn(string.format("GMSystem:CharacterTeam_SetTeam teamID is nil"))
    return
  end
  local SplitArray = _SP.SPUtil.split(Param1[2], ",")
  local character_id_list = {}
  for i, v in ipairs(SplitArray) do
    table.insert(character_id_list, tonumber(v))
  end
  if _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData then
    local TeamData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData
    local bAffectActiveTeam = TeamData.GetCurrentTeamID == nil or TeamData:GetCurrentTeamID() == teamID
    local bWaitTeamUp = _SP.NetWork and _SP.NetWork:IsNetMode()
    if bAffectActiveTeam then
      self:CharacterTeam_ExecuteWithFightStateRestore(function()
        TeamData:SetTeamCharacterIDList(teamID, character_id_list)
      end, bWaitTeamUp)
    else
      TeamData:SetTeamCharacterIDList(teamID, character_id_list)
    end
  end
end

function GMSystem:Gem_SetGem(Param1, Param2)
  local TeamIndex = tonumber(Param1[1])
  local CharacterIndex = tonumber(Param1[2])
  local GemIndex = tonumber(Param1[3])
  local GemID = tonumber(Param1[4])
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.GemData:ApplyGem(TeamIndex, CharacterIndex, GemIndex, GemID)
end

function GMSystem:Gem_PrintGemInfo(Param1, Param2)
  local TeamIndex = tonumber(Param1[1])
  local TeamGemData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.GemData:GetTeamGemDataConst(TeamIndex)
  _SP.Logger.LogTable("GMSystem:Gem_PrintGemInfo: ", TeamGemData)
end

function GMSystem:Gem_ApplyRecommendGem(Param1, Param2)
  local TeamIndex = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.GemData:ApplyRecommendGem(TeamIndex)
end

function GMSystem:Gem_GetTempTeamGemInfoBySingle(Param1, Param2)
  local TeamIndex = tonumber(Param1[1])
  local CharacterIndex = tonumber(Param1[2])
  local CharacterID = tonumber(Param1[3])
  local GemData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.GemData:GenerateTempTeamGemsBySingle(TeamIndex, CharacterIndex, CharacterID)
  _SP.Logger.LogTable("GMSystem:Gem_GetTempTeamGemInfoBySingle: ", GemData)
end

function GMSystem:Gem_GetTempTeamGemInfoByList(Param1, Param2)
  local TeamIndex = tonumber(Param1[1])
  local CharacterIDsStr = tostring(Param1[2])
  local CharacterIDs = _SP.SPUtil.split(CharacterIDsStr, "|")
  local GemData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.GemData:GenerateTempTeamGemsByList(TeamIndex, CharacterIDs)
  _SP.Logger.LogTable("GMSystem:Gem_GetTempTeamGemInfoByList: ", GemData)
end

function GMSystem:Gem_PrintGemApplyingState(Param1, Param2)
  local TeamIndex = tonumber(Param1[1])
  local CharacterIndex = tonumber(Param1[2])
  local GemIndex = tonumber(Param1[3])
  local GemID = tonumber(Param1[4])
  local bCanApply, Reason = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.GemData:CanApplyGemByTeamIndex(TeamIndex, CharacterIndex, GemIndex, GemID)
  _SP.Logger.LogFormat("GMSystem:Gem_PrintGemApplyingState bCanApply: %s, Reason: %s", tostring(bCanApply), tostring(Reason))
end

function GMSystem:Gem_PrintGemTagValue(Param1, Param2)
  local CharacterID = tonumber(Param1[1])
  local GemID = tonumber(Param1[2])
  local TagValue = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.GemData:GetGemTagValue(CharacterID, GemID)
  _SP.Logger.LogFormat("GMSystem:Gem_PrintGemTagValue CharacterID: %d, GemID: %d, TagValue: %d", CharacterID, GemID, TagValue)
end

function GMSystem:Gem_PrintAllGemTagValue(Param1, Param2)
  local CharacterID = tonumber(Param1[1])
  local GemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_GemTable)
  local TagValueMap = {}
  for GemID, v in pairs(GemTable) do
    local TagValue = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.GemData:GetGemTagValue(CharacterID, GemID)
    TagValueMap[GemID] = TagValue
  end
  _SP.Logger.LogFormat("GMSystem:Gem_PrintAllGemTagValue CharacterID: %d TagValueMap: %s", CharacterID, _SP.TableToString(TagValueMap))
end

function GMSystem:Gem_GetAllGems(Param1, Param2)
  local GemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_GemTable)
  for ID, v in pairs(GemTable) do
    self:AddItem({ID, 1})
  end
end

function GMSystem:GE_Close_Debug_EnableSequencePlay(Param1, Param2)
  local GameEffectSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UGameEffectSystem.StaticClass())
  if nil == GameEffectSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:GameEffectSystem is nil"))
    return
  end
  GameEffectSystem:SetDebug_EnableSequencePlay(false)
end

function GMSystem:GE_Open_Debug_EnableSequencePlay(Param1, Param2)
  local GameEffectSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UGameEffectSystem.StaticClass())
  if nil == GameEffectSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:GameEffectSystem is nil"))
    return
  end
  GameEffectSystem:SetDebug_EnableSequencePlay(true)
end

function GMSystem:GE_Close_Debug_EnableCameraMove(Param1, Param2)
  local GameEffectSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UGameEffectSystem.StaticClass())
  if nil == GameEffectSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:GameEffectSystem is nil"))
    return
  end
  GameEffectSystem:SetDebug_EnableCameraMove(false)
end

function GMSystem:GE_Open_Debug_EnableCameraMove(Param1, Param2)
  local GameEffectSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UGameEffectSystem.StaticClass())
  if nil == GameEffectSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:GameEffectSystem is nil"))
    return
  end
  GameEffectSystem:SetDebug_EnableCameraMove(true)
end

function GMSystem:GE_RequestHotReload_ByMetaDataKey(Param1)
  if "" == Param1[1] then
    return
  end
  local GameEffectSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UGameEffectSystem.StaticClass())
  if nil == GameEffectSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:GameEffectSystem is nil"))
    return
  end
  local InMetaDataKey = tonumber(Param1[1])
  GameEffectSystem:GMRequestHotReloadGEByMetaDataKey(InMetaDataKey)
end

function GMSystem:GE_RequestHotReload_ByAssetPath(Param1)
  local GameEffectSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UGameEffectSystem.StaticClass())
  if nil == GameEffectSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:GameEffectSystem is nil"))
    return
  end
  GameEffectSystem:GMRequestHotReloadGEByAssetPath(Param1[1])
end

function GMSystem:GE_PlayGameEffect(Param1)
  if "" == Param1[1] then
    return
  end
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManager then
    _SP.Logger.LogWarn(string.format("GMSystem:GE_PlayGameEffect RoleManager is nil"))
    return
  end
  local InEffectID = tonumber(Param1[1])
  local Handle = RoleManager:PlayGameEffect(InEffectID, UE.ESPGameEffectCallType.SPGECall_RoleManager, false)
  _SP.Logger.Log(string.format("GMSystem:GE_PlayGameEffect EffectID=%d, Handle=%d", InEffectID, Handle))
end

function GMSystem:GE_PlayGameEffectLooping(Param1)
  if "" == Param1[1] then
    return
  end
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManager then
    _SP.Logger.LogWarn(string.format("GMSystem:GE_PlayGameEffectLooping RoleManager is nil"))
    return
  end
  local InEffectID = tonumber(Param1[1])
  local Handle = RoleManager:PlayGameEffectLooping(InEffectID, UE.ESPGameEffectCallType.SPGECall_RoleManager, false)
  _SP.Logger.Log(string.format("GMSystem:GE_PlayGameEffectLooping EffectID=%d, Handle=%d", InEffectID, Handle))
end

function GMSystem:GE_StopGameEffect(Param1)
  if "" == Param1[1] then
    return
  end
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManager then
    _SP.Logger.LogWarn(string.format("GMSystem:GE_StopGameEffect RoleManager is nil"))
    return
  end
  local InHandle = tonumber(Param1[1])
  RoleManager:StopGameEffect(InHandle)
  _SP.Logger.Log(string.format("GMSystem:GE_StopGameEffect Handle=%d", InHandle))
end

function GMSystem:HandleAITrainingCommand(CommandInfo)
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local SubModules = CurrentModule and CurrentModule.SubModules
  local AITrainingSubModule = SubModules and SubModules.AITrainingSubModule
  local SubSystems = AITrainingSubModule and AITrainingSubModule.SubSystems
  local AITrainingSystem = SubSystems and SubSystems.AITrainingSystem
  if nil == AITrainingSystem then
    _SP.Logger.LogWarn("GMSystem: AITrainingSubModule/AITrainingSystem is unavailable in the current module")
    return
  end
  AITrainingSystem:HandlePlayerInput(CommandInfo)
end

function GMSystem:AEU_NPCCommand(Param1, Param2)
  if type(Param1) ~= "table" then
    error("AEU_NPCCommand requires an argument table")
  end
  local Command = Param1[1]
  local Extra = type(Param2) == "table" and Param2 or {}
  local Args = "table" == type(Extra.arguments) and Extra.arguments or {}
  
  local function Arg(Name, Index, Default)
    if nil ~= Args[Name] then
      return Args[Name]
    end
    if nil ~= Param1[Index] and "" ~= Param1[Index] then
      return Param1[Index]
    end
    return Default
  end
  
  local Globals = {
    spawnArchetype = true,
    spawnInstance = true,
    spawnTeam = true,
    setAttackCharacter = true,
    showDamageInfo = true,
    showAttributeInfo = true
  }
  local Switches = {
    lockStunValue = true,
    disableStun = true,
    invincible = true
  }
  local Scope = Extra.scope or Globals[Command] and "global" or Switches[Command] and "all" or "selected"
  if Globals[Command] and "global" ~= Scope or Switches[Command] and "all" ~= Scope or not Globals[Command] and not Switches[Command] and "selected" ~= Scope and "all" ~= Scope then
    error("AEU_NPCCommand: invalid explicit scope")
  end
  if "openAITree" == Command and "selected" ~= Scope then
    error("AI tree requires one selected NPC")
  end
  local AITrainingSubModule = _SP.ModuleManager and _SP.ModuleManager:GetSubModule("AITrainingSubModule")
  local AITrainingSystem = AITrainingSubModule and AITrainingSubModule:GetSubModuleSystem("AITrainingSystem")
  local NPCDebugSystem = _SP.GetSPGameSystem(UE.USPNPCDebugSystem)
  if nil == NPCDebugSystem then
    error("AEU_NPCCommand: NPCDebugSystem is unavailable")
  end
  
  local function Number(Value, Name, Min, Max, Integer)
    local Result = tonumber(Value)
    if not Result or Result ~= Result or Result == math.huge or Result == -math.huge or Min and Min > Result or Max and Max < Result or Integer and 0 ~= Result % 1 then
      error("AEU_NPCCommand: invalid " .. Name)
    end
    return Result
  end
  
  local function Bool(Value)
    if true == Value or "true" == Value or "1" == Value then
      return true
    end
    if false == Value or "false" == Value or "0" == Value then
      return false
    end
    error("AEU_NPCCommand: expected true or false")
  end
  
  local Info = UE.FSPCommandInfo()
  local Params = Info.CommandParam
  
  local function TargetUID(Value)
    if "all" == Scope then
      Params.NPCIDs = {}
      return nil
    end
    local UID = Number(Extra.entityUid or Value, "entityUid", 1, 2147483647, true)
    Params.NPCIDs = {UID}
    return UID
  end
  
  local Config = require("Module/MainModule_MonsterTraining/SM_MT_AITraining/SMC_MT_AITraining")
  
  local function EnumByName(List, Name, Kind)
    for _, Item in ipairs(List or {}) do
      if Item.name == Name then
        return Item.type
      end
    end
    error("AEU_NPCCommand: unsupported " .. Kind .. " " .. tostring(Name))
  end
  
  local Types = UE.ENPCDebugCommand
  local Simple = {
    startGroupAI = Types.StartGroupAI,
    stopGroupAI = Types.StopGroupAI,
    stopMove = Types.StopMove,
    resetPosition = Types.ResetMonsterPosition,
    recycle = Types.RecycleMonster,
    destroy = Types.RecycleMonster,
    stopSkill = Types.StopReleaseMonsterSkill
  }
  if Simple[Command] then
    TargetUID(Param1[2])
    Info.CommandType = Simple[Command]
  elseif "spawnArchetype" == Command or "spawnInstance" == Command then
    Info.CommandType = Types.SpawnMonster
    Params.NPCIDs = {
      Number(Arg("spawnInstance" == Command and "instanceId" or "archetypeId", 2), "monster ID", 1, 2147483647, true)
    }
    Params.MonsterLevel = Number(Arg("level", 3, 1), "level", 1, 80, true)
    Params.bSpawnMonsterInstance = "spawnInstance" == Command
    local X, Y, Z = Arg("birthX", 4), Arg("birthY", 5), Arg("birthZ", 6, 0)
    if nil ~= X or nil ~= Y then
      Params.BirthPositions = {
        UE.FVector(Number(X, "birth X", -1.0E8, 1.0E8), Number(Y, "birth Y", -1.0E8, 1.0E8), Number(Z, "birth Z", -1.0E8, 1.0E8))
      }
      Params.bSetBirthPosition = true
    end
  elseif "spawnTeam" == Command then
    Info.CommandType = Types.SpawnMonsterTeam
    Params.NPCIDs = {
      Number(Arg("teamId", 2), "team ID", 1, 2147483647, true)
    }
    Params.bSpawnMonsterInstance = true
  elseif "addAffix" == Command then
    TargetUID(Param1[3])
    Info.CommandType = Types.AddAffix
    Params.AffixID = Number(Arg("affixId", 2), "affix ID", 1, 2147483647, true)
  elseif "openAITree" == Command then
    local UID = TargetUID(Param1[2])
    if not _SP.IsEditor or not UE.UAIEditorFunctionUtils then
      error("AEU_NPCCommand: AI asset editor requires Editor")
    end
    UE.UAIEditorFunctionUtils.OpenAIAssetEditor_CPP(_SP.GetWorld(), UID)
    return true
  elseif "strafeMove" == Command or "tpsMove" == Command then
    local LegacyUidOnly = Extra.arguments == nil and nil == Extra.entityUid and nil == Param1[3]
    TargetUID(LegacyUidOnly and Param1[2] or Param1[3])
    Info.CommandType = "strafeMove" == Command and Types.StrafeMove or Types.TPSMove
    Params.MoveTargetType = UE.ENPCMoveTargetType.TargetPoint
    local Angle = not LegacyUidOnly and Arg("angle", 2) or nil
    if nil ~= Angle then
      Params.MoveTargetType = UE.ENPCMoveTargetType.Direction
      Params.MoveAngleDegrees = Number(Angle, "angle", -360000, 360000)
    end
  elseif "destroyByBodyPart" == Command then
    TargetUID(Param1[3])
    Info.CommandType = Types.DestroyMonster
    Params.BodyPartID = Number(Arg("bodyPartId", 2), "body part ID", 0, 2147483647, true)
  elseif "deathByElement" == Command or "addElement" == Command or "removeElement" == Command then
    TargetUID(Param1[3])
    Info.CommandType = "deathByElement" == Command and Types.DeathByElement or "addElement" == Command and Types.AddElement or Types.RemoveElement
    Params.ElementType = EnumByName(Config.GMElementStateConfig, Arg("element", 2), "element")
  elseif "releaseSkill" == Command or "releaseSkillByRule" == Command then
    TargetUID(Param1[6])
    Info.CommandType = "releaseSkill" == Command and Types.ReleaseSkill or Types.ReleaseSkillByCheckRule
    Params.SkillGroupID = Number(Arg("skillGroupId", 2), "skill group ID", 1, 2147483647, true)
    Params.SkillIndex = Number(Arg("skillIndex", 3, 0), "skill index", 0, 2147483647, true)
    local Loop = Arg("loop", 7)
    if nil ~= Loop then
      Params.bReleaseSkillLoop = Bool(Loop)
    else
      local Count = Arg("loopCount", 4)
      Params.bReleaseSkillLoop = nil == Count or 1 ~= Number(Count, "loop count", 1, 2147483647, true)
    end
    Params.ReleaseSkillLoopInterval = Number(Arg("intervalSec", 5, 5), "interval", 0.1, 3600)
  elseif "lockStunValue" == Command then
    Info.CommandType = Types.LockStunValue
    Params.bLockStunValue = Bool(Arg("enabled", 2))
  elseif "disableStun" == Command then
    Info.CommandType = Types.DisableStun
    Params.bDisableStun = Bool(Arg("enabled", 2))
  elseif "invincible" == Command then
    Info.CommandType = Types.Invincible
    Params.bInvincible = Bool(Arg("enabled", 2))
  elseif "showDamageInfo" == Command then
    NPCDebugSystem:SetShowDamageInfoState(Bool(Arg("enabled", 2)))
    return true
  elseif "showAttributeInfo" == Command then
    NPCDebugSystem:SetShowAttributeInfoState(Bool(Arg("enabled", 2)))
    return true
  elseif "setAttribute" == Command then
    TargetUID(Param1[4])
    Info.CommandType = Types.ChangeMonsterAttribute
    Params.AttributeType = EnumByName(Config.GMEditableAttributeConfig, Arg("attribute", 2), "attribute")
    Params.AttributeValue = Number(Arg("value", 3), "attribute value", -2147483648, 2147483647, true)
  elseif "setAttackCharacter" == Command then
    if not AITrainingSystem then
      error("AEU_NPCCommand: AITrainingSystem is unavailable")
    end
    AITrainingSystem:SetSelectAttackCharacterID(Number(Arg("characterId", 2), "attack character ID", 1, 2147483647, true))
    return true
  elseif "triggerHit" == Command then
    TargetUID(Param1[4])
    Info.CommandType = Types.MonsterHit
    Params.MonsterAttackInfoBGIDNetIndex = Number(Arg("attackInfoId", 2), "attack info ID", 1, 2147483647, true)
    Params.AttackCharacterID = Number(Arg("characterId", 3), "attack character ID", 1, 2147483647, true)
  else
    error("AEU_NPCCommand: unknown command " .. tostring(Command))
  end
  NPCDebugSystem:HandlePlayerInput(Info)
  return true
end

function GMSystem:SpawnMonster(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input NPCID."))
    return
  end
  local CommandInfo = UE.FSPCommandInfo()
  local CommandParam = CommandInfo.CommandParam
  local NPCArray = _SP.SPUtil.split(Param1[1], ",")
  CommandParam.bSpawnMonsterInstance = false
  CommandParam.NPCIDs = NPCArray
  if nil ~= Param1[2] then
    local SplitArray = _SP.SPUtil.split(Param1[2], ",")
    if #SplitArray == #NPCArray * 2 then
      local BirthPositions = {}
      for i = 1, #SplitArray, 2 do
        table.insert(BirthPositions, UE.FVector(SplitArray[i], SplitArray[i + 1], 0))
      end
      CommandParam.BirthPositions = BirthPositions
      CommandParam.bSetBirthPosition = true
    end
  end
  CommandInfo.CommandType = UE.ENPCDebugCommand.SpawnMonster
  self:HandleAITrainingCommand(CommandInfo)
end

function GMSystem:SpawnMonsterInstance(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input NPCID."))
    return
  end
  local CommandInfo = UE.FSPCommandInfo()
  local CommandParam = CommandInfo.CommandParam
  local NPCArray = _SP.SPUtil.split(Param1[1], ",")
  CommandParam.bSpawnMonsterInstance = true
  CommandParam.NPCIDs = NPCArray
  if nil ~= Param1[2] then
    local SplitArray = _SP.SPUtil.split(Param1[2], ",")
    if #SplitArray == #NPCArray * 2 then
      local BirthPositions = {}
      for i = 1, #SplitArray, 2 do
        table.insert(BirthPositions, UE.FVector(SplitArray[i], SplitArray[i + 1], 0))
      end
      CommandParam.BirthPositions = BirthPositions
      CommandParam.bSetBirthPosition = true
    end
  end
  CommandInfo.CommandType = UE.ENPCDebugCommand.SpawnMonster
  self:HandleAITrainingCommand(CommandInfo)
end

function GMSystem:SpawnMonsterTeam(Param1, Param2)
  local CommandInfo = UE.FSPCommandInfo()
  CommandInfo.CommandType = UE.ENPCDebugCommand.SpawnMonsterTeam
  if "" ~= Param1[1] then
    local CommandParam = CommandInfo.CommandParam
    local NPCUniqueArray = _SP.SPUtil.split(Param1[1], ",")
    CommandParam.NPCIDs = NPCUniqueArray
  end
  self:HandleAITrainingCommand(CommandInfo)
end

function GMSystem:StartGroupAI(Param1, Param2)
  local CommandInfo = UE.FSPCommandInfo()
  CommandInfo.CommandType = UE.ENPCDebugCommand.StartGroupAI
  if "" ~= Param1[1] and string.find(Param1[1], ",") then
    local CommandParam = CommandInfo.CommandParam
    local NPCUniqueArray = _SP.SPUtil.split(Param1[1], ",")
    CommandParam.NPCIDs = NPCUniqueArray
  end
  self:HandleAITrainingCommand(CommandInfo)
end

function GMSystem:StopGroupAI(Param1, Param2)
  local CommandInfo = UE.FSPCommandInfo()
  CommandInfo.CommandType = UE.ENPCDebugCommand.StopGroupAI
  if "" ~= Param1[1] then
    local CommandParam = CommandInfo.CommandParam
    local NPCUniqueArray = _SP.SPUtil.split(Param1[1], ",")
    CommandParam.NPCIDs = NPCUniqueArray
  end
  self:HandleAITrainingCommand(CommandInfo)
end

function GMSystem:ResetMonsterPosition(Param1, Param2)
  local CommandInfo = UE.FSPCommandInfo()
  CommandInfo.CommandType = UE.ENPCDebugCommand.ResetMonsterPosition
  if "" ~= Param1[1] then
    local CommandParam = CommandInfo.CommandParam
    local NPCUniqueArray = _SP.SPUtil.split(Param1[1], ",")
    CommandParam.NPCIDs = NPCUniqueArray
  end
  self:HandleAITrainingCommand(CommandInfo)
end

function GMSystem:RecycleMonster(Param1, Param2)
  local CommandInfo = UE.FSPCommandInfo()
  CommandInfo.CommandType = UE.ENPCDebugCommand.RecycleMonster
  if "" ~= Param1[1] then
    local CommandParam = CommandInfo.CommandParam
    local NPCUniqueArray = _SP.SPUtil.split(Param1[1], ",")
    CommandParam.NPCIDs = NPCUniqueArray
  end
  self:HandleAITrainingCommand(CommandInfo)
end

function GMSystem:DestroyMonster(Param1, Param2)
  if "" == Param1[1] and "" == Param1[2] then
    _SP.Logger.LogError(string.format("Please input params."))
    return
  end
  local CommandInfo = UE.FSPCommandInfo()
  local CommandParam = CommandInfo.CommandParam
  if "" ~= Param1[1] then
    local SplitArray = _SP.SPUtil.split(Param1[1], ",")
    if #SplitArray < 1 then
      _SP.Logger.LogError(string.format("Param1 Input error."))
      return
    end
    CommandParam.DeadSkillTag = SplitArray[1]
  elseif "" ~= Param1[2] then
    CommandParam.BodyPartID = tonumber(Param1[2])
  end
  CommandInfo.CommandType = UE.ENPCDebugCommand.DestroyMonster
  if "" ~= Param1[3] then
    local NPCUniqueArray = _SP.SPUtil.split(Param1[3], ",")
    CommandParam.NPCIDs = NPCUniqueArray
  end
  self:HandleAITrainingCommand(CommandInfo)
end

local function DispatchMonsterAxisMove(GM, Param1, CommandType)
  if type(Param1) ~= "table" or "0" ~= Param1[1] and "1" ~= Param1[1] or type(Param1[2]) ~= "string" then
    _SP.Logger.LogWarn("Monster axis move GM requires {\"0|1\", \"UID,...\"}; explicit empty UID string means all.")
    return
  end
  local UIDText, UIDs = Param1[2], {}
  if "" ~= UIDText then
    if UIDText:sub(1, 1) == "," or UIDText:sub(-1) == "," or UIDText:find(",,", 1, true) then
      _SP.Logger.LogWarn("Monster axis move GM: invalid UID list.")
      return
    end
    for _, Text in ipairs(_SP.SPUtil.split(UIDText, ",")) do
      local UID = tonumber(Text)
      if not (Text:match("^%d+$") and UID) or UID <= 0 or UID > 2147483647 then
        _SP.Logger.LogWarn("Monster axis move GM: expected positive int32 monster UIDs.")
        return
      end
      UIDs[#UIDs + 1] = UID
    end
    if 0 == #UIDs then
      return
    end
  end
  local CommandInfo = UE.FSPCommandInfo()
  CommandInfo.CommandType = CommandType
  CommandInfo.CommandParam.bDisableMove = "1" == Param1[1]
  CommandInfo.CommandParam.NPCIDs = UIDs
  GM:HandleAITrainingCommand(CommandInfo)
end

function GMSystem:DisableMonsterHorizontalMove(Param1, Param2)
  DispatchMonsterAxisMove(self, Param1, UE.ENPCDebugCommand.SetMonsterHorizontalMoveDisabled)
end

function GMSystem:DisableMonsterVerticalMove(Param1, Param2)
  DispatchMonsterAxisMove(self, Param1, UE.ENPCDebugCommand.SetMonsterVerticalMoveDisabled)
end

function GMSystem:StrafeMove(Param1, Param2)
  local CommandInfo = UE.FSPCommandInfo()
  local CommandParam = CommandInfo.CommandParam
  if "" ~= Param1[1] then
    local AngleDegrees = tonumber(Param1[1])
    CommandParam.MoveAngleDegrees = AngleDegrees
    CommandParam.MoveTargetType = UE.ENPCMoveTargetType.Direction
  else
    CommandParam.MoveTargetType = UE.ENPCMoveTargetType.TargetPoint
  end
  CommandInfo.CommandType = UE.ENPCDebugCommand.StrafeMove
  if "" ~= Param1[2] then
    local NPCUniqueArray = _SP.SPUtil.split(Param1[2], ",")
    CommandParam.NPCIDs = NPCUniqueArray
  end
  self:HandleAITrainingCommand(CommandInfo)
end

function GMSystem:TPSMove(Param1, Param2)
  local CommandInfo = UE.FSPCommandInfo()
  local CommandParam = CommandInfo.CommandParam
  if "" ~= Param1[1] then
    local AngleDegrees = tonumber(Param1[1])
    CommandParam.MoveAngleDegrees = AngleDegrees
    CommandParam.MoveTargetType = UE.ENPCMoveTargetType.Direction
  else
    CommandParam.MoveTargetType = UE.ENPCMoveTargetType.TargetPoint
  end
  CommandInfo.CommandType = UE.ENPCDebugCommand.TPSMove
  if "" ~= Param1[2] then
    local NPCUniqueArray = _SP.SPUtil.split(Param1[2], ",")
    CommandParam.NPCIDs = NPCUniqueArray
  end
  self:HandleAITrainingCommand(CommandInfo)
end

function GMSystem:StopMove(Param1, Param2)
  local CommandInfo = UE.FSPCommandInfo()
  CommandInfo.CommandType = UE.ENPCDebugCommand.StopMove
  if "" ~= Param1[1] then
    local CommandParam = CommandInfo.CommandParam
    local NPCUniqueArray = _SP.SPUtil.split(Param1[1], ",")
    CommandParam.NPCIDs = NPCUniqueArray
  end
  self:HandleAITrainingCommand(CommandInfo)
end

function GMSystem:ReleaseMonsterSkill(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input params."))
    return
  end
  local CommandInfo = UE.FSPCommandInfo()
  local CommandParam = CommandInfo.CommandParam
  local SkillGroupID = tonumber(Param1[1])
  CommandParam.SkillGroupID = SkillGroupID
  if "" == Param1[2] then
    CommandParam.SkillIndex = 0
  else
    CommandParam.SkillIndex = tonumber(Param1[2])
  end
  if "" == Param1[3] then
    CommandParam.bReleaseSkillLoop = true
  else
    local bReleaseSkillLoopNum = tonumber(Param1[3])
    if 1 == bReleaseSkillLoopNum then
      CommandParam.bReleaseSkillLoop = false
    else
      CommandParam.bReleaseSkillLoop = true
    end
  end
  if "" ~= Param1[4] then
    CommandParam.ReleaseSkillLoopInterval = tonumber(Param1[4])
  end
  CommandInfo.CommandType = UE.ENPCDebugCommand.ReleaseSkill
  if "" ~= Param1[5] then
    local NPCUniqueArray = _SP.SPUtil.split(Param1[5], ",")
    CommandParam.NPCIDs = NPCUniqueArray
  end
  CommandInfo.CommandParam = CommandParam
  self:HandleAITrainingCommand(CommandInfo)
end

function GMSystem:ReleaseMonsterSkillByCheckRule(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input params."))
    return
  end
  local CommandInfo = UE.FSPCommandInfo()
  local CommandParam = CommandInfo.CommandParam
  local SkillGroupID = tonumber(Param1[1])
  CommandParam.SkillGroupID = SkillGroupID
  if "" == Param1[2] then
    CommandParam.SkillIndex = 0
  else
    CommandParam.SkillIndex = tonumber(Param1[2])
  end
  if "" == Param1[3] then
    CommandParam.bReleaseSkillLoop = true
  else
    local bReleaseSkillLoopNum = tonumber(Param1[3])
    if 1 == bReleaseSkillLoopNum then
      CommandParam.bReleaseSkillLoop = false
    else
      CommandParam.bReleaseSkillLoop = true
    end
  end
  if "" ~= Param1[4] then
    CommandParam.ReleaseSkillLoopInterval = tonumber(Param1[4])
  end
  CommandInfo.CommandType = UE.ENPCDebugCommand.ReleaseSkillByCheckRule
  if "" ~= Param1[5] then
    local NPCUniqueArray = _SP.SPUtil.split(Param1[5], ",")
    CommandParam.NPCIDs = NPCUniqueArray
  end
  CommandInfo.CommandParam = CommandParam
  _SP.ModuleManager.CurrentModule.SubModules.AITrainingSubModule.SubSystems.AITrainingSystem:HandlePlayerInput(CommandInfo)
end

function GMSystem:TrackComponentTest_SetTrackTo(Param1)
  local TrackSubModule = _SP.ModuleManager.CurrentModule.SubModules.NavigationTrackModule
  if TrackSubModule then
    TrackSubModule.SubSystems.NavigationTrackManager:RequestCreateNavigationTrack(1, Param1[1], Param1[2], Param1[3])
  end
end

function GMSystem:StopReleaseMonsterSkill(Param1, Param2)
  local CommandInfo = UE.FSPCommandInfo()
  CommandInfo.CommandType = UE.ENPCDebugCommand.StopReleaseMonsterSkill
  if "" ~= Param1[1] then
    local CommandParam = CommandInfo.CommandParam
    local NPCUniqueArray = _SP.SPUtil.split(Param1[1], ",")
    CommandParam.NPCIDs = NPCUniqueArray
  end
  _SP.ModuleManager.CurrentModule.SubModules.AITrainingSubModule.SubSystems.AITrainingSystem:HandlePlayerInput(CommandInfo)
end

function GMSystem:ShowDistance()
  if self.DrawDistanceLines == nil or self.DrawDistanceLines == false then
    self.DistanceText = {}
    self.DistanceTextClass = UE.UClass.Load("/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GM/UMG_Common_Text.UMG_Common_Text_C")
    self.DrawDistanceLines = true
  end
end

function GMSystem:HideDistance()
  if self.DrawDistanceLines then
    self.DrawDistanceLines = false
    self:DisableAllTexts()
    UE.USPGameLuaFunctionLibrary.FlushLines(_SP.GetWorld())
  end
end

function GMSystem:PageUp()
  local AllMonsters = self:GetAllMonsters()
  if #AllMonsters < 2 then
    return
  end
  local CurHardLockTarget = self:GetCurHardLockTarget()
  local NextLockIndex = 1
  for i = 1, #AllMonsters do
    if AllMonsters[i] == CurHardLockTarget then
      NextLockIndex = i
      break
    end
  end
  if 1 == NextLockIndex then
    NextLockIndex = #AllMonsters
  else
    NextLockIndex = NextLockIndex - 1
  end
  self:SetHardLockTarget(AllMonsters[NextLockIndex])
end

function GMSystem:PageDown()
  local AllMonsters = self:GetAllMonsters()
  if #AllMonsters < 2 then
    return
  end
  local CurHardLockTarget = self:GetCurHardLockTarget()
  local NextLockIndex = 1
  for i = 1, #AllMonsters do
    if AllMonsters[i] == CurHardLockTarget then
      NextLockIndex = i
      break
    end
  end
  if NextLockIndex == #AllMonsters then
    NextLockIndex = 1
  else
    NextLockIndex = NextLockIndex + 1
  end
  self:SetHardLockTarget(AllMonsters[NextLockIndex])
end

function GMSystem:GetAllMonsters()
  local MonsterSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleMonsterSystem.StaticClass())
  if MonsterSystem then
    return MonsterSystem:k2_GetAllMonsters():ToTable()
  end
end

function GMSystem:GetCurHardLockTarget()
  return _SP.LockSystem:GetLockedTarget()
end

function GMSystem:SetHardLockTarget(Target)
  return _SP.LockSystem:SetHardLockTarget(Target)
end

function GMSystem:DrawLineAndText(StartActor, EndActor, DeltaTime, DistanceText)
  local Startlocation = StartActor:K2_GetActorLocation()
  local EndLocation = EndActor:K2_GetActorLocation()
  UE.USPGameLuaFunctionLibrary.DrawLineWithFlush(_SP.GetWorld(), Startlocation, EndLocation, UE.FLinearColor(1, 0, 0), 2)
  local Distance = UE.UKismetMathLibrary.Vector_Distance(Startlocation, EndLocation)
  local MidPoint = (Startlocation + EndLocation) * 0.5
  local success, ScreenPos = UE.USPGameLuaFunctionLibrary.ProjectWorldPositionToScreenPosition(_SP.GetWorld(), MidPoint)
  local scale = UE.UWidgetLayoutLibrary.GetViewportScale(_SP.GetWorld())
  ScreenPos = ScreenPos / scale
  DistanceText.TargetTextBlock.Slot:SetPosition(ScreenPos)
  local str = string.format("%.2f", Distance)
  DistanceText.TargetTextBlock:SetText(str)
end

function GMSystem:DisableAllTexts()
  if self.DistanceText then
    for i = 1, #self.DistanceText do
      self.DistanceText[i].TargetTextBlock:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function GMSystem:ExternDistanceText(num)
  if self.DistanceText then
    while num > #self.DistanceText do
      local widget = UE.UWidgetBlueprintLibrary.Create(_SP.GetWorld(), self.DistanceTextClass)
      self.DistanceText[#self.DistanceText + 1] = widget
      widget:AddToViewport()
    end
  end
end

function GMSystem:DrawLines(DeltaTime)
  if self.DrawDistanceLines then
    local CurCharacter
    local System = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
    if System then
      CurCharacter = System:Ca_GetCurrentCharacter()
    end
    if CurCharacter then
      UE.USPGameLuaFunctionLibrary.FlushLines(_SP.GetWorld())
      local CurHardLockTarget = self:GetCurHardLockTarget()
      self:DisableAllTexts()
      if CurHardLockTarget then
        self:ExternDistanceText(1)
        if self.DistanceText and #self.DistanceText >= 1 then
          self.DistanceText[1].TargetTextBlock:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          self:DrawLineAndText(CurCharacter, CurHardLockTarget, DeltaTime, self.DistanceText[1])
        end
      else
        local AllMonsters = self:GetAllMonsters()
        self:ExternDistanceText(#AllMonsters)
        for i = 1, #AllMonsters do
          self.DistanceText[i].TargetTextBlock:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          self:DrawLineAndText(CurCharacter, AllMonsters[i], DeltaTime, self.DistanceText[i])
        end
      end
    end
  end
end

function GMSystem:InputMonsterUID(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input MonsterUID!"))
    return
  end
  local SplitArray = _SP.SPUtil.split(Param1[1], ",", false)
  local MonsterUID = tonumber(SplitArray[1])
  local TempSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleMonsterSystem.StaticClass())
  if nil ~= TempSystem then
    TempSystem:SetDebugMonsterUID(MonsterUID)
  end
end

function GMSystem:ForceAllCharacterStealth(Param1, Param2)
  local NPCDebugSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPNPCDebugSystem.StaticClass())
  if nil == NPCDebugSystem then
    _SP.Logger.LogWarn("GMSystem:ForceAllCharacterStealth NPCDebugSystem is nil")
    return
  end
  NPCDebugSystem:ForceAllCharacterStealth()
end

function GMSystem:ForceAllCharacterUnStealth(Param1, Param2)
  local NPCDebugSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPNPCDebugSystem.StaticClass())
  if nil == NPCDebugSystem then
    _SP.Logger.LogWarn("GMSystem:ForceAllCharacterUnStealth NPCDebugSystem is nil")
    return
  end
  NPCDebugSystem:ForceAllCharacterUnStealth()
end

function GMSystem:NetBad(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    _SP.NetWork:SetNetBad(false)
    self.currentCheckBoxValue[Text] = false
  else
    _SP.NetWork:SetNetBad(true)
    self.currentCheckBoxValue[Text] = true
  end
end

function GMSystem:ShowPackageLog(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    _SP.NetWork:SetPackageDebug(false)
    self.currentCheckBoxValue[Text] = false
  else
    _SP.NetWork:SetPackageDebug(true)
    self.currentCheckBoxValue[Text] = true
  end
end

function GMSystem:ShowPackageBodyLog(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    _SP.NetWork:SetBodyDebug(false)
    self.currentCheckBoxValue[Text] = false
  else
    _SP.NetWork:SetBodyDebug(true)
    self.currentCheckBoxValue[Text] = true
  end
end

function GMSystem:SetDisableLoginProtoMD5(Param1, Param2)
  local Text = "SetDisableLoginProtoMD5"
  if Param2 and Param2.cmdInfo and Param2.cmdInfo.Text then
    Text = Param2.cmdInfo.Text
  end
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2 and Param2.CheckBoxSaveValue or false
  local bDisableLoginProtoMD5 = not CurrentValue
  self.currentCheckBoxValue[Text] = bDisableLoginProtoMD5
  local moduleManager = _SP.ModuleManager
  local subModules = moduleManager.CurrentModule.SubModules
  local subSystems = subModules.LoginV1.SubSystems
  local loginSys = subSystems and subSystems.SystemV1 or nil
  if nil == loginSys or loginSys.SetDisableLoginProtoMD5 == nil then
    _SP.Logger.LogWarn("[LOGIN_PROCEDURE][GM] LoginV1.SystemV1 or SetDisableLoginProtoMD5 is nil, skip")
    return
  end
  loginSys:SetDisableLoginProtoMD5(bDisableLoginProtoMD5)
  if bDisableLoginProtoMD5 then
    _SP.Logger.LogWarn("[LOGIN_PROCEDURE][GM] Next login will NOT send proto_md5")
  else
    _SP.Logger.Log("[LOGIN_PROCEDURE][GM] Next login WILL send proto_md5")
  end
end

function GMSystem:DisplayActiveTasksClaimEffect(Param1)
  local DetectiveGuideUIModule = _SP.ModuleManager.CurrentModule.SubModules.DetectiveGuideUIModule
  if nil ~= DetectiveGuideUIModule then
    DetectiveGuideUIModule:DisplayActiveTasksClaimEffect(tonumber(Param1[1]))
  end
end

function GMSystem:OpenItemComposeUI(Param1, Param2)
  local DataTable = {
    ItemComposeType = tonumber(Param1[1]),
    ItemComposeID = tonumber(Param1[2])
  }
  _SP.SystemFunctionController:SwitchGroupByUserOperation("ItemComposeUI", nil ~= Param1 and nil ~= Param2 and DataTable or nil, "ItemComposeUI")
end

function GMSystem:SetHighPackLog(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    _SP.NetWork:SetHighPackLog(false)
    self.currentCheckBoxValue[Text] = false
  else
    _SP.NetWork:SetHighPackLog(true)
    self.currentCheckBoxValue[Text] = true
  end
end

function GMSystem:UploadBaseDebugInfo(Param1, Param2)
  _SP.DataReportManager:CopyDataToBoard()
end

local SEVERITY_MAP = {
  ["\232\135\180\229\145\189"] = "1",
  ["\228\184\165\233\135\141"] = "2",
  ["\228\184\128\232\136\172"] = "3",
  ["\229\187\186\232\174\174"] = "ofwpxrxgj"
}
local APPEAR_MAP = {
  ["\229\191\133\231\142\176"] = "1p7xffvol",
  ["\229\129\182\231\142\176"] = "95nxoj45x"
}
local MODULE_MAP = {
  ["\232\167\146\232\137\178"] = "je9lyjwlu",
  ["\229\176\143\230\128\170"] = "x_dxs0g0d",
  ["\231\178\190\232\139\177\230\128\170"] = "aufnjewk0",
  BOSS = "ug56kjuc6",
  ["\230\149\176\229\128\188"] = "j5ao1ktwu",
  ["\230\136\152\230\150\151\231\142\169\230\179\149"] = "01ah3scvq",
  ["\231\179\187\231\187\159\229\159\186\229\187\186"] = "b2x61qte8",
  ["\230\156\141\229\138\161\229\153\168\232\191\144\232\144\165"] = "v9moqj1_2",
  ["\229\133\187\230\136\144\230\148\182\233\155\134"] = "nf8o6w2mz",
  ["\233\129\147\229\133\183\232\131\140\229\140\133"] = "r0d3enugx",
  ["\229\149\134\229\186\151\230\182\136\232\128\151"] = "3gankt4oq",
  ["\231\179\187\231\187\159\229\133\165\229\143\163"] = "nqbs3klcb",
  ["\232\167\163\233\148\129\231\166\129\231\148\168"] = "a1ytgqn7w",
  ["\231\142\169\230\179\149\239\188\136\231\179\187\231\187\159\229\138\159\232\131\189\239\188\137"] = "_v1jyzjuw",
  ["\230\150\176\230\137\139\230\140\135\229\188\149"] = "jii2hz7zm",
  ["\230\148\175\228\187\152"] = "g_n6w35jh",
  ["\231\153\187\229\189\149"] = "5vk1nayjv",
  ["\228\184\147\233\161\185"] = "hm1m2e521",
  ["\230\142\162\231\180\162\231\142\169\230\179\149"] = "xtgvclt9u",
  ["\232\167\163\229\175\134\231\142\169\230\179\149"] = "54bo47b5u",
  ["\229\164\167\228\184\150\231\149\140\230\136\152\230\150\151\231\142\169\230\179\149"] = "fypfdyfau",
  ["\229\164\167\228\184\150\231\149\140\231\187\188\229\144\136\231\142\169\230\179\149"] = "6dlbaqhun",
  ["\229\164\167\228\184\150\231\149\140\229\159\186\229\187\186\229\138\159\232\131\189"] = "dyg486dw0",
  ["\231\137\185\230\174\138\231\167\187\229\138\168"] = "6ltmg4cww",
  ["\232\189\189\229\133\183"] = "zveo7z5kh",
  ["\229\156\176\229\155\190"] = "1ry9urpa7",
  POI = "sy52ru2ij",
  ["\229\164\167\228\184\150\231\149\140\229\156\186\230\153\175\229\138\159\232\131\189"] = "ywg9ewo6h",
  ["\229\149\134\233\147\186/\229\149\134\232\180\169/\231\137\169\228\187\182"] = "4hf5wwz5s",
  ["\229\137\175\230\156\172\229\156\186\230\153\175"] = "j8tgdp4y_",
  ["\231\137\185\230\174\138\229\187\186\231\173\145"] = "6jazrhqa8",
  ["NPC\231\148\159\230\128\129"] = "ooatqwnr8",
  ["\233\135\135\233\155\134\231\137\169"] = "q6bbbfx1u",
  ["\231\142\175\229\162\131\231\148\159\230\128\129"] = "k8k5j50al",
  ["\232\191\144\232\144\165\230\180\187\229\138\168"] = "bog00vx9p",
  ["\230\155\157\229\133\137\230\180\187\229\138\168"] = "n9kl257oh",
  ["\229\184\184\233\169\187\230\180\187\229\138\168"] = "5ti9twg6t",
  ["\228\184\187\231\186\191\230\142\165\229\133\165\231\142\169\230\179\149"] = "p_cdd25bj",
  ["\228\184\187\231\186\191\228\187\187\229\138\161\229\138\159\232\131\189"] = "pofmajepd",
  ["\228\184\187\231\186\191\239\188\136\229\186\143\231\171\160/\231\172\172\228\184\128\229\185\149/\231\172\172\228\186\140\229\185\149\239\188\137"] = "6fev172fh",
  ["\230\148\175\231\186\191\228\187\187\229\138\161"] = "rou6xcsvk",
  ["\230\181\183\229\164\150"] = "_iul0zzxg",
  ["\232\167\146\232\137\178\231\190\142\230\156\175"] = "34ax9m1sr",
  ["\229\156\186\230\153\175\231\190\142\230\156\175"] = "97ckt8_8w",
  ["\230\188\148\229\135\186\231\190\142\230\156\175"] = "bj385ozrz",
  ["\230\136\152\230\150\151\229\186\149\229\177\130"] = "kron85ne_",
  ["\230\128\170\231\137\169\229\186\149\229\177\130"] = "zq3klvjl3",
  ["\229\137\167\230\131\133"] = "d9ga151ib",
  ["\230\180\187\229\138\168\229\159\186\229\187\186"] = "fli2o9lv1",
  ["\230\148\175\231\186\191\230\142\165\229\133\165\231\142\169\230\179\149"] = "orlimstit",
  ["\228\184\187\231\186\191\239\188\136\231\172\172\228\184\137\229\185\149/\231\172\172\229\155\155\229\185\149\239\188\137"] = "ols9l3g_o",
  ["\230\142\168\231\144\134\228\187\187\229\138\161/\232\167\146\232\137\178\230\148\175\231\186\191"] = "yis7vixpi",
  ["\229\184\130\230\176\145\230\148\175\231\186\191"] = "iluxm4pol",
  ["\229\188\149\229\175\188&\231\170\129\231\160\180\228\187\187\229\138\161"] = "iwg5awyhe",
  ["\229\140\186\229\159\159\231\186\191\231\180\162\230\157\191"] = "vgjsx12h2",
  ["\231\186\166\228\188\154\228\187\187\229\138\161"] = "157hvs0_a",
  ["\230\148\175\231\186\191\228\187\187\229\138\161\229\138\159\232\131\189"] = "jkf3u_z4d",
  ["ABC\231\177\187\229\137\167\230\131\133"] = "eqp7jo_7i",
  ["EF\231\177\187\229\137\167\230\131\133"] = "otg0hobxy",
  ["\232\181\132\228\186\167\230\138\165\233\148\153"] = "kc1d18203",
  ["LUA\230\138\165\233\148\153"] = "673jnwn_a"
}
local PLATFORM_MAP = {
  ["\231\188\150\232\190\145\229\153\168"] = "p6da54537",
  IOS = "2hphtbu7i",
  PC = "wewds8xsq",
  Android = "4rjzkjhbd",
  ["\230\168\161\230\139\159\229\153\168"] = "lyu3epypn"
}
local P4STEAM_MAP = {
  ["Ver_1.0.0/Dev"] = "iv3kd9o9d",
  ["Ver_1.0.0/Weekly"] = "qidr867h9",
  ["Ver_1.0.0/Milestone_CBT1_Dev"] = "te3hj5poa",
  ["Ver_1.0.0/Milestone_CBT1_Weekly"] = "jjc5co8ws",
  ["Ver_1.0.0/Milestone_banshu_Dev"] = "yodw8grn5",
  ["Ver_1.0.0/Milestone_banshu_Weekly"] = "wn1in5hgo",
  ["Ver_1.0.0/Engine_FeatureTest_PCGCombine"] = "olxltepkr",
  ["Ver_1.0.0/Milestone_202508_CJ_Dev"] = "u5vhpqpnu",
  ["Ver_1.0.0/Milestone_202508_CJ_Weekly"] = "aa_icbyi6",
  ["Ver1.0.0_20241230_Dev_Weekly"] = "c0g6tdl3y",
  Ver_CE = "f00nnh8g8",
  ["Ver1.0.0_MileStone_PV_20250410"] = "2m4emblze"
}

function GMSystem:OneKeyOPenIssueParamCheck(m, k)
  local o = m[k]
  return nil ~= o, o
end

function GMSystem:OneKeyOPenIssueParamPlatformCheck(k)
  local k_ = k
  if "Editor" == k then
    k_ = "\231\188\150\232\190\145\229\153\168"
  elseif "Win64" == k then
    k_ = "PC"
  end
  local o = PLATFORM_MAP[k_]
  return nil ~= o, o, k_
end

function GMSystem:BuildMultipartBody(fields, files)
  local PathUtil = require("Util/PathUtil/PathUtil")
  local boundary = string.format("----SPGMIssue_%d_%d", os.time(), math.random(100000, 999999))
  local CRLF = "\r\n"
  local delim = "--" .. boundary .. CRLF
  local closing = "--" .. boundary .. "--" .. CRLF
  local parts = {}
  if fields then
    for name, value in pairs(fields) do
      parts[#parts + 1] = delim
      parts[#parts + 1] = string.format("Content-Disposition: form-data; name=\"%s\"%s%s", name, CRLF, CRLF)
      parts[#parts + 1] = tostring(value)
      parts[#parts + 1] = CRLF
    end
  end
  if files then
    for _, f in ipairs(files) do
      local bytes = UE.USPLoadManagerSystem.LoadFileBinarySharedRead_CPP(f.path, "", PathUtil.DirectoryType.Saved)
      if not bytes or "" == bytes then
        return nil, nil, string.format("read file failed: %s", tostring(f.path))
      end
      local fname = string.match(f.path, "([^/\\]+)$") or f.path
      parts[#parts + 1] = delim
      parts[#parts + 1] = string.format("Content-Disposition: form-data; name=\"%s\"; filename=\"%s\"%s", f.name, fname, CRLF)
      parts[#parts + 1] = string.format("Content-Type: %s%s%s", f.mime, CRLF, CRLF)
      parts[#parts + 1] = bytes
      parts[#parts + 1] = CRLF
    end
  end
  parts[#parts + 1] = closing
  return table.concat(parts), boundary, nil
end

function GMSystem:OneKeyOPenIssue(Param1, Param2)
  local Handler
  if nil ~= Param1 and nil ~= Param1[1] then
    Handler = Param1[1]
  end
  if nil == Handler or "" == Handler then
    _SP.Logger.LogWarn("GMSystem:OneKeyOPenIssue \231\188\186\229\176\145\229\145\189\228\187\164\232\161\140\229\143\130\230\149\176 handler")
    return
  end
  local Severity = "\228\184\128\232\136\172"
  if nil ~= Param1 and nil ~= Param1[2] then
    Severity = Param1[2]
  end
  local ok, Severity_Value = self:OneKeyOPenIssueParamCheck(SEVERITY_MAP, Severity)
  if not ok then
    _SP.Logger.LogWarn("GMSystem:OneKeyOPenIssue \228\184\165\233\135\141\231\168\139\229\186\166\229\143\130\230\149\176\233\148\153\232\175\175 Severity=" .. Severity)
    return
  end
  local Owner
  if nil ~= Param1 and nil ~= Param1[3] then
    Owner = Param1[3]
  end
  if nil == Owner or "" == Owner then
    _SP.Logger.Log("GMSystem:OneKeyOPenIssue \231\188\186\229\176\145\229\145\189\228\187\164\232\161\140\229\143\130\230\149\176 Owner")
    return
  end
  local Appear = "\229\191\133\231\142\176"
  if nil ~= Param1 and nil ~= Param1[4] then
    Appear = Param1[4]
  end
  local ok, Appear_Value = self:OneKeyOPenIssueParamCheck(APPEAR_MAP, Appear)
  if not ok then
    _SP.Logger.LogWarn("GMSystem:OneKeyOPenIssue \230\152\175\229\144\166\229\191\133\231\142\176\229\143\130\230\149\176\233\148\153\232\175\175 Appear=" .. Appear)
    return
  end
  local Module = ""
  if nil ~= Param1 and nil ~= Param1[5] then
    Module = Param1[5]
  end
  local ok, Module_Value = self:OneKeyOPenIssueParamCheck(MODULE_MAP, Module)
  if not ok then
    _SP.Logger.LogWarn("GMSystem:OneKeyOPenIssue \230\168\161\229\157\151\229\143\130\230\149\176\233\148\153\232\175\175 Module=" .. Module)
    return
  end
  local ExtraInfo = ""
  if nil ~= Param1 and nil ~= Param1[7] and "" ~= Param1[7] then
    ExtraInfo = Param1[7]
  end
  _SP.Logger.LogWarn(string.format("[OPEN_ISSUE][GM] OneKeyOPenIssue handler=%s, Severity=%s, Owner=%s, Appear=%s, Module=%s", Handler, Severity, Owner, Appear, Module))
  local CL = _SP.CPPUtil.GetProjectCL()
  local Stream = _SP.CPPUtil.GetStream()
  Stream = string.gsub(Stream, "//Silver/", "")
  local ok, Stream_Value = self:OneKeyOPenIssueParamCheck(P4STEAM_MAP, Stream)
  if not ok then
    _SP.Logger.LogWarn("GMSystem:OneKeyOPenIssue \232\142\183\229\143\150\229\143\145\231\142\176\229\136\134\230\148\175\229\143\130\230\149\176\233\148\153\232\175\175 Stream=" .. Stream)
    return
  end
  local player = UE.UGameplayStatics.GetPlayerPawn(_SP.GetWorld(), 0)
  if nil ~= player then
    local pos = player:K2_GetActorLocation()
    local x = math.floor(pos.x + 0.5)
    local y = math.floor(pos.y + 0.5)
    local z = math.floor(pos.z + 0.5)
    _SP.Logger.LogWarn(string.format("[OPEN_ISSUE][GM] OneKeyOPenIssue x=%d, y=%d, z=%d", x, y, z))
  else
    _SP.Logger.LogWarn("GMSystem:OneKeyOPenIssue \231\142\169\229\174\182\230\173\164\230\151\182\229\143\175\232\131\189\230\156\170\231\148\159\230\136\144\239\188\140\232\183\179\232\191\135\229\157\144\230\160\135\232\174\176\229\189\149")
  end
  local version = CPPUtil.GetLastestVersion()
  _SP.Logger.LogWarn(string.format("[OPEN_ISSUE][GM] OneKeyOPenIssue version=%s", version))
  local kind = CPPUtil.TargetType()
  local ok, platform_Value, platform = self:OneKeyOPenIssueParamPlatformCheck(kind)
  if not ok then
    _SP.Logger.LogWarn("GMSystem:OneKeyOPenIssue \232\142\183\229\143\150\230\184\184\230\136\143\229\185\179\229\143\176\229\143\130\230\149\176\233\148\153\232\175\175 kind=" .. kind)
    return
  end
  _SP.Logger.LogWarn(string.format("[OPEN_ISSUE][GM] OneKeyOPenIssue platform=%s", platform))
  local m = _SP.ModuleManager.CurrentModule.SubModules.GMSubModule
  if m then
    m:CloseGMView()
  end
  local screenshotAbs = UE.UKismetSystemLibrary.GetProjectSavedDirectory() .. "Screenshots/oneym_gm_issue.png"
  local r = UE.USPUIFunctionLibrary.CaptureScreenshot(screenshotAbs)
  local fields = {
    bug_desc = ExtraInfo,
    changelist = tostring(CL),
    platform = platform,
    planner_owner = Owner,
    biz_module = Module,
    reporter = Handler,
    severity = Severity,
    reproducibility = Appear,
    source = "GM\228\184\128\233\148\174\229\188\128\229\141\149",
    simulate = "false"
  }
  local files = {
    {
      name = "log_file",
      path = "Logs/SilverPalace.log",
      mime = "text/plain"
    },
    {
      name = "screenshot",
      path = "Screenshots/oneym_gm_issue.png",
      mime = "image/png"
    }
  }
  local body, boundary, err = self:BuildMultipartBody(fields, files)
  if not body then
    _SP.Logger.LogWarn(string.format("[OPEN_ISSUE][GM] OneKeyOPenIssue build body failed: %s", err or "?"))
    return
  end
  local url = "http://10.160.68.211:5050/issue/qaBugReport/agent/submit"
  local content_type = "multipart/form-data; boundary=" .. boundary
  _SP.Logger.LogWarn(string.format("[OPEN_ISSUE][GM] OneKeyOPenIssue submit url=%s body=%d bytes", url, #body))
  local uuid = UE.USPHttpHelper.GetInst():HttpPostBinary_CPP(url, body, function(respBody, success, _)
    _SP.Logger.LogWarn(string.format("[OPEN_ISSUE][GM] OneKeyOPenIssue resp success=%s body=%s", tostring(success), tostring(respBody)))
  end, "", "", content_type, 600)
  _SP.Logger.LogWarn(string.format("[OPEN_ISSUE][GM] OneKeyOPenIssue uuid=%s", tostring(uuid)))
end

function GMSystem:Automation_RunCommand(Param1, Param2)
end

function GMSystem:Automation_RecordRoute(Params)
end

function GMSystem:Automation_StopRecordRoute()
end

function GMSystem:Automation_Stop(Param1, Param2)
end

function GMSystem:Automation_Pause(Param1, Param2)
end

function GMSystem:Automation_Resume(Param1, Param2)
end

function GMSystem:Automation_GetState(Param1, Param2)
end

function GMSystem:Automation_EnablePlayerInput(Param1, Param2)
end

function GMSystem:Automation_DisablePlayerInput(Param1, Param2)
end

function GMSystem:Performance_PathFinding_Swarm_Mem(Param1, Param2)
end

function GMSystem:Performance_PathFinding_Coffee_Shop_Mem(Param1, Param2)
end

function GMSystem:Performance_PathFinding_PoliceStation_Mem(Param1, Param2)
end

function GMSystem:Performance_PathFinding_Swarm_Trace(Param1, Param2)
end

function GMSystem:Performance_PathFinding_Coffee_Shop_Trace(Param1, Param2)
end

function GMSystem:Performance_PathFinding_PoliceStation_Trace(Param1, Param2)
end

function GMSystem:Performance_PathFinding_Custom(Param1, Param2)
end

function GMSystem:Performance_PathFinding_Stop(Param1, Param2)
end

function GMSystem:Performance_PathFinding_All_Mem(Param1, Param2)
end

function GMSystem:Performance_PathFinding_All_Trace(Param1, Param2)
end

function GMSystem:Performance_Run_Horse_Flying_Mem(Param1, Param2)
end

function GMSystem:Performance_Run_Horse_Flying_Trace(Param1, Param2)
end

function GMSystem:Performance_Run_Horse_Flying(Param1, Param2)
end

function GMSystem:Performance_Stop_Horse_Flying(Param1, Param2)
end

function GMSystem:Performance_Horse_Flying_40000()
  local Num = 40000
  local String = "SP.HorseFlyingCruiseHeight " .. tostring(Num)
  _SP.Logger.LogFormat("GMSystem:ConsoleCommand_HorseFlyingCruise, %s", String)
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.HorseFlyingCheated 2")
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), String)
end

function GMSystem:Performance_Horse_Flying_20000()
  local Num = 20000
  local String = "SP.HorseFlyingCruiseHeight " .. tostring(Num)
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.HorseFlyingCheated 0")
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), String)
end

function GMSystem:Performance_Switch_Memreport_Trace(Param1, Param2)
  local mode = 0
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if false == CurrentValue then
    mode = 1
  end
end

function GMSystem:HideAllUI(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    _SP.ModuleManager.CurrentModule.SubModules.CommonUISubModule:DebugHideShowCurrentUI(false)
    self.currentCheckBoxValue[Text] = false
  else
    _SP.ModuleManager.CurrentModule.SubModules.CommonUISubModule:DebugHideShowCurrentUI(true)
    self.currentCheckBoxValue[Text] = true
  end
end

function GMSystem:GM_UIAction_ShowGuideWidget(ID)
  if _SP.ModuleManager.CurrentModule.SubModules.GuideModule then
    _SP.ModuleManager.CurrentModule.SubModules.GuideModule.SubSystems.GuideData:OpenGuideWidget(tonumber(ID[1]))
  else
    _SP.Logger.Log("GuideModule is nil")
  end
end

function GMSystem:GM_UIAction_ShowStaminaWidget()
  if _SP.ModuleManager.CurrentModule.SubModules.CharacterModule then
    _SP.ModuleManager.CurrentModule.SubModules.CharacterModule.SubSystems.CharacterShow:OnShowStamina()
  else
    _SP.Logger.Log("CharacterModule is nil")
  end
end

function GMSystem:GM_UIAction_ShowWorldLevelUpPopWidget(LevelInfo)
  if _SP.ModuleManager.CurrentModule.SubModules.MiddleUpPopModule then
    _SP.ModuleManager.CurrentModule.SubModules.MiddleUpPopModule:ShowMiddlePopUp(_SP.ModuleManager.CurrentModule.SubModules.MiddleUpPopModule.SubModuleConfig.UMGType.WorldLevelUp, LevelInfo)
  else
    _SP.Logger.Log("MiddleUpPopModule is nil")
  end
end

function GMSystem:GM_UIAction_HideAllNPCIconWidget()
  self:GM_UIAction_HideSceneWidgetByType({13})
  self:GM_UIAction_HideSceneWidgetByType({19})
  self:GM_UIAction_HideSceneWidgetByType({27})
end

function GMSystem:GM_UIAction_HideHealthBarSceneWidget()
  self:GM_UIAction_HideSceneWidgetByType({1})
  self:GM_UIAction_HideSceneWidgetByType({2})
  self:GM_UIAction_HideSceneWidgetByType({3})
  self:GM_UIAction_HideSceneWidgetByType({5})
end

function GMSystem:GM_UIAction_HideSceneWidgetByType(Param1)
  if _SP.ModuleManager.CurrentModule.SubModules.SceneWidgetManager then
    local SceneWidgetCreateSystem = _SP.ModuleManager.CurrentModule.SubModules.SceneWidgetManager:GetSubModuleSystem("SceneWidgetCreateSystem")
    if SceneWidgetCreateSystem then
      local SceneWidgetType = tonumber(Param1[1]) and tonumber(Param1[1]) or nil
      SceneWidgetCreateSystem:DebugHideSceneWidgetByType(SceneWidgetType)
    end
  end
end

function GMSystem:GM_UIAction_CreateEmptyActorSceneWidgetByType(Param1)
  if _SP.ModuleManager.CurrentModule.SubModules.SceneWidgetManager then
    local SceneWidgetType = tonumber(Param1[1]) and tonumber(Param1[1]) or nil
    local WidgetTransform = _SP.TypeConversion.NewTransform(_SP.BaseType.FVector:new(0, 0, 0), _SP.BaseType.FRotator:new(0, 0, 0))
    local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
    if CharacterInfo then
      local bSuccess, Transform = CharacterInfo:GetCurrentCharacterTransform()
      if bSuccess and Transform then
        WidgetTransform = Transform
      end
    end
    _SP.ModuleManager.CurrentModule.SubModules.SceneWidgetManager:CreateSceneWidgetWithActor(_SP.GetWorld(), SceneWidgetType, WidgetTransform)
  end
end

function GMSystem:GM_UIAction_OpenWorldLevelSettlementUI(Param1)
  local FakeRewardList = {}
  FakeRewardList[1] = {
    item_id = 770004,
    bind_id = 770004,
    item_num = 450,
    is_new = false
  }
  FakeRewardList[2] = {
    item_id = 1,
    bind_id = 1,
    item_num = 5000,
    is_new = false
  }
  FakeRewardList[3] = {
    item_id = 21501008,
    bind_id = 1,
    item_num = 1,
    is_new = false
  }
  local PrevLevel = tonumber(Param1[1]) and tonumber(Param1[1]) or 1
  local CurrentLevel = tonumber(Param1[2]) and tonumber(Param1[2]) or 2
  local SettlementParam = {
    Victory = true,
    RewardList = FakeRewardList,
    IsLimitReached = false,
    PrevWorldLevel = PrevLevel,
    CurrentWorldLevel = CurrentLevel,
    CountDownTime = 60,
    DungeonType = _SP.DataManager.DataEnumTypeConfig.DungeonType.WorldLevelBoss,
    Luaobject = nil,
    Callback = nil,
    DungeonID = 207004
  }
  _SP.SystemFunctionController:SwitchMutexGroup("GameDungeonSettlementUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "active_reason", SettlementParam, false)
end

function GMSystem:GM_UIAction_OpenLetterUI()
  if _SP.ModuleManager.CurrentModule.SubModules.Letter then
    _SP.ModuleManager.CurrentModule.SubModules.Letter:OpenLetterUI()
  else
    _SP.Logger.Log("LetterModule is nil")
  end
end

function GMSystem:GM_UIAction_OpenLetterUIByLetterID(Param1)
  local LetterID = Param1 and tonumber(Param1[1])
  if not LetterID or LetterID <= 0 then
    _SP.Logger.LogWarn("GMSystem:GM_UIAction_OpenLetterUIByLetterID LetterID is invalid")
    return
  end
  if _SP.ModuleManager.CurrentModule.SubModules.Letter then
    _SP.ModuleManager.CurrentModule.SubModules.Letter:OpenLetterUIFromTaskLevelAction(LetterID)
  else
    _SP.Logger.Log("LetterModule is nil")
  end
end

function GMSystem:GM_LetterUIAction_AddLetter(Param1, Param2)
  local params = {}
  for _, value in pairs(Param1) do
    if not _SP.SPUtil.IsNullOrEmpty(value) then
      params[#params + 1] = value
    end
  end
  if not next(params) then
    params = Param2.cmdInfo.DefaultParams or {}
  end
  local cmd = "GMSendLetter"
  local req = {cmd = cmd, params = params}
  _SP.Logger.LogFormat("GMSystem:AddLetter cmd = %q", cmd)
end

function GMSystem:GM_LetterUIAction_ReadLetter(Param1, Param2)
  local params = {}
  for _, value in pairs(Param1) do
    if not _SP.SPUtil.IsNullOrEmpty(value) then
      params[#params + 1] = value
    end
  end
  if not next(params) then
    params = Param2.cmdInfo.DefaultParams or {}
  end
  if _SP.ModuleManager.CurrentModule.SubModules.Letter then
    _SP.ModuleManager.CurrentModule.SubModules.Letter:RequestLetterRead(tonumber(params[1]))
  end
end

function GMSystem:GM_UIAction_ShowAdventureLevelPopWidget(LevelInfo)
  if tonumber(LevelInfo[1]) > tonumber(LevelInfo[2]) then
    return
  end
  if _SP.ModuleManager.CurrentModule.SubModules.MiddleUpPopModule then
    _SP.ModuleManager.CurrentModule.SubModules.MiddleUpPopModule:ShowMiddlePopUp(_SP.ModuleManager.CurrentModule.SubModules.MiddleUpPopModule.SubModuleConfig.UMGType.AdventureLevelUp, LevelInfo)
  else
    _SP.Logger.Log("MiddleUpPopModule is nil")
  end
end

function GMSystem:GM_TrainCarBattleUI_HUDChangeFunc(Params)
  local bShow = 0 ~= tonumber(Params[1])
  local TrainCarBattleUI = _SP.ModuleManager.CurrentModule.SubModules.TrainCarBattleUI
  if TrainCarBattleUI then
    local TrainCarBattleUISystem = TrainCarBattleUI:GetSubModuleSystem("TrainCarBattleUISystem")
    if TrainCarBattleUISystem then
      if bShow then
        TrainCarBattleUISystem:OnTrainCarBattleStart()
      else
        TrainCarBattleUISystem:OnTrainCarBattleEnd()
      end
    end
  end
end

function GMSystem:GM_UIAction_SystemUnlockWidget(Params)
  local FeatureID = tonumber(Params[1]) or 1
  if _SP.ModuleManager.CurrentModule.SubModules.MiddleUpPopModule then
    _SP.ModuleManager.CurrentModule.SubModules.MiddleUpPopModule:ShowMiddlePopUp(_SP.ModuleManager.CurrentModule.SubModules.MiddleUpPopModule.SubModuleConfig.UMGType.SystemUnlock, {FeatureID})
  else
    _SP.Logger.Log("MiddleUpPopModule is nil")
  end
end

function GMSystem:GM_UIAction_ShowTaskActivePopWidget(Params1)
  if _SP.ModuleManager.CurrentModule.SubModules.MiddleUpPopModule then
    _SP.ModuleManager.CurrentModule.SubModules.MiddleUpPopModule:ShowMiddlePopUp(_SP.ModuleManager.CurrentModule.SubModules.MiddleUpPopModule.SubModuleConfig.UMGType.POI, Params1)
  else
    _SP.Logger.Log("MiddleUpPopModule is nil")
  end
end

function GMSystem:GM_UIAction_ShowUnlockRegionPopWidget(Params1)
  if _SP.ModuleManager.CurrentModule.SubModules.MiddleUpPopModule then
    _SP.ModuleManager.CurrentModule.SubModules.MiddleUpPopModule:ShowMiddlePopUp(_SP.ModuleManager.CurrentModule.SubModules.MiddleUpPopModule.SubModuleConfig.UMGType.RegionUnlock, Params1)
  else
    _SP.Logger.Log("MiddleUpPopModule is nil")
  end
end

function GMSystem:GM_UIAction_ShowTaskMiddlePopWidget(Params1)
  local showData = {
    Params1,
    tonumber(Params1[2])
  }
  if _SP.ModuleManager.CurrentModule.SubModules.MiddleUpPopModule then
    _SP.ModuleManager.CurrentModule.SubModules.MiddleUpPopModule:ShowMiddlePopUp(_SP.ModuleManager.CurrentModule.SubModules.MiddleUpPopModule.SubModuleConfig.UMGType.TaskNormal, showData)
  else
    _SP.Logger.Log("MiddleUpPopModule is nil")
  end
end

function GMSystem:GM_UIAction_ShowTaskPopWidget(Params1)
  local ParamsTable = {}
  ParamsTable.DescID = Params1[1] or 1
  ParamsTable.TaskState = Params1[2] or 1
  _SP.SystemFunctionController:SwitchDependentGroup("MidUpPopTask", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "Normal", {ParamTable = ParamsTable})
end

function GMSystem:GM_UIAction_ShowRoleMainWidget()
  if _SP.ModuleManager.CurrentModule.SubModules.CharacterShow then
    local CharacterShow = _SP.ModuleManager.CurrentModule.SubModules.CharacterShow.SubSystems.CharacterShowSystem
    if CharacterShow then
      local CharacterShowVM = CharacterShow.ParentSubModule:GetViewModel()
      if CharacterShowVM then
        CharacterShowVM:SetWidgetLuaBindingValueNoControllerID("RoleMainUIRender", 1)
      else
        _SP.Logger.Log("CharacterShowVM is nil")
      end
    end
  end
end

function GMSystem:GM_UIAction_HideRoleMainWidget()
  if _SP.ModuleManager.CurrentModule.SubModules.CharacterShow then
    local CharacterShow = _SP.ModuleManager.CurrentModule.SubModules.CharacterShow.SubSystems.CharacterShowSystem
    if CharacterShow then
      local CharacterShowVM = CharacterShow.ParentSubModule:GetViewModel()
      if CharacterShowVM then
        CharacterShowVM:SetWidgetLuaBindingValueNoControllerID("RoleMainUIRender", 0)
      else
        _SP.Logger.Log("CharacterShowVM is nil")
      end
    end
  end
end

function GMSystem:GM_UIAction_SwitchMiniMapMode(Param1, Param2)
  if _SP.ModuleManager.CurrentModule.SubModules.SmallMapSubModule then
    local MapMode = tonumber(Param1[1])
    _SP.ModuleManager.CurrentModule.SubModules.SmallMapSubModule:SwitchMapMode(MapMode)
  end
end

function GMSystem:GM_UIAction_ShowHighTestWidget(...)
  if _SP.ModuleManager.CurrentModule.SubModules.GM then
    _SP.ModuleManager.CurrentModule.SubModules.GM.SubSystems.GMSys:OpenHighTestWidget()
    _SP.ModuleManager.CurrentModule.SubModules.GM.SubSystems.GMSys.needClose = true
  elseif _SP.ModuleManager.CurrentModule.SubModules.GMSubModule then
    _SP.ModuleManager.CurrentModule.SubModules.GMSubModule.SubSystems.GMSys:OpenHighTestWidget()
    _SP.ModuleManager.CurrentModule.SubModules.GMSubModule.SubSystems.GMSys.needClose = true
  end
end

function GMSystem:GM_UIAction_OpenCompendium(Param1)
  _SP.SystemFunctionController:SwitchMutexGroup("CompendiumUIModule", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "active_reason", {}, false)
end

function GMSystem:GM_UIAction_OpenExplorationAbilityUI()
  _SP.SystemFunctionController:SwitchMutexGroup("ExplorationAbilityUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "active_reason", {}, false)
end

function GMSystem:GM_UIAction_OpenBattlePassUI(Param1)
  _SP.SystemFunctionController:SwitchMutexGroup("BigMonthCardUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "active_reason", {}, false)
end

function GMSystem:GM_UIAction_OpenBigMonthCardOpenChargeUI(Param1)
  local BigMonthCardUI = _SP.ModuleManager.CurrentModule.SubModules.BigMonthCardUI
  local FakeData = {
    {item_id = 21206007, count = 7},
    {item_id = 21206008, count = 8},
    {item_id = 21206009, count = 9},
    {item_id = 21206010, count = 10},
    {item_id = 21206011, count = 11},
    {item_id = 21206012, count = 12}
  }
  if BigMonthCardUI then
    local UISystem = BigMonthCardUI:GetSubModuleSystem("System")
    if UISystem then
      UISystem:OnBigMonthCardOpenChargeUI(FakeData)
    end
  end
end

function GMSystem:GM_UIAction_OpenBigMonthCardGradeUnlockUI(Param1)
  local PopupQueue = self:GetOtherSubModule("PopupQueue")
  if not PopupQueue then
    _SP.Logger.LogError("GMSystem:GM_UIAction_OpenBigMonthCardGradeUnlockUI - PopupQueue not found")
    return
  end
  PopupQueue:EnqueueFullScreen("BigMonthCardGradeUI", {}, self, "BigMonthCardGradeUI")
end

function GMSystem:SwitchToHuman(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:SwitchToHuman()
end

function GMSystem:SwitchToCarriageResident(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:SwitchToCarriageResident()
end

function GMSystem:SwitchToCarriageGoAround(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:SwitchToCarriageGoAround()
end

function GMSystem:ReleaseBossSkill(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input SkillID."))
    return
  end
  local SkillID = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkill(SkillID)
end

function GMSystem:StartBossAI(Param1, Param2)
  if _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule ~= nil then
    local Text = Param2.cmdInfo.Text
    local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
    if CurrentValue then
      _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:StartBossAI(false)
    else
      _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:StartBossAI(true)
    end
  end
end

function GMSystem:ReleaseBossSkillInfiniteCancel(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(-1)
end

function GMSystem:ReleaseBossSkillInfiniteInterval(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input SkillID."))
    return
  end
  local IntervalTime = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:SetReleaseBossSkillInfiniteInterval(IntervalTime)
end

function GMSystem:ReleaseBossSkill_9001100(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001100)
end

function GMSystem:ReleaseBossSkill_9001101(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001101)
end

function GMSystem:ReleaseBossSkill_9001102(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001102)
end

function GMSystem:ReleaseBossSkill_9001103(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001103)
end

function GMSystem:ReleaseBossSkill_9001401(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001401)
end

function GMSystem:ReleaseBossSkill_9001402(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001402)
end

function GMSystem:ReleaseBossSkill_9001104(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001104)
end

function GMSystem:ReleaseBossSkill_9001105(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001105)
end

function GMSystem:ReleaseBossSkill_9001106(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001106)
end

function GMSystem:ReleaseBossSkill_9001107(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001107)
end

function GMSystem:ReleaseBossSkill_9001108(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001108)
end

function GMSystem:ReleaseBossSkill_9001109(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001109)
end

function GMSystem:ReleaseBossSkill_9001110(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001110)
end

function GMSystem:ReleaseBossSkill_9001111(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001111)
end

function GMSystem:ReleaseBossSkill_9001112(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001112)
end

function GMSystem:ReleaseBossSkill_9001113(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001113)
end

function GMSystem:ReleaseBossSkill_9001114(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001114)
end

function GMSystem:ReleaseBossSkill_9001115(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001115)
end

function GMSystem:ReleaseBossSkill_9001601(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001601)
end

function GMSystem:ReleaseBossSkill_9001117(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001117)
end

function GMSystem:ReleaseBossSkill_9001118(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001118)
end

function GMSystem:ReleaseBossSkill_9001119(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001119)
end

function GMSystem:ReleaseBossSkill_9001120(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001120)
end

function GMSystem:ReleaseBossSkill_9001121(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001121)
end

function GMSystem:ReleaseBossSkill_9001122(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001122)
end

function GMSystem:ReleaseBossSkill_9001123(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001123)
end

function GMSystem:ReleaseBossSkill_9001124(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001124)
end

function GMSystem:ReleaseBossSkill_9001125(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001125)
end

function GMSystem:ReleaseBossSkill_9001127(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001127)
end

function GMSystem:ReleaseBossSkill_9001128(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001128)
end

function GMSystem:ReleaseBossSkill_9001129(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001129)
end

function GMSystem:ReleaseBossSkill_9001130(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9001130)
end

function GMSystem:ReleaseBossSkill_9002402(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9002402)
end

function GMSystem:ReleaseBossSkill_9002102(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9002102)
end

function GMSystem:ReleaseBossSkill_9002105(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9002105)
end

function GMSystem:ReleaseBossSkill_9002106(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9002106)
end

function GMSystem:ReleaseBossSkill_9002104(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9002104)
end

function GMSystem:ReleaseBossSkill_9002101(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9002101)
end

function GMSystem:ReleaseBossSkill_9002401(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9002401)
end

function GMSystem:ReleaseBossSkill_9002403(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9002403)
end

function GMSystem:ReleaseBossSkill_9002501(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9002501)
end

function GMSystem:ReleaseBossSkill_9002107(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9002107)
end

function GMSystem:ReleaseBossSkill_9002201(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9002201)
end

function GMSystem:ReleaseBossSkill_9002202(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9002202)
end

function GMSystem:ReleaseBossSkill_9002203(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9002203)
end

function GMSystem:ReleaseBossSkill_9002204(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9002204)
end

function GMSystem:ReleaseBossSkill_9002205(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9002205)
end

function GMSystem:ReleaseBossSkill_9002206(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9002206)
end

function GMSystem:ReleaseBossSkill_9002207(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9002207)
end

function GMSystem:ReleaseBossSkill_9002103(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.BossWarTestModule.SubSystems.AshleyBossWarSystem:ReleaseBossSkillInfinite(9002103)
end

function GMSystem:GMPlaySPSequence(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input SequenceID."))
    return
  end
  local SequenceID = tonumber(Param1[1])
  if _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest then
    _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest.SubSystems.MainSystem:PlaySPSequence(SequenceID, Param1[2])
  else
    local SPSequenceSystem = _SP.ModuleManager.CurrentModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager
    if SPSequenceSystem:LoadSPSequence(SequenceID) then
      if self.LoadedSequenceHandleID == nil then
        self.LoadedSequenceHandleID = SPSequenceSystem:RegisterSPSequenceLoadedCallback(SequenceID, self, self.OnPlaySPSequenceLoaded)
      end
    else
      self:OnPlaySPSequenceLoaded(SequenceID)
    end
  end
end

function GMSystem:GMTestLoadSPSequence(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input SequenceID."))
    return
  end
  local SequenceID = tonumber(Param1[1])
  local SPSequenceSystem = _SP.ModuleManager.CurrentModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager
  if SPSequenceSystem:LoadSPSequence(SequenceID) then
  end
end

function GMSystem:GMTestPreWorldSPSequence(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input SequenceID."))
    return
  end
  local SequenceID = tonumber(Param1[1])
  local SPSequenceSystem = _SP.ModuleManager.CurrentModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager
  SPSequenceSystem:PreAddToWorld(SequenceID)
end

function GMSystem:GMTestUnPreWorldSPSequence(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input SequenceID."))
    return
  end
  local SequenceID = tonumber(Param1[1])
  local SPSequenceSystem = _SP.ModuleManager.CurrentModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager
  SPSequenceSystem:UnPreAddToWorld(SequenceID)
end

function GMSystem:GMTestPlaySPSequence(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input SequenceID."))
    return
  end
  local SequenceID = tonumber(Param1[1])
  local SPSequenceSystem = _SP.ModuleManager.CurrentModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager
  SPSequenceSystem:PlaySPSequence(SequenceID)
end

function GMSystem:OnPlaySPSequenceLoaded(SequenceID)
  local HandleID = self.LoadedSequenceHandleID
  local SPSequenceSystem = _SP.ModuleManager.CurrentModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager
  if HandleID then
    SPSequenceSystem:UnRegisterSPSequenceLoadedCallback(SequenceID, HandleID)
    self.LoadedSequenceHandleID = nil
  end
  SPSequenceSystem:PlaySPSequence(SequenceID)
end

function GMSystem:GMPauseSPSequence(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input SequenceID."))
    return
  end
  local SequenceID = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest.SubSystems.MainSystem:PauseSPSequence(SequenceID, Param1[2])
end

function GMSystem:GMResumeSPSequence(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input SequenceID."))
    return
  end
  local SequenceID = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest.SubSystems.MainSystem:ResumeSPSequence(SequenceID, Param1[2])
end

function GMSystem:GMSetSequencePlayRate(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input SequenceID."))
    return
  end
  if "" == Param1[2] then
    _SP.Logger.LogError(string.format("Please input PlayRate."))
    return
  end
  local SequenceID = tonumber(Param1[1])
  local PlayRate = tonumber(Param1[2])
  local SPSequenceManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPSequenceManager.StaticClass())
  if nil ~= SPSequenceManager then
    SPSequenceManager:SetSPSequencePlayRate(SequenceID, PlayRate)
  end
end

function GMSystem:GMSetSceneCaptureRelativeLocation(Param1, Param2)
  local X = tonumber(Param1[1]) or 0
  local Y = tonumber(Param1[2]) or 0
  local Z = tonumber(Param1[3]) or 0
  local SPSequenceModule = _SP.ModuleManager.CurrentModule.SubModules.SPSequenceManager
  if nil == SPSequenceModule then
    _SP.Logger.LogError("GMSetSceneCaptureRelativeLocation failed: SPSequenceManager module is nil.")
    return
  end
  local RelativeLocation = _SP.BaseType.FVector:new(X, Y, Z)
  if SPSequenceModule:SetSceneCaptureRelativeLocation(RelativeLocation) then
    _SP.Logger.LogFormat("GMSetSceneCaptureRelativeLocation success: X=%f, Y=%f, Z=%f", X, Y, Z)
  else
    _SP.Logger.LogError("GMSetSceneCaptureRelativeLocation failed: no active SceneCapture.")
  end
end

function GMSystem:GMJumpToEvent(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input SequenceID."))
    return
  end
  if "" == Param1[2] then
    _SP.Logger.LogError(string.format("Please input Event ID."))
    return
  end
  local SequenceID = tonumber(Param1[1])
  local EventID = tonumber(Param1[2])
  _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest.SubSystems.MainSystem:JumpToEvent(SequenceID, EventID)
end

function GMSystem:GMStartSPSequenceQTE(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input SequenceID."))
    return
  end
  if "" == Param1[2] then
    _SP.Logger.LogError(string.format("Please input QTE Start Event ID."))
    return
  end
  if "" == Param1[3] then
    _SP.Logger.LogError(string.format("Please input QTE Finish Event ID."))
    return
  end
  local SequenceID = tonumber(Param1[1])
  local StartEvent = tonumber(Param1[2])
  local EndEvent = tonumber(Param1[3])
  _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest.SubSystems.MainSystem:BScenario_StartQTE(SequenceID, StartEvent, EndEvent)
end

function GMSystem:GMFinishSPSequenceQTE(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input SequenceID."))
    return
  end
  local SequenceID = tonumber(Param1[1])
  local QteHanle = tonumber(Param1[2])
  _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest.SubSystems.MainSystem:BScenario_FinishQTE(SequenceID)
end

function GMSystem:GMBindTestSeqActor(Param1, Param2)
  local SequenceID = tonumber(Param1[1])
  local CharacterID = tonumber(Param1[2])
  local BindID = tonumber(Param1[3])
  _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest.SubSystems.MainSystem:BScenario_BindCommonActor(SequenceID, CharacterID, BindID)
end

function GMSystem:GMUnbindTestSeqActor(Param1, Param2)
  local SequenceID = tonumber(Param1[1])
  local BindID = tonumber(Param1[2])
  _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest.SubSystems.MainSystem:BScenario_UnbindCommonActor(SequenceID, BindID)
end

function GMSystem:GMTeamBuilder_MainToSingle(Param1, Param2)
  local SlotID = tonumber(Param1[1])
  local HeightID = tonumber(Param1[2])
  _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest.SubSystems.MainSystem:TeamBuilder_MainToSingle(SlotID, HeightID)
end

function GMSystem:GMTeamBuilder_SingleToMain(Param1, Param2)
  local SlotID = tonumber(Param1[1])
  local HeightID = tonumber(Param1[2])
  _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest.SubSystems.MainSystem:TeamBuilder_SingleToMain(SlotID, HeightID)
end

function GMSystem:GMTeamBuilder_PlayIntro(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest.SubSystems.MainSystem:TeamBuilder_PlayIntro()
end

function GMSystem:GMTeamBuilder_PlaySwitch(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest.SubSystems.MainSystem:TeamBuilder_PlaySwitch()
end

function GMSystem:GMTeamBuilder_ChangeHeight(Param1, Param2)
  local SlotID = tonumber(Param1[1])
  local FromHeightID = tonumber(Param1[2])
  local ToHeightID = tonumber(Param1[3])
  _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest.SubSystems.MainSystem:TeamBuilder_ChangeHeight(SlotID, FromHeightID, ToHeightID)
end

function GMSystem:GMTeamBuilder_ChangeCharacter(Param1, Param2)
  local CharacterID = tonumber(Param1[1])
  local SlotID = tonumber(Param1[2])
  _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest.SubSystems.MainSystem:GMTeamBuilder_ChangeCharacter(CharacterID, SlotID)
end

function GMSystem:GMTeamBuilder_RemoveCharacter(Param1, Param2)
  local SlotID = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest.SubSystems.MainSystem:GMTeamBuilder_RemoveCharacter(SlotID)
end

function GMSystem:GMTeamBuilder_GetAnchorLocation(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest.SubSystems.MainSystem:GetTeamBuilderAnchorLocations()
end

function GMSystem:GMHorseTeam_MainToObserve(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest.SubSystems.MainSystem:HorseTeam_MainToObserve()
end

function GMSystem:GMHorseTeam_ObserveToMain(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest.SubSystems.MainSystem:HorseTeam_ObserveToMain()
end

function GMSystem:GMHorseTeam_SetPlayer(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest.SubSystems.MainSystem:HorseTeam_SetPlayer()
end

function GMSystem:GMHorseTeam_SetHorse(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest.SubSystems.MainSystem:HorseTeam_SetHorse()
end

function GMSystem:GMConstellation_JumpTo(Param1, Param2)
  local FromSlot = tonumber(Param1[1])
  local ToSlot = tonumber(Param1[2])
  _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest.SubSystems.MainSystem:Unittest_Constellation_JumpTo(FromSlot, ToSlot)
end

function GMSystem:GMPlayEstatesSequence(Param1, Param2)
  if _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest == nil then
    return
  end
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input SequenceID."))
    return
  end
  local SequenceID = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest.SubSystems.MainSystem:PlaySPEstatesSequence(SequenceID)
end

function GMSystem:GMUnloadSPSequence(Param1, Param2)
  if _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest == nil then
    return
  end
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input SequenceID."))
    return
  end
  local SequenceID = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest.SubSystems.MainSystem:UnLoadSPSequence(SequenceID)
end

function GMSystem:GMHideSPSequence(Param1, Param2)
  if _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest == nil then
    return
  end
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input SequenceID."))
    return
  end
  local SequenceID = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest.SubSystems.MainSystem:HideSPSequence(SequenceID)
end

function GMSystem:GMSPSequenceShowAllSubLevels(Param1, Param2)
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "Stat LEVELS 1", nil)
end

function GMSystem:GMSPSequenceHideAllSubLevels(Param1, Param2)
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "Stat LEVELS 0", nil)
end

function GMSystem:StopAndUnloadSequence(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input SequenceID."))
    return
  end
  local SequenceID = tonumber(Param1[1])
  local SPSequenceManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPSequenceManager.StaticClass())
  if nil ~= SPSequenceManager then
    SPSequenceManager:StopSPSequence(SequenceID)
    SPSequenceManager:UnLoadSPSequence(SequenceID, false)
  end
end

function GMSystem:GMSetNextSequenceAnchor()
  _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest.SubSystems.MainSystem:SetUpNextAnchor()
end

function GMSystem:SPSequence_AMA(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.SPSequence.AutoMemoryAnalyze 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.SPSequence.AutoMemoryAnalyze 1", nil)
  end
end

function GMSystem:ToggleValidateAssetOnLoad(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest ~= nil then
    _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest.SubSystems.MainSystem:SetEnableAssetPostLoadValidation(not CurrentValue)
  end
end

function GMSystem:DumpCurrentMemoryUsage(Param1, Param2)
  UE.USPPlatformMemoryAnalyze.DumpCurrentMemoryUsage()
end

function GMSystem:ContrastMemoryUsage(Param1, Param2)
  UE.USPPlatformMemoryAnalyze.ContrastMemoryUsage()
end

function GMSystem:ValidateSequenceConfigs()
  if _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest ~= nil then
    _SP.ModuleManager.CurrentModule.SubModules.MainUnitTest.SubSystems.MainSystem:ValidateSequenceConfigs()
  end
end

function GMSystem:WorldRegion_Debug_UnlockSavePoint(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input SavePointID."))
    return
  end
  local SavePointID = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.LocationPointModule:Debug_GMUnlockSavePoint(SavePointID)
end

function GMSystem:WorldRegion_Debug_PrintUnlockSavePoints(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.LocationPointModule:Debug_GMPrintUnlockSavePoints()
end

function GMSystem:WorldRegion_Debug_PlaySavePointStandUpGE(Param1, Param2)
  local WorldRegionModule = _SP.ModuleManager.CurrentModule.SubModules.WorldRegionModule
  if nil == WorldRegionModule then
    _SP.Logger.LogWarn("GMSystem:WorldRegion_Debug_PlaySavePointStandUpGE WorldRegionModule is nil")
    return
  end
  WorldRegionModule:Debug_GMPlaySavePointStandUpGE()
end

function GMSystem:WorldRegion_Debug_SetSkipLoadBigworld(Param1, Param2)
end

function GMSystem:WorldRegion_Debug_SetSeamlessTravel(Param1, Param2)
  local WorldRegionModule = _SP.ModuleManager.CurrentModule.SubModules.WorldRegionModule
  if nil == WorldRegionModule then
    _SP.Logger.LogWarn("GMSystem:WorldRegion_Debug_SetSeamlessTravel WorldRegionModule is nil")
    return
  end
  WorldRegionModule.bCloseSeamlessTravel = not Param2.CheckBoxSaveValue
end

function GMSystem:WorldRegion_Debug_TravelToMap(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input MapID"))
    return
  end
  local MapID = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.WorldRegionModule:TravelToMap(MapID)
end

function GMSystem:WorldRegion_Debug_TravelToMapFormal(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input MapID"))
    return
  end
  local MapID = tonumber(Param1[1])
  local Lock = nil ~= Param1[2]
  _SP.ModuleManager.CurrentModule.SubModules.WorldRegionModule:TravelToMapFormal(MapID, false, Lock, self, self.WorldRegion_Debug_TravelToMapFormal_Callback)
end

function GMSystem:WorldRegion_Debug_TravelToMapFormal_Callback(Msg)
  _SP.Logger.Log(string.format("GMSystem:WorldRegion_Debug_TravelToMapFormal, MapID=%d", Msg.map_id))
end

function GMSystem:WorldRegion_Debug_ForceClearTravelCondition()
  _SP.ModuleManager.CurrentModule.SubModules.WorldRegionModule:ForceClearTravelCondition()
end

function GMSystem:WorldRegion_Debug_CheckPlayerInID(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input ID"))
    return
  end
  local ID = tonumber(Param1[1])
  local result = _SP.ModuleManager.CurrentModule.SubModules.WorldRegionModule:CheckPlayerInID(ID)
  _SP.Logger.Log(string.format("GMSystem:WorldRegion_Debug_CheckPlayerInID, Player in %d, result=%s", ID, tostring(result)))
end

function GMSystem:WorldRegion_Debug_OverrideNPCIcon(Param1, Param2)
  if "" == Param1[1] or "" == Param1[2] then
    _SP.Logger.LogError(string.format("Please input correct parameter"))
    return
  end
  local AddOverride = 0 ~= tonumber(Param1[1])
  local ID = tonumber(Param1[2])
  local Type = tonumber(Param1[3])
  local bHide = 0 ~= tonumber(Param1[4])
  if AddOverride then
    _SP.ModuleManager.CurrentModule.SubModules.FunctionalNPCModule:AddOverrideFunctionalNPCIcon(ID, Type, bHide)
  else
    _SP.ModuleManager.CurrentModule.SubModules.FunctionalNPCModule:RemoveOverrideFunctionalNPCIcon(ID)
  end
end

function GMSystem:WorldRegion_Debug_GetNPCIconWorldPos(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input correct parameter"))
    return
  end
  local ID = tonumber(Param1[1])
  local Result = _SP.ModuleManager.CurrentModule.SubModules.FunctionalNPCModule:GetFunctionalNPCIconWorldLocation(ID)
  if nil == Result then
    _SP.Logger.Log(string.format("GMSystem:WorldRegion_Debug_GetNPCIconWorldPos, ID=%d not valid", ID))
  else
    _SP.Logger.Log(string.format("GMSystem:WorldRegion_Debug_GetNPCIconWorldPos, ID=%d, Pos=%s", ID, tostring(Result)))
  end
end

function GMSystem:WorldRegion_Debug_TravelToMindPalace(Param1, Param2)
  local Result = _SP.ModuleManager.CurrentModule.SubModules.WorldRegionModule:TravelToMindPalace()
  if nil == Result then
    _SP.Logger.Log(string.format("GMSystem:WorldRegion_Debug_TravelToMindPalace, fail"))
  else
    _SP.Logger.Log(string.format("GMSystem:WorldRegion_Debug_TravelToMindPalace, success", tostring(Result)))
  end
end

function GMSystem:WorldRegion_Debug_ExitMindPalace(Param1, Param2)
  local Result = _SP.ModuleManager.CurrentModule.SubModules.MindPalace.SubSystems.MindPalaceSystem:ExitMindPalace()
  if nil == Result then
    _SP.Logger.Log(string.format("GMSystem:WorldRegion_Debug_ExitMindPalace, fail"))
  else
    _SP.Logger.Log(string.format("GMSystem:WorldRegion_Debug_ExitMindPalace, success", tostring(Result)))
  end
end

function GMSystem:WorldRegion_Debug_LoadLI(Param1, Param2)
  local SubLevelID = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.WorldRegionModule:RequestExternalLILoad(SubLevelID)
end

function GMSystem:WorldRegion_Debug_LoadLI_Finish(SubLevelID)
  _SP.Logger.Log(string.format("GMSystem:WorldRegion_Debug_LoadLI_Finish %s", tostring(SubLevelID)))
end

function GMSystem:WorldRegion_Debug_UnLoadLI(Param1, Param2)
  local SubLevelID = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.WorldRegionModule:RequestExternalLIUnload(SubLevelID)
end

function GMSystem:Dungeon_Debug_LeaveDungeon(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.DungeonModule:ForceExitDungeon()
end

function GMSystem:Dungeon_Debug_PauseResumeDungeon(Param1, Param2)
  if self.bPauseResumeDungeon then
    _SP.ModuleManager.CurrentModule.SubModules.DungeonModule:PauseResumeDungeonDebug(false)
    self.bPauseResumeDungeon = false
  else
    _SP.ModuleManager.CurrentModule.SubModules.DungeonModule:PauseResumeDungeonDebug(true)
    self.bPauseResumeDungeon = true
  end
end

function GMSystem:Debug_RDS_Rechallenge()
  _SP.ModuleManager.CurrentModule.SubModules.DungeonModule:Debug_RDS_Rechallenge()
end

function GMSystem:Dungeon_Debug_ExitWorldBoss(Param1, Param2)
  if _SP.ModuleManager.CurrentModule.SubModules.WorldDungeonGameplayModule then
    _SP.ModuleManager.CurrentModule.SubModules.WorldDungeonGameplayModule:ExitCurrentWorldDungeon()
  end
end

function GMSystem:Dungeon_Debug_ExitZombieBoss(Param1, Param2)
  if _SP.ModuleManager.CurrentModule.SubModules.WorldDungeonGameplayModule then
    _SP.ModuleManager.CurrentModule.SubModules.WorldDungeonGameplayModule:ExitZombieWaveDungeon()
  end
end

function GMSystem:Dungeon_Debug_EnterRepeatableDungeon(Param1, Param2)
  if _SP.ModuleManager.CurrentModule.SubModules.RepeatableDungeonSystem then
    if "" == Param1[1] then
      _SP.Logger.LogError(string.format("Please input DungeonID"))
      return
    end
    local DungeonID = tonumber(Param1[1])
    _SP.ModuleManager.CurrentModule.SubModules.RepeatableDungeonSystem:ReqEnterDungeon(DungeonID)
  end
end

function GMSystem:Dungeon_Debug_PrintDungeonInfoByDungeonID(Param1, Param2)
  if _SP.ModuleManager.CurrentModule.SubModules.RepeatableDungeonSystem then
    local DungeonID = tonumber(Param1[1])
    _SP.ModuleManager.CurrentModule.SubModules.RepeatableDungeonSystem:GetDungeonSystemCommon().Debugger:PrintDungeonInfo(DungeonID)
  end
end

function GMSystem:Dungeon_Debug_PrintDungeonInfo(Param1, Param2)
  if _SP.ModuleManager.CurrentModule.SubModules.RepeatableDungeonSystem then
    _SP.ModuleManager.CurrentModule.SubModules.RepeatableDungeonSystem:GetDungeonSystemCommon().Debugger:PrintAllDungeonInfo()
  end
end

function GMSystem:Dungeon_Debug_PrintWorldDungeonStatus(Param1, Param2)
  if _SP.ModuleManager.CurrentModule.SubModules.RepeatableDungeonSystem then
    _SP.ModuleManager.CurrentModule.SubModules.RepeatableDungeonSystem:GetDungeonSystemCommon().Debugger:PrintWorldDungeonStatus()
  end
end

function GMSystem:Abyss_Debug_OpenMainUI(Param1, Param2)
  local AbyssSystemModule = _SP.ModuleManager.CurrentModule.SubModules.AbyssSystem
  if AbyssSystemModule then
    local AbyssID = tonumber(Param1[1])
    _SP.SystemFunctionController:SwitchMutexGroup("AbyssEntrance", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Entrance", {AbyssID = AbyssID})
  end
end

function GMSystem:Abyss_Debug_OpenTeamUI(Param1, Param2)
  local AbyssID = tonumber(Param1[1])
  local LayerIndex = tonumber(Param1[2])
  _SP.SystemFunctionController:SwitchMutexGroup("AbyssFormation", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Normal", {AbyssID = AbyssID, LayerIndex = LayerIndex}, false)
end

function GMSystem:Abyss_Debug_AutoTeamBuild(Param1, Param2)
  local AbyssSystemModule = _SP.ModuleManager.CurrentModule.SubModules.AbyssSystem
  if AbyssSystemModule then
    local AbyssID = tonumber(Param1[1])
    local LayerIndex = tonumber(Param1[2])
    local LayerTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AbyssLayerTable)
    local LayerData
    for _, v in pairs(LayerTable or {}) do
      if v.AbyssID == AbyssID and v.LayerIndex == LayerIndex then
        LayerData = v
        break
      end
    end
    if not LayerData then
      _SP.Logger.LogWarn("GMSystem:Abyss_Debug_AutoTeamBuild AbyssID:%q, LayerIndex:%q not found in P_AbyssLayerTable", AbyssID, LayerIndex)
      return
    end
    local Length = _SP.SPUtil.CountTableNum(LayerData.RoomID)
    if 1 == Length then
      self:CharacterTeam_GetDeepGameTeam({
        LayerData.RoomID[1]
      })
      self:CharacterTeam_SetDeepGameTeam({
        LayerData.RoomID[1]
      }, {1})
    elseif 2 == Length then
      self:CharacterTeam_GetDeepGameTeam({
        LayerData.RoomID[1],
        LayerData.RoomID[2]
      })
      self:CharacterTeam_SetDeepGameTeam({
        LayerData.RoomID[1],
        LayerData.RoomID[2]
      }, {1, 2})
    end
  end
end

function GMSystem:Abyss_Debug_TryEnter(Param1, Param2)
  local AbyssSystemModule = _SP.ModuleManager.CurrentModule.SubModules.AbyssSystem
  if AbyssSystemModule then
    local AbyssID = tonumber(Param1[1])
    local LayerIndex = tonumber(Param1[2])
    local SnapShot = AbyssSystemModule:GetAbyssSnapShot()
    if SnapShot then
      _SP.Logger.Log("GMSystem:Abyss_Debug_TryEnter Active abyss found:%q", SnapShot[1])
      AbyssSystemModule:ReqEnterAbyss(SnapShot[1], SnapShot[2], SnapShot[3])
      return
    end
    AbyssSystemModule:ReqEnterAbyss(AbyssID, LayerIndex, 1)
  end
end

function GMSystem:Abyss_Debug_ReqStarReward(Param1, Param2)
  local AbyssSystemModule = _SP.ModuleManager.CurrentModule.SubModules.AbyssSystem
  if AbyssSystemModule then
    local AbyssID = tonumber(Param1[1])
    AbyssSystemModule:ReqAbyssStarReward(AbyssID)
  end
end

function GMSystem:Abyss_Debug_PrintAbyssInfo(Param1, Param2)
  local AbyssSystemModule = _SP.ModuleManager.CurrentModule.SubModules.AbyssSystem
  if AbyssSystemModule then
    AbyssSystemModule:GetAbyssMainSystem():PrintAllAbyssInfo()
  end
end

function GMSystem:Abyss_Debug_SettlementUI(Parama1)
  local bIsSuccess = false
  if Parama1 and "1" == Parama1[1] then
    bIsSuccess = true
  end
  _SP.SystemFunctionController:SwitchMutexGroup("AbyssSettlementUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "bIsSuccess", bIsSuccess, false)
end

function GMSystem:CharacterTrial_Debug_StartCharacterTraining()
  local DungeonModule = _SP.ModuleManager.CurrentModule.SubModules.DungeonModule
  if nil ~= DungeonModule then
    DungeonModule:DebugStartCharacterTraining()
  end
end

function GMSystem:CharacterTrial_Debug_StartRealBattle()
  local DungeonModule = _SP.ModuleManager.CurrentModule.SubModules.DungeonModule
  if nil ~= DungeonModule then
    DungeonModule:DebugStartRealBattle()
  end
end

function GMSystem:CharacterTrial_Debug_ExitDungeon()
  local DungeonModule = _SP.ModuleManager.CurrentModule.SubModules.DungeonModule
  if nil ~= DungeonModule then
    DungeonModule:DebugExitCharacterTrialDungeon()
  end
end

function GMSystem:CombatTutorial_GetSubModule(SubModuleName, FuncName)
  local SubModules = _SP.ModuleManager.CurrentModule ~= nil and _SP.ModuleManager.CurrentModule.SubModules or nil
  local SubModule = nil ~= SubModules and SubModules[SubModuleName] or nil
  if nil == SubModule then
    _SP.Logger.LogError(string.format("GMSystem:%s - %s is nil, enter a combat tutorial dungeon first: fill in DungeonID on Start Combat Tutorial to travel there from the big world", tostring(FuncName), tostring(SubModuleName)))
  end
  return SubModule
end

function GMSystem:CombatTutorial_ParseDungeonID(Param1, FuncName)
  local InputText = nil ~= Param1 and Param1[1] or nil
  if nil == InputText or "" == InputText then
    return nil, false
  end
  local DungeonID = tonumber(InputText)
  if nil == DungeonID or DungeonID <= 0 then
    _SP.Logger.LogError(string.format("GMSystem:%s - invalid DungeonID:%s", tostring(FuncName), tostring(InputText)))
    return nil, true
  end
  return DungeonID, true
end

function GMSystem:CombatTutorial_EnterDungeon(DungeonID, FuncName)
  local CombatTutorialTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CombatTutorial)
  if nil == CombatTutorialTable or nil == CombatTutorialTable[DungeonID] then
    _SP.Logger.LogError(string.format("GMSystem:%s - DungeonID:%s is not in C_CombatTutorial, not a combat tutorial dungeon", tostring(FuncName), tostring(DungeonID)))
    return false
  end
  local RepeatableDungeonSystem = self:CombatTutorial_GetSubModule("RepeatableDungeonSystem", FuncName)
  if nil == RepeatableDungeonSystem then
    _SP.Logger.LogError(string.format("GMSystem:%s - the current module has no RepeatableDungeonSystem, cannot enter a dungeon from the big world; leave DungeonID empty inside a test map", tostring(FuncName)))
    return false
  end
  _SP.Logger.LogFormat("GMSystem:%s - entering combat tutorial dungeon DungeonID:%d", tostring(FuncName), DungeonID)
  RepeatableDungeonSystem:ReqEnterDungeon(DungeonID)
  return true
end

function GMSystem:CombatTutorial_RequestStartFromGroup(GroupID, FuncName)
  local CombatTutorialModule = self:CombatTutorial_GetSubModule("CombatTutorial", FuncName)
  if nil == CombatTutorialModule then
    return
  end
  if not CombatTutorialModule:RequestStartFromGroup(GroupID) then
    return
  end
  local DungeonModule = self:CombatTutorial_GetSubModule("DungeonModule", FuncName)
  if nil ~= DungeonModule then
    DungeonModule:RestartCombatTutorialBattle()
  end
end

function GMSystem:CombatTutorial_Debug_StartTutorial(Param1, Param2)
  local FuncName = "CombatTutorial_Debug_StartTutorial"
  local DungeonID, bHasInput = self:CombatTutorial_ParseDungeonID(Param1, FuncName)
  if bHasInput then
    if nil ~= DungeonID then
      self:CombatTutorial_EnterDungeon(DungeonID, FuncName)
    end
    return
  end
  self:CombatTutorial_RequestStartFromGroup(nil, FuncName)
end

function GMSystem:CombatTutorial_Debug_FinishTutorial()
  local CombatTutorialModule = self:CombatTutorial_GetSubModule("CombatTutorial", "CombatTutorial_Debug_FinishTutorial")
  if nil ~= CombatTutorialModule then
    CombatTutorialModule:ForceFinishCombatTutorial()
  end
end

function GMSystem:CombatTutorial_Debug_ExitDungeon()
  local DungeonModule = self:CombatTutorial_GetSubModule("DungeonModule", "CombatTutorial_Debug_ExitDungeon")
  if nil == DungeonModule then
    return
  end
  if not DungeonModule:IsCharacterTrialDungeon() then
    _SP.Logger.LogError("GMSystem:CombatTutorial_Debug_ExitDungeon - not inside a tutorial dungeon")
    return
  end
  DungeonModule:DebugExitCharacterTrialDungeon()
end

function GMSystem:CombatTutorial_Debug_ReloadConfig()
  local CombatTutorialModule = self:CombatTutorial_GetSubModule("CombatTutorial", "CombatTutorial_Debug_ReloadConfig")
  if nil ~= CombatTutorialModule then
    CombatTutorialModule:ReloadCombatTutorialConfig()
  end
end

function GMSystem:CombatTutorial_Debug_GotoTutorialGroup(Param1, Param2)
  if nil == Param1 or nil == Param1[1] or "" == Param1[1] then
    _SP.Logger.LogError("GMSystem:CombatTutorial_Debug_GotoTutorialGroup, Please input TutorialGroupID")
    return
  end
  local TutorialGroupID = tonumber(Param1[1])
  if nil == TutorialGroupID or TutorialGroupID <= 0 then
    _SP.Logger.LogError(string.format("GMSystem:CombatTutorial_Debug_GotoTutorialGroup, invalid TutorialGroupID:%s", tostring(Param1[1])))
    return
  end
  self:CombatTutorial_RequestStartFromGroup(TutorialGroupID, "CombatTutorial_Debug_GotoTutorialGroup")
end

function GMSystem:PlayerTutorial_Debug_FinishTutorial()
  local PlayerTutorialModule = _SP.ModuleManager.CurrentModule.SubModules.PlayerTutorial
  if nil ~= PlayerTutorialModule then
    PlayerTutorialModule:FinishPlayerTutorial()
  else
    _SP.Logger.LogError("GMSystem:PlayerTutorial_Debug_FinishTutorial - PlayerTutorial SubModule is nil")
  end
end

function GMSystem:PlayerTutorial_Debug_ReloadConfig()
  local PlayerTutorialModule = _SP.ModuleManager.CurrentModule.SubModules.PlayerTutorial
  if nil ~= PlayerTutorialModule then
    PlayerTutorialModule:ReloadPlayerTutorialConfig()
  else
    _SP.Logger.LogError("GMSystem:PlayerTutorial_Debug_ReloadConfig - PlayerTutorial SubModule is nil")
  end
end

function GMSystem:PlayerTutorial_Debug_GotoTutorialGroup(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("GMSystem:PlayerTutorial_Debug_GotoTutorialGroup, Please input TutorialGroupID"))
    return
  end
  local TutorialGroupID = tonumber(Param1[1])
  local PlayerTutorialModule = _SP.ModuleManager.CurrentModule.SubModules.PlayerTutorial
  if nil ~= PlayerTutorialModule then
    PlayerTutorialModule:GotoTutorialGroup(TutorialGroupID)
  else
    _SP.Logger.LogError("GMSystem:PlayerTutorial_Debug_GotoTutorialGroup - PlayerTutorial SubModule is nil")
  end
end

function GMSystem:DungeonTest_Debug_StartDungeon(Param)
  local DungeonID = tonumber(Param[1])
  if nil == DungeonID then
    return
  end
  local DungeonModule = _SP.ModuleManager.CurrentModule.SubModules.DungeonTestGameplay
  if nil ~= DungeonModule then
    DungeonModule:StartDungeon(DungeonID)
  end
end

function GMSystem:DungeonTest_Debug_StartBattle()
  local DungeonModule = _SP.ModuleManager.CurrentModule.SubModules.DungeonTestGameplay
  if nil ~= DungeonModule then
    DungeonModule:StartBattle()
  end
end

function GMSystem:TOD_Debug_SetTOD(Param1, Param2)
  if "" == Param1[1] or "" == Param1[2] then
    _SP.Logger.LogError(string.format("GMSystem:TOD_Debug_SetTOD, Please input TimePeriod and Weather"))
    return
  end
  local TimePeriod = tonumber(Param1[1])
  local Weather = tonumber(Param1[2])
  _SP.ModuleManager.CurrentModule.SubModules.TODModule:Debug_SetTOD(TimePeriod, Weather)
end

function GMSystem:TOD_Debug_SetTODByPreset(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("GMSystem:TOD_Debug_SetTODByPreset, Please input PresetID"))
    return
  end
  local PresetID = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.TODModule:Debug_SetTODByPreset(PresetID)
end

function GMSystem:TOD_Debug_SetBattleTOD(Param1, Param2)
  if "" == Param1[1] or "" == Param1[2] then
    _SP.Logger.LogError(string.format("GMSystem:TOD_Debug_SetBattleTOD, Please input EnterBattle(0/1) and LerpTime"))
    return
  end
  local EnterBattle = tonumber(Param1[1])
  local LerpTime = tonumber(Param1[2])
  if 0 ~= EnterBattle and 1 ~= EnterBattle or nil == LerpTime then
    _SP.Logger.LogError(string.format("GMSystem:TOD_Debug_SetBattleTOD, EnterBattle must be 0 or 1 and LerpTime must be a number"))
    return
  end
  _SP.ModuleManager.CurrentModule.SubModules.TODModule:SetBattleTOD(1 == EnterBattle, LerpTime)
end

function GMSystem:TOD_Debug_RemoveAnyPreset(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("GMSystem:TOD_Debug_SetTODByPreset, Please input PresetID"))
    return
  end
  _SP.ModuleManager.CurrentModule.SubModules.TODModule:Debug_RemoveAnyPreset()
end

function GMSystem:TOD_Debug_SetTODPlatform_Mobile(Param1, Param2)
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.TOD.Config.PlatformFlag Mobile")
  _SP.ModuleManager.CurrentModule.SubModules.TODModule:Debug_ReloadTODConfigs()
end

function GMSystem:TOD_Debug_SetTODPlatform_PC(Param1, Param2)
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.TOD.Config.PlatformFlag PC")
  _SP.ModuleManager.CurrentModule.SubModules.TODModule:Debug_ReloadTODConfigs()
end

function GMSystem:BWP_Debug_PrintTODTime(Param1, Param2)
  local GameBigWorldTimeModule = _SP.ModuleManager.CurrentModule.SubModules.GameBigWorldTime
  local CurrentTime = GameBigWorldTimeModule:GetCurrentGameTime()
  local CurrentTimePeriod = GameBigWorldTimeModule:GetCurrentGameTimePeriod()
  local CurrentWeather = GameBigWorldTimeModule:GetCurrentGameWeather()
  local Hour = math.floor(CurrentTime / 60)
  local Minute = CurrentTime % 60
  local TimePeriodName = ""
  local P_GameTimeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_GameTimeTable)
  for _, v in pairs(P_GameTimeTable or {}) do
    if v.ID == CurrentTimePeriod then
      TimePeriodName = _SP.MultiLanguageManager:GetLanguageTransData(v.Name)
      break
    end
  end
  local WeatherTypeTable = _SP.DataManager:CreateReverseLookupTable(_SP.DataManager.DataEnumTypeConfig.WeatherType)
  local WeatherTypeName = WeatherTypeTable[CurrentWeather]
  _SP.Logger.LogFormat("BWP_Debug_PrintTODTime, GameBigWorldTimeModule Time=%s(%sh:%sm), TimePeriod=%s(%s), Weather=%s(%s)", tostring(math.floor(CurrentTime)), tostring(Hour), tostring(math.floor(Minute)), tostring(CurrentTimePeriod), tostring(TimePeriodName), tostring(CurrentWeather), tostring(WeatherTypeName))
end

function GMSystem:BWP_Debug_SetTime(Param1, Param2)
  local GameBigWorldTimeModule = _SP.ModuleManager.CurrentModule.SubModules.GameBigWorldTime
  if nil == GameBigWorldTimeModule then
    _SP.Logger.LogWarn("GMSystem:BWP_Debug_SetTime, GameBigWorldTimeModule is nil")
    return
  end
  local Time = 0
  local Weather = 0
  if "" ~= Param1[1] then
    Time = tonumber(Param1[1])
  end
  if "" ~= Param1[2] then
    Weather = tonumber(Param1[2])
  end
  GameBigWorldTimeModule:RequestPushGameTimeWeather(Time, Weather)
end

function GMSystem:BWP_Debug_LockTOD(Param1, Param2)
  local TargetBeginTime = tonumber(Param1[1]) or 600
  local TargetWeather = tonumber(Param1[2]) or 1
  local PerformanceStyle = tonumber(Param1[3]) or 1
  local bLockTOD = "true" == Param1[4]
  local LockReason = tonumber(Param1[5])
  local GameBigWorldTimeModule = _SP.ModuleManager.CurrentModule.SubModules.GameBigWorldTime
  if nil == GameBigWorldTimeModule then
    _SP.Logger.LogWarn("GMSystem:BWP_Debug_LockTOD, GameBigWorldTimeModule is nil")
    return
  end
  GameBigWorldTimeModule:GetGameBigWorldTimeSystem().GameplaySystemDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.Action_LockTOD, {
    TargetBeginTime = TargetBeginTime,
    TargetWeather = TargetWeather,
    bLock = bLockTOD,
    LockReason = LockReason,
    PerformanceStyle = PerformanceStyle
  })
end

function GMSystem:BWP_Debug_GetGameBigWorldTimeModuleAndSystem(bLogWhenNil)
  local CurrentModule = _SP.ModuleManager.CurrentModule
  if nil == CurrentModule or nil == CurrentModule.SubModules then
    if false ~= bLogWhenNil then
      _SP.Logger.LogWarn("GMSystem:BWP_Debug_GetGameBigWorldTimeModuleAndSystem, CurrentModule is nil")
    end
    return nil, nil
  end
  local GameBigWorldTimeModule = CurrentModule.SubModules.GameBigWorldTime
  if nil == GameBigWorldTimeModule then
    if false ~= bLogWhenNil then
      _SP.Logger.LogWarn("GMSystem:BWP_Debug_GetGameBigWorldTimeModuleAndSystem, GameBigWorldTimeModule is nil")
    end
    return nil, nil
  end
  local GameBigWorldTimeSystem = GameBigWorldTimeModule:GetGameBigWorldTimeSystem()
  if nil == GameBigWorldTimeSystem and false ~= bLogWhenNil then
    _SP.Logger.LogWarn("GMSystem:BWP_Debug_GetGameBigWorldTimeModuleAndSystem, GameBigWorldTimeSystem is nil")
  end
  return GameBigWorldTimeModule, GameBigWorldTimeSystem
end

function GMSystem:BWP_Debug_HookGameBigWorldTimeUpdate(GameBigWorldTimeSystem)
  if nil == GameBigWorldTimeSystem then
    return false
  end
  if nil ~= GameBigWorldTimeSystem.__GM_BWP_OriginUpdateGameTime then
    return true
  end
  GameBigWorldTimeSystem.__GM_BWP_OriginUpdateGameTime = GameBigWorldTimeSystem.UpdateGameTime
  
  function GameBigWorldTimeSystem:UpdateGameTime(NewTime, NewWeather, bShowUI)
    if self.__GM_BWP_TimePeriodSwitchEnable ~= true then
      return self.__GM_BWP_OriginUpdateGameTime(self, NewTime, NewWeather, bShowUI)
    end
    self.ClientTimeRecordSeconds = 0
    self.ClientTimeRecordMinutes = 0
    if self.CurrentGameTime ~= NewTime then
      local TempTime = NewTime
      if TempTime < self.CurrentGameTime then
        TempTime = TempTime + 1440
      end
      local TempPassTime = TempTime - self.CurrentGameTime
      self.OnGameTimeChangeDelegate:Broadcast(NewTime, self.CurrentGameTime)
      self.CurrentGameTime = NewTime % 1440
      if true == bShowUI then
        local GameplaySystemDispatcher = self:GetOtherSubModule("GameplaySystemDispatcher")
        if nil ~= GameplaySystemDispatcher then
          GameplaySystemDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.BigWorldPerformance, {NewTime = NewTime, PassTime = TempPassTime})
        end
      end
    end
  end
  
  return true
end

function GMSystem:BWP_Debug_EnableTimePeriodSwitchOnSystem(GameBigWorldTimeSystem)
  if not self:BWP_Debug_HookGameBigWorldTimeUpdate(GameBigWorldTimeSystem) then
    return false
  end
  GameBigWorldTimeSystem.__GM_BWP_TimePeriodSwitchEnable = true
  return true
end

function GMSystem:BWP_Debug_FindCurrentTimePeriodDataIndex(GameBigWorldTimeSystem)
  local PeriodDataList = GameBigWorldTimeSystem and GameBigWorldTimeSystem.GameTimePeriod or nil
  if nil == PeriodDataList or #PeriodDataList <= 0 then
    return 0
  end
  local CurrentTime = GameBigWorldTimeSystem:GetCurrentGameTime() % 1440
  for i, v in ipairs(PeriodDataList) do
    if nil ~= v and v.ID == GameBigWorldTimeSystem.CurrentGameTimePeriod and CurrentTime >= v.StartTime and CurrentTime <= v.EndTime then
      return i
    end
  end
  for i, v in ipairs(PeriodDataList) do
    if nil ~= v and v.ID == GameBigWorldTimeSystem.CurrentGameTimePeriod then
      return i
    end
  end
  return 0
end

function GMSystem:BWP_Debug_ApplyTimePeriodData(GameBigWorldTimeSystem, GameBigWorldTimeModule, TimePeriodData)
  if nil == TimePeriodData then
    return
  end
  local NewWeather = GameBigWorldTimeSystem.CurrentGameWeather
  if nil ~= TimePeriodData.WeatherList and #TimePeriodData.WeatherList > 0 then
    NewWeather = TimePeriodData.WeatherList[1]
  end
  if TimePeriodData.ID ~= GameBigWorldTimeSystem.CurrentGameTimePeriod or GameBigWorldTimeSystem.CurrentGameWeather ~= NewWeather then
    GameBigWorldTimeSystem.CurrentGameTimePeriod = TimePeriodData.ID
    GameBigWorldTimeSystem.CurrentGameTimePeriodEndTime = TimePeriodData.EndTime
    GameBigWorldTimeSystem.OnGameTimePeriodChangeDelegate:Broadcast(GameBigWorldTimeSystem.CurrentGameTimePeriod, NewWeather)
  else
    GameBigWorldTimeSystem.CurrentGameTimePeriodEndTime = TimePeriodData.EndTime
  end
  if GameBigWorldTimeSystem.CurrentGameWeather ~= NewWeather then
    GameBigWorldTimeSystem.CurrentGameWeather = NewWeather
    GameBigWorldTimeSystem.OnGameWeatherChangeDelegate:Broadcast(GameBigWorldTimeSystem.CurrentGameWeather)
  end
  GameBigWorldTimeModule:UpdateTOD()
end

function GMSystem:BWP_Debug_DisableTimePeriodSwitchInternal(bSendAlignReq)
  local State = self.BWPDebugTimePeriodSwitchState
  if nil == State then
    return
  end
  State.Enable = false
  State.IntervalSeconds = 0
  State.ElapsedSeconds = 0
  State.PeriodDataIndex = 0
  local GameBigWorldTimeModule, GameBigWorldTimeSystem = self:BWP_Debug_GetGameBigWorldTimeModuleAndSystem(false)
  GameBigWorldTimeSystem = GameBigWorldTimeSystem or State.LastSystem
  if nil ~= GameBigWorldTimeSystem then
    GameBigWorldTimeSystem.__GM_BWP_TimePeriodSwitchEnable = false
    if nil ~= GameBigWorldTimeSystem.__GM_BWP_OriginUpdateGameTime then
      GameBigWorldTimeSystem.UpdateGameTime = GameBigWorldTimeSystem.__GM_BWP_OriginUpdateGameTime
      GameBigWorldTimeSystem.__GM_BWP_OriginUpdateGameTime = nil
    end
    GameBigWorldTimeSystem:UpdateGameTime(GameBigWorldTimeSystem:GetCurrentGameTime(), GameBigWorldTimeSystem:GetCurrentGameWeather(), false)
  end
  if true == bSendAlignReq and nil ~= GameBigWorldTimeModule and _SP.NetWork:IsNetMode() then
    GameBigWorldTimeModule:Send_CS_GAMETIME_ALIGN_REQ_Req()
  end
  State.LastSystem = nil
end

function GMSystem:BWP_Debug_TimePeriodSwitchTick(DeltaTime)
  local State = self.BWPDebugTimePeriodSwitchState
  if nil == State or State.Enable ~= true then
    return
  end
  if nil == State.IntervalSeconds or State.IntervalSeconds <= 0 then
    return
  end
  local GameBigWorldTimeModule, GameBigWorldTimeSystem = self:BWP_Debug_GetGameBigWorldTimeModuleAndSystem(false)
  if nil == GameBigWorldTimeModule or nil == GameBigWorldTimeSystem then
    return
  end
  if GameBigWorldTimeSystem ~= State.LastSystem then
    if not self:BWP_Debug_EnableTimePeriodSwitchOnSystem(GameBigWorldTimeSystem) then
      return
    end
    State.LastSystem = GameBigWorldTimeSystem
    State.PeriodDataIndex = self:BWP_Debug_FindCurrentTimePeriodDataIndex(GameBigWorldTimeSystem)
    State.ElapsedSeconds = 0
  elseif true ~= GameBigWorldTimeSystem.__GM_BWP_TimePeriodSwitchEnable and not self:BWP_Debug_EnableTimePeriodSwitchOnSystem(GameBigWorldTimeSystem) then
    return
  end
  local PeriodDataList = GameBigWorldTimeSystem.GameTimePeriod
  if nil == PeriodDataList or #PeriodDataList <= 0 then
    return
  end
  State.ElapsedSeconds = State.ElapsedSeconds + DeltaTime
  while State.ElapsedSeconds >= State.IntervalSeconds do
    State.ElapsedSeconds = State.ElapsedSeconds - State.IntervalSeconds
    State.PeriodDataIndex = State.PeriodDataIndex + 1
    if State.PeriodDataIndex <= 0 or State.PeriodDataIndex > #PeriodDataList then
      State.PeriodDataIndex = 1
    end
    self:BWP_Debug_ApplyTimePeriodData(GameBigWorldTimeSystem, GameBigWorldTimeModule, PeriodDataList[State.PeriodDataIndex])
    _SP.Logger.LogFormat("GMSystem:BWP_Debug_TimePeriodSwitchTick Index=%q, TimePeriod=%q, Weather=%q", State.PeriodDataIndex, GameBigWorldTimeSystem.CurrentGameTimePeriod, GameBigWorldTimeSystem.CurrentGameWeather)
  end
end

function GMSystem:BWP_Debug_SetTimePeriodSwitchInterval(Params)
  local IntervalSeconds = tonumber(Params[1])
  if nil == IntervalSeconds then
    _SP.Logger.LogWarn("GMSystem:BWP_Debug_SetTimePeriodSwitchInterval, invalid interval: %q", tostring(Params[1]))
    return
  end
  if IntervalSeconds <= 0 then
    self:BWP_Debug_DisableTimePeriodSwitchInternal(true)
    _SP.Logger.Log("GMSystem:BWP_Debug_SetTimePeriodSwitchInterval Disable")
    return
  end
  local _, GameBigWorldTimeSystem = self:BWP_Debug_GetGameBigWorldTimeModuleAndSystem(true)
  if nil == GameBigWorldTimeSystem then
    return
  end
  if not self:BWP_Debug_EnableTimePeriodSwitchOnSystem(GameBigWorldTimeSystem) then
    _SP.Logger.LogWarn("GMSystem:BWP_Debug_SetTimePeriodSwitchInterval, hook failed")
    return
  end
  local State = self.BWPDebugTimePeriodSwitchState
  State.Enable = true
  State.IntervalSeconds = IntervalSeconds
  State.ElapsedSeconds = 0
  State.PeriodDataIndex = self:BWP_Debug_FindCurrentTimePeriodDataIndex(GameBigWorldTimeSystem)
  State.LastSystem = GameBigWorldTimeSystem
  _SP.Logger.LogFormat("GMSystem:BWP_Debug_SetTimePeriodSwitchInterval Enable, IntervalSeconds=%q, CurrentIndex=%q", IntervalSeconds, State.PeriodDataIndex)
end

function GMSystem:BWP_Debug_NpcTimeCheck(Param1)
  local GameBigWorldTimeModule = _SP.ModuleManager.CurrentModule.SubModules.GameBigWorldTime
  if nil == GameBigWorldTimeModule then
    _SP.Logger.LogWarn("GMSystem:BWP_Debug_NpcTimeCheck, GameBigWorldTimeModule is nil")
    return
  end
  local TargetTime = 0
  if "" ~= Param1[1] then
    TargetTime = tonumber(Param1[1])
  end
  if TargetTime < GameBigWorldTimeModule:GetCurrentGameTime() then
    TargetTime = TargetTime + 1440
  end
  GameBigWorldTimeModule:NpcTimeCheck(TargetTime)
end

function GMSystem:BWP_Debug_SwitchTODStyleTest(Param1, Param2)
  local StyleID = tonumber(Param1[1]) or 1
  local Time = tonumber(Param1[2])
  local Weather = tonumber(Param1[3])
  GameBigWorldTimeModule:SwitchTODStyle(StyleID, Time, Weather)
end

function GMSystem:Puzzle_Debug_PreparePuzzle(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input PuzzleID."))
    return
  end
  local PuzzleID = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.PuzzleModule:Debug_PreparePuzzle(PuzzleID)
end

function GMSystem:Puzzle_Debug_StartPuzzle(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input PuzzleID."))
    return
  end
  local PuzzleID = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.PuzzleModule:Debug_StartPuzzle(PuzzleID)
end

function GMSystem:Puzzle_Debug_ResetCurrentPuzzle(Param1, Param2)
  local PuzzleID = tonumber(Param1[1])
  if PuzzleID > 0 then
    _SP.ModuleManager.CurrentModule.SubModules.PuzzleModule:ResetPuzzle(PuzzleID)
  else
    _SP.Logger.LogError(string.format("Invalid PuzzleID."))
  end
end

function GMSystem:Puzzle_Debug_DestroyPuzzle(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input PuzzleID."))
    return
  end
  local PuzzleID = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.PuzzleModule:Debug_DestroyPuzzle(PuzzleID)
end

function GMSystem:Puzzle_Debug_Draw(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.PuzzleModule:DebugDraw()
end

function GMSystem:Puzzle_Debug_StateChange(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input PuzzleID."))
    return
  end
  local PuzzleID = tonumber(Param1[1])
  local State = tonumber(Param1[2])
  _SP.ModuleManager.CurrentModule.SubModules.PuzzleModule.SubSystems.PuzzleManager.OnPuzzleStateChange:Broadcast(PuzzleID, State)
end

function GMSystem:PuzzleForceSpawn(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  local PuzzleModule = _SP.ModuleManager:GetSubModule("PuzzleModule")
  if PuzzleModule then
    PuzzleModule:SetDebugForceSpawn(not CurrentValue)
  else
    _SP.Logger.LogError("GMSystem:PuzzleForceSpawn, invalid puzzle module")
  end
end

function GMSystem:Barista_Enter(Param1, Param2)
  local BaristaModule = _SP.ModuleManager.CurrentModule.SubModules.BaristaModule
  if nil == BaristaModule then
    _SP.Logger.LogError("Barista_Enter: BaristaModule not found")
    return
  end
  BaristaModule:EnterBarista()
end

function GMSystem:Barista_Leave(Param1, Param2)
  local BaristaModule = _SP.ModuleManager.CurrentModule.SubModules.BaristaModule
  if nil == BaristaModule then
    _SP.Logger.LogError("Barista_Leave: BaristaModule not found")
    return
  end
  BaristaModule:LeaveBarista()
end

function GMSystem:Barista_StageIdle(Param1, Param2)
  local BaristaModule = _SP.ModuleManager.CurrentModule.SubModules.BaristaModule
  if nil == BaristaModule then
    _SP.Logger.LogError("Barista_StageIdle: BaristaModule not found")
    return
  end
  BaristaModule:ExecuteStageCommand("Idle")
end

function GMSystem:Barista_StageDistribute(Param1, Param2)
  local BaristaModule = _SP.ModuleManager.CurrentModule.SubModules.BaristaModule
  if nil == BaristaModule then
    _SP.Logger.LogError("Barista_StageDistribute: BaristaModule not found")
    return
  end
  BaristaModule:ExecuteStageCommand("Distribute")
end

function GMSystem:Barista_StageExtract(Param1, Param2)
  local BaristaModule = _SP.ModuleManager.CurrentModule.SubModules.BaristaModule
  if nil == BaristaModule then
    _SP.Logger.LogError("Barista_StageExtract: BaristaModule not found")
    return
  end
  BaristaModule:ExecuteStageCommand("Extract")
end

function GMSystem:Barista_StageFrothMilk(Param1, Param2)
  local BaristaModule = _SP.ModuleManager.CurrentModule.SubModules.BaristaModule
  if nil == BaristaModule then
    _SP.Logger.LogError("Barista_StageFrothMilk: BaristaModule not found")
    return
  end
  BaristaModule:ExecuteStageCommand("FrothMilk")
end

function GMSystem:Barista_StageSelectBean(Param1, Param2)
  local BaristaModule = _SP.ModuleManager.CurrentModule.SubModules.BaristaModule
  if nil == BaristaModule then
    _SP.Logger.LogError("Barista_StageSelectBean: BaristaModule not found")
    return
  end
  BaristaModule:ExecuteStageCommand("SelectBean")
end

function GMSystem:Dealer_Debug_Enter(Param1, Param2)
  local DealerModule = _SP.ModuleManager.CurrentModule.SubModules.DealerModule
  if nil == DealerModule then
    _SP.Logger.LogError("Dealer_Debug_Enter: DealerModule not found")
    return
  end
  DealerModule:EnterDealer()
end

function GMSystem:Dealer_Debug_Leave(Param1, Param2)
  local DealerModule = _SP.ModuleManager.CurrentModule.SubModules.DealerModule
  if nil == DealerModule then
    _SP.Logger.LogError("Dealer_Debug_Leave: DealerModule not found")
    return
  end
  DealerModule:LeaveDealer()
end

function GMSystem:Dealer_Debug_StageHoldCard(Param1, Param2)
  local DealerModule = _SP.ModuleManager.CurrentModule.SubModules.DealerModule
  if nil == DealerModule then
    _SP.Logger.LogError("Dealer_Debug_StageHoldCard: DealerModule not found")
    return
  end
  DealerModule:ExecuteStageCommand("HoldCard")
end

function GMSystem:Dealer_Debug_StageDealCard(Param1, Param2)
  local DealerModule = _SP.ModuleManager.CurrentModule.SubModules.DealerModule
  if nil == DealerModule then
    _SP.Logger.LogError("Dealer_Debug_StageDealCard: DealerModule not found")
    return
  end
  DealerModule:ExecuteStageCommand("DealCard")
end

function GMSystem:Dealer_Debug_EnterInspect(Param1, Param2)
  local DealerModule = _SP.ModuleManager.CurrentModule.SubModules.DealerModule
  if nil == DealerModule then
    _SP.Logger.LogError("Dealer_Debug_EnterInspect: DealerModule not found")
    return
  end
  DealerModule:EnterObserve()
end

function GMSystem:Dealer_Debug_LeaveInspect(Param1, Param2)
  local DealerModule = _SP.ModuleManager.CurrentModule.SubModules.DealerModule
  if nil == DealerModule then
    _SP.Logger.LogError("Dealer_Debug_LeaveInspect: DealerModule not found")
    return
  end
  DealerModule:ExitObserve()
end

function GMSystem:Dealer_Debug_InspectZoomPress(Param1, Param2)
  local DealerModule = _SP.ModuleManager.CurrentModule.SubModules.DealerModule
  if nil == DealerModule then
    _SP.Logger.LogError("Dealer_Debug_InspectZoomPress: DealerModule not found")
    return
  end
  DealerModule:OnZoomButtonPress()
end

function GMSystem:Dealer_Debug_InspectZoomRelease(Param1, Param2)
  local DealerModule = _SP.ModuleManager.CurrentModule.SubModules.DealerModule
  if nil == DealerModule then
    _SP.Logger.LogError("Dealer_Debug_InspectZoomRelease: DealerModule not found")
    return
  end
  DealerModule:OnZoomButtonRelease()
end

function GMSystem:Dealer_Debug_InspectMoveW(Param1, Param2)
  local DealerModule = _SP.ModuleManager.CurrentModule.SubModules.DealerModule
  if nil == DealerModule then
    _SP.Logger.LogError("Dealer_Debug_InspectMoveW: DealerModule not found")
    return
  end
  DealerModule:OnPressMoveKey(UE.FVector2D(0, 1))
end

function GMSystem:Dealer_Debug_InspectMoveA(Param1, Param2)
  local DealerModule = _SP.ModuleManager.CurrentModule.SubModules.DealerModule
  if nil == DealerModule then
    _SP.Logger.LogError("Dealer_Debug_InspectMoveA: DealerModule not found")
    return
  end
  DealerModule:OnPressMoveKey(UE.FVector2D(-1, 0))
end

function GMSystem:Dealer_Debug_InspectMoveS(Param1, Param2)
  local DealerModule = _SP.ModuleManager.CurrentModule.SubModules.DealerModule
  if nil == DealerModule then
    _SP.Logger.LogError("Dealer_Debug_InspectMoveS: DealerModule not found")
    return
  end
  DealerModule:OnPressMoveKey(UE.FVector2D(0, -1))
end

function GMSystem:Dealer_Debug_InspectMoveD(Param1, Param2)
  local DealerModule = _SP.ModuleManager.CurrentModule.SubModules.DealerModule
  if nil == DealerModule then
    _SP.Logger.LogError("Dealer_Debug_InspectMoveD: DealerModule not found")
    return
  end
  DealerModule:OnPressMoveKey(UE.FVector2D(1, 0))
end

function GMSystem:Dealer_Debug_InspectMoveStop(Param1, Param2)
  local DealerModule = _SP.ModuleManager.CurrentModule.SubModules.DealerModule
  if nil == DealerModule then
    _SP.Logger.LogError("Dealer_Debug_InspectMoveStop: DealerModule not found")
    return
  end
  DealerModule:OnReleaseMoveKey(nil)
end

function GMSystem:Claim_Debug_Draw(Param1, Param2)
  local ClaimModule = _SP.ModuleManager.CurrentModule.SubModules.ClaimModule
  if nil == ClaimModule then
    _SP.Logger.LogWarn("GMSystem:Claim_Debug_Draw, ClaimModule is nil")
    return
  end
  ClaimModule:DebugDraw()
end

function GMSystem:CaseInspect_Debug_SetVignette(Param1, Param2)
  local BlendIntime = tonumber(Param1[1]) or 1
  local VignetteIntensity = tonumber(Param1[2]) or 0.5
  local VignetteOpacity = tonumber(Param1[3]) or 0.5
  local VignetteSoftness = tonumber(Param1[4]) or 0.5
  local PuzzleSubModule = _SP.ModuleManager.CurrentModule.SubModules.Puzzle
  if PuzzleSubModule then
    local PuzzlePostProcess = PuzzleSubModule:GetSystem("PuzzlePostProcess")
    if PuzzlePostProcess then
      PuzzlePostProcess.VignetteState = 1
      PuzzlePostProcess.VignetteActive = true
    end
  end
  _SP.ModuleManager.CurrentModule.SubModules.PostProcessing:SetVignetteEffectWithParams(true, BlendIntime, VignetteIntensity, VignetteOpacity, VignetteSoftness)
end

function GMSystem:CaseInspect_Debug_HideVignette(Param1, Param2)
  local PuzzleSubModule = _SP.ModuleManager.CurrentModule.SubModules.Puzzle
  if PuzzleSubModule then
    local PuzzlePostProcess = PuzzleSubModule:GetSystem("PuzzlePostProcess")
    if PuzzlePostProcess then
      PuzzlePostProcess.VignetteState = nil
      PuzzlePostProcess.VignetteActive = false
    end
  end
  _SP.ModuleManager.CurrentModule.SubModules.PostProcessing:SetVignetteEffectWithParams(false)
end

function GMSystem:CaseInspect_Debug_OpenDOFSetting(Param1, Param2)
  local SensorWidth = tonumber(Param1[1]) or 0.02
  local CurrentFocalDistance = tonumber(Param1[2]) or 100
  _SP.ModuleManager.CurrentModule.SubModules.PostProcessing:RequestDOFEffectForOtherSystem(true, SensorWidth, CurrentFocalDistance)
end

function GMSystem:CaseInspect_Debug_CloseDOFSetting(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.PostProcessing:RequestDOFEffectForOtherSystem(false, 0, 0)
end

function GMSystem:SetPauseGameWhenAppDeactive(Param1, Param2)
  self.bPauseGameWhenAppDeactive = nil == Param2 or Param2.CheckBoxSaveValue ~= true
  _SP.Logger.LogFormat("GMSystem:SetPauseGameWhenAppDeactive bEnable:%s", tostring(self.bPauseGameWhenAppDeactive))
end

function GMSystem:IsPauseGameWhenAppDeactiveEnabled()
  return self.bPauseGameWhenAppDeactive ~= false
end

function GMSystem:DilationEnable(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "Dilation.Enable 1")
    self.currentCheckBoxValue[Text] = true
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "Dilation.Enable 0")
    self.currentCheckBoxValue[Text] = false
  end
end

function GMSystem:DilationPauseFrameEnable(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "Dilation.Enable.PauseFrame 1")
    self.currentCheckBoxValue[Text] = true
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "Dilation.Enable.PauseFrame 0")
    self.currentCheckBoxValue[Text] = false
  end
end

function GMSystem:DilationGlobalEnable(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "Dilation.Enable.Global 1")
    self.currentCheckBoxValue[Text] = true
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "Dilation.Enable.Global 0")
    self.currentCheckBoxValue[Text] = false
  end
end

function GMSystem:DilationEnableLog(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "Dilation.LogDilation 0")
    self.currentCheckBoxValue[Text] = true
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "Dilation.LogDilation 1")
    self.currentCheckBoxValue[Text] = false
  end
end

function GMSystem:SetTimeDilation(Param1, Param2)
  local type = tostring(Param1[1])
  local time = tostring(Param1[2])
  local value = tostring(Param1[3])
  if nil ~= type and nil ~= time and nil ~= value then
    local formats = ""
    formats = string.format("ApplyGlobalTimeDilation %s %s %s", type, time, value)
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), formats)
  end
end

function GMSystem:Debug_ActiveFrozenFrameAllUnit(Param1, Param2)
  local type = 1
  local time = 10000
  local value = 0.1
  if nil ~= type and nil ~= time and nil ~= value then
    local formats = ""
    formats = string.format("ApplyGlobalTimeDilation %s %s %s", type, time, value)
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), formats)
  end
end

function GMSystem:Debug_ActiveFrozenFrameAllExceptPlayer(Param1, Param2)
  local type = 2
  local time = 10000
  local value = 0.1
  if nil ~= type and nil ~= time and nil ~= value then
    local formats = ""
    formats = string.format("ApplyGlobalTimeDilation %s %s %s", type, time, value)
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), formats)
  end
end

function GMSystem:Debug_ActiveFrozenFrameAllUnit1(Param1, Param2)
  local type = 1
  local time = 10000
  local value = 0.5
  if nil ~= type and nil ~= time and nil ~= value then
    local formats = ""
    formats = string.format("ApplyGlobalTimeDilation %s %s %s", type, time, value)
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), formats)
  end
end

function GMSystem:Debug_ActiveFrozenFrameAllExceptPlayer1(Param1, Param2)
  local type = 2
  local time = 10000
  local value = 0.5
  if nil ~= type and nil ~= time and nil ~= value then
    local formats = ""
    formats = string.format("ApplyGlobalTimeDilation %s %s %s", type, time, value)
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), formats)
  end
end

function GMSystem:Debug_RequestPauseGame(Param1, Param2)
  local TimeDilation = _SP.ModuleManager.CurrentModule:GetSubModule("TimeDilation")
  if TimeDilation then
    TimeDilation:RequestGamePause(_SP.CommonDefine.PauseGameReason.None)
  end
end

function GMSystem:Debug_CancelPauseGame(Param1, Param2)
  local TimeDilation = _SP.ModuleManager.CurrentModule:GetSubModule("TimeDilation")
  if TimeDilation then
    TimeDilation:CancelGamePause(_SP.CommonDefine.PauseGameReason.None)
  end
end

function GMSystem:Debug_PauseGame(Param1, Param2)
  if self.bGamePaused then
    UE.UGameplayStatics.SetGamePaused(_SP.GetWorld(), false)
    self.bGamePaused = false
  else
    UE.UGameplayStatics.SetGamePaused(_SP.GetWorld(), true)
    self.bGamePaused = true
  end
end

function GMSystem:EnableStat(Param1, ExtraParam)
  if not UE.USProfilerManagerBlueprintLibrary then
    _SP.Logger.LogWarn("GMSystem.EnableStat:: USProfilerManagerBlueprintLibrary is nil, Enable it in the editor's plugin menu.")
    return
  end
  local Text = ExtraParam.cmdInfo.Text
  local bEnable = self.currentCheckBoxValue[Text] or ExtraParam.CheckBoxSaveValue
  UE.USProfilerManagerBlueprintLibrary.SwitchStatFrameProfilerCollector(not bEnable)
  _SP.Logger.Log(string.format("GMSystem.EnableStat:: EnableStat %s", tostring(not bEnable)))
end

function GMSystem:EnableParticle(Param1, ExtraParam)
  if not UE.USProfilerManagerBlueprintLibrary then
    _SP.Logger.LogWarn("GMSystem.EnableStat:: USProfilerManagerBlueprintLibrary is nil, Enable it in the editor's plugin menu.")
    return
  end
  local Text = ExtraParam.cmdInfo.Text
  local bEnable = self.currentCheckBoxValue[Text] or ExtraParam.CheckBoxSaveValue
  UE.USProfilerManagerBlueprintLibrary.SwitchOverdrawProfilerCollector(not bEnable)
  _SP.Logger.Log(string.format("GMSystem.EnableParticle:: EnableParticle %s", tostring(not bEnable)))
end

function GMSystem:EnableOverdraw(Param1, ExtraParam)
  if not UE.USProfilerManagerBlueprintLibrary then
    _SP.Logger.LogWarn("GMSystem.EnableStat:: USProfilerManagerBlueprintLibrary is nil, Enable it in the editor's plugin menu.")
    return
  end
  local Text = ExtraParam.cmdInfo.Text
  local bEnable = self.currentCheckBoxValue[Text] or ExtraParam.CheckBoxSaveValue
  UE.USProfilerManagerBlueprintLibrary.SwitchParticleProfilerCollector(not bEnable)
  _SP.Logger.Log(string.format("GMSystem.EnableOverdraw:: EnableOverdraw %s", tostring(not bEnable)))
end

function GMSystem:ProfilerCollector(Param1, ExtraParam)
  if not UE.USProfilerManagerBlueprintLibrary then
    _SP.Logger.LogWarn("GMSystem.EnableStat:: USProfilerManagerBlueprintLibrary is nil, Enable it in the editor's plugin menu.")
    return
  end
  local Text = ExtraParam.cmdInfo.Text
  local bEnable = self.currentCheckBoxValue[Text] or ExtraParam.CheckBoxSaveValue
  UE.USProfilerManagerBlueprintLibrary.SwitchProfilerCollector(not bEnable)
  _SP.Logger.Log(string.format("GMSystem.ProfilerCollector:: ProfilerCollector %s", tostring(not bEnable)))
end

function GMSystem:AddNewLineInLog(Param1, ExtraParam)
  if not UE.USProfilerManagerBlueprintLibrary then
    _SP.Logger.LogWarn("GMSystem.EnableStat:: USProfilerManagerBlueprintLibrary is nil, Enable it in the editor's plugin menu.")
    return
  end
  UE.USProfilerManagerBlueprintLibrary.AddNewLineInLog(Param1[1])
  _SP.Logger.Log("GMSystem.AddNewLineInLog:: AddNewLineInLog")
end

function GMSystem:EnableDebugView(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "r.GameDebugView.GameDebugViewEnable 0")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "r.GameDebugView.GameDebugViewEnable 1")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "r.GameDebugView.GameDebugMode 19")
  end
end

function GMSystem:OpenMaterialTestLevel(Param1, ExtraParam)
  local ModuleType = _SP.CommonDefine.ModuleType
  _SP.ModuleManager.CurrentModule.SubModules.WorldRegionModule:TravelToMap(501001001001)
end

function GMSystem:OpenVFXTestLevel(Param1, ExtraParam)
  local ModuleType = _SP.CommonDefine.ModuleType
  _SP.ModuleManager.CurrentModule.SubModules.WorldRegionModule:TravelToMap(503001001001)
end

function GMSystem:SavePSOCache(Param1, ExtraParam)
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "r.shaderpipelinecache.save")
end

function GMSystem:Tracescreenshot(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = Param2.CheckBoxSaveValue
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "trace.screenshot")
  self.currentCheckBoxValue[Text] = true
end

function GMSystem:ShowDebugCAMERA(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = Param2.CheckBoxSaveValue
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "ShowDebug CAMERA")
  self.currentCheckBoxValue[Text] = true
end

function GMSystem:Element_Disable(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.Element.Disable 0")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.Element.Disable 1")
  end
end

function GMSystem:Element_HideReactionAttachmentEffects(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local bHidden = not self.currentCheckBoxValue[Text] and not Param2.CheckBoxSaveValue
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.Element.HideReactionAttachmentEffects " .. (bHidden and "1" or "0"))
end

function GMSystem:Element_GenerateElementLight(Param1, Param2)
  if "" == Param1[1] or "" == Param1[2] then
    _SP.Logger.LogWarn(string.format("Element_GenerateElementLight:: Please input params."))
    return
  end
  local ElementModule = _SP.ModuleManager.CurrentModule:GetSubModule("Element")
  if nil == ElementModule then
    return
  end
  local ElementManager = ElementModule:GetElementManager()
  if nil ~= ElementManager and nil ~= ElementManager.ElementManager then
    ElementManager.ElementManager:Debug_GenerateElement(tonumber(Param1[1]), tonumber(Param1[2]), 1)
  end
end

function GMSystem:Element_GenerateElementHeavy(Param1, Param2)
  if "" == Param1[1] or "" == Param1[2] then
    _SP.Logger.LogWarn(string.format("Element_GenerateElementHeavy:: Please input params."))
    return
  end
  local ElementModule = _SP.ModuleManager.CurrentModule:GetSubModule("Element")
  if nil == ElementModule then
    return
  end
  local ElementManager = ElementModule:GetElementManager()
  if nil ~= ElementManager and nil ~= ElementManager.ElementManager then
    ElementManager.ElementManager:Debug_GenerateElement(tonumber(Param1[1]), tonumber(Param1[2]), 0)
  end
end

function GMSystem:Element_ShowElementsInfo(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.Element.ShowElementsInfo 0")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.Element.ShowElementsInfo 1")
  end
end

function GMSystem:Element_ShowElements(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.Element.ShowElements 0")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.Element.ShowElements 1")
  end
end

function GMSystem:Element_PrintElementState(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.Element.PrintElementState 0")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.Element.PrintElementState 1")
  end
end

function GMSystem:CommonMove_RootMotionEnabled(Param1, Param2)
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.CommonMove.RootMotionEnabled 1")
end

function GMSystem:CommonMove_RootMotionDisabled(Param1, Param2)
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.CommonMove.RootMotionEnabled 0")
end

function GMSystem:CommonMove_PrintMovementInfo(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.USilverUtility.SetDebuggerInt32("SP.CommonMove.PrintMovementInfo", 0)
  else
    UE.USilverUtility.SetDebuggerInt32("SP.CommonMove.PrintMovementInfo", 1)
  end
end

function GMSystem:CommonMove_PrintMoveFuncInfo(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.USilverUtility.SetDebuggerInt32("SP.CommonMove.PrintMoveFuncInfo", 0)
  else
    UE.USilverUtility.SetDebuggerInt32("SP.CommonMove.PrintMoveFuncInfo", 1)
  end
end

function GMSystem:CommonMove_ShowAimDirection(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.USilverUtility.SetDebuggerInt32("SP.CommonMove.ShowAimDirection", 0)
  else
    UE.USilverUtility.SetDebuggerInt32("SP.CommonMove.ShowAimDirection", 1)
  end
end

function GMSystem:CommonMove_ShowCharacterDirection(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.USilverUtility.SetDebuggerInt32("SP.CommonMove.ShowCharacterDirection", 0)
  else
    UE.USilverUtility.SetDebuggerInt32("SP.CommonMove.ShowCharacterDirection", 1)
  end
end

function GMSystem:CommonMove_ShowCharacterVelocity(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.USilverUtility.SetDebuggerInt32("SP.CommonMove.ShowCharacterVelocity", 0)
  else
    UE.USilverUtility.SetDebuggerInt32("SP.CommonMove.ShowCharacterVelocity", 1)
  end
end

function GMSystem:ConsoleCommand_HorseFlyingCheated(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.HorseFlyingCheated 0")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.HorseFlyingCheated 1")
  end
end

function GMSystem:ConsoleCommand_HorseFlyingCruise(Param1, Param2)
  local RawNum = type(Param1) == "table" and Param1[1] or Param1
  local Num = tonumber(RawNum)
  if nil ~= Num then
    _SP.Logger.LogFormat("GMSystem:ConsoleCommand_HorseFlyingCruise, %d", Num)
    local String = "SP.HorseFlyingCruiseHeight " .. tostring(Num)
    _SP.Logger.LogFormat("GMSystem:ConsoleCommand_HorseFlyingCruise, %s", String)
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.HorseFlyingCheated 2")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), String)
  else
    _SP.Logger.LogFormat("GMSystem:ConsoleCommand_HorseFlyingCruise invalid param, %s", tostring(RawNum))
  end
end

function GMSystem:ConsoleCommand_HorseDefaultForward(Param1, ExtraParam)
  local RCM = _SP.ModuleManager.CurrentModule.SubModules.RaceCharacterManager
  if not RCM then
    return
  end
  local InstanceID = RCM:GetCurrentPlayerCharacterID()
  if not InstanceID or InstanceID <= 0 then
    return
  end
  RCM:SetRaceCharacterAlwaysForward(InstanceID, not ExtraParam.CheckBoxSaveValue)
end

local function GetHorseModuleForGM()
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local HorseModule = CurrentModule and CurrentModule.SubModules and CurrentModule.SubModules.Horse
  if nil == HorseModule or type(HorseModule.ChangeHorseSkin) ~= "function" then
    _SP.Logger.LogWarn("GMSystem:GetHorseModuleForGM Horse module interface is unavailable")
    return nil
  end
  return HorseModule
end

local function ParsePositiveIntegerForGM(RawValue, ParamName, FunctionName)
  local Value = tonumber(RawValue)
  if nil == Value or Value ~= math.floor(Value) or Value <= 0 then
    _SP.Logger.LogWarn("GMSystem:%s %s must be a positive integer, value=%s", FunctionName, ParamName, tostring(RawValue))
    return nil
  end
  return Value
end

function GMSystem:GM_Horse_ChangeSkin(Param1)
  local Params = type(Param1) == "table" and Param1 or {}
  local PawnID = ParsePositiveIntegerForGM(Params[1], "PawnID", "GM_Horse_ChangeSkin")
  local SkinID = ParsePositiveIntegerForGM(Params[2], "CharacterSkinID", "GM_Horse_ChangeSkin")
  local HorseModule = GetHorseModuleForGM()
  if nil == HorseModule then
    return
  end
  local bAccepted = HorseModule:ChangeHorseSkin(PawnID, SkinID)
  _SP.Logger.LogFormat("[Horse][GM] Change PawnID=%s CharacterSkinID=%s accepted=%s", tostring(PawnID), tostring(SkinID), tostring(bAccepted))
end

function GMSystem:GM_Horse_ResetSkin()
  local HorseModule = GetHorseModuleForGM()
  if nil == HorseModule then
    return
  end
  local bAccepted = HorseModule:ChangeHorseSkin(nil, nil)
  _SP.Logger.LogFormat("[Horse][GM] Reset skin accepted=%s", tostring(bAccepted))
end

function GMSystem:SPDebugger_NextDebugTarget(Param1, Param2)
  UE.USPCharacterMovementDebugger.SPDebugger_NextDebugTarget(_SP.GetWorld())
end

function GMSystem:SPDebugger_PreviousDebugTarget(Param1, Param2)
  UE.USPCharacterMovementDebugger.SPDebugger_PreviousDebugTarget(_SP.GetWorld())
end

function GMSystem:SPDebugger_PrintAllCharactersInfo(Param1, Param2)
  UE.USPCharacterMovementDebugger.SPDebugger_PrintAllCharactersInfo(_SP.GetWorld())
end

function GMSystem:ExtraCollision_DebugEnable(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.USilverUtility.SetDebuggerInt32("SP.ExtraCollision.DebugEnableShape", 0)
    UE.USilverUtility.SetDebuggerInt32("SP.ExtraCollision.DebugEnableTransform", 0)
  else
    UE.USilverUtility.SetDebuggerInt32("SP.ExtraCollision.DebugEnableShape", 1)
    UE.USilverUtility.SetDebuggerInt32("SP.ExtraCollision.DebugEnableTransform", 1)
  end
end

function GMSystem:Posture_LandPrediction(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.USilverUtility.SetDebuggerInt32("SP.Posture.DebugLandPrediction", 0)
  else
    UE.USilverUtility.SetDebuggerInt32("SP.Posture.DebugLandPrediction", 1)
  end
end

function GMSystem:Character_TickCheck(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.USilverUtility.SetDebuggerInt32("SP.MoveAct.DebugTickCheck", 0)
    UE.USilverUtility.SetDebuggerInt32("SP.Posture.DebugTickCheck", 0)
    UE.USilverUtility.SetDebuggerInt32("SP.CharacterStates.DebugEnable", 0)
  else
    UE.USilverUtility.SetDebuggerInt32("SP.MoveAct.DebugTickCheck", 1)
    UE.USilverUtility.SetDebuggerInt32("SP.Posture.DebugTickCheck", 1)
    UE.USilverUtility.SetDebuggerInt32("SP.CharacterStates.DebugEnable", 1)
  end
end

function GMSystem:SpecialMove_ShowHookPoint(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.USilverUtility.SetDebuggerInt32("SP.SpecialMove.ShowHookPoint", 0)
    UE.USilverUtility.SetDebuggerInt32("SP.SpecialMove.ShowHookDesiredSpline", 0)
  else
    UE.USilverUtility.SetDebuggerInt32("SP.SpecialMove.ShowHookPoint", 1)
    UE.USilverUtility.SetDebuggerInt32("SP.SpecialMove.ShowHookDesiredSpline", 1)
  end
end

function GMSystem:SpecialMove_ShowSpecialMoveTrackFlyPath(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.USilverUtility.SetDebuggerInt32("SP.SpecialMove.ShowSpecialMoveTrackFlyPath", 0)
    UE.USilverUtility.SetDebuggerInt32("SP.SpecialMove.DebugTrackFlying", 0)
  else
    UE.USilverUtility.SetDebuggerInt32("SP.SpecialMove.ShowSpecialMoveTrackFlyPath", 1)
    UE.USilverUtility.SetDebuggerInt32("SP.SpecialMove.DebugTrackFlying", 1)
  end
end

function GMSystem:SpecialMove_ShowSpecialMoveNarrowPath(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.USilverUtility.SetDebuggerInt32("SP.SpecialMove.DebugNarrowWalk", 0)
    UE.USilverUtility.SetDebuggerInt32("SP.SpecialMove.ShowSpecialMoveNarrowPath", 0)
  else
    UE.USilverUtility.SetDebuggerInt32("SP.SpecialMove.DebugNarrowWalk", 1)
    UE.USilverUtility.SetDebuggerInt32("SP.SpecialMove.ShowSpecialMoveNarrowPath", 1)
  end
end

function GMSystem:SpecialMove_ShowCrouchBox(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.USilverUtility.SetDebuggerInt32("SP.SpecialMove.ShowCrouchBox", 0)
  else
    UE.USilverUtility.SetDebuggerInt32("SP.SpecialMove.ShowCrouchBox", 1)
  end
end

function GMSystem:SpecialMove_ShowRapidAscent(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.USilverUtility.SetDebuggerInt32("SP.SpecialMove.ShowRapidAscent", 0)
  else
    UE.USilverUtility.SetDebuggerInt32("SP.SpecialMove.ShowRapidAscent", 1)
  end
end

function GMSystem:SpecialMove_ShowRapidDescent(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.USilverUtility.SetDebuggerInt32("SP.SpecialMove.ShowRapidDescent", 0)
  else
    UE.USilverUtility.SetDebuggerInt32("SP.SpecialMove.ShowRapidDescent", 1)
  end
end

function GMSystem:SpecialMove_DebugVaulting(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.USilverUtility.SetDebuggerInt32("SP.SpecialMove.DebugVaulting", 0)
  else
    UE.USilverUtility.SetDebuggerInt32("SP.SpecialMove.DebugVaulting", 1)
  end
end

function GMSystem:SpecialMove_DebugMantle(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.USilverUtility.SetDebuggerInt32("SP.SpecialMove.DebugMantle", 0)
  else
    UE.USilverUtility.SetDebuggerInt32("SP.SpecialMove.DebugMantle", 1)
  end
end

function GMSystem:SpecialMove_DebugEnterFall(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.USilverUtility.SetDebuggerInt32("SP.SpecialMove.DebugEnterFall", 0)
  else
    UE.USilverUtility.SetDebuggerInt32("SP.SpecialMove.DebugEnterFall", 1)
  end
end

function GMSystem:SpecialMove_ShowSetupBounds(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.USilverUtility.SetDebuggerInt32("SP.SpecialMove.ShowSetupBounds", 0)
  else
    UE.USilverUtility.SetDebuggerInt32("SP.SpecialMove.ShowSetupBounds", 1)
  end
end

function GMSystem:SpecialMove_StartLoadStreamingData(Param1, Param2)
  if nil == Param1 or nil == Param1[1] then
    _SP.Logger.LogWarn("GMSystem:SpecialMove_StartLoadStreamingData Param1 or Param1[1] is nil")
    return
  end
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.SpecialMove.UpdateStreamingMapID " .. Param1[1])
end

function GMSystem:SpecialMove_EnableJumpUp(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.USilverUtility.SetDebuggerInt32("SP.SpecialMove.EnableJumpUp", 0)
  else
    UE.USilverUtility.SetDebuggerInt32("SP.SpecialMove.EnableJumpUp", 1)
  end
end

function GMSystem:Defense_PrintLogBeHitInfo(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.USilverUtility.SetDebuggerInt32("SP.Defense.PrintLogBeHitInfo", 0)
  else
    UE.USilverUtility.SetDebuggerInt32("SP.Defense.PrintLogBeHitInfo", 1)
  end
end

function GMSystem:DebugSpawnSummoned(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogWarn(string.format("GM::DebugSpawnSummoned:: Please input Summoned ID."))
    return
  end
  UE.USPSummonedSpawner.GM_DebugSpawnSummoned(Param1[1])
end

function GMSystem:Summoned_ShowSummoned(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.Summoned.ShowSummoned 0")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.Summoned.ShowSummoned 1")
  end
end

function GMSystem:Summoned_ShowSummonedPool(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.Summoned.DebugPool 0")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.Summoned.DebugPool 1")
  end
end

function GMSystem:Summoned_ShowAttackShape(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.Summoned.ShowAttackShape 0")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.Summoned.ShowAttackShape 1")
  end
end

function GMSystem:Summoned_ShowImpactShape(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.Summoned.ShowImpactShape 0")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.Summoned.ShowImpactShape 1")
  end
end

function GMSystem:Summoned_HideGravityAffixTraps(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local bHidden = not self.currentCheckBoxValue[Text] and not Param2.CheckBoxSaveValue
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.Summoned.HideGravityAffixTraps " .. (bHidden and "1" or "0"))
end

function GMSystem:Summoned_ShowBuffShape(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.Summoned.ShowBuffShape 0")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.Summoned.ShowBuffShape 1")
  end
end

function GMSystem:Summoned_ReloadSummon(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogWarn(string.format("GM::Summoned_ReloadSummon:: Please input Summoned ID."))
    return
  end
  UE.USPSummonedSpawner.GM_ReloadSummon(Param1[1])
end

function GMSystem:DebugSpawnSummonedByCount(Param1, Param2)
  if "" == Param1[1] or "" == Param1[2] then
    _SP.Logger.LogWarn(string.format("GM::DebugSpawnSummoned:: Please input Summoned ID."))
    return
  end
  UE.USPSummonedSpawner.GM_DebugSpawnSummonedByCount(tonumber(Param1[1]), tonumber(Param1[2]))
end

function GMSystem:Summoned_ShowImpactShape(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
end

function GMSystem:DebugSetIgnoreSummonedLimit(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = not self.currentCheckBoxValue[Text] and not Param2.CheckBoxSaveValue
  UE.USPSummonedSpawner.GM_SetIgnoreSummonedLimit(CurrentValue)
end

function GMSystem:SilverCreature_EnterBattle(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input Silver Creature Summoned Index."))
    return
  end
  local SplitArray = _SP.SPUtil.split(Param1[1], ",", false)
  local Slot = tonumber(SplitArray[1])
  _SP.ModuleManager.CurrentModule.SubModules.SilverCreatureSystem.SubSystems.SCData:SetSilverCreatureInBattleBySlot(Slot)
end

function GMSystem:SilverCreature_LeaveBattle(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input Silver Creature Summoned Index."))
    return
  end
  local SplitArray = _SP.SPUtil.split(Param1[1], ",", false)
  local Slot = tonumber(SplitArray[1])
  _SP.ModuleManager.CurrentModule.SubModules.SilverCreatureSystem.SubSystems.SCData:SetSilverCreatureLeaveBattleBySlot(Slot)
end

function GMSystem:SilverCreature_AddSCS(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input Silver Creature Summoned Index."))
    return
  end
  local SplitArray = _SP.SPUtil.split(Param1[1], ",", false)
  local Slot = tonumber(SplitArray[1])
  local SCSID = tonumber(SplitArray[2])
  local Quality = tonumber(SplitArray[3])
  local Level = tonumber(SplitArray[4])
  _SP.ModuleManager.CurrentModule.SubModules.SilverCreatureSystem.SubSystems.SCSSystem:AddSPSilverCreatureSummoned(Slot, SCSID, Quality, Level)
end

function GMSystem:SilverCreature_FullFillSCS(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input Silver Creature Summoned Index."))
    return
  end
  local SplitArray = _SP.SPUtil.split(Param1[1], ",", false)
  local SCSID = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.SilverCreatureSystem.SubSystems.SCSSystem:AddSPSilverCreatureSummoned(1, SCSID, 1, 1)
  _SP.ModuleManager.CurrentModule.SubModules.SilverCreatureSystem.SubSystems.SCSSystem:AddSPSilverCreatureSummoned(2, SCSID, 1, 1)
  _SP.ModuleManager.CurrentModule.SubModules.SilverCreatureSystem.SubSystems.SCSSystem:AddSPSilverCreatureSummoned(3, SCSID, 1, 1)
  _SP.ModuleManager.CurrentModule.SubModules.SilverCreatureSystem.SubSystems.SCSSystem:AddSPSilverCreatureSummoned(4, SCSID, 1, 1)
  _SP.ModuleManager.CurrentModule.SubModules.SilverCreatureSystem.SubSystems.SCSSystem:AddSPSilverCreatureSummoned(5, SCSID, 1, 1)
  _SP.ModuleManager.CurrentModule.SubModules.SilverCreatureSystem.SubSystems.SCSSystem:AddSPSilverCreatureSummoned(6, SCSID, 1, 1)
end

function GMSystem:SilverCreature_RemoveSCS(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input Silver Creature Summoned Index."))
    return
  end
  local SplitArray = _SP.SPUtil.split(Param1[1], ",", false)
  local Slot = tonumber(SplitArray[1])
  _SP.ModuleManager.CurrentModule.SubModules.SilverCreatureSystem.SubSystems.SCSSystem:RemoveSPSilverCreatureSummoned(Slot)
end

function GMSystem:SilverCreature_RemoveAllSCS(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.SilverCreatureSystem.SubSystems.SCSSystem:RemoveSPSilverCreatureSummoned(1)
  _SP.ModuleManager.CurrentModule.SubModules.SilverCreatureSystem.SubSystems.SCSSystem:RemoveSPSilverCreatureSummoned(2)
  _SP.ModuleManager.CurrentModule.SubModules.SilverCreatureSystem.SubSystems.SCSSystem:RemoveSPSilverCreatureSummoned(3)
  _SP.ModuleManager.CurrentModule.SubModules.SilverCreatureSystem.SubSystems.SCSSystem:RemoveSPSilverCreatureSummoned(4)
  _SP.ModuleManager.CurrentModule.SubModules.SilverCreatureSystem.SubSystems.SCSSystem:RemoveSPSilverCreatureSummoned(5)
  _SP.ModuleManager.CurrentModule.SubModules.SilverCreatureSystem.SubSystems.SCSSystem:RemoveSPSilverCreatureSummoned(6)
end

function GMSystem:SilverCreature_UnitTest_FullFillSCS(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input Silver Creature Summoned Index."))
    return
  end
  _SP.ModuleManager.CurrentModule.SubModules.SilverCreatureSystem.SubSystems.SCSSystem:SetMaxCreatureNum(6)
  local SCSID = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.SCUnitTest.SubSystems.SCUintTest:AddSCS(1, SCSID, 1, 1, 6)
  _SP.ModuleManager.CurrentModule.SubModules.SCUnitTest.SubSystems.SCUintTest:AddSCS(2, SCSID, 1, 1, 6)
  _SP.ModuleManager.CurrentModule.SubModules.SCUnitTest.SubSystems.SCUintTest:AddSCS(3, SCSID, 1, 1, 6)
  _SP.ModuleManager.CurrentModule.SubModules.SCUnitTest.SubSystems.SCUintTest:AddSCS(4, SCSID, 1, 1, 6)
  _SP.ModuleManager.CurrentModule.SubModules.SCUnitTest.SubSystems.SCUintTest:AddSCS(5, SCSID, 1, 1, 6)
  _SP.ModuleManager.CurrentModule.SubModules.SCUnitTest.SubSystems.SCUintTest:AddSCS(6, SCSID, 1, 1, 6)
end

function GMSystem:SilverCreature_UnitTest_RemoveAllSCS(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.SCUnitTest.SubSystems.SCUintTest:RemoveSCS(1)
  _SP.ModuleManager.CurrentModule.SubModules.SCUnitTest.SubSystems.SCUintTest:RemoveSCS(2)
  _SP.ModuleManager.CurrentModule.SubModules.SCUnitTest.SubSystems.SCUintTest:RemoveSCS(3)
  _SP.ModuleManager.CurrentModule.SubModules.SCUnitTest.SubSystems.SCUintTest:RemoveSCS(4)
  _SP.ModuleManager.CurrentModule.SubModules.SCUnitTest.SubSystems.SCUintTest:RemoveSCS(5)
  _SP.ModuleManager.CurrentModule.SubModules.SCUnitTest.SubSystems.SCUintTest:RemoveSCS(6)
end

function GMSystem:SilverCreature_GetSCAttributeDesc(Param1, Param2)
  local Trans = tonumber(Param1[1])
  local ID = tonumber(Param1[2])
  local SCSubModule = _SP.ModuleManager.CurrentModule:GetSubModule("SilverCreatureSystem")
  local AttributeDesc = _SP.ModuleManager.CurrentModule.SubModules.SilverCreatureSystem.SubSystems.SCData:GetSCDataAttributeDesc(Trans, ID)
end

function GMSystem:SilverCreature_UnitTest_AddSCS(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input Silver Creature Summoned Index."))
    return
  end
  _SP.ModuleManager.CurrentModule.SubModules.SilverCreatureSystem.SubSystems.SCSSystem:SetMaxCreatureNum(6)
  local SplitArray = _SP.SPUtil.split(Param1[1], ",", false)
  local Slot = tonumber(SplitArray[1])
  local SCSID = tonumber(SplitArray[2])
  local Quality = tonumber(SplitArray[3]) or 1
  local Level = tonumber(SplitArray[4]) or 1
  _SP.ModuleManager.CurrentModule.SubModules.SCUnitTest.SubSystems.SCUintTest:AddSCS(Slot, SCSID, Quality, Level)
end

function GMSystem:SilverCreature_UnitTest_RemoveSCS(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input Silver Creature Summoned Index."))
    return
  end
  local SplitArray = _SP.SPUtil.split(Param1[1], ",", false)
  local Slot = tonumber(SplitArray[1])
  _SP.ModuleManager.CurrentModule.SubModules.SCUnitTest.SubSystems.SCUintTest:RemoveSCS(Slot)
end

function GMSystem:GM_SilverCreature_DebugDrawSplineMovePath(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.SilverCreature.DrawSplineMovePath 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.SilverCreature.DrawSplineMovePath 1", nil)
  end
end

function GMSystem:GM_SilverCreature_UnitTest_DebugSCSInfo(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.SilverCreature.DrawInFightState 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.SilverCreature.DrawInFightState 1", nil)
  end
end

function GMSystem:GM_SilverCreature_UnitTest_DebugDisableAffix(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.SilverCreature.DisableAffix 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.SilverCreature.DisableAffix 1", nil)
  end
end

function GMSystem:GM_SilverCreature_UnitTest_DebugBirthLocations(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.SilverCreature.DrawBirthLocations 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.SilverCreature.DrawBirthLocations 1", nil)
  end
end

function GMSystem:SilverCreature_PrintAll(Param1, Param2)
  local SCSubModule = _SP.ModuleManager.CurrentModule:GetSubModule("SilverCreatureSystem")
  if SCSubModule then
    local SCList = SCSubModule:GetOwnedSilverCreatureList()
    _SP.Logger.Log(string.format("GMSystem.SilverCreature_PrintAll:SCS Count: %d", #SCList))
    for i, v in ipairs(SCList) do
      _SP.Logger.Log(string.format("SCS[%d]: bind_id: %d, SCID: %d, level: %d, quality: %d", i, v.bind_id, v.ID, v.level, v.quality))
    end
  else
    _SP.Logger.LogWarn("GMSystem\239\188\154SilverCreature_PrintAll, SilverCreatureSystem is nil")
  end
end

function GMSystem:SilverCreature_ReleaseSCS(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input Silver Creature Summoned Index."))
    return
  end
  local Slot = tonumber(Param1[1])
  local SCSubModule = _SP.ModuleManager.CurrentModule:GetSubModule("SilverCreatureSystem")
  if SCSubModule then
    local SCList = SCSubModule:GetOwnedSilverCreatureList()
    if SCList[Slot] then
      SCSubModule:ReleaseSilverCreature(SCList[Slot].bind_id)
    else
      _SP.Logger.LogWarn(string.format("GMSystem.SilverCreature_ReleaseSCS\239\188\154Slot %d has no SilverCreature", Slot))
    end
  else
    _SP.Logger.LogWarn("GMSystem\239\188\154SilverCreature_ReleaseSCS, SilverCreatureSystem is nil")
  end
end

function GMSystem:SilverCreature_CombineSCS(Param1, Param2)
  if "" == Param1[1] or "" == Param1[2] then
    _SP.Logger.LogError(string.format("Please input Silver Creature Summoned Index."))
    return
  end
  local Slot1 = tonumber(Param1[1])
  local Slot2 = tonumber(Param1[2])
  local SCSubModule = _SP.ModuleManager.CurrentModule:GetSubModule("SilverCreatureSystem")
  if SCSubModule then
    local SCList = SCSubModule:GetOwnedSilverCreatureList()
    if SCList[Slot1] and SCList[Slot2] then
      SCSubModule:CombineSilverCreature(SCList[Slot1].bind_id, SCList[Slot2].bind_id)
    else
      _SP.Logger.LogWarn(string.format("GMSystem.SilverCreature_CombineSCS\239\188\154Slot %d or %d has no SilverCreature", Slot1, Slot2))
    end
  else
    _SP.Logger.LogWarn("GMSystem\239\188\154SilverCreature_CombineSCS, SilverCreatureSystem is nil")
  end
end

function GMSystem:SilverCreature_ReleaseAllSCS(Param1, Param2)
  local SCSubModule = _SP.ModuleManager.CurrentModule:GetSubModule("SilverCreatureSystem")
  if SCSubModule then
    local SCList = SCSubModule:GetOwnedSilverCreatureList()
    local ReleaseList = {}
    for i, v in ipairs(SCList) do
      table.insert(ReleaseList, v.bind_id)
    end
    SCSubModule:ReleaseSilverCreature(ReleaseList)
    _SP.Logger.Log("GMSystem\239\188\154SilverCreature_ReleaseAllSCS, Release all SilverCreature")
  else
    _SP.Logger.LogWarn("GMSystem\239\188\154SilverCreature_ReleaseAllSCS, SilverCreatureSystem is nil")
  end
end

function GMSystem:SilverCreature_Insititute_LevelUp_Fake(Param1, Param2)
  local level = tonumber(Param1[1]) or 1
  local exp = tonumber(Param1[2]) or 0
  local dummyRes = {
    result = 0,
    silver_creature_info_list = {
      {
        silver_creature_id = 1,
        uniq_id = 0,
        level = 2
      }
    },
    in_battle_uniq_id = 0,
    institute_info = {
      level = level,
      exp = exp,
      claimed_level = level
    }
  }
  local SCSubModule = _SP.ModuleManager.CurrentModule:GetSubModule("SilverCreatureSystem")
  local SCData = SCSubModule.SubSystems.SCData
  SCData:OnReceiveSCList(dummyRes)
end

function GMSystem:SilverCreature_OpenCompendiumUI(Param1)
end

function GMSystem:SilverCreature_SetSCSDefaultAttackSkillID(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input Silver Creature Summoned Index."))
    return
  end
  local SplitArray = _SP.SPUtil.split(Param1[1], ",", false)
  local Slot = tonumber(SplitArray[1])
  local AttackSkillID = tonumber(SplitArray[2])
  local SCSubModule = _SP.ModuleManager.CurrentModule:GetSubModule("SilverCreatureSystem")
  if SCSubModule then
    SCSubModule:SetDefaultAttackSkillID(Slot, AttackSkillID)
    _SP.Logger.Log("GMSystem\239\188\154SilverCreature_SetSCSDefaultAttackSkillID, Release all SilverCreature")
  else
    _SP.Logger.LogWarn("GMSystem\239\188\154SilverCreature_SetSCSDefaultAttackSkillID, SilverCreatureSystem is nil")
  end
end

function GMSystem:GM_UIAction_HideAllWidget(...)
  local Widget = _SP.UIManager:GetMainWidget()
  local widgetnameTbl = {
    CanvasPanel_LayerDebug = 0,
    Image_TopMovieShow = 0,
    CanvasPanel_LayerInScene = 0,
    CanvasPanel_LayerLow = 0,
    CanvasPanel_LayerDefault = 0,
    CanvasPanel_LayerHigh = 0,
    CanvasPanel_LayerLoading = 0,
    CanvasPanel_LayerDialogue = 0,
    CanvasPanel_LayerTop = 0,
    Image_BottomMovieShow = 0,
    Image_BlackBroad = 0
  }
  for k, v in pairs(widgetnameTbl) do
    if 0 == v then
      Widget[k]:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      Widget[k]:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
end

function GMSystem:GM_UIAction_ShowAllWidget(...)
  local Widget = _SP.UIManager:GetMainWidget()
  local widgetnameTbl = {
    CanvasPanel_LayerDebug = 1,
    Image_TopMovieShow = 1,
    CanvasPanel_LayerInScene = 1,
    CanvasPanel_LayerLow = 1,
    CanvasPanel_LayerDefault = 1,
    CanvasPanel_LayerHigh = 1,
    CanvasPanel_LayerLoading = 1,
    CanvasPanel_LayerDialogue = 1,
    CanvasPanel_LayerTop = 1,
    Image_BottomMovieShow = 1,
    Image_BlackBroad = 1
  }
  for k, v in pairs(widgetnameTbl) do
    if 0 == v then
      Widget[k]:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      Widget[k]:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
end

function GMSystem:GM_AI_ShowHUDDebug(Param1, Param2)
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "ShowDebug", nil)
end

function GMSystem:GM_AIDebug_StartAI(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  local NPCDebugSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPNPCDebugSystem.StaticClass())
  if nil == NPCDebugSystem then
    _SP.Logger.LogWarn("GMSystem:GM_AIDebug_StartAI NPCDebugSystem is nil")
    return
  end
  NPCDebugSystem:SetStartGroupAI(not CurrentValue)
end

function GMSystem:GM_AIDebug_ShowWorldGrid(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowWorldGrid 0", nil)
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowWorldGridNew 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowWorldGrid 1", nil)
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowWorldGridNew 1", nil)
  end
end

function GMSystem:GM_AIDebug_ShowGroupAIInfo(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowHUD 0", nil)
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowGroupAIInfo 0", nil)
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowGroupAIPositioningInfo 0", nil)
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowGroupAITokenInfo 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowHUD 1", nil)
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowGroupAIInfo 1", nil)
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowGroupAIPositioningInfo 1", nil)
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowGroupAITokenInfo 1", nil)
  end
end

function GMSystem:GM_AIDebug_ShowShowRingSector(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowRingSector 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowRingSector 1", nil)
  end
end

function GMSystem:GM_AIDebug_ShowPosition_New(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowHUD 0", nil)
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowGroupAIPositioningInfo_New 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowHUD 1", nil)
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowGroupAIPositioningInfo_New 1", nil)
  end
end

function GMSystem:GM_AIDebug_ShowGroupAIInfo_New(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowHUD 0", nil)
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowGroupAITokenInfoNew 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowHUD 1", nil)
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowGroupAITokenInfoNew 1", nil)
  end
end

function GMSystem:GM_AIDebug_ShowCrescentAreaMelee(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowCrescentAreaMelee 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowCrescentAreaMelee 1", nil)
  end
end

function GMSystem:GM_AIDebug_ShowCrescentAreaShooter(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowCrescentAreaShooter 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowCrescentAreaShooter 1", nil)
  end
end

function GMSystem:GM_AIDebug_ShowTransferArea(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowTransferCrescent 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowTransferCrescent 1", nil)
  end
end

function GMSystem:GM_AIDebug_ShowCrescentAreaRanger(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowCrescentAreaRanger 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowCrescentAreaRanger 1", nil)
  end
end

function GMSystem:GM_AIDebug_ShowTargetDirection(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowTargetDirection 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowTargetDirection 1", nil)
  end
end

function GMSystem:GM_AIDebug_ShowFocusTargetDirection(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowFocusTargetDirection 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowFocusTargetDirection 1", nil)
  end
end

function GMSystem:GM_AIDebug_ShowMoveDirection(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowMoveDirection 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowMoveDirection 1", nil)
  end
end

function GMSystem:GM_AIDebug_ShowPath(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowPath 0", nil)
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowDesiredLocation 0", nil)
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowDesiredLocation_New 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowPath 1", nil)
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowDesiredLocation 1", nil)
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowDesiredLocation_New 1", nil)
  end
end

function GMSystem:GM_AIDebug_ShowObstacleCheck(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowObstacleCheck 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowObstacleCheck 1", nil)
  end
end

function GMSystem:GM_AIDebug_ShowSkill(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowHUD 0", nil)
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowSkill 0", nil)
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowCommonSkill 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowHUD 1", nil)
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowSkill 1", nil)
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowCommonSkill 1", nil)
  end
end

function GMSystem:GM_AIDebug_ShowMonsterID(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  local TempSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleMonsterSystem.StaticClass())
  if nil ~= TempSystem then
    if CurrentValue then
      TempSystem:SetShowMonsterDebugID(false)
    else
      TempSystem:SetShowMonsterDebugID(true)
    end
  end
end

function GMSystem:GM_AIDebug_FindPath(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input Start Location"))
    return
  end
  if "" == Param1[2] then
    _SP.Logger.LogError(string.format("Please input Dest Location"))
    return
  end
  local StartArray = _SP.SPUtil.split(Param1[1], ",", false)
  local DestArray = _SP.SPUtil.split(Param1[2], ",", false)
  local StableGridSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPStableGridSystem.StaticClass())
  if nil == StableGridSystem then
    _SP.Logger.LogError(string.format("StableGridSystem is nil"))
  end
  if 3 == #StartArray and 3 == #DestArray then
    StableGridSystem:Debug_FindPath(UE.FVector(StartArray[1], StartArray[2], StartArray[3]), UE.FVector(DestArray[1], DestArray[2], DestArray[3]))
  end
end

function GMSystem:GM_AIDebug_DisableActorPool(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.DisableActorPool 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.DisableActorPool 1", nil)
  end
end

function GMSystem:GM_AIDebug_DisableSpawnInTick(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.DisableSpawnInTick 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.DisableSpawnInTick 1", nil)
  end
end

function GMSystem:GM_AIDebug_ShowWave(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowHUD 0", nil)
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowWave 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowHUD 1", nil)
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowWave 1", nil)
  end
end

function GMSystem:GM_AIDebug_ShowDeathInfo(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowDeath 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowDeath 1", nil)
  end
end

function GMSystem:GM_AIDebug_ScreenPrintAISkillLog(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "p.ShowAISkillLogToScreen 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "p.ShowAISkillLogToScreen 1", nil)
  end
end

function GMSystem:GM_AIDebug_PrintAISkillLog(Param1, Param2)
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "p.PrintAISkillLog 1", nil)
end

function GMSystem:GM_AIDebug_PrintAINodeLog(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "p.PrintAINodeLog 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "p.PrintAINodeLog 1", nil)
  end
end

function GMSystem:GM_AIDebug_AILogFastPrint(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "p.AILogFastPrint 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "p.AILogFastPrint 1", nil)
  end
end

function GMSystem:GM_AIDebug_AITimerLogPrint(Param1, Param2)
  self:InputMonsterUID(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "p.AITimerLogPrint 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "p.AITimerLogPrint 1", nil)
  end
end

function GMSystem:GM_AIDebug_AICounterLogPrint(Param1, Param2)
  self:InputMonsterUID(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "p.AICounterLogPrint 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "p.AICounterLogPrint 1", nil)
  end
end

function GMSystem:GM_AIDebug_AIRandomSelectorLogPrint(Param1, Param2)
  self:InputMonsterUID(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "p.AIRandomSelectorLogPrint 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "p.AIRandomSelectorLogPrint 1", nil)
  end
end

function GMSystem:GM_AIDebug_PrintMonsterTurnSpeed(Param1, Param2)
  local BattleMonsterSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleMonsterSystem.StaticClass())
  if nil ~= BattleMonsterSystem then
    local Text = Param2.cmdInfo.Text
    local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
    if CurrentValue then
      BattleMonsterSystem:GMDebug_PrintMonsterTurnSpeed(false)
    else
      BattleMonsterSystem:GMDebug_PrintMonsterTurnSpeed(true)
    end
  end
end

function GMSystem:GM_AIDebug_ShowSummonCheckArea(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowSummonCheckArea 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowSummonCheckArea 1", nil)
  end
end

function GMSystem:GM_AIDebug_ShowAimDeadzone(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowAimDeadzone 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.ShowAimDeadzone 1", nil)
  end
end

function GMSystem:GM_AIDebug_OpenAITreeAsset(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input MonsterUID!"))
    return
  end
  if _SP.IsEditor then
    local MonsterUID = tonumber(Param1[1])
    UE.UAIEditorFunctionUtils.OpenAIAssetEditor_CPP(_SP.GetWorld(), MonsterUID)
  end
end

function GMSystem:GM_Setting_GetValue(Param1, Param2)
  local SettingID = tonumber(Param1[1])
  local Value = _SP.GameSettingSystem:GetSettingValue(SettingID)
  _SP.Logger.LogFormat("GMSystem:GM_Setting_GetValue, SettingID: %d, Value: %s", SettingID, tostring(Value))
end

function GMSystem:GM_Setting_SetValue(Param1, Param2)
  local SettingID = tonumber(Param1[1])
  local Value = Param1[2]
  local Type = _SP.GameSettingSystem:GetSettingType(SettingID)
  if Type == _SP.DataManager.DataEnumTypeConfig.ESettingType.Discrete then
    _SP.GameSettingSystem:SetSettingValue(SettingID, math.tointeger(Value))
  elseif Type == _SP.DataManager.DataEnumTypeConfig.ESettingType.Float then
    _SP.GameSettingSystem:SetSettingValue(SettingID, tonumber(Value))
  elseif Type == _SP.DataManager.DataEnumTypeConfig.ESettingType.InputKey then
    _SP.GameSettingSystem:SetSettingValue(SettingID, tostring(Value))
  end
end

function GMSystem:GM_Setting_SaveValue(Param1, Param2)
  _SP.GameSettingSystem:SaveSetting()
end

function GMSystem:GM_Setting_RevertChange(Param1, Param2)
  local SettingID = tonumber(Param1[1])
  _SP.GameSettingSystem:RevertChange(SettingID)
end

function GMSystem:GM_Setting_RevertAllChanges(Param1, Param2)
  _SP.GameSettingSystem:RevertAllChanges()
end

function GMSystem:GM_Setting_ResetToDefault(Param1, Param2)
  local SettingID = tonumber(Param1[1])
  local SettingIDArray = _SP.BaseType.TArray:new()
  SettingIDArray:Add(SettingID)
  _SP.GameSettingSystem:ResetToDefault(SettingIDArray)
end

function GMSystem:GM_Setting_ResetAllToDefault(Param1, Param2)
  _SP.GameSettingSystem:ResetAllToDefault()
end

function GMSystem:GM_Setting_PrintAllModifiedSettings()
  local AllLocalSetting = _SP.GameSettingSystem:GetAllLocalSettingConst()
  local AllServerSetting = _SP.GameSettingSystem:GetAllServerSettingConst()
  _SP.Logger.LogFormat([[
GMSystem:GM_Setting_PrintAllModifiedSettings
AllLocalSetting: %s
AllServerSetting: %s]], _SP.TableToString(AllLocalSetting), _SP.TableToString(AllServerSetting))
end

function GMSystem:GM_Setting_PrintAllSettings()
  local SettingConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SettingConfig)
  local Settings = {}
  for SettingID, _ in pairs(SettingConfig) do
    Settings[SettingID] = _SP.GameSettingSystem:GetSettingInfo(SettingID)
  end
  _SP.Logger.LogFormat([[
GMSystem:GM_Setting_PrintAllSettings
Settings: %s]], _SP.TableToString(Settings))
end

function GMSystem:GM_Setting_GetCustomValue(Param1, Param2)
  local SettingID = tonumber(Param1[1])
  local Value = _SP.GameSettingSystem:GetCustomSetting(SettingID)
  _SP.Logger.LogFormat("GMSystem:GM_Setting_GetCustomValue, SettingID: %d, Value: %s", SettingID, tostring(Value))
end

function GMSystem:GM_Setting_SetCustomValue(Param1, Param2, Param3)
  local SettingID = tonumber(Param1[1])
  local Type = tonumber(Param1[2])
  local Value = Param1[3]
  _SP.GameSettingSystem:SetCustomSetting(SettingID, Type, Value)
  _SP.GameSettingSystem:SaveCustomCommonSetting()
end

function GMSystem:GM_Setting_PrintAllCustomValue(Param1, Param2)
  local AllCustomSetting = _SP.GameSettingSystem:GetAllCustomUserSettingConst()
  _SP.Logger.LogFormat([[
GMSystem:GM_Setting_PrintAllCustomValue
CustomSetting: %s]], _SP.TableToString(AllCustomSetting))
  AllCustomSetting = _SP.GameSettingSystem:GetAllCustomCommonSettingConst()
  _SP.Logger.LogFormat([[
GMSystem:GM_Setting_PrintAllCustomValue
CustomCommonSetting: %s]], _SP.TableToString(AllCustomSetting))
end

function GMSystem:GM_Setting_GetCustomValueCacheOnly(Param1, Param2)
  local SettingID = tonumber(Param1[1])
  local Value = _SP.GameSettingSystem:GetCustomSettingCacheOnly(SettingID)
  _SP.Logger.LogFormat("GMSystem:GM_Setting_GetCustomValueCacheOnly, SettingID: %d, Value: %s", SettingID, tostring(Value))
end

function GMSystem:GM_Setting_SetCustomValueCacheOnly(Param1, Param2)
  local SettingID = tonumber(Param1[1])
  local Value = Param1[2]
  _SP.GameSettingSystem:SetCustomSettingCacheOnly(SettingID, Value)
end

function GMSystem:GM_Setting_PrintAllCustomValueCacheOnly(Param1, Param2)
  local AllCustomSettingCacheOnly = _SP.GameSettingSystem:GetAllCustomSettingCacheOnlyConst()
  _SP.Logger.LogFormat([[
GMSystem:GM_Setting_PrintAllCustomValueCacheOnly
CustomSettingCacheOnly: %s]], _SP.TableToString(AllCustomSettingCacheOnly))
end

function GMSystem:GM_DynamicScale_SetLevel(Param1, Param2)
  local ScaleLevel = tonumber(Param1[1])
  _SP.DynamicScaleSystem:SetDebugScaleLevel(ScaleLevel)
end

function GMSystem:SetLanguageTypeToID(Param1, Param2)
  _SP.MultiLanguageManager:SetLanguageTypeToID()
end

function GMSystem:DisableGraphicsSetting(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    _SP.GraphicsSettingSystem.DisableSetting = false
  else
    _SP.GraphicsSettingSystem.DisableSetting = true
  end
end

function GMSystem:SetGraphicsQualityLevel(Param1, Param2)
  local custom_level = tonumber(Param1[1])
  if custom_level then
    _SP.GraphicsSettingSystem:ProcessTextureQuality(custom_level)
  end
end

function GMSystem:SetOperationSensitivity(Param1, Param2)
  local FParam1 = tonumber(Param1[1])
  local FParam2 = tonumber(Param1[2])
  _SP.ModuleManager.CurrentModule.SubModules.FocusSubModule:GetOtherSubModule("FocusSubModule"):SetOperationSensitivity(FParam1, FParam2)
end

function GMSystem:GM_Lua_StopDebug()
  _SP.GDevSetting:StopDebug()
end

function GMSystem:GM_Lua_LocalDebug()
  _SP.GDevSetting:SwitchDebugHost(nil, nil)
end

function GMSystem:GM_Lua_RemoteDebug(Param1, Param2)
  local DebugHost = tostring(Param1[1])
  local DebugPort = tonumber(Param1[2])
  _SP.GDevSetting:SwitchDebugHost(DebugHost, DebugPort)
end

function GMSystem:EnablePerfSight(Param1, ExtraParam)
  if not _SP.PerfSightSystem then
    _SP.Logger.Log("GMSystem.PerfSightSystem is nil, Cann't set enable/disable for this.")
    return
  end
  if _SP.IsEditor then
    _SP.Logger.Log("GMSystem.PerfSightSystem is not support for Editor mode.")
    return
  end
  local Text = ExtraParam.cmdInfo.Text
  local bEnable = self.currentCheckBoxValue[Text] or ExtraParam.CheckBoxSaveValue
  _SP.PerfSightSystem:SetEnable(not bEnable)
  _SP.Logger.LogFormat("GMSystem.EnablePerfSight:SetEnable %s", tostring(not bEnable))
end

function GMSystem:GM_Setting_PrintAllOptions()
  local AllSettingOptions = _SP.GameSettingSystem:GetAllSettingOptions()
  _SP.Logger.LogFormat("GMSystem:GM_PrintAllSettings, AllSettingOptions: %s", _SP.TableToString(AllSettingOptions))
end

function GMSystem:ForceSpecialEnterBattle(Param1, Param2)
  local NPCEnterBattleSubModule = _SP.ModuleManager.CurrentModule:GetSubModule("NPCEnterBattle")
  if NPCEnterBattleSubModule then
    NPCEnterBattleSubModule:SetForceBigPassive(true)
  end
end

function GMSystem:ForceNormalEnterBattle(Param1, Param2)
  local NPCEnterBattleSubModule = _SP.ModuleManager.CurrentModule:GetSubModule("NPCEnterBattle")
  if NPCEnterBattleSubModule then
    NPCEnterBattleSubModule:SetForceLittlePassive(true)
  end
end

function GMSystem:ToggleExposePositionDebugViz(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  local NPCEnterBattleSubModule = _SP.ModuleManager.CurrentModule:GetSubModule("NPCEnterBattle")
  if not NPCEnterBattleSubModule then
    _SP.Logger.LogWarn("ToggleExposePositionDebugViz: NPCEnterBattle SubModule is nil")
    return
  end
  local Result = NPCEnterBattleSubModule:GM_ToggleDebugVisualize()
  if Result ~= not CurrentValue then
    NPCEnterBattleSubModule:GM_ToggleDebugVisualize()
  end
end

function GMSystem:ForceSetEnterBattleConfigID(Param1, Param2)
  local ConfigID = tonumber(Param1[1])
  local NPCEnterBattleSubModule = _SP.ModuleManager.CurrentModule:GetSubModule("NPCEnterBattle")
  if NPCEnterBattleSubModule then
    NPCEnterBattleSubModule:SetForceEnterBattleConfigID_GM(ConfigID)
  end
end

function GMSystem:DirectNormalEnterBattle(Param1, Param2)
  local NPCEnterBattleSubModule = _SP.ModuleManager.CurrentModule:GetSubModule("NPCEnterBattle")
  if NPCEnterBattleSubModule then
    NPCEnterBattleSubModule:DirectNormalEnterBattle()
  end
end

function GMSystem:DirectSpecialEnterBattle(Param1, Param2)
  local NPCEnterBattleSubModule = _SP.ModuleManager.CurrentModule:GetSubModule("NPCEnterBattle")
  if NPCEnterBattleSubModule then
    NPCEnterBattleSubModule:DirectSpecialEnterBattle()
  end
end

function GMSystem:DirectSpecialExitBattle(Param1, Param2)
  local NPCEnterBattleSubModule = _SP.ModuleManager.CurrentModule:GetSubModule("NPCEnterBattle")
  if NPCEnterBattleSubModule then
    NPCEnterBattleSubModule:DirectSpecialExitBattle()
  end
end

function GMSystem:DirectNormalExitBattle(Param1, Param2)
  local NPCEnterBattleSubModule = _SP.ModuleManager.CurrentModule:GetSubModule("NPCEnterBattle")
  if NPCEnterBattleSubModule then
    NPCEnterBattleSubModule:DirectNormalExitBattle()
  end
end

function GMSystem:GM_ForceExitBattle(Param1, Param2)
  local NPCEnterBattleSubModule = _SP.ModuleManager.CurrentModule:GetSubModule("NPCEnterBattle")
  if NPCEnterBattleSubModule then
    NPCEnterBattleSubModule:ForceExitBattle("GM_ForceExitBattle")
  end
end

function GMSystem:GM_SetBlockRandomEncounter(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  local WEE = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
  if not WEE then
    _SP.Logger.LogWarn("GM_SetBlockRandomEncounter: WorldEnemyEncounter SubModule is nil")
    return
  end
  local Result = WEE:GM_TogglePatrolEncounterAvailable()
  if Result ~= not CurrentValue then
    WEE:GM_TogglePatrolEncounterAvailable()
  end
end

function GMSystem:GM_SetDefeatRebornNoTravel(Param1, Param2)
  local WEE = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
  if not WEE then
    _SP.Logger.LogWarn("GM_SetDefeatRebornNoTravel: WorldEnemyEncounter SubModule is nil")
    return
  end
  WEE:GM_SetDefeatRebornNoTravel(Param2.CheckBoxSaveValue ~= true)
end

function GMSystem:GM_StartFightGuide(Param1, Param2)
  local GuideID = tonumber(Param1[1])
  local BattleGuideModule = _SP.ModuleManager.CurrentModule.SubModules.FightGuide
  BattleGuideModule:StartGuide(GuideID)
end

function GMSystem:GM_StopFightGuideWithUIGuide()
  local BattleGuideModule = _SP.ModuleManager.CurrentModule.SubModules.FightGuide
  BattleGuideModule:SkipGuide()
  _SP.ModuleManager.CurrentModule.SubModules.Guide.SubSystems.Dispatcher:GM_StopAllGuide()
end

function GMSystem:GM_StopFightGuide()
  local BattleGuideModule = _SP.ModuleManager.CurrentModule.SubModules.FightGuide
  BattleGuideModule:SkipGuide()
end

function GMSystem:GM_ToggleEnemyWarningGuide(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  local BattleMonsterModule = _SP.ModuleManager.CurrentModule.SubModules.BattleMonsterSubModule
  if not BattleMonsterModule then
    _SP.Logger.LogWarn("GM_ToggleEnemyWarningGuide: BattleMonsterSubModule not found")
    return
  end
  BattleMonsterModule:SetIsNewTutorial(not CurrentValue, 1, true)
end

function GMSystem:GM_AIDebug_AshleyBossWar_General(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.AshleyBossWar.General 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.AshleyBossWar.General 1", nil)
  end
end

function GMSystem:GM_AIDebug_AshleyBossWar_SkillAngle(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.AshleyBossWar.ShowSkillAngle 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.AshleyBossWar.ShowSkillAngle 1", nil)
  end
end

function GMSystem:GM_AIDebug_AshleyBossWar_DrawBattleScene(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.AshleyBossWar.DrawBattleScene 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.AshleyBossWar.DrawBattleScene 1", nil)
  end
end

function GMSystem:GM_AIDebug_AshleyBossWar_DrawPathMovingToGoAround(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.AshleyBossWar.DrawPathMovingToGoAround 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.AshleyBossWar.DrawPathMovingToGoAround 1", nil)
  end
end

function GMSystem:GM_AIDebug_AshleyBossWar_DrawPathGoAround(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.AshleyBossWar.DrawPathGoAround 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.AshleyBossWar.DrawPathGoAround 1", nil)
  end
end

function GMSystem:GM_AIDebug_AshleyBossWar_SkillDebug(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.AshleyBossWar.SkillDebug 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.AshleyBossWar.SkillDebug 1", nil)
  end
end

function GMSystem:GM_AIDebug_AshleyBossWar_CarriageSkillDebug(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.AshleyBossWar.CarriageSkillDebug 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.AshleyBossWar.CarriageSkillDebug 1", nil)
  end
end

function GMSystem:GM_AIDebug_AshleyBossWar_PumpkinSkillDebug(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.AshleyBossWar.PumpkinSkillDebug 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.AshleyBossWar.PumpkinSkillDebug 1", nil)
  end
end

function GMSystem:GM_AIDebug_AshleyBossWar_AshleyOnSkillDebug(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.AshleyBossWar.AshleyOnSkillDebug 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.AshleyBossWar.AshleyOnSkillDebug 1", nil)
  end
end

function GMSystem:GM_AIDebug_AshleyBossWar_DrawAshleyOutside(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.AshleyBossWar.DrawAshleyOutside 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.AshleyBossWar.DrawAshleyOutside 1", nil)
  end
end

function GMSystem:GM_AIDebug_AshleyBossWar_DrawMoltenSteelRange(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.AshleyBossWar.DrawMoltenSteelRange 0", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.AIDebug.AshleyBossWar.DrawMoltenSteelRange 1", nil)
  end
end

function GMSystem:GM_UIDebug_DisableReplaceDefaultText(Param1, Param2)
  _SP.UIManager:SetDisableDefaultTextReplaceFromGM(true)
end

function GMSystem:GM_UIDebug_EnableReplaceDefaultText(Param1, Param2)
  _SP.UIManager:SetDisableDefaultTextReplaceFromGM(false)
end

function GMSystem:GM_UIDebug_DisableReplaceCodeText(Param1, Param2)
  _SP.UIManager:SetEnableCodeTextReplaceFromGM(false)
end

function GMSystem:GM_UIDebug_EnableReplaceCodeText(Param1, Param2)
  _SP.UIManager:SetEnableCodeTextReplaceFromGM(not Param2.CheckBoxSaveValue)
end

function GMSystem:GM_UIDebug_SetWidgetLuaBindingEnable(Param1, Param2)
  _SP.UIManager.bEnableWidgetLuaBindingDebug = not Param2.CheckBoxSaveValue
end

function GMSystem:GM_UIDebug_ShowTransToID(Param1, Param2)
  _SP.UIManager.LocalizeReParser:RequestReLocalize_ParserToID_GM()
end

function GMSystem:MainShop_Debug_CallOpenShop(Param1, Param2)
  local ShopModule
  local ModuleType = _SP.ModuleManager.CurrentModule:GetModuleType()
  if ModuleType == _SP.CommonDefine.ModuleType.WantedPoster then
    ShopModule = _SP.ModuleManager.CurrentModule.SubModules.WantedPosterShop
  else
    ShopModule = _SP.ModuleManager.CurrentModule.SubModules.ShopModule
  end
  if ShopModule then
    local ShopID = tonumber(Param1[1])
    ShopModule:OpenShop(ShopID)
  end
end

function GMSystem:MainStore_Debug_CallOpenStore(Param1, Param2)
  _SP.SystemFunctionController:SwitchMutexGroup("StoreUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "active_reason", {
    tonumber(Param1),
    tonumber(Param2)
  }, false)
  local GMSubmodule = _SP.ModuleManager.CurrentModule.SubModules.GMSubModule
  if GMSubmodule then
    GMSubmodule:CloseGMView()
  end
end

function GMSystem:MainShop_Debug_CallShopping(Param1, Param2)
  local ShopMain = _SP.ModuleManager.CurrentModule.SubModules.ShopModule.SubSystems.MainShopSystem
  if nil == Param1[1] or nil == Param1[2] or nil == Param1[3] then
    return
  end
  if ShopMain then
    local ShopID = tonumber(Param1[1])
    local ShoppingDescList = {}
    local SplitArray1 = _SP.SPUtil.split(Param1[2], ",", false)
    local SplitArray2 = _SP.SPUtil.split(Param1[3], ",", false)
    for i = 1, #SplitArray1 do
      local Temp = {}
      Temp.id = tonumber(SplitArray1[i])
      Temp.num = 1
      if SplitArray2[i] then
        Temp.num = tonumber(SplitArray2[i])
      end
      table.insert(ShoppingDescList, Temp)
    end
    ShopMain:RequestBuyShopItem(ShopID, ShoppingDescList)
  end
end

function GMSystem:MainShop_Debug_CallTeleportToShop(Param1, Param2)
  local ShopUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ShopUITable)
  if nil == Param1[1] then
    _SP.Logger.LogFormat("GMSystem:MainShop_Debug_CallTeleportToShop() No Shop ID input")
    return
  end
  local ShopID = tonumber(Param1[1])
  local ShopUIData = ShopUITable[ShopID]
  if nil == ShopUIData then
    _SP.Logger.LogFormat("GMSystem:MainShop_Debug_CallTeleportToShop() Shop ID %d not exist", ShopID)
    return
  end
  local targetLocation = ShopUIData.SequenceLocation
  if targetLocation.x == targetLocation.y and targetLocation.y == targetLocation.z and 0 == targetLocation.z then
    _SP.Logger.LogFormat("GMSystem:MainShop_Debug_CallTeleportToShop() Shop ID %d SequenceLocation not exist", ShopID)
    return
  end
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManager then
    _SP.Logger.LogWarn(string.format("GMSystem:CharacterTeleport RoleManager is nil"))
    return
  end
  local Transform = _SP.TypeConversion.NewTransform(targetLocation, _SP.BaseType.FRotator:new(0, 0, 0))
  RoleManager:TeleportCurrentCharacter(Transform, true, UE.ECameraResetMode.ResetAndClearBlend)
end

function GMSystem:MainShop_Debug_RequestBuyShopItem(Param1, Param2)
  local goods_id = tonumber(Param1[1])
  _SP.PaymentSystem:PreCreateOrder(goods_id)
end

function GMSystem:MainShop_Debug_RequestOpenMonthCardUI(Param1, Param2)
  _SP.SystemFunctionController:SwitchMutexGroup("MonthCardReward", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "MonthCardReward", {
    id = 770002,
    num = 90,
    monthCardID = 2001,
    RewardItems = {
      {id = 770002, num = 90},
      {id = 770003, num = 20000}
    }
  }, false)
end

function GMSystem:MainShop_Debug_RequestCloseMonthCardUI(Param1, Param2)
  local MonthCardUIModule = _SP.ModuleManager.CurrentModule:GetSubModule("MonthCardUI")
  local MonthCardUISystem = MonthCardUIModule.SubSystems.MonthCardUI
  MonthCardUISystem:OnSystemExit()
  MonthCardUIModule:SetMonthCardRewardUIShow(false)
end

function GMSystem:GM_CanExchangeItem(Param1, Param2)
  local TargetItemID = tonumber(Param1[1]) or 0
  local TargetItemCount = tonumber(Param1[2]) or 0
  local SourceItemID = tonumber(Param1[3]) or 0
  local ItemExchangeModule = _SP.ModuleManager.CurrentModule:GetSubModule("ItemExchange")
  if not ItemExchangeModule then
    _SP.Logger.LogWarn("GMSystem:GM_CanExchangeItem() ItemExchangeModule is nil")
    return false
  end
  local bCanExchange = ItemExchangeModule:CanExchangeItem(TargetItemID, TargetItemCount, SourceItemID, true)
  _SP.Logger.LogFormat("GMSystem:GM_CanExchangeItem() TargetItemID:%d, TargetItemCount:%d, SourceItemID:%d, bCanExchange:%s", TargetItemID, TargetItemCount, SourceItemID, tostring(bCanExchange))
end

function GMSystem:GM_TryExchangeItem(Param1, Param2)
  local TargetItemID = tonumber(Param1[1]) or 0
  local TargetItemCount = tonumber(Param1[2]) or 0
  local SourceItemID = tonumber(Param1[3]) or 0
  if TargetItemID <= 0 or TargetItemCount <= 0 or SourceItemID <= 0 then
    _SP.Logger.LogWarn("GMSystem:GM_TryExchangeItem TargetItemID: %d, TargetItemCount: %d, SourceItemID: %d", TargetItemID, TargetItemCount, SourceItemID)
    return
  end
  local ItemExchangeModule = _SP.ModuleManager.CurrentModule:GetSubModule("ItemExchange")
  if not ItemExchangeModule then
    _SP.Logger.LogWarn("GMSystem:GM_TryExchangeItem ItemExchangeModule is nil")
    return
  end
  local bSuccess = ItemExchangeModule:TryExchangeItem(TargetItemID, TargetItemCount, SourceItemID, true)
  _SP.Logger.LogFormat("GMSystem:GM_TryExchangeItem() TargetItemID:%d, TargetItemCount:%d, SourceItemID:%d, bSuccess:%s", TargetItemID, TargetItemCount, SourceItemID, tostring(bSuccess))
end

function GMSystem:OpenDecomposeUI(Param1)
  local DecomposeType = tonumber(Param1[1]) or 0
  local BagFilterID = tonumber(Param1[2]) or 0
  local SwtichParams = {}
  if BagFilterID > 0 and DecomposeType > 0 then
    SwtichParams = {DecomposeType = DecomposeType, BagFilterID = BagFilterID}
  end
  _SP.SystemFunctionController:SwitchMutexGroup("DecomposeUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "DecomposeUI", SwtichParams)
end

function GMSystem:CloseDecomposeUI(Param1)
  local DecomposeUIModule = _SP.ModuleManager.CurrentModule:GetSubModule("DecomposeUI")
  local DecomposeUISystem = DecomposeUIModule and DecomposeUIModule:GetDecomposeUISystem()
  if DecomposeUISystem then
    DecomposeUISystem:TryExitSystem()
  else
    _SP.Logger.LogWarn("GMSystem:CloseDecomposeUI() DecomposeUIModule or DecomposeUISystem is nil")
  end
end

function GMSystem:GetDecomposeSpecialItem(Param1)
  local DecomposeModule = _SP.ModuleManager.CurrentModule:GetSubModule("Decompose")
  local DecomposeSystem = DecomposeModule and DecomposeModule:GetDecomposeSystem()
  self.PlayerDetailDataModule = _SP.ModuleManager.CurrentModule:GetSubModule("PlayerDetailDataModule")
  local DecomposeType = tonumber(Param1[1]) or 0
  if DecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Equip then
    local EquipmentUID = tonumber(Param1[2])
    local EquipmentData = self.PlayerDetailDataModule:GetEquipmentData(EquipmentUID)
    if not EquipmentData then
      _SP.Logger.LogWarn("GMSystem:GetDecomposeSpecialItem() EquipmentData is nil EquipmentUID: %d", EquipmentUID)
      return nil
    end
    return EquipmentData
  elseif DecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Motive then
    local MotiveUniqueID = tonumber(Param1[2])
    local MotiveData = self.PlayerDetailDataModule:GetMotiveData(MotiveUniqueID)
    if not MotiveData then
      _SP.Logger.LogWarn("GMSystem:GetDecomposeSpecialItem() MotiveData is nil MotiveUniqueID: %d", MotiveUniqueID)
      return nil
    end
    return MotiveData
  elseif DecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Item then
    local ItemID = tonumber(Param1[2])
    local ItemCount = tonumber(Param1[3])
    local ItemData = self.PlayerDetailDataModule:GetItemInfoById(ItemID)
    if not ItemData then
      _SP.Logger.LogWarn("GMSystem:GetDecomposeSpecialItem() ItemData is nil ItemID: %d", ItemID)
      return nil
    end
    if ItemCount >= ItemData.item_num then
      _SP.Logger.LogWarn("GMSystem:GetDecomposeSpecialItem() ItemCount is greater than ItemData.item_num ItemID: %d, ItemCount: %d, ItemData.item_num: %d", ItemID, ItemCount, ItemData.item_num)
    end
    return ItemData
  else
    _SP.Logger.LogWarn("GMSystem:GetDecomposeSpecialItem() Invalid DecomposeType: %d", DecomposeType)
  end
end

function GMSystem:CalculateDecomposeSpecialItemResult(Param1)
  local DecomposeModule = _SP.ModuleManager.CurrentModule:GetSubModule("Decompose")
  local DecomposeSystem = DecomposeModule and DecomposeModule:GetDecomposeSystem()
  local PlayerDetailDataModule = _SP.ModuleManager.CurrentModule:GetSubModule("PlayerDetailDataModule")
  local DecomposeTarget = self:GetDecomposeSpecialItem(Param1)
  if DecomposeTarget then
    local ItemDataList = DecomposeSystem and DecomposeSystem:CalculateDecomposeResult(tonumber(Param1[1]), {DecomposeTarget})
    if ItemDataList then
      local ItemDatatListString = ""
      for _, ItemData in ipairs(ItemDataList) do
        ItemDatatListString = ItemDatatListString .. ItemData.ItemID .. ":" .. ItemData.item_num .. ","
      end
      _SP.Logger.LogFormat("GMSystem:CalculateDecomposeSpecialItemResult() ItemIdCountListString: %s", ItemDatatListString)
    end
  end
end

function GMSystem:ReqDecomposeSpecialItem(Param1)
  local DecomposeModule = _SP.ModuleManager.CurrentModule:GetSubModule("Decompose")
  local DecomposeSystem = DecomposeModule and DecomposeModule:GetDecomposeSystem()
  local PlayerDetailDataModule = _SP.ModuleManager.CurrentModule:GetSubModule("PlayerDetailDataModule")
  local DecomposeTarget = self:GetDecomposeSpecialItem(Param1)
  if DecomposeTarget then
    DecomposeSystem:ReqDecompose(tonumber(Param1[1]), {DecomposeTarget})
  end
end

function GMSystem:CalculateAllDecomposeResult(Param1)
  local DecomposeType = tonumber(Param1[1]) or 0
  local BagFilterID = tonumber(Param1[2]) or 0
  local DecomposeUIModule = _SP.ModuleManager.CurrentModule:GetSubModule("DecomposeUI")
  local DecomposeUISystem = DecomposeUIModule and DecomposeUIModule:GetDecomposeUISystem()
  if DecomposeUISystem then
    DecomposeUISystem:SetCurrDecomposeType(DecomposeType)
    DecomposeUISystem:SetCurrBagFilterID(BagFilterID)
    DecomposeUISystem:UpdateDecomposeUI()
    DecomposeUISystem:SelectedAllItems()
    DecomposeUISystem:CalculateSelectedDecomposeResult()
  else
    _SP.Logger.LogWarn("GMSystem:CalculateDecomposeResult() DecomposeUIModule or DecomposeUISystem is nil")
  end
end

function GMSystem:ReqDecomposeAllSelectedItems(Param1)
  local DecomposeType = tonumber(Param1[1]) or 0
  local BagFilterID = tonumber(Param1[2]) or 0
  local DecomposeUIModule = _SP.ModuleManager.CurrentModule:GetSubModule("DecomposeUI")
  local DecomposeUISystem = DecomposeUIModule and DecomposeUIModule:GetDecomposeUISystem()
  if DecomposeUISystem then
    DecomposeUISystem:SetCurrDecomposeType(DecomposeType)
    DecomposeUISystem:SetCurrBagFilterID(BagFilterID)
    DecomposeUISystem:UpdateDecomposeUI()
    DecomposeUISystem:SelectedAllItems()
    DecomposeUISystem:ReqDecomposeSelectedItems()
  else
    _SP.Logger.LogWarn("GMSystem:ReqDecomposeCurrentItems() DecomposeUIModule or DecomposeUISystem is nil")
  end
end

function GMSystem:OpenAffinityMainUI(Param1)
  local SwtichParams = {}
  if Param1 then
    SwtichParams.CharacterUID = tonumber(Param1[1])
  end
  _SP.SystemFunctionController:SwitchMutexGroup("AffinityMainUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "CharacterParams", SwtichParams, false)
end

function GMSystem:CloseAffinityMainUI(Param1)
  local AffinityMainUIModule = _SP.ModuleManager.CurrentModule:GetSubModule("AffinityMainUI")
  local AffinityMainUISystem = AffinityMainUIModule and AffinityMainUIModule:GetAffinityMainUISystem()
  if AffinityMainUISystem then
    AffinityMainUISystem:TryExitSystem()
  end
end

function GMSystem:SetAffinityCharacterUID(Param1)
  local CharacterUID = tonumber(Param1[1])
  self.AffinityMainUIModule = _SP.ModuleManager.CurrentModule.SubModules.AffinityMainUI
  self.AffinityMainUIModule:SetCurrentCharacterUID(CharacterUID)
end

function GMSystem:ReqAffinityInfo()
  self.AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  self.AffinityModule:ReqAllAffinityInfo()
end

function GMSystem:AffinityInvite_Check(Param)
  local Invite = _SP.ModuleManager.CurrentModule:GetSubModule("AffinityInvite")
  if not Invite then
    _SP.Logger.LogWarn("[AffinityInviteGM] module unavailable")
    return
  end
  local CharacterUID = tonumber(Param and Param[1])
  local LocationID = tonumber(Param and Param[2])
  local bCanStart, Reason = Invite:CanStartInvite(CharacterUID, LocationID)
  _SP.Logger.LogFormat("[AffinityInviteGM] CanStart uid:%s location:%s allowed:%s reason:%s", tostring(CharacterUID), tostring(LocationID), tostring(bCanStart), tostring(Reason))
end

function GMSystem:AffinityInvite_Start(Param)
  local Invite = _SP.ModuleManager.CurrentModule:GetSubModule("AffinityInvite")
  if not Invite then
    _SP.Logger.LogWarn("[AffinityInviteGM] module unavailable")
    return
  end
  local CharacterUID = tonumber(Param and Param[1])
  local LocationID = tonumber(Param and Param[2])
  local bCanStart, Reason = Invite:CanStartInvite(CharacterUID, LocationID)
  if not bCanStart then
    _SP.Logger.LogFormat("[AffinityInviteGM] ReqStart blocked uid:%s location:%s reason:%s", tostring(CharacterUID), tostring(LocationID), tostring(Reason))
    return
  end
  local bStarted = Invite:ReqStartInvite(CharacterUID, LocationID)
  _SP.Logger.LogFormat("[AffinityInviteGM] ReqStart uid:%s location:%s started:%s", tostring(CharacterUID), tostring(LocationID), tostring(bStarted))
end

function GMSystem:AffinityInvite_StartWithScenario(Param)
  local Invite = _SP.ModuleManager.CurrentModule:GetSubModule("AffinityInvite")
  if not Invite then
    _SP.Logger.LogWarn("[AffinityInviteGM] module unavailable")
    return
  end
  local CharacterUID = tonumber(Param and Param[1])
  local LocationID = tonumber(Param and Param[2])
  local ScenarioID = tonumber(Param and Param[3])
  local bStarted = Invite:GM_ReqStartInvite(CharacterUID, LocationID, ScenarioID)
  _SP.Logger.LogFormat("[AffinityInviteGM] ReqStartWithScenario uid:%s location:%s scenario:%s started:%s", tostring(CharacterUID), tostring(LocationID), tostring(ScenarioID), tostring(bStarted))
end

function GMSystem:AffinityInvite_StartTransmission(Param)
  local Invite = _SP.ModuleManager.CurrentModule:GetSubModule("AffinityInvite")
  if not Invite then
    _SP.Logger.LogWarn("[AffinityInviteGM] module unavailable")
    return
  end
  local CharacterUID = tonumber(Param and Param[1])
  local LocationID = tonumber(Param and Param[2])
  local ScenarioID = tonumber(Param and Param[3])
  local bStarted = Invite:GM_StartInviteTransmission(CharacterUID, LocationID, ScenarioID)
  _SP.Logger.LogFormat("[AffinityInviteGM] StartTransmission uid:%s location:%s scenario:%s started:%s", tostring(CharacterUID), tostring(LocationID), tostring(ScenarioID), tostring(bStarted))
end

function GMSystem:AffinityInvite_PrintState()
  local Invite = _SP.ModuleManager.CurrentModule:GetSubModule("AffinityInvite")
  if not Invite then
    _SP.Logger.LogWarn("[AffinityInviteGM] module unavailable")
    return
  end
  local Context = Invite:GetCurrentInviteContext()
  local GiftState = Invite:GetInviteGiftState()
  _SP.Logger.LogFormat("[AffinityInviteGM] active:%s remaining:%s uid:%s location:%s scenario:%s state:%s", tostring(Invite:IsInInvite()), tostring(Invite:GetDailyInviteRemainingCount()), tostring(Context and Context.CharacterUID), tostring(Context and Context.LocationID), tostring(Context and Context.ScenarioID), tostring(Context and Context.State))
  _SP.Logger.LogFormat("[AffinityInviteGM] gift limit:%s pending:%s sent:%s", tostring(GiftState and GiftState.MaxGiftCount), tostring(GiftState and GiftState.bGiftPending), tostring(GiftState and GiftState.bGiftSent))
end

function GMSystem:AffinityInvite_Exit()
  local Invite = _SP.ModuleManager.CurrentModule:GetSubModule("AffinityInvite")
  if not Invite then
    _SP.Logger.LogWarn("[AffinityInviteGM] module unavailable")
    return
  end
  local bExited = Invite:ExitInvite("GM")
  _SP.Logger.LogFormat("[AffinityInviteGM] ExitInvite exited:%s", tostring(bExited))
end

function GMSystem:_AffinityInvite_AdvanceGiftBranch(BranchName)
  local Invite = _SP.ModuleManager.CurrentModule:GetSubModule("AffinityInvite")
  if not Invite then
    _SP.Logger.LogWarn("[AffinityInviteGM] module unavailable")
    return false
  end
  local bAdvanced = Invite:GM_AdvanceGiftBranch(BranchName)
  _SP.Logger.LogFormat("[AffinityInviteGM] AdvanceGiftBranch branch:%s advanced:%s", tostring(BranchName), tostring(bAdvanced))
  return bAdvanced
end

function GMSystem:AffinityInvite_TestSkipGiftBranch()
  return self:_AffinityInvite_AdvanceGiftBranch("Skip")
end

function GMSystem:AffinityInvite_TestNormalGiftBranch()
  return self:_AffinityInvite_AdvanceGiftBranch("NormalGift")
end

function GMSystem:AffinityInvite_TestReturnGiftBranch()
  return self:_AffinityInvite_AdvanceGiftBranch("ReturnGift")
end

function GMSystem:AffinityInvite_SendGift(Param)
  local Invite = _SP.ModuleManager.CurrentModule:GetSubModule("AffinityInvite")
  if not Invite then
    _SP.Logger.LogWarn("[AffinityInviteGM] module unavailable")
    return false
  end
  local Context = Invite:GetCurrentInviteContext()
  if not Context then
    _SP.Logger.LogWarn("[AffinityInviteGM] SendGift no active invite")
    return false
  end
  local GiftItemList = {}
  local ItemID1 = tonumber(Param and Param[1])
  local Count1 = tonumber(Param and Param[2])
  if ItemID1 and ItemID1 > 0 and Count1 and Count1 > 0 then
    GiftItemList[#GiftItemList + 1] = {ItemID = ItemID1, ItemCount = Count1}
  end
  local ItemID2 = tonumber(Param and Param[3])
  local Count2 = tonumber(Param and Param[4])
  if ItemID2 and ItemID2 > 0 and Count2 and Count2 > 0 then
    GiftItemList[#GiftItemList + 1] = {ItemID = ItemID2, ItemCount = Count2}
  end
  if 0 == #GiftItemList then
    _SP.Logger.LogWarn("[AffinityInviteGM] SendGift invalid gift params")
    return false
  end
  local bSent = Invite:ReqSendInviteGift(GiftItemList)
  _SP.Logger.LogFormat("[AffinityInviteGM] SendGift uid:%s session:%s itemKinds:%d sent:%s", tostring(Context.CharacterUID), tostring(Context.SessionID), #GiftItemList, tostring(bSent))
  return bSent
end

function GMSystem:GM_Affinity_SetCoverPhoto(Param1)
  local CharacterUID = tonumber(Param1[1])
  local MemoirPhotoID = tonumber(Param1[2])
  local AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  if not AffinityModule then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:GM_Affinity_SetCoverPhoto AffinityModule is nil")
    return
  end
  AffinityModule:ReqSetCoverPhoto(CharacterUID, MemoirPhotoID)
end

function GMSystem:LogAffinityInfo()
  self.AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  self.AffinitySystem = self.AffinityModule and self.AffinityModule:GetAffinitySystem()
  if self.AffinitySystem then
    self.AffinitySystem:LogAffinityInfo()
  end
end

function GMSystem:ReqAssignAssistant(Param1)
  local CharacterUID = tonumber(Param1[1])
  local AssistantPos = tonumber(Param1[2])
  self.AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  self.AffinityModule:ReqAssignAssistant(CharacterUID, AssistantPos)
end

function GMSystem:OpenAffinityGiftUI(Param1)
  local InteractID = tonumber(Param1[1])
  local InteractingObjectInstanceID = tonumber(Param1[2])
  self.AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  self.AffinityModule:OpenAffinityGiftUI(InteractID, InteractingObjectInstanceID)
end

function GMSystem:CloseAffinityGiftUI(Param1)
  local AffinityGiftUIModule = _SP.ModuleManager.CurrentModule:GetSubModule("AffinityGiftUI")
  local AffinityGiftUISystem = AffinityGiftUIModule and AffinityGiftUIModule:GetSendGiftUISystem()
  if AffinityGiftUISystem then
    AffinityGiftUISystem:TryExitSystem()
  end
end

function GMSystem:ReqEnterSendGiftFlow()
  self.AffinityGiftUIModule = _SP.ModuleManager.CurrentModule.SubModules.AffinityGiftUI
  self.AffinityGiftUIModule:ReqEnterSendGiftFlow()
end

function GMSystem:ReqExitSendGiftFlow()
  self.AffinityGiftUIModule = _SP.ModuleManager.CurrentModule.SubModules.AffinityGiftUI
  self.AffinityGiftUIModule:ReqExitSendGiftFlow()
end

function GMSystem:PreviewSendGift(Param1)
  local CharacterUID = tonumber(Param1[1])
  local GiftItemID = tonumber(Param1[2])
  local GiftItemCount = tonumber(Param1[3])
  local GiftItemList = {
    {ItemID = GiftItemID, ItemCount = GiftItemCount}
  }
  self.AffinityGiftUIModule = _SP.ModuleManager.CurrentModule.SubModules.AffinityGiftUI
  local AffinityGiftUISystem = self.AffinityGiftUIModule:GetSendGiftUISystem()
  AffinityGiftUISystem:SetCurrentCharacterUniqueID(CharacterUID)
  AffinityGiftUISystem:InitAffinityGiftUISystem()
  local PreviewData = self.AffinityGiftUIModule:GetPreviewUIAffinityProgressData(GiftItemList)
end

function GMSystem:ReqSendGift(Param1)
  local CharacterUID = tonumber(Param1[1])
  local GiftItemID = tonumber(Param1[2])
  local GiftItemCount = tonumber(Param1[3])
  local GiftItemList = {
    {ItemID = GiftItemID, ItemCount = GiftItemCount}
  }
  self.AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  self.AffinityModule:ReqSendGift(CharacterUID, GiftItemList)
end

function GMSystem:ReqClaimAffinityReward(Param1)
  self.AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  self.AffinityModule:ReqClaimAffinityReward(tonumber(Param1[1]))
end

function GMSystem:GMSetDefaultCameraPos(Param1)
  local X = tonumber(Param1[1])
  local Y = tonumber(Param1[2])
  local Z = tonumber(Param1[3])
  local DefaultCameraPosition = _SP.BaseType.FVector:new(X, Y, Z)
  self.AffinityGiftUIModule = _SP.ModuleManager.CurrentModule.SubModules.AffinityGiftUI
  local AffinityGiftUISystem = self.AffinityGiftUIModule:GetSendGiftUISystem()
  AffinityGiftUISystem:GMSetDefaultCameraPosition(DefaultCameraPosition)
end

function GMSystem:GMSetDefaultCameraRot(Param1)
  local Pitch = tonumber(Param1[1])
  local Roll = tonumber(Param1[2])
  local Yaw = tonumber(Param1[3])
  local DefaultCameraRotation = _SP.BaseType.FRotator:new(Pitch, Yaw, Roll)
  self.AffinityGiftUIModule = _SP.ModuleManager.CurrentModule.SubModules.AffinityGiftUI
  local AffinityGiftUISystem = self.AffinityGiftUIModule:GetSendGiftUISystem()
  AffinityGiftUISystem:GMSetDefaultCameraRotation(DefaultCameraRotation)
end

function GMSystem:GMSetPerformCameraPos(Param1)
  local X = tonumber(Param1[1])
  local Y = tonumber(Param1[2])
  local Z = tonumber(Param1[3])
  local PerformCameraPosition = _SP.BaseType.FVector:new(X, Y, Z)
  self.AffinityGiftUIModule = _SP.ModuleManager.CurrentModule.SubModules.AffinityGiftUI
  local AffinityGiftUISystem = self.AffinityGiftUIModule:GetSendGiftUISystem()
  AffinityGiftUISystem:GMSetPerformCameraPosition(PerformCameraPosition)
end

function GMSystem:GMSetPerformCameraRot(Param1)
  local Pitch = tonumber(Param1[1])
  local Roll = tonumber(Param1[2])
  local Yaw = tonumber(Param1[3])
  local PerformCameraRotation = _SP.BaseType.FRotator:new(Pitch, Yaw, Roll)
  self.AffinityGiftUIModule = _SP.ModuleManager.CurrentModule.SubModules.AffinityGiftUI
  local AffinityGiftUISystem = self.AffinityGiftUIModule:GetSendGiftUISystem()
  AffinityGiftUISystem:GMSetPerformCameraRotation(PerformCameraRotation)
end

function GMSystem:GMStartPerform(Param1)
  local bHasPreferGift = (tonumber(Param1[1]) or 0) > 0
  local bHasReturnGift = (tonumber(Param1[2]) or 0) > 0
  self.AffinityGiftUIModule = _SP.ModuleManager.CurrentModule.SubModules.AffinityGiftUI
  local AffinityGiftUISystem = self.AffinityGiftUIModule:GetSendGiftUISystem()
  AffinityGiftUISystem:GMStartPerform(bHasPreferGift, bHasReturnGift)
end

function GMSystem:Affinity_PlayAnimation(Param1)
  local CharacterUID = tonumber(Param1[1])
  local AnimationID = tonumber(Param1[2])
  self.AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  if self.AffinityModule then
    self.AffinityModule:ReqPlayAnimation(CharacterUID, AnimationID)
  end
end

function GMSystem:Affinity_StopAnimation(Param1)
  local CharacterUID = tonumber(Param1[1])
  self.AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  if self.AffinityModule then
    self.AffinityModule:ReqStopAnimation(CharacterUID)
  end
end

function GMSystem:Affinity_PrintMemoirList(Param1)
  local CharacterID = tonumber(Param1[1])
  self.AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  if not self.AffinityModule then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_PrintMemoirList AffinityModule is nil")
    return
  end
  local MemoirData = self.AffinityModule:GetMemoirListByCharacterID(CharacterID)
  if not MemoirData then
    _SP.Logger.LogFormat("[AffinityGM] GMSystem:Affinity_PrintMemoirList no data for CharacterID:%d", CharacterID)
    return
  end
  _SP.Logger.LogFormat("[AffinityGM] GMSystem:Affinity_PrintMemoirList CharacterID:%d CompanyDays:%d GiftCount:%d PhotoCount:%d", CharacterID, MemoirData.TotalCompanionDays or 0, MemoirData.TotalGiftCount or 0, #(MemoirData.Photos or {}))
  for _, Photo in ipairs(MemoirData.Photos or {}) do
    _SP.Logger.LogFormat("  Photo ID:%d Unlock:%s IconPath:%s", Photo.ID, tostring(Photo.bUnlock), Photo.IconPath or "")
  end
end

function GMSystem:Affinity_ResetGreetCooldown(Param1)
  local CharacterID = tonumber(Param1[1])
  if not CharacterID or CharacterID <= 0 then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_ResetGreetCooldown invalid CharacterID")
    return
  end
  _SP.LocalCacheManager:SaveUserSetting(1, "AffinityMainUI", tostring(CharacterID), "0")
  _SP.Logger.LogFormat("[AffinityGM] GMSystem:Affinity_ResetGreetCooldown CharacterID:%d cooldown reset", CharacterID)
end

function GMSystem:Affinity_PrintAnimationList(Param1)
  local CharacterID = tonumber(Param1[1])
  self.AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  if not self.AffinityModule then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_PrintAnimationList AffinityModule is nil")
    return
  end
  local List = self.AffinityModule:GetAnimationListByCharacterID(CharacterID)
  if not List then
    _SP.Logger.LogFormat("[AffinityGM] GMSystem:Affinity_PrintAnimationList no data for CharacterID:%d", CharacterID)
    return
  end
  _SP.Logger.LogFormat("[AffinityGM] GMSystem:Affinity_PrintAnimationList CharacterID:%d Count:%d", CharacterID, #List)
  for _, Anim in ipairs(List) do
    _SP.Logger.LogFormat("  [Anim] ID:%d AnimType:%d Unlock:%s UnlockLevel:%d UnlockMemoirID:%d ScenarioID:%d Name:%s", Anim.ID or 0, Anim.AnimType or 0, tostring(Anim.bUnlock), Anim.UnlockAffinityLevel or 0, Anim.UnlockMemoirID or 0, Anim.ScenarioID or 0, tostring(Anim.Name or ""))
  end
end

function GMSystem:Affinity_TestGreetCooldown(Param1)
  local CharacterID = tonumber(Param1[1])
  if not CharacterID or CharacterID <= 0 then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_TestGreetCooldown invalid CharacterID")
    return
  end
  self.AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  if not self.AffinityModule then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_TestGreetCooldown AffinityModule is nil")
    return
  end
  local Cooldown = self.AffinityModule:GetAssistantNPCGreetCooldown()
  local CanBefore = self.AffinityModule:CanAssistantNPCGreet(CharacterID)
  _SP.Logger.LogFormat("[AffinityGM] GMSystem:Affinity_TestGreetCooldown CharacterID:%d CooldownSeconds:%d Before CanGreet:%s", CharacterID, Cooldown, tostring(CanBefore))
  self.AffinityModule:MarkAssistantNPCGreeted(CharacterID)
  _SP.Logger.LogFormat("[AffinityGM] GMSystem:Affinity_TestGreetCooldown CharacterID:%d MarkAssistantNPCGreeted done", CharacterID)
  local CanAfter = self.AffinityModule:CanAssistantNPCGreet(CharacterID)
  _SP.Logger.LogFormat("[AffinityGM] GMSystem:Affinity_TestGreetCooldown CharacterID:%d After CanGreet:%s (expect false within cooldown)", CharacterID, tostring(CanAfter))
  _SP.Logger.LogFormat("[AffinityGM] GMSystem:Affinity_TestGreetCooldown tip: call Affinity_ResetGreetCooldown(%d) to force reset", CharacterID)
end

function GMSystem:Affinity_SimulateCoupleAction(Param1)
  local CharacterUID = tonumber(Param1[1])
  local AnimationID = tonumber(Param1[2])
  if not (CharacterUID and not (CharacterUID <= 0) and AnimationID) or AnimationID <= 0 then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_SimulateCoupleAction invalid params CharacterUID:%s AnimationID:%s", tostring(CharacterUID), tostring(AnimationID))
    return
  end
  self.AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  if not self.AffinityModule then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_SimulateCoupleAction AffinityModule is nil")
    return
  end
  local AffinityData = self.AffinityModule:GetAffinityData(CharacterUID)
  if not AffinityData or (AffinityData.CharacterID or 0) <= 0 then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_SimulateCoupleAction AffinityData not found CharacterUID:%d", CharacterUID)
    return
  end
  self.AffinityModule:ReqCoupleAction(CharacterUID, AnimationID)
end

function GMSystem:Affinity_PrintAppointmentList(Param1)
  local CharacterID = tonumber(Param1[1])
  self.AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  if not self.AffinityModule then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_PrintAppointmentList AffinityModule is nil")
    return
  end
  local List = self.AffinityModule:GetAppointmentListByCharacterID(CharacterID)
  if not List then
    _SP.Logger.LogFormat("[AffinityGM] GMSystem:Affinity_PrintAppointmentList no data for CharacterID:%d", CharacterID)
    return
  end
  _SP.Logger.LogFormat("[AffinityGM] GMSystem:Affinity_PrintAppointmentList CharacterID:%d Count:%d", CharacterID, #List)
  for _, App in ipairs(List) do
    _SP.Logger.LogFormat("  [Appoint] ID:%d Unlock:%s Complete:%s Read:%s InProgress:%s UnlockLevel:%d UnlockMemoirID:%d TaskIDs:[%s] Name:%s", App.ID or 0, tostring(App.bUnlock), tostring(App.bComplete), tostring(App.bRead), tostring(App.bInProgress), App.UnlockAffinityLevel or 0, App.UnlockMemoirID or 0, table.concat(App.DateTaskIDList or {}, ","), tostring(App.Name or ""))
  end
end

function GMSystem:GMEnterRomanticDate(params)
  local CharacterID = tonumber(params[1])
  local InitActionID = tonumber(params[2])
  local RomanticDateModule = _SP.ModuleManager.CurrentModule.SubModules.RomanticDate
  if RomanticDateModule then
    RomanticDateModule:EnterRomanticDate(CharacterID, "UI", nil, nil, InitActionID)
  end
end

function GMSystem:GMExitRomanticDate(params)
  local arg = tonumber(params[1])
  local RomanticDateModule = _SP.ModuleManager.CurrentModule.SubModules.RomanticDate
  if RomanticDateModule then
    if arg then
      RomanticDateModule:ExitGameplayBlackBoard()
    else
      RomanticDateModule:ExitRomanticDate()
    end
  end
end

function GMSystem:GMSetMainRoleGender(Param1)
  if _SP.NetWork:IsNetMode() then
    return
  end
  local bFeMale = 1 == tonumber(Param1[1])
  _SP.NetWork.PlayerInfo = {}
  local gender = bFeMale and _SP.MsgEnum.EnmGender.ENM_GENDER_FEMALE or _SP.MsgEnum.EnmGender.ENM_GENDER_MALE
  _SP.NetWork:UpdateRoleGenderAndName(gender, "player_name", "family_name", 0, 0)
end

function GMSystem:GMRomanticDateStartAction(Param1)
  local ActionID = tonumber(Param1 and Param1[1])
  if not ActionID or ActionID <= 0 then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:GMRomanticDateStartAction invalid ActionID:%s", tostring(Param1 and Param1[1]))
    return
  end
  local RomanticDateModule = _SP.ModuleManager.CurrentModule.SubModules.RomanticDate
  if not RomanticDateModule then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:GMRomanticDateStartAction RomanticDateModule is nil")
    return
  end
  RomanticDateModule:StartRomanticDateAction(ActionID)
end

function GMSystem:GMRomanticDateStartFollow()
  local RomanticDateModule = _SP.ModuleManager.CurrentModule.SubModules.RomanticDate
  if RomanticDateModule then
    RomanticDateModule:ChangeRomanticDateInteraction(2, true)
  end
end

function GMSystem:GMRomanticDateStopFollow()
  local RomanticDateModule = _SP.ModuleManager.CurrentModule.SubModules.RomanticDate
  if RomanticDateModule then
    RomanticDateModule:ChangeRomanticDateInteraction(2, false)
  end
end

function GMSystem:GMRomanticDateStartHoldHand()
  local RomanticDateModule = _SP.ModuleManager.CurrentModule.SubModules.RomanticDate
  if RomanticDateModule then
    RomanticDateModule:ChangeRomanticDateInteraction(3, true)
  end
end

function GMSystem:GMRomanticDateStopHoldHand()
  local RomanticDateModule = _SP.ModuleManager.CurrentModule.SubModules.RomanticDate
  if RomanticDateModule then
    RomanticDateModule:ChangeRomanticDateInteraction(3, false)
  end
end

function GMSystem:GMRomanticDateCheckPlay(Param1)
  local Radius = tonumber(Param1[1])
  local Height = tonumber(Param1[2]) or 200
  local Tolerance = tonumber(Param1[3]) or 10
  local OffsetDistance = tonumber(Param1[4])
  local OffsetYaw = tonumber(Param1[5])
  local FollowAssistantModule = _SP.ModuleManager.CurrentModule.SubModules.FollowAssistantModule
  if FollowAssistantModule then
    FollowAssistantModule:CheckCanPlaySequence({
      Radius = Radius,
      Height = Height,
      Tolerance = Tolerance,
      OffsetDistance = OffsetDistance,
      OffsetYaw = OffsetYaw
    })
  end
end

function GMSystem:GMRomanticDateLogOffset(Param1)
  local FollowAssistantModule = _SP.ModuleManager.CurrentModule.SubModules.FollowAssistantModule
  if FollowAssistantModule then
    FollowAssistantModule:LogPlaySequenceOffset()
  end
end

function GMSystem:GMRomanticDate_ToggleDrawCheckDebug(Param1, Param2)
  local Text = Param2 and Param2.cmdInfo and Param2.cmdInfo.Text
  local CurrentValue = Text and self.currentCheckBoxValue[Text]
  if nil == CurrentValue then
    CurrentValue = Param2.CheckBoxSaveValue == true
  end
  local bEnable = not CurrentValue
  self.currentCheckBoxValue[Text] = bEnable
  local FollowAssistantModule = _SP.ModuleManager.CurrentModule.SubModules.FollowAssistantModule
  if FollowAssistantModule then
    FollowAssistantModule:SetDrawCheckDebug(bEnable)
  end
  local AffinityAssistant = _SP.ModuleManager.CurrentModule.SubModules.AffinityAssistant
  if AffinityAssistant then
    AffinityAssistant:SetDrawCheckDebug(bEnable)
  end
end

function GMSystem:GMCheckCanSpawnAssistant(Param1)
  local FollowAssistantModule = _SP.ModuleManager.CurrentModule.SubModules.FollowAssistantModule
  if FollowAssistantModule then
    local FollowSystem = FollowAssistantModule:GetSubModuleSystem("FollowAssistant")
    if FollowSystem then
      FollowSystem:CheckCanSpawnAssistant(nil, nil, nil, nil)
    end
  end
end

function GMSystem:Affinity_OpenAnimationListUI(Param1)
  local FollowAssistantID = tonumber(Param1[1])
  local NpcInstanceID = tonumber(Param1[2]) or 0
  if not FollowAssistantID or FollowAssistantID <= 0 then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_OpenAnimationListUI invalid FollowAssistantID:%s", tostring(FollowAssistantID))
    return
  end
  self.AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  if not self.AffinityModule then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_OpenAnimationListUI AffinityModule is nil")
    return
  end
  _SP.Logger.LogFormat("[AffinityGM] GMSystem:Affinity_OpenAnimationListUI FollowAssistantID:%d NpcInstanceID:%d", FollowAssistantID, NpcInstanceID)
  self.AffinityModule:OpenAffinityAnimationListUI(FollowAssistantID, NpcInstanceID)
end

function GMSystem:Affinity_CloseAnimationListUI()
  local AffinityInteractionUIModule = _SP.ModuleManager.CurrentModule.SubModules.AffinityInteractionUI
  if not AffinityInteractionUIModule then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_CloseAnimationListUI AffinityInteractionUIModule is nil")
    return
  end
  local AnimationListUISystem = AffinityInteractionUIModule.AnimationListUISystem
  if not AnimationListUISystem then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_CloseAnimationListUI AnimationListUISystem is nil")
    return
  end
  _SP.Logger.LogFormat("[AffinityGM] GMSystem:Affinity_CloseAnimationListUI")
  AnimationListUISystem:ExitAffinityAnimationListUI()
end

function GMSystem:Affinity_EnterAppointment(Param1)
  local CharacterUID = tonumber(Param1[1])
  local AppointmentID = tonumber(Param1[2])
  if not CharacterUID or CharacterUID <= 0 then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_EnterAppointment invalid CharacterUID:%s", tostring(CharacterUID))
    return
  end
  if not AppointmentID or AppointmentID <= 0 then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_EnterAppointment invalid AppointmentID:%s", tostring(AppointmentID))
    return
  end
  self.AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  if not self.AffinityModule then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_EnterAppointment AffinityModule is nil")
    return
  end
  _SP.Logger.LogFormat("[AffinityGM] GMSystem:Affinity_EnterAppointment CharacterUID:%d AppointmentID:%d", CharacterUID, AppointmentID)
  self.AffinityModule:EnterAppointment(CharacterUID, AppointmentID)
end

function GMSystem:Affinity_EnterRomanticDate(Param1)
  local CharacterUID = tonumber(Param1[1])
  if not CharacterUID or CharacterUID <= 0 then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_EnterRomanticDate invalid CharacterUID:%s", tostring(Param1[1]))
    return
  end
  self.AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  if not self.AffinityModule then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_EnterRomanticDate AffinityModule is nil")
    return
  end
  _SP.Logger.LogFormat("[AffinityGM] GMSystem:Affinity_EnterRomanticDate CharacterUID:%d", CharacterUID)
  self.AffinityModule:ReqEnterRomanticDate(CharacterUID, self.AffinityModule.SubModuleConfig.RomanticDateSpawnSource.UI)
end

function GMSystem:Affinity_ExitRomanticDate()
  self.AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  if not self.AffinityModule then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_ExitRomanticDate AffinityModule is nil")
    return
  end
  _SP.Logger.LogFormat("[AffinityGM] GMSystem:Affinity_ExitRomanticDate")
  self.AffinityModule:ReqExitRomanticDate()
end

function GMSystem:Affinity_EnterRomanticDateByInteractID(Param1)
  local InteractID = tonumber(Param1[1])
  if not InteractID or InteractID <= 0 then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_EnterRomanticDateByInteractID invalid InteractID:%s", tostring(Param1[1]))
    return
  end
  self.AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  if not self.AffinityModule then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_EnterRomanticDateByInteractID AffinityModule is nil")
    return
  end
  _SP.Logger.LogFormat("[AffinityGM] GMSystem:Affinity_EnterRomanticDateByInteractID InteractID:%d", InteractID)
  self.AffinityModule:ReqEnterRomanticDateByInteractID(InteractID, nil)
end

function GMSystem:Affinity_EnterRelyOn(Param1)
  local InteractID = tonumber(Param1[1])
  if not InteractID or InteractID <= 0 then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_EnterRelyOn invalid InteractID:%s", tostring(Param1[1]))
    return
  end
  self.AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  if not self.AffinityModule then
    _SP.Logger.LogWarn("[AffinityGM] GMSystem:Affinity_EnterRelyOn AffinityModule is nil")
    return
  end
  local bSuccess = self.AffinityModule:ReqEnterRelyOn(InteractID)
  _SP.Logger.LogFormat("[AffinityGM] GMSystem:Affinity_EnterRelyOn InteractID:%d bSuccess:%s", InteractID, tostring(bSuccess))
end

function GMSystem:ShowCharacterSingleGachaResult(Param1, Param2)
  local character_id = tonumber(Param1[1])
  local is_new = not _SP.SPUtil.IsNullOrEmpty(Param1[2])
  _SP.ModuleManager.CurrentModule.SubModules.PreciousAwardShow.SubSystems.Dispatcher:GM_CharacterSingleGacha(character_id, is_new)
end

function GMSystem:ShowItemAwardResult(Param1, Param2)
  local ParamMain = _SP.SPUtil.split(Param1[1], ",")
  local Items = {}
  for i = 1, #ParamMain do
    Items[i] = tonumber(ParamMain[i])
  end
  local is_new = not _SP.SPUtil.IsNullOrEmpty(Param1[2])
  _SP.ModuleManager.CurrentModule.SubModules.PreciousAwardShow.SubSystems.Dispatcher:GM_ShowItemReward(Items, is_new)
end

function GMSystem:ShowCharacterBatchGachaResult(Param1, Param2)
  local character_id_list = {}
  for _, param in ipairs(Param1) do
    character_id_list[#character_id_list + 1] = tonumber(param)
  end
  _SP.ModuleManager.CurrentModule.SubModules.PreciousAwardShow.SubSystems.Dispatcher:GM_CharacterBatchGacha(table.unpack(character_id_list))
end

function GMSystem:OpenStoreByID(Param1, Param2)
  _SP.SystemFunctionController:SwitchMutexGroup("StoreUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "active_reason", {Param1, Param2}, false)
end

function GMSystem:OpenVehicleByID(Params)
  local ActiveParams = {
    OpenReason = _SP.DataManager.DataEnumTypeConfig.VehicleOpenReason.Ability,
    TabID = tonumber(Params[1]) or 1,
    VehicleType = tonumber(Params[2])
  }
  _SP.SystemFunctionController:SwitchGroupByUserOperation("VehicleUI", ActiveParams, "VehicleUI")
end

function GMSystem:BuyItemFromStore(Param1, Param2)
  local SubStoreID = tonumber(Param1[1])
  local BuyGoods = tonumber(Param1[2])
  local goods = {ID = BuyGoods, num = 1}
  _SP.ModuleManager.CurrentModule.SubModules.StoreModule.SubSystems.StoreManager:OnBuyCommodityBtnPressed(SubStoreID, goods)
end

function GMSystem:_GetStoreV2Module()
  local currentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local storeModule = currentModule and currentModule.SubModules and currentModule.SubModules.StoreModule
  if nil == storeModule then
    _SP.Logger.LogError("[StoreV2 GM] StoreModule(SM_Common_StoreV2) not found in current module")
  end
  return storeModule
end

function GMSystem:_StoreV2_OpenStore(storeType)
  local storeModule = self:_GetStoreV2Module()
  if nil == storeModule then
    return
  end
  _SP.Logger.LogFormat("[StoreV2 GM] OpenStore storeType[%s]", tostring(storeType))
  storeModule:OpenStore(storeType)
end

function GMSystem:StoreV2_OpenChargeStore(Param1, Param2)
  self:_StoreV2_OpenStore(_SP.DataManager.DataEnumTypeConfig.ChargeType.ChargeMoney)
end

function GMSystem:StoreV2_OpenGiftStore(Param1, Param2)
  self:_StoreV2_OpenStore(_SP.DataManager.DataEnumTypeConfig.ChargeType.StoreGift)
end

function GMSystem:StoreV2_OpenItemStore(Param1, Param2)
  self:_StoreV2_OpenStore(_SP.DataManager.DataEnumTypeConfig.ChargeType.StoreItem)
end

function GMSystem:StoreV2_OpenStore(Param1, Param2)
  local storeType = tonumber(Param1[1]) or _SP.DataManager.DataEnumTypeConfig.ChargeType.ChargeMoney
  self:_StoreV2_OpenStore(storeType)
end

function GMSystem:StoreV2_CloseStore(Param1, Param2)
  local storeModule = self:_GetStoreV2Module()
  if nil == storeModule then
    return
  end
  _SP.Logger.Log("[StoreV2 GM] CloseStore")
  _SP.PaymentSystem:QueryAllServerProducts()
end

function GMSystem:StoreV2_PrintChargeGoodsList(Param1, Param2)
  local storeModule = self:_GetStoreV2Module()
  if nil == storeModule then
    return
  end
  local goodsList = storeModule:GetChargeGoodsList()
  local count = 0
  if nil ~= goodsList then
    for _ in pairs(goodsList) do
      count = count + 1
    end
  end
  _SP.Logger.LogFormat("[StoreV2 GM] ChargeGoodsList count[%s]", tostring(count))
  if nil ~= goodsList then
    _SP.Logger.LogTable("[StoreV2 GM] ChargeGoodsList", goodsList)
  end
end

function GMSystem:StoreV2_BuyChargeGoods(Param1, Param2)
  local storeModule = self:_GetStoreV2Module()
  if nil == storeModule then
    return
  end
  local goodsID = tonumber(Param1[1])
  if nil == goodsID then
    _SP.Logger.LogError("[StoreV2 GM] BuyChargeGoods invalid goodsID")
    return
  end
  local chargeType = _SP.DataManager.DataEnumTypeConfig.ChargeType.ChargeMoney
  local bSent = storeModule:BuyChargeGoods(chargeType, goodsID)
  _SP.Logger.LogFormat("[StoreV2 GM] BuyChargeGoods goodsID[%s] paySent[%s]", tostring(goodsID), tostring(bSent))
end

function GMSystem:StoreV2_PrintStoreGoodsList(Param1, Param2)
  local storeModule = self:_GetStoreV2Module()
  if nil == storeModule then
    return
  end
  local chargeType = tonumber(Param1[1]) or _SP.DataManager.DataEnumTypeConfig.ChargeType.StoreGift
  local goodsList = storeModule:GetGoodsList(chargeType)
  _SP.Logger.LogFormat("[StoreV2 GM] StoreGoodsList chargeType[%s]", tostring(chargeType))
  if nil ~= goodsList then
    _SP.Logger.LogTable("[StoreV2 GM] StoreGoodsList", goodsList)
  end
end

function GMSystem:StoreV2_BuyItemGoods(Param1, Param2)
  local storeModule = self:_GetStoreV2Module()
  if nil == storeModule then
    return
  end
  local chargeType = tonumber(Param1[1])
  local goodsID = tonumber(Param1[2])
  local num = tonumber(Param1[3]) or 1
  if nil == chargeType or nil == goodsID then
    _SP.Logger.LogError("[StoreV2 GM] BuyItemGoods invalid chargeType/goodsID")
    return
  end
  local goodsInfo = storeModule:GetGoodsByID(chargeType, goodsID)
  if nil ~= goodsInfo then
    local bCheck, errCode = storeModule:CheckBuyGoods(chargeType, goodsInfo, num)
    _SP.Logger.LogFormat("[StoreV2 GM] BuyItemGoods check chargeType[%s] goodsID[%s] pass[%s] errCode[%s]", tostring(chargeType), tostring(goodsID), tostring(bCheck), tostring(errCode))
  else
    _SP.Logger.LogFormat("[StoreV2 GM] BuyItemGoods goodsInfo nil chargeType[%s] goodsID[%s]", tostring(chargeType), tostring(goodsID))
  end
  local bOk = storeModule:BuyItemGoods(chargeType, goodsID, num)
  _SP.Logger.LogFormat("[StoreV2 GM] BuyItemGoods chargeType[%s] goodsID[%s] num[%s] ok[%s]", tostring(chargeType), tostring(goodsID), tostring(num), tostring(bOk))
end

function GMSystem:StoreV2_PrintGoodsByID(Param1, Param2)
  local storeModule = self:_GetStoreV2Module()
  if nil == storeModule then
    return
  end
  local chargeType = tonumber(Param1[1])
  local goodsID = tonumber(Param1[2])
  if nil == chargeType or nil == goodsID then
    _SP.Logger.LogError("[StoreV2 GM] PrintGoodsByID invalid chargeType/goodsID")
    return
  end
  local goods = storeModule:GetGoodsByID(chargeType, goodsID)
  _SP.Logger.LogFormat("[StoreV2 GM] GoodsByID chargeType[%s] goodsID[%s] hit[%s]", tostring(chargeType), tostring(goodsID), tostring(nil ~= goods))
  if nil ~= goods then
    _SP.Logger.LogTable("[StoreV2 GM] GoodsByID", goods)
  end
end

function GMSystem:StoreV2_PrintGoodsGroupedByTab(Param1, Param2)
  local storeModule = self:_GetStoreV2Module()
  if nil == storeModule then
    return
  end
  local chargeType = tonumber(Param1[1]) or _SP.DataManager.DataEnumTypeConfig.ChargeType.StoreGift
  local grouped = storeModule:GetGoodsGroupedByTab(chargeType)
  if nil == grouped then
    _SP.Logger.LogFormat("[StoreV2 GM] GoodsGroupedByTab chargeType[%s] nil", tostring(chargeType))
    return
  end
  for subStoreID, goodsList in pairs(grouped) do
    local count = 0
    for _ in pairs(goodsList) do
      count = count + 1
    end
    _SP.Logger.LogFormat("[StoreV2 GM] GroupedByTab chargeType[%s] subStoreID[%s] count[%s]", tostring(chargeType), tostring(subStoreID), tostring(count))
  end
  _SP.Logger.LogTable("[StoreV2 GM] GoodsGroupedByTab", grouped)
end

function GMSystem:StoreV2_PrintGoodsBySubTab(Param1, Param2)
  local storeModule = self:_GetStoreV2Module()
  if nil == storeModule then
    return
  end
  local chargeType = tonumber(Param1[1])
  local subStoreID = tonumber(Param1[2])
  if nil == chargeType or nil == subStoreID then
    _SP.Logger.LogError("[StoreV2 GM] PrintGoodsBySubTab invalid chargeType/subStoreID")
    return
  end
  local goodsList = storeModule:GetGoodsBySubTab(chargeType, subStoreID)
  if nil == goodsList then
    _SP.Logger.LogFormat("[StoreV2 GM] GoodsBySubTab chargeType[%s] subStoreID[%s] nil", tostring(chargeType), tostring(subStoreID))
    return
  end
  _SP.Logger.LogFormat("[StoreV2 GM] GoodsBySubTab chargeType[%s] subStoreID[%s] size[%s]", tostring(chargeType), tostring(subStoreID), tostring(#goodsList))
  _SP.Logger.LogTable("[StoreV2 GM] GoodsBySubTab", goodsList)
end

function GMSystem:_StoreV2_BuildFakeStoreGoods(ids, currencyType, currencyParam)
  local goods = {}
  for i = 1, #ids do
    local discStart = 1 == i and 1 or 0
    local discEnd = 1 == i and 9999999999 or 0
    goods[#goods + 1] = {
      id = ids[i],
      item_id = 21100000 + i,
      item_num = 1,
      currency_type = currencyType,
      currency_param = currencyParam,
      original_price = tostring(6 * i),
      on_shelf_time = 0,
      take_down_time = 0,
      limit_count_once = 10,
      limit_type = 0,
      limit_param = 0,
      limit_count = 0,
      requirement_type = 0,
      requirement_param = {},
      discount_price = tostring(3 * i),
      discount_start_time = discStart,
      discount_end_time = discEnd,
      fake_origin_price = tostring(8 * i),
      remaining_count = 5,
      requirement_met = true
    }
  end
  return goods
end

function GMSystem:_StoreV2_BuildErrorStoreGoods(ids, currencyType, currencyParam)
  local EnumConfig = _SP.DataManager.DataEnumTypeConfig
  local Daily = EnumConfig.StoreLimitType.Daily
  local PlayerLv = EnumConfig.StoreRequirementType.PlayerLv
  local variants = {
    {
      limitType = 0,
      remaining = 5,
      met = false,
      reqType = PlayerLv,
      price = 6
    },
    {
      limitType = Daily,
      remaining = 0,
      met = true,
      reqType = 0,
      price = 6
    },
    {
      limitType = 0,
      remaining = 5,
      met = true,
      reqType = 0,
      price = 999999999
    }
  }
  local goods = {}
  for i = 1, #ids do
    local v = variants[i] or variants[#variants]
    goods[#goods + 1] = {
      id = ids[i],
      item_id = 21100000 + i,
      item_num = 1,
      currency_type = currencyType,
      currency_param = currencyParam,
      original_price = tostring(v.price),
      on_shelf_time = 0,
      take_down_time = 0,
      limit_count_once = 10,
      limit_type = v.limitType,
      limit_param = 0,
      limit_count = 0,
      requirement_type = v.reqType,
      requirement_param = {},
      discount_price = tostring(3 * i),
      discount_start_time = 0,
      discount_end_time = 0,
      fake_origin_price = tostring(8 * i),
      remaining_count = v.remaining,
      requirement_met = v.met
    }
  end
  return goods
end

function GMSystem:_StoreV2_BuildFakeChargeGoods(ids)
  local goods = {}
  for i = 1, #ids do
    goods[#goods + 1] = {
      id = ids[i],
      charge_id = 100000 + ids[i],
      item_id = 770001,
      base_num = 60 * i,
      double_bonus_num = 1 == i and 60 or 0,
      bonus_num = 6 * i,
      is_first_charge = 1 == i
    }
  end
  return goods
end

function GMSystem:StoreV2_MockGiftGoodsList(Param1, Param2)
  local storeModule = self:_GetStoreV2Module()
  if nil == storeModule then
    return
  end
  local giftStore = storeModule.SubSystems.Store_Gift
  local chargeType = _SP.DataManager.DataEnumTypeConfig.ChargeType.StoreGift
  local ids = {
    10001,
    10002,
    10008,
    10009,
    10012,
    10013
  }
  local FiatType = _SP.DataManager.DataEnumTypeConfig.StoreCurrencyType.FiatCurrency
  local goods = self:_StoreV2_BuildFakeStoreGoods(ids, FiatType, 100010001)
  local Msg = {
    result = 0,
    charge_type = chargeType,
    goods = goods
  }
  _SP.Logger.LogFormat("[StoreV2 GM] MockGiftGoodsList inject count[%s]", tostring(#goods))
  giftStore:OnRecvGoodsList(Msg)
end

function GMSystem:StoreV2_MockItemGoodsList(Param1, Param2)
  local storeModule = self:_GetStoreV2Module()
  if nil == storeModule then
    return
  end
  local itemStore = storeModule.SubSystems.Store_Item
  local chargeType = _SP.DataManager.DataEnumTypeConfig.ChargeType.StoreItem
  local ids = {
    30001,
    30002,
    30003,
    30004,
    30005
  }
  local GameCurrency = _SP.DataManager.DataEnumTypeConfig.StoreCurrencyType.GameCurrency
  local goods = self:_StoreV2_BuildFakeStoreGoods(ids, GameCurrency, 21100003)
  local Msg = {
    result = 0,
    charge_type = chargeType,
    goods = goods
  }
  _SP.Logger.LogFormat("[StoreV2 GM] MockItemGoodsList inject count[%s]", tostring(#goods))
  itemStore:OnRecvGoodsList(Msg)
end

function GMSystem:StoreV2_MockItemErrorGoodsList(Param1, Param2)
  local storeModule = self:_GetStoreV2Module()
  if nil == storeModule then
    return
  end
  local itemStore = storeModule.SubSystems.Store_Item
  local chargeType = _SP.DataManager.DataEnumTypeConfig.ChargeType.StoreItem
  local ids = {
    30001,
    30002,
    30003
  }
  local GameCurrency = _SP.DataManager.DataEnumTypeConfig.StoreCurrencyType.GameCurrency
  local goods = self:_StoreV2_BuildErrorStoreGoods(ids, GameCurrency, 21100003)
  local Msg = {
    result = 0,
    charge_type = chargeType,
    goods = goods
  }
  _SP.Logger.LogFormat("[StoreV2 GM] MockItemErrorGoodsList inject count[%s] (30001\230\156\170\230\187\161\232\182\179/30002\229\148\174\231\189\132/30003\232\180\167\229\184\129\228\184\141\232\182\179)", tostring(#goods))
  itemStore:OnRecvGoodsList(Msg)
end

function GMSystem:StoreV2_MockChargeGoodsList(Param1, Param2)
  local storeModule = self:_GetStoreV2Module()
  if nil == storeModule then
    return
  end
  local chargeStore = storeModule.SubSystems.ChargeStore
  local ids = {
    1001,
    1002,
    1003,
    1004
  }
  local goods = self:_StoreV2_BuildFakeChargeGoods(ids)
  local Msg = {result = 0, goods_list = goods}
  _SP.Logger.LogFormat("[StoreV2 GM] MockChargeGoodsList inject count[%s]", tostring(#goods))
  chargeStore:OnRecvChargeGoodsList(Msg)
end

function GMSystem:StoreV2_MockAllGoodsList(Param1, Param2)
  self:StoreV2_MockGiftGoodsList(Param1, Param2)
  self:StoreV2_MockItemGoodsList(Param1, Param2)
  self:StoreV2_MockChargeGoodsList(Param1, Param2)
end

function GMSystem:_StoreV2_GetCumulativeSignGiftID(storeModule, value)
  local giftID = tonumber(value)
  if nil ~= giftID and 0 ~= giftID then
    if nil ~= storeModule:GetCumulativeSignGiftByID(giftID) then
      return giftID
    end
    return nil
  end
  local gift = storeModule:GetCurrentCumulativeSignGift()
  if nil ~= gift then
    return gift.ID
  end
  local firstGiftID
  for localGiftID in pairs(storeModule:GetAllCumulativeSignGifts()) do
    if nil == firstGiftID or firstGiftID > localGiftID then
      firstGiftID = localGiftID
    end
  end
  return firstGiftID
end

function GMSystem:StoreV2_CumulativeSignGift_Open(Param1, Param2)
  local chargeTypeConfig = _SP.DataManager.DataEnumTypeConfig.ChargeType
  local chargeType = chargeTypeConfig and chargeTypeConfig.CumulativeSignGift or nil
  if nil == chargeType then
    _SP.Logger.LogError("[StoreV2 CumulativeSignGift GM] ChargeType.CumulativeSignGift is not exported")
    return
  end
  self:_StoreV2_OpenStore(chargeType)
end

function GMSystem:StoreV2_CumulativeSignGift_RequestList(Param1, Param2)
  local storeModule = self:_GetStoreV2Module()
  if nil == storeModule then
    return
  end
  local bAccepted = storeModule:RequestCumulativeSignGiftList()
  _SP.Logger.LogFormat("[StoreV2 CumulativeSignGift GM] request list sent[%s]", tostring(bAccepted))
end

function GMSystem:StoreV2_CumulativeSignGift_Print(Param1, Param2)
  local storeModule = self:_GetStoreV2Module()
  if nil == storeModule then
    return
  end
  local giftID = self:_StoreV2_GetCumulativeSignGiftID(storeModule, Param1[1])
  if nil == giftID then
    _SP.Logger.LogError("[StoreV2 CumulativeSignGift GM] no valid gift config")
    return
  end
  _SP.Logger.LogTable("[StoreV2 CumulativeSignGift GM] Gift", storeModule:GetCumulativeSignGiftByID(giftID))
  _SP.Logger.LogTable("[StoreV2 CumulativeSignGift GM] State", storeModule:GetCumulativeSignGiftState(giftID))
  _SP.Logger.LogTable("[StoreV2 CumulativeSignGift GM] ClaimableDays", storeModule:GetCumulativeSignGiftClaimableDays(giftID))
  _SP.Logger.LogFormat("[StoreV2 CumulativeSignGift GM] authoritative list ready[%s]", tostring(storeModule:IsCumulativeSignGiftListReady()))
  local currentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local storeUIModule = currentModule and currentModule.SubModules and currentModule.SubModules.StoreUIModule
  local cumulativeSignGiftUI = storeUIModule and storeUIModule:GetSubModuleSystem("CumulativeSignGiftStoreUI") or nil
  local renderModel = cumulativeSignGiftUI and cumulativeSignGiftUI:GetRenderModel() or nil
  if renderModel and renderModel.GiftID == giftID then
    _SP.Logger.LogFormat("[StoreV2 CumulativeSignGift GM] CurrencySymbol[%s] PriceNumber[%s] visible[%s] chargeID[%s]", tostring(renderModel.CurrencySymbol), tostring(renderModel.PriceNumber), tostring(renderModel.bVisible), tostring(renderModel.ChargeID))
    _SP.Logger.LogTable("[StoreV2 CumulativeSignGift GM] RenderModel.PaymentInfo", renderModel.PaymentInfo)
  else
    _SP.Logger.LogFormat("[StoreV2 CumulativeSignGift GM] RenderModel price unavailable giftID[%s]", tostring(giftID))
  end
end

function GMSystem:StoreV2_CumulativeSignGift_Buy(Param1, Param2)
  local storeModule = self:_GetStoreV2Module()
  if nil == storeModule then
    return
  end
  local giftID = self:_StoreV2_GetCumulativeSignGiftID(storeModule, Param1[1])
  if nil == giftID then
    _SP.Logger.LogError("[StoreV2 CumulativeSignGift GM] no valid gift config")
    return
  end
  local chargeTypeConfig = _SP.DataManager.DataEnumTypeConfig.ChargeType
  local chargeType = chargeTypeConfig and chargeTypeConfig.CumulativeSignGift or nil
  if nil == chargeType then
    _SP.Logger.LogError("[StoreV2 CumulativeSignGift GM] ChargeType.CumulativeSignGift is not exported")
    return
  end
  local bAccepted = storeModule:BuyChargeGoods(chargeType, giftID)
  _SP.Logger.LogFormat("[StoreV2 CumulativeSignGift GM] buy GiftID[%s] accepted[%s]", tostring(giftID), tostring(bAccepted))
end

function GMSystem:StoreV2_CumulativeSignGift_Claim(Param1, Param2)
  local storeModule = self:_GetStoreV2Module()
  if nil == storeModule then
    return
  end
  local giftID = self:_StoreV2_GetCumulativeSignGiftID(storeModule, Param1[1])
  local bAccepted = nil ~= giftID and storeModule:RequestClaimCumulativeSignGift(giftID) or false
  _SP.Logger.LogFormat("[StoreV2 CumulativeSignGift GM] claim GiftID[%s] accepted[%s]", tostring(giftID), tostring(bAccepted))
end

function GMSystem:StoreV2_MonthCardReward_RequestState(Param1, Param2)
  local storeModule = self:_GetStoreV2Module()
  if nil == storeModule then
    return
  end
  local bAccepted = storeModule:RequestCumulativePurchaseRewardState()
  _SP.Logger.LogFormat("[StoreV2 MonthCardReward GM] request state sent[%s]", tostring(bAccepted))
end

function GMSystem:StoreV2_MonthCardReward_Print(Param1, Param2)
  local storeModule = self:_GetStoreV2Module()
  if nil == storeModule then
    return
  end
  _SP.Logger.LogFormat("[StoreV2 MonthCardReward GM] configReady[%s] activityActive[%s]", tostring(storeModule:IsCumulativePurchaseRewardConfigReady()), tostring(storeModule:IsCumulativePurchaseRewardActive()))
  _SP.Logger.LogTable("[StoreV2 MonthCardReward GM] Status", storeModule:GetCumulativePurchaseRewardStatus())
  _SP.Logger.LogTable("[StoreV2 MonthCardReward GM] Items", storeModule:GetCumulativePurchaseRewardItems())
  _SP.Logger.LogTable("[StoreV2 MonthCardReward GM] ActivityTime", storeModule:GetCumulativePurchaseRewardActivityTime())
  _SP.Logger.LogFormat("[StoreV2 MonthCardReward GM] currentTime[%s]", tostring(storeModule:GetCumulativePurchaseRewardCurrentTime()))
end

function GMSystem:StoreV2_MonthCardReward_Claim(Param1, Param2)
  local storeModule = self:_GetStoreV2Module()
  if nil == storeModule then
    return
  end
  local status = storeModule:GetCumulativePurchaseRewardStatus()
  _SP.Logger.LogFormat("[StoreV2 MonthCardReward GM] pre-claim bBig[%s] bMonth[%s] bClaimed[%s] bClaimable[%s]", tostring(status and status.bBigCardOwned), tostring(status and status.bMonthCardActive), tostring(status and status.bClaimed), tostring(status and status.bClaimable))
  local bAccepted = storeModule:RequestClaimCumulativePurchaseReward()
  _SP.Logger.LogFormat("[StoreV2 MonthCardReward GM] claim accepted[%s]", tostring(bAccepted))
end

function GMSystem:OpenActivityMainUI(Param1)
  local ActivityID = tonumber(Param1[1]) or 0
  local SwtichParams = {ActivityID = ActivityID}
  _SP.SystemFunctionController:SwitchMutexGroup("ActivityMainEntry", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "GM_Active", SwtichParams)
end

function GMSystem:GM_SimulateActivityMainJump(Param1)
  local RawActivityID = Param1 and Param1[1]
  local SystemParams = {}
  if nil ~= RawActivityID and "" ~= RawActivityID then
    SystemParams.IntArgs = {
      tonumber(RawActivityID) or RawActivityID
    }
  end
  _SP.SystemFunctionController:SwitchMutexGroup("ActivityMainEntry", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "SystemJump", SystemParams)
end

function GMSystem:SetShowActivityIDInActivityTab(Param1, Param2)
  if self.bGMDebugShowActivityIDInActivityTab == nil then
    self.bGMDebugShowActivityIDInActivityTab = false
  end
  self.bGMDebugShowActivityIDInActivityTab = not Param2 or Param2.CheckBoxSaveValue ~= true
end

function GMSystem:ReqActivityList()
  self.ActivityModule = _SP.ModuleManager.CurrentModule.SubModules.Activity
  self.ActivityModule:RequestActivityList()
end

function GMSystem:ReqUnlockActivity(Param1)
  self.ActivityModule = _SP.ModuleManager.CurrentModule.SubModules.Activity
  local ActivityID = tonumber(Param1[1]) or 0
  self.ActivityModule:RequestUnlockActivity(ActivityID)
end

function GMSystem:ReqSignInActivityData(Param1)
  self.SignInActivityModule = _SP.ModuleManager.CurrentModule.SubModules.SignInActivity
  local ActivityID = tonumber(Param1[1]) or 0
  self.SignInActivityModule:SetActivityID(ActivityID)
  self.SignInActivityModule:RequestSignInActivityData(ActivityID)
end

function GMSystem:ReqClaimSignInReward(Param1)
  self.SignInActivityModule = _SP.ModuleManager.CurrentModule.SubModules.SignInActivity
  local ActivityID = tonumber(Param1[1]) or 0
  local Day = tonumber(Param1[2]) or 0
  self.SignInActivityModule:RequestClaimSignInActivityReward(ActivityID, Day)
end

function GMSystem:ModifySignInActivityData(Param1)
  self.FakeSignInActivity = _SP.ModuleManager.CurrentModule.SubModules.FakeNetWork.SubSystems.FakeSignInActivity
  local ActivityID = tonumber(Param1[1]) or 0
  local SignOrNot = 1 == tonumber(Param1[2])
  self.FakeSignInActivity:ModifySignInActivityData(ActivityID, SignOrNot)
end

function GMSystem:SignInActivityPop(Param1)
  self.SignInActivityModule = _SP.ModuleManager.CurrentModule.SubModules.SignInActivity
  self.SignInActivitySystem = self.SignInActivityModule:GetSignInActivitySystem()
  local ActivityID = tonumber(Param1[1]) or 0
  local MsgSignActivityData = self.SignInActivitySystem:GetDebugMsgActivityData(ActivityID)
  self.SignInActivitySystem:OnReceiveSignInActivityPop(MsgSignActivityData)
end

function GMSystem:ReqActivityTaskData(Param1)
  self.ActivityTaskModule = _SP.ModuleManager.CurrentModule.SubModules.ActivityTask
  local ActivityID = tonumber(Param1[1]) or 0
  self.ActivityTaskModule:SetActivityID(ActivityID)
  self.ActivityTaskModule:RequestActivityTaskData(ActivityID)
end

function GMSystem:ReqClaimActivityTaskReward(Param1)
  self.ActivityTaskModule = _SP.ModuleManager.CurrentModule.SubModules.ActivityTask
  local TaskID = tonumber(Param1[1]) or 0
  self.ActivityTaskModule:RequestActivityTaskReward(TaskID)
end

function GMSystem:ReqClaimActivityTaskAllReward(Param1)
  self.ActivityTaskModule = _SP.ModuleManager.CurrentModule.SubModules.ActivityTask
  local ActivityID = tonumber(Param1[1]) or 0
  self.ActivityTaskModule:RequestActivityTaskAllReward(ActivityID)
end

function GMSystem:PrintAllActivityTaskData()
  self.ActivityTaskModule = _SP.ModuleManager.CurrentModule.SubModules.ActivityTask
  self.ActivityTaskModule:GM_PrintAllActivityTaskData()
end

function GMSystem:PrintCurrentActivityTaskData()
  self.ActivityTaskModule = _SP.ModuleManager.CurrentModule.SubModules.ActivityTask
  self.ActivityTaskModule:GM_PrintCurrentActivityTaskData()
end

function GMSystem:GM_PrintActivityExposureData(Param1)
  local ActivityID = tonumber(Param1 and Param1[1]) or 0
  if ActivityID <= 0 then
    _SP.Logger.LogWarn("GMSystem:GM_PrintActivityExposureData invalid ActivityID:%s", tostring(Param1 and Param1[1]))
    return false
  end
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local ActivityExposureModule = CurrentModule and CurrentModule:GetSubModule("ActivityExposure")
  if not ActivityExposureModule or type(ActivityExposureModule.GM_PrintActivityExposureData) ~= "function" then
    _SP.Logger.LogWarn("GMSystem:GM_PrintActivityExposureData ActivityExposure module is unavailable! ActivityID:%d. Please Retry in ActivityMainUI", ActivityID)
    return false
  end
  return ActivityExposureModule:GM_PrintActivityExposureData(ActivityID)
end

function GMSystem:GM_ActivityAbyssGlimpse_RequestData()
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local AbyssModule = CurrentModule and CurrentModule:GetSubModule("AbyssSystem")
  if not AbyssModule or not AbyssModule:GetAbyssMainSystem() then
    _SP.Logger.LogWarn("[ActivityAbyssGlimpse][GM] AbyssSystem is unavailable in current MainModule")
    return false
  end
  AbyssModule:InitNetData(nil)
  _SP.Logger.Log("[ActivityAbyssGlimpse][GM] Abyss info request sent; print data after the server response")
  return true
end

function GMSystem:GM_ActivityAbyssGlimpse_PrintData()
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local ActivityModule = CurrentModule and CurrentModule:GetSubModule("ActivityAbyssGlimpseUI")
  if not ActivityModule then
    _SP.Logger.LogWarn("[ActivityAbyssGlimpse][GM] ActivityAbyssGlimpseUI is not loaded; open the activity center first")
    return false
  end
  return ActivityModule:GM_PrintData()
end

function GMSystem:GM_ActivityAbyssGlimpse_RefreshRedDots()
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local ActivityModule = CurrentModule and CurrentModule:GetSubModule("Activity")
  local ActivityCenterSystem = ActivityModule and ActivityModule:GetActivityCenterSystem()
  if not ActivityCenterSystem then
    _SP.Logger.LogWarn("[ActivityAbyssGlimpse][GM] Activity center system is unavailable in current MainModule")
    return false
  end
  return ActivityCenterSystem:GM_RefreshAndPrintAbyssGlimpseRedDots()
end

local function GetMultiRewardActivityModuleForGM()
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local MultiRewardActivityModule = CurrentModule and CurrentModule:GetSubModule("MultiRewardActivity")
  if not MultiRewardActivityModule then
    _SP.Logger.LogWarn("[MRA][GM] MultiRewardActivity submodule is unavailable in the current MainModule")
    return nil
  end
  return MultiRewardActivityModule
end

function GMSystem:GM_MultiRewardActivity_RequestData(Param1)
  local MultiRewardActivityModule = GetMultiRewardActivityModuleForGM()
  if not MultiRewardActivityModule then
    return false
  end
  local PlayType = tonumber(Param1 and Param1[1])
  local TargetID = tonumber(Param1 and Param1[2])
  local PlayTypeConfig = _SP.DataManager.DataEnumTypeConfig.MultiRewardActivityPlayType
  if not (PlayTypeConfig and (PlayType == PlayTypeConfig.Dungeon or PlayType == PlayTypeConfig.Wanted) and TargetID) or TargetID <= 0 then
    _SP.Logger.LogWarnFormat("[MRA][GM] invalid query parameters, PlayType=%s TargetID=%s", tostring(Param1 and Param1[1]), tostring(Param1 and Param1[2]))
    return false
  end
  MultiRewardActivityModule:RequestMultiRewardActivityData(PlayType, TargetID)
  local Data = MultiRewardActivityModule:GetMultiRewardActivityData(PlayType, TargetID)
  if not Data then
    _SP.Logger.LogFormat("[MRA][GM] request registered, PlayType=%d TargetID=%d; no current activity snapshot, check again after activity data updates", PlayType, TargetID)
    return true
  end
  _SP.Logger.LogFormat("[MRA][GM] request registered; cached snapshot ActivityID=%d PlayType=%d TargetID=%d CountType=%d Count=%d Factor=%d RemainCount=%s CountReady=%s", Data.ActivityID, Data.MultiRewardActivityPlayType, Data.DungeonID, Data.CountType, Data.Count, Data.Factor, tostring(Data.RemainCount), tostring(Data.bCountReady))
  return true
end

function GMSystem:GM_MultiRewardActivity_ForceRefreshCount(Param1)
  local MultiRewardActivityModule = GetMultiRewardActivityModuleForGM()
  if not MultiRewardActivityModule then
    return false
  end
  local ActivityID = tonumber(Param1 and Param1[1]) or 0
  local System = MultiRewardActivityModule:GetMultiRewardActivitySystem()
  if not System or type(System.GM_ForceRefreshActivityCount) ~= "function" then
    _SP.Logger.LogWarn("[MRA][GM] MultiRewardActivity system is unavailable")
    return false
  end
  local bRequested = System:GM_ForceRefreshActivityCount(ActivityID)
  _SP.Logger.LogFormat("[MRA][GM] force count request ActivityID=%d accepted=%s; print status again after the server response", ActivityID, tostring(bRequested))
  return bRequested
end

function GMSystem:GM_MultiRewardActivity_PrintStatus()
  local MultiRewardActivityModule = GetMultiRewardActivityModuleForGM()
  if not MultiRewardActivityModule then
    return false
  end
  local System = MultiRewardActivityModule:GetMultiRewardActivitySystem()
  if not System or type(System.GM_PrintStatus) ~= "function" then
    _SP.Logger.LogWarn("[MRA][GM] MultiRewardActivity system is unavailable")
    return false
  end
  return System:GM_PrintStatus()
end

local function GetLevelRewardModule()
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local LevelRewardModule = CurrentModule and CurrentModule:GetSubModule("LevelReward")
  if not LevelRewardModule then
    _SP.Logger.LogWarn("GMSystem:GetLevelRewardModule LevelReward module not found in current MainModule")
    return nil
  end
  return LevelRewardModule
end

local function GetLevelRewardUIModule()
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local LevelRewardUIModule = CurrentModule and CurrentModule:GetSubModule("LevelRewardUI")
  if not LevelRewardUIModule then
    _SP.Logger.LogWarn("GMSystem:GetLevelRewardUIModule LevelRewardUI module not found in current MainModule")
    return nil
  end
  return LevelRewardUIModule
end

function GMSystem:GM_LevelReward_PrintSummary()
  local LevelRewardModule = GetLevelRewardModule()
  if not LevelRewardModule then
    return
  end
  LevelRewardModule:GM_PrintLevelRewardSummary()
end

function GMSystem:GM_LevelReward_PrintAllData()
  local LevelRewardModule = GetLevelRewardModule()
  if not LevelRewardModule then
    return
  end
  LevelRewardModule:GM_PrintAllLevelRewardData()
end

function GMSystem:GM_LevelReward_PrintDataByLevel(Param1)
  local LevelRewardModule = GetLevelRewardModule()
  if not LevelRewardModule then
    return
  end
  local Level = tonumber(Param1 and Param1[1]) or 0
  LevelRewardModule:GM_PrintLevelRewardDataByLevel(Level)
end

function GMSystem:GM_LevelReward_PrintAllUIData()
  local LevelRewardUIModule = GetLevelRewardUIModule()
  if not LevelRewardUIModule then
    return
  end
  LevelRewardUIModule:GM_PrintAllLevelRewardUIData()
end

function GMSystem:GM_LevelReward_RequestData()
  local LevelRewardModule = GetLevelRewardModule()
  if not LevelRewardModule then
    return
  end
  LevelRewardModule:RequestLevelRewardData()
end

function GMSystem:GM_LevelReward_ClaimAll()
  local LevelRewardModule = GetLevelRewardModule()
  if not LevelRewardModule then
    return
  end
  LevelRewardModule:RequestAllLevelReward()
end

function GMSystem:GetPreviewItemIDByActivityID(Param1)
  self.ActivityTaskModule = _SP.ModuleManager.CurrentModule.SubModules.ActivityTask
  local PreviewItemID = tonumber(self.ActivityTaskModule:GetPreviewItemIDByActivityID(Param1[1])) or 0
  _SP.Logger.LogFormat("[GM] GetPreviewItemIDByActivityID: %d", PreviewItemID)
end

function GMSystem:ShowFeatureInfo(Param1)
  self.featureInfo = _SP.ModuleManager.CurrentModule.SubModules.FeatureInfo
  self.featureInfo:ShowFeatureInfo(Param1[1])
end

function GMSystem:ReqDailyMissionActivityPoint(Param1)
  self.DailyMissionSys = _SP.ModuleManager.CurrentModule.SubModules.DailyMissions
  self.DailyMissionSys:Req_DailyMissionActivePoint(Param1[1])
end

function GMSystem:ReqDailyMissionReward(Param1)
  self.DailyMissionSys = _SP.ModuleManager.CurrentModule.SubModules.DailyMissions
  self.DailyMissionSys:Req_DailyMissionReward()
end

function GMSystem:ReqWantedPosterAdventure(Param1)
  self.Adventure = _SP.ModuleManager.CurrentModule.SubModules.Adventure
  self.Adventure:ShowAdventure(tonumber(Param1[1]))
end

function GMSystem:ReqWantedPosterAdventureContent(Param1)
  self.Adventure = _SP.ModuleManager.CurrentModule.SubModules.Adventure
  self.Adventure:GetAdventureContent()
end

function GMSystem:ReqWantedPosterAdventureNextContent(Param1)
  self.Adventure = _SP.ModuleManager.CurrentModule.SubModules.Adventure
  self.Adventure:GetNextContent(tonumber(Param1[1]))
end

function GMSystem:EnableArmDrawDebugLagMarkers(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if _SP.CameraDebuggerSystem then
    _SP.CameraDebuggerSystem:EnableArmDrawDebugLagMarkers(not CurrentValue)
    self.currentCheckBoxValue[Text] = _SP.CameraDebuggerSystem:IsEnableArmDrawDebugLagMarkers()
  end
end

function GMSystem:EnableArmDrawDebugOffsetInfo(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if _SP.CameraDebuggerSystem then
    _SP.CameraDebuggerSystem:EnableArmDrawDebugOffsetInfo(not CurrentValue)
    self.currentCheckBoxValue[Text] = _SP.CameraDebuggerSystem:IsEnableArmDrawDebugOffsetInfo()
  end
end

function GMSystem:EnableArmDrawDebugArmInfo(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if _SP.CameraDebuggerSystem then
    _SP.CameraDebuggerSystem:EnableArmDrawDebugArmInfo(not CurrentValue)
    self.currentCheckBoxValue[Text] = _SP.CameraDebuggerSystem:IsEnableArmDrawDebugArmInfo()
  end
end

function GMSystem:EnableArmDrawCameraTrack(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if _SP.CameraDebuggerSystem then
    _SP.CameraDebuggerSystem:EnableArmDrawCameraTrack(not CurrentValue, 10.0)
    self.currentCheckBoxValue[Text] = _SP.CameraDebuggerSystem:IsEnableArmDrawCameraTrack()
  end
end

function GMSystem:EnableDrawDebugCamera(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if _SP.CameraDebuggerSystem then
    _SP.CameraDebuggerSystem:EnableDrawDebugCamera(not CurrentValue, 10.0)
    self.currentCheckBoxValue[Text] = _SP.CameraDebuggerSystem:IsEnableDrawDebugCamera()
  end
end

function GMSystem:EnableDrawYawLimit(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if _SP.CameraDebuggerSystem then
    _SP.CameraDebuggerSystem:EnableDrawYawLimit(not CurrentValue, 10.0)
    self.currentCheckBoxValue[Text] = _SP.CameraDebuggerSystem:IsEnableDrawYawLimit()
  end
end

function GMSystem:EnableDrawCameraStreamTree(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if _SP.CameraDebuggerSystem then
    _SP.CameraDebuggerSystem:EnableDrawCameraStreamTree(not CurrentValue, 10.0)
    self.currentCheckBoxValue[Text] = _SP.CameraDebuggerSystem:IsEnableDrawCameraStreamTree()
  end
end

function GMSystem:EnableCameraOffset(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if _SP.CameraDebuggerSystem then
    _SP.CameraDebuggerSystem:EnableCameraOffset(not CurrentValue, 10.0)
    self.currentCheckBoxValue[Text] = _SP.CameraDebuggerSystem:IsEnableCameraOffset()
  end
end

function GMSystem:ResetCameraRotation(Param1, Param2)
  if _SP.CameraSystem then
    _SP.CameraSystem:ResetCameraRotation()
  end
end

function GMSystem:DebugSetRelativeRotation(Param1, Param2)
  local Pitch = 0
  local Yaw = 0
  if Param1 then
    Pitch = tonumber(Param1[1] or 0)
    Yaw = tonumber(Param1[2] or 0)
  end
  if _SP.CameraDebuggerSystem then
    _SP.CameraDebuggerSystem:DebugSetRelativeRotation(UE.FRotator(Pitch, Yaw, 0))
  end
end

function GMSystem:ToggleIndoorCamera(Param1, Param2)
  if _SP.CameraDebuggerSystem then
    _SP.CameraDebuggerSystem:ToggleIndoorCamera()
  end
end

function GMSystem:PrintArmRelativeTransform()
  if _SP.CameraDebuggerSystem then
    _SP.CameraDebuggerSystem:PrintArmRelativeTransform()
  end
end

function GMSystem:DebugOverrideArmRotLagSpeed(Param1, Param2)
  local Speed = tonumber(Param1 and Param1[1])
  if nil == Speed then
    _SP.Logger.LogWarn("GMSystem:DebugOverrideArmRotLagSpeed invalid Speed input, expected a number")
    return
  end
  local Config = UE.FSPDebugCameraBoneOverrideConfig()
  Config.bSocketOffsetOverride = false
  Config.bTargetOffsetOverride = false
  Config.bActorOffsetOverride = false
  Config.bSpringArmLengthOverride = false
  Config.bCameraFOVOverride = false
  Config.bRotLagSpeedOverride = true
  Config.bForceEnableRotLag = true
  Config.RotLagSpeed = Speed
  UE.UPCameraEditorUtilFunctionLibrary.SPCameraEditorUtil_ForceSetBoneInfo(_SP.GetWorld(), Config)
  _SP.Logger.LogFormat("GMSystem:DebugOverrideArmRotLagSpeed RotLagSpeed=%s", tostring(Speed))
end

function GMSystem:DebugClearArmRotLagSpeed(Param1, Param2)
  UE.UPCameraEditorUtilFunctionLibrary.SPCameraEditorUtil_RemoveForceSetBoneInfo(_SP.GetWorld())
  _SP.Logger.Log("GMSystem:DebugClearArmRotLagSpeed bone info force overrides cleared")
end

function GMSystem:CameraPIEHotReload(Param1, Param2)
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.Camera.PIEHotReload")
end

function GMSystem:EnableDrawDebugCamera(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if _SP.CameraDebuggerSystem then
    _SP.CameraDebuggerSystem:EnableDrawDebugCamera(not CurrentValue, 10.0)
  end
  self.currentCheckBoxValue[Text] = not CurrentValue
end

function GMSystem:EnableDrawArmCollision(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  local CameraDebugger = _SP.CameraDebuggerSystem
  if CameraDebugger then
    CameraDebugger:EnableDrawArmCollision(not CurrentValue, 10.0)
    self.currentCheckBoxValue[Text] = CameraDebugger:IsEnableDrawArmCollision()
  else
    _SP.Logger.LogWarn("GMSystem:EnableDrawArmCollision CameraDebuggerSystem is nil; checkbox state not queried")
  end
end

function GMSystem:EnableDrawCameraFrustum(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  local CameraDebugger = _SP.CameraDebuggerSystem
  if CameraDebugger then
    CameraDebugger:EnableDrawCameraFrustum(not CurrentValue, 10.0)
    self.currentCheckBoxValue[Text] = CameraDebugger:IsEnableDrawCameraFrustum()
  else
    _SP.Logger.LogWarn("GMSystem:EnableDrawCameraFrustum CameraDebuggerSystem is nil; checkbox state not queried")
  end
end

function GMSystem.BuildCameraEPDebugMenu()
  local OutTable = {}
  if UE.USPCameraDebuggerSystem then
    local Names = UE.USPCameraDebuggerSystem.GetAllEPIDNames()
    for K, Name in pairs(Names) do
      local functionName = "EnableDebugEP_" .. Name
      table.insert(OutTable, {
        Text = Name,
        ExecuteFunc = functionName,
        IsCheckBox = true,
        SaveConfig = true
      })
      GMSystem[functionName] = function(InnerSelf, Param1, Param2)
        local Text = Param2.cmdInfo.Text
        local CurrentValue = InnerSelf.currentCheckBoxValue[functionName] or Param2.CheckBoxSaveValue
        if _SP.CameraDebuggerSystem then
          _SP.CameraDebuggerSystem:EnableEPDebugByName(not CurrentValue, Name)
        end
        InnerSelf.currentCheckBoxValue[functionName] = not CurrentValue
      end
    end
  end
  return OutTable
end

function GMSystem.BuildCameraEPIgnoreDebugMenu()
  local OutTable = {}
  if UE.USPCameraDebuggerSystem then
    local Names = UE.USPCameraDebuggerSystem.GetAllEPIDNames()
    for K, Name in pairs(Names) do
      local functionName = "EnableDebugIgnoreEP_" .. Name
      table.insert(OutTable, {
        Text = "Ignore" .. Name,
        ExecuteFunc = functionName,
        IsCheckBox = true,
        SaveConfig = true
      })
      GMSystem[functionName] = function(InnerSelf, Param1, Param2)
        local Text = Param2.cmdInfo.Text
        local CurrentValue = InnerSelf.currentCheckBoxValue[functionName] or Param2.CheckBoxSaveValue
        if _SP.CameraDebuggerSystem then
          _SP.CameraDebuggerSystem:EnableEPDebugIgnoreByName(not CurrentValue, Name)
        end
        InnerSelf.currentCheckBoxValue[functionName] = not CurrentValue
      end
    end
  end
  return OutTable
end

GMSystem.OnOpenDebugPanel = _SP.DeclarationUtil.LuaMultiCastDelegate()

function GMSystem:OpenDebugPanel()
  self.bGMPanelOpened = not self.bGMPanelOpened
  GMSystem.OnOpenDebugPanel:Broadcast(self.bGMPanelOpened)
end

GMSystem.DebugTable = {
  {
    title = "\230\181\139\232\175\1491",
    tag = "Text",
    data = {0}
  },
  {
    title = "\230\181\139\232\175\14922",
    tag = "Button",
    data = {},
    callback = function()
      _SP.Logger.Log("2222222222222222222222222222222")
    end
  },
  {
    title = "\230\181\139\232\175\149333",
    tag = "Input",
    data = {},
    parameterNum = 2,
    callback = function(parameter1, parameter2)
      _SP.Logger.Log("parameter1 = " .. parameter1 .. ",parameter2 = " .. parameter2)
    end
  }
}
GMSystem.Debug_Componts = {}

function GMSystem:GM_BattleField_QuickEndBattle(Param1, Param2)
  local battleField = _SP.ModuleManager.CurrentModule:GetSubModule("BattleFieldModule")
  if battleField then
    battleField:DestroyCurrentBattle()
  end
end

function GMSystem:GM_InstanceMananger_SystemFilter(Param1, Param2)
  local InstanceSystemModule = _SP.ModuleManager.CurrentModule:GetSubModule("InstanceSystemModule")
  if InstanceSystemModule then
    local systemType = tonumber(Param1[1]) or 0
    systemType = math.floor(systemType)
    InstanceSystemModule:SetSystemFilter(systemType)
  end
end

function GMSystem:GM_InstanceMananger_SetSpecialTime(Param1, Param2)
  local InstanceSystemModule = _SP.ModuleManager.CurrentModule:GetSubModule("InstanceSystemModule")
  if InstanceSystemModule then
    local id = tonumber(Param1[1]) or 0
    if id <= 0 then
      InstanceSystemModule:RequestSpecialTimeEnable(false, 0)
    else
      InstanceSystemModule:RequestSpecialTimeEnable(true, id)
    end
  end
end

function GMSystem:GM_InstanceMananger_TestLoadMobileJson(Param1, Param2)
  local InstanceSystemModule = _SP.ModuleManager.CurrentModule:GetSubModule("InstanceSystemModule")
  if InstanceSystemModule then
    InstanceSystemModule:TestLoadMobileJson()
  end
end

function GMSystem:SetAffixSystemEnable(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.Affix.bDisableAffixSystem 1", nil)
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.Affix.bDisableAffixSystem 0", nil)
  end
end

function GMSystem:Debug_SetAffixVisible(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  local AffixSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAffixSystem.StaticClass())
  if nil == AffixSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:AffixSystem is nil"))
    return
  end
  local bShow = AffixSystem:ToggleDebugDraw()
  if bShow == CurrentValue then
    AffixSystem:ToggleDebugDraw()
  end
end

function GMSystem:DebugNiagara_HiddenAllNiagara(Param1, Param2)
  local NiagaraSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPNiagaraManagerSystem.StaticClass())
  if nil == NiagaraSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:BuffSystem is nil"))
    return
  end
  NiagaraSystem:Debug_SetHiddenAllNiagara(true)
end

function GMSystem:DebugNiagara_UnHiddenAllNiagara(Param1, Param2)
  local NiagaraSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPNiagaraManagerSystem.StaticClass())
  if nil == NiagaraSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:BuffSystem is nil"))
    return
  end
  NiagaraSystem:Debug_SetHiddenAllNiagara(false)
end

function GMSystem:DebugNiagara_EnableSpawnNiagara(Param1, Param2)
  local NiagaraSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPNiagaraManagerSystem.StaticClass())
  if nil == NiagaraSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:BuffSystem is nil"))
    return
  end
  NiagaraSystem:Debug_SetEnableSpawnNiagara(true)
end

function GMSystem:DebugNiagara_UnEnableSpawnNiagara(Param1, Param2)
  local NiagaraSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPNiagaraManagerSystem.StaticClass())
  if nil == NiagaraSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:BuffSystem is nil"))
    return
  end
  NiagaraSystem:Debug_SetEnableSpawnNiagara(false)
end

function GMSystem:DebugNiagara_HiddenNiagara_UnKnown(Param1, Param2)
  local BuffSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPNiagaraManagerSystem.StaticClass())
  if nil == BuffSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:BuffSystem is nil"))
    return
  end
  BuffSystem:Debug_SetHiddenNiagara(0, true)
end

function GMSystem:DebugNiagara_UnHiddenNiagara_UnKnown(Param1, Param2)
  local BuffSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPNiagaraManagerSystem.StaticClass())
  if nil == BuffSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:BuffSystem is nil"))
    return
  end
  BuffSystem:Debug_SetHiddenNiagara(0, false)
end

function GMSystem:DebugNiagara_HiddenNiagara_Hero(Param1, Param2)
  local BuffSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPNiagaraManagerSystem.StaticClass())
  if nil == BuffSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:BuffSystem is nil"))
    return
  end
  BuffSystem:Debug_SetHiddenNiagara(1, true)
end

function GMSystem:DebugNiagara_UnHiddenNiagara_Hero(Param1, Param2)
  local BuffSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPNiagaraManagerSystem.StaticClass())
  if nil == BuffSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:BuffSystem is nil"))
    return
  end
  BuffSystem:Debug_SetHiddenNiagara(1, false)
end

function GMSystem:DebugNiagara_HiddenNiagara_Boss(Param1, Param2)
  local BuffSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPNiagaraManagerSystem.StaticClass())
  if nil == BuffSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:BuffSystem is nil"))
    return
  end
  BuffSystem:Debug_SetHiddenNiagara(2, true)
end

function GMSystem:DebugNiagara_UnHiddenNiagara_Boss(Param1, Param2)
  local BuffSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPNiagaraManagerSystem.StaticClass())
  if nil == BuffSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:BuffSystem is nil"))
    return
  end
  BuffSystem:Debug_SetHiddenNiagara(2, false)
end

function GMSystem:DebugNiagara_HiddenNiagara_Monster(Param1, Param2)
  local BuffSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPNiagaraManagerSystem.StaticClass())
  if nil == BuffSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:BuffSystem is nil"))
    return
  end
  BuffSystem:Debug_SetHiddenNiagara(3, true)
end

function GMSystem:DebugNiagara_UnHiddenNiagara_Monster(Param1, Param2)
  local BuffSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPNiagaraManagerSystem.StaticClass())
  if nil == BuffSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:BuffSystem is nil"))
    return
  end
  BuffSystem:Debug_SetHiddenNiagara(3, false)
end

function GMSystem:ToggleNavDebug()
  local NavModule = _SP.ModuleManager.CurrentModule.SubModules.NavigationSubModule
  if NavModule then
    NavModule:SetEnableDebug(not NavModule.bEnableDebug)
  else
    _SP.Logger.LogWarn("GMSystem:ToggleNavDebug - Nav System not found")
  end
end

function GMSystem:MapToggleDebug()
  local MapModule = _SP.ModuleManager.CurrentModule.SubModules.MapSubModule
  if MapModule then
    MapModule:SetEnableDebug(not MapModule.bEnableDebug)
  else
    _SP.Logger.LogWarn("GMSystem:MapToggleDebug - Map System not found")
  end
end

function GMSystem:MapToggleFog()
  local MapUIModule = _SP.ModuleManager.CurrentModule.SubModules.MapUISubModule
  if MapUIModule then
    MapUIModule.bDebugDisableFog = not MapUIModule.bDebugDisableFog
  end
end

function GMSystem:MapToggleBigMapDebugInfo()
  local MapUIModule = _SP.ModuleManager.CurrentModule.SubModules.MapUISubModule
  if MapUIModule then
    MapUIModule.bDebugBigMapInfo = not MapUIModule.bDebugBigMapInfo
  end
end

function GMSystem:ConvertStrToColor(StrValue)
  if not StrValue or "" == StrValue then
    _SP.Logger.LogWarn("ConvertStrToColor StrValue is nil or empty")
    return nil
  end
  local NumList = _SP.SPUtil.split(StrValue, "#")
  local R, G, B, A = tonumber(NumList[1]), tonumber(NumList[2]), tonumber(NumList[3]), tonumber(NumList[4])
  if not (R and G and B) or not A then
    _SP.Logger.LogWarn("GMSystem:ConvertStrToColor StrValue: %s is invalid", StrValue)
    return nil
  end
  return UE.FLinearColor(R, G, B, A)
end

function GMSystem:MapSetDuctUnlockColor(Params1)
  local MapUIModule = _SP.ModuleManager.CurrentModule.SubModules.MapUISubModule
  if MapUIModule then
    MapUIModule.DebugDuctUnlockColor = self:ConvertStrToColor(Params1[1])
  end
end

function GMSystem:MapSetDuctLockColor(Params1)
  local MapUIModule = _SP.ModuleManager.CurrentModule.SubModules.MapUISubModule
  if MapUIModule then
    MapUIModule.DebugDuctLockColor = self:ConvertStrToColor(Params1[1])
  end
end

function GMSystem:TestMapSetTag()
  local RoleManager = _SP.ModuleManager.CurrentModule.SubModules.RoleManager
  local X, Y, Z = RoleManager:GetCharacterLocation()
  local MapSys = _SP.ModuleManager.CurrentModule.SubModules.MapSubModule.SubSystems.Map
  local Param = MapSys:GetTagParam()
  Param.LocationX = X
  Param.LocationY = Y
  Param.LocationZ = Z
  Param.IconID = 1
  Param.SizeX = 5000
  Param.SizeY = 5000
  Param.bNeedShowRange = true
  MapSys:SetTagData(100, _SP.DataManager.DataEnumTypeConfig.MapTagType.BuffShop, 101, Param)
end

function GMSystem:TestMapRemoveTag()
  local MapSys = _SP.ModuleManager.CurrentModule.SubModules.MapSubModule.SubSystems.Map
  MapSys:RemoveTagData(100, _SP.DataManager.DataEnumTypeConfig.MapTagType.BuffShop, 101)
end

function GMSystem:TestTrackTag()
  self:TestMapSetTag()
end

function GMSystem:MapSetCircleRange()
  local RoleManager = _SP.ModuleManager.CurrentModule.SubModules.RoleManager
  local X, Y, Z = RoleManager:GetCharacterLocation()
  local MapSys = _SP.ModuleManager.CurrentModule.SubModules.MapSubModule.SubSystems.Map
  local Param = MapSys:GetTagParam()
  Param.SizeX = 5000
  Param.SizeY = 5000
  Param.LocationX = X
  Param.LocationY = Y
  Param.LocationZ = Z
  MapSys:SetTagData(100, _SP.DataManager.DataEnumTypeConfig.MapTagType.CircleRange, 101, Param)
end

function GMSystem:MapRemoveCircleRange()
  local MapSys = _SP.ModuleManager.CurrentModule.SubModules.MapSubModule.SubSystems.Map
  MapSys:RemoveTagData(100, _SP.DataManager.DataEnumTypeConfig.MapTagType.CircleRange, 101)
end

function GMSystem:MapSetPinchZoomDelta(Param1)
  local MapUIModule = _SP.ModuleManager.CurrentModule.SubModules.MapUISubModule
  if MapUIModule then
    local Value = tonumber(Param1[1])
    MapUIModule.DebugPinchZoomDelta = 0 ~= Value and Value or nil
  end
end

function GMSystem:MapReloadLandmarkConfig(Param1)
  local MapLandSys = _SP.ModuleManager.CurrentModule.SubModules.MapSubModule.SubSystems.MapLandmark
  MapLandSys:ReloadLandmarkConfigData()
end

function GMSystem:SetSampleNavPoint(Param1, Param2)
end

function GMSystem:RemoveSampleNavPoint(Param1, Param2)
  local NavSys = _SP.ModuleManager.CurrentModule.SubModules.NavigationSubModule.SubSystems.Navigation
  NavSys:EndNavigation(_SP.DataManager.DataEnumTypeConfig.NavType.Default)
end

function GMSystem:SetSampleNavPointWithNPC(Param1, Param2)
end

function GMSystem:SetSampleNavPointWithRange(Param1, Param2)
  local Range = 4000
  if "" ~= Param1[1] then
    Range = tonumber(Param1[1])
  end
end

function GMSystem:SetSampleNavPointWithMap(Param1, Param2)
end

function GMSystem:SetSampleNavPointMulti(Param1, Param2)
  local Num = 3
  if "" ~= Param1[1] then
    Num = tonumber(Param1[1])
  end
  for i = 1, Num do
  end
end

function GMSystem:CaseSetClue(Param1, Param2)
  local CaseSys = _SP.ModuleManager.CurrentModule.SubModules.CaseModule.SubSystems.Case
  CaseSys:ReqPutClueOnBoard(tonumber(Param1[1]), 0)
end

function GMSystem:CaseAdvance(Param1, Param2)
  local CaseSys = _SP.ModuleManager.CurrentModule.SubModules.CaseModule.SubSystems.Case
  for i = 1, #Param1 do
    local CaseID = tonumber(Param1[i])
    if CaseID and CaseID > 0 then
      self:_CaseAdvanceSingleStage(CaseSys, CaseID, 0)
    end
  end
end

function GMSystem:CaseAdvanceToBranch(Param1, Param2)
  local CaseSys = _SP.ModuleManager.CurrentModule.SubModules.CaseModule.SubSystems.Case
  local CaseID = tonumber(Param1 and Param1[1])
  local TargetStageID = tonumber(Param1 and Param1[2]) or 0
  if not CaseID or CaseID <= 0 or TargetStageID <= 0 then
    _SP.Logger.LogWarn("[CBN_GM] CaseAdvanceToBranch \233\156\128\232\166\129 \230\161\136\228\187\182ID + \229\136\134\230\148\175StageID\239\188\140Param1=%s", tostring(Param1 and table.concat(Param1, ",")))
    return
  end
  self:_CaseAdvanceSingleStage(CaseSys, CaseID, TargetStageID)
end

function GMSystem:_CaseAdvanceSingleStage(CaseSys, CaseID, TargetStageID)
  local CaseObj = CaseSys:GetCaseData(CaseID)
  if not CaseObj then
    _SP.Logger.LogWarn("CaseObj is nil, CaseID = %d", CaseID)
    return
  end
  if CaseSys:IsFinishCaseByObj(CaseObj) then
    _SP.Logger.LogWarn("Case is finished, CaseID = %d", CaseID)
    return
  end
  local FinishedStage = CaseObj:GetStageNode_P(CaseObj.FinishStage)
  if not FinishedStage then
    _SP.Logger.LogWarn("[CBN_GM] CaseAdvance \230\137\190\228\184\141\229\136\176 FinishStage=%d \233\152\182\230\174\181\233\133\141\231\189\174", CaseObj.FinishStage)
    return
  end
  local NextStage_ID = 0
  if 0 == CaseObj.FinishStage then
    NextStage_ID = FinishedStage.StageID
  else
    local NextStages = FinishedStage.NextStages or {}
    if TargetStageID and TargetStageID > 0 then
      for _, NextStage in ipairs(NextStages) do
        if NextStage.StageID == TargetStageID then
          NextStage_ID = TargetStageID
          break
        end
      end
      if NextStage_ID <= 0 then
        _SP.Logger.LogWarn("[CBN_GM] CaseAdvance \230\140\135\229\174\154\229\136\134\230\148\175 %d \228\184\141\229\156\168\229\189\147\229\137\141 NextStages \228\184\173\239\188\140\233\128\128\229\155\158\233\166\150\229\136\134\230\148\175", TargetStageID)
      end
    end
    if NextStage_ID <= 0 and NextStages[1] then
      NextStage_ID = NextStages[1].StageID
    end
  end
  if NextStage_ID <= 0 then
    _SP.Logger.LogWarn("[CBN_GM] CaseAdvance \230\151\160\230\179\149\232\167\163\230\158\144\231\155\174\230\160\135\229\136\134\230\148\175 CaseID=%d FinishStage=%d", CaseID, CaseObj.FinishStage)
    return
  end
  local TargetStageCfg = CaseSys:GetCaseStageConfig_P(NextStage_ID)
  local Seen = {}
  local ClueIDList = {}
  for _, ClueID in ipairs(TargetStageCfg and TargetStageCfg.ClueIDList or {}) do
    if ClueID and not Seen[ClueID] then
      Seen[ClueID] = true
      ClueIDList[#ClueIDList + 1] = ClueID
      CaseSys:ReqPutClueOnBoard(ClueID, 0, false)
    end
  end
  if #ClueIDList > 0 then
    CaseSys:ReqCaseClueDeduce(ClueIDList)
  end
  local StageCfg = CaseSys:GetCaseStageConfig_P(NextStage_ID)
  if not StageCfg then
    return
  end
  if not StageCfg.ClueIDList then
    if StageCfg.StageAdvanceType == _SP.DataManager.DataEnumTypeConfig.CaseStageAdvanceType.Task then
      CaseSys:_ReqPushCase_GMOnly(CaseID, NextStage_ID)
    end
    return
  end
end

function GMSystem:CasePushBack(Param1, Param2)
  local CaseSys = _SP.ModuleManager.CurrentModule.SubModules.CaseModule.SubSystems.Case
  local CaseID = tonumber(Param1[1])
  local CaseObj = CaseSys:GetCaseData(CaseID)
  if not CaseObj then
    _SP.Logger.LogWarn("CaseObj is nil, CaseID = %d", CaseID)
    return
  end
  local BackType = _SP.MsgEnum.EnmCaseBackType.ENM_CASE_BACK_TYPE_ROLLBACK
  if CaseSys:IsFinishCaseByObj(CaseObj) then
    BackType = _SP.MsgEnum.EnmCaseBackType.ENM_CASE_BACK_TYPE_TRACEBACK
  end
  CaseSys:ReqCaseBack(CaseID, BackType)
end

function GMSystem:TeleportToPOIFlag(Param1, Param2)
  local POIID = tonumber(Param1 and Param1[1])
  if nil == POIID then
    _SP.Logger.LogError("GMSystem:TeleportToPOIFlag Please input POIID")
    return
  end
  local POIData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTaskUITable_POI, POIID)
  if nil == POIData then
    _SP.Logger.LogCfgError("C_TaskTaskUITable_POI", POIID, nil, "GMSystem:TeleportToPOIFlag POIData is nil, POIID=%s", tostring(POIID))
    return
  end
  local PositionString = POIData.POI_Point and _SP.SPUtil.split(POIData.POI_Point, ",") or nil
  local X = PositionString and tonumber(PositionString[1]) or nil
  local Y = PositionString and tonumber(PositionString[2]) or nil
  local Z = PositionString and tonumber(PositionString[3]) or nil
  if nil == X or nil == Y or nil == Z then
    _SP.Logger.LogCfgError("C_TaskTaskUITable_POI", POIID, "POI_Point", "GMSystem:TeleportToPOIFlag POI_Point is invalid, POIID=%s, POI_Point=%s", tostring(POIID), tostring(POIData.POI_Point))
    return
  end
  local WorldRegion = _SP.ModuleManager.CurrentModule:GetSubModule("WorldRegionModule")
  local WorldID = tonumber(POIData.WorldID)
  if WorldRegion and WorldID and WorldID > 0 and not WorldRegion:CheckPlayerInID(WorldID) then
    _SP.Logger.LogWarn("GMSystem:TeleportToPOIFlag POI is not in current world, POIID=%s, POIWorldID=%s, CurrentWorldID=%s", tostring(POIID), tostring(WorldID), tostring(WorldRegion:GetCurrentWorldID()))
    return
  end
  self:CharacterTeleportNew({
    X,
    Y,
    Z
  })
end

function GMSystem:HideAllPOIFlag(Param1, Param2)
  local POIFlagModule = _SP.ModuleManager.CurrentModule:GetSubModule("POIFlag")
  if POIFlagModule then
    POIFlagModule:HideAllPOIFlag()
  end
end

function GMSystem:ShowAllPOIFlag(Param1, Param2)
  local POIFlagModule = _SP.ModuleManager.CurrentModule:GetSubModule("POIFlag")
  if POIFlagModule then
    POIFlagModule:ShowAllPOIFlag()
  end
end

function GMSystem:SetPOIFlagIgnoreRidingFlyCondition(Param1, Param2)
  local POIFlagModule = _SP.ModuleManager.CurrentModule:GetSubModule("POIFlag")
  if POIFlagModule then
    local bIgnore = nil ~= Param2 and Param2.CheckBoxSaveValue ~= true
    POIFlagModule:SetIgnoreRidingFlyCondition(bIgnore)
  end
end

function GMSystem:CasePublishStage(Param1, Param2)
  local CaseSys = _SP.ModuleManager.CurrentModule.SubModules.CaseModule.SubSystems.Case
  local CaseID = tonumber(Param1[1])
  local CaseObj = CaseSys:GetCaseData(CaseID)
  if not CaseObj then
    _SP.Logger.LogWarn("CaseObj is nil, CaseID = %d", CaseID)
    return
  end
  if CaseSys:IsFinishCaseByObj(CaseObj) then
    _SP.Logger.LogWarn("Case is finished, CaseID = %d", CaseID)
    return
  end
  CaseSys:ReqPublishCase(CaseID)
end

function GMSystem:CasePrintStatus(Param1)
  local CaseSys = _SP.ModuleManager.CurrentModule.SubModules.CaseModule.SubSystems.Case
  local CaseID = tonumber(Param1[1])
  local CaseObj = CaseSys:GetCaseData(CaseID)
  if not CaseObj then
    _SP.Logger.LogWarn("CaseObj is nil, CaseID = %d", CaseID)
    return
  end
  CaseObj:DumpDebug()
end

function GMSystem:CaseReqEvidenceExplored(Param1, Param2)
  local CaseMod = _SP.ModuleManager.CurrentModule.SubModules.CaseModule
  local EvidenceID = tonumber(Param1[1])
  CaseMod:SetCaseEvidenceExplored(EvidenceID)
end

function GMSystem:CaseTravelToCaseMindPalace(Param1, Param2)
  local CaseMod = _SP.ModuleManager.CurrentModule.SubModules.CaseModule
  local CaseID = tonumber(Param1[1])
  CaseMod:TravelToCaseMindPalace(CaseID)
end

function GMSystem:CaseClaimReward(Param1, Param2)
  local CaseSys = _SP.ModuleManager.CurrentModule.SubModules.CaseModule.SubSystems.Case
  local CaseID = tonumber(Param1[1])
  CaseSys:ReqClaimReward(CaseID)
end

function GMSystem:OpenCaseUI(Param1, Param2)
  _SP.SystemFunctionController:SwitchMutexGroup("CaseBoard", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "CaseBoard", {}, false)
end

function GMSystem:OpenCaseUIToFakeCase(Param1, Param2)
  local _CaseFakeData = _SP.ModuleManager.CurrentModule.SubModules.CaseModule.SubSystems.CaseFakeData
  local case_id_list = {}
  local case_id = 0
  for i = 1, #Param1 do
    local _case_id = tonumber(Param1[i])
    if nil ~= _case_id and _case_id > 0 then
      case_id_list[#case_id_list + 1] = _case_id
      case_id = _case_id
    end
  end
  _CaseFakeData.FakeInitialize(case_id_list)
  local CaseCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseTable, case_id)
  local CaseType = _SP.DataManager.DataEnumTypeConfig.CaseType.Main
  if CaseCfg then
    CaseType = CaseCfg.CaseType
  end
  _SP.SystemFunctionController:SwitchMutexGroup("ClueBoard", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "ClueBoard", {CaseID = case_id, CaseType = CaseType}, false)
end

function GMSystem:Case_ClearFirstOpen(Param1, Param2)
  local caseID = Param1 and tonumber(Param1[1]) or nil
  if not caseID or caseID <= 0 then
    _SP.Logger.LogWarn("[GM] Case_ClearFirstOpen: invalid CaseID, usage: Case_ClearFirstOpen <CaseID>")
    return
  end
  local SM = _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModule.SubModules and _SP.ModuleManager.CurrentModule.SubModules.ClueBoardNew
  if not SM then
    _SP.Logger.LogWarn("[GM] Case_ClearFirstOpen: SM_Common_ClueBoardNew not found in current module.")
    return
  end
  SM:ClearFirstOpenCaseBoard(caseID)
end

function GMSystem:Case_ClearFirstOpenAll(Param1, Param2)
  local SM = _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModule.SubModules and _SP.ModuleManager.CurrentModule.SubModules.ClueBoardNew
  if not SM then
    _SP.Logger.LogWarn("[GM] Case_ClearFirstOpenAll: SM_Common_ClueBoardNew not found in current module.")
    return
  end
  SM:ClearFirstOpenCaseBoard(nil)
end

local CLUE_BOARD_NEW_PANEL_WIDGET_NAME = "UMG_ClueBoardNew_Panel"
local TRUTH_REVIEW_GM_TIMEOUT = 15.0

local function GetClueBoardNewPanel(SM)
  if not SM or not SM.bCreatedViewModel then
    return nil
  end
  local ViewModel = SM:GetViewModel()
  return ViewModel and ViewModel:GetWidgetLuaObject(CLUE_BOARD_NEW_PANEL_WIDGET_NAME) or nil
end

function GMSystem:Case_OpenTruthReview(Param1, Param2)
  local SM = GetClueBoardNewSubModule()
  if not SM then
    _SP.Logger.LogWarn("[CBN_GM] Case_OpenTruthReview: SM_Common_ClueBoardNew not found in current module.")
    return
  end
  local CaseID = tonumber(Param1 and Param1[1]) or 0
  if CaseID <= 0 then
    CaseID = SM:GetCurrentCaseID() or 0
  end
  if CaseID <= 0 then
    _SP.Logger.LogWarn("[CBN_GM] Case_OpenTruthReview: \233\156\128\232\166\129\230\161\136\228\187\182ID\239\188\140usage: Case_OpenTruthReview <CaseID>")
    return
  end
  _SP.Logger.LogFormat("[CBN_GM] Case_OpenTruthReview CaseID=%d", CaseID)
  self._TruthReviewGMCaseID = CaseID
  self._TruthReviewGMElapsed = 0
  if self._TruthReviewGMTickHandle == nil then
    self._TruthReviewGMTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_Global(self, self._OnOpenTruthReviewTick)
  end
  if not GetClueBoardNewPanel(SM) then
    SM:EnterClueBoard(CaseID)
  end
end

function GMSystem:_StopOpenTruthReviewTick()
  if self._TruthReviewGMTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_Global(self._TruthReviewGMTickHandle)
    self._TruthReviewGMTickHandle = nil
  end
  self._TruthReviewGMCaseID = nil
  self._TruthReviewGMElapsed = nil
end

function GMSystem:_OnOpenTruthReviewTick(DeltaTime)
  self._TruthReviewGMElapsed = (self._TruthReviewGMElapsed or 0) + (DeltaTime or 0)
  local SM = GetClueBoardNewSubModule()
  local Panel = GetClueBoardNewPanel(SM)
  if not (Panel and Panel.FSM) or not Panel.StateType then
    if self._TruthReviewGMElapsed > TRUTH_REVIEW_GM_TIMEOUT then
      local CaseID = self._TruthReviewGMCaseID
      self:_StopOpenTruthReviewTick()
      _SP.Logger.LogWarn("[CBN_GM] Case_OpenTruthReview \232\182\133\230\151\182\239\188\154\231\186\191\231\180\162\230\157\191\230\156\170\229\176\177\231\187\170\239\188\140\232\175\183\229\133\136\230\137\139\229\138\168\230\137\147\229\188\128\231\186\191\231\180\162\230\157\191\227\128\130CaseID=%s", tostring(CaseID))
    end
    return
  end
  if Panel:GetCurrentCaseID() ~= self._TruthReviewGMCaseID then
    Panel:SwitchBoard(self._TruthReviewGMCaseID)
    return
  end
  local StateType = Panel.StateType
  local CurrentState = Panel.FSM.CurrentStateType
  if CurrentState == StateType.TruthReview then
    self:_StopOpenTruthReviewTick()
    return
  end
  if CurrentState ~= StateType.UIOp then
    if self._TruthReviewGMElapsed > TRUTH_REVIEW_GM_TIMEOUT then
      local CaseID = self._TruthReviewGMCaseID
      local State = tostring(CurrentState)
      self:_StopOpenTruthReviewTick()
      _SP.Logger.LogWarn("[CBN_GM] Case_OpenTruthReview \232\182\133\230\151\182\239\188\154\231\186\191\231\180\162\230\157\191\230\156\170\229\155\158\229\136\176 UIOp\239\188\136\229\189\147\229\137\141\230\128\129=%s\239\188\137\227\128\130CaseID=%s", State, tostring(CaseID))
    end
    return
  end
  Panel.FSM:ChangeState(StateType.TruthReview)
  if Panel.FSM.CurrentStateType == StateType.TruthReview then
    _SP.Logger.LogFormat("[CBN_GM] Case_OpenTruthReview \229\183\178\229\136\135\232\135\179 TruthReview CaseID=%s", tostring(self._TruthReviewGMCaseID))
    self:_StopOpenTruthReviewTick()
  end
end

function GMSystem:FakeCaseData(Param1, Param2)
  local _CaseFakeData = _SP.ModuleManager.CurrentModule.SubModules.CaseModule.SubSystems.CaseFakeData
  local case_id_list = {}
  local case_id = 0
  for i = 1, #Param1 do
    local _case_id = tonumber(Param1[i])
    if nil ~= _case_id and _case_id > 0 then
      case_id_list[#case_id_list + 1] = _case_id
      case_id = _case_id
    end
  end
  _CaseFakeData.FakeInitialize(case_id_list)
end

function GMSystem:StartCaseLocalMode()
  local CaseSys = _SP.ModuleManager.CurrentModule.SubModules.CaseModule.SubSystems.Case
  CaseSys:SwitchLocalDebugMode(true)
end

function GMSystem:StopCaseLocalMode()
  local CaseSys = _SP.ModuleManager.CurrentModule.SubModules.CaseModule.SubSystems.Case
  CaseSys:SwitchLocalDebugMode(false)
end

function GMSystem:OpenHouseUI(Param1, Param2)
  _SP.SystemFunctionController:SwitchMutexGroup("HouseUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "HouseUI", {}, false)
end

function GMSystem:House_ReqUnlock(Param)
  local houseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  houseModule:Req_HouseUnlock(tonumber(Param[1]))
end

function GMSystem:House_ReqBuy(Param)
  local houseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  houseModule:Req_HouseV2Buy(tonumber(Param[1]))
end

function GMSystem:House_ReqOpen(Param)
  local houseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  houseModule:Req_HouseV2Opening(tonumber(Param[1]))
end

function GMSystem:House_ReqLevelUp(Param)
  local houseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  houseModule:Rep_HouseV2LevelUp(tonumber(Param[1]))
end

function GMSystem:House_ForceSetState(Param)
  local houseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  houseModule:ForceSetHouseState(tonumber(Param[1]), tonumber(Param[2]))
end

function GMSystem:House_ReqDispatch(Param)
  local houseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  local HouseID = tonumber(Param[1])
  local CharacterIDList = {}
  for index = 2, 4 do
    if Param[index] then
      local CharacterID = tonumber(Param[index])
      local PlayerDetailDataModule = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule
      local InstID = PlayerDetailDataModule:GetInstIDByCharacterID(CharacterID)
      if InstID > 0 then
        table.insert(CharacterIDList, InstID)
      end
    end
  end
  houseModule:StartDispatch(HouseID, CharacterIDList)
end

function GMSystem:House_ReqExitDispatch(Param)
  local houseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  local HouseID = tonumber(Param[1])
  houseModule:CancelDispatch(HouseID)
end

function GMSystem:House_ReqClaimDispatchReward(Param)
  local houseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  local HouseID = tonumber(Param[1])
  houseModule:GetDispatchReward(HouseID)
end

function GMSystem:House_ReqBatchClaimDispatchReward()
  local houseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  houseModule:Req_BatchClaimDispatchReward()
end

function GMSystem:House_ReqReDispatchFromSnapshot()
  local houseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  houseModule:Req_ReDispatchFromSnapshot()
end

function GMSystem:PlayCliamIncomeAnim(Param)
  local houseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  houseModule:CheckHouseV2Event(true)
end

function GMSystem:OpenHouseGameplayDebug()
  local HouseGameplayModule = _SP.ModuleManager:GetSubModule("HouseRegion")
  HouseGameplayModule:SetEnableDebug(true)
end

function GMSystem:CloseHouseGameplayDebug()
  local HouseGameplayModule = _SP.ModuleManager:GetSubModule("HouseRegion")
  HouseGameplayModule:SetEnableDebug(false)
end

function GMSystem:GM_HouseInteriorResident(Param)
  local HomesteadModule = _SP.ModuleManager.CurrentModule.SubModules.Homestead
  if not HomesteadModule then
    _SP.Logger.LogWarn("GMSystem:GM_HouseInteriorResident HomesteadModule is nil")
    return
  end
  local PlayerDetailDataModule = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule
  local HouseID = tonumber(Param[1])
  local ButlerCharacterID = tonumber(Param[2])
  local ButlerCharacterInstID = PlayerDetailDataModule:GetInstIDByCharacterID(ButlerCharacterID)
  local CharacterIDList = {}
  for index = 3, 6 do
    if Param[index] then
      local CharacterID = tonumber(Param[index])
      local InstID = PlayerDetailDataModule:GetInstIDByCharacterID(CharacterID)
      if InstID > 0 then
        table.insert(CharacterIDList, InstID)
      end
    end
  end
  HomesteadModule:RequestHouseInteriorResident(HouseID, CharacterIDList, ButlerCharacterInstID)
end

function GMSystem:GM_HouseInteriorCharInteract(Param)
  local HomesteadModule = _SP.ModuleManager.CurrentModule.SubModules.Homestead
  if not HomesteadModule then
    _SP.Logger.LogWarn("GMSystem:GM_HouseInteriorCharInteract HomesteadModule is nil")
    return
  end
  local PlayerDetailDataModule = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule
  local HouseID = tonumber(Param[1])
  local CharacterID = tonumber(Param[2])
  local CharacterInstID = PlayerDetailDataModule:GetInstIDByCharacterID(CharacterID)
  HomesteadModule:RequestHouseInteriorCharInteract(HouseID, CharacterInstID)
end

function GMSystem:GM_HouseInterior_OpenDecorationUI(Params)
  local PositionIDParam = Params and Params[1]
  local PositionID = tonumber(PositionIDParam)
  local TestMaxFurnitureCount = tonumber(Params and Params[2]) or 0
  local TestSkipFurniturePreview = tonumber(Params and Params[3]) or 0
  local OpenParams = {
    TestMaxFurnitureCount = 1 == TestMaxFurnitureCount,
    TestSkipFurniturePreview = 1 == TestSkipFurniturePreview
  }
  if nil == PositionIDParam or "" == PositionIDParam or 0 == PositionID then
    _SP.SystemFunctionController:SwitchGroupByUserOperation("HomesteadDecorationUI", OpenParams)
    return
  end
  if not PositionID or PositionID <= 0 or PositionID >= math.huge or 0 ~= PositionID % 1 then
    _SP.Logger.LogWarn("GMSystem:GM_HouseInterior_OpenDecorationUI requires PositionID to be 0 or a positive integer")
    return
  end
  OpenParams.EntryMode = "FixedFurniture"
  OpenParams.PositionID = PositionID
  _SP.SystemFunctionController:SwitchGroupByUserOperation("HomesteadDecorationUI", OpenParams)
end

function GMSystem:GM_HouseInterior_OpenButlerUI(Params)
  local HomesteadModule = _SP.ModuleManager.CurrentModule.SubModules.Homestead
  if not HomesteadModule then
    _SP.Logger.LogWarn("GMSystem:GM_HouseInterior_OpenButlerUI HomesteadModule is nil")
    return
  end
  local Handle = HomesteadModule:OpenButlerUI()
  HomesteadModule.ButlerUIHandle = Handle
end

function GMSystem:GM_HouseInterior_OpenButlerSkillUI(Params)
  local HomesteadModule = _SP.ModuleManager.CurrentModule.SubModules.Homestead
  if not HomesteadModule then
    _SP.Logger.LogWarn("GMSystem:GM_HouseInterior_OpenButlerSkillUI HomesteadModule is nil")
    return
  end
  local Handle = HomesteadModule:OpenButlerSkillUI()
  HomesteadModule.ButlerSkillUIHandle = Handle
end

function GMSystem:GM_HouseInterior_OpenButlerDungeonUI(Params)
  local HomesteadModule = _SP.ModuleManager.CurrentModule.SubModules.Homestead
  if not HomesteadModule then
    _SP.Logger.LogWarn("GMSystem:GM_HouseInterior_OpenButlerSkillUI HomesteadModule is nil")
    return
  end
  local Handle = HomesteadModule:OpenButlerDungeonUI()
  HomesteadModule.ButlerDungeonUIHandle = Handle
end

function GMSystem:House_ToggleLoadPointDebug()
  local HouseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  if HouseModule then
    local CameraSystem = HouseModule:GetSubModuleSystem("HouseCamera")
    if CameraSystem then
      CameraSystem.bDebugDrawLoadPoint = not CameraSystem.bDebugDrawLoadPoint
      _SP.Logger.Log(string.format("[HouseCamera] DebugDrawLoadPoint = %s", tostring(CameraSystem.bDebugDrawLoadPoint)))
    end
  end
end

function GMSystem:GM_PrintAllHouseInfo(Params)
  local houseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  
  local function PrintTableValue(Label, Value)
    _SP.Logger.Log(Label, _SP.SPUtil.print_r_dump(Value or {}))
  end
  
  local function PrintServerHouseSysInfo(HouseSysInfo)
    _SP.Logger.Log("----------- Server HouseSysInfo Snapshot -----------")
    if not HouseSysInfo then
      _SP.Logger.Log("-->No latest server HouseSysInfo snapshot")
      return
    end
    _SP.Logger.Log("-->level                 : ", HouseSysInfo.level)
    _SP.Logger.Log("-->exp                   : ", HouseSysInfo.exp)
    _SP.Logger.Log("-->attr_fame             : ", HouseSysInfo.attr_fame)
    _SP.Logger.Log("-->attr_positive         : ", HouseSysInfo.attr_positive)
    _SP.Logger.Log("-->attr_passenger        : ", HouseSysInfo.attr_passenger)
    _SP.Logger.Log("-->cur_target_group      : ", HouseSysInfo.cur_target_group)
    PrintTableValue("-->completed_target_list : ", HouseSysInfo.completed_target_list)
    _SP.Logger.Log("-->last_claim_time       : ", HouseSysInfo.last_claim_time)
    _SP.Logger.Log("-->acc_income            : ", HouseSysInfo.acc_income)
    PrintTableValue("-->fragment_list         : ", HouseSysInfo.fragment_list)
  end
  
  local function PrintTimedItemPendingList(TimedItemPendingList)
    _SP.Logger.Log("-->timed_item_pending_list:")
    if not TimedItemPendingList or #TimedItemPendingList <= 0 then
      _SP.Logger.Log("---->empty")
      return
    end
    for Index, ItemInfo in ipairs(TimedItemPendingList) do
      _SP.Logger.Log("---->Index : ", Index, " item_id : ", ItemInfo.item_id, " count : ", ItemInfo.count)
    end
  end
  
  local function PrintTimedOutputCharList(TimedOutputCharList)
    _SP.Logger.Log("-->timed_output_char_list:")
    if not TimedOutputCharList or #TimedOutputCharList <= 0 then
      _SP.Logger.Log("---->empty")
      return
    end
    for Index, CharInfo in ipairs(TimedOutputCharList) do
      _SP.Logger.Log("---->Index : ", Index, " char_uid : ", CharInfo.char_uid, " house_id : ", CharInfo.house_id)
      local EffectList = CharInfo.effect_list or {}
      if #EffectList <= 0 then
        _SP.Logger.Log("------>effect_list empty")
      else
        for EffectIndex, EffectInfo in ipairs(EffectList) do
          _SP.Logger.Log("------>EffectIndex : ", EffectIndex, " effect_id : ", EffectInfo.effect_id, " last_reward_time : ", EffectInfo.last_reward_time)
        end
      end
    end
  end
  
  local function PrintServerHouseInfo(HouseInfo)
    _SP.Logger.Log("------------ Server HouseInfo Snapshot -------------")
    if not HouseInfo then
      _SP.Logger.Log("-->No latest server HouseInfo snapshot")
      return
    end
    _SP.Logger.Log("-->house_id                : ", HouseInfo.house_id)
    _SP.Logger.Log("-->state                   : ", HouseInfo.state)
    _SP.Logger.Log("-->level                   : ", HouseInfo.level)
    _SP.Logger.Log("-->attr_fame               : ", HouseInfo.attr_fame)
    _SP.Logger.Log("-->attr_positive           : ", HouseInfo.attr_positive)
    _SP.Logger.Log("-->attr_passenger          : ", HouseInfo.attr_passenger)
    _SP.Logger.Log("-->income                  : ", HouseInfo.income)
    PrintTableValue("-->char_uid                : ", HouseInfo.char_uid)
    _SP.Logger.Log("-->dispatch_time           : ", HouseInfo.dispatch_time)
    _SP.Logger.Log("-->last_settle_time        : ", HouseInfo.last_settle_time)
    _SP.Logger.Log("-->income_per_minute       : ", HouseInfo.income_per_minute)
    _SP.Logger.Log("-->intel_income_per_minute : ", HouseInfo.intel_income_per_minute)
    _SP.Logger.Log("-->intel_pending_income    : ", HouseInfo.intel_pending_income)
    _SP.Logger.Log("-->intel_last_settle_time  : ", HouseInfo.intel_last_settle_time)
    PrintTimedItemPendingList(HouseInfo.timed_item_pending_list)
    PrintTimedOutputCharList(HouseInfo.timed_output_char_list)
  end
  
  _SP.Logger.Log("-------- Print All House Info Start --------")
  local CurrentCurrency = houseModule:GetHouseV2Money()
  _SP.Logger.Log("Current House Currency : ", CurrentCurrency)
  _SP.Logger.Log("----------------- Grade Info ---------------")
  local CurrentGrade = houseModule:GetCurrentGrade()
  local CurrentExp = houseModule:GetCurrentExp()
  local CurrentMaxExp = houseModule:GetCurrentMaxExp()
  _SP.Logger.Log("House Grade :", CurrentGrade)
  _SP.Logger.Log("House Exp   :", CurrentExp, " / ", CurrentMaxExp)
  _SP.Logger.Log("----------------- Property Info ------------")
  local PropertyTypeConfig = _SP.CommonEnumType.HousePropertyTypeEnum
  local PropertyFamous = houseModule:GetPropertyValue(PropertyTypeConfig.Famous)
  local PropertyPositive = houseModule:GetPropertyValue(PropertyTypeConfig.Positive)
  local PropertyPassenger = houseModule:GetPropertyValue(PropertyTypeConfig.Passenger)
  _SP.Logger.Log("Famous     : ", PropertyFamous)
  _SP.Logger.Log("Positive   : ", PropertyPositive)
  _SP.Logger.Log("Passenger  : ", PropertyPassenger)
  _SP.Logger.Log("----------------- Income Info --------------")
  local LastIncomeTime = houseModule:GetLastIncomeTime()
  local AccIncome = houseModule:GetHistoricalCurrencyAmount()
  local TotalIncome = houseModule:GetTotalCurrentIncome()
  local TotalIncomePerSecond = houseModule:GetTotalIncomePerSecond()
  _SP.Logger.Log("LastClaimTime : ", LastIncomeTime)
  _SP.Logger.Log("AccIncome : ", AccIncome)
  _SP.Logger.Log("TotalIncome : ", TotalIncome)
  _SP.Logger.Log("TotalIncomePerSecond : ", TotalIncomePerSecond)
  _SP.Logger.Log("TotalIntelIncome : ", houseModule:GetTotalIntelIncome())
  _SP.Logger.Log("HasIntelIncome : ", houseModule:HasIntelIncome() and "true" or "false")
  PrintServerHouseSysInfo(houseModule:GetLatestServerHouseSysInfoSnapshot())
  _SP.Logger.Log("----------------- Target Info --------------")
  local TargetGroup = houseModule.HouseTargetSys._currentTargetGroupID
  _SP.Logger.Log("Current Target Group ID : ", TargetGroup)
  local TargetInfo = houseModule:GetCurrentTargetInfoConst()
  for EachIndex, EachTarget in pairs(TargetInfo) do
    _SP.Logger.Log("================= Target Index : ", EachIndex, "=================")
    _SP.Logger.Log("-->TargetID    : ", EachTarget.TargetID)
    _SP.Logger.Log("-->TargetGroupID : ", EachTarget.TargetGroupID)
    _SP.Logger.Log("-->TargetType  : ", EachTarget.TargetType)
    _SP.Logger.Log("-->TargetValue  : ", EachTarget.TargetValue)
    _SP.Logger.Log("-->bIsTargetSatisfied  : ", EachTarget.bIsTargetSatisfied and "true" or "false")
  end
  _SP.Logger.Log("----------------- Fragment Info ------------")
  local AllFragmentMeta = houseModule:GetAllFragmentMetaConst()
  for FragHouseID, FragMeta in pairs(AllFragmentMeta) do
    _SP.Logger.Log("============= Fragment HouseID : ", FragHouseID, "================")
    _SP.Logger.Log("-->frag_id    : ", FragMeta.frag_id)
    _SP.Logger.Log("-->count      : ", houseModule:GetFragmentCount(FragHouseID))
    _SP.Logger.Log("-->LimitNum   : ", FragMeta.LimitNum)
  end
  _SP.Logger.Log("----------------- Dispatch Info ------------")
  local DispatchInfo = houseModule:GatAllDispatchInfoConst()
  for EachHouseID, EachDispatch in pairs(DispatchInfo) do
    _SP.Logger.Log("============= Dispatch House : ", EachHouseID, "================")
    _SP.Logger.Log("-->DispatchedCharacterList    : ", _SP.SPUtil.print_r_dump(EachDispatch.DispatchedCharacterList))
    _SP.Logger.Log("-->StartDispatchTime  : ", EachDispatch.StartDispatchTime)
    _SP.Logger.Log("-->EndDispatchTime    : ", EachDispatch.EndDispatchTime)
    _SP.Logger.Log("-->DispatchState    : ", EachDispatch.DispatchState)
  end
  _SP.Logger.Log("----------------- House Info ---------------")
  local AllHouseInfo = houseModule.AdvSys.HouseData
  local bNeedNotOwned = Params[1]
  local ServerTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  for EachHouseID, EachHouse in pairs(AllHouseInfo) do
    if bNeedNotOwned and 1 == tonumber(bNeedNotOwned) or EachHouse.State > 2 then
      _SP.Logger.Log("============ EachHouseID : ", EachHouseID, "=================")
      _SP.Logger.Log("-->State    : ", EachHouse.State)
      _SP.Logger.Log("-->Level   : ", EachHouse.Level)
      _SP.Logger.Log("-->InCome  : ", EachHouse.InCome)
      _SP.Logger.Log("-->IncomePerSecond  : ", EachHouse.IncomePerSecond)
      _SP.Logger.Log("-->LastSettleTime  : ", EachHouse.LastSettleTime)
      local EachTotalIncome = EachHouse:GetCurrentTotalIncome()
      _SP.Logger.Log("-->CurrentTotalIncome  : ", EachTotalIncome)
      _SP.Logger.Log("-->IntelIncomePerMinute  : ", EachHouse.IntelIncomePerMinute)
      _SP.Logger.Log("-->IntelPendingIncome  : ", EachHouse.IntelPendingIncome)
      _SP.Logger.Log("-->IntelLastRefreshTime : ", EachHouse.IntelLastRefreshTime)
      _SP.Logger.Log("-->CurrentIntelIncome  : ", EachHouse:GetCurrentIntelIncome(ServerTime))
      PrintServerHouseInfo(houseModule:GetLatestServerHouseInfoSnapshot(EachHouseID))
    end
  end
  _SP.Logger.Log("-------- Print All House Info End ----------")
end

function GMSystem:House_ReqShopInfo()
  local houseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  houseModule:Req_ShopInfo()
end

function GMSystem:House_ReqBuyShopGoods(Param)
  local houseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  local GoodsID = tonumber(Param[1])
  local GoodsNum = tonumber(Param[2]) or 1
  houseModule:Req_ShopBuy(GoodsID, GoodsNum)
end

function GMSystem:House_ReqRefreshShop()
  local houseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  houseModule:Req_ShopRefresh()
end

function GMSystem:GM_PrintHouseShopInfo()
  _SP.Logger.Log("-------- Print All House Shop Start --------")
  local houseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  _SP.Logger.Log("----------------- Vip Info ------------")
  local ShopVipLevel = houseModule:GetVipLevel()
  _SP.Logger.Log("Current House Shop VIP Level : ", ShopVipLevel)
  local ShopVipExp = houseModule:GetVipExp()
  _SP.Logger.Log("Current House Shop VIP Exp : ", ShopVipExp)
  local ShopRefreshCost = houseModule:GetRefreshCost()
  _SP.Logger.Log("Current House Shop Refresh Cost : ", ShopRefreshCost)
  _SP.Logger.Log("----------------- Goods Info ------------")
  local GoodsList = houseModule:GetShopDataConst()
  for EachIndex, EachGoods in pairs(GoodsList) do
    _SP.Logger.Log("================= Goods Index : ", EachIndex, "=================")
    _SP.Logger.Log("-->ItemID    : ", EachGoods.ItemID)
    _SP.Logger.Log("-->Price     : ", EachGoods.Price)
    _SP.Logger.Log("-->RemainCnt : ", EachGoods.RemainCnt)
    _SP.Logger.Log("-->TotalCnt  : ", EachGoods.TotalCnt)
  end
end

function GMSystem:GM_PrintPlayerCurrentCameraInfo()
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  local posx, posy, posz, rotx, roty, rotz = RoleManagerModule:GetCameraLocationRotation()
  _SP.Logger.Log("Current Camera Location : ", posx, posy, posz)
  _SP.Logger.Log("Current Camera Rotation : ", rotx, roty, rotz)
end

function GMSystem:GM_HouseMoveCamera(Param)
  local houseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  local HouseCameraSystem = houseModule.SubSystems.HouseCamera
  local PositionList = _SP.SPUtil.split(string.gsub(Param[1], "%$", "#"), "#")
  local RotationList = _SP.SPUtil.split(string.gsub(Param[2], "%$", "#"), "#")
  local Position = _SP.BaseType.FVector:new(tonumber(PositionList[1]), tonumber(PositionList[2]), tonumber(PositionList[3]))
  _SP.Logger.Log("MoveCamera Position : ", Position.x, Position.y, Position.z)
  local Rotation = _SP.BaseType.FRotator:new(tonumber(RotationList[1]), tonumber(RotationList[2]), tonumber(RotationList[3]))
  _SP.Logger.Log("MoveCamera Rotation : ", Rotation.pitch, Rotation.yaw, Rotation.roll)
  local Transform = _SP.TypeConversion.NewTransform(Position, Rotation)
  local Fov = Param[3] and "" ~= Param[3] and tonumber(Param[3]) or 90
  local BlendTime = Param[4] and "" ~= Param[4] and tonumber(Param[4]) or 0.5
  HouseCameraSystem:_moveCameraToPoint(Transform, Fov, BlendTime)
end

function GMSystem:GM_HouseMoveToHouseTop(Param)
  local houseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  local HouseCameraSystem = houseModule.SubSystems.HouseCamera
  local HouseID = tonumber(Param[1])
  local HighOffset = Param[2] and "" ~= Param[2] and tonumber(Param[2]) or 3800
  local HouseRegionData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseRegion)[HouseID]
  local Location = HouseRegionData.RegionLocation
  _SP.Logger.Log("MoveCamera Location : ", Location.x, Location.y, Location.z)
  local Position = _SP.BaseType.FVector:new(Location.x, Location.y, Location.z + HighOffset)
  _SP.Logger.Log("MoveCamera Position : ", Position.x, Position.y, Position.z)
  local Rotation = _SP.BaseType.FRotator:new(-90, 0, 0)
  local Transform = _SP.TypeConversion.NewTransform(Position, Rotation)
  local Fov = 90
  local BlendTime = 1
  HouseCameraSystem:_moveCameraToPoint(Transform, Fov, BlendTime)
end

function GMSystem:GM_HouseMoveCameraFromAToB(Param)
  local houseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  local HouseCameraSystem = houseModule.SubSystems.HouseCamera
  local Pos1List = _SP.SPUtil.split(Param[1], "%$")
  local Rot1List = _SP.SPUtil.split(Param[2], "%$")
  local Pos2List = _SP.SPUtil.split(Param[3], "%$")
  local Rot2List = _SP.SPUtil.split(Param[4], "%$")
  local Fov = Param[5] and tonumber(Param[5]) or 90
  local Duration = Param[6] and tonumber(Param[6]) or 2
  local StartPosition = _SP.BaseType.FVector:new(tonumber(Pos1List[1]), tonumber(Pos1List[2]), tonumber(Pos1List[3]))
  local StartRotation = _SP.BaseType.FRotator:new(tonumber(Rot1List[1]), tonumber(Rot1List[2]), tonumber(Rot1List[3]))
  local StartTransform = _SP.TypeConversion.NewTransform(StartPosition, StartRotation)
  local EndPosition = _SP.BaseType.FVector:new(tonumber(Pos2List[1]), tonumber(Pos2List[2]), tonumber(Pos2List[3]))
  local EndRotation = _SP.BaseType.FRotator:new(tonumber(Rot2List[1]), tonumber(Rot2List[2]), tonumber(Rot2List[3]))
  local EndTransform = _SP.TypeConversion.NewTransform(EndPosition, EndRotation)
  HouseCameraSystem:_moveCameraFromPointToPoint(StartTransform, EndTransform, Fov, Duration, 0.5)
end

function GMSystem:GM_QuitHouseCamera()
  local houseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  houseModule:MoveCameraWhenExitHouseSystem()
end

function GMSystem:GM_MoveHouseCameraToArea(Param)
  local houseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  local HouseCameraSystem = houseModule.SubSystems.HouseCamera
  local AreaID = tonumber(Param[1])
  HouseCameraSystem:MoveCameraWhenEnterHouseSystem(AreaID)
end

function GMSystem:GM_HouseOpenDetailPanel(Param)
  local RealtySystemModule = _SP.ModuleManager.CurrentModule.SubModules.RealtySystem
  local ZoneID = 1
  if Param[1] and "" ~= Param[1] then
    ZoneID = tonumber(Param[1])
  end
  local BlockID = 1
  if Param[2] and "" ~= Param[2] then
    BlockID = tonumber(Param[2])
  end
  local DetailSwitchHandle = _SP.SystemFunctionController:SwitchDependentGroup("RealtySystemDetailUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "RealtySystemDetailUI", {ZoneID = ZoneID, BlockID = BlockID})
end

function GMSystem:GM_HouseOpenLevelUpRewardUI(Param1)
  local RealtySystemModule = _SP.ModuleManager.CurrentModule.SubModules.RealtySystem
  local OldGrade, CurrGrade = 1, 1
  if Param1 then
    if Param1[1] and "" ~= Param1[1] then
      OldGrade = tonumber(Param1[1])
    end
    if Param1[2] and "" ~= Param1[2] then
      CurrGrade = tonumber(Param1[2])
    end
  end
  if RealtySystemModule then
    local RealtyMainUI = RealtySystemModule:GetSubModuleSystem("RealtyMainUI")
    if RealtyMainUI then
      local bIsNeedShow, LevelUpReward = RealtyMainUI:GetIsNeedShowLevelUpRewardUI(OldGrade, CurrGrade)
      if bIsNeedShow then
        _SP.SystemFunctionController:SwitchDependentGroup("RealtyLevelUpRewardUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "RealtyLevelUpRewardUI", {
          OldGrade = OldGrade,
          CurrGrade = CurrGrade,
          LevelUpRewards = LevelUpReward
        })
      else
        _SP.Logger.LogFormat("GMSystem GM_HouseOpenLevelUpRewardUI bIsNeedShow:%s", bIsNeedShow)
      end
    end
  end
end

function GMSystem:GM_HousePlayClaimEarningsEffect()
  local RealtySystemModule = _SP.ModuleManager.CurrentModule.SubModules.RealtySystem
  if not RealtySystemModule then
    _SP.Logger.LogError("GM_HousePlayClaimEarningsEffect: RealtySystemModule not found")
    return
  end
  local ViewModel = RealtySystemModule:GetViewModel()
  if not ViewModel then
    return
  end
  local Controller = ViewModel:GetWidgetLuaObject("UMG_RealtySystem_Main")
  if not Controller then
    _SP.Logger.LogError("GM_HousePlayClaimEarningsEffect: Controller not found, ensure RealtySystem Main UI is open")
    return
  end
  local StartWidget = Controller.WidgetBP.UMG_RS_CumulativeEarnings.Icon_Coin
  local PopupModule = _SP.ModuleManager.CurrentModule.SubModules.Popup
  if not PopupModule then
    return
  end
  local CurrencyListController = PopupModule:OnGetCurrencyWidgetByTag(Controller.WidgetName)
  if not CurrencyListController then
    _SP.Logger.LogError("GM_HousePlayClaimEarningsEffect: CurrencyListController not found")
    return
  end
  local EntryWidget = CurrencyListController.WidgetBP.ListCurrency:GetEntryWidgetFromItem(0)
  if not EntryWidget then
    _SP.Logger.LogError("GM_HousePlayClaimEarningsEffect: EntryWidget not found")
    return
  end
  Controller.WidgetBP.VX_Spline:SetSplineStartAndEndPosition(StartWidget, 0.5, 0.5, 0, 0, EntryWidget.Image_Icon_Currency, 0.5, 0.5, 0, 0)
  Controller.WidgetBP:PlayAnimation(Controller.WidgetBP.ClaimEarnings)
end

function GMSystem:GM_HouseDispatch_PrintGlobalEffect(Param)
  local HouseModule = _SP.ModuleManager.CurrentModule.SubModules.House
  if not HouseModule then
    _SP.Logger.LogError("GM_HouseDispatch_PrintGlobalEffect: HouseModule not found")
    return
  end
  local CharaID = tonumber(Param[1])
  local HouseID = tonumber(Param[2])
  if not CharaID or not HouseID then
    _SP.Logger.LogError("GM_HouseDispatch_PrintGlobalEffect: invalid params, CharaID=%s, HouseID=%s", tostring(Param[1]), tostring(Param[2]))
    return
  end
  local SkillList = HouseModule:GetCharacterGlobalEffectList(CharaID, HouseID)
  if not SkillList or 0 == #SkillList then
    _SP.Logger.Log("GM_HouseDispatch_PrintGlobalEffect: CharaID=%d HouseID=%d => no skills", CharaID, HouseID)
    return
  end
  _SP.Logger.Log("GM_HouseDispatch_PrintGlobalEffect: CharaID=%d HouseID=%d => %d skills", CharaID, HouseID, #SkillList)
  for i, info in ipairs(SkillList) do
    local effectValueStr = ""
    if info.EffectValue then
      for k, v in pairs(info.EffectValue) do
        effectValueStr = effectValueStr .. string.format("%d=%d ", k, v)
      end
    end
    _SP.Logger.Log("  [%d] ID=%d EffectType=%d IsActive=%s IsVisible=%s TargetType=%d Value={%s} Desc=%s", i, info.EffectRow and info.EffectRow.ID or 0, info.EffectType or 0, tostring(info.IsActive), tostring(info.IsVisible), info.EffectTargetType or 0, effectValueStr, info.Description or "")
  end
end

function GMSystem:GM_VehicleOpenSequence(Params)
  local VehicleModule = _SP.ModuleManager.CurrentModule:GetSubModule("Vehicle")
  if nil == VehicleModule then
    _SP.Logger.LogError("GMSystem:GM_VehicleOpenSequence Vehicle module not found")
    return
  end
  local SequenceID = Params and tonumber(Params[1]) or nil
  if nil ~= SequenceID and (SequenceID <= 0 or 0 ~= SequenceID % 1) then
    SequenceID = nil
  end
  if not VehicleModule:PreloadVehicleSequence(nil, SequenceID) then
    return
  end
  VehicleModule:OpenVehicleSequence(SequenceID)
end

function GMSystem:GM_VehicleUnloadSequence(Params)
  local VehicleModule = _SP.ModuleManager.CurrentModule:GetSubModule("Vehicle")
  if nil == VehicleModule then
    _SP.Logger.LogError("GMSystem:GM_VehicleUnloadSequence Vehicle module not found")
    return
  end
  local SequenceID = Params and tonumber(Params[1]) or nil
  if nil ~= SequenceID and (SequenceID <= 0 or 0 ~= SequenceID % 1) then
    SequenceID = nil
  end
  VehicleModule:UnloadVehicleSequence(nil, SequenceID)
end

function GMSystem:GM_VehicleSetHorseShowRotateAxisOffset(Params)
  local VehicleModule = _SP.ModuleManager.CurrentModule:GetSubModule("Vehicle")
  if nil == VehicleModule then
    return
  end
  local Raw = Params and Params[1] or nil
  if nil == Raw or tostring(Raw) == "" then
    _SP.Logger.LogFormat("[Vehicle][GM] HorseShowRotateAxisOffset current=%s", tostring(VehicleModule:GetHorseShowRotateAxisOffset()))
    return
  end
  local Offset = tonumber(Raw)
  if nil == Offset then
    _SP.Logger.LogWarn("GMSystem:GM_VehicleSetHorseShowRotateAxisOffset Offset must be numeric")
    return
  end
  local bAccepted = VehicleModule:SetHorseShowRotateAxisOffset(Offset)
  _SP.Logger.LogFormat("[Vehicle][GM] SetHorseShowRotateAxisOffset value=%s accepted=%s", tostring(Offset), tostring(bAccepted))
end

function GMSystem:GM_VehicleSetHorseShowScaleRates(Params)
  local VehicleModule = _SP.ModuleManager.CurrentModule:GetSubModule("Vehicle")
  if nil == VehicleModule then
    _SP.Logger.LogError("GMSystem:GM_VehicleSetHorseShowScaleRates Vehicle module not found")
    return
  end
  if not VehicleModule:IsHorseShowRateGMEnabled() then
    _SP.Logger.LogWarn("GMSystem:GM_VehicleSetHorseShowScaleRates GM override is disabled")
    return
  end
  local MouseRaw = Params and Params[1] or nil
  local GamepadRaw = Params and Params[2] or nil
  local TouchRaw = Params and Params[3] or nil
  if nil == MouseRaw or tostring(MouseRaw) == "" then
  end
  local MouseRate = tonumber(MouseRaw)
  if nil == GamepadRaw or tostring(GamepadRaw) == "" then
  end
  local GamepadRate = tonumber(GamepadRaw)
  if nil == TouchRaw or tostring(TouchRaw) == "" then
  end
  local TouchRate = tonumber(TouchRaw)
  local bInvalidFilledRate = nil ~= MouseRaw and tostring(MouseRaw) ~= "" and nil == MouseRate or nil ~= GamepadRaw and tostring(GamepadRaw) ~= "" and nil == GamepadRate or nil ~= TouchRaw and tostring(TouchRaw) ~= "" and nil == TouchRate
  if nil == MouseRate and nil == GamepadRate and nil == TouchRate then
    _SP.Logger.LogFormat("[Vehicle][GM] HorseShowScaleRate mouse=%s gamepad=%s touch=%s", tostring(VehicleModule:GetHorseShowScaleRate(1)), tostring(VehicleModule:GetHorseShowScaleRate(2)), tostring(VehicleModule:GetHorseShowScaleRate(3)))
    return
  end
  if bInvalidFilledRate or nil ~= MouseRate and MouseRate <= 0 or nil ~= GamepadRate and GamepadRate <= 0 or nil ~= TouchRate and TouchRate <= 0 then
    _SP.Logger.LogWarn("GMSystem:GM_VehicleSetHorseShowScaleRates filled rates must be positive")
    return
  end
  local bAccepted = VehicleModule:SetHorseShowScaleRates(MouseRate, GamepadRate, TouchRate)
  _SP.Logger.LogFormat("[Vehicle][GM] SetHorseShowScaleRates mouse=%s gamepad=%s touch=%s accepted=%s", tostring(VehicleModule:GetHorseShowScaleRate(1)), tostring(VehicleModule:GetHorseShowScaleRate(2)), tostring(VehicleModule:GetHorseShowScaleRate(3)), tostring(bAccepted))
end

function GMSystem:GM_VehicleSetHorseShowRotateRates(Params)
  local VehicleModule = _SP.ModuleManager.CurrentModule:GetSubModule("Vehicle")
  if nil == VehicleModule then
    _SP.Logger.LogError("GMSystem:GM_VehicleSetHorseShowRotateRates Vehicle module not found")
    return
  end
  if not VehicleModule:IsHorseShowRateGMEnabled() then
    _SP.Logger.LogWarn("GMSystem:GM_VehicleSetHorseShowRotateRates GM override is disabled")
    return
  end
  local MouseRaw = Params and Params[1] or nil
  local GamepadRaw = Params and Params[2] or nil
  local TouchRaw = Params and Params[3] or nil
  if nil == MouseRaw or tostring(MouseRaw) == "" then
  end
  local MouseRate = tonumber(MouseRaw)
  if nil == GamepadRaw or tostring(GamepadRaw) == "" then
  end
  local GamepadRate = tonumber(GamepadRaw)
  if nil == TouchRaw or tostring(TouchRaw) == "" then
  end
  local TouchRate = tonumber(TouchRaw)
  local bInvalidFilledRate = nil ~= MouseRaw and tostring(MouseRaw) ~= "" and nil == MouseRate or nil ~= GamepadRaw and tostring(GamepadRaw) ~= "" and nil == GamepadRate or nil ~= TouchRaw and tostring(TouchRaw) ~= "" and nil == TouchRate
  if nil == MouseRate and nil == GamepadRate and nil == TouchRate then
    _SP.Logger.LogFormat("[Vehicle][GM] HorseShowRotateRate mouse=%s gamepad=%s touch=%s", tostring(VehicleModule:GetHorseShowRotateRate(1)), tostring(VehicleModule:GetHorseShowRotateRate(2)), tostring(VehicleModule:GetHorseShowRotateRate(3)))
    return
  end
  if bInvalidFilledRate or nil ~= MouseRate and MouseRate <= 0 or nil ~= GamepadRate and GamepadRate <= 0 or nil ~= TouchRate and TouchRate <= 0 then
    _SP.Logger.LogWarn("GMSystem:GM_VehicleSetHorseShowRotateRates filled rates must be positive")
    return
  end
  local bAccepted = VehicleModule:SetHorseShowRotateRates(MouseRate, GamepadRate, TouchRate)
  _SP.Logger.LogFormat("[Vehicle][GM] SetHorseShowRotateRates mouse=%s gamepad=%s touch=%s accepted=%s", tostring(VehicleModule:GetHorseShowRotateRate(1)), tostring(VehicleModule:GetHorseShowRotateRate(2)), tostring(VehicleModule:GetHorseShowRotateRate(3)), tostring(bAccepted))
end

function GMSystem:GM_VehicleToggleHorseShowRateGM(Params)
  local RawValue = Params and Params[1]
  local Value = nil == RawValue and 0 or tonumber(RawValue)
  if 0 ~= Value and 1 ~= Value then
    _SP.Logger.LogWarn("\233\169\172\231\154\174\229\177\149\231\164\186\229\128\141\231\142\135 GM \229\188\128\229\133\179\229\143\130\230\149\176\229\191\133\233\161\187\228\184\186 0 \230\136\150 1")
    return
  end
  local VehicleModule = _SP.ModuleManager.CurrentModule:GetSubModule("Vehicle")
  if nil == VehicleModule then
    _SP.Logger.LogError("GMSystem:GM_VehicleToggleHorseShowRateGM Vehicle module not found")
    return
  end
  local bEnabled = 1 == Value
  VehicleModule:SetHorseShowRateGMEnabled(bEnabled)
  _SP.Logger.LogFormat("[Vehicle][GM] HorseShowRateGM enabled=%s", tostring(bEnabled))
end

function GMSystem:PrintCurrentGuide(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.Guide.SubSystems.Dispatcher:GM_PrintCurrentGuide()
end

function GMSystem:PrintWaitingGuide(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.Guide.SubSystems.Dispatcher:GM_PrintWaitingGuide()
end

function GMSystem:PrintGuideSystemInfo()
  _SP.ModuleManager.CurrentModule.SubModules.Guide.SubSystems.GMCommand:PrintGuideSystemInfo()
end

function GMSystem:StopTriggerGuide()
  _SP.ModuleManager.CurrentModule.SubModules.Guide.SubSystems.Dispatcher:GM_StopTriggerGuide()
end

function GMSystem:StartGuide(Param1, Param2)
  local guide_id = tonumber(Param1[1])
  local close_gm = "" == Param1[2]
  _SP.ModuleManager.CurrentModule.SubModules.Guide.SubSystems.GMCommand:GM_StartGuide(guide_id)
  if close_gm then
    self.bGMPanelOpened = true
    self:OpenDebugPanel()
  end
end

function GMSystem:FinishCurrentGuideStep(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.Guide.SubSystems.Dispatcher:GM_ForceFinishCurrentStep()
  if close_gm then
    self.bGMPanelOpened = true
    self:OpenDebugPanel()
  end
end

function GMSystem:StopGuide(Param1, Param2)
  local guide_id = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.Guide.SubSystems.Dispatcher:GM_ForceAbortGuide(guide_id)
  if close_gm then
    self.bGMPanelOpened = true
    self:OpenDebugPanel()
  end
end

function GMSystem:StartAllGuide()
  _SP.ModuleManager.CurrentModule.SubModules.Guide.SubSystems.Launcher:LoadGuideEvents()
  if close_gm then
    self.bGMPanelOpened = true
    self:OpenDebugPanel()
  end
end

function GMSystem:StopAllGuide(Param1, Param2)
  local close_gm = "" == Param1[2]
  _SP.ModuleManager.CurrentModule.SubModules.Guide.SubSystems.Dispatcher:GM_StopAllGuide()
  if close_gm then
    self.bGMPanelOpened = true
    self:OpenDebugPanel()
  end
end

function GMSystem:DisableAllGuide(Param1, Param2)
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local GuideModule = CurrentModule and CurrentModule.SubModules and CurrentModule.SubModules.Guide
  if nil == GuideModule then
    _SP.Logger.LogWarn("GMSystem:DisableAllGuide Guide module is unavailable")
    return
  end
  local Text = Param2 and Param2.cmdInfo and Param2.cmdInfo.Text or "\231\166\129\231\148\168\230\137\128\230\156\137\229\188\149\229\175\188"
  local CurrentValue = self.currentCheckBoxValue and self.currentCheckBoxValue[Text]
  if nil == CurrentValue then
    CurrentValue = Param2 and Param2.CheckBoxSaveValue == true
  end
  if CurrentValue then
    GuideModule:GuideEnabled_ForAutomationTest()
  else
    GuideModule:GuideDisabled_ForAutomationTest()
  end
end

function GMSystem:GMTestHighlightArea(Param1)
  local GuideUIModule = _SP.ModuleManager.CurrentModule.SubModules.GuideUIModule
  if GuideUIModule then
    GuideUIModule:GMTestHighlightArea(Param1[1], tonumber(Param1[2]), tonumber(Param1[3]), tonumber(Param1[4]))
  end
  self.bGMPanelOpened = true
  self:OpenDebugPanel()
end

function GMSystem:GMTestHighlightAreaPath(Param1)
  local GuideUIModule = _SP.ModuleManager.CurrentModule.SubModules.GuideUIModule
  local UMGWidgets = _SP.SPUtil.split(Param1[1], "#")
  local Widgets = _SP.SPUtil.split(Param1[2], "#")
  local FindType_String = _SP.SPUtil.split(Param1[3], "#")
  local FindType = {}
  for i = 1, #FindType_String do
    FindType[i] = tonumber(FindType_String[i]) or 0
  end
  local HighLightBoxOffsetXs = {}
  local HighLightBoxOffsetX_String = _SP.SPUtil.split(Param1[4], "#")
  for i = 1, #HighLightBoxOffsetX_String do
    HighLightBoxOffsetXs[i] = tonumber(HighLightBoxOffsetX_String[i]) or 0
  end
  local HighLightBoxOffsetYs = {}
  local HighLightBoxOffsetY_String = _SP.SPUtil.split(Param1[5], "#")
  for i = 1, #HighLightBoxOffsetY_String do
    HighLightBoxOffsetYs[i] = tonumber(HighLightBoxOffsetY_String[i]) or 0
  end
  if GuideUIModule then
    GuideUIModule:GMTestHighlightAreaPath(UMGWidgets, Widgets, FindType, HighLightBoxOffsetXs, HighLightBoxOffsetYs, tonumber(Param1[6]))
  end
  self.bGMPanelOpened = true
  self:OpenDebugPanel()
end

function GMSystem:GuideForceEnableGamePadMode(Param1)
  _SP.ModuleManager.CurrentModule.SubModules.Guide.SubSystems.Dispatcher:GM_ForceChangeEnableGamePadMode()
end

function GMSystem:GuideFakeTask(Param1)
end

function GMSystem:OpenGraphicGuide(Param1)
  local PopupGuideId = tonumber(Param1[1])
  local GameplaySystemDispatcher = _SP.ModuleManager.CurrentModule.SubModules.GameplaySystemDispatcher
  if GameplaySystemDispatcher then
    GameplaySystemDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.GuideTipsUI, {GuideID = PopupGuideId})
    GameplaySystemDispatcher:Start()
  end
end

function GMSystem:OpenTutorial(Param1)
  local UIGraphicHandBook = _SP.ModuleManager.CurrentModule.SubModules.UIGraphicHandBook
  if not UIGraphicHandBook then
    return
  end
  local SubSystem = UIGraphicHandBook.SubSystems.HandBook
  if not SubSystem then
    return
  end
  local guides = {20001, 20002}
  local list_tbl = {}
  for _, guide in pairs(guides) do
    list_tbl[#list_tbl + 1] = {
      guide_id = guide,
      state = _SP.MsgEnum.EnmGuideState.ENM_GUIDE_STATE_UNLOCK,
      unlock_time = 0
    }
  end
  SubSystem:OnGetGuideList({result = 0, guide_list = list_tbl})
  _SP.SystemFunctionController:SwitchGroupByUserOperation("GraphicHandBook", {
    TutorialType = tonumber(Param1[1]),
    SelectTutorialIndex = tonumber(Param1[2])
  }, "GraphicHandBook")
  local GMSubmodule = _SP.ModuleManager.CurrentModule.SubModules.GMSubModule
  if GMSubmodule then
    GMSubmodule:CloseGMView()
  end
end

function GMSystem:AddNewGuideBookItem(Param1)
end

function GMSystem:StopGuideBookShortcut(Param1)
  local UIGraphicHandBook = _SP.ModuleManager.CurrentModule.SubModules.UIGraphicHandBook
  if not UIGraphicHandBook then
    return
  end
  UIGraphicHandBook:StopGuide()
  local GMSubmodule = _SP.ModuleManager.CurrentModule.SubModules.GMSubModule
  if GMSubmodule then
    GMSubmodule:CloseGMView()
  end
end

function GMSystem:PrintAllGachaData(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.Gacha.SubSystems.GachaData:GM_PrintAllGachaData()
end

function GMSystem:Gacha(Param1, Param2)
  local gacha_id = tonumber(Param1[1])
  local is_batch = not _SP.SPUtil.IsNullOrEmpty(Param1[2])
  _SP.ModuleManager.CurrentModule.SubModules.Gacha.SubSystems.GachaData:GM_Gacha(gacha_id, is_batch)
end

function GMSystem:GachaRebateAward(Param1, Param2)
  local gacha_id = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.Gacha.SubSystems.GachaData:GM_RebateAward(gacha_id)
end

function GMSystem:OpenGachaUI(Param1)
  local PoolID = tonumber(Param1[1]) or 1
  local ActiveParams = {PoolID = PoolID}
  _SP.SystemFunctionController:SwitchMutexGroup("GachaUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "ActiveReason", ActiveParams, false)
  local GMSubmodule = _SP.ModuleManager.CurrentModule.SubModules.GMSubModule
  if GMSubmodule then
    GMSubmodule:CloseGMView()
  end
end

function GMSystem:CloseGachaUI(Param1)
  _SP.SystemFunctionController:SwitchMutexGroup("GachaUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "ActiveReason", {}, false)
  local GachaUIModule = _SP.ModuleManager:GetSubModule("GachaUI")
  local GachaUISystem = GachaUIModule and GachaUIModule:GetGachaUISystem()
  if GachaUISystem then
    GachaUISystem:TryExitSystem()
  else
    _SP.Logger.LogWarn("GMSystem:CloseGachaUI() GachaUI Module GachaUISystem is nil")
  end
end

function GMSystem:_SetGachaCeremonyModeOverride(Mode)
  if Mode ~= GachaCeremonyGMMode.Video and Mode ~= GachaCeremonyGMMode.Scenario then
    _SP.Logger.LogError("GMSystem:_SetGachaCeremonyModeOverride() invalid Mode:%s", tostring(Mode))
    return
  end
  local OldMode = self._GachaCeremonyModeOverride
  self._GachaCeremonyModeOverride = Mode
  _SP.Logger.LogFormat("[GaCha] ceremony GM override changed old=%s new=%d", tostring(OldMode), Mode)
end

function GMSystem:SetGachaVideoCeremony()
  self:_SetGachaCeremonyModeOverride(GachaCeremonyGMMode.Video)
end

function GMSystem:SetGachaScenarioCeremony()
  self:_SetGachaCeremonyModeOverride(GachaCeremonyGMMode.Scenario)
end

function GMSystem:GetGachaCeremonyModeOverride()
  return self._GachaCeremonyModeOverride or GachaCeremonyGMMode.FollowConfig
end

function GMSystem:OnGMSpecialTopSkipCallback()
  _SP.Logger.Log("GMSystem:OnGMSpecialTopSkipCallback SpecialTopSkipUI skip triggered")
  if self._SpecialTopSkipUISwitcherHandle then
    self._SpecialTopSkipUISwitcherHandle:OnSystemExit()
    self._SpecialTopSkipUISwitcherHandle = nil
  end
end

function GMSystem:GMShowSkipUI(Param1)
  if self._SpecialTopSkipUISwitcherHandle then
    self._SpecialTopSkipUISwitcherHandle:OnSystemExit()
    self._SpecialTopSkipUISwitcherHandle = nil
  end
  self._SpecialTopSkipUISwitcherHandle = _SP.SystemFunctionController:SwitchFloatingGroup("SpecialTopSkipUI", "SpecialTopSkipUI", {
    LuaObject = self,
    CallBack = self.OnGMSpecialTopSkipCallback
  })
end

function GMSystem:GMHideSkipUI(Param1)
  if self._SpecialTopSkipUISwitcherHandle then
    self._SpecialTopSkipUISwitcherHandle:OnSystemExit()
    self._SpecialTopSkipUISwitcherHandle = nil
  end
end

function GMSystem:ReqGetGachaPoolList(Param1)
  local GachaModule = _SP.ModuleManager.CurrentModule.SubModules.Gacha
  if GachaModule then
    GachaModule:TryReqPoollist()
  end
end

function GMSystem:MockGachaUnlockedPool(Param1)
  local PoolID = tonumber(Param1 and Param1[1])
  if not PoolID or PoolID <= 0 or 0 ~= PoolID % 1 then
    _SP.Logger.LogError("GMSystem:MockGachaUnlockedPool invalid PoolID:%s", tostring(PoolID))
    return false
  end
  local GachaModule = _SP.ModuleManager:GetSubModule("Gacha")
  local GachaSystem = GachaModule and GachaModule:GetGachaSystem()
  if not GachaSystem then
    _SP.Logger.LogError("GMSystem:MockGachaUnlockedPool GachaSystem is nil")
    return false
  end
  if not GachaModule:GetGachaPoolData(PoolID) then
    _SP.Logger.LogError("GMSystem:MockGachaUnlockedPool pool is not cached, load pool list first PoolID:%d", PoolID)
    return false
  end
  local MockPoolList = {}
  for _, PoolData in ipairs(GachaModule:GetPoolList()) do
    MockPoolList[#MockPoolList + 1] = {
      ret = PoolData.PoolID == PoolID and 0 or 1,
      pool_id = PoolData.PoolID,
      currency_id = PoolData.CurrencyIDs,
      single_cost = PoolData.SingleCost,
      mult_cost = PoolData.MultiCost,
      start_time = PoolData.StartTime,
      end_time = PoolData.EndTime,
      daily_draw_limit = PoolData.DailyDrawLimit,
      ssr_trigger_left_draw = PoolData.SSRDrawLeft,
      ssrup_trigger_left_draw = PoolData.SSRGuaranteedDrawLeft,
      max_draw_count = PoolData.MaxDrawCount,
      take_rebate_max_draws = PoolData.TakeRebateMaxDraws,
      take_self_select_draws = PoolData.TakeSelfSelectDraws,
      is_take_self_select_reward = PoolData.IsTakeSelfSelectReward,
      self_select_item_list = PoolData.SelfSelectItemList,
      accumulate_draw_count = PoolData.AccumulateDrawCount
    }
  end
  local MockMsg = {
    result = 0,
    pool_info = MockPoolList,
    is_first_gacha = GachaModule:IsFirstGacha(),
    is_first_mult = GachaModule:IsFirstMultiGacha()
  }
  _SP.Logger.LogFormat("[Gacha GM] MockGachaUnlockedPool PoolID:%d PoolCount:%d", PoolID, #MockPoolList)
  GachaSystem:_OnRecvPoolList(MockMsg)
  return true
end

function GMSystem:ReqDoGacha(Param1)
  local PoolID = tonumber(Param1[1])
  local DrawCount = tonumber(Param1[2]) or 1
  local GachaModule = _SP.ModuleManager.CurrentModule.SubModules.Gacha
  if GachaModule then
    GachaModule:TryReqDoGacha(PoolID, DrawCount)
  end
end

function GMSystem:ReqGachaRebateClaim(Param1)
  local PoolID = tonumber(Param1[1]) or 0
  local CountTrigger = tonumber(Param1[2]) or 0
  local GachaModule = _SP.ModuleManager.CurrentModule.SubModules.Gacha
  if GachaModule then
    local bSent = GachaModule:TryReqRebateClaim(PoolID, CountTrigger)
    if not bSent then
      _SP.Logger.LogWarn("GMSystem:ReqGachaRebateClaim() rejected PoolID:%d CountTrigger:%d", PoolID, CountTrigger)
    end
  else
    _SP.Logger.LogError("GMSystem:ReqGachaRebateClaim() Gacha Module is nil")
  end
end

function GMSystem:ReqGachaSelfSelectClaim(Param1)
  local PoolID = tonumber(Param1[1]) or 0
  local SelectedItemID = tonumber(Param1[2]) or 0
  local GachaModule = _SP.ModuleManager.CurrentModule.SubModules.Gacha
  if GachaModule then
    local bSent = GachaModule:TryReqSelfSelectClaim(PoolID, SelectedItemID)
    if not bSent then
      _SP.Logger.LogWarn("GMSystem:ReqGachaSelfSelectClaim() rejected PoolID:%d SelectedItemID:%d", PoolID, SelectedItemID)
    end
  else
    _SP.Logger.LogError("GMSystem:ReqGachaSelfSelectClaim() Gacha Module is nil")
  end
end

function GMSystem:OpenGachaSelfSelectPreview(Param1)
  local PoolIDParam = Param1 and Param1[1] or nil
  local PoolID = tonumber(PoolIDParam)
  if not PoolID or PoolID <= 0 or 0 ~= PoolID % 1 then
    _SP.Logger.LogError("GMSystem:OpenGachaSelfSelectPreview() invalid PoolID:%s", tostring(PoolIDParam))
    return
  end
  local CurrentModule = _SP.ModuleManager.CurrentModule
  local GachaUIModule = CurrentModule and CurrentModule:GetSubModule("GachaUI")
  if not GachaUIModule then
    _SP.Logger.LogError("GMSystem:OpenGachaSelfSelectPreview() GachaUI Module is nil")
    return
  end
  local GachaUISystem = GachaUIModule:GetSubModuleSystem("GachaUI")
  if not GachaUISystem or not GachaUISystem.OpenSelfSelectGift then
    _SP.Logger.LogError("GMSystem:OpenGachaSelfSelectPreview() GachaUI System is unavailable")
    return
  end
  if not GachaUISystem:OpenSelfSelectGift(PoolID) then
    _SP.Logger.LogWarn("GMSystem:OpenGachaSelfSelectPreview() failed to open, PoolID:%d", PoolID)
  end
end

function GMSystem:PrintGachaRebateRedDotData(Param1)
  local CurrentModule = _SP.ModuleManager.CurrentModule
  local GachaModule = CurrentModule and CurrentModule.SubModules and CurrentModule.SubModules.Gacha
  local GachaRedDotSystem = GachaModule and GachaModule.SubSystems and GachaModule.SubSystems.GachaRedDot
  if not GachaRedDotSystem then
    _SP.Logger.LogError("GMSystem:PrintGachaRebateRedDotData() GachaRedDot System is nil")
    return
  end
  if not GachaRedDotSystem.GM_PrintRebateRedDotData then
    _SP.Logger.LogError("GMSystem:PrintGachaRebateRedDotData() GM_PrintRebateRedDotData is unavailable")
    return
  end
  local PoolIDParam = Param1 and Param1[1] or nil
  if "" == PoolIDParam then
    PoolIDParam = nil
  end
  GachaRedDotSystem:GM_PrintRebateRedDotData(PoolIDParam)
end

function GMSystem:GetGachaRecordURL(Param1)
  local PoolID = tonumber(Param1[1])
  local GachaUIModule = _SP.ModuleManager:GetSubModule("GachaUI")
  if GachaUIModule then
    GachaUIModule:RequestGachaRecordURL(PoolID, self, self.OnGachaRecordURLResult)
  else
    _SP.Logger.LogWarn("GMSystem:GetGachaRecordURL() GachaUI Module GachaUISystem is nil")
  end
end

function GMSystem:OnGachaRecordURLResult(URL)
  if _SP.SPUtil.IsNullOrEmpty(URL) then
    _SP.Logger.LogError("GMSystem:OnGachaRecordURLResult() URL is empty, request dropped or build failed")
    return
  end
  _SP.Logger.LogFormat("GMSystem:GetGachaRecordURL() URL: %s", URL)
end

function GMSystem:GMFetchProfileAuthorizeTicket()
  if _SP.HESDKExt == nil then
    _SP.Logger.LogError("[GMTicket] HESDKExt is nil")
    return
  end
  local Udid = _SP.TrackSystem and _SP.TrackSystem:GetDeviceUdid() or ""
  local StartMs = os.clock() * 1000
  _SP.Logger.LogFormat("[GMTicket] fetch start Udid=%s", tostring(Udid))
  local RequestId = _SP.HESDKExt:FetchProfileAuthorizeTicket(function(States, Ticket)
    local CostMs = os.clock() * 1000 - StartMs
    _SP.Logger.LogFormat("[GMTicket] callback States=%s Cost=%.0fms", tostring(States), CostMs)
    if 1 == States then
      local TicketStr = tostring(Ticket)
      _SP.Logger.LogFormat("[GMTicket] ticket len=%d", #TicketStr)
      _SP.Logger.LogFormat("[GMTicket] ticket full=%s", TicketStr)
      local HasSpecial = string.match(TicketStr, "[^%w%-_%.~]")
      _SP.Logger.LogFormat("[GMTicket] needUrlEncode=%s firstSpecial=%s", tostring(nil ~= HasSpecial), tostring(HasSpecial))
    else
      _SP.Logger.LogFormat("[GMTicket] failed message=%s", tostring(Ticket))
    end
  end)
  _SP.Logger.LogFormat("[GMTicket] request sent RequestId=%s", tostring(RequestId))
end

function GMSystem:GMFetchProfileAuthorizeTicketConcurrent(Param1)
  if _SP.HESDKExt == nil then
    _SP.Logger.LogError("[GMTicket] HESDKExt is nil")
    return
  end
  local Count = tonumber(Param1 and Param1[1]) or 3
  if Count < 1 then
    Count = 1
  end
  _SP.Logger.LogFormat("[GMTicket] concurrent start Count=%d", Count)
  for i = 1, Count do
    local RequestId = _SP.HESDKExt:FetchProfileAuthorizeTicket(function(States, Ticket)
      local TicketStr = tostring(Ticket)
      local Preview = 1 == States and string.sub(TicketStr, 1, 8) .. "..." or TicketStr
      _SP.Logger.LogFormat("[GMTicket] concurrent callback index=%d States=%s Ticket=%s", i, tostring(States), Preview)
    end)
    _SP.Logger.LogFormat("[GMTicket] concurrent sent index=%d RequestId=%s", i, tostring(RequestId))
  end
end

function GMSystem:ToggleGachaRecordURLMode(Param1, Param2)
  local Text = Param2 and Param2.cmdInfo and Param2.cmdInfo.Text
  local bEnable = nil ~= Param2 and Param2.CheckBoxSaveValue ~= true
  local GachaUIModule = _SP.ModuleManager:GetSubModule("GachaUI")
  local GachaRecordSystem = GachaUIModule and GachaUIModule.GetGachaRecordSystem and GachaUIModule:GetGachaRecordSystem()
  if GachaRecordSystem and GachaRecordSystem.SetNewURLModeEnabled then
    GachaRecordSystem:SetNewURLModeEnabled(bEnable)
  else
    _SP.Logger.LogWarn("GMSystem:ToggleGachaRecordURLMode GachaRecordSystem is nil")
  end
  if nil ~= Text then
    self.currentCheckBoxValue[Text] = bEnable
  end
end

function GMSystem:SetGachaRecordURL(Param1)
  local URLHeader = Param1 and Param1[1] or ""
  _SP.Logger.LogFormat("[GMTicket] SetGachaRecordURL URLHeader=%s", URLHeader)
  local GachaUIModule = _SP.ModuleManager:GetSubModule("GachaUI")
  local GachaRecordSystem = GachaUIModule and GachaUIModule.GetGachaRecordSystem and GachaUIModule:GetGachaRecordSystem()
  if GachaRecordSystem and GachaRecordSystem.SetURLHeader then
    _SP.Logger.LogFormat("[GMTicket] SetGachaRecordURL calling SetURLHeader with URLHeader=%s", URLHeader)
    GachaRecordSystem:SetURLHeader(URLHeader)
  else
    _SP.Logger.LogWarn("GMSystem:SetGachaRecordURL GachaRecordSystem is nil")
  end
end

function GMSystem:ToggleGachaRecordTicket(Param1, Param2)
  local Text = Param2 and Param2.cmdInfo and Param2.cmdInfo.Text
  local bEnable = nil ~= Param2 and Param2.CheckBoxSaveValue ~= true
  local GachaUIModule = _SP.ModuleManager:GetSubModule("GachaUI")
  local GachaRecordSystem = GachaUIModule and GachaUIModule.GetGachaRecordSystem and GachaUIModule:GetGachaRecordSystem()
  if GachaRecordSystem and GachaRecordSystem.SetTicketEnabled then
    GachaRecordSystem:SetTicketEnabled(bEnable)
  else
    _SP.Logger.LogWarn("GMSystem:ToggleGachaRecordTicket GachaRecordSystem is nil")
  end
  if nil ~= Text then
    self.currentCheckBoxValue[Text] = bEnable
  end
end

function GMSystem:GMTestGachaTicketSwitch(Param1)
  local GachaUIModule = _SP.ModuleManager:GetSubModule("GachaUI")
  if GachaUIModule and GachaUIModule.GM_TestTicketSwitchRapid then
    GachaUIModule:GM_TestTicketSwitchRapid(Param1)
  else
    _SP.Logger.LogWarn("GMSystem:GMTestGachaTicketSwitch GachaUI module is nil")
  end
end

function GMSystem:DoMD5Test(Param1)
  local SERVICE_SECRET = "x8flJNZFMnUbEoJtueR2cyr0ytNEfs7h"
  local SIGN_EXPECTED = "654945919c89307fdcc1c62a124bf867"
  local params = {
    user_id = "xuwei888",
    role_id = 2540038601686024193,
    pool_id = 2,
    env = "cn_release",
    world_id = 141,
    lang = "zh-cn",
    timestamp = 1773625553
  }
  
  local function URLEncode(str)
    if nil == str then
      return ""
    end
    str = tostring(str)
    str = str:gsub("\n", "\r\n")
    str = str:gsub("([^%w%-%.%_%~ ])", function(c)
      return string.format("%%%02X", string.byte(c))
    end)
    str = str:gsub(" ", "+")
    return str
  end
  
  local function FormatByKeys(params)
    local keys = {}
    for k in pairs(params) do
      table.insert(keys, k)
    end
    table.sort(keys)
    local parts = {}
    for _, k in ipairs(keys) do
      local v = params[k]
      table.insert(parts, URLEncode(tostring(k)) .. "=" .. URLEncode(tostring(v)))
    end
    return table.concat(parts, "&")
  end
  
  local function GetMD5Sign(FormattedParams)
    local str = FormattedParams .. SERVICE_SECRET
    return UE.USPGameLuaFunctionLibrary.GetMD5String(str)
  end
  
  local FormattedParams = FormatByKeys(params)
  local Sign = GetMD5Sign(FormattedParams)
  local FinalURL = FormattedParams .. "&sign=" .. Sign
  local bSuccess = Sign == SIGN_EXPECTED
  _SP.Logger.LogFormat("GMSystem:DoMD5Test bSuccess: %s, Sign: %s, SIGN_EXPECTED: %s", tostring(bSuccess), Sign, SIGN_EXPECTED)
  _SP.Logger.LogFormat("GMSystem:DoMD5Test FinalURL: %s", FinalURL)
end

function GMSystem:PrintGachaRecordUserRawRegion(Param1)
  local RawRegion = _SP.VersionUpdateManager.RegionUtil:GetRawUserInfoRegion()
  _SP.Logger.LogFormat("GMSystem:PrintGachaRecordUserRawRegion RawRegion: %s", tostring(RawRegion))
end

function GMSystem:SetGachaRecordUserRawRegion(Param1)
end

function GMSystem:PrintAllSystemSimpleInfo(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:PrintAllSimpleInfo()
end

function GMSystem:PrintAllSystemDetailInfo(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:PrintAllDetailInfo()
end

function GMSystem:PrintSystemSimpleInfo(Param1, Param2)
  local SystemFunctionType = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:PrintSimpleInfo(SystemFunctionType)
end

function GMSystem:PrintSystemDetailInfo(Param1, Param2)
  local SystemFunctionType = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:PrintDetailInfo(SystemFunctionType)
end

function GMSystem:RegisterAllSystemObserver(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:RegisterAllObserver()
end

function GMSystem:UnRegisterAllSystemObserver(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:UnRegisterAllObserver()
end

function GMSystem:RegisterSystemObserver(Param1, Param2)
  local SystemFunctionType = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:RegisterObserver(SystemFunctionType)
end

function GMSystem:UnRegisterSystemObserver(Param1, Param2)
  local SystemFunctionType = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:UnRegisterObserver(SystemFunctionType)
end

function GMSystem:PrintCurrentSystemFunctionGroup(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:PrintCurrentSystemFunctionGroup()
end

function GMSystem:PrintSwitchingSystemFunctionGroup(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:PrintSwitchingSystemFunctionGroup()
end

function GMSystem:PrintWaitingSystemFunctionGroup(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:PrintWaitingSystemFunctionGroup()
end

function GMSystem:UnlockAllSystemFunction(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:UnlockAllSystemFunction()
end

function GMSystem:LockAllSystemFunction(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:LockAllSystemFunction()
end

function GMSystem:UnlockSystemFunction(Param1, Param2)
  local SystemFunctionType = tonumber(Param1[1])
  local Source = Param1[2]
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:UnlockSystemFunction(SystemFunctionType, Source)
end

function GMSystem:LockSystemFunction(Param1, Param2)
  local SystemFunctionType = tonumber(Param1[1])
  local Source = Param1[2]
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:LockSystemFunction(SystemFunctionType, Source)
end

function GMSystem:SetSystemFunctionEnable(Param1, Param2)
  local SystemFunctionType = tonumber(Param1[1])
  local Reason = Param1[2]
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:SetSystemFunctionEnable(SystemFunctionType, Reason)
end

function GMSystem:StopSystemFunctionEnable(Param1, Param2)
  local SystemFunctionType = tonumber(Param1[1])
  local Reason = Param1[2]
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:StopSystemFunctionEnable(SystemFunctionType, Reason)
end

function GMSystem:SetSystemFunctionDisable(Param1, Param2)
  local SystemFunctionType = tonumber(Param1[1])
  local Reason = Param1[2]
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:SetSystemFunctionDisable(SystemFunctionType, Reason)
end

function GMSystem:StopSystemFunctionDisable(Param1, Param2)
  local SystemFunctionType = tonumber(Param1[1])
  local Reason = Param1[2]
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:StopSystemFunctionDisable(SystemFunctionType, Reason)
end

function GMSystem:SetSystemFunctionLoad(Param1, Param2)
  local SystemFunctionType = tonumber(Param1[1])
  local Reason = Param1[2]
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:SetSystemFunctionLoad(SystemFunctionType, Reason)
end

function GMSystem:StopSystemFunctionLoad(Param1, Param2)
  local SystemFunctionType = tonumber(Param1[1])
  local Reason = Param1[2]
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:StopSystemFunctionLoad(SystemFunctionType, Reason)
end

function GMSystem:SetSystemFunctionActive(Param1, Param2)
  local SystemFunctionType = tonumber(Param1[1])
  local Reason = Param1[2]
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:SetSystemFunctionActive(SystemFunctionType, Reason)
end

function GMSystem:StopSystemFunctionActive(Param1, Param2)
  local SystemFunctionType = tonumber(Param1[1])
  local Reason = Param1[2]
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:StopSystemFunctionActive(SystemFunctionType, Reason)
end

function GMSystem:SetSystemFunctionDeActive(Param1, Param2)
  local SystemFunctionType = tonumber(Param1[1])
  local Reason = Param1[2]
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:SetSystemFunctionDeActive(SystemFunctionType, Reason)
end

function GMSystem:StopSystemFunctionDeActive(Param1, Param2)
  local SystemFunctionType = tonumber(Param1[1])
  local Reason = Param1[2]
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:StopSystemFunctionDeActive(SystemFunctionType, Reason)
end

function GMSystem:SwitchSystemFunctionGroup(Param1, Param2)
  local SystemFunctionGroup = Param1[1]
  local SwitchReason = tonumber(Param1[2])
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:SwitchSystemFunctionGroup(SystemFunctionGroup, SwitchReason)
  local GMSubModule = _SP.ModuleManager.CurrentModule.SubModules.GMSubModule
  if GMSubModule then
    GMSubModule:CloseGMView()
  end
end

function GMSystem:ExitSystemFunctionGroup(Param1, Param2)
  local SystemFunctionGroup = Param1[1]
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:ExitSystemFunctionGroup(SystemFunctionGroup)
end

function GMSystem:ExitCurrentMutexGroup(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:ExitCurrentMutexGroup()
end

function GMSystem:ExitToBackground(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:ExitToBackground()
end

function GMSystem:ExitAllSystemFunctionGroup(Param1, Param2)
  local IncludeCriticalGroup = 1 == tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:ExitAllSystemFunctionGroup(IncludeCriticalGroup)
end

function GMSystem:PrintSystemJumpDetails(Param1, Param2)
  local JumpID = tonumber(Param1[1])
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:PrintSystemJumpDetails(JumpID)
end

function GMSystem:ExecuteSystemJump(Param1, Param2)
  local JumpID = tonumber(Param1[1])
  local SwitchReason = tonumber(Param1[2])
  _SP.ModuleManager.CurrentModule.SubModules.SystemFunctionController.SubSystems.SystemFunctionInfoCenter.GM:ExecuteSystemJump(JumpID, SwitchReason)
end

function GMSystem:ToggleHUDDebug(Param1, Param2)
  local UIControllerMod = _SP.ModuleManager.CurrentModule:GetSubModule("CommonUISubModule")
  UIControllerMod:SetEnableDebug(not UIControllerMod.bEnableDebug)
end

function GMSystem:DebugReloadHUDConfig(Param1, Param2)
  local UIControllerMod = _SP.ModuleManager.CurrentModule:GetSubModule("CommonUISubModule")
  UIControllerMod:GetSubModuleSystem("LayoutManagerV2"):ReloadHUDConfigs()
end

function GMSystem:DebugNiagara_HiddenNiagara_Other(Param1, Param2)
  local BuffSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPNiagaraManagerSystem.StaticClass())
  if nil == BuffSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:BuffSystem is nil"))
    return
  end
  BuffSystem:Debug_SetHiddenNiagara(4, true)
end

function GMSystem:DebugNiagara_UnHiddenNiagara_Other(Param1, Param2)
  local BuffSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPNiagaraManagerSystem.StaticClass())
  if nil == BuffSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:BuffSystem is nil"))
    return
  end
  BuffSystem:Debug_SetHiddenNiagara(4, false)
end

function GMSystem:NumberPop_DisableNumberPop(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.NumberPop.DisableNumberPop 0")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.NumberPop.DisableNumberPop 1")
  end
end

function GMSystem:NumberPop_UseUIDisplay(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.NumberPop.DisplayMode 0")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.NumberPop.DisplayMode 1")
  end
end

function GMSystem:DebugNiagara_DrawNiagaraInfo(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.Niagara.DrawNiagaraInfo 0")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.Niagara.DrawNiagaraInfo 1")
  end
end

function GMSystem:DebugNiagara_DrawNiagaraInfoFilter(Param1, Param2)
  local Text = Param1[1]
  if "" == Text then
    Text = "SP.Niagara.DrawNiagaraInfoFilter " .. "\"\""
  else
    Text = "SP.Niagara.DrawNiagaraInfoFilter " .. Text
  end
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), Text)
end

function GMSystem:DebugNiagara_DrawNiagaraInfoOwnerFilter(Param1, Param2)
  local Text = Param1[1]
  if "" == Text then
    Text = "SP.Niagara.DrawNiagaraInfoOwnerFilter " .. "\"\""
  else
    Text = "SP.Niagara.DrawNiagaraInfoOwnerFilter " .. Text
  end
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), Text)
end

function GMSystem:DebugNiagara_SetPoolPrimeSize(Param)
  local Path = "/Game/ArtRes/EffectRes/CommonParticle/Blood/BloodReaction/Temp/NS_BloodLiquid_Spwan_Temp.NS_BloodLiquid_Spwan_Temp"
  local Size = tonumber(Param[1]) or 5
  if "" ~= Param[2] then
    Path = Param[2]
  end
  local niagara_sys = UE.LoadObject(Path)
  if nil == niagara_sys then
    _SP.Logger.LogWarn(string.format("DebugNiagara_SetPoolPrimeSize:niagara_sys is nil"))
    return
  end
  _SP.Logger.Log("DebugNiagara_SetPoolPrimeSize before:", niagara_sys:GetName(), niagara_sys.PoolPrimeSize)
  niagara_sys.PoolPrimeSize = Size
  _SP.Logger.Log("DebugNiagara_SetPoolPrimeSize after:", niagara_sys:GetName(), niagara_sys.PoolPrimeSize)
end

function GMSystem:Debug_CallActiveAllMonsterBodyPart(Param1, Param2)
  local TempSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleMonsterSystem.StaticClass())
  if nil == TempSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:TempSystem is nil"))
    return
  end
  TempSystem:Debug_CallActiveAllMonsterBodyPart()
end

function GMSystem:Debug_CallDeactiveAllMonsterBodyPart(Param1, Param2)
  local TempSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleMonsterSystem.StaticClass())
  if nil == TempSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:TempSystem is nil"))
    return
  end
  TempSystem:Debug_CallDeactivateAllMonsterBodyPart()
end

function GMSystem:Debug_CallRegenerateAllMonsterBodyPart(Param1, Param2)
  local TempSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleMonsterSystem.StaticClass())
  if nil == TempSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:TempSystem is nil"))
    return
  end
  TempSystem:Debug_CallRegenerateAllMonsterBodyPart()
end

function GMSystem:DebugLogin()
  _SP.VersionUpdateManager.Authentic:HeLogin()
end

function GMSystem:DebugLogout()
  _SP.VersionUpdateManager.Authentic:HeLogout()
end

function GMSystem:DebugSwitchToMobile()
  _SP.VersionUpdateManager.Authentic:SetChannelName("mobile")
end

function GMSystem:DebugSwitchToEmail()
  _SP.VersionUpdateManager.Authentic:SetChannelName("email")
end

function GMSystem:DebugNotice()
  self.noticeID = UE.USPHttpHelper.GetInst():HttpGet_CPP("https://gmserverdev-silver-tp.happyelements.cn/api/noticeV2/listApi?project=tog&pageNo=1&pageSize=2", "66666", self.ShowDebugNotice)
end

function GMSystem.ShowDebugNotice(MessageBody, bSucceeded, Cookie)
  local json = require("Util/Json/dkjson")
  local data = json.decode(MessageBody)
  local args = {}
  args.title = data.ret.data[1].contentList[1].longTitle
  args.content = data.ret.data[1].contentList[1].noticeContent
  args.confirmCallBack = nil
  args.cancelCallBack = nil
  args.luaObject = self
  args.AutoClose = true
  _SP.ModuleManager.CurrentModule.SubModules.Popup.SubSystems.PopupSystem:OnOpenDialog(args)
end

function GMSystem:DebugPayCall(Param1)
  local ID = tonumber(Param1[1]) or 1001
  _SP.PaymentSystem:PayCall(ID)
end

function GMSystem:DebugAgree(Param1)
  local IsAgree = tostring(Param1[1]) or ""
  if IsAgree and "1" == IsAgree then
    _SP.LocalCacheManager:SaveCommonSetting(1, _SP.LocalCacheManager.SystemType.Login, "DisclaimerAgree", "true")
  else
    _SP.LocalCacheManager:SaveCommonSetting(1, _SP.LocalCacheManager.SystemType.Login, "DisclaimerAgree", "false")
  end
end

function GMSystem:ExitGame()
  _SP.SPUtil.ExitGame()
end

function GMSystem:GetRegionReward(Param1, Param2)
  local RegionID = tonumber(Param1[1]) or 0
  _SP.ModuleManager.CurrentModule.SubModules.MapExplorationManger.SubSystems.RegionalProgressSystem:Debug_GetRegionReward(RegionID)
end

function GMSystem:PrintRegionData(Param1, Param2)
  local RegionID = tonumber(Param1[1]) or 0
  local SubRegionID = tonumber(Param1[2]) or 0
  local test2 = _SP.ModuleManager.CurrentModule.SubModules.MapExplorationManger.SubSystems.RegionalProgressSystem:GetRegionDataForUI(RegionID)
  if test2 then
    _SP.Logger.Log(string.format("GMSystem:TriggerPOITask test = %s", test2))
  end
  local subRegionData2 = _SP.ModuleManager.CurrentModule.SubModules.MapExplorationManger.SubSystems.RegionalProgressSystem:GetSubRegionDataForUI(RegionID, SubRegionID)
  if subRegionData2 then
    _SP.Logger.Log(string.format("GMSystem:TriggerPOITask subRegionData = %s", subRegionData2))
  end
  local totalProgress = _SP.ModuleManager.CurrentModule.SubModules.MapExplorationManger.SubSystems.RegionalProgressSystem:GetRegionTotalProgress(RegionID)
  if totalProgress then
    _SP.Logger.Log(string.format("GMSystem:TriggerPOITask totalProgress = %s", totalProgress))
  end
  local subRegionTotalProgress = _SP.ModuleManager.CurrentModule.SubModules.MapExplorationManger.SubSystems.RegionalProgressSystem:GetSubRegionTotalProgress(RegionID, SubRegionID)
  if subRegionTotalProgress then
    _SP.Logger.Log(string.format("GMSystem:TriggerPOITask subRegionTotalProgress = %s", subRegionTotalProgress))
  end
  local sortedSequenceProgress = _SP.ModuleManager.CurrentModule.SubModules.MapExplorationManger.SubSystems.RegionalProgressSystem:GetSortedSequenceProgress(RegionID, SubRegionID)
  if sortedSequenceProgress then
    _SP.Logger.Log(string.format("GMSystem:TriggerPOITask sortedSequenceProgress = %s", sortedSequenceProgress))
  end
end

function GMSystem:RegisterPOITaskToMap(Param1, Param2)
  local POIID = tonumber(Param1[1]) or 0
  local show = tonumber(Param1[2]) or 1
  _SP.ModuleManager.CurrentModule.SubModules.MapExplorationManger.SubSystems.RegionalProgressSystem:Debug_RegisterPOITaskToMap(POIID)
  if 0 == show then
    _SP.ModuleManager.CurrentModule.SubModules.MapExplorationManger.SubSystems.RegionalProgressSystem:OnRemoveMapTagNotify(POIID)
  end
end

function GMSystem:AddPOITaskNavgationPoint(Param1, Param2)
  local POIID = tonumber(Param1[1]) or 0
  _SP.ModuleManager.CurrentModule.SubModules.MapExplorationManger.SubSystems.RegionalProgressSystem:AddPOITaskNavigationPoint(POIID)
end

function GMSystem:RemovePOITaskNavgationPoint(Param1, Param2)
  local POIID = tonumber(Param1[1]) or 0
  _SP.ModuleManager.CurrentModule.SubModules.POITaskModule.SubSystems.POITask:RemovePOITaskNavigationPoint(POIID)
end

function GMSystem:TriggerPOITask(Param1, Param2)
  local POIID = tonumber(Param1[1]) or 0
  _SP.ModuleManager.CurrentModule.SubModules.POITaskModule.SubSystems.POITask:Debug_TriggerPOITask(POIID)
end

function GMSystem:UnTriggerPOITask(Param1, Param2)
  local POIID = tonumber(Param1[1]) or 0
  _SP.ModuleManager.CurrentModule.SubModules.MapExplorationManger.SubSystems.POITriggerSystem:Debug_UnTriggerPOITask(POIID)
end

function GMSystem:TriggerOverlapBySphereRange(Param1, Param2)
  local TempSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UDestructableObjectManager.StaticClass())
  if nil == TempSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:TempSystem is nil"))
    return
  end
  local sphereRadius = tonumber(Param1[1]) or 0
  TempSystem:Debug_TriggerOverlapBySphereRange(sphereRadius)
end

function GMSystem:RecoverAllDestructableObject(Param1, Param2)
  local Module = _SP.ModuleManager.CurrentModule.SubModules.DestructableObjectModule.SubSystems.s_common_DestructableObjectManager
  if Module then
    Module:RecoverAllDestructableObject()
  end
end

function GMSystem:HideAllDestructableObject(Param1, Param2)
  local Module = _SP.ModuleManager.CurrentModule.SubModules.DestructableObjectModule.SubSystems.s_common_DestructableObjectManager
  if Module then
    Module:HideAllDestructableObject()
  end
end

function GMSystem:SetCurrentFrameCreateNum(Param1, Param2)
  local Module = _SP.ModuleManager.CurrentModule.SubModules.DestructableObjectModule
  if Module then
    local FrameCreateNum = tonumber(Param1[1]) or nil
    Module:SetCurrentFrameCreateNum(FrameCreateNum)
  end
end

function GMSystem:SetCurrentFrameDestroyNum(Param1, Param2)
  local Module = _SP.ModuleManager.CurrentModule.SubModules.DestructableObjectModule
  if Module then
    local FrameDestroyNum = tonumber(Param1[1]) or nil
    Module:SetCurrentFrameDestroyNum(FrameDestroyNum)
  end
end

function GMSystem:DebugGMPermission(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  local Module = _SP.ModuleManager.CurrentModule.SubModules.DestructableObjectModule.SubSystems.s_common_DestructableObjectManager
  if Module then
  end
end

function GMSystem:DebugPrintUnlockCondition(Param1)
  local GlobalEventSystem = _SP.ModuleManager.CurrentModule.SubModules.GlobalEvent.SubSystems.GlobalEvent
  
  local function LogUnlockCondition(UnlockConditionID)
    _SP.Logger.LogFormat("UnlockConditionID:%q, bUnlocked:%q", UnlockConditionID, GlobalEventSystem:IsUnlockConditionReached(UnlockConditionID))
  end
  
  if GlobalEventSystem then
    if "" == Param1[1] or nil == Param1[1] then
      local UnlockConditionTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_UnlockConditionTable)
      for _, v in pairs(UnlockConditionTable or {}) do
        LogUnlockCondition(v.ID)
      end
    else
      LogUnlockCondition(tonumber(Param1[1]))
    end
  end
end

function GMSystem:DebugPrintFeatureUnlockState(Param1)
  local GlobalEventSystem = _SP.ModuleManager.CurrentModule.SubModules.GlobalEvent.SubSystems.GlobalEvent
  local SystemTypeTable = _SP.DataManager:CreateReverseLookupTable(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType)
  
  local function LogFeature(FeatureID)
    local UnlockFeatureInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_UnlockFeatureTable, FeatureID)
    if not UnlockFeatureInfo then
      return
    end
    local bReached = GlobalEventSystem:IsUnlockConditionReached(UnlockFeatureInfo.UnlockConditionID)
    if not UnlockFeatureInfo.UnlockConditionID or true == bReached then
      _SP.Logger.LogFormat("ClientSystemType:%q Unlocked", SystemTypeTable[UnlockFeatureInfo.ClientSystemType])
    else
      _SP.Logger.LogFormat("ClientSystemType:%q Blocked", SystemTypeTable[UnlockFeatureInfo.ClientSystemType])
    end
  end
  
  if GlobalEventSystem then
    if "" == Param1[1] or nil == Param1[1] then
      local UnlockFeatureTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_UnlockFeatureTable)
      for _, v in pairs(UnlockFeatureTable or {}) do
        LogFeature(v.ID)
      end
    else
      LogFeature(tonumber(Param1[1]))
    end
  end
end

function GMSystem:DebugPrintClientEventState(Param1)
  local GlobalEventSystem = _SP.ModuleManager.CurrentModule.SubModules.GlobalEvent.SubSystems.GlobalEvent
  if GlobalEventSystem then
    local SubTypeMap = GlobalEventSystem.SubModuleConfig.FinishEventSubTypeMap
    _SP.Logger.Log("-----------------------DebugPrintClientEventState-----------------------")
    for k, _ in pairs(SubTypeMap) do
      local EventList = GlobalEventSystem:GetClientEventByType(k)
      for _, v in pairs(EventList) do
        _SP.Logger.LogFormat("EventInfo: ID=%q, SubType=%q, UnlockConditionID=%q, Args=%q", v.ID, v.SubType, v.UnlockConditionID, table.concat(v.Args, ","))
      end
    end
  end
end

function GMSystem:DebugRefreshAchievementData(Param1)
  local AchievementSystem = _SP.ModuleManager.CurrentModule.SubModules.Achievement.SubSystems.Achievement
  if AchievementSystem then
    AchievementSystem:InitNetData()
  end
end

function GMSystem:DebugAchievementPrintAchievement(Param1)
  local AchievementSystem = _SP.ModuleManager.CurrentModule.SubModules.Achievement.SubSystems.Achievement
  local EnumSearchTable = _SP.DataManager:CreateReverseLookupTable(_SP.DataManager.DataEnumTypeConfig.AchievementRare)
  
  local function LogAchievement(ID)
    local AchievementInfo = AchievementSystem:GetAchievementInfo(tonumber(Param1[1]))
    if not AchievementInfo then
      return
    end
    _SP.Logger.LogFormat("AchievementInfo: ID=%q, Progress:%q/%q, FinishTime=%q, bRewardGet=%q, Rare=%q, Visibility=%q", AchievementInfo.ID, AchievementInfo.Progress, AchievementInfo.Total, AchievementInfo.FinishTime, AchievementInfo.bRewardGet, EnumSearchTable[AchievementInfo.Rare], AchievementInfo.Visibility)
  end
  
  if AchievementSystem then
    if "" == Param1[1] or nil == Param1[1] then
      for _, v in pairs(AchievementSystem.DataStore.AchievementInfo or {}) do
        LogAchievement(v)
      end
    else
      LogAchievement(tonumber(Param1[1]))
    end
  end
end

function GMSystem:GmLoadLantern()
  _SP.ModuleManager.CurrentModule.SubModules.RoleManager.SubSystems.CharacterOperatorSystem.RoleManager:RequestExtraPSMLoad("Tour_FlashLight")
end

function GMSystem:GmEnterLantern()
  local LanternAbility = _SP.ModuleManager:GetSubModule("LanternAbility")
  if nil == LanternAbility then
    _SP.Logger.LogError("GMSystem:GmEnterLantern LanternAbility not found (register it in the gameplay MainModule)")
    return
  end
  local bOk, Reason = LanternAbility:TryEnterLantern()
  _SP.Logger.Log(string.format("GMSystem:GmEnterLantern ok:%s reason:%s", tostring(bOk), tostring(Reason)))
end

function GMSystem:GmExitLantern()
  local LanternAbility = _SP.ModuleManager:GetSubModule("LanternAbility")
  if nil == LanternAbility then
    _SP.Logger.LogError("GMSystem:GmExitLantern LanternAbility not found")
    return
  end
  LanternAbility:TryExitLantern(false)
end

function GMSystem:GmLoadHandHold()
  _SP.ModuleManager.CurrentModule.SubModules.RoleManager.SubSystems.CharacterOperatorSystem.RoleManager:RequestExtraPSMLoad("SM_HandHold")
end

function GMSystem:GmLoadInteractCover()
  _SP.ModuleManager.CurrentModule.SubModules.RoleManager.SubSystems.CharacterOperatorSystem.RoleManager:RequestExtraPSMLoad("Interact_Cover")
end

function GMSystem:GmEnterHandHold()
  local RoleManager = _SP.ModuleManager.CurrentModule.SubModules.RoleManager.SubSystems.CharacterOperatorSystem.RoleManager
  local PlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if not RoleManager or not PlotActorManager then
    return
  end
  if RoleManager:WasExtraPSMLoadCompleted("SM_HandHold") == false then
    return
  end
  local Handles = PlotActorManager:UTF_GetAllPlotHandle():ToTable()
  if nil ~= Handles[1] then
    RoleManager:TryRequestHandHold("SM_HandHold", tonumber(Handles[1]))
  else
    RoleManager:ActivateExtraPSM("SM_HandHold")
  end
end

function GMSystem:GmExitHandHold()
  _SP.ModuleManager.CurrentModule.SubModules.RoleManager.SubSystems.CharacterOperatorSystem.RoleManager:TryExitHandHold()
end

function GMSystem:GmLoadCoupleWalk()
  _SP.ModuleManager.CurrentModule.SubModules.RoleManager.SubSystems.CharacterOperatorSystem.RoleManager:RequestExtraPSMLoad("SM_CoupleWalk")
end

function GMSystem:GmEnterCoupleWalk()
  local RoleManager = _SP.ModuleManager.CurrentModule.SubModules.RoleManager.SubSystems.CharacterOperatorSystem.RoleManager
  local PlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if not RoleManager or not PlotActorManager then
    return
  end
  if RoleManager:WasExtraPSMLoadCompleted("SM_CoupleWalk") == false then
    return
  end
  local Handles = PlotActorManager:UTF_GetAllPlotHandle():ToTable()
  if nil ~= Handles[1] then
    RoleManager:TryRequestCoupleWalk(tonumber(Handles[1]))
  else
    RoleManager:ActivateExtraPSM("SM_CoupleWalk")
  end
end

function GMSystem:GmExitCoupleWalk()
  _SP.ModuleManager.CurrentModule.SubModules.RoleManager.SubSystems.CharacterOperatorSystem.RoleManager:TryExitCoupleWalk()
end

function GMSystem:TryEnterTestVehicle(Param1)
  local VehiclesManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPVehiclesManager.StaticClass())
  if VehiclesManager then
    local VehicleType = 0
    if "" == Param1[1] or nil == Param1[1] then
      VehicleType = 0
    else
      VehicleType = tonumber(Param1[1])
    end
    VehiclesManager:K2_TryEnterTestVehicle(VehicleType)
  end
end

function GMSystem:TryExitTestVehicle()
  local VehiclesManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPVehiclesManager.StaticClass())
  if VehiclesManager then
    VehiclesManager:K2_TryExitTestVehicle()
  end
end

function GMSystem:DebugAchievementPrintGroup(Param1)
  local AchievementSystem = _SP.ModuleManager.CurrentModule.SubModules.Achievement.SubSystems.Achievement
  
  local function LogGroup(ID)
    local GroupInfo = AchievementSystem:GetGroupInfo(tonumber(Param1[1]))
    if not GroupInfo then
      return
    end
    _SP.Logger.LogFormat("AchievementInfo: ID=%q, Progress:%q/%q, FinishTime=%q, bRewardGet=%q", GroupInfo.ID, GroupInfo.Progress, GroupInfo.Total, GroupInfo.FinishTime, GroupInfo.bRewardGet)
    for _, v in pairs(GroupInfo.AchievementList or {}) do
      self:DebugAchievementPrintAchievement({v})
    end
  end
  
  if AchievementSystem then
    if "" == Param1[1] or nil == Param1[1] then
      for _, v in pairs(AchievementSystem.DataStore.AchievementGroupInfo or {}) do
        LogGroup(v)
      end
    else
      LogGroup(tonumber(Param1[1]))
    end
  end
end

function GMSystem:DebugAchievementPrintCategory(Param1)
  local AchievementSystem = _SP.ModuleManager.CurrentModule.SubModules.Achievement.SubSystems.Achievement
  
  local function LogCatagory(ID)
    local CatagoryInfo = AchievementSystem:GetCategoryInfo(tonumber(Param1[1]))
    if not CatagoryInfo then
      return
    end
    _SP.Logger.LogFormat("AchievementInfo: ID=%q, Progress:%q/%q, FinishTime=%q, bRewardGet=%q", CatagoryInfo.ID, CatagoryInfo.Progress, CatagoryInfo.Total)
    for _, v in pairs(CatagoryInfo.AchievementGroupList or {}) do
      self:DebugAchievementPrintGroup({v})
    end
  end
  
  if AchievementSystem then
    if "" == Param1[1] or nil == Param1[1] then
      for _, v in pairs(AchievementSystem.DataStore.AchievementCategoryInfo or {}) do
        LogCatagory(v)
      end
    else
      LogCatagory(tonumber(Param1[1]))
    end
  end
end

function GMSystem:DebugAchievementPrintSum(Param1)
  local AchievementSystem = _SP.ModuleManager.CurrentModule.SubModules.Achievement.SubSystems.Achievement
  if AchievementSystem then
    local Total, High, Middle, Low = AchievementSystem:GetAchievementSum()
    _SP.Logger.LogFormat("Total:%q, Low:%q, Middle:%q, High:%q", Total, High, Middle, Low)
    local ClaimableGroup, ClaimableAchievement = AchievementSystem:GetAllClaimableAchievement()
    local Str = ""
    for _, v in pairs(ClaimableGroup) do
      Str = Str .. v .. ","
    end
    _SP.Logger.LogFormat("AchievementGroup Finished, not Claimd:%q", Str)
    Str = ""
    for _, v in pairs(ClaimableAchievement) do
      Str = Str .. v .. ","
    end
    _SP.Logger.LogFormat("Achievement Finished, not Claimd:%q", Str)
  end
end

function GMSystem:DebugReqAchievementReward(Param1)
  local AchievementSystem = _SP.ModuleManager.CurrentModule.SubModules.Achievement.SubSystems.Achievement
  if AchievementSystem then
    local GroupList, AchievementList = AchievementSystem:GetAllClaimableAchievement()
    AchievementSystem:ReqClaimAchievement(GroupList, AchievementList)
  end
end

function GMSystem:DebugRefreshNewbieData(Param1)
  local NewbieSystem = _SP.ModuleManager.CurrentModule.SubModules.Newbie.SubSystems.Newbie
  if NewbieSystem then
    NewbieSystem:InitNewbieNetwork()
  end
end

function GMSystem:DebugNewbiePrintNewbie(Param1)
  local NewbieSystem = _SP.ModuleManager.CurrentModule.SubModules.Newbie.SubSystems.Newbie
  if NewbieSystem then
    if "" == Param1[1] or nil == Param1[1] then
      local NewbieTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_NewbieTable)
      for _, v in pairs(NewbieTable or {}) do
        NewbieSystem:DebugPrintNewbieInfo(v.ID)
      end
    else
      NewbieSystem:DebugPrintNewbieInfo(tonumber(Param1[1]))
    end
  end
end

function GMSystem:DebugNewbieReqNewbieReward(Param1)
  local NewbieSystem = _SP.ModuleManager.CurrentModule.SubModules.Newbie.SubSystems.Newbie
  if NewbieSystem then
    NewbieSystem:RequestClaimNewbieEventReward(tonumber(Param1[1]))
  end
end

function GMSystem:DebugNewbiePrintNewbieStage(Param1)
  local NewbieSystem = _SP.ModuleManager.CurrentModule.SubModules.Newbie.SubSystems.Newbie
  if NewbieSystem then
    if "" == Param1[1] or nil == Param1[1] then
      local NewbieStageTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_NewbieStageTable)
      for _, v in pairs(NewbieStageTable or {}) do
        NewbieSystem:DebugPrintNewbieStage(v.ID)
      end
    else
      NewbieSystem:DebugPrintNewbieStage(tonumber(Param1[1]))
    end
  end
end

function GMSystem:DebugNewbieReqNewbieStageReward(Param1)
  local NewbieSystem = _SP.ModuleManager.CurrentModule.SubModules.Newbie.SubSystems.Newbie
  if NewbieSystem then
    NewbieSystem:RequestClaimNewbieStageReward(tonumber(Param1[1]))
  end
end

function GMSystem:OpenAnnouncePreviewPanel()
  local GMSubModule = _SP.ModuleManager.CurrentModule.SubModules.GMSubModule
  if GMSubModule then
    GMSubModule:OpenPreviewUI("UMG_Preview")
    GMSubModule:CloseGMView()
  end
end

function GMSystem:OpenAnnouncePanel()
  local AnnouncementSubModule = _SP.ModuleManager.CurrentModule.SubModules.Announcement
  if AnnouncementSubModule then
    AnnouncementSubModule:OpenAnnouncePanel()
  end
  local GMSubmodule = _SP.ModuleManager.CurrentModule.SubModules.GMSubModule
  if GMSubmodule then
    GMSubmodule:CloseGMView()
  end
end

function GMSystem:AddMail(Param1)
  local params = {}
  for _, value in pairs(Param1) do
    if not _SP.SPUtil.IsNullOrEmpty(value) then
      params[#params + 1] = value
    end
  end
  local cmd = "GMSendTemplateMail"
  local req = {cmd = cmd, params = params}
  _SP.Logger.LogFormat("GMSystem:AddMail cmd = %q", cmd)
end

function GMSystem:OpenMail()
  _SP.SystemFunctionController:SwitchMutexGroup("MailUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Normal", {}, false)
  local GMSubmodule = _SP.ModuleManager.CurrentModule.SubModules.GMSubModule
  if GMSubmodule then
    GMSubmodule:CloseGMView()
  end
end

function GMSystem:OpenFeatureInfoPreviewPanel()
  local GMSubModule = _SP.ModuleManager.CurrentModule.SubModules.GMSubModule
  if GMSubModule then
    GMSubModule:OpenPreviewUI("UMG_Preview_FeatureInfo")
    GMSubModule:CloseGMView()
  end
end

function GMSystem:OpenMultiLanguageTest()
  local GMSubmodule = _SP.ModuleManager.CurrentModule.SubModules.GMSubModule
  if GMSubmodule then
    GMSubmodule:OpenMultiLanguageTest()
    GMSubmodule:CloseGMView()
  end
end

function GMSystem:CloseMultiLanguageTest()
  local GMSubmodule = _SP.ModuleManager.CurrentModule.SubModules.GMSubModule
  if GMSubmodule then
    GMSubmodule:CloseMultiLanguageTest()
    GMSubmodule:CloseGMView()
  end
end

function GMSystem:ChangeUnReadFont()
  return _SP.UIManager:EnableMartianTextMode()
end

function GMSystem:DisableMartianTextMode()
  return _SP.UIManager:DisableMartianTextMode()
end

function GMSystem:SwitchAudioPak_Debug(Param1)
  local Langue = Param1[1] and tonumber(Param1[1]) or nil
  local bIsDownloaded = _SP.MultiLanguageManager:IsAudioPakDownloaded(Langue)
  local downloadSize = _SP.MultiLanguageManager:GetAudioPakDownloadSize(Langue)
  local canDown = _SP.MultiLanguageManager:CanDownloadAudioPak(Langue)
  if bIsDownloaded then
    _SP.MultiLanguageManager:SwitchAudioPak(Langue)
  end
end

function GMSystem:DownLoadAudioPak_Debug(Param1)
  local Langue = Param1[1] and tonumber(Param1[1]) or nil
  _SP.MultiLanguageManager:DownLoadAudioPak(Langue)
end

function GMSystem:DumpAudioPakList_Debug()
  _SP.Logger.Log("[AudioPakDump] CurrentVoiceType: " .. tostring(_SP.MultiLanguageManager:GetCurrentVoiceType()))
  local list = _SP.MultiLanguageManager:GetInstalledAudioPakList()
  _SP.Logger.Log("[AudioPakDump] InstalledList count: " .. tostring(#list))
  for _, info in ipairs(list) do
    _SP.Logger.Log(string.format("[AudioPakDump] Installed VoiceType=%s SizeBytes=%s InUse=%s", tostring(info.VoiceType), tostring(info.SizeBytes), tostring(info.InUse)))
  end
end

function GMSystem:DumpAudioPakEnv_Debug()
  local versionExt = UE.UVersionUpdateExt.Get()
  local paksCount = 0
  for _ in pairs(_SP.VersionUpdateManager.PaksInfo or {}) do
    paksCount = paksCount + 1
  end
  local tagCount = 0
  for _ in pairs(_SP.VersionUpdateManager.MultiLanguage.TagMap or {}) do
    tagCount = tagCount + 1
  end
  _SP.Logger.Log(string.format("[AudioPakDump] Env IsHotUpdate=%s Platform=%s PaksInfo=%d TagMap=%d", tostring(_SP.VersionUpdateManager.IsHotUpdate), tostring(_SP.GEnv.Platform), paksCount, tagCount))
  local audioDirs = {}
  for _, pakInfo in pairs(_SP.VersionUpdateManager.PaksInfo or {}) do
    local tagInfo = pakInfo.languageTag and _SP.VersionUpdateManager.MultiLanguage.TagMap[pakInfo.languageTag] or nil
    if tagInfo and tagInfo.type == "Audio" and pakInfo.localPath then
      audioDirs[string.match(pakInfo.localPath, "^(.*)/[^/]*$") or pakInfo.localPath] = true
    end
  end
  for dir in pairs(audioDirs) do
    local diskFiles = versionExt:FindFilesRecursive(dir, "*.*")
    _SP.Logger.Log("[AudioPakDump] Dir " .. dir .. " FilesOnDisk: " .. tostring(diskFiles:Length()))
    for i = 1, diskFiles:Length() do
      _SP.Logger.Log("[AudioPakDump] Disk " .. tostring(diskFiles[i]))
    end
  end
  local states = _SP.VersionUpdateManager:CollectAudioPakStates()
  for shortName, state in pairs(states) do
    _SP.Logger.Log(string.format("[AudioPakDump] State %s Installed=%s DiskSize=%s", shortName, tostring(state.Installed), tostring(state.DiskSize)))
  end
  for _, pakInfo in pairs(_SP.VersionUpdateManager.PaksInfo or {}) do
    local tagInfo = pakInfo.languageTag and _SP.VersionUpdateManager.MultiLanguage.TagMap[pakInfo.languageTag] or nil
    if tagInfo and tagInfo.type == "Audio" then
      _SP.Logger.Log(string.format("[AudioPakDump] File tag=%s isValid=%s isMounted=%s diskSize=%s path=%s", tostring(pakInfo.languageTag), tostring(pakInfo.isValid), tostring(pakInfo.isMounted), tostring(versionExt:GetFileSize(pakInfo.localPath)), tostring(pakInfo.localPath)))
    end
  end
end

function GMSystem:UninstallAudioPak_Debug(Param1)
  local VoiceType = Param1[1] and tonumber(Param1[1]) or nil
  if not VoiceType then
    _SP.Logger.LogError("[AudioPakDump] UninstallAudioPak_Debug need VoiceType 1-4")
    return
  end
  local success, errCode = _SP.MultiLanguageManager:UninstallAudioPak(VoiceType)
  _SP.Logger.Log(string.format("[AudioPakDump] Uninstall VoiceType=%s success=%s errCode=%s", tostring(VoiceType), tostring(success), tostring(errCode)))
end

function GMSystem:OpenBookDecryptionPanel(param1)
  if "" == param1[1] then
    return
  end
  local BookDecryptionSubModule = _SP.ModuleManager.CurrentModule.SubModules.BookDecryption
  if not BookDecryptionSubModule then
    _SP.ModuleManager:StartSwitchSubModuleGroup({
      "BookDecryption"
    }, {"CommonUI"}, true, tonumber(param1[1]))
  end
end

function GMSystem:SetCompDebug_Animator(Param1)
  local Name = Param1[1] and tostring(Param1[1]) or nil
  local bEnable = Param1[2] and tonumber(Param1[2]) > 0 or false
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil ~= RoleManager then
    RoleManager:SetComponentDebugEnable("Animator", Name, bEnable)
  end
end

function GMSystem:SetCompDebug_FootPlacement(Param1)
  local Name = Param1[1] and tostring(Param1[1]) or nil
  local bEnable = Param1[2] and tonumber(Param1[2]) > 0 or false
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil ~= RoleManager then
    RoleManager:SetComponentDebugEnable("FootPlacement", Name, bEnable)
  end
end

function GMSystem:SetCompDebug_FootstepResponse(Param1)
  local Name = Param1[1] and tostring(Param1[1]) or nil
  local bEnable = Param1[2] and tonumber(Param1[2]) > 0 or false
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil ~= RoleManager then
    RoleManager:SetComponentDebugEnable("FootstepResponse", Name, bEnable)
  end
end

function GMSystem:SetCompDebug_PostureMonitor(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  if CurrentValue then
    UE.USilverUtility.SetDebuggerInt32("SP.PostureMonitor.DebugEnable", 0)
  else
    UE.USilverUtility.SetDebuggerInt32("SP.PostureMonitor.DebugEnable", 1)
  end
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil ~= RoleManager then
    RoleManager:SetComponentDebugEnable("PostureMonitor", Name, bEnable)
  end
end

function GMSystem:SetCompDebug_PostureCtrl(Param1)
  local Name = Param1[1] and tostring(Param1[1]) or nil
  local bEnable = Param1[2] and tonumber(Param1[2]) > 0 or false
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil ~= RoleManager then
    RoleManager:SetComponentDebugEnable("PostureCtrl", Name, bEnable)
  end
end

function GMSystem:SetDebugEnableFootIk(Param1)
  local Name = Param1[1] and tostring(Param1[1]) or nil
  local bEnable = Param1[2] and tonumber(Param1[2]) > 0 or false
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil ~= RoleManager then
    RoleManager:SetDebugEnableFootIk(Name, bEnable)
  end
end

function GMSystem:SetDebugEnableHandIk(Param1)
  local Name = Param1[1] and tostring(Param1[1]) or nil
  local bEnable = Param1[2] and tonumber(Param1[2]) > 0 or false
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil ~= RoleManager then
    RoleManager:SetDebugEnableHandIk(Name, bEnable)
  end
end

function GMSystem:SetDebugEnableFootIkDraw(Param1)
  local Name = Param1[1] and tostring(Param1[1]) or nil
  local bEnable = Param1[2] and tonumber(Param1[2]) > 0 or false
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil ~= RoleManager then
    RoleManager:SetDebugEnableFootIkDraw(Name, bEnable)
  end
end

function GMSystem:SetDebugEnableHandIkDraw(Param1)
  local Name = Param1[1] and tostring(Param1[1]) or nil
  local bEnable = Param1[2] and tonumber(Param1[2]) > 0 or false
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil ~= RoleManager then
    RoleManager:SetDebugEnableHandIkDraw(Name, bEnable)
  end
end

function GMSystem:SetDebugIdleSpecialAction(Param1)
  local Name = Param1[1] and tostring(Param1[1]) or nil
  local Index = Param1[2] and tonumber(Param1[2]) or -1
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil ~= RoleManager then
    RoleManager:SetDebugIdleSpecialAction(Name, Index)
  end
end

function GMSystem:StopDebugIdleSpecialAction(Param1)
  local Name = Param1[1] and tostring(Param1[1]) or nil
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil ~= RoleManager then
    RoleManager:SetDebugIdleSpecialAction(Name, -1)
  end
end

function GMSystem:ToggleMapCtrlClick(Param1)
  local MapModule = _SP.ModuleManager.CurrentModule.SubModules.MapSubModule
  if not MapModule then
    _SP.Logger.LogError("GMSystem:ToggleMapCtrlClick MapModule is nil")
    return
  end
  MapModule.bDebugCtrlClick = true
  MapModule.Delegate_DebugCtrlClick:Broadcast()
  _SP.Logger.LogFormat("GMSystem:ToggleMapCtrlClick BigMapSubModule.bDebugCtrlClick = %q", MapModule.bDebugCtrlClick)
end

function GMSystem:ToggleHLODTest(Param1)
  local WorldRegion = _SP.ModuleManager.CurrentModule:GetSubModule("WorldRegionModule")
  if not WorldRegion then
    return
  end
  local TransmitSystem = WorldRegion:GetSubModuleSystem("TransmitSystem")
  if TransmitSystem then
    TransmitSystem:DebugHLODTest()
  end
end

function GMSystem:DebugSetPlayerPosition(Param1, Param2)
  local XPos = 0
  local YPos = 0
  if Param1 then
    XPos = tonumber(Param1[1] or 0)
    YPos = tonumber(Param1[2] or 0)
  end
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManager then
    _SP.Logger.LogWarn(string.format("GMSystem:DebugSetPlayerPosition RoleManager is nil"))
    return
  end
  local CurrentCharacter = RoleManager:Ca_GetCurrentCharacter()
  if nil == CurrentCharacter then
    _SP.Logger.LogWarn(string.format("GMSystem:DebugSetPlayerPosition CurrentCharacter is nil"))
    return
  end
  local PlayerLocation = CurrentCharacter:K2_GetActorLocation()
  local SweepResult = UE.FHitResult()
  CurrentCharacter:K2_SetActorLocation(UE.FVector(XPos, YPos, PlayerLocation.Z), false, SweepResult, false)
end

function GMSystem:DebugReleasePlayerSkill(Param1, Param2)
  local SkillID = 0
  if Param1 then
    SkillID = tonumber(Param1[1] or 0)
  end
  local bOutputSkillInfo = false
  if self.SkillProfile_EnableOutputSkillInfo ~= nil then
    bOutputSkillInfo = self.SkillProfile_EnableOutputSkillInfo > 0
  end
  local NPCDebugSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPNPCDebugSystem.StaticClass())
  if nil == NPCDebugSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:DebugReleasePlayerSkill NPCDebugSystem is nil"))
    return
  end
  NPCDebugSystem:DebugReleaseSkillForCurrentCharacter(SkillID, bOutputSkillInfo)
end

function GMSystem:DebugResetAndReleasePlayerSkill(Param1)
  self:ResetCameraRotation()
  self:DebugSetPlayerPosition({0, 0})
  self:DebugReleasePlayerSkill(Param1, nil)
end

function GMSystem:DebugResetAndReleaseMonsterSkill(Param1)
  self:ResetCameraRotation()
  self:DebugSetPlayerPosition({0, 0})
  self:ResetMonsterPosition({""})
  self:DebugReleaseMonsterSkill(Param1)
end

function GMSystem:DebugReleaseMonsterSkill(Param1)
  if "" == Param1[1] then
    _SP.Logger.LogError(string.format("Please input params."))
    return
  end
  local CommandInfo = UE.FSPCommandInfo()
  local CommandParam = CommandInfo.CommandParam
  if self.SkillProfile_EnableOutputSkillInfo ~= nil then
    CommandParam.bOutputSkillInfo = self.SkillProfile_EnableOutputSkillInfo > 0
  end
  CommandParam.SkillID = tonumber(Param1[1])
  CommandInfo.CommandType = UE.ENPCDebugCommand.ReleaseSkillBySkillID
  CommandInfo.CommandParam = CommandParam
  _SP.ModuleManager.CurrentModule.SubModules.AITrainingSubModule.SubSystems.AITrainingSystem:HandlePlayerInput(CommandInfo)
end

function GMSystem:DebugOutputSkillInfo(Param1, Param2)
  if Param1 then
    self.SkillProfile_EnableOutputSkillInfo = tonumber(Param1[1] or 0)
  end
end

function GMSystem:DebugChangePlayerByIdx(Param1)
  self:CharacterTeam_ChangeToIdx1(Param1)
  if self.CharacterTeamRestoreFightStatePending then
    self.CharacterTeamRestoreFightStateForceChangeIndex = 1
  else
    self:CharacterTeam_ForceChangeToIdx({"1"})
  end
end

function GMSystem:DebugChangeMonsterByID(Param1)
  self:RecycleMonster({""})
  self:SpawnMonster(Param1)
end

function GMSystem:OnMaxPalyingSFXNumChanged(value)
  _SP.AudioUtil.MaxPalyingSFXNum = value
  _SP.AudioUtil:ShowDebug()
  UE.USPAudioSystem.SetMaxPalyingSFXNum_CPP(_SP.GetWorld(), value)
end

function GMSystem:OnAudioTickIntervalChanged(value)
  _SP.AudioUtil.AudioTickInterval = value
  _SP.AudioUtil:ShowDebug()
  if _SP.AudioUtil.OnAudioScaleLevelChangedDelegate then
    _SP.AudioUtil.OnAudioScaleLevelChangedDelegate:Broadcast()
  end
end

function GMSystem:Chaos_DOSetChaosEnable(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  CurrentValue = not CurrentValue
  local Module = _SP.ModuleManager.CurrentModule.SubModules.DestructableObjectModule
  if Module then
    Module:SetChaosEnable(CurrentValue)
  end
end

function GMSystem:Chaos_ATSetChaosEnable(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  CurrentValue = not CurrentValue
  local Module = _SP.ModuleManager.CurrentModule.SubModules.AsyncTraceModule
  if Module then
    Module:SetChaosEnable(CurrentValue)
  end
end

function GMSystem:Chaos_COSetChaosEnable(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  CurrentValue = not CurrentValue
  local Module = _SP.ModuleManager.CurrentModule.SubModules.ChaosObject
  if Module then
    Module:SetChaosEnable(CurrentValue)
  end
end

function GMSystem:Chaos_ForceEnterBattle(Param1, Param2)
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManager then
    _SP.Logger.LogWarn(string.format("GMSystem:CharacterTeleport RoleManager is nil"))
    return
  end
  RoleManager:SetCharacterInFightOverrideFlag(true, true)
end

function GMSystem:Chaos_ForceQuitBattle(Param1, Param2)
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManager then
    _SP.Logger.LogWarn(string.format("GMSystem:CharacterTeleport RoleManager is nil"))
    return
  end
  RoleManager:ResetCharacterInFightOverrideFlag()
end

function GMSystem:DebugHuntQueryBoardList(Param1, Param2)
  local HuntSubModule = _SP.ModuleManager.CurrentModule.SubModules.MonsterHunt
  if HuntSubModule then
    HuntSubModule.SubSystems.GMCommands:GM_Hunt_QueryBoard(Param1)
  end
end

function GMSystem:DebugAcceptHuntTarget(Param1, Param2)
  local HuntSubModule = _SP.ModuleManager.CurrentModule.SubModules.MonsterHunt
  if HuntSubModule then
    HuntSubModule.SubSystems.GMCommands:GM_Hunt_Accept(Param1)
  end
end

function GMSystem:DebugActivateHuntTarget(Param1, Param2)
  local HuntSubModule = _SP.ModuleManager.CurrentModule.SubModules.MonsterHunt
  if HuntSubModule then
    HuntSubModule.SubSystems.GMCommands:GM_Hunt_Activate(Param1)
  end
end

function GMSystem:DebugUnlockHuntTargetStage(Param1, Param2)
  local HuntSubModule = _SP.ModuleManager.CurrentModule.SubModules.MonsterHunt
  if HuntSubModule then
    HuntSubModule.SubSystems.GMCommands:GM_Hunt_UnlockStage(Param1)
  end
end

function GMSystem:DebugPrintHuntTargetInfo(Param1, Param2)
  local HuntSubModule = _SP.ModuleManager.CurrentModule.SubModules.MonsterHunt
  if HuntSubModule then
    HuntSubModule.SubSystems.GMCommands:GM_Hunt_PrintCurrentHunt(Param1)
  end
end

function GMSystem:DebugPrintHuntBoardInfo(Param1, Param2)
  local HuntSubModule = _SP.ModuleManager.CurrentModule.SubModules.MonsterHunt
  if HuntSubModule then
    HuntSubModule.SubSystems.GMCommands:GM_Hunt_PrintCurrentBoard(Param1)
  end
end

function GMSystem:_CallSkinBlindBoxGM(FuncName, Param1)
  local SkinBlindBoxSubModule = _SP.ModuleManager.CurrentModule.SubModules.SkinBlindBox
  if not SkinBlindBoxSubModule then
    _SP.Logger.LogWarn("[SkinBlindBox GM] SubModule SkinBlindBox not found in current module")
    return
  end
  local GMCommands = SkinBlindBoxSubModule.SubSystems.GMCommands
  GMCommands[FuncName](GMCommands, Param1 or {})
end

function GMSystem:DebugSkinBlindBoxDump(Param1, Param2)
  self:_CallSkinBlindBoxGM("GM_SkinBlindBox_Dump", Param1)
end

function GMSystem:DebugSkinBlindBoxDumpShow(Param1, Param2)
  self:_CallSkinBlindBoxGM("GM_SkinBlindBox_DumpShow", Param1)
end

function GMSystem:DebugSkinBlindBoxRequestData(Param1, Param2)
  self:_CallSkinBlindBoxGM("GM_SkinBlindBox_RequestData", Param1)
end

function GMSystem:DebugSkinBlindBoxRequestDraw(Param1, Param2)
  self:_CallSkinBlindBoxGM("GM_SkinBlindBox_RequestDraw", Param1)
end

function GMSystem:DebugSkinBlindBoxDropInfo(Param1, Param2)
  self:_CallSkinBlindBoxGM("GM_SkinBlindBox_DropInfo", Param1)
end

function GMSystem:DebugSkinBlindBoxCheckCoin(Param1, Param2)
  self:_CallSkinBlindBoxGM("GM_SkinBlindBox_CheckCoin", Param1)
end

function GMSystem:DebugSkinBlindBoxRequestCoinExchange(Param1, Param2)
  self:_CallSkinBlindBoxGM("GM_SkinBlindBox_RequestCoinExchange", Param1)
end

function GMSystem:DebugSkinBlindBoxShowCoinExchangePopup(Param1, Param2)
  self:_CallSkinBlindBoxGM("GM_SkinBlindBox_ShowCoinExchangePopup", Param1)
end

function GMSystem:DebugSkinBlindBoxShowUI(Param1, Param2)
  self:_CallSkinBlindBoxGM("GM_SkinBlindBox_ShowUI", Param1)
end

function GMSystem:DebugSkinBlindBoxListenDelegates(Param1, Param2)
  self:_CallSkinBlindBoxGM("GM_SkinBlindBox_ListenDelegates", Param1)
end

function GMSystem:DebugSkinBlindBoxSetSkipAnimation(Param1, Param2)
  self:_CallSkinBlindBoxGM("GM_SkinBlindBox_SetSkipAnimation", Param1)
end

function GMSystem:DebugSkinBlindBoxHelp(Param1, Param2)
  self:_CallSkinBlindBoxGM("GM_SkinBlindBox_Help", Param1)
end

function GMSystem:DebugOpenWantedPosterMainUI(Param1, Param2)
  _SP.SystemFunctionController:SwitchMutexGroup("WantedPosterEnterUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "WantedPosterEnterUI", {}, false)
end

function GMSystem:DebugSetWantedPosterTeam(Param1, Param2)
  if not Param1[1] or "" == Param1[1] then
    return
  else
    self:CharacterTeam_GetWantedPosterTeam(Param1)
    local TeamIndex = "1"
    if Param2[1] and "" ~= Param2[1] then
      TeamIndex = Param2[1]
    end
    Param1[2] = TeamIndex
    self:CharacterTeam_SetWantedPosterTeam(Param1)
    _SP.Logger.LogFormat("GMSystem:DebugSetWantedPosterTeam Set WantedPosterID:%q with TeamIndex:%q", Param1[1], Param1[2])
  end
end

function GMSystem:DebugEnterWantedPoster(Param1, Param2)
  if not Param1[1] or "" == Param1[1] then
    return
  else
    local WantedPosterEnterModule = _SP.ModuleManager.CurrentModule.SubModules.WantedPosterEnter
    if WantedPosterEnterModule then
      WantedPosterEnterModule:RequestEnterWP(tonumber(Param1[1]))
    end
  end
end

function GMSystem:DebugPrintWantedPosterSnapshot(Param1, Param2)
  local WantedPosterEnterModule = _SP.ModuleManager.CurrentModule.SubModules.WantedPosterEnter
  if WantedPosterEnterModule then
    WantedPosterEnterModule.SubSystems.WantedPosterEnter:DebugPrintWantedPosterSnapshot()
  end
end

function GMSystem:DebugWantedPosterOutsideSettlement(Param1, Param2)
  local WantedPosterEnterModule = _SP.ModuleManager.CurrentModule.SubModules.WantedPosterEnter
  if WantedPosterEnterModule then
    WantedPosterEnterModule:RequestOutsideWPSettlement()
  end
end

function GMSystem:WantedPosterTalentNodeAct(Param1, Param2)
  local WP_Talent = _SP.ModuleManager.CurrentModule.SubModules.WantedPosterTalent
  if WP_Talent then
    WP_Talent:ReqActiveTalentNode(tonumber(Param1[1]))
  end
end

function GMSystem:WantedPosterTalentReset(Param1, Param2)
  local WP_Talent = _SP.ModuleManager.CurrentModule.SubModules.WantedPosterTalent
  if WP_Talent then
    WP_Talent:ReqResetTalent(tonumber(Param1[1]))
  end
end

function GMSystem:WantedPosterTalentInfo(Param1, Param2)
  local WP_Talent = _SP.ModuleManager.CurrentModule.SubModules.WantedPosterTalent
  if WP_Talent then
    WP_Talent:Debug_PrintTalentInfo(tonumber(Param1[1]))
  end
end

function GMSystem:OpenWantedPosterTalentUI(Param1, Param2)
  local WantedPosterTalentUI = _SP.ModuleManager.CurrentModule.SubModules.WantedPosterTalentUI
  if not WantedPosterTalentUI then
    return
  end
  local ViewModel = WantedPosterTalentUI:GetViewModel()
  if not ViewModel then
    return
  end
  ViewModel:OpenWidget("UMG_WP_TalentTree_Main")
end

function GMSystem:WPSetChooseDrop(Param1, Param2)
  local WantedPosterEnterModule = _SP.ModuleManager.CurrentModule.SubModules.WantedPosterEnter
  if WantedPosterEnterModule then
    local indexArray = _SP.SPUtil.split(Param1[2], "#")
    local indexTbl = {}
    for _, Idx in pairs(indexArray) do
      indexTbl[#indexTbl + 1] = tonumber(Idx)
    end
    WantedPosterEnterModule:RequestChooseDropItem(tonumber(Param1[1]), indexTbl)
  end
end

function GMSystem:DebugExitWantedPosterMap(Param1, Param2)
  local WantedPosterEnterModule = _SP.ModuleManager.CurrentModule.SubModules.WantedPosterEnter
  if WantedPosterEnterModule then
    WantedPosterEnterModule:RequestExitWP()
  end
end

function GMSystem:DebugWPStaminaExchange(Param1, Param2)
  local WantedPosterSettlementModule = _SP.ModuleManager.CurrentModule.SubModules.WantedPosterSettlement
  if WantedPosterSettlementModule then
    WantedPosterSettlementModule:OpenWPStaminaExchangePopup()
  end
end

function GMSystem:Debug_OpenWantedPosterSettlementUI()
  _SP.SystemFunctionController:SwitchDependentGroup("WantedPosterSettlement", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "Debug", true)
end

function GMSystem:Debug_RequestOpenWantedPosterRedeemRewardUI(Param1, Param2)
  local Rate = tonumber(Param1[1] or "1")
  local TransID = tonumber(Param1[2] or "0")
  _SP.SystemFunctionController:SwitchMutexGroup("WantedPosterRedeemRewardUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "WantedPosterRedeemRewardUI", {
    EntryID = 10104,
    RateNum = Rate,
    TransID = TransID
  }, false)
end

function GMSystem:Debug_RequestOpenRedeemRewardUI(Param1)
  local Args = {}
  local StaminaType = _SP.DataManager.DataEnumTypeConfig.StaminaType
  local staminaType = tonumber(Param1 and Param1[1]) or StaminaType.Common
  if staminaType ~= StaminaType.IntelCenter then
    staminaType = StaminaType.Common
  end
  Args.StaminaType = staminaType
  Args.CostStaminaNum = 40
  Args.ExchangeRewardTransID = 1910000250
  Args.RateNum = 2
  Args.RateTransID = 1910000259
  Args.TitleTransID = 1880000115
  Args.DescTransID = 1910000054
  Args.GetTipsTransID = 1910000055
  Args.RewardList = {
    {item_id = 14200001, item_amount = 100},
    {item_id = 14200002, item_amount = 100},
    {item_id = 14200003, item_amount = 100},
    {item_id = 14200004, item_amount = 0},
    {item_id = 14200005, item_amount = 0}
  }
  
  function Args.OnConfirmExchangeDelegate(Rate)
    if Rate and Rate > 1 then
      _SP.Logger.Log("Confirm Redeem Reward with Rate : " .. tostring(Rate))
    else
      _SP.Logger.Log("Confirm Redeem Reward")
    end
  end
  
  function Args.OnCancelExchangeDelegate()
    _SP.Logger.Log("Cancel Redeem Reward")
  end
  
  _SP.SystemFunctionController:SwitchMutexGroup("RedeemRewardUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "RedeemRewardUI", Args, false)
end

function GMSystem:Debug_RequestOpenStreetRestorationPopupUI(Param1, Param2)
  local ImgID = tonumber(Param1[1] or "1") or 11131501
  _SP.SystemFunctionController:SwitchFloatingGroup("StreetRestorationPopup", "StreetRestorationPopup", {ImgID = ImgID}, false)
end

function GMSystem:Debug_RequestCloseStreetRestorationPopupUI()
  local StreetRestorationPopupModule = _SP.ModuleManager.CurrentModule:GetSubModule("StreetRestorationPopup")
  if StreetRestorationPopupModule then
    StreetRestorationPopupModule:ExitStreetRestorationPopupUISystem()
  end
end

function GMSystem:Debug_RequestCloseWantedPosterRedeemRewardUI(Param1, Param2)
  local WantedPosterRedeemRewardModule = _SP.ModuleManager.CurrentModule:GetSubModule("WantedPosterRedeemReward")
  local WantedPosterRedeemRewardSystem = WantedPosterRedeemRewardModule.SubSystems.WantedPosterRedeemReward
  WantedPosterRedeemRewardSystem:TryExitSystem()
  WantedPosterRedeemRewardModule:SetWantedPosterRedeemRewardPopupUIShow(false)
end

function GMSystem:Debug_RequestOpenViewBuildUI(Param1, Param2)
  _SP.SystemFunctionController:SwitchMutexGroup("WantedPoster_ViewBuildEntry", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenViewBuild", {Page = 1}, false)
end

function GMSystem:Debug_RequestCloseViewBuildUI(Param1, Param2)
  local WantedPosterViewBuildModule = _SP.ModuleManager.CurrentModule:GetSubModule("WantedPosterViewBuild")
  local ViewBuildEntrySystem = WantedPosterViewBuildModule.SubSystems.ViewBuildEntry
  WantedPosterViewBuildModule:SetBlessingUIShow(false)
  ViewBuildEntrySystem:TryExitSystem()
end

function GMSystem:OpenFullScreenNoticeWantedPosterStart()
  _SP.SystemFunctionController:SwitchDependentGroup("WantedPosterFullScreenNotice", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "Normal", {FullScreenNoticeType = 1}, false)
end

function GMSystem:OpenWantedPosterRewardTip(Param1)
  local RewardType = tostring(Param1[1]) or "Bless"
  local DataIDList = {
    tonumber(Param1[2]),
    tonumber(Param1[3]),
    tonumber(Param1[4]),
    tonumber(Param1[5])
  }
  local RewardTipModule = _SP.ModuleManager.CurrentModule:GetSubModule("WantedPosterRewardTip")
  if RewardTipModule then
    RewardTipModule:OpenRewardTipUIByRewardName(RewardType, DataIDList)
  end
  if not RewardTipModule then
    _SP.SystemFunctionController:SwitchDependentGroup("WantedPosterRewardTip", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, tostring(RewardType), {DataIDList = DataIDList}, false)
  end
end

function GMSystem:OpenWantedPosterRandomReward(Param1)
  local RewardType = tostring(Param1[1]) or "Bless"
  local DataIDList = {
    tonumber(Param1[2]),
    tonumber(Param1[3]),
    tonumber(Param1[4]),
    tonumber(Param1[5])
  }
  local InfoList = {
    {RewardID = 1, DataIDList = DataIDList}
  }
  local WantedPosterRandomRewardModule = _SP.ModuleManager.CurrentModule.SubModules.WantedPosterRandomReward
  if WantedPosterRandomRewardModule then
    WantedPosterRandomRewardModule:OpenRandomRewardUIByRewardName(RewardType, 1, DataIDList)
  else
    _SP.SystemFunctionController:SwitchMutexGroup("WantedPosterRandomReward", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, RewardType, {InfoList = InfoList}, false)
  end
end

function GMSystem:Debug_OpenTaskBranchUI()
  _SP.SystemFunctionController:SwitchMutexGroup("WantedPosterTaskBranchUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "Debug", {}, false)
end

function GMSystem:Debug_OpenWantedPosterEntranceUI(Param1)
  _SP.SystemFunctionController:SwitchMutexGroup("WantedPosterEntranceUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "Normal", {
    WantedMode = tonumber(Param1[1]),
    WantedGroup = tonumber(Param1[2])
  }, false)
end

function GMSystem:Debug_OpenHilbertActivatorBagUI(Param1)
  _SP.SystemFunctionController:SwitchMutexGroup("HilbertActivatorBagUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "Normal", {
    BagType = tonumber(Param1[1])
  }, false)
end

function GMSystem:DebugPrintWPCreatureList()
  local WantedPosterCreatureModule = _SP.ModuleManager.CurrentModule.SubModules.WantedPosterCreature
  if WantedPosterCreatureModule then
    local CreatureList = WantedPosterCreatureModule:GetCreatureList()
    if not CreatureList or next(CreatureList) == nil then
      _SP.Logger.Log("GMSystem:DebugPrintWPCreatureList, no creature in bag")
      return
    else
      for _, v in pairs(CreatureList) do
        _SP.Logger.LogFormat("GMSystem:DebugPrintWPCreatureList, CreatureUniqID:%q, CreatureID:%q", v.CreatureUniqID, v.CreatureID)
      end
    end
  end
end

function GMSystem:OpenWantedPosterDetailDesc(Param1)
  local DescType = tostring(Param1[1]) or "Bless"
  if "Bond" == DescType then
    _SP.SystemFunctionController:SwitchDependentGroup("WantedPosterDetailDesc", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, DescType, {
      tonumber(Param1[2]),
      tonumber(Param1[3])
    }, false)
  else
    _SP.SystemFunctionController:SwitchDependentGroup("WantedPosterDetailDesc", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, DescType, {
      tonumber(Param1[2])
    }, false)
  end
end

function GMSystem:UIManager_SetEnableDebug(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  local bEnable = not CurrentValue
  _SP.UIManager.bEnableUIDebug = bEnable
  local CppUIManager = _SP.UIManager and _SP.UIManager.UIManager
  local AnimationPlayer = CppUIManager and CppUIManager.AnimationPlayer
  if nil ~= AnimationPlayer and nil ~= AnimationPlayer.SetEnableDebug then
    AnimationPlayer:SetEnableDebug(bEnable)
  end
end

function GMSystem:UIManager_SetViewModelEnableLog(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  local bEnableLog = not CurrentValue
  _SP.UIManager.bEnableViewModelLog = bEnableLog
  for _, ViewModelInfo in pairs(_SP.UIManager.UILoader.ViewModelInfoMap) do
    if ViewModelInfo.ViewModel then
      ViewModelInfo.ViewModel:SetCPPEnableLog(bEnableLog)
    end
  end
end

function GMSystem:UIManager_SetButtonClickPathDebug(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  local bEnable = not CurrentValue
  UE.USPUIFunctionLibrary.SetButtonClickPathDebugEnabled(bEnable)
end

function GMSystem:UIAutoTest_StartRecord(Param1, Param2)
  local Recorder = require("Global/GlobalSystem/AutomationSystem/Tool/UIAutoTestRecorder/UIAutoTestRecorder")
  local systemName = Param1 and Param1[1]
  local jumpId = Param1 and Param1[2]
  local ok, message = Recorder.Start(tostring(systemName or ""), jumpId)
  if ok then
    _SP.Logger.LogFormat("[GM][UIAutoTest] %s", tostring(message))
  else
    _SP.Logger.LogWarn("[GM][UIAutoTest] \229\188\128\229\167\139\229\189\149\229\136\182\229\164\177\232\180\165: %s", tostring(message))
  end
end

function GMSystem:UIAutoTest_StopRecordExport(Param1, Param2)
  local Recorder = require("Global/GlobalSystem/AutomationSystem/Tool/UIAutoTestRecorder/UIAutoTestRecorder")
  local ok, message = Recorder.StopAndExport()
  if ok then
    _SP.Logger.LogFormat("[GM][UIAutoTest] %s", tostring(message))
  else
    _SP.Logger.LogWarn("[GM][UIAutoTest] \229\175\188\229\135\186\229\164\177\232\180\165: %s", tostring(message))
  end
end

function GMSystem:UIAutoTest_CancelRecord(Param1, Param2)
  local Recorder = require("Global/GlobalSystem/AutomationSystem/Tool/UIAutoTestRecorder/UIAutoTestRecorder")
  local ok, message = Recorder.Cancel()
  if ok then
    _SP.Logger.LogFormat("[GM][UIAutoTest] %s", tostring(message))
  else
    _SP.Logger.LogWarn("[GM][UIAutoTest] \229\143\150\230\182\136\229\164\177\232\180\165: %s", tostring(message))
  end
end

function GMSystem:UIManager_SetDisableRichTextPlayLine(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  local bEnable = CurrentValue
  _SP.UIManager.bEnableRichTextPlayLine = bEnable
end

function GMSystem:UIManager_SetEnableDebugSceneWidget(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  _SP.UIManager.UIManager.SceneWidgetManager:SetEnableDrawDebug(not CurrentValue)
end

function GMSystem:UIManager_SetEnableSceneWidgetLog(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  _SP.UIManager.UIManager.SceneWidgetManager:SetEnableLog(not CurrentValue)
end

function GMSystem:UIManager_SetFontDebugHUD(Param1, Param2)
  local cmdInfo = Param2 and Param2.cmdInfo
  local Text = cmdInfo and cmdInfo.Text
  if type(Text) ~= "string" or "" == Text then
    _SP.Logger.LogWarn("GMSystem:UIManager_SetFontDebugHUD missing menu entry text")
    return
  end
  local bEnable = self.gmDebugConfig and self.gmDebugConfig[Text]
  if nil == bEnable then
    bEnable = not Param2 or Param2.CheckBoxSaveValue ~= true
  end
  local World = _SP.GetWorld()
  if true == bEnable then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(World, "SP.Font.Debug 1")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(World, "SP.Font.DebugHUD 1")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(World, "SP.Font.DebugHUD 0")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(World, "SP.Font.Debug 0")
  end
end

function GMSystem:UIManager_FontDebugHUDAction(Param1, Param2, DefaultParams)
  local Action = DefaultParams and DefaultParams[1]
  local AllowedActions = {
    next = true,
    prev = true,
    status = true,
    dump = true
  }
  if type(Action) ~= "string" or not AllowedActions[Action] then
    _SP.Logger.LogWarn("GMSystem:UIManager_FontDebugHUDAction invalid action")
    return
  end
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.Font.DebugHUD " .. Action)
end

function GMSystem:SetEnableUINavigation(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  UE.UUWidgetExtensionHelper.SetEnableDebug(not CurrentValue)
end

function GMSystem:UINavigationTest_ModifyMoney(Param1, Param2)
  local MoneyType = tonumber(Param1[1])
  local MoneyNum = tonumber(Param1[2])
  if _SP.NetWork.ModifyMoney == nil then
    return
  end
  _SP.NetWork:ModifyMoney(MoneyType, MoneyNum)
end

function GMSystem:UINavigationTest_OpenShopUI(Param1, Param2)
  local ShopID = tonumber(Param1[1])
  local FakeDataModule = _SP.ModuleManager.CurrentModule.SubModules.FakeDataManager
  if not FakeDataModule then
    return
  end
  FakeDataModule:BuildShopFakeData(ShopID)
end

function GMSystem:GM_CDKeyExchange(Param1)
  local Code = Param1 and Param1[1]
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local CDKeyModule = CurrentModule and CurrentModule:GetSubModule("CDKey")
  if nil == CDKeyModule then
    _SP.Logger.LogError("[CDKey] GMSystem:GM_CDKeyExchange CDKey submodule not found in current main module")
    return
  end
  _SP.Logger.LogFormat("[CDKey] GMSystem:GM_CDKeyExchange code=%s", tostring(Code))
  CDKeyModule:ReqCDKeyExchange(Code)
end

function GMSystem:GM_UIAction_OpenCombatTutorialUI(Param1)
  _SP.SystemFunctionController:SwitchMutexGroup("BattleTutorialInfoUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "GM", {}, false)
end

local function GetUINavigationTestFakeSystem(SystemName)
  local current_module = _SP.ModuleManager.CurrentModule
  local fake_network = current_module and current_module.SubModules and current_module.SubModules.FakeNetWork
  return fake_network and fake_network:GetSubModuleSystem(SystemName) or nil
end

local function GetCurrentSubModule(SubModuleName)
  local current_module = _SP.ModuleManager.CurrentModule
  return current_module and current_module.SubModules and current_module.SubModules[SubModuleName] or nil
end

function GMSystem:UINavigationTest_VehicleHorse_BuildData()
  local system = GetUINavigationTestFakeSystem("VehicleData")
  if nil ~= system then
    system:BuildFakeData()
  end
  local vehicle_module = GetCurrentSubModule("Vehicle")
  if nil ~= vehicle_module then
    vehicle_module:Request_VehicleData()
  end
end

function GMSystem:UINavigationTest_VehicleHorse_Data()
  local vehicle_module = GetCurrentSubModule("Vehicle")
  if nil ~= vehicle_module then
    vehicle_module:Request_VehicleData()
  end
end

function GMSystem:UINavigationTest_VehicleHorse_PrintData()
  local VehicleSnapshot = {}
  local vehicle_module = GetCurrentSubModule("Vehicle")
  if nil ~= vehicle_module then
    VehicleSnapshot.bDataReady = vehicle_module:IsVehicleDataReady()
    VehicleSnapshot.Equipped = vehicle_module:GetEquippedVehicle()
    VehicleSnapshot.OwnedSkinList = vehicle_module:GetOwnedVehicleList()
    VehicleSnapshot.AllSkinList = vehicle_module:GetAllVehicleList()
    VehicleSnapshot.ServerData = vehicle_module:GetVehicleDataSnapshot()
  end
  if nil == next(VehicleSnapshot) then
    _SP.Logger.LogWarn("UINavigationTest \233\169\172\229\140\185\229\189\147\229\137\141\230\149\176\230\141\174: Vehicle \230\168\161\229\157\151\228\184\141\229\143\175\231\148\168")
    return
  end
  _SP.Logger.Log(string.format("UINavigationTest \233\169\172\229\140\185\229\189\147\229\137\141\230\149\176\230\141\174: %s", _SP.SPUtil.print_r_dump(VehicleSnapshot)))
end

function GMSystem:UINavigationTest_VehicleHorse_Change(Param1)
  local vehicle_module = GetCurrentSubModule("Vehicle")
  if nil == vehicle_module then
    return
  end
  local uid = tonumber(Param1[1])
  if nil == uid or uid <= 0 then
    local owned = vehicle_module:GetOwnedVehicleList() or {}
    uid = owned[1] and owned[1].uid or nil
  end
  local skin_id = tonumber(Param1[2])
  if nil == skin_id or skin_id <= 0 then
    skin_id = nil
  end
  if nil ~= uid then
    vehicle_module:Request_ChangeVehicle(uid, skin_id)
  end
end

function GMSystem:UINavigationTest_VehicleHorse_AddSkin(Param1)
  local system = GetUINavigationTestFakeSystem("VehicleData")
  if nil == system or type(system.NotifyAddedVehicleSkin) ~= "function" then
    return
  end
  local uid = tonumber(Param1 and Param1[1]) or 0
  if uid <= 0 then
    local vehicle_module = GetCurrentSubModule("Vehicle")
    local owned = nil ~= vehicle_module and vehicle_module:GetOwnedVehicleList() or nil
    uid = owned and owned[1] and owned[1].uid or 0
  end
  local skin_id = tonumber(Param1 and Param1[2]) or 0
  if skin_id <= 0 then
    skin_id = nil
  end
  system:NotifyAddedVehicleSkin(uid > 0 and uid or nil, skin_id)
end

function GMSystem:UINavigationTest_HorseSkill_BuildData()
  local system = GetUINavigationTestFakeSystem("WorldSkillTree")
  if nil ~= system then
    system:BuildHorseMountSkillFakeData()
  end
  local world_skill_tree_module = GetCurrentSubModule("WorldSkillTree")
  if nil ~= world_skill_tree_module then
    world_skill_tree_module:Request_WorldSkillTreeData()
  end
end

function GMSystem:UINavigationTest_HorseSkill_Data()
  local world_skill_tree_module = GetCurrentSubModule("WorldSkillTree")
  if nil ~= world_skill_tree_module then
    world_skill_tree_module:Request_WorldSkillTreeData()
  end
end

function GMSystem:UINavigationTest_HorseSkill_PrintData()
  local world_skill_tree_module = GetCurrentSubModule("WorldSkillTree")
  if nil == world_skill_tree_module then
    _SP.Logger.LogWarn("UINavigationTest \233\169\172\230\156\175\229\189\147\229\137\141\230\149\176\230\141\174: WorldSkillTree \230\168\161\229\157\151\228\184\141\229\143\175\231\148\168")
    return
  end
  local TreeSnapshot = {}
  for type_name, tree_type in pairs(_SP.DataManager.DataEnumTypeConfig.WorldSkillTreeType) do
    TreeSnapshot[type_name] = world_skill_tree_module:GetTreeInfo(tree_type)
  end
  _SP.Logger.Log(string.format("UINavigationTest \233\169\172\230\156\175\229\189\147\229\137\141\230\149\176\230\141\174: %s", _SP.SPUtil.print_r_dump(TreeSnapshot)))
end

function GMSystem:UINavigationTest_HorseSkill_Upgrade(Param1)
  local world_skill_tree_module = GetCurrentSubModule("WorldSkillTree")
  local node_id = tonumber(Param1[1])
  local tree_type = tonumber(Param1[2])
  if nil == world_skill_tree_module then
    return
  end
  node_id = node_id or 0
  if nil == tree_type then
    return
  end
  world_skill_tree_module:Request_WorldSkillTreeUpgradeNode(node_id, tree_type)
end

function GMSystem:UINavigationTest_HorseSkill_Reset()
  local system = GetUINavigationTestFakeSystem("WorldSkillTree")
  if nil ~= system then
    system:ResetHorseMountSkillFakeData()
  end
  local world_skill_tree_module = GetCurrentSubModule("WorldSkillTree")
  if nil ~= world_skill_tree_module then
    world_skill_tree_module:Request_WorldSkillTreeData()
  end
end

function GMSystem:UINavigationTest_HorseSkill_ApplySnapshot()
  local vehicle_module = GetCurrentSubModule("Vehicle")
  if nil == vehicle_module then
    return
  end
  local bSucceeded = vehicle_module:RebuildHorseMountSkillSnapshot()
  _SP.Logger.Log(string.format("UINavigationTest \229\186\148\231\148\168\233\170\145\230\156\175\229\191\171\231\133\167: %s", tostring(bSucceeded)))
end

function GMSystem:GM_HorseSkill_Temporary98(Param1, Param2)
  local VehicleModule = GetCurrentSubModule("Vehicle")
  local Config = VehicleModule.SubModuleConfig.HorseSkillTemporaryGM
  local Values = Param2 and Param2.CheckBoxSaveValue == true and {} or Config.Values98
  VehicleModule:SetHorseMountSkillExternalValues(Config.Owner98, Values)
end

function GMSystem:GM_HorseSkill_Temporary99(Param1, Param2)
  local VehicleModule = GetCurrentSubModule("Vehicle")
  local Config = VehicleModule.SubModuleConfig.HorseSkillTemporaryGM
  local Values = Param2 and Param2.CheckBoxSaveValue == true and {} or Config.Values99
  VehicleModule:SetHorseMountSkillExternalValues(Config.Owner99, Values)
end

function GMSystem:GM_HorseSkill_Temporary100(Param1, Param2)
  local VehicleModule = GetCurrentSubModule("Vehicle")
  local Config = VehicleModule.SubModuleConfig.HorseSkillTemporaryGM
  local Values = Param2 and Param2.CheckBoxSaveValue == true and {} or Config.Values100
  VehicleModule:SetHorseMountSkillExternalValues(Config.Owner100, Values)
end

function GMSystem:Vehicle_PrintAttribute(Param1, Param2)
  local role_manager_module = GetCurrentSubModule("RoleManager")
  if nil == role_manager_module then
    _SP.Logger.LogError("RoleManager not found !")
    return
  end
  local attr_name = Param1[1]
  local attr_enum = UE.EVehicleAttrType[attr_name]
  if nil == attr_enum or attr_enum < 1 then
    _SP.Logger.LogWarn("Invalid vehicle attribute name [%s]", tostring(attr_name))
    return 0
  end
  _SP.Logger.LogFormat("%s = %s", attr_name, tostring(role_manager_module:GetVehicleAttrValue(attr_name)))
end

function GMSystem:Vehicle_PrintBuffs(Param1, Param2)
  local vehicle_module = GetCurrentSubModule("Vehicle")
  if nil == vehicle_module then
    _SP.Logger.LogError("Vechile module not found !")
    return
  end
  local buff_system = vehicle_module:GetSubModuleSystem("VehicleBuff")
  if nil == buff_system then
    _SP.Logger.LogError("Vechile buff system not found !")
    return
  end
  _SP.Logger.LogFormat("BuffID = {%s}", table.concat(buff_system:GetApplyingBuffIDList(), ", "))
end

function GMSystem:Vehicle_ApplyBuff(Param1, Param2)
  local vehicle_module = GetCurrentSubModule("Vehicle")
  if nil == vehicle_module then
    _SP.Logger.LogError("Vechile module not found !")
    return
  end
  local buff_system = vehicle_module:GetSubModuleSystem("VehicleBuff")
  if nil == buff_system then
    _SP.Logger.LogError("Vechile buff system not found !")
    return
  end
  local buff_id = tonumber(Param1[1])
  if nil == buff_id then
    _SP.Logger.LogWarn("Param 1 should be P_OutsideBuffTable.ID !")
    return
  end
  buff_system:ApplyBuff(buff_id)
end

function GMSystem:Vehicle_CancelBuff(Param1, Param2)
  local vehicle_module = GetCurrentSubModule("Vehicle")
  if nil == vehicle_module then
    _SP.Logger.LogError("Vechile module not found !")
    return
  end
  local buff_system = vehicle_module:GetSubModuleSystem("VehicleBuff")
  if nil == buff_system then
    _SP.Logger.LogError("Vechile buff system not found !")
    return
  end
  local buff_id = tonumber(Param1[1])
  if nil == buff_id then
    _SP.Logger.LogWarn("Param 1 should be P_OutsideBuffTable.ID !")
    return
  end
  buff_system:CancelBuff(buff_id)
end

function GMSystem:Vehicle_ClearBuffs(Param1, Param2)
  local vehicle_module = GetCurrentSubModule("Vehicle")
  if nil == vehicle_module then
    _SP.Logger.LogError("Vechile module not found !")
    return
  end
  local buff_system = vehicle_module:GetSubModuleSystem("VehicleBuff")
  if nil == buff_system then
    _SP.Logger.LogError("Vechile buff system not found !")
    return
  end
  buff_system:ClearBuff()
end

function GMSystem:UINavigationTest_AddItem(Param1)
  local itemID = tonumber(Param1[1])
  local itemNum = tonumber(Param1[2])
  local FakeDataModule = _SP.ModuleManager.CurrentModule.SubModules.FakeDataManager
  if not FakeDataModule then
    return
  end
  FakeDataModule:BuildItemFakeData(itemID, itemNum)
end

function GMSystem:UINavigationTest_AddTask(Param1)
  local TaskID = tonumber(Param1[1])
  local TargetStepID = tonumber(Param1[2])
  local FakeDataModule = _SP.ModuleManager.CurrentModule.SubModules.FakeDataManager
  if not FakeDataModule or nil == TaskID then
    return
  end
  FakeDataModule:GetFakeTaskNet():FakeResponse_Task_List(TaskID, TargetStepID)
end

function GMSystem:UINavigationTest_PushTaskStepTo(Param1)
  local TaskID = tonumber(Param1[1])
  local TargetStepID = tonumber(Param1[2])
  local FakeDataModule = _SP.ModuleManager.CurrentModule.SubModules.FakeDataManager
  if not FakeDataModule or nil == TaskID then
    return
  end
  FakeDataModule:GetFakeTaskNet():FakeResponse_Task_ProgressUpdate(TaskID, TargetStepID)
end

function GMSystem:UINavigationTest_PushTaskStepOne(Param1)
  local TaskID = tonumber(Param1[1])
  local FakeDataModule = _SP.ModuleManager.CurrentModule.SubModules.FakeDataManager
  if not FakeDataModule or nil == TaskID then
    return
  end
  FakeDataModule:GetFakeTaskNet():FakeResponse_Task_ProgressUpdateByOne(TaskID)
end

function GMSystem:UINavigationTest_StartAchievementCheck(Param1)
  local FakeDataModule = _SP.ModuleManager.CurrentModule.SubModules.FakeDataManager
  if not FakeDataModule then
    return
  end
  FakeDataModule:GetFakeTaskNet():StartAchievementCheck()
end

function GMSystem:UINavigationTest_ShowDieWidget()
  local FakeDataModule = _SP.ModuleManager.CurrentModule.SubModules.FakeDataManager
  if not FakeDataModule then
    return
  end
  FakeDataModule:OpenDieWidget()
end

function GMSystem:TestShowCommonDialogWidget_Hover()
  if _SP.UIManager.CommonDialogUI_Hover ~= nil and _SP.UIManager.CommonDialogUI_Hover:IsVisible() then
    _SP.UIManager:HideCommonDialogWidget_Hover()
  end
  _SP.UIManager:ShowCommonDialogWidget_Hover({
    title = "Hover Dialog Test",
    content = "CommonDialogUI_Hover",
    confirmCallBack = function()
      _SP.Logger.Log("GMSystem:TestShowCommonDialogWidget_Hover confirm")
    end,
    cancelCallBack = function()
      _SP.Logger.Log("GMSystem:TestShowCommonDialogWidget_Hover cancel")
    end,
    closeCallBack = function()
      _SP.Logger.Log("GMSystem:TestShowCommonDialogWidget_Hover close")
    end
  })
end

function GMSystem:UINavigationTest_ShowDungeonSettlementWidget(Param1)
  local bSucceeded = 1 == tonumber(Param1[1])
  local FakeDataModule = _SP.ModuleManager.CurrentModule.SubModules.FakeDataManager
  if not FakeDataModule then
    return
  end
  FakeDataModule:OpenDungeonSettlementWidget(bSucceeded)
end

function GMSystem:UINavigationTest_OpenStore(Param1, Param2)
  local storeId = tonumber(Param1[1])
  local subStoreId = tonumber(Param1[2])
  local payResult = tonumber(Param1[3]) or 1
  local payErrorCode = tonumber(Param1[4]) or 0
  local FakeDataModule = _SP.ModuleManager.CurrentModule.SubModules.FakeDataManager
  if not FakeDataModule then
    return
  end
  FakeDataModule:BuildStoreFakeData(storeId, subStoreId, payResult, payErrorCode)
end

function GMSystem:UINavigationTest_OpenProfilePreview(Param1, Param2)
  local LocalPlayerUID = tonumber(Param1 and Param1[1]) or _SP.NetWork:GetPlayerUID()
  _SP.SystemFunctionController:SwitchGroupByUserOperation("ProfileUI", {PlayerUID = LocalPlayerUID})
end

function GMSystem:UINavigationTest_OpenDetectiveGuide(Param1, Param2)
  local FakeDataModule = _SP.ModuleManager.CurrentModule.SubModules.FakeDataManager
  if not FakeDataModule then
    return
  end
  FakeDataModule:OpenDetectiveGuide()
end

function GMSystem:UINavigationTest_WantedPosterRevivePopup(Param1, Param2)
  local FakeDataModule = _SP.ModuleManager.CurrentModule.SubModules.FakeDataManager
  if not FakeDataModule then
    return
  end
  FakeDataModule:WantedPosterRevivePopup()
end

function GMSystem:UINavigationTest_WantedPosterShop(Param1, Param2)
  local ShopID = tonumber(Param1[1])
  local FakeDataModule = _SP.ModuleManager.CurrentModule.SubModules.FakeDataManager
  if not FakeDataModule then
    return
  end
  FakeDataModule:WantedPosterShop(ShopID)
end

function GMSystem:UINavigationTest_WantedPosterSettlement(Param1, Param2)
  local FakeDataModule = _SP.ModuleManager.CurrentModule.SubModules.FakeDataManager
  if not FakeDataModule then
    return
  end
  FakeDataModule:WantedPosterSettlement()
end

function GMSystem:UINavigationTest_WantedPosterCreatureObtain(Param1, Param2)
  local FakeDataModule = _SP.ModuleManager.CurrentModule.SubModules.FakeDataManager
  if not FakeDataModule then
    return
  end
  FakeDataModule:WantedPosterCreatureObtain()
end

function GMSystem:UINavigationTest_WantedPosterCreatureChoose(Param1, Param2)
  local FakeDataModule = _SP.ModuleManager.CurrentModule.SubModules.FakeDataManager
  if not FakeDataModule then
    return
  end
  FakeDataModule:WantedPosterCreatureChoose()
end

function GMSystem:UINavigationTest_OpenBag(Param1, Param2)
  local FakeDataModule = _SP.ModuleManager.CurrentModule.SubModules.FakeDataManager
  if not FakeDataModule then
    return
  end
  FakeDataModule:OpenBag()
end

function GMSystem:UINavigationTest_OpenNewRoleUI(Param1, Param2)
  local FakeDataModule = _SP.ModuleManager.CurrentModule.SubModules.FakeDataManager
  if not FakeDataModule then
    return
  end
  FakeDataModule:OpenNewRoleUI()
end

function GMSystem:UINavigationTest_WorldLevelTest(Param1, Param2)
  local FakeDataModule = _SP.ModuleManager.CurrentModule.SubModules.FakeDataManager
  if not FakeDataModule then
    return
  end
  FakeDataModule:FakeWorldLevelChange()
end

function GMSystem:UINavigationTest_SetCompendiumState(Param1)
  local CompendiumID = tonumber(Param1[1])
  local State = tonumber(Param1[2])
  local FakeDataModule = _SP.ModuleManager.CurrentModule.SubModules.FakeDataManager
  if not FakeDataModule then
    return
  end
  FakeDataModule:SetCompendiumState(CompendiumID, State)
end

function GMSystem:GetGemChainTestFakeDataModule()
  local CurrentModule = _SP.ModuleManager.CurrentModule
  local FakeDataModule = CurrentModule and CurrentModule.SubModules.FakeDataManager or nil
  if not FakeDataModule then
    _SP.Logger.LogWarn("GMSystem:GetGemChainTestFakeDataModule requires MainModule_UINavigationTest")
    return nil
  end
  return FakeDataModule
end

function GMSystem:ParseGemChainTestSourceGemID(ParamList)
  local SourceGemIDText = type(ParamList) == "table" and ParamList[1] or nil
  if nil == SourceGemIDText or "" == SourceGemIDText then
    return nil, true
  end
  local SourceGemIDNumber = tonumber(SourceGemIDText)
  local SourceGemID = SourceGemIDNumber and math.tointeger(SourceGemIDNumber) or nil
  if not SourceGemID or SourceGemID <= 0 then
    _SP.Logger.LogWarn("GMSystem:ParseGemChainTestSourceGemID invalid SourceGemID=%s", tostring(SourceGemIDText))
    return nil, false
  end
  return SourceGemID, true
end

function GMSystem:UINavigationTest_GemChainViewData(ParamList)
  local SourceGemID, bValid = self:ParseGemChainTestSourceGemID(ParamList)
  local FakeDataModule = bValid and self:GetGemChainTestFakeDataModule() or nil
  if FakeDataModule then
    FakeDataModule:RunGemChainViewDataTest(SourceGemID)
  end
end

function GMSystem:UINavigationTest_GemChainBriefData(ParamList)
  local SourceGemID, bValid = self:ParseGemChainTestSourceGemID(ParamList)
  local FakeDataModule = bValid and self:GetGemChainTestFakeDataModule() or nil
  if FakeDataModule then
    FakeDataModule:RunGemChainBriefDataTest(SourceGemID)
  end
end

function GMSystem:UINavigationTest_GemChainHasSource(ParamList)
  local SourceGemID, bValid = self:ParseGemChainTestSourceGemID(ParamList)
  local FakeDataModule = bValid and self:GetGemChainTestFakeDataModule() or nil
  if FakeDataModule then
    FakeDataModule:RunGemChainHasSourceTest(SourceGemID)
  end
end

function GMSystem:UINavigationTest_GemChainCompendiumByGem(ParamList)
  local SourceGemID, bValid = self:ParseGemChainTestSourceGemID(ParamList)
  local FakeDataModule = bValid and self:GetGemChainTestFakeDataModule() or nil
  if FakeDataModule then
    FakeDataModule:RunGemChainCompendiumByGemTest(SourceGemID)
  end
end

function GMSystem:UINavigationTest_GemChainGemByCompendium(ParamList)
  local SourceGemID, bValid = self:ParseGemChainTestSourceGemID(ParamList)
  local FakeDataModule = bValid and self:GetGemChainTestFakeDataModule() or nil
  if FakeDataModule then
    FakeDataModule:RunGemChainGemByCompendiumTest(SourceGemID)
  end
end

function GMSystem:UINavigationTest_GemIsNewCompendium(ParamList)
  local SourceGemID, bValid = self:ParseGemChainTestSourceGemID(ParamList)
  local FakeDataModule = bValid and self:GetGemChainTestFakeDataModule() or nil
  if FakeDataModule then
    FakeDataModule:RunGemIsNewCompendiumTest(SourceGemID)
  end
end

function GMSystem:UINavigationTest_GemChainLifecycle(ParamList)
  local SourceGemID, bValid = self:ParseGemChainTestSourceGemID(ParamList)
  local FakeDataModule = bValid and self:GetGemChainTestFakeDataModule() or nil
  if FakeDataModule then
    FakeDataModule:RunGemChainLifecycleTest(SourceGemID)
  end
end

function GMSystem:DebugRequestWantedGemChainFull()
  local CurrentModule = _SP.ModuleManager.CurrentModule
  local GemModule = CurrentModule and CurrentModule.SubModules.WantedPosterGemSystem or nil
  local GemChainSystem = GemModule and GemModule:GetGemChainSystem() or nil
  if not GemChainSystem then
    _SP.Logger.LogWarn("GMSystem:DebugRequestWantedGemChainFull GemChainSystem is unavailable")
    return
  end
  if not GemChainSystem:RequestGemChainIfNeed(true) then
    _SP.Logger.Log("GMSystem:DebugRequestWantedGemChainFull request was not sent")
    return
  end
  _SP.Logger.Log("GMSystem:DebugRequestWantedGemChainFull sent CS_WANTED_GEM_CHAIN_REQ")
end

function GMSystem:ParseWantedGemChainDebugGemID(ParamList)
  local GemIDText = type(ParamList) == "table" and ParamList[1] or nil
  local GemIDNumber = tonumber(GemIDText)
  local GemID = GemIDNumber and math.tointeger(GemIDNumber) or nil
  if not GemID or GemID <= 0 then
    _SP.Logger.Log("GMSystem:ParseWantedGemChainDebugGemID invalid GemID=%s", tostring(GemIDText))
    return nil
  end
  return GemID
end

function GMSystem:GetWantedGemModuleForDebug()
  local CurrentModule = _SP.ModuleManager.CurrentModule
  local GemModule = CurrentModule and CurrentModule.SubModules.WantedPosterGemSystem or nil
  if not GemModule then
    _SP.Logger.Log("GMSystem:GetWantedGemModuleForDebug WantedPosterGemSystem is unavailable")
    return nil
  end
  return GemModule
end

function GMSystem:DebugGetWantedGemChainViewData(ParamList)
  local GemID = self:ParseWantedGemChainDebugGemID(ParamList)
  local GemModule = GemID and self:GetWantedGemModuleForDebug() or nil
  if not GemModule then
    return
  end
  local ViewData = GemModule:GetGemChainViewData(GemID)
  if not ViewData then
    _SP.Logger.Log("GMSystem:DebugGetWantedGemChainViewData result is unavailable GemID=%d", GemID)
    return
  end
  _SP.Logger.Log("GMSystem:DebugGetWantedGemChainViewData GemID=%d LoadState=%s DataVersion=%s EdgeCount=%d", GemID, tostring(ViewData.LoadState), tostring(ViewData.DataVersion), #(ViewData.OrderedEdges or {}))
  _SP.Logger.LogTable("GMSystem:DebugGetWantedGemChainViewData ViewData=", ViewData)
end

function GMSystem:DebugGetWantedGemChainBriefData(ParamList)
  local GemID = self:ParseWantedGemChainDebugGemID(ParamList)
  local GemModule = GemID and self:GetWantedGemModuleForDebug() or nil
  if not GemModule then
    return
  end
  local BriefData = GemModule:GetGemChainBriefData(GemID)
  if not BriefData then
    _SP.Logger.Log("GMSystem:DebugGetWantedGemChainBriefData result is unavailable GemID=%d", GemID)
    return
  end
  _SP.Logger.Log("GMSystem:DebugGetWantedGemChainBriefData GemID=%d LoadState=%s DataVersion=%s bHasMainEdge=%s AdditionalUnlockedCount=%s", GemID, tostring(BriefData.LoadState), tostring(BriefData.DataVersion), tostring(BriefData.MainEdge ~= nil), tostring(BriefData.AdditionalUnlockedCount))
  _SP.Logger.LogTable("GMSystem:DebugGetWantedGemChainBriefData BriefData=", BriefData)
end

function GMSystem:DebugHasWantedGemChainSource(ParamList)
  local GemID = self:ParseWantedGemChainDebugGemID(ParamList)
  local GemModule = GemID and self:GetWantedGemModuleForDebug() or nil
  if not GemModule then
    return
  end
  local bHasSource = GemModule:HasGemChainSource(GemID)
  _SP.Logger.Log("GMSystem:DebugHasWantedGemChainSource GemID=%d bHasSource=%s", GemID, tostring(bHasSource))
end

function GMSystem:GetCompendiumTestFakeDataModule()
  local CurrentModule = _SP.ModuleManager.CurrentModule
  local FakeDataModule = CurrentModule and CurrentModule.SubModules.FakeDataManager or nil
  if not FakeDataModule then
    _SP.Logger.Log("GMSystem:GetCompendiumTestFakeDataModule requires MainModule_UINavigationTest")
    return nil
  end
  return FakeDataModule
end

function GMSystem:UINavigationTest_CompendiumFullAndIncrement()
  local FakeDataModule = self:GetCompendiumTestFakeDataModule()
  if FakeDataModule then
    FakeDataModule:RunCompendiumFullAndIncrementTests()
  end
end

function GMSystem:UINavigationTest_CompendiumAwardViewData()
  local FakeDataModule = self:GetCompendiumTestFakeDataModule()
  if FakeDataModule then
    FakeDataModule:RunCompendiumAwardViewDataTest()
  end
end

function GMSystem:UINavigationTest_CompendiumClaimSingle()
  local FakeDataModule = self:GetCompendiumTestFakeDataModule()
  if FakeDataModule then
    FakeDataModule:RunCompendiumClaimSingleTests()
  end
end

function GMSystem:UINavigationTest_CompendiumClaimAll()
  local FakeDataModule = self:GetCompendiumTestFakeDataModule()
  if FakeDataModule then
    FakeDataModule:RunCompendiumClaimAllTests()
  end
end

function GMSystem:UINavigationTest_CompendiumIndependentSnapshots()
  local FakeDataModule = self:GetCompendiumTestFakeDataModule()
  if FakeDataModule then
    FakeDataModule:RunCompendiumIndependentSnapshotsTest()
  end
end

function GMSystem:UINavigationTest_CompendiumWantedHandlers()
  local FakeDataModule = self:GetCompendiumTestFakeDataModule()
  if FakeDataModule then
    FakeDataModule:RunCompendiumWantedHandlersTest()
  end
end

function GMSystem:UINavigationTest_CompendiumRunAll()
  local FakeDataModule = self:GetCompendiumTestFakeDataModule()
  if FakeDataModule then
    FakeDataModule:RunAllCompendiumDataLayerTests()
  end
end

function GMSystem:UINavigationTest_CompendiumPrintReport()
  local FakeDataModule = self:GetCompendiumTestFakeDataModule()
  if FakeDataModule then
    FakeDataModule:PrintCompendiumTestReport()
  end
end

function GMSystem:GMGoTrackPreCheck(Param1, Param2)
  local GoTrackType = tonumber(Param1 and Param1[1])
  if not GoTrackType then
    _SP.Logger.LogWarn("GMSystem:GMGoTrackPreCheck GoTrackType is nil")
    return false
  end
  local GoTrackModule = _SP.ModuleManager.CurrentModule:GetSubModule("GoTrack")
  if not GoTrackModule then
    _SP.Logger.LogWarn("GMSystem:GMGoTrackPreCheck GoTrackModule is nil")
    return false
  end
  local ExtraParamList = {}
  for ParamIndex = 2, #(Param1 or {}) do
    local ExtraParam = tonumber(Param1[ParamIndex])
    if ExtraParam then
      table.insert(ExtraParamList, ExtraParam)
    end
  end
  local bCanTrack = GoTrackModule:PreCheckCanTrack(GoTrackType, ExtraParamList)
  _SP.Logger.LogWithGFrameNumber("GMSystem:GMGoTrackPreCheck GoTrackType: %s, ExtraParamList: [%s], bCanTrack: %s", tostring(GoTrackType), table.concat(ExtraParamList, ","), tostring(bCanTrack))
  return bCanTrack
end

function GMSystem:GMStartGoTrack(Param1, Param2)
  local GoTrackType = tonumber(Param1 and Param1[1])
  if not GoTrackType then
    _SP.Logger.LogWarn("GMSystem:GMStartGoTrack GoTrackType is nil")
    return
  end
  local GoTrackModule = _SP.ModuleManager.CurrentModule:GetSubModule("GoTrack")
  if not GoTrackModule then
    _SP.Logger.LogWarn("GMSystem:GMStartGoTrack GoTrackModule is nil")
    return
  end
  local ExtraParamList = {}
  for ParamIndex = 2, #(Param1 or {}) do
    local ExtraParam = tonumber(Param1[ParamIndex])
    if ExtraParam then
      table.insert(ExtraParamList, ExtraParam)
    end
  end
  _SP.Logger.LogWithGFrameNumber("GMSystem:GMStartGoTrack GoTrackType: %s, ExtraParamList: [%s]", tostring(GoTrackType), table.concat(ExtraParamList, ","))
  GoTrackModule:StartGoTrack(GoTrackType, ExtraParamList)
end

function GMSystem:GMStopGoTrack(Param1, Param2)
  local GoTrackType = tonumber(Param1 and Param1[1])
  if not GoTrackType then
    _SP.Logger.LogWarn("GMSystem:GMStopGoTrack GoTrackType is nil")
    return
  end
  local GoTrackModule = _SP.ModuleManager.CurrentModule:GetSubModule("GoTrack")
  if not GoTrackModule then
    _SP.Logger.LogWarn("GMSystem:GMStopGoTrack GoTrackModule is nil")
    return
  end
  _SP.Logger.LogWithGFrameNumber("GMSystem:GMStopGoTrack GoTrackType: %s", tostring(GoTrackType))
  GoTrackModule:StopGoTrack(GoTrackType)
end

function GMSystem:GMGoTrackFinishTarget(Param1, Param2)
  local GoTrackType = tonumber(Param1 and Param1[1])
  local MapTagType = tonumber(Param1 and Param1[2])
  local TargetID = tonumber(Param1 and Param1[3])
  if not (GoTrackType and MapTagType) or not TargetID then
    _SP.Logger.LogWarn("GMSystem:GMGoTrackFinishTarget invalid params, GoTrackType: %s, MapTagType: %s, TargetID: %s", tostring(GoTrackType), tostring(MapTagType), tostring(TargetID))
    return
  end
  local GoTrackModule = _SP.ModuleManager.CurrentModule:GetSubModule("GoTrack")
  if not GoTrackModule then
    _SP.Logger.LogWarn("GMSystem:GMGoTrackFinishTarget GoTrackModule is nil")
    return
  end
  local GoTrackSystem = GoTrackModule:GetSubModuleSystem("GoTrack")
  local GoTrackHandle = GoTrackSystem and GoTrackSystem.GoTrackHandleMap[GoTrackType]
  if not GoTrackHandle then
    _SP.Logger.LogWarn("GMSystem:GMGoTrackFinishTarget GoTrackHandle is nil, GoTrackType: %s", tostring(GoTrackType))
    return
  end
  _SP.Logger.LogWithGFrameNumber("GMSystem:GMGoTrackFinishTarget GoTrackType: %s, MapTagType: %s, TargetID: %s", tostring(GoTrackType), tostring(MapTagType), tostring(TargetID))
  GoTrackHandle:FinishTarget(MapTagType, TargetID)
end

function GMSystem:GMGoTrackSetNavPointTarget(Param1, Param2)
  local GoTrackType = tonumber(Param1 and Param1[1])
  local MapTagType = tonumber(Param1 and Param1[2])
  local TargetID = tonumber(Param1 and Param1[3])
  if not (GoTrackType and MapTagType) or not TargetID then
    _SP.Logger.LogWarn("GMSystem:GMGoTrackSetNavPointTarget invalid params, GoTrackType: %s, MapTagType: %s, TargetID: %s", tostring(GoTrackType), tostring(MapTagType), tostring(TargetID))
    return
  end
  local GoTrackModule = _SP.ModuleManager.CurrentModule:GetSubModule("GoTrack")
  if not GoTrackModule then
    _SP.Logger.LogWarn("GMSystem:GMGoTrackSetNavPointTarget GoTrackModule is nil")
    return
  end
  _SP.Logger.LogWithGFrameNumber("GMSystem:GMGoTrackSetNavPointTarget GoTrackType: %s, MapTagType: %s, TargetID: %s", tostring(GoTrackType), tostring(MapTagType), tostring(TargetID))
  GoTrackModule:SetNavPointForTarget(GoTrackType, MapTagType, TargetID)
end

function GMSystem:GMRemoveNavPointForTarget(Param1, Param2)
  local GoTrackType = tonumber(Param1 and Param1[1])
  local MapTagType = tonumber(Param1 and Param1[2])
  local TargetID = tonumber(Param1 and Param1[3])
  if not (GoTrackType and MapTagType) or not TargetID then
    _SP.Logger.LogWarn("GMSystem:GMRemoveNavPointForTarget invalid params, GoTrackType: %s, MapTagType: %s, TargetID: %s", tostring(GoTrackType), tostring(MapTagType), tostring(TargetID))
    return
  end
  local GoTrackModule = _SP.ModuleManager.CurrentModule:GetSubModule("GoTrack")
  if not GoTrackModule then
    _SP.Logger.LogWarn("GMSystem:GMRemoveNavPointForTarget GoTrackModule is nil")
    return
  end
  _SP.Logger.LogWithGFrameNumber("GMSystem:GMRemoveNavPointForTarget GoTrackType: %s, MapTagType: %s, TargetID: %s", tostring(GoTrackType), tostring(MapTagType), tostring(TargetID))
  GoTrackModule:RemoveNavPointForTarget(GoTrackType, MapTagType, TargetID)
end

function GMSystem:GMBigMapGoTrack(Param1)
  local GoTrackType = tonumber(Param1 and Param1[1])
  local ExtraParamList = {}
  for ParamIndex = 2, #(Param1 or {}) do
    local ExtraParam = tonumber(Param1[ParamIndex])
    if ExtraParam then
      table.insert(ExtraParamList, ExtraParam)
    end
  end
  _SP.SystemFunctionController:SwitchMutexGroup("BigMapPanel", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "GoTrack", {
    IntArgs = {
      GoTrackType,
      table.unpack(ExtraParamList)
    }
  })
end

function GMSystem:GM_IntelMonsterExpose_TryOpenNearestTrack()
  local IntelMonsterExposeModule = _SP.ModuleManager.CurrentModule:GetSubModule("IntelMonsterExpose")
  if not IntelMonsterExposeModule then
    _SP.Logger.LogWarn("GMSystem:GM_IntelMonsterExpose_TryOpenNearestTrack IntelMonsterExpose is nil")
    return
  end
  local bStarted = IntelMonsterExposeModule:TryOpenNearestTrack()
  _SP.Logger.LogWithGFrameNumber("GMSystem:GM_IntelMonsterExpose_TryOpenNearestTrack bStarted: %s", tostring(bStarted))
end

function GMSystem:GM_IntelMonsterExpose_CompleteCurrentSpline()
  local IntelMonsterExposeModule = _SP.ModuleManager.CurrentModule:GetSubModule("IntelMonsterExpose")
  if not IntelMonsterExposeModule then
    _SP.Logger.LogWarn("GMSystem:GM_IntelMonsterExpose_CompleteCurrentSpline IntelMonsterExpose is nil")
    return
  end
  local IntelMonsterExposeSystem = IntelMonsterExposeModule:GetIntelMonsterExposeSystem()
  if not IntelMonsterExposeSystem then
    _SP.Logger.LogWarn("GMSystem:GM_IntelMonsterExpose_CompleteCurrentSpline IntelMonsterExposeSystem is nil")
    return
  end
  local ManualID = IntelMonsterExposeSystem:GetCurrentTrackManualID()
  if not ManualID then
    _SP.Logger.LogWarn("GMSystem:GM_IntelMonsterExpose_CompleteCurrentSpline CurrentTrackManualID is nil")
    return
  end
  local Row = IntelMonsterExposeSystem:GetManualRow(ManualID)
  local Field = IntelMonsterExposeSystem.SubModuleConfig.ManualRowField
  local SplineID = Row and Row[Field.SplineID]
  if not SplineID then
    _SP.Logger.LogWarn("GMSystem:GM_IntelMonsterExpose_CompleteCurrentSpline SplineID is nil, ManualID: %s", tostring(ManualID))
    return
  end
  _SP.Logger.LogWithGFrameNumber("GMSystem:GM_IntelMonsterExpose_CompleteCurrentSpline ManualID: %s, SplineID: %s", tostring(ManualID), tostring(SplineID))
  IntelMonsterExposeSystem:OnSplineExposeMonsterAllKilled(SplineID)
end

function GMSystem:ExecuteUITestsFlow(Param1)
  local UITestsModule = _SP.ModuleManager.CurrentModule:GetSubModule("UITests")
  if UITestsModule then
    UITestsModule:ExecuteFlow(Param1[1])
  end
end

function GMSystem:SetFullScreenMode(Param1)
  _SP.Logger.LogFormat("GMSystem:SetFullScreenMode")
  UE.UGameUserSettings.GetGameUserSettings():SetFullscreenMode(1)
  UE.UGameUserSettings.GetGameUserSettings():ApplyResolutionSettings(false)
end

function GMSystem:SetWindowMode(Param1)
  _SP.Logger.LogFormat("GMSystem:SetWindowMode")
  UE.UGameUserSettings.GetGameUserSettings():SetFullscreenMode(2)
  UE.UGameUserSettings.GetGameUserSettings():ApplyResolutionSettings(false)
end

function GMSystem:SetResolution(Param1)
  local Width = tonumber(Param1[1])
  local Height = tonumber(Param1[2])
  self:GMSetResolutionInternal(Width, Height)
end

function GMSystem:SetResolution2K(Param1)
  local Width = 2560
  local Height = 1440
  self:GMSetResolutionInternal(Width, Height)
end

function GMSystem:SetResolution1080P(Param1)
  local Width = 1920
  local Height = 1080
  self:GMSetResolutionInternal(Width, Height)
end

function GMSystem:SetResolution720P(Param1)
  local Width = 1280
  local Height = 720
  self:GMSetResolutionInternal(Width, Height)
end

function GMSystem:SetResolution1366X768(Param1)
  local Width = 1366
  local Height = 768
  self:GMSetResolutionInternal(Width, Height)
end

function GMSystem:SetResolution1024X768(Param1)
  local Width = 1024
  local Height = 768
  self:GMSetResolutionInternal(Width, Height)
end

function GMSystem:SetResolution860X640(Param1)
  local Width = 860
  local Height = 640
  self:GMSetResolutionInternal(Width, Height)
end

function GMSystem:SetResolution219(Param1)
  local Width = 2560
  local Height = 1080
  self:GMSetResolutionInternal(Width, Height)
end

function GMSystem:GMSetResolutionInternal(Width, Height)
  Width = math.abs(Width)
  Height = math.abs(Height)
  if 0 == Width or 0 == Height then
    _SP.Logger.LogError("GMSystem:GMSetResolutionInternal Width or Height is 0")
    return
  end
  local AspectRatio = Width / Height
  _SP.Logger.LogFormat("GMSystem:GMSetResolutionInternal AspectRatio:%.2f Width:%d Height:%d", AspectRatio, Width, Height)
  UE.UGameUserSettings.GetGameUserSettings():SetFullscreenMode(2)
  UE.UGameUserSettings.GetGameUserSettings():SetScreenResolution(UE.FIntPoint(Width, Height))
  UE.UGameUserSettings.GetGameUserSettings():ApplyResolutionSettings(false)
end

function GMSystem:VisibilitySetDrawPVSData(Param1)
  local VisibilityModule = _SP.ModuleManager.CurrentModule:GetSubModule("VisibilityModule")
  if nil ~= VisibilityModule then
    VisibilityModule:SetDrawPVSData(true)
  end
end

function GMSystem:VisibilitySetUnDrawPVSData(Param1)
  local VisibilityModule = _SP.ModuleManager.CurrentModule:GetSubModule("VisibilityModule")
  if nil ~= VisibilityModule then
    VisibilityModule:SetDrawPVSData(false)
  end
end

function GMSystem:VisibilityShowVoxel(Param1)
  local VisibilityModule = _SP.ModuleManager.CurrentModule:GetSubModule("VisibilityModule")
  if nil ~= VisibilityModule then
    VisibilityModule:DrawNearestVoxel()
  end
end

function GMSystem:VisibilitySetCheckType(Param1)
  local VisibilityModule = _SP.ModuleManager.CurrentModule:GetSubModule("VisibilityModule")
  if nil ~= VisibilityModule then
    VisibilityModule:SetCheckType(tonumber(Param1[1]))
  end
end

function GMSystem:VisibilitySetCheckStep(Param1)
  local VisibilityModule = _SP.ModuleManager.CurrentModule:GetSubModule("VisibilityModule")
  if nil ~= VisibilityModule then
    VisibilityModule:SetCheckStep(tonumber(Param1[1]))
  end
end

function GMSystem:VisibilityOpenStaticPVS(Param1, ExtraParam)
  local SPLEVisibilityManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPLEVisibilityManager.StaticClass())
  if nil == SPLEVisibilityManager then
    return
  end
  SPLEVisibilityManager:SetShieldPVS(false)
end

function GMSystem:VisibilityCloseStaticPVS(Param1, ExtraParam)
  local SPLEVisibilityManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPLEVisibilityManager.StaticClass())
  if nil == SPLEVisibilityManager then
    return
  end
  SPLEVisibilityManager:SetShieldPVS(true)
end

function GMSystem:VisibilityOpenDynamicVoxel(Param1, ExtraParam)
  local SPLEVisibilityManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPLEVisibilityManager.StaticClass())
  if nil == SPLEVisibilityManager then
    return
  end
  SPLEVisibilityManager:SetShieldVoxel(false)
end

function GMSystem:VisibilityCloseDynamicVoxel(Param1, ExtraParam)
  local SPLEVisibilityManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPLEVisibilityManager.StaticClass())
  if nil == SPLEVisibilityManager then
    return
  end
  local IsClose = ExtraParam.CheckBoxSaveValue
  SPLEVisibilityManager:SetShieldVoxel(true)
end

function GMSystem:GM_RequestOpenGemLinkUI(Param1, Param2)
  _SP.SystemFunctionController:SwitchFloatingGroup("GemLinkUI", "GemLinkUI", {
    GemID = "" ~= Param1[1] and Param1[1] or 101
  }, false)
end

function GMSystem:Debug_RequestOpenActivityUI(Param1, Param2)
  _SP.SystemFunctionController:SwitchMutexGroup("ActivityMainEntry", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic)
end

function GMSystem:Debug_RequestCloseActivityUI(Param1, Param2)
  local ActivityMainModule = _SP.ModuleManager.CurrentModule:GetSubModule("Activity")
  local ActivityMainSystem = ActivityMainModule.SubSystems.Activity_Main
  ActivityMainSystem:TryExitAllSystem()
end

function GMSystem:Debug_RequestOpenNextDayCharacterUI(Param1, Param2)
  _SP.SystemFunctionController:SwitchMutexGroup("NextDayCharacter", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "NextDayCharacter", {}, false)
end

function GMSystem:Debug_RequestOpenWPBPUI(Param1, Param2)
  _SP.SystemFunctionController:SwitchMutexGroup("WantedPosterBattlePassUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "WPEntry", {}, false)
  local GMSubmodule = _SP.ModuleManager.CurrentModule.SubModules.GMSubModule
  if GMSubmodule then
    GMSubmodule:CloseGMView()
  end
end

function GMSystem:StoryPausePuzzle()
  local StorySubModule = _SP.ModuleManager.CurrentModule:GetSubModule("Story")
  local StorySystem = StorySubModule and StorySubModule:GetSubModuleSystem("StorySystem")
  if StorySystem then
    StorySystem:PauseCurrentPuzzle()
  end
end

function GMSystem:StoryResumePuzzle()
  local StorySubModule = _SP.ModuleManager.CurrentModule:GetSubModule("Story")
  local StorySystem = StorySubModule and StorySubModule:GetSubModuleSystem("StorySystem")
  if StorySystem then
    StorySystem:ResumeCurrentPuzzle()
  end
end

function GMSystem:Debug_Story_GenerateMonster(Param)
  local ClusterID = tonumber(Param[1])
  if nil == ClusterID then
    _SP.Logger.LogWarn(string.format("g_GMSystem:Debug_Story_GenerateMonster, please input ClusterID"))
    return
  end
  local NPCMonsterModule = _SP.ModuleManager.CurrentModule:GetSubModule("NPCMonster")
  if nil ~= NPCMonsterModule then
    NPCMonsterModule:Debug_AddDungeonCluster(ClusterID)
  end
end

function GMSystem:Debug_Story_GetClosestAsssassinatableNPCID()
  local StealthTakedownModule = _SP.ModuleManager:GetSubModule("StealthTakedown")
  if nil ~= StealthTakedownModule then
    StealthTakedownModule:Debug_GetClosestAssassinatableNPCID()
  else
    _SP.Logger.LogWarn(string.format("g_GMSystem:Debug_Story_GetClosestAsssassinatableNPCID, StealthTakedown is nil"))
  end
end

function GMSystem:Debug_Story_StartTrack()
  local TrackableGameplayModule = _SP.ModuleManager:GetSubModule("TrackableGameplay")
  if nil ~= TrackableGameplayModule then
    TrackableGameplayModule:StartTrack()
  else
    _SP.Logger.LogWarn(string.format("g_GMSystem:Debug_Story_GetClosestAsssassinatableNPCID, StealthTakedown is nil"))
  end
end

function GMSystem:ToggleDebug_StoryTrack()
  local TrackableGameplayModule = _SP.ModuleManager:GetSubModule("TrackableGameplay")
  if nil == TrackableGameplayModule then
    _SP.Logger.LogWarn("g_GMSystem:ToggleDebug_StoryTrack, TrackableGameplay is nil")
    return
  end
  TrackableGameplayModule:SetEnableDebug(not TrackableGameplayModule:GetEnableDebug())
end

function GMSystem:ManulySystemStateChange(_, _, Types)
  local SystemStateManager = _SP.ModuleManager.CurrentModule:GetSubModule("SystemStateObserver")
  local SubSystem = SystemStateManager:GetSubModuleSystem("Observer")
  local EnumSourceTable = _SP.DataManager.DataEnumTypeConfig.SystemDisableSource
  local Type = Types[1]
  local NewState = SubSystem.Monitors[Type]:GetState()
  if Type == EnumSourceTable.SpecialMoveAccurate then
    NewState = (NewState + 1) % UE.ECharacterSpecialMoveState.ECharacterSpecialMoveState_MAX
  else
    NewState = not NewState
  end
  _SP.Logger.LogFormat("GMSystem:ManulySystemStateChange Type = %d, NewState = %s", Type, tostring(NewState))
  pcall(SubSystem.Monitors[Type].GM_ChangeState, SubSystem.Monitors[Type], NewState)
end

function GMSystem:ToggleSystemStateChangeTick(_, _, DefaultParams)
  local SystemStateManager = _SP.ModuleManager.CurrentModule:GetSubModule("SystemStateObserver")
  local GMCommandSys = SystemStateManager:GetSubModuleSystem("GMCommand")
  local bStop = DefaultParams[1]
  if bStop then
    GMCommandSys:DisableCoreTick()
  else
    GMCommandSys:EnableCoreTick()
  end
end

function GMSystem:ShowSkillButtonByState(Param1, Param2)
  local SkillUIControl = _SP.ModuleManager.CurrentModule.SubModules.UISkillButton
  if not SkillUIControl then
    _SP.Logger.LogError("GMSystem:ShowSkillButtonByState - SkillUIControl invalid")
    return
  end
  local index2Enum = {
    [1] = "isShowAttack",
    [2] = "isShowStrafe",
    [3] = "isShowUltimate",
    [4] = "isShowSprint",
    [5] = "isShowBlock",
    [6] = "isShowAim"
  }
  local State = {}
  for i, v in pairs(Param1) do
    State[index2Enum[i]] = tonumber(v)
  end
  SkillUIControl:ShowSkillButtonByState(State)
end

function GMSystem:PrintAllMonitorsState(Param1, Param2)
  local SystemStateManager = _SP.ModuleManager.CurrentModule:GetSubModule("SystemStateObserver")
  local SubSystem = SystemStateManager:GetSubModuleSystem("Observer")
  SubSystem:PrintAllMonitorsState()
end

function GMSystem:SetMonitorToastEnabled(Param1, Param2)
  local SystemStateManager = _SP.ModuleManager.CurrentModule:GetSubModule("SystemStateObserver")
  if not SystemStateManager then
    return
  end
  local Source = tonumber(Param1[1])
  if not Source then
    _SP.Logger.LogError("GMSystem:SetMonitorToastEnabled invalid SourceType")
    return
  end
  local bEnable = 0 ~= tonumber(Param1[2])
  SystemStateManager:SetMonitorToastEnabled(Source, bEnable)
  _SP.Logger.LogFormat("GMSystem:SetMonitorToastEnabled Source = %d, bEnable = %s", Source, tostring(bEnable))
end

function GMSystem:PrintMonitorToastState(Param1, Param2)
  local SystemStateManager = _SP.ModuleManager.CurrentModule:GetSubModule("SystemStateObserver")
  if not SystemStateManager then
    return
  end
  local DisableToast = SystemStateManager:GetSubModuleSystem("DisableToast")
  if not DisableToast then
    return
  end
  DisableToast:PrintOperationToastState()
end

function GMSystem:SelectBigWorldPOI(Param1, Param2)
  local InstanceSystemModule = _SP.ModuleManager.CurrentModule:GetSubModule("InstanceSystemModule")
  if InstanceSystemModule then
    _SP.NetWork.TargetMapID = 100001001001
    InstanceSystemModule:UpdateMapID(100001001001)
    local InstanceSystem = InstanceSystemModule.SubSystems.InstanceSystem
    if InstanceSystem then
      InstanceSystem:OnClear()
      InstanceSystemModule:UpdateMapID(100001001001)
      InstanceSystem:OnInitialize()
      InstanceSystem:OnActive()
    end
  end
end

function GMSystem:SelectDungeonPOI(Param1, Param2)
  local InstanceSystemModule = _SP.ModuleManager.CurrentModule:GetSubModule("InstanceSystemModule")
  if InstanceSystemModule then
    _SP.NetWork.TargetMapID = 211001001001
    InstanceSystemModule:UpdateMapID(211001001001)
    local InstanceSystem = InstanceSystemModule.SubSystems.InstanceSystem
    if InstanceSystem then
      InstanceSystem:OnClear()
      InstanceSystemModule:UpdateMapID(211001001001)
      InstanceSystem:OnInitialize()
      InstanceSystem:OnActive()
    end
  end
end

function GMSystem:GetActiveInstarceCount()
  local InstanceSystemModule = _SP.ModuleManager.CurrentModule:GetSubModule("InstanceSystemModule")
  if not InstanceSystemModule or not InstanceSystemModule.SubSystems then
    return 0
  end
  local InstanceSystem = InstanceSystemModule.SubSystems.InstanceSystem
  if not InstanceSystem or not InstanceSystem.GetActiveInstanceCount then
    return 0
  end
  return InstanceSystem:GetActiveInstanceCount()
end

local function ParseGameFunctionalType(Value)
  local DataEnumTypeConfig = _SP.DataManager and _SP.DataManager.DataEnumTypeConfig
  local GameFunctionalType = DataEnumTypeConfig and DataEnumTypeConfig.GameFunctionalType
  if type(GameFunctionalType) ~= "table" then
    return nil
  end
  if type(Value) == "string" and type(GameFunctionalType[Value]) == "number" then
    return GameFunctionalType[Value]
  end
  local FunctionalType = tonumber(Value)
  if nil == FunctionalType then
    return nil
  end
  for _, EnumValue in pairs(GameFunctionalType) do
    if EnumValue == FunctionalType then
      return FunctionalType
    end
  end
  return nil
end

local function UpdateGameFunctionalStateByGM(Param1, bDisable)
  local FunctionalTypeValue = type(Param1) == "table" and Param1[1] or nil
  local Reason = type(Param1) == "table" and Param1[2] or nil
  if type(Reason) ~= "string" or Reason:match("^%s*$") then
    _SP.Logger.LogError([[
[SystemStateObserver][GameFuncControll][UpdateGameFunctionalStateByGM] requires a non-empty Reason, GameFunctionalType=%s, Reason=%s
%s]], tostring(FunctionalTypeValue), tostring(Reason), debug.traceback("", 2))
    return
  end
  local FunctionalType = ParseGameFunctionalType(FunctionalTypeValue)
  if nil == FunctionalType then
    _SP.Logger.LogError("[SystemStateObserver][GameFuncControll][UpdateGameFunctionalStateByGM] invalid GameFunctionalType: %s", tostring(FunctionalTypeValue))
    return
  end
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  if not CurrentModule then
    _SP.Logger.LogError("[SystemStateObserver][GameFuncControll][UpdateGameFunctionalStateByGM] cannot find current MainModule")
    return
  end
  local SystemStateManager = CurrentModule:GetSubModule("SystemStateObserver")
  if not SystemStateManager or type(SystemStateManager.UpdateSystemDisableStateDirectly) ~= "function" then
    _SP.Logger.LogError("[SystemStateObserver][GameFuncControll][UpdateGameFunctionalStateByGM] cannot find SystemStateObserver")
    return
  end
  SystemStateManager:UpdateSystemDisableStateDirectly(FunctionalType, bDisable, Reason)
end

function GMSystem:GameFunctionDisable(Param1)
  UpdateGameFunctionalStateByGM(Param1, true)
end

function GMSystem:GameFunctionEnable(Param1)
  UpdateGameFunctionalStateByGM(Param1, false)
end

function GMSystem:GameFunctionPrintDisableState()
  local CurrentModule = GetCurrentModule()
  if not CurrentModule or type(CurrentModule.GetSubModule) ~= "function" then
    _SP.Logger.LogError("[SystemStateObserver][GameFuncControll][GameFunctionPrintDisableState] cannot find current MainModule")
    return
  end
  local SystemStateObserver = CurrentModule:GetSubModule("SystemStateObserver")
  if not SystemStateObserver or "function" ~= type(SystemStateObserver.LogAllGameFunctionStates) then
    _SP.Logger.LogError("[SystemStateObserver][GameFuncControll][GameFunctionPrintDisableState] cannot find SystemStateObserver diagnostic API")
    return
  end
  SystemStateObserver:LogAllGameFunctionStates()
end

function GMSystem:GameFunctionQueryDisabled(Param1)
  local FunctionalTypeValue = type(Param1) == "table" and Param1[1] or nil
  local FunctionalType = ParseGameFunctionalType(FunctionalTypeValue)
  if nil == FunctionalType then
    _SP.Logger.LogError("[SystemStateObserver][GameFuncControll][GameFunctionQueryDisabled] invalid GameFunctionalType: %s", tostring(FunctionalTypeValue))
    return nil
  end
  local CurrentModule = GetCurrentModule()
  if not CurrentModule or type(CurrentModule.GetSubModule) ~= "function" then
    _SP.Logger.LogError("[SystemStateObserver][GameFuncControll][GameFunctionQueryDisabled] cannot find current MainModule")
    return nil
  end
  local SystemStateObserver = CurrentModule:GetSubModule("SystemStateObserver")
  if not SystemStateObserver or "function" ~= type(SystemStateObserver.IsGameFunctionDisabled) then
    _SP.Logger.LogError("[SystemStateObserver][GameFuncControll][GameFunctionQueryDisabled] cannot find SystemStateObserver query API")
    return nil
  end
  local IsDisabled = SystemStateObserver:IsGameFunctionDisabled(FunctionalType)
  _SP.Logger.LogWithGFrameNumber("[SystemStateObserver][GameFuncControll][GameFunctionQueryDisabled] GameFunctionalType=%s IsDisabled=%s", tostring(FunctionalType), tostring(IsDisabled))
  return IsDisabled
end

function GMSystem:DirectDisableDScenarioActor()
  local SystemStateManager = _SP.ModuleManager.CurrentModule:GetSubModule("SystemStateObserver")
  if SystemStateManager then
    SystemStateManager:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.DTypeScenario, true, "GMSystem")
  end
end

function GMSystem:DirectEnableDScenarioActor()
  local SystemStateManager = _SP.ModuleManager.CurrentModule:GetSubModule("SystemStateObserver")
  if SystemStateManager then
    SystemStateManager:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.DTypeScenario, false, "GMSystem")
  end
end

function GMSystem:DirectDisableNPCFlow(Param1, Param2)
  local SystemStateManager = _SP.ModuleManager.CurrentModule:GetSubModule("SystemStateObserver")
  if SystemStateManager then
    SystemStateManager:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.NPCFlow, true, "GMSystem")
  end
end

function GMSystem:DirectEnableNPCFlow(Param1, Param2)
  local SystemStateManager = _SP.ModuleManager.CurrentModule:GetSubModule("SystemStateObserver")
  if SystemStateManager then
    SystemStateManager:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.NPCFlow, false, "GMSystem")
  end
end

function GMSystem:DirectDisableNPCMonster(Param1, Param2)
  local SystemStateManager = _SP.ModuleManager.CurrentModule:GetSubModule("SystemStateObserver")
  if SystemStateManager then
    SystemStateManager:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.NPCMonster, true, "GMSystem")
  end
end

function GMSystem:DirectEnableNPCMonster(Param1, Param2)
  local SystemStateManager = _SP.ModuleManager.CurrentModule:GetSubModule("SystemStateObserver")
  if SystemStateManager then
    SystemStateManager:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.NPCMonster, false, "GMSystem")
  end
end

function GMSystem:DirectDisableFunctionNPC(Param1, Param2)
  local SystemStateManager = _SP.ModuleManager.CurrentModule:GetSubModule("SystemStateObserver")
  if SystemStateManager then
    SystemStateManager:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.ConversationNPC, true, "GMSystem")
  end
end

function GMSystem:DirectEnableFunctionNPC(Param1, Param2)
  local SystemStateManager = _SP.ModuleManager.CurrentModule:GetSubModule("SystemStateObserver")
  if SystemStateManager then
    SystemStateManager:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.ConversationNPC, false, "GMSystem")
  end
end

function GMSystem:DirectDisableTram(Param1, Param2)
  local SystemStateManager = _SP.ModuleManager.CurrentModule:GetSubModule("SystemStateObserver")
  if SystemStateManager then
    SystemStateManager:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.Tram, true, "GMSystem")
  end
end

function GMSystem:DirectEnableTram(Param1, Param2)
  local SystemStateManager = _SP.ModuleManager.CurrentModule:GetSubModule("SystemStateObserver")
  if SystemStateManager then
    SystemStateManager:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.Tram, false, "GMSystem")
  end
end

function GMSystem:DirectDisableCableCar(Param1, Param2)
  local SystemStateManager = _SP.ModuleManager.CurrentModule:GetSubModule("SystemStateObserver")
  if SystemStateManager then
    SystemStateManager:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.CableCar, true, "GMSystem")
  end
end

function GMSystem:DirectEnableCableCar(Param1, Param2)
  local SystemStateManager = _SP.ModuleManager.CurrentModule:GetSubModule("SystemStateObserver")
  if SystemStateManager then
    SystemStateManager:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.CableCar, false, "GMSystem")
  end
end

function GMSystem:DirectDisableAirWall()
  local SystemStateManager = _SP.ModuleManager.CurrentModule:GetSubModule("SystemStateObserver")
  if SystemStateManager then
    SystemStateManager:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.AirWall, true, "GMSystem")
  end
end

function GMSystem:DirectEnableAirWall()
  local SystemStateManager = _SP.ModuleManager.CurrentModule:GetSubModule("SystemStateObserver")
  if SystemStateManager then
    SystemStateManager:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.AirWall, false, "GMSystem")
  end
end

function GMSystem:OnStuckEscape(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.StuckEscape.SubSystems.StuckEscapeSystem:OnStuckEscapeBegin()
end

function GMSystem:OnStuckEscape_TravalMap(Param1, Param2)
  _SP.ModuleManager.CurrentModule.SubModules.StuckEscape.SubSystems.StuckEscapeSystem:OnTravalMap()
end

function GMSystem:ItemGetPopup_Test(Param1)
  local FakeDataModule = _SP.ModuleManager.CurrentModule.SubModules.FakeDataManager
  if not FakeDataModule then
    return
  end
  FakeDataModule:OpenFakeAwardShow()
  self.bGMPanelOpened = true
  self:OpenDebugPanel()
end

function GMSystem:PrintHorseRaceTrackInfo(Params)
  local HorseRaceModule = _SP.ModuleManager.CurrentModule.SubModules.HorseRace
  if not HorseRaceModule then
    return
  end
  local TrackID = tonumber(Params[1]) or 0
  local TrackInfo = HorseRaceModule:GetTrackInfoConst(TrackID)
  _SP.Logger.Log("GMSystem.PrintHorseRaceTrackInfo %s", _SP.SPUtil.print_r_dump(TrackInfo))
end

function GMSystem:IsHorseRaceTrackUnlock(Params)
  local HorseRaceModule = _SP.ModuleManager.CurrentModule.SubModules.HorseRace
  if not HorseRaceModule then
    return
  end
  local TrackID = tonumber(Params[1]) or 0
  local bIsUnlock = HorseRaceModule:IsTrackUnlocked(TrackID)
  _SP.Logger.Log("GMSystem.IsTrackUnlock %s", bIsUnlock and "true" or "false")
end

function GMSystem:UnlockHorseRaceTrack(Params)
  local HorseRaceModule = _SP.ModuleManager.CurrentModule.SubModules.HorseRace
  if not HorseRaceModule then
    return
  end
  local TrackID = tonumber(Params[1]) or 0
  self.HorseBindId = HorseRaceModule:RegisterTrackUnlockDelegate(self, function()
    _SP.Logger.Log("GMSystem:UnlockHorseRaceTrack TrackID %d unlock success", TrackID)
    HorseRaceModule:UnregisterTrackUnlockDelegate(self.HorseBindId)
    self.HorseBindId = nil
  end)
  HorseRaceModule:OnTalkToNPCBehaviour(TrackID)
end

function GMSystem:JoinHorseRaceTrack(Params)
  local HorseRaceModule = _SP.ModuleManager.CurrentModule.SubModules.HorseRace
  if not HorseRaceModule then
    return
  end
  local TrackID = tonumber(Params[1]) or 0
  HorseRaceModule:RequestJoinHorseTrack(TrackID)
end

function GMSystem:HorseRace_OpenHurdlesDebug(Param1)
  local HorseRaceModule = _SP.ModuleManager.CurrentModule:GetSubModule("HorseRaceGameplay")
  if not (HorseRaceModule and HorseRaceModule.SubSystems) or not HorseRaceModule.SubSystems.HorseRaceInteractActorSystem then
    return
  end
  if HorseRaceModule.SubSystems.HorseRaceInteractActorSystem.bDebug == true then
    if _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule ~= nil then
      _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule:ShowAllInteractingDebug(false)
    end
    HorseRaceModule.SubSystems.HorseRaceInteractActorSystem.bDebug = false
  else
    if _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule ~= nil then
      _SP.ModuleManager.CurrentModule.SubModules.InteractingObjectSubModule:ShowAllInteractingDebug(true)
    end
    HorseRaceModule.SubSystems.HorseRaceInteractActorSystem.bDebug = true
  end
end

function GMSystem:HorseRace_OpenLog(Param1)
  local HorseRaceModule = _SP.ModuleManager.CurrentModule:GetSubModule("HorseRaceGameplay")
  if not HorseRaceModule then
    return
  end
  if HorseRaceModule.bDebug == true then
    HorseRaceModule.bDebug = false
  else
    HorseRaceModule.bDebug = true
  end
end

function GMSystem:HorseRace_OpenMenu(Param1)
  local HorseRaceModule = _SP.ModuleManager.CurrentModule:GetSubModule("HorseRaceGameplay")
  if not HorseRaceModule then
    return
  end
  local HorseRaceGameplaySystem = HorseRaceModule:GetSubModuleSystem("HorseRaceGameplaySystem")
  if HorseRaceGameplaySystem then
    HorseRaceGameplaySystem:OpenMenu()
  end
end

function GMSystem:HorseRace_RelieveStagnate(Param1)
  local HorseRaceModule = _SP.ModuleManager.CurrentModule:GetSubModule("HorseRaceGameplay")
  if not HorseRaceModule then
    return
  end
  local HorseRaceGameplaySystem = HorseRaceModule:GetSubModuleSystem("HorseRaceGameplaySystem")
  if HorseRaceGameplaySystem then
    HorseRaceGameplaySystem:RelieveStagnate()
  end
end

function GMSystem:HorseRace_ExitGame(Param1)
  local HorseRaceModule = _SP.ModuleManager.CurrentModule:GetSubModule("HorseRaceGameplay")
  if not HorseRaceModule then
    return
  end
  local HorseRaceGameplaySystem = HorseRaceModule:GetSubModuleSystem("HorseRaceGameplaySystem")
  if HorseRaceGameplaySystem then
    HorseRaceGameplaySystem:ExitGame()
  end
end

function GMSystem:HorseRace_ContinueRace(Param1)
  local HorseRaceModule = _SP.ModuleManager.CurrentModule:GetSubModule("HorseRaceGameplay")
  if not HorseRaceModule then
    return
  end
  local HorseRaceGameplaySystem = HorseRaceModule:GetSubModuleSystem("HorseRaceGameplaySystem")
  if HorseRaceGameplaySystem then
    HorseRaceGameplaySystem:ContinueRace()
  end
end

function GMSystem:HorseRace_RestartRace(Param1)
  local HorseRaceModule = _SP.ModuleManager.CurrentModule:GetSubModule("HorseRaceGameplay")
  if not HorseRaceModule then
    return
  end
  local HorseRaceGameplaySystem = HorseRaceModule:GetSubModuleSystem("HorseRaceGameplaySystem")
  if HorseRaceGameplaySystem then
    HorseRaceGameplaySystem:RestartRace()
  end
end

function GMSystem:OpenHorseRaceBeginningUI()
  _SP.SystemFunctionController:SwitchFloatingGroup("HorseRaceBeginningUI", "active_reason", {}, false)
end

function GMSystem:CloseHorseRaceBeginningUI()
  local SwitchHandle = _SP.SystemFunctionController:GetActiveSwitcherHandle(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.HorseRaceBeginningUI)
  if SwitchHandle then
    SwitchHandle:OnSystemExit()
  end
end

function GMSystem:OpenHorseRaceEndUI()
  _SP.SystemFunctionController:SwitchFloatingGroup("HorseRaceEndUI", "active_reason", {}, false)
end

function GMSystem:CloseHorseRaceEndUI()
  local SwitchHandle = _SP.SystemFunctionController:GetActiveSwitcherHandle(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.HorseRaceEndUI)
  if SwitchHandle then
    SwitchHandle:OnSystemExit()
  end
end

function GMSystem:OpenHorseRaceCountDown()
  _SP.SystemFunctionController:SwitchMutexGroup("HorseRaceBigCountdown", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "active_reason", {}, false)
end

function GMSystem:OpenHorseRaceSettlementUI()
  _SP.SystemFunctionController:SwitchGroupBySystemLogic("IntelSettlementUI", {}, "HorseRace")
end

function GMSystem:HorseRace_OpenTraceUI()
  _SP.SystemFunctionController:SwitchMutexGroup("HorseRaceTrackUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "active_reason", {}, false)
end

function GMSystem:PushNewPOITips(Params)
  local BottomPopupModule = _SP.ModuleManager.CurrentModule.SubModules.BottomPopup
  if not BottomPopupModule then
    return
  end
  local text = tonumber(Params[1]) or 101030032
  local num = tonumber(Params[2]) or 0
  BottomPopupModule:GMPushNewPOITips(text, num)
end

function GMSystem:PushNewAirWallTips(Params)
  local BottomPopupModule = _SP.ModuleManager.CurrentModule.SubModules.BottomPopup
  if not BottomPopupModule then
    return
  end
  local text = tonumber(Params[1]) or 101030032
  local num = tonumber(Params[2]) or 0
  BottomPopupModule:GMPushNewAirWallTips(text, num)
end

function GMSystem:PushNewAchievementTips(Params)
  local BottomPopupModule = _SP.ModuleManager.CurrentModule.SubModules.BottomPopup
  if not BottomPopupModule then
    return
  end
  local achievement_id = tonumber(Params[1]) or 50101
  local num = tonumber(Params[2]) or 1
  for i = 1, num do
    local Info = {
      TipType = BottomPopupModule.SubModuleConfig.BottomPopupType.Achievement,
      Data = {AchievementID = achievement_id}
    }
    _SP.Logger.LogFormat("s_CSM_A_Achievement:OnAchievementNtf BottomPopupModule:PushNewTip achievement_id:%q", achievement_id)
    BottomPopupModule:PushNewTip(Info)
  end
end

function GMSystem:GMPushEveryTips(Params)
  local BottomPopupModule = _SP.ModuleManager.CurrentModule.SubModules.BottomPopup
  if not BottomPopupModule then
    return
  end
  local num = tonumber(Params[1]) or 3
  for index = 1, num do
    if 0 == index % 3 then
      BottomPopupModule:GMPushNewPOITips(1820100016, 1)
    elseif 1 == index % 3 then
      BottomPopupModule:GMPushNewAirWallTips(1000012157, 1)
    else
      local ID = 50101 + index
      self:PushNewAchievementTips({ID, 1})
    end
  end
end

function GMSystem:GMPushGuideTips(Params)
  local ShortcutManager = _SP.ModuleManager.CurrentModule.SubModules.UIGraphicHandBook:GetSubModuleSystem("ShortcutManager")
  if not ShortcutManager then
    return
  end
  local ID = tonumber(Params[1]) or 20027
  ShortcutManager:StartGuide(ID)
end

function GMSystem:GMPushNewRegionalAcceptedTip(Params)
  local BottomPopupModule = _SP.ModuleManager.CurrentModule.SubModules.BottomPopup
  if not BottomPopupModule then
    return
  end
  local BottomPopupSystem = BottomPopupModule:GetSubModuleSystem("BottomPopup")
  if 0 == tonumber(Params[2]) then
  end
  local Info = {
    TipType = BottomPopupModule.SubModuleConfig.BottomPopupType.GetHuntTask,
    Data = {
      HuntID = tonumber(Params[1]),
      IsShowInputPrompt = true
    }
  }
  BottomPopupSystem:PushNewTip(Info)
end

function GMSystem:GMPushNewShortcutTip(Params)
  local UIGraphicHandBook = _SP.ModuleManager.CurrentModule.SubModules.UIGraphicHandBook
  if not UIGraphicHandBook then
    return
  end
  local ShortcutManager = UIGraphicHandBook:GetSubModuleSystem("ShortcutManager")
  ShortcutManager:StartGuide(tonumber(Params[1]))
end

function GMSystem:GMPushNewUnlockFeatureTip(Params)
  local InFeatureID = tonumber(Params[1]) or 1
  local UnlockTypeID = tonumber(Params[2]) or 2
  if 1 == UnlockTypeID then
    if _SP.ModuleManager.CurrentModule.SubModules.MiddleUpPopModule then
      _SP.ModuleManager.CurrentModule.SubModules.MiddleUpPopModule:ShowMiddlePopUp(_SP.ModuleManager.CurrentModule.SubModules.MiddleUpPopModule.SubModuleConfig.UMGType.SystemUnlock, {
        FeatureID
      })
    else
      _SP.Logger.Log("GMSystem:GMPushNewUnlockFeatureTip: MiddleUpPopModule is nil")
      return
    end
  elseif 2 == UnlockTypeID then
    local BottomPopupModule = _SP.ModuleManager.CurrentModule.SubModules.BottomPopup
    if not BottomPopupModule then
      _SP.Logger.Log("GMSystem:GMPushNewUnlockFeatureTip: BottomPopupModule is nil")
      return
    end
    local Info = {
      TipType = BottomPopupModule.SubModuleConfig.BottomPopupType.SystemUnlock,
      Data = {FeatureID = InFeatureID}
    }
    BottomPopupModule:PushNewTip(Info)
  end
end

function GMSystem:ShowMiddleHuntProgress(Params)
  local HuntID = tonumber(Params[1]) or 100101
  local NodeID = tonumber(Params[2]) or 1001010101
  if _SP.ModuleManager.CurrentModule.SubModules.MiddleUpPopModule then
    _SP.ModuleManager.CurrentModule.SubModules.MiddleUpPopModule:ShowMiddlePopUp(_SP.ModuleManager.CurrentModule.SubModules.MiddleUpPopModule.SubModuleConfig.UMGType.HuntProgress, {HuntID, NodeID})
  end
end

function GMSystem:GMOpenCollectionViewWidgetByItemID(Params)
  local ItemID = tonumber(Params[1]) or 21700001
  if not ItemID then
    _SP.Logger.Log("GMSystem:GMOpenCollectionViewWidgetByItemID - ItemID is nil")
    return
  end
  local PlayerDetailDataModule = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule
  local ItemType = 0
  if nil ~= PlayerDetailDataModule then
    local ItemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemTable)
    local ItemTableReader = PlayerDetailDataModule:GetSubModuleSystem("ItemTableReader")
    ItemType = nil ~= ItemTableReader and ItemTableReader:GetItemTypeByID(ItemTable[ItemID].ShowType) or 0
  end
  if ItemType ~= _SP.DataManager.DataEnumTypeConfig.ItemType.BookCollection then
    _SP.Logger.Log("GMSystem:GMOpenCollectionViewWidgetByItemID - Item is not BookType")
    return
  end
  local ViewData = {ItemID = ItemID}
  _SP.SystemFunctionController:SwitchGroupByUserOperation("BookCollectionContentUI", ViewData)
end

function GMSystem:GMOpenCollectionViewWidgetByBookUIID(Params)
  local BookUIID = tonumber(Params[1]) or 10001
  if not BookUIID then
    _SP.Logger.Log("GMSystem:GMOpenCollectionViewWidgetByBookUIID - BookUIID is nil")
    return
  end
  local UrbanMemoryModule = _SP.ModuleManager.CurrentModule.SubModules.UrbanMemory
  if not UrbanMemoryModule then
    _SP.Logger.Log("GMSystem:GMOpenCollectionViewWidgetByBookUIID - UrbanMemoryModule is nil")
    return
  end
  UrbanMemoryModule:OpenBookUIByBookUIID(BookUIID)
end

function GMSystem:GMOpenCollectionViewWidgetByGameplaySystem(Params)
  local InBookUIID = tonumber(Params[1]) or 10001
  if not InBookUIID then
    return
  end
  _SP.ModuleManager.CurrentModule.SubModules.GameplaySystemDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.BookCollectionContentUI, {BookUIID = InBookUIID})
end

function GMSystem:GMOpenMultiTextStoryByGameplaySystem(Params)
  Params = Params or {}
  local MultiTextIDList = "1511001001#1511001002#1511001003"
  if nil ~= Params[1] and "" ~= Params[1] then
    MultiTextIDList = Params[1]
  end
  local MultiTextTimeList = "5#3#4"
  if nil ~= Params[2] and "" ~= Params[2] then
    MultiTextTimeList = Params[2]
  end
  local FadeType = 1
  if nil ~= Params[3] and "" ~= Params[3] then
    FadeType = tonumber(Params[3]) or 1
  end
  _SP.Logger.Log(string.format("GMSystem:GMOpenMultiTextStoryByGameplaySystem MultiTextIDList : %s MultiTextTimeList : %s FadeType : %s", tostring(MultiTextIDList), tostring(MultiTextTimeList), tostring(FadeType)))
  local GameplaySystemDispatcher = _SP.ModuleManager.CurrentModule.SubModules.GameplaySystemDispatcher
  if not GameplaySystemDispatcher then
    _SP.Logger.Log("GMSystem:GMOpenMultiTextStoryByGameplaySystem GameplaySystemDispatcher is nil")
    return
  end
  GameplaySystemDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.MultiTextStory, {
    MultiTextIDList = MultiTextIDList,
    MultiTextTimeList = MultiTextTimeList,
    FadeType = FadeType
  })
  GameplaySystemDispatcher:Start()
  _SP.Logger.Log("GMSystem:GMOpenMultiTextStoryByGameplaySystem PushRequest")
end

function GMSystem:GMOpenCollectionSubmitWidgetByServer(Params)
  local Param = {Type = 1001, Group = nil}
  _SP.SystemFunctionController:SwitchMutexGroup("CoreCollectionSubmitUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "CoreCollectionSubmitUI", Param, false)
end

function GMSystem:GMUpdateSubmitDataWidget(Params)
  local UrbanMemoryUIModule = _SP.ModuleManager.CurrentModule.SubModules.UrbanMemoryUI
  if not UrbanMemoryUIModule then
    return
  end
  local UrbanMemoryModule = _SP.ModuleManager.CurrentModule.SubModules.UrbanMemory
  local UrbanMemoryID = UrbanMemoryModule:GetUrbanMemoryIDByCurrentMapID()
  if not UrbanMemoryID then
    _SP.Logger.LogWarn("GMUpdateSubmitDataWidget:UrbanMemory_ID is nil")
    return
  end
  local CoreCollection = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_UrbanMemoryTable, UrbanMemoryID)
  local ItemID = CoreCollection.SubmitItemGroup[1]
  if not ItemID then
    _SP.Logger.LogCfgError("P_UrbanMemoryTable", UrbanMemoryID, nil, "GMUpdateSubmitDataWidget:ItemID is nil")
    return
  end
  local Count = tonumber(Params[1]) or 1
  local SubmitItemData = {
    [UrbanMemoryID] = {
      [1] = {ItemID = ItemID, Count = Count}
    }
  }
  UrbanMemoryUIModule:GetSubModuleSystem("UrbanMemorySubmitSystem"):GMUpdateSubmitDataWidget(SubmitItemData)
end

function GMSystem:GMPushNewSideCollectionTip(Params)
  local ItemsidePanelModule = _SP.ModuleManager.CurrentModule.SubModules.ItemsidePanel
  if not ItemsidePanelModule then
    return
  end
  local ID = tonumber(Params[1]) or 14030001
  local num = tonumber(Params[2]) or 1
  local TipType = ItemsidePanelModule.SubModuleConfig.PreciousItemType.Collection
  local bIsNew = 1 == tonumber(Params[3]) and true or false
  local Item = {
    id = ID,
    TipType = TipType,
    Num = num,
    bIsNew = bIsNew
  }
  ItemsidePanelModule:PushNewSideTip({Item})
end

function GMSystem:GMPushNewVehicleTip(Params)
  local ItemsidePanelModule = _SP.ModuleManager.CurrentModule.SubModules.ItemsidePanel
  if not ItemsidePanelModule then
    return
  end
  local ID = tonumber(Params[1]) or 101001
  local bIsNew = 1 == tonumber(Params[2]) and true or false
  local TipType = ItemsidePanelModule.SubModuleConfig.PreciousItemType.VehicleUnlock
  local Item = {
    id = ID,
    TipType = TipType,
    bIsNew = bIsNew
  }
  ItemsidePanelModule:PushNewSideTip({Item})
end

function GMSystem:GMOpenRoleTrainWidget(Params)
  local CharacterID = tonumber(Params[1]) or 1001
  local TabIndex = tonumber(Params[2]) or 1
  local Param = {CharacterID = CharacterID, TabIndex = TabIndex}
  _SP.SystemFunctionController:SwitchMutexGroup("CharacterGuideBook", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "CharacterGuideBook", Param, false)
end

function GMSystem:GMOpenAccessPath(Params)
  local ItemID = tonumber(Params[1]) or 12350006
  local Param = {ItemID = ItemID}
  _SP.SystemFunctionController:SwitchDependentGroup("AccessPathUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "AccessPathUI", Param, false)
end

function GMSystem:GMOpenCharacterSkin(Params)
  local CharacterID = tonumber(Params[1]) or 1001
  local PlayerDetailDataModule = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule
  local CharacterInstID = PlayerDetailDataModule and PlayerDetailDataModule:GetInstIDByCharacterID(CharacterID)
  local Param = {CharacterID = CharacterID, CharacterInstID = CharacterInstID}
  _SP.SystemFunctionController:SwitchMutexGroup("CharacterSkin", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "CharacterSkin", Param, false)
end

function GMSystem:GMPushNewSideHuntProgressTip(Params)
  local ItemsidePanelModule = _SP.ModuleManager.CurrentModule.SubModules.ItemsidePanel
  if not ItemsidePanelModule then
    return
  end
  local HuntID = tonumber(Params[1]) or 1
  local NodeID = tonumber(Params[2]) or 0
  local TipType = ItemsidePanelModule.SubModuleConfig.PreciousItemType.HuntProgress
  local Item = {
    HuntID = HuntID,
    NodeID = NodeID,
    TipType = TipType
  }
  ItemsidePanelModule:PushNewSideTip({Item})
end

function GMSystem:GMPushNewSideClueTip(Params)
  local ItemsidePanelModule = _SP.ModuleManager.CurrentModule.SubModules.ItemsidePanel
  if not ItemsidePanelModule then
    return
  end
  local ID = tonumber(Params[1]) or 1006210
  local num = tonumber(Params[2]) or 1
  local TipType = ItemsidePanelModule.SubModuleConfig.PreciousItemType.Clue
  local bIsNew = 1 == tonumber(Params[3]) and true or false
  local Item = {
    id = ID,
    TipType = TipType,
    Num = num,
    bIsNew = bIsNew
  }
  ItemsidePanelModule:PushNewSideTip({Item})
end

function GMSystem:GMPushNewSideHouseUnlockTip(Params)
  local ItemsidePanelModule = _SP.ModuleManager.CurrentModule.SubModules.ItemsidePanel
  if not ItemsidePanelModule then
    return
  end
  local HouseID = tonumber(Params[1]) or 1
  local TipType = ItemsidePanelModule.SubModuleConfig.PreciousItemType.HouseUnlock
  local Item = {id = HouseID, TipType = TipType}
  ItemsidePanelModule:PushNewSideTip({Item})
end

function GMSystem:GMOpenCommonObtainWidget(Params)
  local RewardList = {}
  local AddNum = tonumber(Params[1]) or 1
  local BaseID = tonumber(Params[2]) or 21206000
  for i = 1, AddNum do
    local RewardInfo = {}
    RewardInfo.id = BaseID + i
    RewardInfo.num = 1
    table.insert(RewardList, RewardInfo)
  end
  _SP.SystemFunctionController:SwitchGroupBySystemLogic("ObtainItemsPopup", RewardList, "ObtainItemsUI")
end

function GMSystem:GMOpenUrbamMemoryObtainItemsUI(Params)
  local RewardList = {}
  local AddNum = tonumber(Params[1]) or 1
  local BaseID = tonumber(Params[2]) or 21206000
  for i = 1, AddNum do
    local RewardInfo = {}
    RewardInfo.id = BaseID + i
    RewardInfo.num = 1
    RewardInfo.labelType = 0
    table.insert(RewardList, RewardInfo)
  end
  local Data = {
    CurLevel = 1,
    IsNewInfoBreak = false,
    RewardList = RewardList
  }
  _SP.SystemFunctionController:SwitchGroupBySystemLogic("UrbanMemoryObtainItemsUI", Data, "UrbanMemoryObtainItemsUI")
end

function GMSystem:GMOpenUMGSettlementUI(Params)
  local ZombieWaveUI = _SP.ModuleManager.CurrentModule.SubModules.ZombieWaveUI
  local ParamTable = {
    Victory = false,
    RewardList = {},
    IsLimitReached = false,
    CountDownTime = 0,
    Luaobject = nil,
    KillCount = 100,
    Callback = nil
  }
  if ZombieWaveUI then
    ZombieWaveUI:ShowDungeonSettlementUI(ParamTable)
  end
end

function GMSystem:GMOpenCommonObtainRareItem(Params)
  local ItemID = tonumber(Params[1]) or 0
  local Source = tonumber(Params[2]) or 0
  local IsNew = 1 == tonumber(Params[3])
  local ExtraItemID = tonumber(Params[4]) or 0
  local ExtraCount = tonumber(Params[5]) or 0
  local ItemConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, ItemID)
  if not ItemConfig then
    _SP.Logger.LogCfgError("P_ItemTable", ItemID, nil, "GMSystem:GMOpenCommonObtainRareItem: ItemConfig is nil! ItemID:%d", ItemID)
    return
  end
  local ItemTableReader = _SP.ModuleManager.CurrentModule.SubModules.ItemTableReader
  if not ItemTableReader then
    _SP.Logger.LogError("GMSystem:GMOpenCommonObtainRareItem: ItemTableReader is nil!")
    return
  end
  local ItemData = ItemTableReader:GetItemInfoById(ItemID)
  if not ItemData then
    _SP.Logger.LogError("GMSystem:GMOpenCommonObtainRareItem: ItemData is nil! ItemID:%d", ItemID)
    return
  end
  local CharacterID = -1
  local ConvertItemID = 0
  local MotiveID = -1
  if ItemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard then
    CharacterID = ItemConfig.Param and tonumber(ItemConfig.Param[1]) or 0
    if CharacterID > 0 then
      local CharacterConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, CharacterID)
      if not CharacterConfig then
        _SP.Logger.LogCfgError("P_CharacterTable", CharacterID, nil, "GMSystem:GMOpenCommonObtainRareItem: CharacterConfig is nil! CharacterID:%d", CharacterID)
        return
      end
      ConvertItemID = CharacterConfig.Awaken_Item_Id or 0
    else
      _SP.Logger.LogError("GMSystem:GMOpenCommonObtainRareItem: CharacterID is invalid! ItemID:%d", ItemID)
      return
    end
  elseif ItemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.Motive then
    MotiveID = ItemConfig.Param and tonumber(ItemConfig.Param[1]) or 0
    if MotiveID <= 0 then
      _SP.Logger.LogError("GMSystem:GMOpenCommonObtainRareItem: MotiveID is invalid! ItemID:%d", ItemID)
      return
    end
  else
    _SP.Logger.LogError("GMSystem:GMOpenCommonObtainRareItem: ItemData is not CharacterCard or Motive! ItemID:%d", ItemID)
    return
  end
  local PreciousAwardData = {
    ItemID = ItemID,
    ItemCount = 1,
    ItemConfig = ItemConfig,
    Source = Source,
    IsNew = IsNew,
    ConvertAwardList = {
      {ItemID = ConvertItemID, Count = 1}
    },
    ExtraAwardList = {
      {ItemID = ExtraItemID, Count = ExtraCount}
    },
    CharacterID = CharacterID,
    MotiveID = MotiveID,
    Rare = ItemConfig.Rare
  }
  local ActiveParams = {
    RareItemList = {PreciousAwardData},
    RareItemSource = Source
  }
  _SP.SystemFunctionController:SwitchGroupBySystemLogic("ObtainRareItemsPopup", ActiveParams, "RareItemsPopup")
  local GMSubmodule = _SP.ModuleManager.CurrentModule.SubModules.GMSubModule
  if GMSubmodule then
    GMSubmodule:CloseGMView()
  end
end

function GMSystem:GMOpenUMGVchivleUUI(Params)
  local VehicleID = tonumber(Params[1]) or 101001
  local VehicleSkinRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_VehicleSkinTable, VehicleID)
  if nil == VehicleSkinRow then
    _SP.Logger.LogError("GMOpenUMGVchivleUUI not found, VehicleID:%s", tostring(VehicleID))
    return
  end
  local ActiveParams = {
    RareItemList = {
      {
        ItemID = VehicleSkinRow.GoodsId,
        ItemConfig = {},
        Source = 0,
        IsNew = true,
        ConvertAwardList = {},
        ExtraAwardList = {},
        CharacterID = -1,
        MotiveID = -1,
        VehicleID = VehicleID,
        Rare = VehicleSkinRow.SkinRarity
      }
    },
    RareItemSource = 0
  }
  _SP.SystemFunctionController:SwitchGroupBySystemLogic("ObtainRareItemsPopup", ActiveParams, "RareItemsPopup")
end

function GMSystem:GMOpenHuntBillboardUI(Params)
  local Data = {
    HuntBillboardID = tonumber(Params[1])
  }
  _SP.SystemFunctionController:SwitchGroupByUserOperation("HuntBillboardUI", Data)
end

function GMSystem:GMOpenHuntDetailUI(Params)
  local Data = {
    ContextType = 1,
    HuntID = tonumber(Params[1])
  }
  _SP.SystemFunctionController:SwitchGroupByUserOperation("HuntDetailUI", Data)
end

function GMSystem:GMOpenHuntDetailBagUI(Params)
  local Data = {ContextType = 2}
  _SP.SystemFunctionController:SwitchGroupByUserOperation("HuntDetailUI", Data)
end

function GMSystem:GMOpenHuntRightDetail(Params)
  local NodeID = tonumber(Params[1]) or 1001010101
  local RightPanelSystem = _SP.ModuleManager.CurrentModule.SubModules.HuntProcessBoardUI.SubSystems.RightPanelSystem
  if RightPanelSystem then
    RightPanelSystem:OpenRightPanelByNodeID(NodeID)
  end
end

function GMSystem:GMPlayRefreshAnimation(Params)
  local Index = tonumber(Params[1]) or 1
  local HuntBillboardUISystem = _SP.ModuleManager.CurrentModule.SubModules.HuntBillboardUI.SubSystems.HuntBillboardUISystem
  local UMG_HuntBillboardUI_Lua = HuntBillboardUISystem.ViewModel:GetWidgetLuaObject("UMG_HuntBillboardUI_Main")
  if UMG_HuntBillboardUI_Lua then
    UMG_HuntBillboardUI_Lua:PlayRefreshAnimation(Index)
  end
end

function GMSystem:GMOpenHuntShopUI(Params)
  local ShopModule = _SP.ModuleManager.CurrentModule.SubModules.ShopModule
  if ShopModule then
    local ShopID = 303
    ShopModule:OpenShop(ShopID)
  end
end

function GMSystem:DebugTransmitToID(Params)
  local FunctionalNPCID = tonumber(Params[1])
  local TransmitSystemSubModule = _SP.ModuleManager.CurrentModule:GetSubModule("TransmitSystem")
  if TransmitSystemSubModule then
    TransmitSystemSubModule:TransmitByID(FunctionalNPCID)
  end
end

function GMSystem:DebugTransmitToMapID(Params)
  local FunctionalNPCID = tonumber(Params[1])
  local TransmitSystemSubModule = _SP.ModuleManager.CurrentModule:GetSubModule("TransmitSystem")
  if TransmitSystemSubModule then
    TransmitSystemSubModule:TransmitToSubLevelByMapID(FunctionalNPCID)
  end
end

function GMSystem:DebugPlayGameEffect(Params)
  local GameEffectID = tonumber(Params[1])
  local TransmitSystemSubModule = _SP.ModuleManager.CurrentModule:GetSubModule("TransmitSystem")
  if TransmitSystemSubModule then
    TransmitSystemSubModule.SubSystems.TransmitSystem:DebugPlayGameEffect(GameEffectID)
  end
end

function GMSystem:DebugUnlockDuct(Param1, Param2)
  local Text = Param2.cmdInfo.Text
  local CurrentValue = self.currentCheckBoxValue[Text] or Param2.CheckBoxSaveValue
  local DuctSystemSubModule = _SP.ModuleManager.CurrentModule:GetSubModule("Duct")
  if DuctSystemSubModule then
  end
end

function GMSystem:DebugUpdateAirWall(Params)
  local GameEffectID = tonumber(Params[1])
  local Load = 1 == tonumber(Params[2])
  local AirWallSystemSubModule = _SP.ModuleManager.CurrentModule:GetSubModule("AirWall")
  if AirWallSystemSubModule then
    AirWallSystemSubModule.SubSystems.AirWallSystem:DebugUpdateAirWall(GameEffectID, Load)
  end
end

function GMSystem:GMBagFilter_Equip(Params)
  local Filter = tonumber(Params[1]) or 0
  local FilterTable = {
    [1] = {1001, 1002},
    [3] = {
      3001,
      3006,
      3004
    },
    [5] = {5001},
    [6] = {6002},
    [7] = {7001},
    [8] = {8001}
  }
  local PlayerDetailDataModule = GM_OutsideAttribute_GetSubModule("PlayerDetailDataModule")
  if nil == PlayerDetailDataModule then
    return
  end
  local SubFilterRule = PlayerDetailDataModule:GetSubFilterRule(Filter)
  local FilterRule = PlayerDetailDataModule:GetFilterRule(Filter)
  PlayerDetailDataModule:SetFilterRule(Filter, FilterTable, 2)
  local SubFilterRule = PlayerDetailDataModule:GetSubFilterRule(Filter)
  local FilterRule = PlayerDetailDataModule:GetFilterRule(Filter)
  local bagSystem = PlayerDetailDataModule:GetSubModuleSystem("BagData")
  local SortItemList = bagSystem:SortItemList(Filter)
end

function GMSystem:SystemJumpToStreetRestoration(Params)
  local ID = -1
  self.PauseUISwitcherHandle = _SP.SystemFunctionController:SwitchMutexGroup("StreetRestorationUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "StreetRestorationUI", {ImgID = ID})
end

function GMSystem:SetUpAffinityUI(Params)
  local ID = tonumber(Params[1])
  self.PauseUISwitcherHandle = _SP.SystemFunctionController:SwitchMutexGroup("AffinityMainUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "SetAssistant", {CharacterID = ID})
end

function GMSystem:CharacterTeam_SetMainRoleToTeam(Param1, Param2)
  self:CharacterTeam_ExecuteWithFightStateRestore(function()
    local TeamData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule
    TeamData:SetMainRoleToCurTeam()
  end, true)
end

function GMSystem:GM_UIAction_PhotoViewWidget(Params)
  local PhotoType = tonumber(Params[1]) or 1
  local RegionType = tonumber(Params[2]) or 1
  if 1 == PhotoType then
    _SP.SystemFunctionController:SwitchMutexGroup("PhotoUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "PhotoUI", {}, false)
  else
    local PhotoModule = _SP.ModuleManager:GetSubModule("PhotoModule")
    if PhotoModule then
      PhotoModule:StartTaskPhoto(RegionType)
    end
  end
end

function GMSystem:ShowPhotoDetectionPoints(params)
  local duration = tonumber(params[1])
  local PhotoModule = _SP.ModuleManager:GetSubModule("PhotoModule")
  if PhotoModule and PhotoModule.SubSystems.PhotoDetectionSystem then
    PhotoModule.SubSystems.PhotoDetectionSystem:ShowDebugDetectionPoint(duration)
  end
end

function GMSystem:GM_Photo_UpdateWeatherAndTime(params)
  local weatherID = tonumber(params[1])
  local time = tonumber(params[2])
  local PhotoModule = _SP.ModuleManager:GetSubModule("PhotoModule")
  if PhotoModule and PhotoModule.SubSystems.PhotoDetectionSystem then
    PhotoModule.SubSystems.PhotoSettingSystem:SetWorldTimeAndWeather(time, weatherID)
  end
end

local function PhotoGM_FormatIDList(idList)
  if not idList or 0 == #idList then
    return "<empty>"
  end
  local parts = {}
  for i = 1, #idList do
    parts[#parts + 1] = tostring(idList[i])
  end
  return table.concat(parts, ", ")
end

function GMSystem:GM_Photo_GetCameraSettingList(params)
  local PhotoModule = _SP.ModuleManager:GetSubModule("PhotoModule")
  if not PhotoModule then
    return
  end
  local settingList = PhotoModule:GetCameraSettingList()
  _SP.Logger.Log(string.format("[GMSystem] Photo CameraSettingList = %s", PhotoGM_FormatIDList(settingList)))
end

function GMSystem:GM_Photo_SetSettingValue(params)
  local settingID = tonumber(params[1])
  local value = tonumber(params[2])
  if not settingID then
    return
  end
  local PhotoModule = _SP.ModuleManager:GetSubModule("PhotoModule")
  if PhotoModule then
    PhotoModule:SetPhotoSettingValue(settingID, value)
  end
end

function GMSystem:GM_Photo_GetSettingValue(params)
  local settingID = tonumber(params[1])
  if not settingID then
    return
  end
  local PhotoModule = _SP.ModuleManager:GetSubModule("PhotoModule")
  if PhotoModule then
    _SP.Logger.Log(string.format("[GMSystem] Photo SettingValue[%d] = %s", settingID, tostring(PhotoModule:GetPhotoSettingValue(settingID))))
  end
end

function GMSystem:GM_Photo_ResetSettingValue(params)
  local settingID = tonumber(params[1])
  if not settingID then
    return
  end
  local PhotoModule = _SP.ModuleManager:GetSubModule("PhotoModule")
  if PhotoModule then
    PhotoModule:ResetPhotoSettingValue(settingID)
  end
end

function GMSystem:GM_Photo_ResetAllSetting(params)
  local PhotoModule = _SP.ModuleManager:GetSubModule("PhotoModule")
  if PhotoModule then
    PhotoModule:ResetAllSetting()
  end
end

function GMSystem:GM_Photo_GetCharacterList(params)
  local PhotoModule = _SP.ModuleManager:GetSubModule("PhotoModule")
  if not PhotoModule then
    return
  end
  local characterList = PhotoModule:GetCharacterList()
  _SP.Logger.Log(string.format("[GMSystem] Photo CharacterList = %s", PhotoGM_FormatIDList(characterList)))
end

function GMSystem:GM_Photo_GetCharacterAnimationList(params)
  local characterID = tonumber(params[1])
  if not characterID then
    return
  end
  local PhotoModule = _SP.ModuleManager:GetSubModule("PhotoModule")
  if PhotoModule then
    local animationList = PhotoModule:GetCharacterAnimationList(characterID)
    _SP.Logger.Log(string.format("[GMSystem] Photo AnimationList[%d] = %s", characterID, PhotoGM_FormatIDList(animationList)))
  end
end

function GMSystem:GM_Photo_GetCharacterEmojiList(params)
  local characterID = tonumber(params[1])
  if not characterID then
    return
  end
  local PhotoModule = _SP.ModuleManager:GetSubModule("PhotoModule")
  if PhotoModule then
    local emojiList = PhotoModule:GetCharacterEmojiList(characterID)
    _SP.Logger.Log(string.format("[GMSystem] Photo EmojiList[%d] = %s", characterID, PhotoGM_FormatIDList(emojiList)))
  end
end

function GMSystem:GM_Photo_AddGroupCharacter(params)
  local characterID = tonumber(params[1])
  if not characterID then
    return
  end
  local PhotoModule = _SP.ModuleManager:GetSubModule("PhotoModule")
  if PhotoModule then
    PhotoModule:AddGroupPhotoCharacter(characterID)
  end
end

function GMSystem:GM_Photo_RemoveGroupCharacter(params)
  local characterID = tonumber(params[1])
  if not characterID then
    return
  end
  local PhotoModule = _SP.ModuleManager:GetSubModule("PhotoModule")
  if PhotoModule then
    PhotoModule:RemoveGroupPhotoCharacter(characterID)
  end
end

function GMSystem:GM_Photo_RotateCharacter(params)
  local characterID = tonumber(params[1])
  local newRotation = tonumber(params[2])
  if not characterID then
    return
  end
  local PhotoModule = _SP.ModuleManager:GetSubModule("PhotoModule")
  if PhotoModule then
    PhotoModule:RotateCharacter(characterID, newRotation)
  end
end

function GMSystem:GM_Photo_PlayCharacterAnimation(params)
  local characterID = tonumber(params[1])
  local animationID = tonumber(params[2])
  if not characterID then
    return
  end
  local PhotoModule = _SP.ModuleManager:GetSubModule("PhotoModule")
  if PhotoModule then
    PhotoModule:PlayCharacterAnimation(characterID, animationID)
  end
end

function GMSystem:GM_Photo_PauseCharacterAnimation(params)
  local characterID = tonumber(params[1])
  if not characterID then
    return
  end
  local PhotoModule = _SP.ModuleManager:GetSubModule("PhotoModule")
  if PhotoModule then
    PhotoModule:PauseCharacterAnimation(characterID)
  end
end

function GMSystem:GM_Photo_StopCharacterAnimation(params)
  local characterID = tonumber(params[1])
  if not characterID then
    return
  end
  local PhotoModule = _SP.ModuleManager:GetSubModule("PhotoModule")
  if PhotoModule then
    PhotoModule:StopCharacterAnimation(characterID)
  end
end

function GMSystem:GM_Photo_PlayCharacterEmoji(params)
  local characterID = tonumber(params[1])
  local emojiID = tonumber(params[2])
  if not characterID then
    return
  end
  local PhotoModule = _SP.ModuleManager:GetSubModule("PhotoModule")
  if PhotoModule then
    PhotoModule:PlayCharacterEmoji(characterID, emojiID)
  end
end

function GMSystem:GM_Photo_StopCharacterEmoji(params)
  local characterID = tonumber(params[1])
  if not characterID then
    return
  end
  local PhotoModule = _SP.ModuleManager:GetSubModule("PhotoModule")
  if PhotoModule then
    PhotoModule:StopCharacterEmoji(characterID)
  end
end

do
  local function ReadParam(Params, Index, ExtraParam, DefaultParams)
    local Value = Params and Params[Index]
    
    if nil == Value or tostring(Value):match("^%s*$") then
      local Defaults = DefaultParams or ExtraParam and ExtraParam.cmdInfo and ExtraParam.cmdInfo.DefaultParams
      Value = Defaults and Defaults[Index]
    end
    return Value
  end
  
  local function ReadPawnID(Params, ExtraParam, DefaultParams)
    local Value = ReadParam(Params, 1, ExtraParam, DefaultParams)
    local PawnID = tonumber(Value)
    if nil == PawnID or PawnID < 1 or 0 ~= PawnID % 1 or PawnID > 2147483647 then
      _SP.Logger.LogWarn("[\230\139\141\231\133\167\232\167\146\232\137\178] \232\175\183\232\190\147\229\133\165\230\156\137\230\149\136 PawnID")
      return nil
    end
    return PawnID
  end
  
  local function ReadSwitch(Params, ExtraParam, DefaultParams)
    local Value = tonumber(ReadParam(Params, 2, ExtraParam, DefaultParams))
    if 0 ~= Value and 1 ~= Value then
      _SP.Logger.LogWarn("[\230\139\141\231\133\167\232\167\146\232\137\178] \229\188\128\229\133\179\232\175\183\229\161\171 1 \230\136\150 0")
      return nil
    end
    return 1 == Value
  end
  
  local function GetPhotoSystem(Method)
    local Manager = _SP.OwningGameInstance and UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
    local System = Manager and Manager:GetGameSystem(UE.USPPhotoSystem.StaticClass())
    if not (System and System.GetPhotoCharacters) or not System[Method] then
      _SP.Logger.LogWarn("[\230\139\141\231\133\167\232\167\146\232\137\178] \230\142\165\229\143\163\228\184\141\229\143\175\231\148\168\239\188\154%s", Method)
      return nil
    end
    return System
  end
  
  local function FindCharacter(System, PawnID)
    local Characters = System:GetPhotoCharacters()
    for Index = 1, Characters:Length() do
      local Character = Characters:Get(Index)
      if Character.PawnID == PawnID then
        return {
          HandleID = Character.HandleID,
          PawnID = Character.PawnID
        }
      end
    end
    return nil
  end
  
  local function FindCharacterByInput(Params, ExtraParam, DefaultParams, Method)
    local PawnID = ReadPawnID(Params, ExtraParam, DefaultParams)
    local System = PawnID and GetPhotoSystem(Method)
    if not System then
      return nil
    end
    local Character = FindCharacter(System, PawnID)
    if not Character then
      _SP.Logger.LogWarn("[\230\139\141\231\133\167\232\167\146\232\137\178] PawnID=%d \229\176\154\230\156\170\229\136\155\229\187\186\239\188\140\232\175\183\229\133\136\229\136\155\229\187\186\228\187\163\231\144\134\232\167\146\232\137\178", PawnID)
      return nil
    end
    return System, Character
  end
  
  local function LogState(System, Character)
    local bFound, Data = System:GetPhotoCharacter(Character.HandleID)
    if bFound then
      _SP.Logger.LogFormat("[\230\139\141\231\133\167\232\167\146\232\137\178] PawnID=%d \233\154\144\232\151\143=%s \230\139\141\231\133\167\230\168\161\229\188\143=%s LookAt=%s \229\167\191\229\138\191=%d", Data.PawnID, tostring(Data.bHidden), tostring(Data.bPhotoMode), tostring(Data.bLookAtEnabled), Data.ActionIndex)
    end
  end
  
  function GMSystem:GM_PhotoCharacter_Add(Params, ExtraParam, DefaultParams)
    local PawnID = ReadPawnID(Params, ExtraParam, DefaultParams)
    local System = PawnID and GetPhotoSystem("AddPhotoCharacterAtSafePosition")
    if not System then
      return
    end
    local Existing = FindCharacter(System, PawnID)
    if Existing then
      _SP.Logger.LogWarn("[\230\139\141\231\133\167\232\167\146\232\137\178] PawnID=%d \229\183\178\229\173\152\229\156\168\239\188\140\229\143\175\228\187\165\231\155\180\230\142\165\230\181\139\232\175\149", PawnID)
      LogState(System, Existing)
      return
    end
    local Manager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
    local Info = Manager and Manager:GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
    if not Info then
      _SP.Logger.LogWarn("[\230\139\141\231\133\167\232\167\146\232\137\178] \230\151\160\230\179\149\232\142\183\229\143\150\231\142\169\229\174\182\228\189\141\231\189\174\228\191\161\230\129\175")
      return
    end
    local bHasTransform, Origin = Info:GetCurrentCharacterTransform()
    if not bHasTransform then
      _SP.Logger.LogWarn("[\230\139\141\231\133\167\232\167\146\232\137\178] \231\142\169\229\174\182\228\189\141\231\189\174\229\176\154\228\184\141\229\143\175\231\148\168")
      return
    end
    local PlayerDetailDataModule = _SP.ModuleManager:GetSubModule("PlayerDetailDataModule")
    local DefaultSkinID = PlayerDetailDataModule and PlayerDetailDataModule.SubModuleConfig.SP_CHARACTER_DEFAULT_SKIN_ID
    if nil == DefaultSkinID then
      _SP.Logger.LogWarn("[\230\139\141\231\133\167\232\167\146\232\137\178] \233\187\152\232\174\164\231\154\174\232\130\164\233\133\141\231\189\174\229\176\154\228\184\141\229\143\175\231\148\168")
      return
    end
    local Result, HandleID = System:AddPhotoCharacterAtSafePosition(PawnID, DefaultSkinID, Origin, 0, UE.FTransform(), 500, 100, true)
    if Result ~= UE.EPhotoCharacterResult.Success then
      _SP.Logger.LogWarn("[\230\139\141\231\133\167\232\167\146\232\137\178] \229\136\155\229\187\186 PawnID=%d \229\164\177\232\180\165\239\188\154%s", PawnID, tostring(Result))
      return
    end
    local bPrepared = System:PreparePhotoCharacterForPhoto(HandleID)
    _SP.Logger.LogFormat("[\230\139\141\231\133\167\232\167\146\232\137\178] PawnID=%d \229\183\178\229\156\168\231\142\169\229\174\182\233\153\132\232\191\145\229\136\155\229\187\186\239\188\140\229\135\134\229\164\135=%s", PawnID, tostring(bPrepared))
    local bFound, Indices = System:GetAvailablePhotoCharacterPoseIndices(HandleID)
    if bFound then
      local Poses = {
        "0\239\188\136\233\187\152\232\174\164\239\188\137"
      }
      for Index = 1, Indices:Length() do
        Poses[#Poses + 1] = tostring(Indices:Get(Index))
      end
      _SP.Logger.LogFormat("[\230\139\141\231\133\167\232\167\146\232\137\178] \229\167\191\229\138\191\231\180\162\229\188\149\239\188\154%s\239\188\155\232\181\132\230\186\144\230\152\175\229\144\166\229\143\175\231\148\168\228\187\165\232\174\190\231\189\174\230\151\182\231\187\147\230\158\156\228\184\186\229\135\134", table.concat(Poses, ", "))
    end
    LogState(System, {HandleID = HandleID})
  end
  
  function GMSystem:GM_PhotoCharacter_Pose(Params, ExtraParam, DefaultParams)
    local PoseIndex = tonumber(ReadParam(Params, 2, ExtraParam, DefaultParams))
    if nil == PoseIndex or PoseIndex < 0 or 0 ~= PoseIndex % 1 or PoseIndex > 2147483647 then
      _SP.Logger.LogWarn("[\230\139\141\231\133\167\232\167\146\232\137\178] \229\167\191\229\138\191\231\180\162\229\188\149\232\175\183\229\161\171\233\157\158\232\180\159\230\149\180\230\149\176\239\188\1400 \230\129\162\229\164\141\233\187\152\232\174\164")
      return
    end
    local System, Character = FindCharacterByInput(Params, ExtraParam, DefaultParams, "SetPhotoCharacterPose")
    if not System then
      return
    end
    local bSuccess = System:SetPhotoCharacterPose(Character.HandleID, PoseIndex)
    _SP.Logger.LogFormat("[\230\139\141\231\133\167\232\167\146\232\137\178] PawnID=%d \232\174\190\231\189\174\229\167\191\229\138\191=%d \230\136\144\229\138\159=%s", Character.PawnID, PoseIndex, tostring(bSuccess))
    LogState(System, Character)
  end
  
  function GMSystem:GM_Photo_LookAt(Params, ExtraParam, DefaultParams)
    local Value = tonumber(ReadParam(Params, 1, ExtraParam, DefaultParams))
    if 0 ~= Value and 1 ~= Value then
      _SP.Logger.LogWarn("[\230\139\141\231\133\167] \229\133\168\232\167\146\232\137\178 LookAt \229\188\128\229\133\179\232\175\183\229\161\171 1 \230\136\150 0")
      return
    end
    local System = GetPhotoSystem("SetPhotoLookAtEnabled")
    if not System then
      return
    end
    local bSuccess = System:SetPhotoLookAtEnabled(1 == Value)
    _SP.Logger.LogFormat("[\230\139\141\231\133\167] \229\133\168\232\167\146\232\137\178 LookAt=%s \230\136\144\229\138\159=%s", tostring(1 == Value), tostring(bSuccess))
  end
  
  function GMSystem:GM_PhotoCharacter_Hidden(Params, ExtraParam, DefaultParams)
    local bHidden = ReadSwitch(Params, ExtraParam, DefaultParams)
    if nil == bHidden then
      return
    end
    local System, Character = FindCharacterByInput(Params, ExtraParam, DefaultParams, "SetPhotoCharacterHidden")
    if not System then
      return
    end
    local bSuccess = System:SetPhotoCharacterHidden(Character.HandleID, bHidden)
    _SP.Logger.LogFormat("[\230\139\141\231\133\167\232\167\146\232\137\178] PawnID=%d \233\154\144\232\151\143=%s \230\136\144\229\138\159=%s", Character.PawnID, tostring(bHidden), tostring(bSuccess))
    LogState(System, Character)
  end
  
  function GMSystem:GM_PhotoCharacter_Remove(Params, ExtraParam, DefaultParams)
    local System, Character = FindCharacterByInput(Params, ExtraParam, DefaultParams, "RemovePhotoCharacter")
    if not System then
      return
    end
    local Result = System:RemovePhotoCharacter(Character.HandleID)
    _SP.Logger.LogFormat("[\230\139\141\231\133\167\232\167\146\232\137\178] \231\167\187\233\153\164 PawnID=%d \231\187\147\230\158\156=%s", Character.PawnID, tostring(Result))
  end
  
  function GMSystem:GM_PhotoCharacter_Clear()
    local System = GetPhotoSystem("ClearPhotoCharacters")
    if not System then
      return
    end
    System:ClearPhotoCharacters()
    _SP.Logger.LogFormat("[\230\139\141\231\133\167\232\167\146\232\137\178] \229\183\178\230\184\133\231\169\186\239\188\140\229\137\169\228\189\153=%d", System:GetPhotoCharacters():Length())
  end
end

function GMSystem:GM_SubLevel_Load(Params)
  local SubLevelID = tonumber(Params[1]) or 0
  _SP.Logger.Log(string.format("[GMSystem] GM_SubLevel_Load SubLevelID=%s", tostring(SubLevelID)))
  local SubLevelStreamingModule = _SP.ModuleManager:GetSubModule("SubLevelStreaming")
  if SubLevelStreamingModule then
    SubLevelStreamingModule:RequestLoadSubLevel(SubLevelID)
  else
    _SP.Logger.LogWarning("[GMSystem] GM_SubLevel_Load failed: SubLevelStreaming module not found")
  end
end

function GMSystem:GM_SubLevel_UnLoad(Params)
  local SubLevelID = tonumber(Params[1]) or 0
  _SP.Logger.Log(string.format("[GMSystem] GM_SubLevel_UnLoad SubLevelID=%s", tostring(SubLevelID)))
  local SubLevelStreamingModule = _SP.ModuleManager:GetSubModule("SubLevelStreaming")
  if SubLevelStreamingModule then
    SubLevelStreamingModule:RequestUnLoadSubLevel(SubLevelID)
  else
    _SP.Logger.LogWarning("[GMSystem] GM_SubLevel_UnLoad failed: SubLevelStreaming module not found")
  end
end

function GMSystem:GM_SubLevel_Active(Params)
  local SubLevelID = tonumber(Params[1]) or 0
  _SP.Logger.Log(string.format("[GMSystem] GM_SubLevel_Active SubLevelID=%s", tostring(SubLevelID)))
  local SubLevelStreamingModule = _SP.ModuleManager:GetSubModule("SubLevelStreaming")
  if SubLevelStreamingModule then
    SubLevelStreamingModule:RequestActiveSubLevel(SubLevelID)
  else
    _SP.Logger.LogWarning("[GMSystem] GM_SubLevel_Active failed: SubLevelStreaming module not found")
  end
end

function GMSystem:GM_SubLevel_DeActive(Params)
  local SubLevelID = tonumber(Params[1]) or 0
  _SP.Logger.Log(string.format("[GMSystem] GM_SubLevel_DeActive SubLevelID=%s", tostring(SubLevelID)))
  local SubLevelStreamingModule = _SP.ModuleManager:GetSubModule("SubLevelStreaming")
  if SubLevelStreamingModule then
    SubLevelStreamingModule:RequestDeActiveSubLevel(SubLevelID)
  else
    _SP.Logger.LogWarning("[GMSystem] GM_SubLevel_DeActive failed: SubLevelStreaming module not found")
  end
end

function GMSystem:GM_SubLevelRegion_Load(Params)
  local LevelID = tonumber(Params[1]) or 0
  local SubLevelID = tonumber(Params[2]) or 0
  local SubLevelStreamingModule = _SP.ModuleManager:GetSubModule("SubLevelStreaming")
  if SubLevelStreamingModule then
    SubLevelStreamingModule:TryLoadRegionByGMCode(LevelID, SubLevelID)
  end
end

function GMSystem:GM_SubLevelRegion_UnLoad(Params)
  local LevelID = tonumber(Params[1]) or 0
  local SubLevelID = tonumber(Params[2]) or 0
  local SubLevelStreamingModule = _SP.ModuleManager:GetSubModule("SubLevelStreaming")
  if SubLevelStreamingModule then
    SubLevelStreamingModule:TryUnLoadRegionByGMCode(LevelID, SubLevelID)
  end
end

function GMSystem:GM_SubLevel_Details(Params)
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.SubLevel.ToggleDrawSubLevelState")
end

function GMSystem:GM_Conflict_DebugPrint(Params)
  local InstanceConflictModule = _SP.ModuleManager:GetSubModule("InstanceConflict")
  if InstanceConflictModule then
    InstanceConflictModule:DebugPrintOccupancy()
  end
end

function GMSystem:GM_Conflict_ImprovePriority(Params)
  local InstanceID = tonumber(Params[1]) or 0
  local InstanceConflictModule = _SP.ModuleManager:GetSubModule("InstanceConflict")
  if InstanceConflictModule then
    InstanceConflictModule:DebugImprovePriority(InstanceID)
  end
end

function GMSystem:GM_Conflict_RunWhiteBoxTest(Params)
  local InstanceConflictModule = _SP.ModuleManager:GetSubModule("InstanceConflict")
  if InstanceConflictModule then
    InstanceConflictModule:RunWhiteBoxTest()
  end
end

function GMSystem:OpenEquipmentFilterWidget(params)
  local EquipmentFilterContext = {}
  local EquipmentDataList = {}
  local ParamData = {
    EquipmentFilterContext = EquipmentFilterContext,
    EquipmentDataList = EquipmentDataList,
    LuaCallBack = nil,
    LuaObject = nil
  }
  _SP.SystemFunctionController:SwitchGroupByUserOperation("EquipmentFilterUI", ParamData)
end

function GMSystem:OpenCoreEquipmentFilterWidget(params)
  local EquipmentFilterContext
  local EquipmentDataList = {}
  local ParamData = {
    EquipmentFilterContext = EquipmentFilterContext,
    EquipmentDataList = EquipmentDataList,
    LuaCallBack = nil,
    LuaObject = nil
  }
  _SP.SystemFunctionController:SwitchGroupByUserOperation("MainEquipmentFilterUI", ParamData)
end

function GMSystem:OpenItemDetailWidget(params)
  if not params then
    return
  end
  local ItemIDStrList = nil ~= params[1] and "" ~= params[1] and params[1] or "1|101|11041001|11405003|12031001|72600008|72705165|71202052|21206001|21207007"
  local ItemNumStrList = nil ~= params[2] and "" ~= params[2] and params[2] or "0|1|2|3|4|5|6|7|8|9"
  local ItemListIdsV = {}
  local ItemNumsV = {}
  local ItemIDList = _SP.SPUtil.split(ItemIDStrList, "|")
  for _, ItemID in pairs(ItemIDList) do
    table.insert(ItemListIdsV, tonumber(ItemID))
  end
  local ItemNumList = _SP.SPUtil.split(ItemNumStrList, "|")
  for _, ItemNum in pairs(ItemNumList) do
    table.insert(ItemNumsV, tonumber(ItemNum))
  end
  local Popup = _SP.ModuleManager.CurrentModule:GetSubModule("Popup")
  if Popup then
    local args = {
      ItemListIds = ItemListIdsV,
      ItemNumList = ItemNumsV,
      CurClickIndex = 1
    }
    local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
    PopupSystem:OnShowPropsTips(args, "GMSystem")
  end
end

function GMSystem:RealtySystemOpenTest(Params)
  local HouseID = tonumber(Params[1]) or 1
  local RealtySystemModule = _SP.ModuleManager.CurrentModule.SubModules.RealtySystem
  if not RealtySystemModule then
    return
  end
  local RealtyPatrolSystem = RealtySystemModule.SubSystems.RealtyPatrol
  if not RealtyPatrolSystem then
    return
  end
  RealtyPatrolSystem:OpenCharacterListView(HouseID)
end

function GMSystem:RealtySystemOpenAll()
  local RealtySystemModule = _SP.ModuleManager.CurrentModule.SubModules.RealtySystem
  if not RealtySystemModule then
    return
  end
  local PatrolOverview = RealtySystemModule.SubSystems.PatrolOverview
  if not PatrolOverview then
    return
  end
  PatrolOverview:OpenPatrolOverviewUI()
end

function GMSystem:GM_UIAction_OpenLQ0RealtyMainUI()
  _SP.SystemFunctionController:SwitchMutexGroup("RealtySystem", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "active_reason", {}, false)
end

function GMSystem:DebugApplyRecommendGem_WantedPoster()
  local Gem_WantedPoster = _SP.ModuleManager.CurrentModule.SubModules.WantedPosterGemSystem
  if Gem_WantedPoster then
    Gem_WantedPoster:ApplyRecommendGem_WantedPoster()
  end
end

function GMSystem:DebugApplyGem_WantedPoster(Params)
  local Cid = tonumber(Params[1]) or 0
  local Slotid = tonumber(Params[2]) or 0
  local gem = tonumber(Params[3]) or 0
  local Gem_WantedPoster = _SP.ModuleManager.CurrentModule.SubModules.WantedPosterGemSystem
  if Gem_WantedPoster then
    Gem_WantedPoster:ApplyGem_WantedPoster(Cid, Slotid, gem)
  end
end

function GMSystem:DebugWantedPostergGem_Normal(Params)
  local rid = tonumber(Params[1]) or 0
  local gemid = tonumber(Params[2]) or 0
  local Gem_WantedPoster = _SP.ModuleManager.CurrentModule.SubModules.WantedPosterGemSystem
  if Gem_WantedPoster then
    Gem_WantedPoster:Confirm_AddGem_SelectEvt(rid, gemid)
  end
end

function GMSystem:DebugWantedPostergGem_Merge(Params)
  local gemID = tonumber(Params[1]) or 0
  local Gem_WantedPoster = _SP.ModuleManager.CurrentModule.SubModules.WantedPosterGemSystem
  if Gem_WantedPoster then
    Gem_WantedPoster:Confirm_GemEvolution_SelectEvt(gemID)
  end
end

function GMSystem:DebugWantedPostergGem_Evolve(Params)
  local Cid = tonumber(Params[1]) or 0
  local Gem_WantedPoster = _SP.ModuleManager.CurrentModule.SubModules.WantedPosterGemSystem
  if Gem_WantedPoster then
    Gem_WantedPoster:Confirm_GemMerge_SelectEvt(Cid)
  end
end

function GMSystem:DGCT_Debug_PrintDungeonList(Param1, Param2)
  local DetectiveGuideCharacterTutorial = _SP.ModuleManager.CurrentModule.SubModules.DetectiveGuideCharacterTutorial
  if not DetectiveGuideCharacterTutorial then
    _SP.Logger.LogWarn("[GM] DetectiveGuideCharacterTutorial SubModule not found")
    return
  end
  local System = DetectiveGuideCharacterTutorial:GetSubModuleSystem("DetectiveGuideCharacterTutorial")
  if not System then
    _SP.Logger.LogWarn("[GM] DetectiveGuideCharacterTutorial System not found")
    return
  end
  local DungeonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable)
  local ClientTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable)
  _SP.Logger.Log("[GM] ========== Character Tutorial Dungeon Data ==========")
  local AllList = System._AllDungeonIDList or {}
  _SP.Logger.Log("[GM] Total dungeons in target group: " .. tostring(#AllList))
  local UnlockedList = System:GetUnlockedTutorialDungeonList()
  _SP.Logger.Log("[GM] Unlocked dungeon count: " .. tostring(#UnlockedList))
  for i, DungeonID in ipairs(UnlockedList) do
    local PData = DungeonTable and DungeonTable[DungeonID]
    local CData = ClientTable and ClientTable[DungeonID]
    local DungeonName = CData and CData.DungeonName or "N/A"
    local Priority = PData and PData.Priority or "N/A"
    local UnlockCondition = PData and PData.UnlockCondition or "nil"
    local bFirstPass = System:IsDungeonFirstPass(DungeonID)
    _SP.Logger.Log(string.format("[GM] [%d] DungeonID=%d, Name=%s, Priority=%s, UnlockCondition=%s, FirstPass=%s", i, DungeonID, tostring(DungeonName), tostring(Priority), tostring(UnlockCondition), tostring(bFirstPass)))
  end
  local CurSelected = System:GetCurSelectedDungeonID()
  _SP.Logger.Log("[GM] Current selected DungeonID: " .. tostring(CurSelected))
  _SP.Logger.Log("[GM] ========== End ==========")
end

function GMSystem:DGCT_Debug_EnterByCharacterID(Param1, Param2)
  if "" == Param1[1] then
    _SP.Logger.LogError("[GM] Please input CharacterID")
    return
  end
  local CharacterID = tonumber(Param1[1])
  local CharacterClientTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable)
  if not CharacterClientTable then
    _SP.Logger.LogCfgError("C_CharacterClientTable", nil, nil, "[GM] C_CharacterClientTable not found")
    return
  end
  local CharacterData = CharacterClientTable[CharacterID]
  if not CharacterData then
    _SP.Logger.LogWarn("[GM] CharacterID not found: " .. tostring(CharacterID))
    return
  end
  local DungeonID = CharacterData.TutorialDungeonID
  if not DungeonID or 0 == DungeonID then
    _SP.Logger.LogWarn("[GM] No TutorialDungeonID configured for CharacterID=" .. tostring(CharacterID))
    return
  end
  local DetectiveGuideCharacterTutorial = _SP.ModuleManager.CurrentModule.SubModules.DetectiveGuideCharacterTutorial
  if DetectiveGuideCharacterTutorial and DetectiveGuideCharacterTutorial.SubSystems.DetectiveGuideCharacterTutorial then
    DetectiveGuideCharacterTutorial.SubSystems.DetectiveGuideCharacterTutorial:ReqEnterDungeon(DungeonID)
    return
  end
  local DungeonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable)
  local DungeonData = DungeonTable and DungeonTable[DungeonID]
  if not DungeonData then
    _SP.Logger.LogCfgError("P_RepeatableDungeonsTable", DungeonID, nil, "[GM] DungeonID not found in P_RepeatableDungeonsTable, DungeonID=%s", tostring(DungeonID))
    return
  end
  if DungeonData.UnlockCondition ~= nil then
    local GlobalEventModule = _SP.ModuleManager.CurrentModule.SubModules.GlobalEvent
    if GlobalEventModule and not GlobalEventModule:IsUnlockConditionReached(DungeonData.UnlockCondition) then
      _SP.Logger.LogWarn("[GM] Tutorial dungeon locked, DungeonID=" .. tostring(DungeonID) .. ", UnlockCondition=" .. tostring(DungeonData.UnlockCondition))
      return
    end
  end
  _SP.Logger.Log("[GM] CharacterID=" .. tostring(CharacterID) .. " -> Enter tutorial DungeonID=" .. tostring(DungeonID))
  local RepeatableDungeonSystem = _SP.ModuleManager.CurrentModule.SubModules.RepeatableDungeonSystem
  if RepeatableDungeonSystem then
    RepeatableDungeonSystem:ReqEnterDungeon(DungeonID)
  else
    _SP.Logger.LogWarn("[GM] RepeatableDungeonSystem not found")
  end
end

function GMSystem:GM_CoffeePlayMainUI(Param1, Param2)
  _SP.SystemFunctionController:SwitchMutexGroup("GinkgoCafe", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "GinkgoCafe", {}, false)
end

function GMSystem:GM_CoffeePlay(Param1, Param2)
  self:GM_CoffeePlayMainUI()
end

function GMSystem:GM_CoffeePlayPrintProcess(Param1, Param2)
  local CoffeeMakeModule = _SP.ModuleManager.CurrentModule.SubModules.CoffeeMake
  if not CoffeeMakeModule then
    _SP.Logger.Log("[CoffeeMake][GM] CoffeeMake module not found")
    return
  end
  local CoffeeProcess = CoffeeMakeModule:GetCoffeeMakeProcess()
  if not CoffeeProcess or not CoffeeProcess.ProcessData then
    _SP.Logger.Log("[CoffeeMake][GM] ProcessData not found")
    return
  end
  local StepTypeName = CoffeeMakeModule.SubModuleConfig.CoffeeMakeProcessStepTypeName
  
  local function GetStepTypeName(StepType)
    return StepTypeName[StepType] or "Unknown_" .. tostring(StepType)
  end
  
  _SP.Logger.Log("[CoffeeMake][GM] =========================================")
  _SP.Logger.Log("[CoffeeMake][GM] CoffeeMake Stage Info:")
  _SP.Logger.LogFormat("[CoffeeMake][GM] StageID: %s, CurrentOrder: %s/%s", tostring(CoffeeProcess.ProcessData.StageID), tostring(CoffeeProcess.ProcessData.CurrentOrderIndex), tostring(#CoffeeProcess.ProcessData.OrderList))
  _SP.Logger.Log("[CoffeeMake][GM] Order Details:")
  for OrderIndex, Order in ipairs(CoffeeProcess.ProcessData.OrderList) do
    _SP.Logger.LogFormat("[CoffeeMake][GM] ----------------------------------------")
    _SP.Logger.LogFormat("[CoffeeMake][GM] Order[%d]: OrderID=%s, Score=%s", OrderIndex, tostring(Order.OrderID), tostring(Order.Score or "NotScored"))
    if Order.StepResultList and #Order.StepResultList > 0 then
      _SP.Logger.Log("[CoffeeMake][GM] Step Results:")
      for _, Result in ipairs(Order.StepResultList) do
        local stepName = GetStepTypeName(Result.StepType)
        local resultParts = {}
        if Result.StepResult then
          for k, v in pairs(Result.StepResult) do
            if type(v) == "table" then
              resultParts[#resultParts + 1] = string.format("%s={%s}", k, table.concat(v, ","))
            else
              resultParts[#resultParts + 1] = string.format("%s=%s", k, tostring(v))
            end
          end
        end
        _SP.Logger.LogFormat("[CoffeeMake][GM]   - %s: %s", stepName, table.concat(resultParts, ", "))
      end
    else
      _SP.Logger.Log("[CoffeeMake][GM]   (No step results)")
    end
  end
  _SP.Logger.Log("[CoffeeMake][GM] =========================================")
  if CoffeeProcess.CurrentStepInstance then
    _SP.Logger.Log("[CoffeeMake][GM] Current Step:")
    _SP.Logger.LogFormat("[CoffeeMake][GM]   StepType: %s", GetStepTypeName(CoffeeProcess.CurrentStepInstance.StepType))
    CoffeeProcess.CurrentStepInstance:PrintStepInfo()
  end
end

function GMSystem:GM_CoffeePlayNextStep(Param1, Param2)
  local CoffeeMakeModule = _SP.ModuleManager.CurrentModule.SubModules.CoffeeMake
  if CoffeeMakeModule then
    local CoffeeInstance = CoffeeMakeModule:GetCoffeeMakeProcess().CurrentStepInstance
    if CoffeeInstance.StepType == CoffeeMakeModule.SubModuleConfig.CoffeeMakeProcessStepType.Order then
      CoffeeInstance:CompleteStep()
    elseif CoffeeInstance.StepType == CoffeeMakeModule.SubModuleConfig.CoffeeMakeProcessStepType.SelectBeans then
      CoffeeInstance:_OnNotifyConfirmFromUI(1001)
    elseif CoffeeInstance.StepType == CoffeeMakeModule.SubModuleConfig.CoffeeMakeProcessStepType.Grind then
      CoffeeInstance:_OnNotifyConfirmFromUI(2.3)
    elseif CoffeeInstance.StepType == CoffeeMakeModule.SubModuleConfig.CoffeeMakeProcessStepType.Extraction then
      CoffeeInstance:_OnNotifyConfirmFromUI(70)
    elseif CoffeeInstance.StepType == CoffeeMakeModule.SubModuleConfig.CoffeeMakeProcessStepType.AddIns then
      CoffeeInstance:_OnNotifyConfirmFromUI({33630001, 33630004})
    elseif CoffeeInstance.StepType == CoffeeMakeModule.SubModuleConfig.CoffeeMakeProcessStepType.Foam then
      CoffeeInstance:_OnNotifyConfirmFromUI(0.8)
    elseif CoffeeInstance.StepType == CoffeeMakeModule.SubModuleConfig.CoffeeMakeProcessStepType.Delivery then
      CoffeeInstance:_OnNotifyConfirmFromUI()
    elseif CoffeeInstance.StepType == CoffeeMakeModule.SubModuleConfig.CoffeeMakeProcessStepType.Settlement then
      CoffeeInstance:CompleteStep()
    end
  end
end

function GMSystem:GM_IntelCenter_IntelCenterInfo()
  local intelCenterModule = _SP.ModuleManager.CurrentModule:GetSubModule("IntelCenter")
  if intelCenterModule then
    intelCenterModule:Req_IntelCenterInfo()
  end
end

function GMSystem:GM_IntelCenter_PrintCollectInfo()
  local intelCenterModule = _SP.ModuleManager.CurrentModule:GetSubModule("IntelCenter")
  if not intelCenterModule then
    _SP.Logger.LogWarn("GM_IntelCenter_PrintCollectInfo: IntelCenter module not found")
    return
  end
  local level = intelCenterModule:GetIntelLevel()
  local currentExp = intelCenterModule:GetCurrentExp()
  local requiredExp = intelCenterModule:GetUpgradeRequiredExp()
  local pendingIncome = intelCenterModule:GetPendingIncome()
  local isMax = intelCenterModule:IsMaxLevel()
  _SP.Logger.LogFormat("[IntelCenter Collect] \231\173\137\231\186\167=%d%s \229\189\147\229\137\141\231\187\143\233\170\140=%d \229\141\135\231\186\167\230\137\128\233\156\128=%d \229\190\133\233\162\134\230\148\182\231\155\138=%d", level, isMax and "(\229\183\178\230\187\161\231\186\167)" or "", currentExp, requiredExp, pendingIncome)
end

function GMSystem:GM_IntelCenter_IntelUpgrade()
  local intelCenterModule = _SP.ModuleManager.CurrentModule:GetSubModule("IntelCenter")
  if intelCenterModule then
    intelCenterModule:Req_IntelUpgrade()
  end
end

function GMSystem:GM_IntelCenter_OpenDepatchFrame(Param1, Param2)
  local Args = {}
  if Param1[1] then
    Args.HouseID = tonumber(Param1[1]) or 4
  end
  _SP.SystemFunctionController:SwitchMutexGroup("IntelligenceCenterDispatchUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "IntelligenceCenterDispatchUI", Args, false)
end

function GMSystem:_GetBalatroSM()
  local mod = _SP.ModuleManager.CurrentModule
  return mod and mod.SubModules and mod.SubModules.Balatro or nil
end

function GMSystem:_ParseIndices(str)
  local indices = {}
  if not str or "" == str then
    return indices
  end
  for s in string.gmatch(str, "([^,]+)") do
    local n = tonumber(s)
    if n then
      table.insert(indices, n)
    end
  end
  return indices
end

function GMSystem:Balatro_Start(Param1, Param2)
  local sm = self:_GetBalatroSM()
  if not sm then
    return
  end
  local level_id = tonumber(Param1[1]) or 1
  sm:GetLogicDriver():Req_BalatroStart(level_id)
end

function GMSystem:Balatro_BlindStart(Param1, Param2)
  local sm = self:_GetBalatroSM()
  if not sm then
    return
  end
  sm:GetLogicDriver():Req_BalatroBlindStart()
  sm:GetViewModel():OpenWidget("UMG_Balatro_Run")
end

function GMSystem:Balatro_BlindEndWin(Param1, Param2)
  local sm = self:_GetBalatroSM()
  if not sm then
    return
  end
  local Driver = sm:GetLogicDriver()
  if not Driver or not Driver.Controller then
    return
  end
  local gm = Driver.Controller.GameManager
  local moneychange = tonumber(Param1[1]) or gm.CurrentMoney
  Driver:Req_BalatroBlindEnd(true, moneychange, nil, gm.TargetScore or 0)
end

function GMSystem:Balatro_BlindEndLose(Param1, Param2)
  local sm = self:_GetBalatroSM()
  if not sm then
    return
  end
  local Driver = sm:GetLogicDriver()
  if not Driver or not Driver.Controller then
    return
  end
  local gm = Driver.Controller.GameManager
  local moneychange = tonumber(Param1[1]) or gm.CurrentMoney
  Driver:Req_BalatroBlindEnd(false, moneychange, nil, Driver.Controller.TotalScore or 0)
end

function GMSystem:Balatro_Quit(Param1, Param2)
  local sm = self:_GetBalatroSM()
  if not sm then
    return
  end
  sm:GetLogicDriver():Req_BalatroQuit()
end

function GMSystem:Balatro_End(Param1, Param2)
  local sm = self:_GetBalatroSM()
  if not sm then
    return
  end
  sm:GetLogicDriver():Req_BalatroEnd()
end

function GMSystem:Balatro_Query(Param1, Param2)
  local sm = self:_GetBalatroSM()
  if not sm then
    return
  end
  sm:GetLogicDriver():Req_BalatroQuery()
end

function GMSystem:Balatro_PlayHand(Param1, Param2)
  local sm = self:_GetBalatroSM()
  if not sm then
    return
  end
  local indices = self:_ParseIndices(Param1[1])
  if 0 == #indices then
    return
  end
  sm:GetLogicDriver():PlayHand(indices)
end

function GMSystem:Balatro_Discard(Param1, Param2)
  local sm = self:_GetBalatroSM()
  if not sm then
    return
  end
  local indices = self:_ParseIndices(Param1[1])
  if 0 == #indices then
    return
  end
  sm:GetLogicDriver():DiscardCards(indices)
end

function GMSystem:Balatro_UseConsumable(Param1, Param2)
  local sm = self:_GetBalatroSM()
  if not sm then
    return
  end
  local consumableIndex = tonumber(Param1[1])
  if not consumableIndex then
    return
  end
  local cardIndices = self:_ParseIndices(Param1[2])
  sm:GetLogicDriver():Req_BalatroUseItem(consumableIndex, cardIndices)
end

function GMSystem:Balatro_UsePendingPlanets(Param1, Param2)
  local sm = self:_GetBalatroSM()
  if not sm then
    return
  end
  local count = tonumber(Param1[1])
  sm:GetLogicDriver():Req_UsePendingPlanets(count)
end

function GMSystem:Balatro_MoveJokerTo(Param1, Param2)
  local sm = self:_GetBalatroSM()
  if not sm then
    return
  end
  local jokerId = tonumber(Param1[1])
  local NewIndex = tonumber(Param1[2])
  sm:GetLogicDriver():GM_MoveJokerTo(jokerId, NewIndex)
end

function GMSystem:Balatro_GMAddGoldReward(Param1, Param2)
  local sm = self:_GetBalatroSM()
  if not sm then
    return
  end
  local count = tonumber(Param1[1]) or 100
  sm:GetLogicDriver():GMAddGoldReward(count)
end

function GMSystem:Balatro_ShopBuy(Param1, Param2)
  local sm = self:_GetBalatroSM()
  if not sm then
    return
  end
  local item_index = tonumber(Param1[1])
  if not item_index then
    return
  end
  sm:GetLogicDriver():Req_BalatroShopBuy(item_index)
end

function GMSystem:Balatro_ShopRefresh(Param1, Param2)
  local sm = self:_GetBalatroSM()
  if not sm then
    return
  end
  sm:GetLogicDriver():Req_BalatroShopRefresh()
end

function GMSystem:Balatro_SellItem(Param1, Param2)
  local sm = self:_GetBalatroSM()
  if not sm then
    return
  end
  local item_type = tonumber(Param1[1])
  local item_id = tonumber(Param1[2])
  if not item_type or not item_id then
    return
  end
  sm:GetLogicDriver():Req_BalatroSellItem(item_type, item_id)
end

function GMSystem:Balatro_AddDiscardsAndHandsRemaining(Param1, Param2)
  local sm = self:_GetBalatroSM()
  if not sm then
    return
  end
  local Driver = sm:GetLogicDriver()
  if not Driver or not Driver.Controller then
    return
  end
  local Discard = tonumber(Param1[1]) or 0
  local Hands = tonumber(Param1[2]) or 0
  Driver.Controller:GM_AddDiscardsAndHandsRemaining(Discard, Hands)
end

function GMSystem:Balatro_PrintStatus(Param1, Param2)
  local sm = self:_GetBalatroSM()
  if not sm then
    return
  end
  local Driver = sm:GetLogicDriver()
  if not Driver or not Driver.Controller then
    return
  end
  Driver.Controller:PrintGameStatus()
end

function GMSystem:_GetBalatroEntranceSM()
  local mod = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  return mod and mod.SubModules and mod.SubModules.BalatroEntrance or nil
end

function GMSystem:_GetBalatroPositiveInteger(Param1, GMName)
  local value = Param1 and tonumber(Param1[1]) or nil
  if not value or value <= 0 or 0 ~= value % 1 then
    _SP.Logger.LogWarn("GMSystem:%s invalid positive integer: %s", GMName, tostring(Param1 and Param1[1]))
    return nil
  end
  return value
end

function GMSystem:_BuildBalatroPassedLevelSet(entrance)
  local passedSet = {}
  for _, levelID in ipairs(entrance:GetPassedLevels() or {}) do
    local numericLevelID = tonumber(levelID)
    if numericLevelID or nil ~= levelID then
      passedSet[numericLevelID or levelID] = true
    end
  end
  return passedSet
end

function GMSystem:_FormatBalatroIDList(values)
  local result = {}
  for _, value in ipairs(values or {}) do
    result[#result + 1] = tostring(value)
  end
  return #result > 0 and table.concat(result, ",") or "-"
end

function GMSystem:_LogBalatroPlayerLevels(entrance, playerID, passedSet)
  local levels = entrance:GetLevelsByPlayerID(playerID)
  if 0 == #levels then
    _SP.Logger.LogFormat("[Balatro][Outgame][Difficulty] PlayerID=%d has no level config", playerID)
    return
  end
  for index, levelConfig in ipairs(levels) do
    local levelID = tonumber(levelConfig.ID)
    local isUnlocked = levelID and entrance:IsLevelUnlocked(levelID) or false
    local isPassed = levelID and true == passedSet[levelID] or false
    _SP.Logger.LogFormat("[Balatro][Outgame][Difficulty] PlayerID=%d index=%d level_id=%s unlocked=%s passed=%s UnlockID=%s FieldID=%s", playerID, index, tostring(levelConfig.ID), tostring(isUnlocked), tostring(isPassed), tostring(levelConfig.UnlockID), tostring(levelConfig.FieldID))
  end
end

function GMSystem:Balatro_PrintOutgameCatalog(Param1, Param2)
  local entrance = self:_GetBalatroEntranceSM()
  if not entrance then
    _SP.Logger.LogWarn("GMSystem:Balatro_PrintOutgameCatalog BalatroEntrance module not found")
    return
  end
  local runInfo = entrance:GetUnFinishedRunInfo()
  local runLevelID = runInfo and tonumber(runInfo.level_id) or nil
  local runPlayerID = runLevelID and entrance:GetPlayerIDByLevelID(runLevelID) or nil
  if runLevelID and not runPlayerID then
    _SP.Logger.LogWarn("GMSystem:Balatro_PrintOutgameCatalog unfinished run has unmapped level_id=%d", runLevelID)
  end
  _SP.Logger.LogFormat("[Balatro][Outgame] unlocked_player_ids=[%s] pass_levels=[%s] has_run=%s run_status=%s run_level_id=%s run_player_id=%s", self:_FormatBalatroIDList(entrance:GetUnlockedPlayerIDs()), self:_FormatBalatroIDList(entrance:GetPassedLevels()), tostring(nil ~= runInfo), tostring(runInfo and runInfo.run_status), tostring(runLevelID), tostring(runPlayerID))
  local passedSet = self:_BuildBalatroPassedLevelSet(entrance)
  local catalog = entrance:GetCharacterCatalog()
  _SP.Logger.LogFormat("[Balatro][Outgame] character_catalog_count=%d", #catalog)
  for index, character in ipairs(catalog) do
    local passedCount, totalCount, allPassed = entrance:GetCharacterProgress(character.PlayerID)
    _SP.Logger.LogFormat("[Balatro][Outgame][Character] index=%d PlayerID=%d CharacterID=%s Sort=%s open=%s unlocked=%s progress=%d/%d all_passed=%s", index, character.PlayerID, tostring(character.CharacterID), tostring(character.Sort), tostring(character.IsOpen), tostring(entrance:IsCharacterUnlocked(character.PlayerID)), passedCount, totalCount, tostring(allPassed))
    self:_LogBalatroPlayerLevels(entrance, character.PlayerID, passedSet)
  end
end

function GMSystem:Balatro_PrintOutgamePlayer(Param1, Param2)
  local playerID = self:_GetBalatroPositiveInteger(Param1, "Balatro_PrintOutgamePlayer")
  if not playerID then
    return
  end
  local entrance = self:_GetBalatroEntranceSM()
  if not entrance then
    _SP.Logger.LogWarn("GMSystem:Balatro_PrintOutgamePlayer BalatroEntrance module not found")
    return
  end
  local character = entrance:GetCharacterByPlayerID(playerID)
  if not character then
    _SP.Logger.LogWarn("GMSystem:Balatro_PrintOutgamePlayer PlayerID=%d is not in open character catalog", playerID)
    return
  end
  local passedCount, totalCount, allPassed = entrance:GetCharacterProgress(playerID)
  _SP.Logger.LogFormat("[Balatro][Outgame][Character] PlayerID=%d CharacterID=%s Sort=%s open=%s unlocked=%s progress=%d/%d all_passed=%s EffectName=%s EffectDesc=%s UnlockDesc=%s DeckBackIcon=%s", playerID, tostring(character.CharacterID), tostring(character.Sort), tostring(character.IsOpen), tostring(entrance:IsCharacterUnlocked(playerID)), passedCount, totalCount, tostring(allPassed), tostring(character.EffectName), tostring(character.EffectDesc), tostring(character.UnlockDesc), tostring(character.DeckBackIcon))
  self:_LogBalatroPlayerLevels(entrance, playerID, self:_BuildBalatroPassedLevelSet(entrance))
end

function GMSystem:Balatro_PrintOutgameLevel(Param1, Param2)
  local levelID = self:_GetBalatroPositiveInteger(Param1, "Balatro_PrintOutgameLevel")
  if not levelID then
    return
  end
  local entrance = self:_GetBalatroEntranceSM()
  if not entrance then
    _SP.Logger.LogWarn("GMSystem:Balatro_PrintOutgameLevel BalatroEntrance module not found")
    return
  end
  local levelType = _SP.DataManager.DBConfig.TableType.P_BalatroPVELevelTable
  local levelConfig = levelType and _SP.DataManager:GetTableRowByID(levelType, levelID) or nil
  local playerID = entrance:GetPlayerIDByLevelID(levelID)
  if not levelConfig or not playerID then
    _SP.Logger.LogWarn("GMSystem:Balatro_PrintOutgameLevel unmapped level_id=%d level_config=%s player_id=%s", levelID, tostring(nil ~= levelConfig), tostring(playerID))
    return
  end
  local character = entrance:GetCharacterByPlayerID(playerID)
  local displayIndex
  for index, config in ipairs(entrance:GetLevelsByPlayerID(playerID)) do
    if tonumber(config.ID) == levelID then
      displayIndex = index
      break
    end
  end
  local passedSet = self:_BuildBalatroPassedLevelSet(entrance)
  _SP.Logger.LogFormat("[Balatro][Outgame][Level] level_id=%d display_index=%s table_player_id=%s mapped_player_id=%d mapped_character_id=%s open=%s character_unlocked=%s level_unlocked=%s passed=%s UnlockID=%s FieldID=%s", levelID, tostring(displayIndex), tostring(levelConfig.CharacterID), playerID, tostring(character and character.CharacterID), tostring(nil ~= character), tostring(entrance:IsCharacterUnlocked(playerID)), tostring(entrance:IsLevelUnlocked(levelID)), tostring(true == passedSet[levelID]), tostring(levelConfig.UnlockID), tostring(levelConfig.FieldID))
end

function GMSystem:Balatro_GetEntranceInfo(Param1, Param2)
  local EntranceModule = _SP.ModuleManager.CurrentModule.SubModules.BalatroEntrance
  _SP.SPUtil.print_r(EntranceModule:GetUnlockFields())
end

function GMSystem:Balatro_EnterMap(Param1, Param2)
  local EntranceModule = _SP.ModuleManager.CurrentModule.SubModules.BalatroEntrance
  EntranceModule:TravelToGameScene()
end

function GMSystem:Balatro_OpenEntrance(Param1, Param2)
  _SP.SystemFunctionController:SwitchGroupByUserOperation("BalatroEntranceUI", nil, "GM")
  local GMSubmodule = _SP.ModuleManager.CurrentModule.SubModules.GMSubModule
  if GMSubmodule then
    GMSubmodule:CloseGMView()
  end
end

function GMSystem:Balatro_OpenSelection(Param1, Param2)
  _SP.SystemFunctionController:SwitchGroupByUserOperation("BalatroEntranceUI", "DifficultySelect", "GM")
  local GMSubmodule = _SP.ModuleManager.CurrentModule.SubModules.GMSubModule
  if GMSubmodule then
    GMSubmodule:CloseGMView()
  end
end

function GMSystem:_BalatroCloseGMView()
  local GMSubmodule = _SP.ModuleManager.CurrentModule.SubModules.GMSubModule
  if GMSubmodule then
    GMSubmodule:CloseGMView()
  end
end

function GMSystem:Balatro_OpenRoundStart(Param1, Param2)
  local sm = self:_GetBalatroSM()
  if not sm then
    return
  end
  sm.DataSystem:OpenRoundStart()
  self:_BalatroCloseGMView()
end

function GMSystem:Balatro_CloseRoundStart(Param1, Param2)
  local sm = self:_GetBalatroSM()
  if not sm then
    return
  end
  sm.DataSystem:CloseRoundStart()
end

function GMSystem:Balatro_OpenOpponentScore(Param1, Param2)
  local sm = self:_GetBalatroSM()
  if not sm then
    return
  end
  sm.DataSystem:OpenOpponentScore()
  self:_BalatroCloseGMView()
end

function GMSystem:Balatro_CloseOpponentScore(Param1, Param2)
  local sm = self:_GetBalatroSM()
  if not sm then
    return
  end
  sm.DataSystem:CloseOpponentScore()
end

function GMSystem:Balatro_OpenChallengeVictory(Param1, Param2)
  local sm = self:_GetBalatroSM()
  if not sm then
    return
  end
  sm.DataSystem:OpenChallengeVictory()
  self:_BalatroCloseGMView()
end

function GMSystem:Balatro_CloseChallengeVictory(Param1, Param2)
  local sm = self:_GetBalatroSM()
  if not sm then
    return
  end
  sm.DataSystem:CloseChallengeVictory()
end

function GMSystem:_GMOpenSettlement(bWin, bFirstPass)
  local data = {
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Balatro,
    LevelID = 1,
    RoundNum = 3,
    bWin = bWin,
    bFirstPass = bFirstPass and true or false,
    MaxBoxNum = 3,
    HighestScore = 12345,
    PlayedHands = {
      [6] = 5,
      [7] = 3,
      [8] = 1
    },
    JokerSlots = {
      {JokerType = 1},
      {JokerType = 2}
    },
    FirstRewardList = {
      {itemId = 770002, itemNum = 100},
      {itemId = 1, itemNum = 2000}
    }
  }
  _SP.SystemFunctionController:SwitchGroupByUserOperation("IntelSettlementUI", data, "Balatro")
  self:_BalatroCloseGMView()
end

function GMSystem:Balatro_OpenSettlement_Win(Param1, Param2)
  self:_GMOpenSettlement(true, true)
end

function GMSystem:Balatro_OpenSettlement_Lose(Param1, Param2)
  self:_GMOpenSettlement(false, false)
end

function GMSystem:Balatro_CloseSettlement(Param1, Param2)
  local mod = _SP.ModuleManager.CurrentModule
  local settlementSM = mod and mod.SubModules and mod.SubModules.IntelSettlementUI
  local sysSettlement = settlementSM and settlementSM:GetSubModuleSystem("SysSettlementUI")
  if sysSettlement and sysSettlement.ExitGroup then
    sysSettlement:ExitGroup()
  else
    _SP.Logger.LogWarn("GM Balatro_CloseSettlement: SysSettlementUI not found")
  end
end

function GMSystem:GM_TaskCameraActionInstance_ConfigTest(Param1)
  if _SP.ModuleManager.CurrentModule.SubModules.CameraActionInstanceSubModule == nil then
    _SP.Logger.LogError("GM_TaskCameraActionInstance_ConfigTest: CameraActionInstanceSubModule not found")
    return
  end
  local ConfigID = tonumber(Param1[1]) or 1
  _SP.ModuleManager.CurrentModule.SubModules.CameraActionInstanceSubModule:StartCameraActionInstance(ConfigID)
end

function GMSystem:GM_TaskCameraActionInstance_ToggleDisableUIBlackFade(Param1)
  if _SP.ModuleManager.CurrentModule.SubModules.CameraActionInstanceSubModule == nil then
    _SP.Logger.LogError("GM_TaskCameraActionInstance_ToggleDisableUIBlackFade: CameraActionInstanceSubModule not found")
    return
  end
  _SP.ModuleManager.CurrentModule.SubModules.CameraActionInstanceSubModule:GMTest_ToggleDisableUIBlackFade()
end

function GMSystem:_GetAssassinateAbilityModule()
  if _SP.ModuleManager == nil then
    _SP.Logger.LogError("GMSystem:_GetAssassinateAbilityModule: ModuleManager is nil")
    return nil
  end
  local Mod = _SP.ModuleManager:GetSubModule("AssassinateAbility")
  if nil == Mod then
    _SP.Logger.LogError("GMSystem:_GetAssassinateAbilityModule: AssassinateAbility SubModule not found (not in BigWorld?)")
    return nil
  end
  return Mod
end

function GMSystem:_GetAssassinateDebugSystem()
  local Mod = self:_GetAssassinateAbilityModule()
  if nil == Mod then
    return nil
  end
  local Sys = Mod:GetSubModuleSystem("AssassinateDebug")
  if nil == Sys then
    _SP.Logger.LogError("GMSystem:_GetAssassinateDebugSystem: AssassinateDebug system not found")
  end
  return Sys
end

local function IsAssassinateDebugEnabled(GM, Param2, bCurrent)
  if nil == Param2 then
    return false
  end
  local Text = Param2.cmdInfo and Param2.cmdInfo.Text
  local Controller = GetGMController()
  local Config = Controller and Controller.debugConfig or GM.gmDebugConfig
  local Value = Text and Config and Config[Text]
  if nil ~= Value and Value ~= (true == bCurrent) then
    return true == Value
  end
  return Param2.CheckBoxSaveValue == false
end

function GMSystem:Debug_ToggleAssassinateDraw(Param1, Param2)
  local Sys = self:_GetAssassinateDebugSystem()
  if nil == Sys then
    return
  end
  local bEnable = IsAssassinateDebugEnabled(self, Param2, Sys:IsDebugDrawEnabled())
  _SP.Logger.Log(string.format("GMSystem:Debug_ToggleAssassinateDraw, bEnable=%s", tostring(bEnable)))
  Sys:SetDebugDraw(bEnable)
end

function GMSystem:Debug_ToggleAssassinateSnapshot(Param1, Param2)
  local Sys = self:_GetAssassinateDebugSystem()
  if nil == Sys then
    return
  end
  local bEnable = IsAssassinateDebugEnabled(self, Param2, Sys:IsSnapshotDrawEnabled())
  _SP.Logger.Log(string.format("GMSystem:Debug_ToggleAssassinateSnapshot, bEnable=%s", tostring(bEnable)))
  Sys:SetSnapshotDraw(bEnable)
end

function GMSystem:Debug_AssassinateFirstCandidate(Param1, Param2)
  local Sys = self:_GetAssassinateDebugSystem()
  if nil == Sys then
    return
  end
  _SP.Logger.Log("GMSystem:Debug_AssassinateFirstCandidate invoked")
  local bOk = Sys:TriggerAssassinateOnFirstCandidate()
  if not bOk then
    _SP.Logger.LogError("GMSystem:Debug_AssassinateFirstCandidate: failed (no candidate or call failed)")
  end
end

function GMSystem:Debug_AssassinateByID(Param1, Param2)
  if nil == Param1 or nil == Param1[1] or "" == Param1[1] then
    _SP.Logger.LogError("GMSystem:Debug_AssassinateByID: NPCID is empty")
    return
  end
  local NPCID = tonumber(Param1[1])
  if nil == NPCID or NPCID <= 0 then
    _SP.Logger.LogError(string.format("GMSystem:Debug_AssassinateByID: invalid NPCID=%s", tostring(Param1[1])))
    return
  end
  local Mod = self:_GetAssassinateAbilityModule()
  if nil == Mod then
    return
  end
  _SP.Logger.Log(string.format("GMSystem:Debug_AssassinateByID, NPCID=%d", NPCID))
  local bOk, Duration = Mod:TryAssassinate(NPCID)
  if not bOk then
    _SP.Logger.LogError(string.format("GMSystem:Debug_AssassinateByID failed, NPCID=%d, Duration=%s", NPCID, tostring(Duration)))
  end
end

function GMSystem:Debug_ToggleAssassinateTrace(Param1, Param2)
  local Mod = self:_GetAssassinateAbilityModule()
  if nil == Mod then
    _SP.Logger.LogError("GMSystem:Debug_ToggleAssassinateTrace: AssassinateAbility SubModule not found")
    return
  end
  local Sys = Mod:GetSubModuleSystem("AssassinateAbility")
  if nil == Sys then
    _SP.Logger.LogError("GMSystem:Debug_ToggleAssassinateTrace: AssassinateAbility system not found")
    return
  end
  local bEnable = IsAssassinateDebugEnabled(self, Param2, Sys.bDrawDebugTrace)
  _SP.Logger.Log(string.format("GMSystem:Debug_ToggleAssassinateTrace, bEnable=%s", tostring(bEnable)))
  Sys:GM_SetDebugTrace(bEnable)
end

function GMSystem:OpenErrorCodeDialogTest()
  local GMSubmodule = _SP.ModuleManager.CurrentModule.SubModules.GMSubModule
  if GMSubmodule then
    GMSubmodule:OpenErrorCodeDialogTest()
  end
end

function GMSystem:CloseErrorCodeDialogTest()
  local GMSubmodule = _SP.ModuleManager.CurrentModule.SubModules.GMSubModule
  if GMSubmodule then
    GMSubmodule:CloseErrorCodeDialogTest()
  end
end

function GMSystem:DebugErrorCodeDialog(Param1)
  self:DebugCustomDialog(Param1)
end

function GMSystem:DebugStoreSDKErrorCodeDialog(Param1)
  local ErrorCode = tonumber(Param1[1])
  if nil == ErrorCode then
    return
  end
  local StoreUIModule = _SP.ModuleManager.CurrentModule:GetSubModule("StoreUIModule")
  if nil == StoreUIModule then
    return
  end
  local CommonSys = StoreUIModule:GetSubModuleSystem("CommonSys")
  if nil == CommonSys or nil == CommonSys.ShowPopupTipsPurchaseFailed then
    return
  end
  CommonSys:ShowPopupTipsPurchaseFailed(ErrorCode)
end

function GMSystem:DebugVersionUpdateErrorCodeDialog(Param1)
  self:DebugCustomDialog(Param1)
end

function GMSystem:DebugCustomDialog(Param1)
  local ContentIndex = tonumber(Param1[1])
  if nil == ContentIndex then
    return
  end
  local bUserStartupTable = Param1[3]
  local TitleIndex = tonumber(Param1[2])
  local Title = "\230\181\139\232\175\149\229\188\185\231\170\151"
  if nil ~= TitleIndex then
    Title = _SP.MultiLanguageManager:GetLanguageTransData(TitleIndex)
    if 1 == bUserStartupTable then
      Title = _SP.MultiLanguageManager:GetTransData(TitleIndex, _SP.MultiLanguageManager.StartUpTable)
    end
  end
  local Popup = _SP.ModuleManager.CurrentModule:GetSubModule("Popup")
  local Content = _SP.MultiLanguageManager:GetLanguageTransData(ContentIndex)
  if 1 == bUserStartupTable then
    Content = _SP.MultiLanguageManager:GetTransData(ContentIndex, _SP.MultiLanguageManager.StartUpTable)
  end
  if Popup then
    local args = {}
    args.title = Title
    args.content = Content
    args.luaObject = self
    args.isNotShowClose = true
    Popup:GetSubModuleSystem("PopupSystem"):OnOpenDialog(args)
  end
end

function GMSystem:GraphicsSettingDebugPrint()
  _SP.Logger.LogFormat("GMSystem:GraphicsSettingDebugPrint called, GraphicsSettingSystem=%s", tostring(_SP.GraphicsSettingSystem ~= nil))
  if _SP.GraphicsSettingSystem ~= nil then
    _SP.GraphicsSettingSystem:SettingDebugPrint()
  else
    _SP.Logger.LogFormat("GMSystem:GraphicsSettingDebugPrint: GraphicsSettingSystem is nil, skip")
  end
end

function GMSystem:GraphicsSettingShowOnPanel()
  if _SP.GraphicsSettingSystem == nil then
    _SP.Logger.LogFormat("GMSystem:GraphicsSettingShowOnPanel: GraphicsSettingSystem is nil, skip")
    return
  end
  local result = _SP.GraphicsSettingSystem:SettingDebugPrint()
  local device_result = _SP.GraphicsSettingSystem:DeviceDebugPrint()
  local combined = result .. [[


--- Device ---
]] .. device_result
  require("Module/CommonSubModule/SubModule_GM/Controller/c_UMG_Common_DebugPanel"):AddOrEditText({
    "GraphicsSetting",
    "Current Values",
    combined
  })
  local gm_submodule = _SP.ModuleManager.CurrentModule.SubModules.GMSubModule
  local controller = gm_submodule and gm_submodule:GetViewModel():GetWidgetLuaObject("UMG_Common_GMUI")
  if controller then
    controller:Button_DebugPanel_OnButtonClicked()
  else
    _SP.Logger.LogFormat("GMSystem:GraphicsSettingShowOnPanel: GMUI controller not found, skip open DebugPanel")
  end
end

function GMSystem:_GetSnowballAbilityModule()
  if _SP.ModuleManager == nil then
    _SP.Logger.LogError("GMSystem:_GetSnowballAbilityModule: ModuleManager is nil")
    return nil
  end
  local SnowballAbilityModule = _SP.ModuleManager:GetSubModule("SnowballAbility")
  if nil == SnowballAbilityModule then
    _SP.Logger.LogError("GMSystem:_GetSnowballAbilityModule: SnowballAbility SubModule not found")
    return nil
  end
  return SnowballAbilityModule
end

function GMSystem:GM_Snowball_EnableMode()
  local SnowballAbilityModule = self:_GetSnowballAbilityModule()
  if nil == SnowballAbilityModule then
    return
  end
  local bSucceeded, Reason = SnowballAbilityModule:TryEnterSnowball()
  if not bSucceeded then
    _SP.Logger.LogError(string.format("GMSystem:GM_Snowball_EnableMode failed, Reason=%s", tostring(Reason)))
    return
  end
  _SP.Logger.Log(string.format("GMSystem:GM_Snowball_EnableMode succeeded, Reason=%s", tostring(Reason)))
end

function GMSystem:GM_Snowball_DisableMode()
  local SnowballAbilityModule = self:_GetSnowballAbilityModule()
  if nil == SnowballAbilityModule then
    return
  end
  if not SnowballAbilityModule:TryExitSnowball() then
    _SP.Logger.LogError("GMSystem:GM_Snowball_DisableMode failed")
    return
  end
  _SP.Logger.Log("GMSystem:GM_Snowball_DisableMode succeeded")
end

function GMSystem:GM_ChallengeActivity_RequestData(Param1)
  local ChallengeActivityModule = _SP.ModuleManager.CurrentModule:GetSubModule("ChallengeActivity")
  local ActivityID = tonumber(Param1[1])
  ChallengeActivityModule:InitNetData(ActivityID)
end

function GMSystem:GM_ChallengeActivity_RequestClaimReward(Param1)
  local ChallengeActivityModule = _SP.ModuleManager.CurrentModule:GetSubModule("ChallengeActivity")
  local ActivityID = tonumber(Param1[1])
  ChallengeActivityModule:RequestClaimReward(ActivityID)
end

function GMSystem:GM_ChallengeActivity_RequestStartLevel(Param1)
  local ChallengeActivityModule = _SP.ModuleManager.CurrentModule:GetSubModule("ChallengeActivity")
  local ActivityID = tonumber(Param1[1])
  local LevelID = tonumber(Param1[2])
  ChallengeActivityModule:RequestStartLevel(ActivityID, LevelID)
end

function GMSystem:GM_ChallengeActivity_OpenMainUI(Param1)
  local ActivityID = tonumber(Param1[1])
  _SP.SystemFunctionController:SwitchMutexGroup("ActivityMainEntry", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "GM_ChallengeActivity", {ActivityID = ActivityID})
end

function GMSystem:GM_ChallengeActivity_PrintInfo(Param1)
  local ChallengeActivityModule = _SP.ModuleManager.CurrentModule:GetSubModule("ChallengeActivity")
  local ActivityID = tonumber(Param1[1])
  local ActivityData = ChallengeActivityModule:GetCommonSystem().DataStore.ActivityDataMap[ActivityID]
  if not ActivityData then
    _SP.Logger.LogWarn("[ChallengeActivity][GM] activity data is not found, ActivityID=%s", tostring(ActivityID))
    return
  end
  _SP.Logger.Log("[ChallengeActivity][GM] =========================================")
  _SP.Logger.LogFormat("[ChallengeActivity][GM] ActivityID=%s, bNetDataValid=%s", tostring(ActivityID), tostring(ActivityData.bNetDataValid))
  _SP.Logger.Log("[ChallengeActivity][GM] Level Info:")
  local LevelIDList = {}
  for LevelID in pairs(ActivityData.LevelDataMap) do
    LevelIDList[#LevelIDList + 1] = LevelID
  end
  table.sort(LevelIDList)
  if 0 == #LevelIDList then
    _SP.Logger.Log("[ChallengeActivity][GM]   (No level data)")
  else
    for _, LevelID in ipairs(LevelIDList) do
      local LevelInfo = ActivityData.LevelDataMap[LevelID]
      _SP.Logger.LogFormat("[ChallengeActivity][GM]   LevelID=%s, BestScore=%s, IndexStar={%s}, StartTime=%s", tostring(LevelInfo.LevelID), tostring(LevelInfo.BestScore), table.concat(LevelInfo.IndexStar or {}, ","), tostring(LevelInfo.StartTime))
    end
  end
  _SP.Logger.Log("[ChallengeActivity][GM] Reward Info:")
  local RewardIDList = {}
  for RewardID in pairs(ActivityData.TotalStarRewardMap) do
    RewardIDList[#RewardIDList + 1] = RewardID
  end
  table.sort(RewardIDList)
  if 0 == #RewardIDList then
    _SP.Logger.Log("[ChallengeActivity][GM]   (No reward data)")
  else
    for _, RewardID in ipairs(RewardIDList) do
      local RewardInfo = ActivityData.TotalStarRewardMap[RewardID]
      _SP.Logger.LogFormat("[ChallengeActivity][GM]   RewardID=%s, bClaimed=%s, bCompleted=%s", tostring(RewardInfo.RewardID), tostring(RewardInfo.bClaimed), tostring(RewardInfo.bCompleted))
    end
  end
  _SP.Logger.Log("[ChallengeActivity][GM] =========================================")
end

function GMSystem:GM_ProjectionPuzzle_OpenSelectionUI()
  _SP.SystemFunctionController:SwitchMutexGroup("ProjectionPuzzleMainUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "GM_ChallengeActivity", {
    ActivityID = ActivityID
  })
end

function GMSystem:GM_ProjectionPuzzle_OpenHUD()
  local ProjectionPuzzleModule = _SP.ModuleManager.CurrentModule:GetSubModule("ProjectionPuzzle")
  ProjectionPuzzleModule:GetProjectionPuzzleSystem():_SetHUDOpen(true)
end

function GMSystem:GM_ProjectionPuzzle_CloseHUD()
  local ProjectionPuzzleModule = _SP.ModuleManager.CurrentModule:GetSubModule("ProjectionPuzzle")
  ProjectionPuzzleModule:GetProjectionPuzzleSystem():_SetHUDOpen(false)
end

function GMSystem:GM_ProjectionPuzzle_OpenSettlementUI()
  _SP.SystemFunctionController:SwitchMutexGroup("ProjectionPuzzleSettlementUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "GM_ChallengeActivity", {
    ActivityID = ActivityID
  })
end

function GMSystem:GM_StartDymcicJoyStick()
  local MobileOperationModule = _SP.ModuleManager.CurrentModule:GetSubModule("MobileOperation")
  if nil == MobileOperationModule then
    return
  end
  local Handle_Lua = MobileOperationModule:GetViewModel():GetWidgetLuaObject("UMG_MobileOperation_Move_Handle")
  if Handle_Lua then
    Handle_Lua:SetIsDynamicHandle(true)
  end
end

function GMSystem:GM_StopDymcicJoyStick()
  local MobileOperationModule = _SP.ModuleManager.CurrentModule:GetSubModule("MobileOperation")
  if nil == MobileOperationModule then
    return
  end
  local Handle_Lua = MobileOperationModule:GetViewModel():GetWidgetLuaObject("UMG_MobileOperation_Move_Handle")
  if Handle_Lua then
    Handle_Lua:SetIsDynamicHandle(true)
  end
end

local function GetSocializationModuleForGM()
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local SocializationModule = CurrentModule and CurrentModule:GetSubModule("Socialization")
  if nil == SocializationModule then
    _SP.Logger.LogWarn("GMSystem:GetSocializationModuleForGM: Socialization module not found in current MainModule")
  end
  return SocializationModule
end

local function GetSocializationUIDForGM(ExecuteFunc, Param1)
  local UID = tonumber(type(Param1) == "table" and Param1[1] or nil)
  if nil == UID or UID <= 0 or UID ~= math.floor(UID) then
    _SP.Logger.LogWarn("GMSystem:%s: UID must be a positive integer", ExecuteFunc)
    return nil
  end
  return UID
end

function GMSystem:GM_SocializationUI_Open()
  _SP.SystemFunctionController:SwitchMutexGroup("SocializationUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "SocializationUI", {}, false)
end

function GMSystem:GM_SocializationUI_Close()
  local SwitchHandle = _SP.SystemFunctionController:GetActiveSwitcherHandle(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SocializationUI)
  if SwitchHandle then
    SwitchHandle:OnSystemExit()
  end
end

function GMSystem:GM_Socialization_RequestFriendList()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  SocializationModule:Request_FriendList()
  _SP.Logger.Log("[Socialization][GM] Request_FriendList called")
  self:GM_Socialization_PrintFriendList()
end

function GMSystem:_OnSocializationPSCrossPlayRestrictedVerifyChanged(bRestricted)
  self._PSCrossPlayVerifyBroadcastCount = (self._PSCrossPlayVerifyBroadcastCount or 0) + 1
  _SP.Logger.LogFormat("[Socialization][PSCrossPlay][GM] Delegate broadcast #%d restricted=%s", self._PSCrossPlayVerifyBroadcastCount, tostring(bRestricted))
end

function GMSystem:GM_Socialization_VerifyPSCrossPlayRestricted()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return false
  end
  if _SP.NetWork:IsNetMode() then
    _SP.Logger.LogWarn("[Socialization][PSCrossPlay][GM] Verification requires offline Mock mode")
    return false
  end
  local bPSPlatform = false
  if not bPSPlatform then
    SocializationModule:Request_FriendList()
    local FullCount = SocializationModule:GetFriendRelationCount()
    local InitialVisibleCount = #SocializationModule:GetInGameFriendList()
    self._PSCrossPlayVerifyBroadcastCount = 0
    local DelegateID = SocializationModule:RegisterOnPSCrossPlayRestrictedChangedDelegate(self, self._OnSocializationPSCrossPlayRestrictedVerifyChanged)
    local bApplied = SocializationModule:ApplyPSCrossPlayRestrictedSetting(true)
    local bPassed = bApplied and not SocializationModule:IsPSCrossPlayRestricted() and #SocializationModule:GetInGameFriendList() == InitialVisibleCount and InitialVisibleCount == FullCount and 0 == self._PSCrossPlayVerifyBroadcastCount
    if nil ~= DelegateID then
      SocializationModule:UnRegisterOnPSCrossPlayRestrictedChangedDelegate(DelegateID)
    end
    SocializationModule:ApplyPSCrossPlayRestrictedSetting(false)
    if bPassed then
      _SP.Logger.Log("[Socialization][PSCrossPlay][GM] PASS non-PS platform ignores setting")
    else
      _SP.Logger.LogError("[Socialization][PSCrossPlay][GM] FAIL non-PS platform isolation")
    end
    _SP.Logger.LogFormat("[Socialization][PSCrossPlay][GM] Verification result=%s full_count=%d visible=%d", tostring(bPassed), FullCount, InitialVisibleCount)
    return bPassed
  end
  SocializationModule:Request_FriendList()
  local FullCount = SocializationModule:GetFriendRelationCount()
  SocializationModule:ApplyPSCrossPlayRestrictedSetting(false)
  local DefaultVisibleCount = #SocializationModule:GetInGameFriendList()
  local bPassed = true
  if SocializationModule:IsPSCrossPlayRestricted() or DefaultVisibleCount ~= FullCount then
    bPassed = false
    _SP.Logger.LogError("[Socialization][PSCrossPlay][GM] FAIL default state: visible=%d full=%d", DefaultVisibleCount, FullCount)
  else
    _SP.Logger.Log("[Socialization][PSCrossPlay][GM] PASS default cross-play state")
  end
  self._PSCrossPlayVerifyBroadcastCount = 0
  local DelegateID = SocializationModule:RegisterOnPSCrossPlayRestrictedChangedDelegate(self, self._OnSocializationPSCrossPlayRestrictedVerifyChanged)
  SocializationModule:ApplyPSCrossPlayRestrictedSetting(true)
  local PSVisibleList = SocializationModule:GetInGameFriendList()
  if not SocializationModule:IsPSCrossPlayRestricted() or 0 == #PSVisibleList or FullCount <= #PSVisibleList then
    bPassed = false
    _SP.Logger.LogError("[Socialization][PSCrossPlay][GM] FAIL PS filtering: visible=%d full=%d", #PSVisibleList, FullCount)
  else
    for _, FriendData in ipairs(PSVisibleList) do
      if not SocializationModule:IsPSProfile(FriendData.Profile) then
        bPassed = false
        _SP.Logger.LogError("[Socialization][PSCrossPlay][GM] FAIL non-PS friend visible, uid=%s", tostring(FriendData.Profile and FriendData.Profile.UID))
        break
      end
    end
    _SP.Logger.Log("[Socialization][PSCrossPlay][GM] PASS PS friend filtering")
  end
  local FriendList = SocializationModule:GetFriendList()
  local PSFriend = FriendList[1]
  local NonPSFriend = FriendList[4]
  if not (nil ~= PSFriend and nil ~= NonPSFriend and SocializationModule:IsPSProfile(PSFriend.Profile) and not SocializationModule:IsPSProfile(NonPSFriend.Profile) and SocializationModule:CanSendFriendApply(PSFriend)) or SocializationModule:CanSendFriendApply(NonPSFriend) then
    bPassed = false
    _SP.Logger.LogError("[Socialization][PSCrossPlay][GM] FAIL platform/apply eligibility")
  else
    _SP.Logger.Log("[Socialization][PSCrossPlay][GM] PASS platform/apply eligibility")
  end
  SocializationModule:Request_SearchFriend("a")
  local SearchResultList = SocializationModule:GetFriendSearchResultList()
  if 0 == #SearchResultList or SocializationModule:CanSendFriendApply(SearchResultList[1]) then
    bPassed = false
    _SP.Logger.LogError("[Socialization][PSCrossPlay][GM] FAIL search visibility/apply separation")
  else
    _SP.Logger.Log("[Socialization][PSCrossPlay][GM] PASS search visibility/apply separation")
  end
  if self._PSCrossPlayVerifyBroadcastCount < 1 then
    bPassed = false
    _SP.Logger.LogError("[Socialization][PSCrossPlay][GM] FAIL toggle delegate broadcast")
  else
    _SP.Logger.Log("[Socialization][PSCrossPlay][GM] PASS toggle delegate broadcast")
  end
  if nil ~= DelegateID then
    SocializationModule:UnRegisterOnPSCrossPlayRestrictedChangedDelegate(DelegateID)
  end
  SocializationModule:ApplyPSCrossPlayRestrictedSetting(false)
  _SP.Logger.LogFormat("[Socialization][PSCrossPlay][GM] Verification result=%s full_count=%d ps_visible=%d search=%d", tostring(bPassed), FullCount, #PSVisibleList, #SearchResultList)
  return bPassed
end

function GMSystem:GM_Socialization_RequestFriendSettingList()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  local bAccepted = SocializationModule:Request_FriendSettingList()
  _SP.Logger.LogFormat("[Socialization][PSSetting][GM] Request setting list accepted=%s", tostring(bAccepted))
end

function GMSystem:GM_Socialization_PrintFriendSettings()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  local SettingList = SocializationModule:GetFriendSettingList()
  _SP.Logger.LogFormat("[Socialization][PSSetting][GM] cross_play=%s communication_restricted=%s count=%d", tostring(SocializationModule:IsPSCrossPlayRestricted()), tostring(SocializationModule:IsPSCommunicationRestricted()), #SettingList)
  for Index, SettingData in ipairs(SettingList) do
    _SP.Logger.LogFormat("[Socialization][PSSetting][GM] Setting[%d] setting_type=%s value=%s", Index, tostring(SettingData.setting_type), tostring(SettingData.value))
  end
end

function GMSystem:GM_Socialization_RequestFriendSettingGet(Param1)
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  local SettingType = tonumber(type(Param1) == "table" and Param1[1] or nil)
  if nil == SettingType or SettingType <= 0 or SettingType ~= math.floor(SettingType) then
    _SP.Logger.LogWarn("GMSystem:GM_Socialization_RequestFriendSettingGet: SettingType must be a positive integer")
    return
  end
  local bAccepted = SocializationModule:Request_FriendSettingGet(SettingType)
  _SP.Logger.LogFormat("[Socialization][PSSetting][GM] Request setting get type=%s accepted=%s", tostring(SettingType), tostring(bAccepted))
end

function GMSystem:GM_Socialization_SetFriendSetting(Param1)
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  local SettingType = tonumber(type(Param1) == "table" and Param1[1] or nil)
  local Value = tonumber(type(Param1) == "table" and Param1[2] or nil)
  if nil == SettingType or nil == Value then
    _SP.Logger.LogWarn("GMSystem:GM_Socialization_SetFriendSetting: SettingType and Value are required")
    return
  end
  local bApplied = SocializationModule:ApplyFriendSetting(SettingType, Value)
  _SP.Logger.LogFormat("[Socialization][Setting][GM] Apply setting type=%s value=%s applied=%s", tostring(SettingType), tostring(Value), tostring(bApplied))
  self:GM_Socialization_PrintFriendSettings()
end

function GMSystem:_UpdateFriendSettingForGM(SettingType, Value, Name)
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  local bAccepted = SocializationModule:Request_FriendSettingUpdate(SettingType, Value)
  _SP.Logger.LogFormat("[Socialization][Setting][GM] Update %s value=%s accepted=%s", Name, tostring(Value), tostring(bAccepted))
end

function GMSystem:GM_Socialization_SetAllowBeApplied(Param1)
  local Num = tonumber(type(Param1) == "table" and Param1[1] or nil)
  if nil == Num then
    return
  end
  local EnumTable = _SP.MsgEnum and _SP.MsgEnum.EnmFriendSettingType
  if nil == EnumTable then
    return
  end
  self:_UpdateFriendSettingForGM(EnumTable.FRIEND_SETTING_ALLOW_BE_APPLIED, Num > 0 and 1 or 0, "ALLOW_BE_APPLIED")
end

function GMSystem:GM_Socialization_SetRecvSysRecommend(Param1)
  local Num = tonumber(type(Param1) == "table" and Param1[1] or nil)
  if nil == Num then
    return
  end
  local EnumTable = _SP.MsgEnum and _SP.MsgEnum.EnmFriendSettingType
  if nil == EnumTable then
    return
  end
  self:_UpdateFriendSettingForGM(EnumTable.FRIEND_SETTING_RECV_SYS_RECOMMEND, Num > 0 and 1 or 0, "RECV_SYS_RECOMMEND")
end

function GMSystem:GM_Socialization_SetProfileVisibility(Param1)
  local Num = tonumber(type(Param1) == "table" and Param1[1] or nil)
  if nil == Num then
    return
  end
  local EnumTable = _SP.MsgEnum and _SP.MsgEnum.EnmFriendSettingType
  if nil == EnumTable then
    return
  end
  self:_UpdateFriendSettingForGM(EnumTable.FRIEND_SETTING_PROFILE_VISIBILITY, Num, "PROFILE_VISIBILITY")
end

function GMSystem:GM_Socialization_SetAllowChat(Param1)
  local Num = tonumber(type(Param1) == "table" and Param1[1] or nil)
  if nil == Num then
    return
  end
  local EnumTable = _SP.MsgEnum and _SP.MsgEnum.EnmFriendSettingType
  if nil == EnumTable then
    return
  end
  self:_UpdateFriendSettingForGM(EnumTable.FRIEND_SETTING_ALLOW_CHAT, Num > 0 and 1 or 0, "ALLOW_CHAT")
end

local function SetSystemDisableSourceStateForGM(Source, Param1, Name)
  local Num = tonumber(type(Param1) == "table" and Param1[1] or nil)
  if nil == Num then
    _SP.Logger.LogWarn("GMSystem:SetSystemDisableSourceStateForGM: %s value must be a number, 0 = false, non-zero = true", tostring(Name))
    return
  end
  if type(Source) ~= "number" then
    _SP.Logger.LogWarn("GMSystem:SetSystemDisableSourceStateForGM: %s source is invalid", tostring(Name))
    return
  end
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local SystemStateManager = CurrentModule and CurrentModule:GetSubModule("SystemStateObserver")
  if nil == SystemStateManager then
    _SP.Logger.LogWarn("GMSystem:SetSystemDisableSourceStateForGM: %s SystemStateObserver not found in current MainModule", tostring(Name))
    return
  end
  local Observer = SystemStateManager:GetSubModuleSystem("Observer")
  if nil == Observer then
    _SP.Logger.LogWarn("GMSystem:SetSystemDisableSourceStateForGM: %s Observer system not found", tostring(Name))
    return
  end
  local Monitor = Observer:GetMonitor(Source)
  if nil == Monitor then
    _SP.Logger.LogWarn("GMSystem:SetSystemDisableSourceStateForGM: %s Monitor is nil, Source = %d", tostring(Name), Source)
    return
  end
  local bHit = 0 ~= Num
  local bAccepted = false
  if Monitor:GetState() ~= bHit then
    Monitor:GM_ChangeState(bHit)
    bAccepted = true
  end
  _SP.Logger.LogFormat("[SystemStateObserver][GM] Set %s = %s (accepted=%s)", tostring(Name), tostring(bHit), tostring(bAccepted))
end

local function SimulateSystemDisableConditionsForGM(Param1)
  local SourceValues = type(Param1) == "table" and Param1[1] or nil
  local StateValue = tonumber(type(Param1) == "table" and Param1[2] or nil)
  if 0 ~= StateValue and 1 ~= StateValue then
    _SP.Logger.LogWarn("[SystemStateObserver][GM] DisableCondition state must be 1 (enable) or 0 (disable)")
    return
  end
  local bHit = 1 == StateValue
  if nil == SourceValues or tostring(SourceValues):match("^%s*$") then
    _SP.Logger.LogWarn("[SystemStateObserver][GM] DisableCondition source list is empty")
    return
  end
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  if nil == CurrentModule or type(CurrentModule.GetSubModule) ~= "function" then
    _SP.Logger.LogWarn("[SystemStateObserver][GM] Current MainModule is unavailable")
    return
  end
  local SystemStateManager = CurrentModule:GetSubModule("SystemStateObserver")
  if nil == SystemStateManager or "function" ~= type(SystemStateManager.GetSubModuleSystem) then
    _SP.Logger.LogWarn("[SystemStateObserver][GM] SystemStateObserver is unavailable")
    return
  end
  local Observer = SystemStateManager:GetSubModuleSystem("Observer")
  if nil == Observer then
    _SP.Logger.LogWarn("[SystemStateObserver][GM] Observer system is unavailable")
    return
  end
  local Sources = {}
  local SourceNames = {}
  local SeenSources = {}
  for SourceToken in string.gmatch(tostring(SourceValues) .. ",", "(.-),") do
    SourceToken = SourceToken:match("^%s*(.-)%s*$")
    local Source = SourceToken:match("^%d+$") and tonumber(SourceToken) or nil
    if nil == Source or Source <= 0 then
      _SP.Logger.LogWarn("[SystemStateObserver][GM] Invalid DisableCondition source value=%s", tostring(SourceToken))
      return
    end
    if not SeenSources[Source] then
      local SourceName = Observer:GetDisableSourceName(Source)
      if SourceName == tostring(Source) then
        _SP.Logger.LogWarn("[SystemStateObserver][GM] Unknown DisableCondition source value=%d", Source)
        return
      end
      local Monitor = Observer:GetMonitor(Source)
      if nil == Monitor or "function" ~= type(Monitor.GM_ChangeState) then
        _SP.Logger.LogWarn("[SystemStateObserver][GM] DisableCondition source has no usable Monitor: %s(%d)", SourceName, Source)
        return
      end
      Sources[#Sources + 1] = Source
      SourceNames[#SourceNames + 1] = SourceName
      SeenSources[Source] = true
    end
  end
  for Index, Source in ipairs(Sources) do
    SetSystemDisableSourceStateForGM(Source, {
      bHit and "1" or "0"
    }, SourceNames[Index])
  end
  _SP.Logger.LogFormat("[SystemStateObserver][GM] Set DisableCondition sources hit=%s: %s", tostring(bHit), table.concat(SourceNames, ","))
end

function GMSystem:SimulateSystemDisableConditions(Param1)
  SimulateSystemDisableConditionsForGM(Param1)
end

function GMSystem:GM_Socialization_SetSDKSocialRestricted(Param1)
  local Num = tonumber(type(Param1) == "table" and Param1[1] or nil)
  if nil == Num then
    _SP.Logger.LogWarn("GMSystem:GM_Socialization_SetSDKSocialRestricted: value must be a number, 0 = not restricted, non-zero = restricted")
    return
  end
  local UserEligibilitySystem = _SP.UserEligibilitySystem
  if nil == UserEligibilitySystem then
    _SP.Logger.LogWarn("GMSystem:GM_Socialization_SetSDKSocialRestricted: UserEligibilitySystem not found")
    return
  end
  local States = 0 ~= Num and 0 or 1
  UserEligibilitySystem:OnSocialEligibilityResult(States, "GM_Set", "GM_Set")
  _SP.Logger.LogFormat("[Socialization][SDKEligibility][GM] Set social states=%s restricted=%s", tostring(States), tostring(UserEligibilitySystem:IsSocialRestricted()))
end

function GMSystem:GM_Socialization_GetSDKSocialRestricted()
  local UserEligibilitySystem = _SP.UserEligibilitySystem
  if nil == UserEligibilitySystem then
    _SP.Logger.LogWarn("GMSystem:GM_Socialization_GetSDKSocialRestricted: UserEligibilitySystem not found")
    return
  end
  _SP.Logger.LogFormat("[Socialization][SDKEligibility][GM] social restricted=%s lastReason=%s realNameVerified=%s adultType=%s isAdult=%s", tostring(UserEligibilitySystem:IsSocialRestricted()), tostring(UserEligibilitySystem:GetLastSocialEligibilityReason()), tostring(UserEligibilitySystem:IsRealNameVerified()), tostring(UserEligibilitySystem:GetAdultType()), tostring(UserEligibilitySystem:IsAdult()))
end

function GMSystem:GM_Socialization_RequestSDKSocialRestricted()
  local UserEligibilitySystem = _SP.UserEligibilitySystem
  if nil == UserEligibilitySystem then
    _SP.Logger.LogWarn("GMSystem:GM_Socialization_RequestSDKSocialRestricted: UserEligibilitySystem not found")
    return
  end
  local bSocialAccepted = UserEligibilitySystem:_RequestSocialEligibility("GM")
  local bRealNameAccepted = UserEligibilitySystem:_RequestRealNameStatus("GM")
  _SP.Logger.LogFormat("[Socialization][SDKEligibility][GM] Request social accepted=%s realName accepted=%s", tostring(bSocialAccepted), tostring(bRealNameAccepted))
end

function GMSystem:GM_Socialization_SetServerDisable(Param1, ExtraParam, DefaultParams)
  local SystemIDParam = type(Param1) == "table" and Param1[1] or nil
  local DisableParam = type(Param1) == "table" and Param1[2] or nil
  if nil == SystemIDParam or tostring(SystemIDParam):match("^%s*$") then
    SystemIDParam = type(DefaultParams) == "table" and DefaultParams[1] or nil
  end
  if nil == DisableParam or tostring(DisableParam):match("^%s*$") then
    DisableParam = type(DefaultParams) == "table" and DefaultParams[2] or nil
  end
  local DisableValue = tonumber(DisableParam)
  if nil == SystemIDParam or tostring(SystemIDParam):match("^%s*$") then
    _SP.Logger.LogWarn("[SystemStateObserver][GM] ServerDisable system_id_list is empty")
    return
  end
  if 0 ~= DisableValue and 1 ~= DisableValue then
    _SP.Logger.LogWarn("[SystemStateObserver][GM] ServerDisable value must be 0 or 1")
    return
  end
  local SystemIDList = {}
  local SystemIDParamString = tostring(SystemIDParam)
  for SystemToken in string.gmatch(SystemIDParamString .. ",", "(.-),") do
    SystemToken = SystemToken:match("^%s*(.-)%s*$")
    local SystemID = SystemToken:match("^%d+$") and tonumber(SystemToken) or nil
    if nil == SystemID or 0 ~= SystemID % 1 then
      _SP.Logger.LogWarn("[SystemStateObserver][GM] Invalid ServerDisable system token=%s", tostring(SystemToken))
      return
    end
    SystemIDList[#SystemIDList + 1] = SystemID
  end
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  if nil == CurrentModule or type(CurrentModule.GetSubModule) ~= "function" then
    _SP.Logger.LogWarn("[SystemStateObserver][GM] Current MainModule is unavailable")
    return
  end
  local SystemStateObserver = CurrentModule:GetSubModule("SystemStateObserver")
  if nil == SystemStateObserver or "function" ~= type(SystemStateObserver.GetSubModuleSystem) then
    _SP.Logger.LogWarn("[SystemStateObserver][GM] SystemStateObserver is unavailable")
    return
  end
  local ServerDisableList = SystemStateObserver:GetSubModuleSystem("ServerDisableList")
  if nil == ServerDisableList or "function" ~= type(ServerDisableList.SetServerDisableSystems) then
    _SP.Logger.LogWarn("[SystemStateObserver][GM] ServerDisableList system is unavailable")
    return
  end
  local bDisable = 1 == DisableValue
  local bAccepted = ServerDisableList:SetServerDisableSystems(SystemIDList, bDisable)
  _SP.Logger.LogFormat("[SystemStateObserver][GM] Set ServerDisable system_id_list=%s disable=%s accepted=%s", table.concat(SystemIDList, ","), tostring(bDisable), tostring(bAccepted))
end

function GMSystem:GM_Socialization_GetPSCrossPlayRestricted()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  _SP.Logger.LogFormat("[Socialization][PSSetting][GM] PS cross play restricted=%s", tostring(SocializationModule:IsPSCrossPlayRestricted()))
end

function GMSystem:GM_Socialization_SetPSCrossPlayRestricted(Param1)
  local Num = tonumber(type(Param1) == "table" and Param1[1] or nil)
  if nil == Num then
    _SP.Logger.LogWarn("GMSystem:GM_Socialization_SetPSCrossPlayRestricted: value must be a number, 0 = false, non-zero = true")
    return
  end
  local bRestricted = 0 ~= Num
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  local bAccepted = SocializationModule:Request_SetPSCrossPlayRestrictedSetting(bRestricted)
  _SP.Logger.LogFormat("[Socialization][PSSetting][GM] Update PS cross play restricted=%s accepted=%s", tostring(bRestricted), tostring(bAccepted))
end

function GMSystem:GM_Socialization_GetPSCommunicationRestricted()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  _SP.Logger.LogFormat("[Socialization][PSSetting][GM] PS communication restricted=%s", tostring(SocializationModule:IsPSCommunicationRestricted()))
end

function GMSystem:GM_Socialization_RequestPSCommunicationRestricted()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  local bAccepted = SocializationModule:Request_PSCommunicationRestrictionStatus()
  _SP.Logger.LogFormat("[Socialization][PSSetting][GM] Query PS communication restriction accepted=%s", tostring(bAccepted))
end

function GMSystem:GM_Socialization_SetPSCommunicationRestricted(Param1)
  local Num = tonumber(type(Param1) == "table" and Param1[1] or nil)
  if nil == Num then
    _SP.Logger.LogWarn("GMSystem:GM_Socialization_SetPSCommunicationRestricted: value must be a number, 0 = false, non-zero = true")
    return
  end
  local bRestricted = 0 ~= Num
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  local bAccepted = SocializationModule:Request_SetPSCommunicationRestricted(bRestricted)
  _SP.Logger.LogFormat("[Socialization][PSSetting][GM] Update PS communication restricted=%s accepted=%s", tostring(bRestricted), tostring(bAccepted))
end

function GMSystem:GM_Socialization_ApplyPSCommunicationRestricted(Param1)
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  local Num = tonumber(type(Param1) == "table" and Param1[1] or nil)
  if nil == Num then
    _SP.Logger.LogWarn("GMSystem:GM_Socialization_ApplyPSCommunicationRestricted: value must be a number, 0 = false, non-zero = true")
    return
  end
  local bRestricted = 0 ~= Num
  local bApplied = SocializationModule:ApplyPSCommunicationRestrictedState(bRestricted)
  _SP.Logger.LogFormat("[Socialization][PSSetting][GM] Apply local PS communication restricted=%s applied=%s", tostring(bRestricted), tostring(bApplied))
end

function GMSystem:GM_Socialization_GetPSListSyncOnBlacklistChanged()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  _SP.Logger.LogFormat("[Socialization][PSSetting][GM] PSListSyncOnBlacklistChanged=%s", tostring(SocializationModule:GetPSListSyncOnBlacklistChanged()))
end

function GMSystem:GM_Socialization_SetPSListSyncOnBlacklistChanged(Param1)
  local Num = tonumber(type(Param1) == "table" and Param1[1] or nil)
  if nil == Num then
    _SP.Logger.LogWarn("GMSystem:GM_Socialization_SetPSListSyncOnBlacklistChanged: value must be a number, 0 = false, non-zero = true")
    return
  end
  local bEnabled = 0 ~= Num
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  local bAccepted = SocializationModule:SetPSListSyncOnBlacklistChanged(bEnabled)
  _SP.Logger.LogFormat("[Socialization][PSSetting][GM] Set PSListSyncOnBlacklistChanged=%s accepted=%s", tostring(bEnabled), tostring(bAccepted))
end

function GMSystem:GM_Socialization_PrintFriendList()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  local FriendList = SocializationModule:GetFriendList()
  _SP.Logger.LogFormat("[Socialization][GM] FriendList count=%d", #FriendList)
  for Index, FriendData in ipairs(FriendList) do
    _SP.Logger.LogFormat("[Socialization][GM] Friend[%d] %s", Index, FriendData:__tostring())
  end
end

function GMSystem:GM_Socialization_RequestBlacklist()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  SocializationModule:Request_Blacklist()
  _SP.Logger.Log("[Socialization][GM] Request_Blacklist called")
  self:GM_Socialization_PrintBlacklist()
end

function GMSystem:GM_Socialization_PrintBlacklist()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  local Blacklist = SocializationModule:GetBlacklist()
  _SP.Logger.LogFormat("[Socialization][GM] Blacklist count=%d", #Blacklist)
  for Index, BlacklistData in ipairs(Blacklist) do
    _SP.Logger.LogFormat("[Socialization][GM] Blacklist[%d] %s", Index, BlacklistData:GetDebugString())
  end
end

function GMSystem:GM_Socialization_RequestReceivedFriendApplyList()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  SocializationModule:Request_ReceivedFriendApplyList()
  _SP.Logger.Log("[Socialization][GM] Request_ReceivedFriendApplyList called")
  self:GM_Socialization_PrintReceivedFriendApplyList()
end

function GMSystem:GM_Socialization_PrintReceivedFriendApplyList()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  local ReceivedApplyList = SocializationModule:GetReceivedFriendApplyList()
  _SP.Logger.LogFormat("[Socialization][GM] ReceivedFriendApplyList count=%d", #ReceivedApplyList)
  for Index, ApplyData in ipairs(ReceivedApplyList) do
    _SP.Logger.LogFormat("[Socialization][GM] ReceivedApply[%d] %s", Index, ApplyData:__tostring())
  end
end

function GMSystem:GM_Socialization_RequestSentFriendApplyList()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  SocializationModule:Request_SentFriendApplyList()
  _SP.Logger.Log("[Socialization][GM] Request_SentFriendApplyList called")
  self:GM_Socialization_PrintSentFriendApplyList()
end

function GMSystem:GM_Socialization_PrintSentFriendApplyList()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  local SentApplyList = SocializationModule:GetSentFriendApplyList()
  _SP.Logger.LogFormat("[Socialization][GM] SentFriendApplyList count=%d", #SentApplyList)
  for Index, ApplyData in ipairs(SentApplyList) do
    _SP.Logger.LogFormat("[Socialization][GM] SentApply[%d] %s", Index, ApplyData:__tostring())
  end
end

function GMSystem:GM_Socialization_FilterFriendList(Param1)
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  local Keyword = type(Param1) == "table" and Param1[1] or nil
  if nil ~= Keyword then
    Keyword = tostring(Keyword)
  end
  local FilteredFriendList = SocializationModule:FilterFriendList(Keyword)
  _SP.Logger.LogFormat("[Socialization][GM] FilterFriendList keyword=%s count=%d", tostring(Keyword), #FilteredFriendList)
  for Index, FriendData in ipairs(FilteredFriendList) do
    _SP.Logger.LogFormat("[Socialization][GM] FilteredFriend[%d] %s", Index, FriendData:__tostring())
  end
end

function GMSystem:GM_Socialization_SearchFriend(Param1)
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  local Keyword = type(Param1) == "table" and Param1[1] or nil
  if nil ~= Keyword then
    Keyword = tostring(Keyword)
  end
  SocializationModule:Request_SearchFriend(Keyword)
  _SP.Logger.LogFormat("[Socialization][GM] Request_SearchFriend called, keyword=%s", tostring(Keyword))
  self:GM_Socialization_PrintFriendSearchResult()
end

function GMSystem:GM_Socialization_PrintFriendSearchResult()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  local SearchResultList = SocializationModule:GetFriendSearchResultList()
  _SP.Logger.LogFormat("[Socialization][GM] FriendSearchResult count=%d", #SearchResultList)
  for Index, SearchResultData in ipairs(SearchResultList) do
    _SP.Logger.LogFormat("[Socialization][GM] SearchResult[%d] %s", Index, SearchResultData:__tostring())
  end
end

function GMSystem:GM_Socialization_ApplyFriend(Param1)
  local SocializationModule = GetSocializationModuleForGM()
  local UID = GetSocializationUIDForGM("GM_Socialization_ApplyFriend", Param1)
  if nil == SocializationModule or nil == UID then
    return
  end
  SocializationModule:Request_ApplyFriend(UID)
  _SP.Logger.LogFormat("[Socialization][GM] Request_ApplyFriend called, UID=%s", tostring(UID))
  self:GM_Socialization_PrintSentFriendApplyList()
end

function GMSystem:GM_Socialization_AcceptFriendApply(Param1)
  local SocializationModule = GetSocializationModuleForGM()
  local UID = GetSocializationUIDForGM("GM_Socialization_AcceptFriendApply", Param1)
  if nil == SocializationModule or nil == UID then
    return
  end
  SocializationModule:Request_HandleFriendApply({UID}, true)
  _SP.Logger.LogFormat("[Socialization][GM] Request_HandleFriendApply called, UID=%s, bAccept=true", tostring(UID))
  self:GM_Socialization_PrintReceivedFriendApplyList()
  self:GM_Socialization_PrintSentFriendApplyList()
  self:GM_Socialization_PrintFriendList()
end

function GMSystem:GM_Socialization_RejectFriendApply(Param1)
  local SocializationModule = GetSocializationModuleForGM()
  local UID = GetSocializationUIDForGM("GM_Socialization_RejectFriendApply", Param1)
  if nil == SocializationModule or nil == UID then
    return
  end
  SocializationModule:Request_HandleFriendApply({UID}, false)
  _SP.Logger.LogFormat("[Socialization][GM] Request_HandleFriendApply called, UID=%s, bAccept=false", tostring(UID))
  self:GM_Socialization_PrintReceivedFriendApplyList()
end

function GMSystem:GM_Socialization_RemoveFriend(Param1)
  local SocializationModule = GetSocializationModuleForGM()
  local UID = GetSocializationUIDForGM("GM_Socialization_RemoveFriend", Param1)
  if nil == SocializationModule or nil == UID then
    return
  end
  SocializationModule:Request_RemoveFriend(UID)
  _SP.Logger.LogFormat("[Socialization][GM] Request_RemoveFriend called, UID=%s", tostring(UID))
  self:GM_Socialization_PrintFriendList()
end

function GMSystem:GM_Socialization_UpdateFriendRemarkName(Param1)
  local SocializationModule = GetSocializationModuleForGM()
  local UID = GetSocializationUIDForGM("GM_Socialization_UpdateFriendRemarkName", Param1)
  if nil == SocializationModule or nil == UID then
    return
  end
  local RemarkName = type(Param1) == "table" and Param1[2] or nil
  if nil == RemarkName then
    _SP.Logger.LogWarn("GMSystem:GM_Socialization_UpdateFriendRemarkName: RemarkName is required")
    return
  end
  RemarkName = tostring(RemarkName)
  SocializationModule:Request_UpdateFriendRemarkName(UID, RemarkName)
  _SP.Logger.LogFormat("[Socialization][GM] Request_UpdateFriendRemarkName called, UID=%s, RemarkName=%s", tostring(UID), RemarkName)
  self:GM_Socialization_PrintFriendList()
end

function GMSystem:GM_Socialization_AddToBlacklist(Param1)
  local SocializationModule = GetSocializationModuleForGM()
  local UID = GetSocializationUIDForGM("GM_Socialization_AddToBlacklist", Param1)
  if nil == SocializationModule or nil == UID then
    return
  end
  SocializationModule:Request_AddToBlacklist(UID)
  _SP.Logger.LogFormat("[Socialization][GM] Request_AddToBlacklist called, UID=%s", tostring(UID))
  self:GM_Socialization_PrintFriendList()
  self:GM_Socialization_PrintBlacklist()
end

function GMSystem:GM_Socialization_RemoveFromBlacklist(Param1)
  local SocializationModule = GetSocializationModuleForGM()
  local UID = GetSocializationUIDForGM("GM_Socialization_RemoveFromBlacklist", Param1)
  if nil == SocializationModule or nil == UID then
    return
  end
  SocializationModule:Request_RemoveFromBlacklist(UID)
  _SP.Logger.LogFormat("[Socialization][GM] Request_RemoveFromBlacklist called, UID=%s", tostring(UID))
  self:GM_Socialization_PrintBlacklist()
end

function GMSystem:GM_Socialization_RequestRecommendFriendList()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  SocializationModule:Request_RecommendFriendList()
  _SP.Logger.LogFormat("[Socialization][GM] Request_RecommendFriendList called, remaining=%s", tostring(SocializationModule:GetRecommendRefreshRemaining()))
  local RecommendedFriendList = SocializationModule:GetRecommendedFriendList()
  _SP.Logger.LogFormat("[Socialization][GM] RecommendedFriendList count=%d", #RecommendedFriendList)
  for Index, RecommendedData in ipairs(RecommendedFriendList) do
    _SP.Logger.LogFormat("[Socialization][GM] RecommendedFriend[%d] %s", Index, RecommendedData:__tostring())
  end
end

function GMSystem:_OnSocializationFriendRelationQueryResult(bSuccess, RelationList, ErrorCode)
  local SocializationModule = GetSocializationModuleForGM()
  if nil ~= SocializationModule and nil ~= self._FriendRelationQueryGMDelegateID then
    SocializationModule:UnRegisterOnFriendRelationQueryResultDelegate(self._FriendRelationQueryGMDelegateID)
  end
  self._FriendRelationQueryGMDelegateID = nil
  if not bSuccess then
    _SP.Logger.LogFormat("[Socialization][GM] QueryFriendRelation failed, error_code=%s", tostring(ErrorCode))
    return
  end
  for Index, RelationData in ipairs(RelationList or {}) do
    _SP.Logger.LogFormat("[Socialization][GM] FriendRelation[%d] uid=%s flag=%s", Index, tostring(RelationData.uid), tostring(RelationData.flag))
  end
  if 0 == #(RelationList or {}) then
    _SP.Logger.Log("[Socialization][GM] QueryFriendRelation result is empty")
  end
end

function GMSystem:GM_Socialization_QueryFriendRelation(Param1)
  local SocializationModule = GetSocializationModuleForGM()
  local UID = GetSocializationUIDForGM("GM_Socialization_QueryFriendRelation", Param1)
  if nil == SocializationModule or nil == UID then
    return
  end
  if nil ~= self._FriendRelationQueryGMDelegateID then
    SocializationModule:UnRegisterOnFriendRelationQueryResultDelegate(self._FriendRelationQueryGMDelegateID)
    self._FriendRelationQueryGMDelegateID = nil
  end
  self._FriendRelationQueryGMDelegateID = SocializationModule:RegisterOnFriendRelationQueryResultDelegate(self, self._OnSocializationFriendRelationQueryResult)
  local bRequested = SocializationModule:Request_QueryFriendRelation({UID})
  _SP.Logger.LogFormat("[Socialization][GM] QueryFriendRelation called, UID=%s, requested=%s", tostring(UID), tostring(bRequested))
  if not bRequested and nil ~= self._FriendRelationQueryGMDelegateID then
    SocializationModule:UnRegisterOnFriendRelationQueryResultDelegate(self._FriendRelationQueryGMDelegateID)
    self._FriendRelationQueryGMDelegateID = nil
  end
end

local function LogSocializationPSNDataList(LogPrefix, List)
  for Index, Data in ipairs(List) do
    local DebugString = Data.GetDebugString and Data:GetDebugString() or tostring(Data)
    _SP.Logger.LogFormat("[Socialization][PSN][GM] %s[%d] %s", LogPrefix, Index, DebugString)
  end
end

function GMSystem:GM_Socialization_PSNMockLoadDefault()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  local bLoaded = SocializationModule:Mock_LoadDefaultPSNData()
  _SP.Logger.LogFormat("[Socialization][PSN][GM] Mock_LoadDefaultPSNData accepted=%s", tostring(bLoaded))
end

function GMSystem:GM_Socialization_PSNRequestFriendList()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  local bRequested = SocializationModule:Request_PSFriendList()
  _SP.Logger.LogFormat("[Socialization][PSN][GM] Request_PSFriendList accepted=%s", tostring(bRequested))
end

function GMSystem:GM_Socialization_PSNPrintFriendList()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  local FriendList = SocializationModule:GetPSFriendList()
  _SP.Logger.LogFormat("[Socialization][PSN][GM] FriendList ready=%s dirty=%s count=%d", tostring(SocializationModule:IsPSFriendListReady()), tostring(SocializationModule:IsPSFriendListDirty()), #FriendList)
  LogSocializationPSNDataList("Friend", FriendList)
end

function GMSystem:GM_Socialization_PSNRequestBlacklist()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  local bRequested = SocializationModule:Request_PSBlacklist()
  _SP.Logger.LogFormat("[Socialization][PSN][GM] Request_PSBlacklist accepted=%s", tostring(bRequested))
end

function GMSystem:GM_Socialization_PSNPrintBlacklist()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  local Blacklist = SocializationModule:GetPSBlacklist()
  _SP.Logger.LogFormat("[Socialization][PSN][GM] Blacklist ready=%s dirty=%s count=%d", tostring(SocializationModule:IsPSBlacklistReady()), tostring(SocializationModule:IsPSBlacklistDirty()), #Blacklist)
  LogSocializationPSNDataList("Blacklist", Blacklist)
end

function GMSystem:GM_Socialization_PSNNotifyFriendChanged()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  local bNotified = SocializationModule:Mock_NotifyPSNChanged("friend")
  _SP.Logger.LogFormat("[Socialization][PSN][GM] NotifyPSNFriendChanged accepted=%s ready=%s dirty=%s", tostring(bNotified), tostring(SocializationModule:IsPSFriendListReady()), tostring(SocializationModule:IsPSFriendListDirty()))
end

function GMSystem:GM_Socialization_PSNNotifyBlacklistChanged()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  local bNotified = SocializationModule:Mock_NotifyPSNChanged("blacklist")
  _SP.Logger.LogFormat("[Socialization][PSN][GM] NotifyPSNBlacklistChanged accepted=%s ready=%s dirty=%s", tostring(bNotified), tostring(SocializationModule:IsPSBlacklistReady()), tostring(SocializationModule:IsPSBlacklistDirty()))
end

function GMSystem:GM_Socialization_PSNBatch()
  _SP.NetWork:SetPackageDebug(true)
  _SP.NetWork:SetBodyDebug(true)
  _SP.NetWork:SetHighPackLog(true)
  self:StopAllGuide({})
  _SP.Logger.LogFormat("[Socialization][PSN][GM] Batch applied: PackageDebug=%s BodyDebug=%s HighPackLog=true StopAllGuide=true", tostring(_SP.NetWork.LogPackageInfo), tostring(_SP.NetWork.LogPackageBodyInfo))
end

local CHAT_GM_MESSAGE_TYPE_TEXT = 1
local CHAT_GM_MESSAGE_TYPE_EMOJI = 2

function GMSystem:GM_Socialization_ChatOpenUI()
  _SP.SystemFunctionController:SwitchMutexGroup("ChatUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "ChatUI", {}, false)
end

local function GetSocializationRoleIDForGM(ExecuteFunc, Param1)
  local RoleID = tonumber(type(Param1) == "table" and Param1[1] or nil)
  if nil == RoleID or RoleID <= 0 or RoleID ~= math.floor(RoleID) then
    _SP.Logger.LogWarn("GMSystem:%s: RoleID must be a positive integer", ExecuteFunc)
    return nil
  end
  return RoleID
end

local function LogSocializationChatRequest(Action, bAccepted, RoleID)
  _SP.Logger.LogFormat("[Socialization][Chat][GM] %s accepted=%s RoleID=%s", Action, tostring(bAccepted), tostring(RoleID))
end

function GMSystem:GM_Socialization_ChatRequestConversationList()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  local bAccepted = SocializationModule:Request_ChatConversationList()
  LogSocializationChatRequest("Request_ChatConversationList", bAccepted, nil)
end

function GMSystem:GM_Socialization_ChatPrintConversationList()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  local ConversationList = SocializationModule:GetChatConversationList()
  _SP.Logger.LogFormat("[Socialization][Chat][GM] ConversationList ready=%s count=%d", tostring(SocializationModule:IsChatConversationListReady()), #ConversationList)
  for Index, ConversationData in ipairs(ConversationList) do
    _SP.Logger.LogFormat("[Socialization][Chat][GM] Conversation[%d] %s", Index, ConversationData:GetDebugString())
  end
end

function GMSystem:GM_Socialization_ChatPrintConfig()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  _SP.Logger.LogFormat("[Socialization][Chat][GM] Config TextLengthLimit=%s InitialHistoryMessageCount=%s HistoryPageMessageCount=%s SendCooldown=%s PullCooldown=%s", tostring(SocializationModule:GetChatTextLengthLimit()), tostring(SocializationModule:GetInitialHistoryMessageCount()), tostring(SocializationModule:GetHistoryPageMessageCount()), tostring(SocializationModule:GetSendMessageCooldownSeconds()), tostring(SocializationModule:GetPullMessageCooldownSeconds()))
end

function GMSystem:GM_Socialization_ChatPrintMessages(Param1)
  local SocializationModule = GetSocializationModuleForGM()
  local RoleID = GetSocializationRoleIDForGM("GM_Socialization_ChatPrintMessages", Param1)
  if nil == SocializationModule or nil == RoleID then
    return
  end
  local MessageList = SocializationModule:GetChatMessageList(RoleID)
  _SP.Logger.LogFormat("[Socialization][Chat][GM] MessageList RoleID=%s count=%d has_more=%s send_cd=%s pull_cd=%s", tostring(RoleID), #MessageList, tostring(SocializationModule:GetChatHistoryHasMore(RoleID)), tostring(SocializationModule:GetSendMessageCooldownRemaining(RoleID)), tostring(SocializationModule:GetPullMessageCooldownRemaining(RoleID)))
  for Index, MessageData in ipairs(MessageList) do
    _SP.Logger.LogFormat("[Socialization][Chat][GM] Message[%d] %s", Index, MessageData:GetDebugString())
  end
end

function GMSystem:_GetHomesteadModuleForGM()
  local current_module = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  return current_module and current_module:GetSubModule("Homestead") or nil
end

function GMSystem:GM_HouseFurnitureGet(Param1)
  local module = self:_GetHomesteadModuleForGM()
  local accepted = nil ~= module and module:GetHouseFurniture(tonumber(Param1 and Param1[1])) or false
  _SP.Logger.Log("GM HouseFurniture Get accepted=%s", tostring(accepted))
end

function GMSystem:GM_HouseFurniturePrintThreeLevel(Param1)
  local module = self:_GetHomesteadModuleForGM()
  local house_id = tonumber(Param1 and Param1[1])
  local data = nil ~= module and module:GetHouseFurnitureSnapshot(house_id) or nil
  if nil == data then
    _SP.Logger.LogWarn("Homestead furniture data is not ready")
    return
  end
  _SP.Logger.Log(string.format("GM HouseFurniture ThreeLevel HouseID=%s Placements=%s Inventory=%s", tostring(house_id), _SP.SPUtil.print_r_dump(data.placements or {}), _SP.SPUtil.print_r_dump(data.inventory or {})))
end

function GMSystem:GM_HouseFurniturePrintTwoLevel(Param1)
  local module = self:_GetHomesteadModuleForGM()
  local position_id = tonumber(Param1 and Param1[1])
  if nil == module or nil == position_id or position_id <= 0 then
    _SP.Logger.LogWarn("Homestead furniture two-level GM requires a valid PositionID")
    return
  end
  local slot_path = {}
  for path_id in string.gmatch(tostring(Param1 and Param1[2] or ""), "[^,>/]+") do
    local slot_id = tonumber(path_id)
    if nil == slot_id or slot_id <= 0 or 0 ~= slot_id % 1 then
      _SP.Logger.LogWarn("GM HouseFurniture invalid SlotPath")
      return
    end
    slot_path[#slot_path + 1] = slot_id
  end
  local data = module:GetFurnitureAttachedCandidates(position_id, slot_path)
  if nil == data then
    _SP.Logger.LogWarn("Homestead furniture attached candidates are unavailable PositionID=%s SlotPath=%s", tostring(position_id), tostring(Param1 and Param1[2] or ""))
    return
  end
  _SP.Logger.Log(string.format("GM HouseFurniture TwoLevel PositionID=%s SlotPath=%s Data=%s", tostring(position_id), tostring(Param1 and Param1[2] or ""), _SP.SPUtil.print_r_dump(data)))
end

function GMSystem:GM_HouseFurniturePrint(Param1)
  self:GM_HouseFurniturePrintThreeLevel(Param1)
end

function GMSystem:GM_HouseFurnitureReplace(Param1)
  local module = self:_GetHomesteadModuleForGM()
  if nil == module then
    return
  end
  local target_path = {}
  local path_text = tostring(Param1 and Param1[3] or "")
  for path_id in string.gmatch(path_text, "[^,>/]+") do
    local attached_id = tonumber(path_id)
    if nil == attached_id or attached_id <= 0 or 0 ~= attached_id % 1 then
      _SP.Logger.LogWarn("GM HouseFurniture invalid TargetPath")
      return
    end
    target_path[#target_path + 1] = attached_id
  end
  local accepted = module:ReplaceHouseFurniture(tonumber(Param1 and Param1[1]), target_path, tonumber(Param1 and Param1[2]))
  _SP.Logger.Log("GM HouseFurniture Replace accepted=%s", tostring(accepted))
end

function GMSystem:GM_HouseFurniturePrintRooms(Param1)
  local module = self:_GetHomesteadModuleForGM()
  local house_id = tonumber(Param1 and Param1[1])
  local rooms = nil ~= module and module:GetHouseFurnitureRooms(house_id) or nil
  if nil == rooms then
    _SP.Logger.LogWarn("Homestead furniture rooms are unavailable HouseID=%s", tostring(house_id))
    return
  end
  _SP.Logger.Log("GM HouseFurniture Rooms HouseID=%s Data=%s", tostring(house_id), _SP.SPUtil.print_r_dump(rooms))
end

function GMSystem:GM_HouseFurniturePrintSlots(Param1)
  local module = self:_GetHomesteadModuleForGM()
  local room_id = tonumber(Param1 and Param1[1])
  local slots = nil ~= module and module:GetHouseFurnitureSlots(room_id) or nil
  if nil == slots then
    _SP.Logger.LogWarn("Homestead furniture slots are unavailable RoomID=%s", tostring(room_id))
    return
  end
  _SP.Logger.Log("GM HouseFurniture Slots RoomID=%s Data=%s", tostring(room_id), _SP.SPUtil.print_r_dump(slots))
end

function GMSystem:GM_HouseFurniturePrintCandidates(Param1)
  local module = self:_GetHomesteadModuleForGM()
  local position_id = tonumber(Param1 and Param1[1])
  local candidates = nil ~= module and module:GetSlotFurnitureCandidates(position_id) or nil
  if nil == candidates then
    _SP.Logger.LogWarn("Homestead furniture candidates are unavailable PositionID=%s", tostring(position_id))
    return
  end
  _SP.Logger.Log("GM HouseFurniture Candidates PositionID=%s Data=%s", tostring(position_id), _SP.SPUtil.print_r_dump(candidates))
end

function GMSystem:GM_HouseFurnitureCameraInit()
  local module = self:_GetHomesteadModuleForGM()
  local accepted = nil ~= module and module:InitHomesteadCamera() or false
  _SP.Logger.Log("GM HouseFurniture CameraInit accepted=%s", tostring(accepted))
end

function GMSystem:GM_HouseFurnitureCameraMove(Param1)
  local module = self:_GetHomesteadModuleForGM()
  local position_id = tonumber(Param1 and Param1[1])
  local bBlackScreen = 1 == tonumber(Param1 and Param1[2])
  local accepted = nil ~= module and module:MoveCameraToSlot(position_id, bBlackScreen) or false
  _SP.Logger.Log("GM HouseFurniture CameraMove PositionID=%s BlackScreen=%s accepted=%s", tostring(position_id), tostring(bBlackScreen), tostring(accepted))
end

function GMSystem:GM_HouseFurnitureCameraRelease()
  local module = self:_GetHomesteadModuleForGM()
  if nil ~= module then
    module:ReleaseHomesteadCamera()
  end
  _SP.Logger.Log("GM HouseFurniture CameraRelease")
end

local function ParseHouseFurnitureGMPath(path_text)
  local path = {}
  for path_id in string.gmatch(tostring(path_text or ""), "[^,>/]+") do
    local slot_id = tonumber(path_id)
    if nil == slot_id or slot_id <= 0 or 0 ~= slot_id % 1 then
      _SP.Logger.LogWarn("GM HouseFurniture invalid SlotPath: %s", tostring(path_text))
      return nil
    end
    path[#path + 1] = slot_id
  end
  return path
end

function GMSystem:GM_HouseFurniturePreviewBegin(Param1)
  local module = self:_GetHomesteadModuleForGM()
  local room_id = tonumber(Param1 and Param1[1])
  if nil ~= module and nil == room_id then
    local rooms = module:GetHouseFurnitureRooms(module:GetCurrentInteriorHouseID())
    room_id = nil ~= rooms and nil ~= rooms[1] and rooms[1].AreaId or nil
  end
  local accepted = nil ~= module and module:BeginFurniturePreviewSession(room_id) or false
  _SP.Logger.Log("GM HouseFurniture PreviewBegin RoomID=%s accepted=%s", tostring(room_id), tostring(accepted))
end

function GMSystem:GM_HouseFurniturePreviewFurniture(Param1)
  local module = self:_GetHomesteadModuleForGM()
  local position_id = tonumber(Param1 and Param1[1])
  local furniture_id = tonumber(Param1 and Param1[2])
  local accepted = nil ~= module and module:PreviewFurniture(position_id, furniture_id) or false
  _SP.Logger.Log("GM HouseFurniture PreviewFurniture PositionID=%s FurnitureID=%s accepted=%s", tostring(position_id), tostring(furniture_id), tostring(accepted))
end

function GMSystem:GM_HouseFurniturePreviewAttachment(Param1)
  local module = self:_GetHomesteadModuleForGM()
  local position_id = tonumber(Param1 and Param1[1])
  local decoration_item_id = tonumber(Param1 and Param1[2])
  local container_slot_id = tonumber(Param1 and Param1[3])
  local attachment_item_id = tonumber(Param1 and Param1[4])
  local accepted = nil ~= module and module:PreviewAttachmentContent(position_id, decoration_item_id, container_slot_id, attachment_item_id) or false
  _SP.Logger.Log("GM HouseFurniture PreviewAttachment PositionID=%s accepted=%s", tostring(position_id), tostring(accepted))
end

function GMSystem:GM_HouseFurniturePreviewSwitchSlot(Param1)
  local module = self:_GetHomesteadModuleForGM()
  local position_id = tonumber(Param1 and Param1[1])
  local slot_path = ParseHouseFurnitureGMPath(Param1 and Param1[2])
  if nil == slot_path then
    return
  end
  local accepted = nil ~= module and module:SwitchFurniturePreviewSlot(position_id, slot_path) or false
  _SP.Logger.Log("GM HouseFurniture PreviewSwitchSlot PositionID=%s accepted=%s", tostring(position_id), tostring(accepted))
end

function GMSystem:GM_HouseFurniturePreviewSwitchRoom(Param1)
  local module = self:_GetHomesteadModuleForGM()
  local room_id = tonumber(Param1 and Param1[1])
  local accepted = nil ~= module and module:SwitchFurniturePreviewRoom(room_id) or false
  _SP.Logger.Log("GM HouseFurniture PreviewSwitchRoom RoomID=%s accepted=%s", tostring(room_id), tostring(accepted))
end

function GMSystem:GM_HouseFurniturePreviewEnd()
  local module = self:_GetHomesteadModuleForGM()
  local accepted = nil ~= module and module:EndFurniturePreviewSession() or false
  _SP.Logger.Log("GM HouseFurniture PreviewEnd accepted=%s", tostring(accepted))
end

function GMSystem:GM_HouseFurnitureGetItemID(Param1)
  local module = self:_GetHomesteadModuleForGM()
  local furniture_id = tonumber(Param1 and Param1[1])
  local item_id = nil ~= module and module:GetFurnitureItemID(furniture_id) or nil
  _SP.Logger.Log("GM HouseFurniture GetItemID FurnitureID=%s ItemID=%s", tostring(furniture_id), tostring(item_id))
end

function GMSystem:GM_HouseFurnitureAddLocal(Param1)
  local current_module = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local fake_module = current_module and current_module:GetSubModule("FakeNetWork")
  local fake_system = fake_module and fake_module:GetSubModuleSystem("HouseFurniture")
  local accepted = nil ~= fake_system and fake_system:AddLocalFurniture(tonumber(Param1 and Param1[1]), tonumber(Param1 and Param1[2])) or false
  _SP.Logger.Log("GM HouseFurniture AddLocal(\228\187\133\230\156\172\229\156\176) accepted=%s", tostring(accepted))
end

function GMSystem:GM_HouseFurnitureUsagePlayGScenario(Param1)
  local module = self:_GetHomesteadModuleForGM()
  local character_id = tonumber(Param1 and Param1[1])
  local slot_id = tonumber(Param1 and Param1[2])
  local furniture_item_id = tonumber(Param1 and Param1[3])
  module.HomesteadFurnitureUsage.CurrentHomeDecorationActionSlotID = slot_id
  module.HomesteadFurnitureUsage.CurrentHomeDecorationActionItemID = furniture_item_id
  module:OnFurnitureUsageCharacterSelected(character_id)
end

function GMSystem:GM_HomesteadStartInviteCharacter(Param1)
  local module = self:_GetHomesteadModuleForGM()
  local character_id = tonumber(Param1 and Param1[1])
  module.HomesteadGuestSystem:StartInvitationGuest({character_id})
end

function GMSystem:GM_HomesteadStopInviteCharacter(Param1)
  local module = self:_GetHomesteadModuleForGM()
  module.HomesteadGuestSystem:StopInvitationGuest()
end

function GMSystem:GM_HomesteadCreateCharacter(Param1)
  local module = self:_GetHomesteadModuleForGM()
  local character_id = tonumber(Param1 and Param1[1])
  local slot_id = tonumber(Param1 and Param1[2])
  module.HomesteadGuestSystem:CreateGuestCharacter(slot_id, character_id)
end

function GMSystem:GM_Socialization_ChatCreateConversation(Param1)
  local SocializationModule = GetSocializationModuleForGM()
  local RoleID = GetSocializationRoleIDForGM("GM_Socialization_ChatCreateConversation", Param1)
  if nil == SocializationModule or nil == RoleID then
    return
  end
  local bAccepted = SocializationModule:Request_CreateChatConversation(RoleID)
  LogSocializationChatRequest("Request_CreateChatConversation", bAccepted, RoleID)
end

function GMSystem:GM_Socialization_ChatDeleteConversation(Param1)
  local SocializationModule = GetSocializationModuleForGM()
  local RoleID = GetSocializationRoleIDForGM("GM_Socialization_ChatDeleteConversation", Param1)
  if nil == SocializationModule or nil == RoleID then
    return
  end
  local bAccepted = SocializationModule:Request_DeleteChatConversation(RoleID)
  LogSocializationChatRequest("Request_DeleteChatConversation", bAccepted, RoleID)
end

function GMSystem:GM_Socialization_ChatRequestInitialMessages(Param1)
  local SocializationModule = GetSocializationModuleForGM()
  local RoleID = GetSocializationRoleIDForGM("GM_Socialization_ChatRequestInitialMessages", Param1)
  if nil == SocializationModule or nil == RoleID then
    return
  end
  local bAccepted = SocializationModule:Request_InitialChatMessageList(RoleID)
  LogSocializationChatRequest("Request_InitialChatMessageList", bAccepted, RoleID)
end

function GMSystem:GM_Socialization_ChatRequestOlderMessages(Param1)
  local SocializationModule = GetSocializationModuleForGM()
  local RoleID = GetSocializationRoleIDForGM("GM_Socialization_ChatRequestOlderMessages", Param1)
  if nil == SocializationModule or nil == RoleID then
    return
  end
  local bAccepted = SocializationModule:Request_OlderChatMessageList(RoleID)
  LogSocializationChatRequest("Request_OlderChatMessageList", bAccepted, RoleID)
end

function GMSystem:GM_Socialization_ChatSendText(Param1)
  local SocializationModule = GetSocializationModuleForGM()
  local RoleID = GetSocializationRoleIDForGM("GM_Socialization_ChatSendText", Param1)
  if nil == SocializationModule or nil == RoleID then
    return
  end
  local Content = type(Param1) == "table" and Param1[2] or nil
  if nil == Content or tostring(Content) == "" then
    _SP.Logger.LogWarn("GMSystem:GM_Socialization_ChatSendText: Content is required")
    return
  end
  Content = tostring(Content)
  local bAccepted = SocializationModule:Request_SendChatText(RoleID, Content)
  LogSocializationChatRequest("Request_SendChatText", bAccepted, RoleID)
end

function GMSystem:GM_Socialization_ChatBatchSendText(Param1)
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule or type(Param1) ~= "table" then
    return false, 0
  end
  return SocializationModule:GM_BatchSendChatText(Param1[1], Param1[2], Param1[3])
end

function GMSystem:GM_Socialization_ChatSendEmoji(Param1)
  local SocializationModule = GetSocializationModuleForGM()
  local RoleID = GetSocializationRoleIDForGM("GM_Socialization_ChatSendEmoji", Param1)
  if nil == SocializationModule or nil == RoleID then
    return
  end
  local EmojiID = tonumber(type(Param1) == "table" and Param1[2] or nil)
  if nil == EmojiID or EmojiID <= 0 or EmojiID ~= math.floor(EmojiID) then
    _SP.Logger.LogWarn("GMSystem:GM_Socialization_ChatSendEmoji: EmojiID must be a positive integer")
    return
  end
  local bAccepted = SocializationModule:Request_SendChatEmoji(RoleID, EmojiID)
  LogSocializationChatRequest("Request_SendChatEmoji", bAccepted, RoleID)
end

function GMSystem:GM_Socialization_ChatClearUnread(Param1)
  local SocializationModule = GetSocializationModuleForGM()
  local RoleID = GetSocializationRoleIDForGM("GM_Socialization_ChatClearUnread", Param1)
  if nil == SocializationModule or nil == RoleID then
    return
  end
  local bAccepted = SocializationModule:Request_ClearChatUnread(RoleID)
  LogSocializationChatRequest("Request_ClearChatUnread", bAccepted, RoleID)
end

function GMSystem:GM_Socialization_ChatMockLoadDefault(Param1)
  local SocializationModule = GetSocializationModuleForGM()
  local RoleID = GetSocializationRoleIDForGM("GM_Socialization_ChatMockLoadDefault", Param1)
  if nil == SocializationModule or nil == RoleID then
    return
  end
  local bAccepted = SocializationModule:Mock_LoadDefaultChatData(RoleID)
  LogSocializationChatRequest("Mock_LoadDefaultChatData", bAccepted, RoleID)
end

function GMSystem:GM_Socialization_ChatMockPushMessage(Param1)
  local SocializationModule = GetSocializationModuleForGM()
  local RoleID = GetSocializationRoleIDForGM("GM_Socialization_ChatMockPushMessage", Param1)
  if nil == SocializationModule or nil == RoleID then
    return
  end
  local MessageType = tonumber(type(Param1) == "table" and Param1[2] or nil)
  if nil == MessageType or MessageType ~= math.floor(MessageType) or MessageType ~= CHAT_GM_MESSAGE_TYPE_TEXT and MessageType ~= CHAT_GM_MESSAGE_TYPE_EMOJI then
    _SP.Logger.LogWarn("GMSystem:GM_Socialization_ChatMockPushMessage: MsgType must be 1 (text) or 2 (emoji)")
    return
  end
  local MessageValue = type(Param1) == "table" and Param1[3] or nil
  if MessageType == CHAT_GM_MESSAGE_TYPE_TEXT then
    if nil == MessageValue or tostring(MessageValue) == "" then
      _SP.Logger.LogWarn("GMSystem:GM_Socialization_ChatMockPushMessage: Content is required for text")
      return
    end
    local bAccepted = SocializationModule:Mock_NotifyIncomingChatText(RoleID, tostring(MessageValue))
    LogSocializationChatRequest("Mock_PushIncomingChatText", bAccepted, RoleID)
    return
  end
  local EmojiID = tonumber(MessageValue)
  if nil == EmojiID or EmojiID <= 0 or EmojiID ~= math.floor(EmojiID) then
    _SP.Logger.LogWarn("GMSystem:GM_Socialization_ChatMockPushMessage: EmojiID must be a positive integer")
    return
  end
  local bAccepted = SocializationModule:Mock_NotifyIncomingChatEmoji(RoleID, EmojiID)
  LogSocializationChatRequest("Mock_PushIncomingChatEmoji", bAccepted, RoleID)
end

function GMSystem:GM_Socialization_ChatMockNotifyText(Param1)
  local SocializationModule = GetSocializationModuleForGM()
  local RoleID = GetSocializationRoleIDForGM("GM_Socialization_ChatMockNotifyText", Param1)
  if nil == SocializationModule or nil == RoleID then
    return
  end
  local Content = type(Param1) == "table" and Param1[2] or nil
  if nil == Content or tostring(Content) == "" then
    _SP.Logger.LogWarn("GMSystem:GM_Socialization_ChatMockNotifyText: Content is required")
    return
  end
  local bAccepted = SocializationModule:Mock_NotifyIncomingChatText(RoleID, tostring(Content))
  LogSocializationChatRequest("Mock_NotifyIncomingChatText", bAccepted, RoleID)
end

function GMSystem:GM_Socialization_ChatMockNotifyEmoji(Param1)
  local SocializationModule = GetSocializationModuleForGM()
  local RoleID = GetSocializationRoleIDForGM("GM_Socialization_ChatMockNotifyEmoji", Param1)
  if nil == SocializationModule or nil == RoleID then
    return
  end
  local EmojiID = tonumber(type(Param1) == "table" and Param1[2] or nil)
  if nil == EmojiID or EmojiID <= 0 or EmojiID ~= math.floor(EmojiID) then
    _SP.Logger.LogWarn("GMSystem:GM_Socialization_ChatMockNotifyEmoji: EmojiID must be a positive integer")
    return
  end
  local bAccepted = SocializationModule:Mock_NotifyIncomingChatEmoji(RoleID, EmojiID)
  LogSocializationChatRequest("Mock_NotifyIncomingChatEmoji", bAccepted, RoleID)
end

function GMSystem:GM_Socialization_ChatMockClear()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  local bAccepted = SocializationModule:Mock_ClearChatData()
  LogSocializationChatRequest("Mock_ClearChatData", bAccepted, nil)
end

function GMSystem:GM_Socialization_ReportPrintConfig()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  SocializationModule:GM_PrintReportConfig()
end

function GMSystem:GM_Socialization_ReportPrintState()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  SocializationModule:GM_PrintReportState()
end

function GMSystem:GM_Socialization_ReportPrintEvidenceCandidates(Param1)
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  SocializationModule:GM_PrintReportEvidenceCandidates(Param1)
end

function GMSystem:GM_Socialization_ReportSetMockTransport(Param1)
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  SocializationModule:GM_SetReportMockTransport(Param1)
end

function GMSystem:GM_Socialization_ReportSubmit(Param1)
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  SocializationModule:GM_SubmitReport(Param1)
end

function GMSystem:GM_Socialization_ShowPSPlayerProfile(Param1)
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  local TargetAccountId = type(Param1) == "table" and Param1[1] or nil
  if type(TargetAccountId) ~= "string" or "" == TargetAccountId then
    _SP.Logger.LogWarn("GMSystem:GM_Socialization_ShowPSPlayerProfile: PSN AccountId must be a non-empty string")
    return
  end
  return SocializationModule:ShowPSPlayerProfile(TargetAccountId)
end

function GMSystem:GM_Profile_PrintDefaultElementIDs()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  local EnmGender = _SP.MsgEnum.EnmGender
  local PlayerProfile = SocializationModule:GetPlayerProfile()
  local LocalGender = nil ~= PlayerProfile and PlayerProfile.Gender or EnmGender.ENM_GENDER_INVALID
  _SP.Logger.LogFormat("[Socialization][Profile][GM] local_gender=%s", tostring(LocalGender))
  _SP.Logger.LogFormat("[Socialization][Profile][GM] default_head_icon male=%s female=%s unset=%s", tostring(SocializationModule:GetDefaultHeadIconID(EnmGender.ENM_GENDER_MALE)), tostring(SocializationModule:GetDefaultHeadIconID(EnmGender.ENM_GENDER_FEMALE)), tostring(SocializationModule:GetDefaultHeadIconID(EnmGender.ENM_GENDER_INVALID)))
  _SP.Logger.LogFormat("[Socialization][Profile][GM] default_head_frame=%s default_title=%s default_decoration=%s", tostring(SocializationModule:GetDefaultHeadFrameID()), tostring(SocializationModule:GetDefaultTitleID()), tostring(SocializationModule:GetDefaultDecorationID()))
end

function GMSystem:GM_Profile_PrintDefaultHeadIconID(Param1)
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  local Gender = tonumber(type(Param1) == "table" and Param1[1] or nil)
  if nil == Gender then
    Gender = _SP.MsgEnum.EnmGender.ENM_GENDER_INVALID
  end
  _SP.Logger.LogFormat("[Socialization][Profile][GM] default_head_icon gender=%s -> id=%s", tostring(Gender), tostring(SocializationModule:GetDefaultHeadIconID(Gender)))
end

function GMSystem:GM_Profile_PrintLocalGender()
  local SocializationModule = GetSocializationModuleForGM()
  if nil == SocializationModule then
    return
  end
  local PlayerProfile = SocializationModule:GetPlayerProfile()
  local ProfileGender = nil ~= PlayerProfile and PlayerProfile.Gender or nil
  local PlayerInfo = _SP.NetWork:GetPlayerInfo()
  local NetGender = nil ~= PlayerInfo and PlayerInfo.gender or nil
  _SP.Logger.LogFormat("[Socialization][Profile][GM] uid=%s profile_gender=%s net_gender=%s default_head_icon=%s", tostring(SocializationModule:GetPlayerUID()), tostring(ProfileGender), tostring(NetGender), tostring(SocializationModule:GetDefaultHeadIconID(ProfileGender)))
end

function GMSystem:DebtTest_GetModule()
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local DebtModule = CurrentModule and CurrentModule:GetSubModule("Debt")
  if nil == DebtModule then
    _SP.Logger.LogError("[Debt] GMSystem:DebtTest Debt submodule not found in current main module")
  end
  return DebtModule
end

function GMSystem:DebtTest_TurnOn(Param1)
  local DebtModule = self:DebtTest_GetModule()
  if nil == DebtModule then
    return
  end
  local Money = tonumber(Param1 and Param1[1])
  local Time = tonumber(Param1 and Param1[2])
  DebtModule:SetDebtState(true, {DebtMoney = Money, RemainingTime = Time})
  _SP.Logger.Log(string.format("[Debt] GMSystem:DebtTest turn ON bDebt=true DebtMoney=%s RemainingTime=%s (broadcasted)", tostring(Money), tostring(Time)))
end

function GMSystem:DebtTest_TurnOff()
  local DebtModule = self:DebtTest_GetModule()
  if nil == DebtModule then
    return
  end
  DebtModule:SetDebtState(false)
  _SP.Logger.Log("[Debt] GMSystem:DebtTest turn OFF bDebt=false (broadcasted)")
end

function GMSystem:DebtTest_Dump()
  local DebtModule = self:DebtTest_GetModule()
  if nil == DebtModule then
    return
  end
  local Data = DebtModule:GetDebtData() or {}
  _SP.Logger.Log(string.format("[Debt] GMSystem:DebtTest current IsDebt=%s DebtMoney=%s RemainingTime=%s", tostring(DebtModule:IsDebt()), tostring(Data.DebtMoney), tostring(Data.RemainingTime)))
end

function GMSystem:DebtTest_CheckDebt()
  local DebtModule = self:DebtTest_GetModule()
  if nil == DebtModule then
    return
  end
  local bChecked = DebtModule:CheckDebt()
  _SP.Logger.Log("[Debt] GMSystem:DebtTest CheckDebt called, return=" .. tostring(bChecked) .. " (bDebt=" .. tostring(DebtModule:IsDebt()) .. ")")
end

function GMSystem:GMCVar_ToggleDefaultAttackInfoDamage(Param1, Param2)
  local CVarName = "SP.AttackInfo.GMUseDefaultDamage"
  local bEnable = not Param2 or Param2.CheckBoxSaveValue ~= true
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), CVarName .. (bEnable and " 1" or " 0"))
  local Text = Param2 and Param2.cmdInfo and Param2.cmdInfo.Text
  self.currentCheckBoxValue = self.currentCheckBoxValue or {}
  if Text then
    self.currentCheckBoxValue[Text] = bEnable
  end
  _SP.Logger.Log(string.format("[GM][AttackInfo] UseDefaultDamage=%s", tostring(bEnable)))
end

function GMSystem:_GetNewspaperSystemForGM()
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local NewspaperModule = CurrentModule and CurrentModule:GetSubModule("Newspaper")
  local NewspaperSystem = NewspaperModule and NewspaperModule.SubSystems and NewspaperModule.SubSystems.Newspaper
  if nil == NewspaperSystem then
    _SP.Logger.LogWarn("[Newspaper][GM] Newspaper System is unavailable in current MainModule")
  end
  return NewspaperSystem
end

function GMSystem:GM_NewspaperUI_Open()
  _SP.SystemFunctionController:SwitchMutexGroup("NewspaperMainUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "NewspaperMainUI", {}, false)
end

function GMSystem:GM_NewspaperUI_Close()
  local SwitchHandle = _SP.SystemFunctionController:GetActiveSwitcherHandle(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.NewspaperMainUI)
  if SwitchHandle then
    SwitchHandle:OnSystemExit()
  end
end

function GMSystem:GM_NewspaperHistoryUI_Open()
  _SP.SystemFunctionController:SwitchMutexGroup("NewspaperHistoryUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "NewspaperHistoryUI", {}, false)
end

function GMSystem:GM_Newspaper_DumpState()
  local NewspaperSystem = self:_GetNewspaperSystemForGM()
  if nil == NewspaperSystem then
    return false
  end
  return NewspaperSystem:GM_DumpState()
end

function GMSystem:GM_Newspaper_InspectHistory(Param)
  local NewspaperSystem = self:_GetNewspaperSystemForGM()
  if nil == NewspaperSystem then
    return false
  end
  local HistoryIndex = type(Param) == "table" and Param[1] or Param
  return NewspaperSystem:GM_InspectHistory(HistoryIndex)
end

function GMSystem:GM_Newspaper_ValidateConfig()
  local NewspaperSystem = self:_GetNewspaperSystemForGM()
  if nil == NewspaperSystem then
    return false
  end
  return NewspaperSystem:GM_ValidateConfig()
end

function GMSystem:GM_Newspaper_RequestAllData()
  local NewspaperSystem = self:_GetNewspaperSystemForGM()
  if nil == NewspaperSystem then
    return false
  end
  return NewspaperSystem:GM_RequestAllData()
end

function GMSystem:GM_Newspaper_InspectNPCFlow()
  local NewspaperSystem = self:_GetNewspaperSystemForGM()
  if nil == NewspaperSystem then
    return false
  end
  return NewspaperSystem:GM_InspectNPCFlow()
end

function GMSystem:GM_Newspaper_RefreshNPCFlow()
  local NewspaperSystem = self:_GetNewspaperSystemForGM()
  if nil == NewspaperSystem then
    return false
  end
  return NewspaperSystem:GM_RefreshNPCFlow()
end

function GMSystem:GM_Newspaper_ClearNPCFlow()
  local NewspaperSystem = self:_GetNewspaperSystemForGM()
  if nil == NewspaperSystem then
    return false
  end
  return NewspaperSystem:GM_ClearNPCFlow()
end

function GMSystem:GM_Newspaper_PutMessage(Param)
  if type(Param) ~= "table" then
    _SP.Logger.LogWarn("[Newspaper][GM] PutMessage expects slot and message ID parameters")
    return false
  end
  local NewspaperSystem = self:_GetNewspaperSystemForGM()
  if nil == NewspaperSystem then
    return false
  end
  return NewspaperSystem:GM_PutMessage(Param[1], Param[2])
end

function GMSystem:GM_Newspaper_PublishRandom()
  local NewspaperSystem = self:_GetNewspaperSystemForGM()
  if nil == NewspaperSystem then
    return false
  end
  return NewspaperSystem:GM_PublishRandom()
end

function GMSystem:GM_Newspaper_ClearComposition()
  local NewspaperSystem = self:_GetNewspaperSystemForGM()
  if nil == NewspaperSystem then
    return false
  end
  return NewspaperSystem:GM_ClearComposition()
end

function GMSystem:GM_Newspaper_AddRandomMessage()
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local FakeNet = CurrentModule and CurrentModule:GetSubModule("FakeNetWork")
  local FakeNewspaper = FakeNet and FakeNet:GetSubModuleSystem("Newspaper")
  if nil == FakeNewspaper or nil == FakeNewspaper.AddRandomMessage then
    _SP.Logger.LogWarn("[Newspaper][GM] random add message is only available in the navigation test fake net")
    return false
  end
  return FakeNewspaper:AddRandomMessage()
end

function GMSystem:GM_TextMask_Reveal(Param)
  local TextMaskModule = _SP.ModuleManager.CurrentModule:GetSubModule("TextMask")
  local MaskIDStringList = _SP.SPUtil.split(Param and Param[1] or "", ",")
  local MaskIDList = {}
  local MaskIDLogList = {}
  for Index = 1, #MaskIDStringList do
    local MaskID = tonumber(MaskIDStringList[Index])
    if nil == MaskID then
      _SP.Logger.LogWarnFormat("[TextMask][GM] reveal invalid MaskIDList=%s", tostring(Param and Param[1]))
      return
    end
    MaskIDList[#MaskIDList + 1] = MaskID
    MaskIDLogList[#MaskIDLogList + 1] = tostring(MaskID)
  end
  local bAccepted = TextMaskModule:ReqTextMaskReveal(MaskIDList)
  _SP.Logger.LogFormat("[TextMask][GM] reveal ids=[%s] accepted=%s", table.concat(MaskIDLogList, ","), tostring(bAccepted))
end

function GMSystem:GM_TextMask_QueryRevealedIDs()
  local TextMaskModule = _SP.ModuleManager.CurrentModule:GetSubModule("TextMask")
  local bAccepted = TextMaskModule:ReqTextMaskRevealedIDList()
  _SP.Logger.LogFormat("[TextMask][GM] query revealed IDs accepted=%s", tostring(bAccepted))
end

function GMSystem:GM_TextMask_QueryUnlockConditionTexts(Param)
  local MaskID = tonumber(Param and Param[1])
  if nil == MaskID or MaskID <= 0 or 0 ~= MaskID % 1 then
    _SP.Logger.LogWarnFormat("[TextMask][GM] query unlock condition texts invalid MaskID=%s", tostring(Param and Param[1]))
    return
  end
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local TextMaskModule = CurrentModule and CurrentModule:GetSubModule("TextMask")
  if nil == TextMaskModule then
    _SP.Logger.LogWarn("[TextMask][GM] TextMask is unavailable in current MainModule")
    return
  end
  local TextInfos = TextMaskModule:GetUnlockConditionTextsByMaskID(MaskID)
  _SP.Logger.LogFormat("[TextMask][GM] unlock condition texts MaskID=%s count=%d", tostring(MaskID), #TextInfos)
  for Index, TextInfo in ipairs(TextInfos) do
    _SP.Logger.LogFormat("[TextMask][GM] unlock condition text index=%d TransID=%d text=%s", Index, TextInfo.TransID, TextInfo.Text)
  end
end

function GMSystem:_GetFollowRewardModuleForGM()
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local FollowRewardModule = CurrentModule and CurrentModule:GetSubModule("FollowReward")
  if nil == FollowRewardModule then
    _SP.Logger.LogWarn("[FollowReward][GM] FollowReward is unavailable in current MainModule")
  end
  return FollowRewardModule
end

function GMSystem:GM_FollowReward_OpenFollowReward()
  _SP.SystemFunctionController:SwitchGroupByUserOperation("FollowRewardUI")
end

function GMSystem:GM_FollowReward_DumpState()
  local FollowRewardModule = self:_GetFollowRewardModuleForGM()
  if nil == FollowRewardModule then
    return
  end
  local CurrentProgress, TotalProgress = FollowRewardModule:GetProgress()
  _SP.Logger.LogFormat("[FollowReward][GM] progress=%d/%d", CurrentProgress, TotalProgress)
  local ChannelList = FollowRewardModule:GetFollowChannelList()
  for Index = 1, #ChannelList do
    local ChannelConfig = ChannelList[Index]
    _SP.Logger.LogFormat("[FollowReward][GM] channel id=%d name_id=%s followed=%s url=%s", ChannelConfig.ID, tostring(ChannelConfig.NameID), tostring(FollowRewardModule:IsFollowed(ChannelConfig.ID)), tostring(ChannelConfig.URL))
  end
  local TierList = FollowRewardModule:GetRewardTierList()
  for Index = 1, #TierList do
    local TierConfig = TierList[Index]
    _SP.Logger.LogFormat("[FollowReward][GM] tier id=%d drop=%d claimable=%s claimed=%s", TierConfig.ID, TierConfig.DropID, tostring(FollowRewardModule:IsRewardClaimable(TierConfig.ID)), tostring(FollowRewardModule:IsRewardClaimed(TierConfig.ID)))
  end
end

function GMSystem:GM_FollowReward_RequestState()
  local FollowRewardModule = self:_GetFollowRewardModuleForGM()
  if nil == FollowRewardModule then
    return
  end
  local bAccepted = FollowRewardModule:RequestFollowRewardState()
  _SP.Logger.LogFormat("[FollowReward][GM] request state accepted=%s", tostring(bAccepted))
end

function GMSystem:GM_FollowReward_Report(Param)
  local FollowRewardModule = self:_GetFollowRewardModuleForGM()
  if nil == FollowRewardModule then
    return
  end
  local ChannelID = tonumber(type(Param) == "table" and Param[1] or Param)
  local ChannelConfig = ChannelID and FollowRewardModule:GetFollowChannelByID(ChannelID) or nil
  if nil == ChannelConfig then
    _SP.Logger.LogWarnFormat("[FollowReward][GM] report channel not in current list, id=%s", tostring(ChannelID))
    return
  end
  UE.USPUIFunctionLibrary.LaunchURLByHeSDK(ChannelConfig.URL)
  local bAccepted = FollowRewardModule:ReportFollow(ChannelID, true)
  _SP.Logger.LogFormat("[FollowReward][GM] report id=%s accepted=%s", tostring(ChannelID), tostring(bAccepted))
end

function GMSystem:GM_FollowReward_Claim(Param)
  local FollowRewardModule = self:_GetFollowRewardModuleForGM()
  if nil == FollowRewardModule then
    return
  end
  local TierID = tonumber(type(Param) == "table" and Param[1] or Param)
  if nil == TierID then
    _SP.Logger.LogWarn("[FollowReward][GM] claim missing tier ID")
    return
  end
  local bAccepted = FollowRewardModule:RequestClaimRewards({TierID})
  _SP.Logger.LogFormat("[FollowReward][GM] claim tier=%s accepted=%s", tostring(TierID), tostring(bAccepted))
end

function GMSystem:DistrictSewer_Debug_Draw(Param1)
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.WPSewerRegion.ToggleDrawSewerRegionState")
end

function GMSystem:DistrictSewer_Debug_LoadPOI(Param1)
  local WorldID = tonumber(Param1 and Param1[1])
  local InstanceSystemModule = _SP.ModuleManager.CurrentModule:GetSubModule("InstanceSystemModule")
  if nil ~= WorldID and 0 ~= WorldID then
    InstanceSystemModule:UpdateDataLinker(UE.ESPInstanceDataType.Static, UE.ESPLESystemType.ScenarioEditMode, WorldID, false)
  end
end

function GMSystem:DistrictSewer_Debug_LoadGI(Param1, Param2)
  local TODSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPTODSystem.StaticClass())
  if nil == TODSystem then
    return
  end
  TODSystem:SetProbeGIAdditionalDataLayerState(0, true)
end

function GMSystem:DistrictSewer_Debug_UnLoadGI(Param1, Param2)
  local TODSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPTODSystem.StaticClass())
  if nil == TODSystem then
    return
  end
  TODSystem:SetProbeGIAdditionalDataLayerState(0, false)
end

function GMSystem:DistrictSewer_Debug_UnLoadWP_Range(Param1, Param2)
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "wp.Runtime.OverrideRuntimeSpatialHashLoadingRange -grid=0 -range=0")
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "wp.Runtime.OverrideRuntimeSpatialHashLoadingRange -grid=1 -range=0")
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "wp.Runtime.OverrideRuntimeSpatialHashLoadingRange -grid=2 -range=0")
end

function GMSystem:DistrictSewer_Debug_LoadWP_Range(Param1, Param2)
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "wp.Runtime.OverrideRuntimeSpatialHashLoadingRange -grid=0 -range=-1")
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "wp.Runtime.OverrideRuntimeSpatialHashLoadingRange -grid=1 -range=-1")
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "wp.Runtime.OverrideRuntimeSpatialHashLoadingRange -grid=2 -range=-1")
end

function GMSystem:DistrictSewer_Debug_UnLoadWP_TargetGrid(Param1, Param2)
  local StreamingSourceManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPStreamingSourceManager.StaticClass())
  if nil == StreamingSourceManager then
    return
  end
  local NameArray = UE.TArray(UE.FName)
  NameArray:Add("ProbeGIUnderground")
  StreamingSourceManager:SetSPPlayerControllerStreamingSourcesTargetGrids(NameArray)
end

function GMSystem:DistrictSewer_Debug_LoadWP_TargetGrid(Param1, Param2)
  local StreamingSourceManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPStreamingSourceManager.StaticClass())
  if nil == StreamingSourceManager then
    return
  end
  StreamingSourceManager:ResetSPPlayerControllerStreamingSourcesTargetGrids()
end

require("Global.GlobalSystem.GMTool.GM_CVarHandlers")(GMSystem)
require("Global.GlobalSystem.GMTool.GM_AudioHandlers")(GMSystem)
require("Global.GlobalSystem.GMTool.GM_MediaHandlers")(GMSystem)
require("Global.GlobalSystem.GMTool.GM_TaskActionHandlers")(GMSystem)
require("Global.GlobalSystem.GMTool.GM_HomeDecorationHandlers")(GMSystem)
require("Global.GlobalSystem.GMTool.GM_InstanceSystemHandlers")(GMSystem)
return GMSystem
