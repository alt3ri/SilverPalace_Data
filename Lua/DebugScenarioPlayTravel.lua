local M = {}
local Util = require("Module/CommonSubModule/SubModule_GM/DebugModule/ScenarioPlay/DebugScenarioPlayUtil")
local JUMP_WAIT_SECONDS = 60
local TRANSMIT_WAIT_SECONDS = 90
local DUNGEON_TEAM_WAIT_SECONDS = 2
local PREPARE_POLL_INTERVAL = 0.5
local PLAY_IDLE_WAIT_SECONDS = 20
local GetScenarioSys = Util.GetScenarioSys
local PREPARE_STATE_IDLE = Util.PREPARE_STATE_IDLE
local PREPARE_STATE_PREPARING = Util.PREPARE_STATE_PREPARING
local PREPARE_STATE_READY = Util.PREPARE_STATE_READY
local HasValidPos = Util.HasValidPos
local ToWorldId = Util.ToWorldId
local IsWorldMap = Util.IsWorldMap
local ToJumpMap = Util.ToJumpMap
local GetFallbackParentWorld = Util.GetFallbackParentWorld
local IsDungeonWorld = Util.IsDungeonWorld
local GetEntryKey = Util.GetEntryKey
local FormatEntryLog = Util.FormatEntryLog

local function GetTaskMap()
  return require("Module/CommonSubModule/SubModule_GM/DebugModule/ScenarioPlay/DebugScenarioPlayCatalog")
end

function M:ResetPrepareState()
  self:ClearTeleportWait()
  self:UnbindPrepareDelegate()
  if self.StopStageLoadWait then
    self:StopStageLoadWait()
  end
  self.bStageAppliedForPrepare = nil
  self.bStageLoadWaitFinished = nil
  self.StageLoadWaitEntry = nil
  self.StageLoadWaitOnDone = nil
  self.PrepareState = PREPARE_STATE_IDLE
  self.PreparedEntryKey = nil
  self.PrepareTargetKey = nil
  self.PendingTeleport = nil
  self.PendingPrepareCoord = nil
  self.PendingTrigger = nil
  self.PendingPrepareAfterIdle = nil
  self.bPrepareStoppedPlay = nil
  self.PrepareIdleBlockReason = nil
  self.bPrepareTransmitEnded = nil
  if self.RestoreScenarioStageSubLevels then
    self:RestoreScenarioStageSubLevels()
  end
end

function M:IsScenarioPlayBusy()
  if self.SampleScenarioPlayState == nil then
    return false
  end
  local Sample = self:SampleScenarioPlayState()
  if Sample.InDialogue then
    return true
  end
  if nil ~= Sample.ScenarioId then
    return true
  end
  local State = tonumber(Sample.HandleState)
  return nil ~= State and State > 0
end

function M:StopPlayingScenario()
  local ScenarioSys = GetScenarioSys(self.DebugPanel)
  if nil == ScenarioSys or nil == ScenarioSys.StopPlayers then
    return false
  end
  if not self:IsScenarioPlayBusy() then
    return false
  end
  self:LogConsole("[DebugScenarioPlay] \229\129\156\230\173\162\229\189\147\229\137\141\230\188\148\229\135\186\229\144\142\229\134\141\229\135\134\229\164\135")
  pcall(ScenarioSys.StopPlayers, ScenarioSys, {})
  return true
end

function M:GetTransitionController()
  return _SP.UIManager and _SP.UIManager.UITransitionController
end

function M:GetGameplaySystemDispatcher()
  local Current = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  return Current and Current.GetSubModule and Current:GetSubModule("GameplaySystemDispatcher")
end

function M:IsGsdSystemBusy(SystemFunctionType)
  if nil == SystemFunctionType then
    return false
  end
  local Dispatcher = self:GetGameplaySystemDispatcher()
  return nil ~= Dispatcher and nil ~= Dispatcher.CheckHasSystemStartedOrQueued and Dispatcher:CheckHasSystemStartedOrQueued(SystemFunctionType) == true
end

function M:GetTransitionIdleBlockReason()
  local Transition = self:GetTransitionController()
  if nil == Transition then
    return nil
  end
  local Pending = 0
  if Transition.GetPendingTransitionRecordCount then
    Pending = tonumber(Transition:GetPendingTransitionRecordCount()) or 0
  end
  if Pending > 0 then
    return string.format("transition-pending:%d", Pending)
  end
  if Transition.IsAnyTransitionWidgetVisible and Transition:IsAnyTransitionWidgetVisible() == true then
    return "transition-visible"
  end
  if Transition.IsTransitioning and true == Transition:IsTransitioning() then
    return "transition"
  end
  return nil
end

function M:IsHudSwitching()
  local SFC = _SP.SystemFunctionController
  return nil ~= SFC and nil ~= SFC.IsMutexOrBackgroundSwitching and SFC:IsMutexOrBackgroundSwitching() == true
end

function M:IsHudOrTransitionBusy()
  return self:IsHudSwitching() or self:GetTransitionIdleBlockReason() ~= nil
end

function M:GetGsdIdleBlockReason()
  local Types = _SP.SystemFunctionController and _SP.SystemFunctionController.Config and _SP.SystemFunctionController.Config.SystemFunctionType
  if nil == Types then
    return nil
  end
  if self:IsGsdSystemBusy(Types.ScenarioMutex) then
    return "gsd-scenario"
  end
  if self:IsGsdSystemBusy(Types.Transmit) then
    return "gsd-transmit"
  end
  return nil
end

function M:IsScenarioDispatcherBusy()
  return self:GetGsdIdleBlockReason() ~= nil
end

function M:GetPrepareIdleBlockReason()
  if self:IsScenarioPlayBusy() then
    return "play"
  end
  if self:IsMainLevelSwitching() then
    return "level"
  end
  if self:IsWorldBusy() then
    return "world"
  end
  if self:IsHudSwitching() then
    return "hud"
  end
  local TransitionReason = self:GetTransitionIdleBlockReason()
  if nil ~= TransitionReason then
    return TransitionReason
  end
  return self:GetGsdIdleBlockReason()
end

function M:WaitPlayIdleThenPrepare(Entry)
  if nil == Entry then
    return false
  end
  if not self.bPrepareStoppedPlay then
    self:StopPlayingScenario()
    self.bPrepareStoppedPlay = true
  end
  local BlockReason = self:GetPrepareIdleBlockReason()
  if nil == BlockReason then
    self.PendingPrepareAfterIdle = nil
    self.bPrepareStoppedPlay = nil
    self.PrepareIdleBlockReason = nil
    return false
  end
  self.PendingPrepareAfterIdle = Entry
  if self.PrepareIdleBlockReason ~= BlockReason then
    self.PrepareIdleBlockReason = BlockReason
    self:LogConsole(string.format("[DebugScenarioPlay] \228\184\138\228\184\128\229\156\186\230\156\170\230\148\182\229\174\140(%s)\239\188\140\231\173\137\229\190\133\231\169\186\233\151\178\229\134\141\228\188\160\233\128\129 %s", BlockReason, FormatEntryLog(Entry)))
  end
  self.PreparePollTimeout = PLAY_IDLE_WAIT_SECONDS
  self.PreparePollElapsed = 0
  self.PreparePollAcc = 0
  self:StartPreparePoll()
  self:RefreshStatus()
  return true
