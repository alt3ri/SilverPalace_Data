local M = {}
local Util = require("Module/CommonSubModule/SubModule_GM/DebugModule/ScenarioPlay/DebugScenarioPlayUtil")
local FormatEntryLog = Util.FormatEntryLog
local GetScenarioSys = Util.GetScenarioSys
local PLAY_STATE_WATCH_SECONDS = 120
local PLAY_REQUEST_START_TIMEOUT = 15
local POI_BIRD_HOLD_SECONDS = 5
local POI_BIRD_TOAST_DELAY = 1.0
local POI_BIRD_FADE_OUT_FALLBACK = 2.5
local POI_BIRD_IDLE_WAIT = 1.5
local POI_TRAVEL_IDLE_WAIT = 2.5

local function GetPOITransitionStyleId()
  local Style = _SP.DataManager and _SP.DataManager.DataEnumTypeConfig and _SP.DataManager.DataEnumTypeConfig.ETransitionWidgetStyle
  return Style and Style.Bird or 1
end

local HANDLE_STATE_NAME = {
  [0] = "None",
  [1] = "ActivePrepare",
  [2] = "ActiveStart",
  [3] = "Active",
  [4] = "DeActivePrepare",
  [5] = "DeActiveStart"
}

local function IsInDialogueWorldState()
  local WorldStateSystem = _SP and _SP.WorldStateSystem
  if nil == WorldStateSystem or nil == WorldStateSystem.GetCurrentWorldState then
    return false
  end
  return WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Dialogue
end

function M:GetPlayScenarioFunctionType()
  local EnumConfig = _SP.DataManager and _SP.DataManager.DataEnumTypeConfig
  local FunctionTypeTable = EnumConfig and EnumConfig.NormalConversationFunctionType
  return tonumber(FunctionTypeTable and FunctionTypeTable.PlayScenario) or 2
end

function M:GetConversationNPCType()
  local EnumConfig = _SP.DataManager and _SP.DataManager.DataEnumTypeConfig
  local NPCTypeTable = EnumConfig and EnumConfig.FunctionalNPCType
  return tonumber(NPCTypeTable and NPCTypeTable.NormalConversationNPC) or 102
end

function M:GetConversationNPCTable()
  local Types = _SP.DataManager and _SP.DataManager.DBConfig and _SP.DataManager.DBConfig.TableType
  if nil == Types or nil == _SP.DataManager.GetTable then
    return nil
  end
  local NPCTable = _SP.DataManager:GetTable(Types.C_NormalConversationNPCTable_QD)
  if nil ~= NPCTable and nil ~= next(NPCTable) then
    return NPCTable
  end
  return _SP.DataManager:GetTable(Types.C_NormalConversationNPCTable)
end