end

function M:TryResumePrepareAfterPlayIdle()
  local Entry = self.PendingPrepareAfterIdle
  if nil == Entry then
    return false
  end
  local BlockReason = self:GetPrepareIdleBlockReason()
  if nil ~= BlockReason then
    if self.PrepareIdleBlockReason ~= BlockReason then
      self.PrepareIdleBlockReason = BlockReason
      self:LogConsole(string.format("[DebugScenarioPlay] \228\184\138\228\184\128\229\156\186\228\187\141\229\156\168\230\148\182(%s)\239\188\140\231\187\167\231\187\173\231\173\137 %s", BlockReason, FormatEntryLog(Entry)))
    end
    if (self.PreparePollElapsed or 0) >= PLAY_IDLE_WAIT_SECONDS then
      self:LogConsole(string.format("[DebugScenarioPlay] \231\173\137\229\190\133\228\184\138\228\184\128\229\156\186\231\187\147\230\157\159\232\182\133\230\151\182(%s)\239\188\140\228\187\141\231\187\167\231\187\173\229\135\134\229\164\135", tostring(BlockReason)), true)
      self.PendingPrepareAfterIdle = nil
      self.bPrepareStoppedPlay = nil
      self.PrepareIdleBlockReason = nil
      self:StartPrepareTravel(Entry)
    end
    return true
  end
  self.PendingPrepareAfterIdle = nil
  self.bPrepareStoppedPlay = nil
  self.PrepareIdleBlockReason = nil
  self:LogConsole("[DebugScenarioPlay] \228\184\138\228\184\128\229\156\186\229\183\178\231\169\186\233\151\178\239\188\140\229\188\128\229\167\139\228\188\160\233\128\129")
  self:StartPrepareTravel(Entry)
  return true
end

function M:GetTaskInfo(ScenarioId)
  return GetTaskMap().GetTaskInfo(ScenarioId)
end

function M:GetWorldRegion()
  local Current = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  if Current and Current.GetSubModule then
    return Current:GetSubModule("WorldRegionModule")
  end
  return nil
end

function M:GetCurrentMapID()
  local WorldRegion = self:GetWorldRegion()
  if WorldRegion and WorldRegion.GetCurrentMapID then
    return tonumber(WorldRegion:GetCurrentMapID())
  end
  return nil
end

function M:GetCurrentWorldId()
  local WorldRegion = self:GetWorldRegion()
  if WorldRegion and WorldRegion.GetCurrentWorldID then
    local Id = tonumber(WorldRegion:GetCurrentWorldID())
    if nil ~= Id and Id > 0 then
      return Id
    end
  end
  return ToWorldId(self:GetCurrentMapID())
end

function M:GetKnownWorldIds()
  local Ids = {}
  local Seen = {}
  
  local function Add(Value)
    local Id = ToWorldId(Value)
    if nil == Id or Seen[Id] then
      return
    end
    Seen[Id] = true
    Ids[#Ids + 1] = Id
  end
  
  Add(self:GetCurrentWorldId())
  Add(self:GetCurrentMapID())
  Add(_SP.NetWork and _SP.NetWork.TargetMapID)
  return Ids
end

function M:HasWorldId(Target)
  Target = ToWorldId(Target)
  if nil == Target then
    return false
  end
  local Ids = self:GetKnownWorldIds()
  for i = 1, #Ids do
    if Ids[i] == Target then
      return true
    end
  end
  return false
end

function M:IsCurrentlyInDungeon()
  local Ids = self:GetKnownWorldIds()
  local bHasDungeon = false
  for i = 1, #Ids do
    if IsWorldMap(Ids[i]) then
      return false
    end
    if IsDungeonWorld(Ids[i]) then
      bHasDungeon = true
    end
  end
  return bHasDungeon
end

function M:FormatWorldDebug()
  return string.format("World=%s Map=%s NetTarget=%s", tostring(self:GetCurrentWorldId()), tostring(self:GetCurrentMapID()), tostring(_SP.NetWork and _SP.NetWork.TargetMapID or "nil"))
end

function M:FormatModuleDebug()
  local Type = _SP.ModuleManager and _SP.ModuleManager.CurrentModuleType
  local Name = "?"
  if _SP.FindValueKeyInTbl ~= nil and nil ~= _SP.CommonDefine and nil ~= _SP.CommonDefine.ModuleType then
    local Ok, Key = pcall(_SP.FindValueKeyInTbl, _SP.CommonDefine.ModuleType, Type)
    if Ok and nil ~= Key then
      Name = tostring(Key)
    end
  end
  return string.format("ModuleType=%s(%s)", tostring(Type), Name)
end

function M:LogConsole(Message, bWarn)
  if nil == Message or "" == Message then
    return
  end
  if bWarn then
    _SP.Logger.LogWarn(Message)
  else
    _SP.Logger.Log(Message)
  end
end

function M:PushPendingGM(Cmd)
  self.PendingGMCmds = self.PendingGMCmds or {}
  self.PendingGMCmds[#self.PendingGMCmds + 1] = Cmd
end

function M:PopPendingGM()
  local List = self.PendingGMCmds
  if nil == List or 0 == #List then
    return nil
  end
  return table.remove(List, 1)
end

function M:EnsureGMTextListener()
  if self.GMTextHandlerId ~= nil then
    return
  end
  if nil == _SP.NetWork or nil == _SP.NetWork.RegisterNetHandler or nil == _SP.MsgInfo then
    return
  end
  local MsgType = _SP.MsgInfo.MsgType.SC_NTF_GM_TEXT
  if nil == MsgType or nil == MsgType.cmd then
    return
  end
  self.GMTextHandlerId = _SP.NetWork:RegisterNetHandler(MsgType.cmd, self, self.OnRecvGMText)
end

function M:OnRecvGMText(msg)
  local Text = ""
  if type(msg) == "string" then
    Text = msg
  elseif type(msg) == "table" then
    Text = msg.text or msg.Text or ""
    if type(Text) ~= "string" then
      Text = tostring(Text)
    end
  elseif nil ~= msg then
    Text = tostring(msg)
  end
  if nil == Text or "" == Text then
    Text = "(\231\169\186)"
  end
  local Cmd = self:PopPendingGM()
  if Cmd then
    self:LogConsole(string.format("[DebugScenarioPlay] GM \231\187\147\230\158\156 [%s]: %s", Cmd, Text))
    if type(Cmd) == "string" and string.find(Cmd, "level_team", 1, true) and self.PendingDungeonJump then
      self:OnDungeonTeamReady()
    end
    return
  end
  self:LogConsole(string.format("[DebugScenarioPlay] GM \231\187\147\230\158\156: %s", Text))
end

function M:SendServerGM(Cmd)
  if nil == Cmd or "" == Cmd then
    return false
  end
  self:EnsureGMTextListener()
  self:PushPendingGM(Cmd)
  local Sent = false
  if _SP.GMSystem and _SP.GMSystem.SendServerGM then
    _SP.GMSystem:SendServerGM({Cmd})
    Sent = true
  elseif _SP.NetWork and _SP.MsgInfo then
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_GM, {cmd = Cmd}, false)
    Sent = true
  end
  if Sent then
    self:LogConsole(string.format("[DebugScenarioPlay] GM \229\143\145\233\128\129: %s", Cmd))
  else
    self:PopPendingGM()
    self:LogConsole(string.format("[DebugScenarioPlay] GM \229\143\145\233\128\129\229\164\177\232\180\165(\230\151\160\231\189\145\231\187\156): %s", Cmd), true)
  end
  return Sent
end

function M:RunPrepareBaseGMs()
  self:SendServerGM("condition_unlock_all")
end

function M:PlayPrepareLoadingAnim()
  if _SP.UIManager == nil or nil == _SP.UIManager.StartTransition then
    return
  end
  local Style = _SP.DataManager and _SP.DataManager.DataEnumTypeConfig and _SP.DataManager.DataEnumTypeConfig.ETransitionWidgetStyle
  local StyleId = Style and Style.Bird or 1
  self.PrepareTransitionID = _SP.UIManager:StartTransition(StyleId, nil, "DebugScenarioPlay:PrepareTravel")
  self:LogConsole("[DebugScenarioPlay] \230\146\173\230\148\190\229\138\160\232\189\189\229\138\168\231\148\187 Bird")
end

function M:EndPrepareLoadingAnim()
  local TransitionID = self.PrepareTransitionID
  self.PrepareTransitionID = nil
  if nil == TransitionID or nil == _SP.UIManager or nil == _SP.UIManager.EndTransition then
    return
  end
  if _SP.UIManager.HasTransition and not _SP.UIManager:HasTransition(TransitionID) then
    return
  end
  _SP.UIManager:EndTransition(TransitionID, nil, "DebugScenarioPlay:PrepareTravel")
end

function M:PrepareTravelToMap(MapId, Reason)
  MapId = tonumber(MapId)
  if nil == MapId then
    return false
  end
  Reason = Reason or "\232\183\179\229\155\190"
  self:BindJumpWait()
  self:PlayPrepareLoadingAnim()
  if self:TravelToMapId(MapId) then
    self:LogConsole(string.format("[DebugScenarioPlay] %s TravelToMap %s", Reason, tostring(MapId)))
    return true
  end
  self:LogConsole(string.format("[DebugScenarioPlay] %s jump_map %s", Reason, tostring(MapId)))
  return self:SendServerGM("jump_map " .. tostring(MapId))
end

function M:JumpToParentWorld(ParentWorldId)
  local JumpMap = ToJumpMap(ParentWorldId)
  if nil == JumpMap then
    return false
  end
  return self:PrepareTravelToMap(JumpMap, "\229\133\136\232\191\155\229\164\167\228\184\150\231\149\140")
end

function M:ClearDungeonJumpDelay()
  self.DungeonJumpWait = nil
  local ViewModel = self.DebugPanel and self.DebugPanel.ViewModel
  if self.DungeonJumpTimerHandle and ViewModel and ViewModel.ClearTimer then
    ViewModel:ClearTimer(self.DungeonJumpTimerHandle)
  end
  self.DungeonJumpTimerHandle = nil
end

function M:StartDungeonJumpDelay()
  self:ClearDungeonJumpDelay()
  self.DungeonJumpWait = DUNGEON_TEAM_WAIT_SECONDS
  self:StartPreparePoll()
end

function M:OnDungeonTeamReady()
  self:ClearDungeonJumpDelay()
  local Info = self.PendingDungeonJump
  self.PendingDungeonJump = nil
  if nil == Info then
    return
  end
  self:DoDungeonTravel(Info)
end

function M:GetDataTable(TableType)
  if _SP.DataManager == nil or nil == _SP.DataManager.GetTable then
    return nil
  end
  local TypeId = _SP.DataManager.DBConfig and _SP.DataManager.DBConfig.TableType and _SP.DataManager.DBConfig.TableType[TableType]
  if nil == TypeId then
    return nil
  end
  return _SP.DataManager:GetTable(TypeId)
end

function M:IsConfiguredWorld(WorldId)
  WorldId = ToWorldId(WorldId)
  if nil == WorldId then
    return false
  end
  if WORLD_MAPS[WorldId] then
    return true
  end
  local Table = self:GetDataTable("C_WorldData")
  local Row = Table and Table[WorldId]
  if nil == Row then
    return false
  end
  if Row.bDisableQuit == true then
    return false
  end
  return 1 == tonumber(Row.MapCfgID)
end

function M:ResolveDungeonParentWorld(DungeonWorldId, Info)
  if Info and Info.ParentWorld then
    return ToWorldId(Info.ParentWorld), "TaskMap.ParentWorld"
  end
  return GetFallbackParentWorld(DungeonWorldId), "\233\187\152\232\174\164"
end

function M:GetMapData(MapId)
  MapId = tonumber(MapId)
  if nil == MapId or nil == _SP.DataManager or nil == _SP.DataManager.GetTable then
    return nil
  end
  local Table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MapDataTable)
  return Table and Table[MapId] or nil
end

function M:TravelToMapId(MapId)
  MapId = tonumber(MapId)
  if nil == MapId then
    return false
  end
  local WorldRegion = self:GetWorldRegion()
  if nil == WorldRegion or nil == WorldRegion.TravelToMap then
    return false
  end
  self:LogConsole(string.format("[DebugScenarioPlay] TravelToMap %s", tostring(MapId)))
  WorldRegion:TravelToMap(MapId)
  return true
end

function M:DoDungeonTravel(Info)
  if nil == Info or nil == Info.JumpMap or Info.JumpMap == "" then
    return
  end
  self:PrepareTravelToMap(Info.JumpMap, "\229\134\141\232\191\155\229\137\175\230\156\172")
end

function M:JumpToDungeonMap(Info)
  if nil == Info or nil == Info.JumpMap or Info.JumpMap == "" then
    return false
  end
  self.PendingDungeonJump = Info
  self:SendServerGM("level_team 32 1")
  self:LogConsole(string.format("[DebugScenarioPlay] \231\187\132\233\152\159\229\144\142\232\191\155\229\137\175\230\156\172: %s", tostring(Info.JumpMap)))
  self:StartDungeonJumpDelay()
  return true
end

function M:FillMapDefaultPos(Info, bSilent)
  if nil == Info or HasValidPos(Info.X, Info.Y, Info.Z) then
    return Info
  end
  local MapData = self:GetMapData(Info.JumpMap or Info.MapId)
  local Pos = MapData and MapData.DefaultPos
  if nil == Pos then
    return Info
  end
  local X = Pos.X or Pos.x
  local Y = Pos.Y or Pos.y
  local Z = Pos.Z or Pos.z
  if not HasValidPos(X, Y, Z) then
    return Info
  end
  local Rot = MapData.DefaultRot
  Info.X, Info.Y, Info.Z = X, Y, Z
  Info.Pitch = tonumber(Info.Pitch) or Rot and (Rot.Pitch or Rot.pitch) or 0
  Info.Yaw = tonumber(Info.Yaw) or Rot and (Rot.Yaw or Rot.yaw) or 0
  Info.Roll = tonumber(Info.Roll) or Rot and (Rot.Roll or Rot.roll) or 0
  Info.PosSource = Info.PosSource or "map_default"
  if not bSilent then
    self:LogConsole(string.format("[DebugScenarioPlay] \230\151\160\230\188\148\229\135\186\229\157\144\230\160\135\239\188\140\231\148\168\229\156\176\229\155\190\229\135\186\231\148\159\231\130\185 %.0f,%.0f,%.0f", X, Y, Z))
  end
  return Info