local function CollectConversationScenarioIDs(Params)
  local Ids = {}
  if nil == Params then
    return Ids
  end
  if type(Params) == "table" then
    for _, Param in ipairs(Params) do
      local ID = tonumber(Param)
      if nil ~= ID and ID > 0 then
        Ids[#Ids + 1] = ID
      end
    end
    if 0 == #Ids then
      for _, Param in pairs(Params) do
        local ID = tonumber(Param)
        if nil ~= ID and ID > 0 then
          Ids[#Ids + 1] = ID
        end
      end
    end
    return Ids
  end
  local Text = tostring(Params)
  local Single = tonumber(Text)
  if nil ~= Single then
    if Single > 0 then
      Ids[#Ids + 1] = Single
    end
    return Ids
  end
  for Piece in string.gmatch(Text, "[^,#]+") do
    local ID = tonumber(Piece)
    if nil ~= ID and ID > 0 then
      Ids[#Ids + 1] = ID
    end
  end
  return Ids
end

function M:FindConversationNPCsByScenario(ScenarioID)
  local Rows = {}
  ScenarioID = tonumber(ScenarioID)
  if nil == ScenarioID then
    return Rows
  end
  local NPCTable = self:GetConversationNPCTable()
  if nil == NPCTable then
    return Rows
  end
  local PlayScenarioFunctionType = self:GetPlayScenarioFunctionType()
  for _, Row in pairs(NPCTable) do
    if tonumber(Row.FunctionType1) == PlayScenarioFunctionType then
      local ScenarioIDs = CollectConversationScenarioIDs(Row.Param11)
      local bMatch = false
      for i = 1, #ScenarioIDs do
        if ScenarioIDs[i] == ScenarioID then
          bMatch = true
          break
        end
      end
      if bMatch then
        Rows[#Rows + 1] = {Row = Row, ScenarioIDs = ScenarioIDs}
      end
    end
  end
  table.sort(Rows, function(A, B)
    return (tonumber(A.Row.ID) or 0) < (tonumber(B.Row.ID) or 0)
  end)
  return Rows
end

function M:MakeDebugFunctionalNPCID()
  self.DebugFunctionalNPCIDSeq = (self.DebugFunctionalNPCIDSeq or 0) + 1
  return -self.DebugFunctionalNPCIDSeq
end

function M:SpawnFunctionalNPCNearPlayer(Row, ID)
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local RoleManager = CurrentModule and CurrentModule:GetSubModule("RoleManager")
  local FunctionalNPCModule = CurrentModule and CurrentModule:GetSubModule("FunctionalNPCModule")
  if nil == RoleManager or nil == FunctionalNPCModule then
    return false
  end
  local FunctionalNPCSystem = FunctionalNPCModule:GetSubModuleSystem("FunctionalNPC")
  if nil == FunctionalNPCSystem then
    return false
  end
  if self.EnableConversationNPCFunctional then
    self:EnableConversationNPCFunctional()
  end
  local X, Y, Z = RoleManager:GetCurrentCharacterFeetLocation()
  local FootLocation = _SP.TypeConversion.toUEVector(_SP.BaseType.FVector:new(X, Y, Z))
  local PlayerRot = RoleManager:GetCharacterTransform().Rotation:ToRotator()
  local SpawnLocation = FootLocation + PlayerRot:GetForwardVector() * 200
  SpawnLocation = _SP.BaseType.FVector:new(SpawnLocation.X, SpawnLocation.Y, SpawnLocation.Z)
  local SpawnRot = _SP.BaseType.FRotator:new(PlayerRot.Pitch, PlayerRot.Yaw + 180, PlayerRot.Roll)
  local NPCData = {}
  NPCData.TemplateID = tonumber(Row.ID)
  NPCData.ID = ID
  NPCData.StartState = 0
  NPCData.Position = SpawnLocation
  NPCData.Rotation = SpawnRot
  NPCData.Type = self:GetConversationNPCType()
  NPCData.NPCInfoID = tonumber(Row.NPCInfoID) or 0
  FunctionalNPCSystem.ExtraFunctionalNPCList[ID] = NPCData
  FunctionalNPCSystem:UpdateInstanceStateCache(ID, UE.ESPLEInstancesState.Load)
  FunctionalNPCSystem:HandleSingleInstanceStateChange(UE.ESPLEInstancesState.Load, NPCData, false, false)
  FunctionalNPCSystem:UpdateInstanceStateCache(ID, UE.ESPLEInstancesState.Active)
  FunctionalNPCSystem:HandleSingleInstanceStateChange(UE.ESPLEInstancesState.Active, NPCData, false, false)
  return true
end

function M:CreateScenarioConversationNPC(Entry, Rows)
  local ScenarioID = tonumber(Entry and Entry.Id)
  Rows = Rows or self:FindConversationNPCsByScenario(ScenarioID)
  if 0 == #Rows then
    self:ShowToast("\230\178\161\230\156\137\229\175\185\229\186\148\231\154\132\228\186\164\228\186\146NPC")
    self:LogConsole(string.format("[DebugScenarioPlay] \230\178\161\230\156\137 PlayScenario \228\186\164\228\186\146NPC %s", FormatEntryLog(Entry)))
    return false
  end
  local Info = Rows[1]
  local ID = self:MakeDebugFunctionalNPCID()
  if not self:SpawnFunctionalNPCNearPlayer(Info.Row, ID) then
    self:ShowToast("\229\136\155\229\187\186\228\186\164\228\186\146NPC\229\164\177\232\180\165")
    self:LogConsole(string.format("[DebugScenarioPlay] \229\136\155\229\187\186\228\186\164\228\186\146NPC\229\164\177\232\180\165 %s", FormatEntryLog(Entry)))
    return false
  end
  local MoreText = ""
  if #Rows > 1 then
    MoreText = string.format("\239\188\140\229\140\185\233\133\141 %d \230\157\161\239\188\140\231\148\168\231\172\172\228\184\128\230\157\161", #Rows)
  end
  self:ShowToast("\229\183\178\229\156\168\232\186\171\230\151\129\229\136\155\229\187\186\228\186\164\228\186\146NPC\239\188\140\233\157\160\232\191\145\230\140\137\233\128\137\233\161\185\230\146\173\230\148\190\239\188\155\228\186\186\230\181\129\231\173\137\229\188\128\230\146\173\229\144\142\229\188\186\229\136\182\229\133\179")
  self:LogConsole(string.format("[DebugScenarioPlay] \229\136\155\229\187\186\228\186\164\228\186\146NPC \229\174\158\228\190\139:%s \230\168\161\230\157\191:%s \229\137\167\230\131\133:%s%s", tostring(ID), tostring(Info.Row.ID), tostring(ScenarioID), MoreText))
  return true
end

function M:SampleScenarioPlayState()
  local ScenarioSys = GetScenarioSys(self.DebugPanel)
  local Player = ScenarioSys and ScenarioSys.OnlyPlayingPlayer
  local Handle = ScenarioSys and ScenarioSys.GameplaySystemHandle
  local HandleState = Handle and Handle.State
  return {
    InDialogue = IsInDialogueWorldState(),
    ScenarioId = Player and Player.ScenarioInstanceID or nil,
    GameplayControl = ScenarioSys and ScenarioSys.bInGameplaySystemControl or false,
    HandleState = HandleState
  }
end

function M:LogScenarioPlayState()
  local Sample = self:SampleScenarioPlayState()
  local Key = string.format("%s|%s|%s|%s", tostring(Sample.InDialogue), tostring(Sample.ScenarioId), tostring(Sample.GameplayControl), tostring(Sample.HandleState))
  if Key == self.ScenarioPlayStateKey then
    return Sample
  end
  self.ScenarioPlayStateKey = Key
  local StateName = HANDLE_STATE_NAME[Sample.HandleState] or tostring(Sample.HandleState)
  _SP.Logger.Log(string.format("[DebugScenarioPlay] inDialogue=%s scenarioId=%s gameplayControl=%s handleState=%s(%s)", tostring(Sample.InDialogue), tostring(Sample.ScenarioId), tostring(Sample.GameplayControl), tostring(Sample.HandleState), StateName))
  return Sample
end

function M:StartScenarioPlayStateWatch()
  self.ScenarioPlayStateKey = nil
  self.ScenarioPlayStateElapsed = 0
  self.ScenarioPlayStateSeen = false
  self:LogScenarioPlayState()
  if nil ~= self.ScenarioPlayStateTickHandle then
    return
  end
  if nil == _SP.LuaCoreTicker or nil == _SP.LuaCoreTicker.RegisterLuaCoreTick_Global then
    return
  end
  self.ScenarioPlayStateTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_Global(self, self.OnScenarioPlayStateTick)
end

function M:StopScenarioPlayStateWatch()
  if self.ScenarioPlayStateTickHandle and _SP.LuaCoreTicker and _SP.LuaCoreTicker.UnRegisterLuaCoreTick_Global then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_Global(self.ScenarioPlayStateTickHandle)
  end
  self.ScenarioPlayStateTickHandle = nil
  self.ScenarioPlayStateElapsed = nil
  self.ScenarioPlayStateKey = nil
  self.ScenarioPlayStateSeen = nil
end

function M:OnScenarioPlayStateTick(DeltaTime)
  self.ScenarioPlayStateElapsed = (self.ScenarioPlayStateElapsed or 0) + (DeltaTime or 0)
  local Sample = self:LogScenarioPlayState()
  local bPlaying = Sample.InDialogue or Sample.ScenarioId ~= nil or nil ~= Sample.HandleState and Sample.HandleState > 0
  if bPlaying and not self.ScenarioPlayStateSeen then
    self:LogConsole(string.format("[DebugScenarioPlay] \230\188\148\229\135\186\229\188\128\229\167\139 | %s %s | \229\143\165\230\159\132\231\138\182\230\128\129=%s \229\175\185\232\175\157\230\128\129=%s", self:FormatWorldDebug(), self:FormatModuleDebug(), tostring(Sample.HandleState), tostring(Sample.InDialogue)))
  end
  if bPlaying then
    self.ScenarioPlayStateSeen = true
    self.bPlayRequested = nil
  end
  if self.bPlayRequested and not bPlaying and self.ScenarioPlayStateElapsed >= PLAY_REQUEST_START_TIMEOUT then
    self.bPlayRequested = nil
  end
  if self.TryApplyPlayEnvironmentPOIOnPlayStart then
    self:TryApplyPlayEnvironmentPOIOnPlayStart(self.SelectedEntry, bPlaying)
  end
  local bBackToIdle = self.ScenarioPlayStateSeen and not Sample.InDialogue and Sample.ScenarioId == nil and (nil == Sample.HandleState or 0 == Sample.HandleState)
  if bBackToIdle and not self.bPlayRequested then
    self:LogConsole(string.format("[DebugScenarioPlay] \229\155\158\229\136\176\231\169\186\233\151\178 | %s %s", self:FormatWorldDebug(), self:FormatModuleDebug()))
    if self.RestoreScenarioStageSubLevels then
      self:RestoreScenarioStageSubLevels()
    end
    if self.bKeepPrepareCheatMove then
      self:EnablePrepareCheatMove()
      if self:IsPrepareCheatMoveOn() then
        self:StopScenarioPlayStateWatch()
        return
      end
    end
  end
  local bWaitingForDialogue = self.bClosePOIOnDialogueOnly and Sample.InDialogue ~= true
  local bIdleAndSettled = bBackToIdle and not self.bPlayRequested and not bPlaying
  if not (not bIdleAndSettled or self.bKeepPrepareCheatMove) or not bPlaying and not bWaitingForDialogue and self.ScenarioPlayStateElapsed >= PLAY_STATE_WATCH_SECONDS then
    self:StopScenarioPlayStateWatch()
  end
end

local POIPlaySession = {}

local function SnapshotPlayEntry(Entry)
  if nil == Entry then
    return nil
  end
  return {
    Id = Entry.Id,
    PlayType = Entry.PlayType,
    Name = Entry.Name
  }
end

function M:HasPOIPlayRisk(Entry)
  if self.FormatPOIVisibilityLine == nil then
    return false
  end
  local _, bRisk = self:FormatPOIVisibilityLine(Entry)
  return true == bRisk
end

function POIPlaySession.ForceHideBirdVisual()
  local Cpp = _SP.UIManager and _SP.UIManager.UIManager
  local Bird = Cpp and Cpp.TransitionWidgetController
  if Bird and Bird.ForceEndCurrentTransition then
    Bird:ForceEndCurrentTransition()
  end
end

function POIPlaySession.ForceEndBlack()
  local TransitionID = POIPlaySession.TransitionID
  POIPlaySession.TransitionID = nil
  if nil ~= TransitionID and _SP.UIManager and _SP.UIManager.EndTransition and (not _SP.UIManager.HasTransition or not not _SP.UIManager:HasTransition(TransitionID)) then
    _SP.UIManager:EndTransition(TransitionID, 0, "DebugScenarioPlay:POIRiskForceEnd")
  end
end

function POIPlaySession.ClearTick()
  if POIPlaySession.TickHandle and _SP.LuaCoreTicker and _SP.LuaCoreTicker.UnRegisterLuaCoreTick_Global then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_Global(POIPlaySession.TickHandle)
  end
  POIPlaySession.TickHandle = nil
  POIPlaySession.Elapsed = nil
  POIPlaySession.Wait = nil
  POIPlaySession.Phase = nil
  POIPlaySession.bToastShown = nil
  POIPlaySession.bPlayed = nil
end

function POIPlaySession.Cancel()
  POIPlaySession.bWaitingPlay = false
  POIPlaySession.ClearTick()
  POIPlaySession.Entry = nil
  POIPlaySession.Owner = nil
  POIPlaySession.ForceEndBlack()
end

function POIPlaySession.IsTransitionIdle()
  if POIPlaySession.TransitionID ~= nil and _SP.UIManager and _SP.UIManager.HasTransition and _SP.UIManager:HasTransition(POIPlaySession.TransitionID) then
    return false
  end
  local Owner = POIPlaySession.Owner
  if Owner and Owner.GetTransitionIdleBlockReason then
    return nil == Owner:GetTransitionIdleBlockReason()
  end
  local Transition = _SP.UIManager and _SP.UIManager.UITransitionController
  if nil == Transition then
    return true
  end
  if Transition.IsAnyTransitionWidgetVisible and Transition:IsAnyTransitionWidgetVisible() == true then
    return false
  end
  if Transition.IsTransitioning and true == Transition:IsTransitioning() then
    return false
  end
  return true
end

function POIPlaySession.TryPlayNow()
  if POIPlaySession.bPlayed then
    return
  end
  POIPlaySession.bPlayed = true
  POIPlaySession.bWaitingPlay = false
  local Owner = POIPlaySession.Owner
  local Entry = POIPlaySession.Entry
  local bStillBusy = not POIPlaySession.IsTransitionIdle()
  POIPlaySession.Owner = nil
  POIPlaySession.Entry = nil
  POIPlaySession.ForceEndBlack()
  if bStillBusy then
    POIPlaySession.ForceHideBirdVisual()
  end
  if Owner and Owner.EndPrepareLoadingAnim then
    Owner:EndPrepareLoadingAnim()
  end
  POIPlaySession.ClearTick()
  if nil ~= Owner and nil ~= Entry then
    Owner:ExecutePlaySelectedScenario(Entry)
  end
end

function POIPlaySession.OnBlackFadeOutEnd()
  if POIPlaySession.Phase == "waitIdle" or POIPlaySession.bPlayed then
    return
  end
  if POIPlaySession.Phase ~= "fadeout" then
    return
  end
  POIPlaySession.Phase = "waitIdle"
  POIPlaySession.Elapsed = 0
  POIPlaySession.Wait = POI_BIRD_IDLE_WAIT
  POIPlaySession.bWaitingPlay = true
  if POIPlaySession.IsTransitionIdle() then
    POIPlaySession.TryPlayNow()
  end
end

function POIPlaySession.ShowToastOnce()
  if POIPlaySession.bToastShown then
    return
  end
  POIPlaySession.bToastShown = true
  local Owner = POIPlaySession.Owner
  if Owner and Owner.NotifyLoadPOIToast then
    Owner:NotifyLoadPOIToast(POIPlaySession.Entry)
  end
end

function POIPlaySession.OnBirdInEnd()
  if POIPlaySession.Phase ~= "bird" then
    return
  end
  POIPlaySession.ShowToastOnce()
end

function POIPlaySession.BeginWaitThenBird()
  POIPlaySession.Elapsed = 0
  POIPlaySession.Wait = POI_TRAVEL_IDLE_WAIT
  POIPlaySession.Phase = "waitTravelIdle"
  POIPlaySession.bToastShown = false
  local Owner = POIPlaySession.Owner
  if Owner and Owner.EndPrepareLoadingAnim then
    Owner:EndPrepareLoadingAnim()
  end
  if POIPlaySession.IsTransitionIdle() then
    POIPlaySession.StartBird()
  end
end

function POIPlaySession.StartBird()
  if POIPlaySession.Phase == "bird" then
    return
  end
  POIPlaySession.Elapsed = 0
  POIPlaySession.Wait = POI_BIRD_HOLD_SECONDS
  POIPlaySession.Phase = "bird"
  POIPlaySession.bToastShown = false
  if _SP.UIManager and _SP.UIManager.StartTransition then
    POIPlaySession.TransitionID = _SP.UIManager:StartTransition(GetPOITransitionStyleId(), nil, "DebugScenarioPlay:POIRisk")
    if POIPlaySession.TransitionID and _SP.UIManager.SetTransitionDelegate then
      _SP.UIManager:SetTransitionDelegate(POIPlaySession.TransitionID, POIPlaySession, POIPlaySession.OnBirdInEnd, nil)
    end
  end
end

function POIPlaySession.StartFadeOut()
  POIPlaySession.Elapsed = 0
  POIPlaySession.Wait = POI_BIRD_FADE_OUT_FALLBACK
  POIPlaySession.Phase = "fadeout"
  POIPlaySession.bWaitingPlay = true
  local TransitionID = POIPlaySession.TransitionID
  if nil == TransitionID then
    POIPlaySession.OnBlackFadeOutEnd()
    return
  end
  if _SP.UIManager and _SP.UIManager.SetTransitionDelegate then
    _SP.UIManager:SetTransitionDelegate(TransitionID, POIPlaySession, nil, POIPlaySession.OnBlackFadeOutEnd)
  end
  if _SP.UIManager.HasTransition and not _SP.UIManager:HasTransition(TransitionID) then
    POIPlaySession.OnBlackFadeOutEnd()
    return
  end
  _SP.UIManager:EndTransition(TransitionID, nil, "DebugScenarioPlay:POIRiskEnd")
end

function POIPlaySession:OnTick(DeltaTime)
  POIPlaySession.Elapsed = (POIPlaySession.Elapsed or 0) + (tonumber(DeltaTime) or 0)
  local Elapsed = POIPlaySession.Elapsed or 0
  if POIPlaySession.Phase == "waitTravelIdle" then
    if POIPlaySession.IsTransitionIdle() or Elapsed >= (POIPlaySession.Wait or POI_TRAVEL_IDLE_WAIT) then
      if not POIPlaySession.IsTransitionIdle() then
        POIPlaySession.ForceHideBirdVisual()
      end
      POIPlaySession.StartBird()
    end
    return
  end
  if POIPlaySession.Phase == "bird" then
    if not POIPlaySession.bToastShown and Elapsed >= POI_BIRD_TOAST_DELAY then
      POIPlaySession.ShowToastOnce()
    end
    if Elapsed >= (POIPlaySession.Wait or POI_BIRD_HOLD_SECONDS) then
      POIPlaySession.StartFadeOut()
    end
    return
  end
  if POIPlaySession.Phase == "fadeout" then
    if Elapsed >= (POIPlaySession.Wait or POI_BIRD_FADE_OUT_FALLBACK) then
      POIPlaySession.OnBlackFadeOutEnd()
    end
    return
  end
  if POIPlaySession.Phase == "waitIdle" and (POIPlaySession.IsTransitionIdle() or Elapsed >= (POIPlaySession.Wait or POI_BIRD_IDLE_WAIT)) then
    POIPlaySession.TryPlayNow()
  end
end

function M:CancelPOIPlayDelay()
  POIPlaySession.Cancel()
end

function M:BeginPOIPlayDelay(Entry)
  POIPlaySession.Cancel()
  POIPlaySession.Owner = self
  POIPlaySession.Entry = SnapshotPlayEntry(Entry)
  POIPlaySession.BeginWaitThenBird()
  if _SP.LuaCoreTicker and _SP.LuaCoreTicker.RegisterLuaCoreTick_Global then
    POIPlaySession.TickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_Global(POIPlaySession, POIPlaySession.OnTick)
  else
    POIPlaySession.ShowToastOnce()
    POIPlaySession.StartFadeOut()
  end
end

function M:PlaySelectedScenario(Entry)
  if nil == Entry or nil == Entry.Id then
    return
  end
  if Entry.PlayType == "D" then
    if self.NotifyLoadPOIToast then
      self:NotifyLoadPOIToast(Entry)
    end
    self:ShowToast("D \231\177\187\233\157\160\232\191\145\229\144\142\232\135\170\229\138\168\230\146\173\239\188\140\228\184\141\231\148\168\229\138\160\232\189\189")
    self:LogConsole(string.format("[DebugScenarioPlay] D \231\177\187\228\184\141\232\181\176\229\138\160\232\189\189 %s", FormatEntryLog(Entry)))
    return
  end
  if self:HasPOIPlayRisk(Entry) then
    self:BeginPOIPlayDelay(Entry)
    return
  end
  self:ExecutePlaySelectedScenario(Entry)
end

function M:ExecutePlaySelectedScenario(Entry)
  if nil == Entry or nil == Entry.Id then
    return
  end
  self.bPlayRequested = true
  if self.ApplyPlayEnvironmentPOI then
    self.bPOIClosedForCurrentPlay = false
    self:ApplyPlayEnvironmentPOI(Entry)
  end
  if self.ApplyScenarioStageSubLevels and not self:IsScenarioStageAppliedFor(Entry) then
    self:ApplyScenarioStageSubLevels(Entry)
  end
  if self.TryWaitStageLoadThenComplete and self:TryWaitStageLoadThenComplete(Entry, function()
    self:ExecutePlaySelectedScenario(Entry)
  end) then
    return
  end
  if Entry.PlayType == "E1" then
    self:CreateScenarioConversationNPC(Entry)
    self:StartScenarioPlayStateWatch()
    return
  end
  local ConversationRows
  if Entry.PlayType == "C" then
    ConversationRows = self:FindConversationNPCsByScenario(Entry.Id)
  end
  if nil ~= ConversationRows and #ConversationRows > 0 then
    self:CreateScenarioConversationNPC(Entry, ConversationRows)
    self:StartScenarioPlayStateWatch()
    return
  end
  local ScenarioSys = GetScenarioSys(self.DebugPanel) or GetScenarioSys(nil)
  if nil == ScenarioSys then
    self:ShowToast("ScenarioSys \228\184\186\231\169\186\239\188\140\230\151\160\230\179\149\230\146\173\230\148\190")
    return
  end
  self:LogConsole(string.format("[DebugScenarioPlay] \229\188\128\230\146\173\229\137\141 | %s %s | \230\188\148\229\135\186=%s", self:FormatWorldDebug(), self:FormatModuleDebug(), FormatEntryLog(Entry)))
  if ScenarioSys.StopPlayers then
    pcall(ScenarioSys.StopPlayers, ScenarioSys, {})
  end
  local PlayerParams = ScenarioSys.GetPlayerParams and ScenarioSys.GetPlayerParams()
  if nil == PlayerParams then
    self:ShowToast("\230\151\160\230\179\149\229\136\155\229\187\186\230\146\173\230\148\190\229\143\130\230\149\176")
    return
  end
  PlayerParams.ScenarioInstanceIDs = {
    tonumber(Entry.Id)
  }
  PlayerParams.PlayReason = "DebugScenarioPlay:OnLoadClicked"
  self:LogConsole(string.format("[DebugScenarioPlay] \230\146\173\230\148\190\230\188\148\229\135\186: %s", FormatEntryLog(Entry)))
  ScenarioSys:ControllerPlay(PlayerParams)
  self:StartScenarioPlayStateWatch()
end

return M