end

function M:LeaveCurrentDungeon()
  if not self:IsCurrentlyInDungeon() then
    self:LogConsole(string.format("[DebugScenarioPlay] \229\189\147\229\137\141\228\184\141\229\156\168\229\137\175\230\156\172\239\188\140\232\183\179\232\191\135\231\166\187\229\188\128 (%s)", self:FormatWorldDebug()))
    return false
  end
  local Current = self:GetCurrentWorldId()
  local Info = self.PendingTeleport and self.PendingTeleport.Info
  local Parent, Source = self:ResolveDungeonParentWorld(Current, Info)
  if self.PendingTeleport then
    self.PendingTeleport.JumpStep = "Leave"
    self.PendingTeleport.ParentWorldId = Parent
    self.PendingTeleport.FromWorldId = Current
  end
  self:LogConsole(string.format("[DebugScenarioPlay] \231\166\187\229\188\128\229\137\175\230\156\172 %s \229\155\158\229\164\167\228\184\150\231\149\140 %s\239\188\136%s\239\188\137(%s)", tostring(Current), tostring(Parent), tostring(Source), self:FormatWorldDebug()))
  return self:JumpToParentWorld(Parent)
end

function M:JumpToScenarioMap(Info)
  if nil == Info then
    return false
  end
  local JumpMap = Info.JumpMap
  if nil == JumpMap or "" == JumpMap then
    return false
  end
  local Current = self:GetCurrentWorldId()
  local Target = ToWorldId(Info.MapId or JumpMap)
  local TargetMap = self:GetMapData(Info.MapId or JumpMap)
  self:LogConsole(string.format("[DebugScenarioPlay] \232\183\179\229\155\190\229\137\141 targetWorld=%s targetMap=%s mapModuleType=%s loadingGroup=%s | %s %s | \230\188\148\229\135\186=%s", tostring(Target), tostring(Info.MapId or JumpMap), tostring(TargetMap and TargetMap.ModuleType), tostring(TargetMap and TargetMap.LoadingGroupID), self:FormatWorldDebug(), self:FormatModuleDebug(), FormatEntryLog(self.SelectedEntry)))
  if self:HasWorldId(Target) then
    self:LogConsole(string.format("[DebugScenarioPlay] \229\183\178\229\156\168\231\155\174\230\160\135\228\184\150\231\149\140 %s\239\188\140\232\183\179\232\191\135\232\183\179\229\155\190 | %s %s", tostring(Target), self:FormatWorldDebug(), self:FormatModuleDebug()))
    return false
  end
  if self:IsCurrentlyInDungeon() then
    return self:LeaveCurrentDungeon()
  end
  if not IsWorldMap(Info.MapId or JumpMap) then
    local Parent, Source = self:ResolveDungeonParentWorld(Target, Info)
    self:LogConsole(string.format("[DebugScenarioPlay] \229\137\175\230\156\172 %s \230\137\128\229\177\158\229\164\167\228\184\150\231\149\140 %s\239\188\136%s\239\188\137\239\188\140\229\189\147\229\137\141 %s", tostring(Target), tostring(Parent), tostring(Source), self:FormatWorldDebug()))
    if Current ~= Parent and not self:HasWorldId(Parent) then
      if self.PendingTeleport then
        self.PendingTeleport.JumpStep = "World"
        self.PendingTeleport.ParentWorldId = Parent
      end
      self:LogConsole(string.format("[DebugScenarioPlay] \229\133\136\232\183\179\230\137\128\229\177\158\229\164\167\228\184\150\231\149\140 %s", tostring(Parent)))
      return self:JumpToParentWorld(Parent)
    end
    self:LogConsole(string.format("[DebugScenarioPlay] \229\183\178\229\156\168\230\137\128\229\177\158\229\164\167\228\184\150\231\149\140 %s\239\188\140\229\188\128\229\167\139\232\191\155\229\137\175\230\156\172", tostring(Parent)))
    if self.PendingTeleport then
      self.PendingTeleport.JumpStep = "Dungeon"
    end
    return self:JumpToDungeonMap(Info)
  end
  if self.PendingTeleport then
    self.PendingTeleport.JumpStep = "World"
  end
  return self:PrepareTravelToMap(JumpMap, "\232\183\179\229\164\167\228\184\150\231\149\140")
end

function M:ContinueAfterLeave(Pending)
  if nil == Pending or Pending.JumpStep ~= "Leave" then
    return false
  end
  Pending.JumpStep = "World"
  if self:ContinueDungeonAfterWorld(Pending) then
    return true
  end
  return false
end

function M:ContinueDungeonAfterWorld(Pending)
  if nil == Pending or Pending.JumpStep ~= "World" then
    return false
  end
  local Info = Pending.Info
  if nil == Info or IsWorldMap(Info.MapId or Info.JumpMap) then
    return false
  end
  local Target = ToWorldId(Info.MapId or Info.JumpMap)
  if nil ~= Target and self:HasWorldId(Target) then
    return false
  end
  Pending.JumpStep = "Dungeon"
  self.PendingTeleport = Pending
  if not self:JumpToDungeonMap(Info) then
    self.PendingTeleport = nil
    return false
  end
  self:BindJumpWait()
  self:StartTeleportWaitTimer(JUMP_WAIT_SECONDS)
  self:RefreshStatus()
  return true
end

function M:GetTransmitSystem()
  local Current = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  if nil == Current or nil == Current.GetSubModule then
    return nil
  end
  return Current:GetSubModule("TransmitSystem")
end

function M:GetTransmitInner()
  local TransmitSystem = self:GetTransmitSystem()
  return TransmitSystem and TransmitSystem.SubSystems and TransmitSystem.SubSystems.TransmitSystem
end

function M:IsTransmitDispatcherReady()
  local Current = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local Dispatcher = Current and Current.GetSubModule and Current:GetSubModule("GameplaySystemDispatcher")
  return nil == Dispatcher or nil ~= Dispatcher.ExclusivitySystemTypeMap
end

function M:TeleportCurrentCharacter(Transform)
  local RoleManager = _SP.ModuleManager and _SP.ModuleManager:GetSubModule("RoleManager")
  if RoleManager and RoleManager.TeleportCurrentCharacter then
    RoleManager:TeleportCurrentCharacter(Transform, true)
    return true
  end
  local GameSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  local UERole = GameSystem and GameSystem:GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if UERole and UERole.TeleportCurrentCharacter then
    UERole:TeleportCurrentCharacter(Transform, true, true)
    return true
  end
  return false
end

function M:GetCharacterSpecialMoveState()
  local GameSystem = UE.USPGameSystemManager and UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  local Facade = GameSystem and UE.USPCharacterInfoFacade and GameSystem:GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if nil == Facade or nil == Facade.GetCharacterSpecialMoveState then
    return nil
  end
  return Facade:GetCharacterSpecialMoveState()
end

function M:IsPrepareCheatMoveOn()
  local CheatState = UE.ECharacterSpecialMoveState and UE.ECharacterSpecialMoveState.CS_SM_Cheat
  return nil ~= CheatState and self:GetCharacterSpecialMoveState() == CheatState
end

function M:EnablePrepareCheatMove()
  self.bKeepPrepareCheatMove = true
  if self:IsPrepareCheatMoveOn() then
    return
  end
  local State = self:GetCharacterSpecialMoveState()
  local NormalState = UE.ECharacterSpecialMoveState and UE.ECharacterSpecialMoveState.Normal
  if nil ~= NormalState and nil ~= State and State ~= NormalState then
    self:LogConsole(string.format("[DebugScenarioPlay] \229\189\147\229\137\141\231\137\185\230\174\138\231\167\187\229\138\168 %s\239\188\140\231\168\141\229\144\142\233\135\141\232\175\149\228\189\156\229\188\138\231\167\187\229\138\168", tostring(State)))
    return
  end
  local World = _SP.GetWorld and _SP.GetWorld()
  if nil == World or nil == UE.UKismetSystemLibrary or nil == UE.UKismetSystemLibrary.ExecuteConsoleCommand then
    return
  end
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(World, "SPSwitchCheatMove")
  if self:IsPrepareCheatMoveOn() then
    self:LogConsole("[DebugScenarioPlay] \229\188\128\229\144\175\228\189\156\229\188\138\231\167\187\229\138\168\239\188\140\233\152\178\230\173\162\230\142\137\232\144\189")
  end
end

function M:IsWorldBusy()
  if _SP.WorldStateSystem and _SP.WorldStateSystem.GetCurrentWorldState then
    local Current = _SP.WorldStateSystem:GetCurrentWorldState()
    if nil ~= Current and Current ~= UE.EWorldState.EWS_Normal then
      return true
    end
  end
  local Inner = self:GetTransmitInner()
  return nil ~= Inner and Inner.bTransmitting == true
end

function M:UnbindTransmitFinish()
  local TransmitSystem = self:GetTransmitSystem()
  if self.TransmitFinishBindID and TransmitSystem and TransmitSystem.UnRegisterOnTransmitFinishWithData then
    TransmitSystem:UnRegisterOnTransmitFinishWithData(self.TransmitFinishBindID)
  end
  self.TransmitFinishBindID = nil
end

function M:UnbindTransmitSwitchState()
  local TransmitSystem = self:GetTransmitSystem()
  if self.TransmitSwitchBindID and TransmitSystem and TransmitSystem.UnRegisterOnTransmitSwitchStateChangeEvent then
    TransmitSystem:UnRegisterOnTransmitSwitchStateChangeEvent(self.TransmitSwitchBindID)
  end
  self.TransmitSwitchBindID = nil
end

function M:BindTransmitWait()
  self:UnbindTransmitFinish()
  self:UnbindTransmitSwitchState()
  local TransmitSystem = self:GetTransmitSystem()
  if nil == TransmitSystem then
    return
  end
  if TransmitSystem.RegisterOnTransmitFinishWithData then
    self.TransmitFinishBindID = TransmitSystem:RegisterOnTransmitFinishWithData(self, self.OnPrepareTransmitFinish)
  end
  if TransmitSystem.RegisterOnTransmitSwitchStateChangeEvent then
    self.TransmitSwitchBindID = TransmitSystem:RegisterOnTransmitSwitchStateChangeEvent(self, self.OnPrepareTransmitSwitchState)
  end
end

function M:MakeTeleportTransform(Info)
  local Pos = _SP.BaseType.FVector:new(Info.X, Info.Y, Info.Z)
  local Rot = _SP.BaseType.FRotator:new(tonumber(Info.Pitch) or 0, tonumber(Info.Yaw) or 0, tonumber(Info.Roll) or 0)
  return _SP.TypeConversion.NewTransform(Pos, Rot)
end

function M:TeleportToCoord(Info)
  if nil == Info or not HasValidPos(Info.X, Info.Y, Info.Z) then
    self:LogConsole(string.format("[DebugScenarioPlay] \228\188\160\233\128\129\229\157\144\230\160\135: \230\151\160\230\156\137\230\149\136\229\157\144\230\160\135 Map=%s(%s)", tostring(Info and (Info.JumpMap or Info.MapId) or "nil"), self:FormatMapSourceName(Info and Info.MapSource)), true)
    return false, false
  end
  local Transform = self:MakeTeleportTransform(Info)
  local CoordText = string.format("%.0f,%.0f,%.0f rot=%.0f,%.0f,%.0f Map=%s(%s) \229\157\144\230\160\135\230\157\165\230\186\144=%s%s", tonumber(Info.X) or 0, tonumber(Info.Y) or 0, tonumber(Info.Z) or 0, tonumber(Info.Pitch) or 0, tonumber(Info.Yaw) or 0, tonumber(Info.Roll) or 0, tostring(Info.JumpMap or Info.MapId or "?"), self:FormatMapSourceName(Info.MapSource), self:FormatPosSourceName(Info.PosSource), self:FormatPosRange(Info))
  local TransmitSystem = self:GetTransmitSystem()
  if TransmitSystem and TransmitSystem.TransmitByTransform and self:IsTransmitDispatcherReady() then
    self:BindTransmitWait()
    self:LogConsole(string.format("[DebugScenarioPlay] \228\188\160\233\128\129\229\157\144\230\160\135: %s via TransmitByTransform", CoordText))
    local Ok, Err = pcall(TransmitSystem.TransmitByTransform, TransmitSystem, Transform)
    if Ok then
      return true, true
    end
    self:UnbindTransmitFinish()
    self:UnbindTransmitSwitchState()
    self:LogConsole(string.format("[DebugScenarioPlay] TransmitByTransform \229\164\177\232\180\165: %s", tostring(Err)), true)
  end
  if self:TeleportCurrentCharacter(Transform) then
    self:LogConsole(string.format("[DebugScenarioPlay] \228\188\160\233\128\129\229\157\144\230\160\135: %s via TeleportCurrentCharacter", CoordText))
    return true, false
  end
  self:LogConsole(string.format("[DebugScenarioPlay] \228\188\160\233\128\129\229\157\144\230\160\135\229\164\177\232\180\165(\230\151\160\230\142\165\229\143\163): %s", CoordText), true)
  return false, false
end

function M:BindWorldState()
  if self.WorldStateHandle ~= nil then
    return
  end
  if nil == _SP.WorldStateSystem or nil == _SP.WorldStateSystem.RegisterOnWorldStateEnter then
    return
  end
  self.WorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnPrepareWorldStateEnter)
end

function M:UnbindWorldState()
  if self.WorldStateHandle and _SP.WorldStateSystem and _SP.WorldStateSystem.UnRegisterOnWorldStateEnter then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.WorldStateHandle)
  end
  self.WorldStateHandle = nil
end

function M:BindMapIdChange()
  self:UnbindMapIdChange()
  local WorldRegion = self:GetWorldRegion()
  if nil == WorldRegion or nil == WorldRegion.RegisterMapIDChange then
    return
  end
  self.MapIdChangeBindID = WorldRegion:RegisterMapIDChange(self, self.OnPrepareMapIdChange)
end

function M:UnbindMapIdChange()
  local WorldRegion = self:GetWorldRegion()
  if self.MapIdChangeBindID and WorldRegion and WorldRegion.UnregisterMapIDChange then
    WorldRegion:UnregisterMapIDChange(self.MapIdChangeBindID)
  end
  self.MapIdChangeBindID = nil
end

function M:BindJumpWait()
  self:BindWorldState()
  self:BindMapIdChange()
  self:StartPreparePoll()
end

function M:IsMainLevelSwitching()
  return _SP.SceneManager ~= nil and nil ~= _SP.SceneManager.CurrentSwitcher
end

function M:StartPreparePoll()
  self.PreparePollAcc = self.PreparePollAcc or 0
  self.PreparePollElapsed = self.PreparePollElapsed or 0
  self.PreparePollTimeout = self.PreparePollTimeout or JUMP_WAIT_SECONDS
  if self.PreparePollTickHandle ~= nil then
    return
  end
  if nil == _SP.LuaCoreTicker or nil == _SP.LuaCoreTicker.RegisterLuaCoreTick_Global then
    return
  end
  self.PreparePollTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_Global(self, self.OnPreparePollTick)
end

function M:ClearPreparePoll()
  if self.PreparePollTickHandle and _SP.LuaCoreTicker and _SP.LuaCoreTicker.UnRegisterLuaCoreTick_Global then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_Global(self.PreparePollTickHandle)
  end
  self.PreparePollTickHandle = nil
  self.PreparePollAcc = nil
  self.PreparePollElapsed = nil
  self.PreparePollTimeout = nil
  self.bPrepareWasSwitching = nil
end

function M:OnPreparePollTick(DeltaTime)
  if self.PendingTeleport == nil and nil == self.PendingPrepareCoord and nil == self.DungeonJumpWait and nil == self.PendingPrepareAfterIdle then
    self:ClearPreparePoll()
    return
  end
  DeltaTime = tonumber(DeltaTime) or 0
  if nil ~= self.DungeonJumpWait then
    self.DungeonJumpWait = self.DungeonJumpWait - DeltaTime
    if self.DungeonJumpWait <= 0 then
      self.DungeonJumpWait = nil
      self:OnDungeonTeamReady()
    end
  end
  self.PreparePollAcc = (self.PreparePollAcc or 0) + DeltaTime
  if self.PreparePollAcc < PREPARE_POLL_INTERVAL then
    return
  end
  self.PreparePollAcc = 0
  self.PreparePollElapsed = (self.PreparePollElapsed or 0) + PREPARE_POLL_INTERVAL
  self:OnPreparePoll()
end

function M:OnPreparePoll()
  local bSwitching = self:IsMainLevelSwitching()
  if self.bPrepareWasSwitching and not bSwitching then
    self:UnbindWorldState()
    self:BindWorldState()
    self:BindMapIdChange()
  end
  self.bPrepareWasSwitching = bSwitching
  if self:TryResumePrepareAfterPlayIdle() then
    return
  end
  if self.PendingTeleport == nil and nil == self.PendingPrepareCoord then
    return
  end
  if bSwitching or self:IsWorldBusy() then
    if (self.PreparePollElapsed or 0) >= (self.PreparePollTimeout or JUMP_WAIT_SECONDS) then
      self:OnTeleportWaitTimeout()
    end
    return
  end
  if self.PendingTeleport then
    if self:HasReachedJumpStep() then
      self:LogConsole(string.format("[DebugScenarioPlay] \229\136\135\229\155\190\229\174\140\230\136\144(\232\189\174\232\175\162) %s", self:FormatWorldDebug()))
      self:FinishTeleportAndPrepare()
      return
    end
    if (self.PreparePollElapsed or 0) >= (self.PreparePollTimeout or JUMP_WAIT_SECONDS) then
      self:OnTeleportWaitTimeout()
    end
    return
  end
  if self.PendingPrepareCoord then
    self:TryFinishPrepareAfterSceneReady()
    if self.PendingPrepareCoord and (self.PreparePollElapsed or 0) >= (self.PreparePollTimeout or TRANSMIT_WAIT_SECONDS) then
      self:OnTeleportWaitTimeout()
    end
  end
end

function M:HasReachedJumpStep()
  local Pending = self.PendingTeleport
  if nil == Pending then
    return false
  end
  if Pending.JumpStep == "Leave" or Pending.JumpStep == "World" then
    if not self:IsCurrentlyInDungeon() then
      return true
    end
    return self:HasWorldId(Pending.ParentWorldId)
  end
  if Pending.JumpStep == "Dungeon" then
    local Target = ToWorldId(not Pending.Info or Pending.Info.MapId or Pending.Info.JumpMap)
    return nil ~= Target and self:GetCurrentWorldId() == Target
  end
  return false
end

function M:ClearTeleportWait()
  self:UnbindWorldState()
  self:UnbindMapIdChange()
  self:UnbindTransmitFinish()
  self:UnbindTransmitSwitchState()
  self:ClearDungeonJumpDelay()
  self:ClearPreparePoll()
  self:EndPrepareLoadingAnim()
  self.PendingDungeonJump = nil
  local ViewModel = self.DebugPanel and self.DebugPanel.ViewModel
  if self.TeleportTimerHandle and ViewModel and ViewModel.ClearTimer then
    ViewModel:ClearTimer(self.TeleportTimerHandle)
  end
  self.TeleportTimerHandle = nil
end

function M:StartTeleportWaitTimer(Seconds)
  self.PreparePollTimeout = Seconds or TRANSMIT_WAIT_SECONDS
  self.PreparePollElapsed = 0
  self.PreparePollAcc = 0
  self:StartPreparePoll()
end

function M:OnPrepareMapIdChange(NewMapID, PreviousMapID)
  self:LogConsole(string.format("[DebugScenarioPlay] MapID %s -> %s (%s)", tostring(PreviousMapID), tostring(NewMapID), self:FormatWorldDebug()))
  if self.PendingTeleport and self:HasReachedJumpStep() then
    self:FinishTeleportAndPrepare()
  end
end

function M:OnPrepareWorldStateEnter(_, ToState)
  if nil == ToState or ToState.EWS ~= UE.EWorldState.EWS_Normal then
    return
  end
  if self.PendingTeleport then
    return
  end
  if self.PendingPrepareCoord then
    self:TryFinishPrepareAfterSceneReady()
  end
end

function M:OnTeleportWaitTimeout()
  self.TeleportTimerHandle = nil
  if self.PendingTeleport then
    local Pending = self.PendingTeleport
    self:LogConsole(string.format("[DebugScenarioPlay] \232\183\179\229\155\190\231\173\137\229\190\133\232\182\133\230\151\182 step=%s %s", tostring(Pending.JumpStep), self:FormatWorldDebug()), true)
    if (Pending.JumpStep == "Leave" or Pending.JumpStep == "World") and (not self:IsCurrentlyInDungeon() or self:HasWorldId(Pending.ParentWorldId)) then
      self:LogConsole("[DebugScenarioPlay] \232\182\133\230\151\182\228\189\134\229\183\178\228\184\141\229\156\168\229\137\175\230\156\172/\229\183\178\229\156\168\231\155\174\230\160\135\229\164\167\228\184\150\231\149\140\239\188\140\231\187\167\231\187\173\228\184\139\228\184\128\230\173\165")
    end
    self:FinishTeleportAndPrepare()
    return
  end
  if self.PendingPrepareCoord then
    if self.bPrepareTransmitEnded then
      self:TryFinishPrepareAfterSceneReady()
      return
    end
    _SP.Logger.LogWarn("[DebugScenarioPlay] \228\188\160\233\128\129\230\181\129\233\128\129\231\173\137\229\190\133\232\182\133\230\151\182\239\188\140\228\187\141\230\160\135\232\174\176\229\135\134\229\164\135\229\174\140\230\136\144")
    self:ShowToast("\229\156\186\230\153\175\229\138\160\232\189\189\232\190\131\228\185\133\239\188\140\229\135\134\229\164\135\230\140\137\232\182\133\230\151\182\229\174\140\230\136\144")
    self:FinishPrepareAfterCoord()
    return
  end
  if self.PendingTrigger then
    self:FinishTriggerAfterTeleport()
  end
end

function M:OnPrepareTransmitSwitchState(ArriveState)
  if ArriveState ~= UE.ESPTransmitState.AfterTransmitEnd then
    return
  end
  self.bPrepareTransmitEnded = true
  _SP.Logger.Log("[DebugScenarioPlay] \228\188\160\233\128\129 AfterTransmitEnd\239\188\140\231\173\137\229\190\133\228\184\150\231\149\140\229\143\175\231\142\169")
  if self.PendingTeleport and self:HasReachedJumpStep() then
    self:FinishTeleportAndPrepare()
    return
  end
  self:TryFinishPrepareAfterSceneReady()
end

function M:OnPrepareTransmitFinish()
  self.bPrepareTransmitEnded = true
  if self.PendingTeleport and self:HasReachedJumpStep() then
    _SP.Logger.Log("[DebugScenarioPlay] \232\183\179\229\155\190 OnTransmitFinish")
    self:FinishTeleportAndPrepare()
    return
  end
  if self.PendingPrepareCoord then
    _SP.Logger.Log("[DebugScenarioPlay] \228\188\160\233\128\129 OnTransmitFinish")
    self:TryFinishPrepareAfterSceneReady()
    return
  end
  if self.PendingTrigger == nil then
    return
  end
  self:FinishTriggerAfterTeleport()
end

function M:TryFinishPrepareAfterSceneReady()
  if self.PendingPrepareCoord == nil then
    return
  end
  if not self.bPrepareTransmitEnded then
    return
  end
  if self:IsWorldBusy() then
    self:BindWorldState()
    _SP.Logger.Log("[DebugScenarioPlay] \228\188\160\233\128\129\229\183\178\231\187\147\230\157\159\239\188\140\228\187\141\229\156\168\231\173\137\228\184\150\231\149\140/\230\181\129\233\128\129")
    return
  end
  self:FinishPrepareAfterCoord()
end

function M:FinishTriggerAfterTeleport()
  local Pending = self.PendingTrigger
  self.PendingTrigger = nil
  self:ClearTeleportWait()
  if nil == Pending then
    return
  end
  local Entry = self.SelectedEntry
  if nil == Entry or GetEntryKey(Entry) ~= Pending.EntryKey then
    Entry = self:FindEntryById(Pending.ScenarioId)
  end
  if nil == Entry then
    return
  end
  self:PlaySelectedScenario(Entry)
end

function M:FinishTeleportAndPrepare()
  local Pending = self.PendingTeleport
  self.PendingTeleport = nil
  self:EndPrepareLoadingAnim()
  self:UnbindWorldState()
  if nil == Pending then
    return
  end
  local Entry = self.SelectedEntry
  if nil == Entry or GetEntryKey(Entry) ~= Pending.EntryKey then
    Entry = self:FindEntryById(Pending.ScenarioId)
  end
  if nil == Entry then
    self:ResetPrepareState()
    return
  end
  self:LogConsole(string.format("[DebugScenarioPlay] \232\183\179\229\155\190\229\136\176\228\189\141 step=%s | %s %s | \231\155\174\230\160\135 world=%s map=%s | \230\188\148\229\135\186=%s", tostring(Pending.JumpStep), self:FormatWorldDebug(), self:FormatModuleDebug(), tostring(ToWorldId(not Pending.Info or Pending.Info.MapId or Pending.Info.JumpMap)), tostring(not Pending.Info or Pending.Info.MapId or Pending.Info.JumpMap), FormatEntryLog(Entry)))
  if self:ContinueAfterLeave(Pending) then
    return
  end
  if self:ContinueDungeonAfterWorld(Pending) then
    return
  end
  if Pending.JumpStep == "Dungeon" then
    local Target = ToWorldId(not Pending.Info or Pending.Info.MapId or Pending.Info.JumpMap)
    if nil ~= Target and self:GetCurrentWorldId() ~= Target then
      self:LogConsole(string.format("[DebugScenarioPlay] \232\191\155\230\156\172\229\164\177\232\180\165\239\188\140\228\187\141\229\156\168 %s\239\188\140\231\155\174\230\160\135 %s", self:FormatWorldDebug(), tostring(Target)), true)
      self:ShowToast("\232\191\155\230\156\172\229\164\177\232\180\165\239\188\140\228\187\141\229\156\168\229\164\167\228\184\150\231\149\140")
      self:NotifyPrepareComplete(Entry)
      return
    end
  end
  self:TeleportThenCompletePrepare(Entry, Pending.Info)
end

function M:TeleportThenCompletePrepare(Entry, Info)
  Info = self:FillMapDefaultPos(Info)
  local PlayType = Entry and Entry.PlayType
  if not HasValidPos(Info and Info.X, Info and Info.Y, Info and Info.Z) then
    if "A" == PlayType then
      self:LogConsole(string.format("[DebugScenarioPlay] A\231\177\187\230\151\160\229\157\144\230\160\135\239\188\140\232\183\179\232\191\135\228\188\160\233\128\129\239\188\140\231\155\180\230\142\165\229\135\134\229\164\135\229\174\140\230\136\144 %s", FormatEntryLog(Entry)))
      self:ShowToast("A\231\177\187\230\151\160\229\157\144\230\160\135\239\188\140\229\135\134\229\164\135\229\174\140\230\136\144")
    else
      self:LogConsole(string.format("[DebugScenarioPlay] %s\230\151\160\229\157\144\230\160\135\239\188\140\229\156\168\229\189\147\229\137\141\232\144\189\231\130\185\230\146\173\230\148\190 %s", tostring(PlayType or "?"), FormatEntryLog(Entry)))
      self:ShowToast("\230\178\161\230\156\137\229\157\144\230\160\135\239\188\140\229\135\134\229\164\135\229\174\140\230\136\144")
    end
    self:NotifyPrepareComplete(Entry)
    return
  end
  local Ok, bWait = self:TeleportToCoord(Info)
  if not Ok then
    self:ShowToast("\228\188\160\233\128\129\229\164\177\232\180\165\239\188\140\229\135\134\229\164\135\229\174\140\230\136\144")
    self:NotifyPrepareComplete(Entry)
    return
  end
  if not bWait then
    self:EnablePrepareCheatMove()
    self:NotifyPrepareComplete(Entry)
    return
  end
  self.bPrepareTransmitEnded = false
  self.PendingPrepareCoord = {
    ScenarioId = tonumber(Entry.Id),
    EntryKey = GetEntryKey(Entry)
  }
  self:BindWorldState()
  self:StartTeleportWaitTimer(TRANSMIT_WAIT_SECONDS)
  self:RefreshStatus()
end

function M:FinishPrepareAfterCoord()
  local Pending = self.PendingPrepareCoord
  self.PendingPrepareCoord = nil
  self.bPrepareTransmitEnded = nil
  self:ClearTeleportWait()
  if nil == Pending then
    return
  end
  local Entry = self.SelectedEntry
  if nil == Entry or GetEntryKey(Entry) ~= Pending.EntryKey then
    Entry = self:FindEntryById(Pending.ScenarioId)
  end
  if nil == Entry then
    self:ResetPrepareState()
    return
  end
  self:EnablePrepareCheatMove()
  self:NotifyPrepareComplete(Entry)
end

function M:FindEntryById(ScenarioId)
  local Entry = GetTaskMap().HydrateEntry(ScenarioId)
  if nil ~= Entry then
    return Entry
  end
  ScenarioId = tonumber(ScenarioId)
  for i = 1, #(self.Entries or {}) do
    local Scan = self.Entries[i]
    if Scan and tonumber(Scan.Id) == ScenarioId then
      return Scan
    end
  end
  return nil
end

function M:StartPrepareFlow(Entry)
  if nil == Entry or nil == Entry.Id then
    return
  end
  if self:WaitPlayIdleThenPrepare(Entry) then
    return
  end
  self:StartPrepareTravel(Entry)
end

function M:StartPrepareTravel(Entry)
  if nil == Entry or nil == Entry.Id then
    return
  end
  if self.StopStageLoadWait then
    self:StopStageLoadWait()
  end
  self.bStageAppliedForPrepare = nil
  self.bStageLoadWaitFinished = nil
  self.StageLoadWaitEntry = nil
  self.StageLoadWaitOnDone = nil
  GetTaskMap().HydrateEntry(Entry.Id)
  self:RunPrepareBaseGMs()
  local ScenarioId = tonumber(Entry.Id)
  local Info = self:GetPlayInfo(Entry, true)
  if nil == Info or nil == Info.JumpMap or Info.JumpMap == "" then
    if self:IsCurrentlyInDungeon() then
      self.PendingTeleport = {
        ScenarioId = ScenarioId,
        EntryKey = GetEntryKey(Entry),
        Info = Info or {}
      }
      if self:LeaveCurrentDungeon() then
        self:BindJumpWait()
        self:StartTeleportWaitTimer(JUMP_WAIT_SECONDS)
        self:RefreshStatus()
        return
      end
    end
    if Info and HasValidPos(Info.X, Info.Y, Info.Z) then
      self:TeleportThenCompletePrepare(Entry, Info)
      return
    end
    if Entry.PlayType == "A" then
      self:LogConsole(string.format("[DebugScenarioPlay] A\231\177\187\230\151\160\229\156\176\229\155\190\230\151\160\229\157\144\230\160\135\239\188\140\231\155\180\230\142\165\229\135\134\229\164\135 %s", FormatEntryLog(Entry)))
      self:ShowToast("A\231\177\187\230\151\160\229\156\176\229\155\190\239\188\140\229\135\134\229\164\135\229\174\140\230\136\144")
    else
      self:ShowToast("\230\178\161\230\156\137\229\175\185\229\186\148\229\156\176\229\155\190\239\188\140\229\135\134\229\164\135\229\174\140\230\136\144")
    end
    self:NotifyPrepareComplete(Entry)
    return
  end
  self.PendingTeleport = {
    ScenarioId = ScenarioId,
    EntryKey = GetEntryKey(Entry),
    Info = Info
  }
  self:BindJumpWait()
  if not self:JumpToScenarioMap(Info) then
    self:FinishTeleportAndPrepare()
    return
  end
  self:StartTeleportWaitTimer(JUMP_WAIT_SECONDS)
  self:RefreshStatus()
end

function M:BindPrepareDelegate(ScenarioSys, Entry)
  self:UnbindPrepareDelegate()
  if nil == ScenarioSys or nil == ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared then
    return
  end
  self.PrepareTargetKey = GetEntryKey(Entry)
  self.PrepareDelegateSys = ScenarioSys
  self.PrepareDelegateHandle = ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:Register(self, self.OnScenarioAssetsPrepared)
end

function M:OnScenarioAssetsPrepared(ScenarioID)
  if self.PrepareState ~= PREPARE_STATE_PREPARING then
    return
  end
  if self.SelectedEntry == nil or GetEntryKey(self.SelectedEntry) ~= self.PrepareTargetKey then
    return
  end
  if tonumber(ScenarioID) ~= tonumber(self.SelectedEntry.Id) then
    return
  end
  self:NotifyPrepareComplete(self.SelectedEntry)
end

function M:NotifyPrepareComplete(Entry)
  if self.PrepareState ~= PREPARE_STATE_PREPARING then
    return
  end
  if nil ~= Entry and nil ~= self.SelectedEntry and GetEntryKey(Entry) ~= GetEntryKey(self.SelectedEntry) then
    return
  end
  local OkInfo, Info = pcall(self.GetTaskInfo, self, Entry and Entry.Id)
  if not OkInfo then
    Info = nil
  end
  self:LogConsole(string.format("[DebugScenarioPlay] \229\135\134\229\164\135\229\174\140\230\136\144 | %s %s | \230\188\148\229\135\186=%s \231\155\174\230\160\135 world=%s map=%s", self:FormatWorldDebug(), self:FormatModuleDebug(), FormatEntryLog(Entry), tostring(ToWorldId(Info and (Info.MapId or Info.JumpMap))), tostring(Info and (Info.MapId or Info.JumpMap))))
  self:UnbindPrepareDelegate()
  if self.ApplyScenarioStageSubLevels and not self.bStageAppliedForPrepare then
    self.bStageAppliedForPrepare = true
    self:ApplyScenarioStageSubLevels(self.SelectedEntry or Entry)
  end
  if self.TryWaitStageLoadThenComplete and self:TryWaitStageLoadThenComplete(Entry) then
    return
  end
  self.PrepareState = PREPARE_STATE_READY
  self.PreparedEntryKey = GetEntryKey(self.SelectedEntry)
  if self.ApplyPlayEnvironmentDefaults then
    self:ApplyPlayEnvironmentDefaults(self.SelectedEntry or Entry)
  end
  self:RefreshFilterButtons()
  self:RefreshStatus()
end

function M:UnbindPrepareDelegate()
  if self.PrepareDelegateHandle and self.PrepareDelegateSys and self.PrepareDelegateSys.MultiCastDelegate_OnScenarioAssetsPrepared then
    self.PrepareDelegateSys.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(self.PrepareDelegateHandle)
  end
  self.PrepareDelegateHandle = nil
  self.PrepareDelegateSys = nil
end

return M
