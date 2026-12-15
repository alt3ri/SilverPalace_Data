local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Failure = require(Match3ModulePath .. "Core/Match3Failure")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3NativeAdapter = require(Match3ModulePath .. "Presentation/Match3NativeAdapter")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3ObstacleGuide = require(Match3ModulePath .. "Session/Match3ObstacleGuide")
local Match3FailureArtifact = require(Match3ModulePath .. "Diagnostics/Match3FailureArtifact")
local Json = require("Util/Json/dkjson")
local Match3PlaybackRecoveryTests = {}

local function LoadController()
  local Path = Match3ModulePath .. "Controller/c_UMG_Match3GameTest_Main"
  local PreviousProject, PreviousDefinition = _SP, package.loaded[Path]
  if not _SP or not _SP.MakeClass then
    local OfflineProject = {
      Logger = PreviousProject and PreviousProject.Logger
    }
    
    function OfflineProject.MakeClass()
      local Definition = {}
      return Definition
    end
    
    _SP = OfflineProject
  end
  local bLoaded, Definition = Match3Failure.Try(require, Path)
  _SP, package.loaded[Path] = PreviousProject, PreviousDefinition
  if not bLoaded then
    return Match3Failure.Reject(Definition)
  end
  return Definition
end

local function MakeWidget()
  local Widget = {Snapshots = 0, Submissions = 0}
  
  function Widget:GetCapabilities()
    return Json.encode({
      version = 2,
      lifecycle = true,
      pooledUMG = true,
      visualStateVersion = 1,
      textPresentationVersion = 1,
      imagePresentationVersion = 1,
      anchorEffectsVersion = 1,
      screenEffects = true,
      projectTextTargetsVersion = 1,
      inputContextVersion = not self.bOldInput and 1 or nil
    })
  end
  
  function Widget:PrepareResources()
    self.LastOperation = "prepare"
    return not self.bRejectResources
  end
  
  function Widget:BindTextPresentationTarget()
    return not self.bRejectHUDBinding
  end
  
  function Widget:BindImagePresentationTarget()
    return true
  end
  
  function Widget:ApplySnapshot(Text)
    self.LastOperation = "snapshot"
    self.Snapshots = self.Snapshots + 1
    self.LastSnapshot = Json.decode(Text)
    return not self.bRejectSnapshot
  end
  
  function Widget:SubmitBatch(Text)
    self.LastOperation = "submit"
    self.Submissions = self.Submissions + 1
    self.LastBatch = Json.decode(Text)
    if self.bSynchronousIdle then
      self.Adapter:Receive(Json.encode({
        kind = "idle",
        session = self.Adapter.SessionId,
        batch = self.LastBatch.batch,
        revision = self.LastBatch.toRevision
      }))
    end
    return not self.bRejectSubmit
  end
  
  function Widget:SetVisualStateContext()
    return not self.bRejectContext
  end
  
  function Widget:SetInteractionPolicy(bEnabled)
    self.bInputEnabled = bEnabled
  end
  
  function Widget:SetPlaybackState(bPaused)
    if self.bRejectPause then
      return Match3Failure.Reject("PauseRejected")
    end
    self.bPaused = bPaused
  end
  
  function Widget:SetVisibility(Value)
    self.Visibility = Value
  end
  
  function Widget:GetLastError()
    if self.LastOperation == "prepare" and self.bRejectResources then
      return "InjectedResourceFailure"
    end
    if self.bRejectHUDBinding then
      return "InjectedHUDBindingFailure"
    end
    return self.LastOperation == "snapshot" and self.bRejectSnapshot and "RecoverySnapshotRejected" or "SubmissionRejected"
  end
  
  function Widget:CancelSession()
    self.bCancelled = true
  end
  
  return Widget
end

local function MakeController(Catalog)
  local Widget = MakeWidget()
  local Controller = setmetatable({
    Session = Match3Session.New(require(Match3ModulePath .. "Data/Match3BombExplosionDemoLevel"), Catalog),
    Configuration = Match3ConfigLoader.Load(),
    Guide = Match3ObstacleGuide.New(),
    bActive = true,
    Mode = 1,
    PlaybackSpeed = 1,
    Scene = Widget,
    Generation = 0,
    Visibility = {},
    Texts = {},
    Logs = {}
  }, {
    __index = LoadController()
  })
  
  function Controller:_Text(Name, Text)
    self.Texts[Name] = tostring(Text)
  end
  
  function Controller:_Visible(Name, bShown)
    self.Visibility[Name] = bShown
  end
  
  function Controller:_Log(Text)
    self.Logs[#self.Logs + 1] = Text
  end
  
  function Controller:_RefreshHUD()
    self.Refreshes = (self.Refreshes or 0) + 1
  end
  
  Controller.Native = Match3NativeAdapter.New(Widget, "RecoveryTest", Controller.Configuration, function(Event)
    Controller.Events = (Controller.Events or 0) + 1
    if Event.kind == "idle" then
      Controller.LastIdleRevision = Controller.Native.Revision
    end
  end)
  Widget.Adapter = Controller.Native
  Controller.WidgetBP = {BoardScene = Widget}
  for _, Name in ipairs({
    Controller.Configuration.HUD.ScoreWidgetName,
    Controller.Configuration.HUD.MovesWidgetName,
    Controller.Configuration.HUD.StarsWidgetName
  }) do
    Controller.WidgetBP[Name] = {}
  end
  for _, Binding in ipairs(Controller.Configuration.Inventory.ItemBindings) do
    Controller.WidgetBP[Binding.WidgetName] = {}
  end
  for _, Names in ipairs({
    Controller.Configuration.HUD.GoalWidgetNames,
    Controller.Configuration.HUDGraphics.GoalWidgetNames,
    Controller.Configuration.HUDGraphics.StarUnlitWidgetNames,
    Controller.Configuration.HUDGraphics.StarLitWidgetNames
  }) do
    for _, Name in ipairs(Names) do
      Controller.WidgetBP[Name] = {}
    end
  end
  Match3Harness.Eq(Controller.Native:Snapshot(Controller.Session.board), true)
  return Controller, Widget
end

local function WithBuildReplacement(Replacement, Callback)
  local Original = Match3PresentationPlan.Build
  
  function Match3PresentationPlan.Build(...)
    return Replacement(Original, ...)
  end
  
  local bCompleted, Reason = Match3Failure.Try(Callback)
  Match3PresentationPlan.Build = Original
  if not bCompleted then
    return Match3Failure.Reject(Reason)
  end
end

local function RunCases(Catalog, ArtifactIO)
  local Command = {
    kind = "item",
    item = "Hammer",
    r = 3,
    c = 3
  }
  for _, FailureKind in ipairs({
    "build",
    "capability",
    "encode",
    "submit",
    "nativeCall"
  }) do
    local Controller, Widget = MakeController(Catalog)
    local ExpectedSession = Match3Session.New(Controller.Session.board.level, Catalog)
    Match3Harness.Eq(ExpectedSession:Command(Command).ok, true)
    local Expected = Match3Util.Encode(ExpectedSession.board)
    WithBuildReplacement(function(Original, Board, Previous, ...)
      if Previous and "build" == FailureKind then
        return Match3Failure.Reject("InjectedBuildFailure")
      end
      local Packet = Original(Board, Previous, ...)
      if Previous and "capability" == FailureKind then
        Packet.camera = {}
      elseif Previous and "encode" == FailureKind then
        Packet.CyclicTestValue = Packet
      end
      return Packet
    end, function()
      Widget.bRejectSubmit = "submit" == FailureKind
      if "nativeCall" == FailureKind then
        Widget.SubmitBatch = nil
      end
      Controller:_SubmitCommand(Command)
    end)
    Match3Harness.Eq(Match3Util.Encode(Controller.Session.board), Expected, "\229\143\170\230\143\144\228\186\164\228\184\128\230\172\161\232\167\132\229\136\153\239\188\154" .. FailureKind)
    Match3Harness.Eq(Widget.Snapshots, 2, "\230\175\143\228\184\170\229\164\177\232\180\165\233\152\182\230\174\181\233\131\189\229\176\157\232\175\149\230\129\162\229\164\141\239\188\154" .. FailureKind)
    Match3Harness.Eq(Controller.Native.Revision, 1)
    Match3Harness.Eq(Controller.Native.State, "ready")
    Match3Harness.Eq(Controller.Native.Failure.state, "recovered")
    Match3Harness.Eq(Controller.Native.bFaulted, false)
    Match3Harness.Eq(Widget.bInputEnabled, true)
    Match3Harness.Eq(Controller.Native.PendingBatchId, nil)
  end
  local Faulted, FaultWidget = MakeController(Catalog)
  FaultWidget.bRejectSubmit, FaultWidget.bRejectSnapshot = true, true
  ArtifactIO.bRejectWrite = true
  local PreviousWrites = ArtifactIO.writes
  Faulted:_SubmitCommand(Command)
  Match3Harness.Eq(Faulted.FailureArtifactResult.ok, false, "\229\134\153\231\155\152\229\164\177\232\180\165\228\184\141\228\188\170\232\163\133\232\144\189\231\155\152\230\136\144\229\138\159")
  Match3Harness.Eq(ArtifactIO.writes, PreviousWrites + 1)
  Match3Harness.Eq(ArtifactIO.lastRecord.failure.reason, "SubmissionRejected")
  Match3Harness.Eq(ArtifactIO.lastRecord.failure.recoveryReason, "RecoverySnapshotRejected")
  Match3Harness.Eq(ArtifactIO.lastRecord.committedBoard.revision, 1)
  Match3Harness.Eq(ArtifactIO.lastRecord.acceptanceEligible, false)
  Faulted:_PresentationFailure("\233\135\141\229\164\141\233\128\154\231\159\165")
  Match3Harness.Eq(ArtifactIO.writes, PreviousWrites + 1, "\229\144\140\228\184\128\230\149\133\233\154\156\228\184\141\229\143\141\229\164\141\229\134\153\231\155\152")
  ArtifactIO.bRejectWrite = false
  local Authority = Match3Util.Encode(Faulted.Session.board)
  Match3Harness.Eq(Faulted.Session.board.revision, 1)
  Match3Harness.Eq(Faulted.Native.Revision, 0, "\229\164\177\232\180\165\230\129\162\229\164\141\228\184\141\232\131\189\229\143\145\229\184\131\230\150\176\230\152\190\231\164\186\231\137\136\230\156\172")
  Match3Harness.Eq(Faulted.Native.State, "faulted")
  Match3Harness.Eq(Faulted.Native.Failure.reason, "SubmissionRejected")
  Match3Harness.Eq(Faulted.Native.Failure.recoveryReason, "RecoverySnapshotRejected")
  Match3Harness.Eq(Faulted.Session.paused, true)
  Match3Harness.Eq(FaultWidget.bInputEnabled, false)
  Match3Harness.Eq(Faulted.Visibility.Text_BuildState, true)
  Faulted:_SubmitCommand(Command)
  Faulted.Native:Receive(Json.encode({
    kind = "idle",
    session = "RecoveryTest",
    batch = 1,
    revision = 1
  }))
  Faulted.Native:Receive(Json.encode({
    kind = "cell",
    session = "RecoveryTest",
    batch = 1,
    revision = 1,
    r = 0,
    c = 0
  }))
  Match3Harness.Eq(Faulted.Events, nil, "\230\149\133\233\154\156\228\184\141\232\131\189\228\188\170\232\163\133idle\230\136\150\231\187\167\231\187\173\230\142\165\230\148\182\232\190\147\229\133\165")
  Match3Harness.Eq(Faulted.Native:Snapshot(Faulted.Session.board), false, "\230\149\133\233\154\156\228\184\141\229\133\129\232\174\184\229\142\159\229\156\176\229\129\183\229\129\183\232\167\163\233\148\129")
  Faulted:_Dialog("exit", "\233\128\128\229\135\186")
  Faulted:_CloseDialog()
  Match3Harness.Eq(Faulted.Session.paused, true)
  Match3Harness.Eq(Match3Util.Encode(Faulted.Session.board), Authority)
  local BuildFault, BuildFaultWidget = MakeController(Catalog)
  WithBuildReplacement(function()
    return Match3Failure.Reject("BuildAndRecoveryFailure")
  end, function()
    BuildFault:_SubmitCommand(Command)
  end)
  Match3Harness.Eq(BuildFault.Native.bFaulted, true)
  Match3Harness.Eq(BuildFaultWidget.Snapshots, 1, "\230\129\162\229\164\141\230\158\132\229\187\186\229\164\177\232\180\165\228\184\141\232\176\131\231\148\168\229\142\159\231\148\159")
  Match3Harness.Eq(BuildFault.Native.Failure.reason, "BuildAndRecoveryFailure")
  Match3Harness.Eq(BuildFault.Native.Failure.recoveryReason, "BuildAndRecoveryFailure")
  local Sync, SyncWidget = MakeController(Catalog)
  SyncWidget.bSynchronousIdle = true
  Sync:_SubmitCommand(Command)
  Match3Harness.Eq(Sync.LastIdleRevision, 1, "\229\144\140\230\173\165idle\229\143\170\232\131\189\229\156\168\231\137\136\230\156\172\229\143\145\229\184\131\229\144\142\233\128\154\231\159\165")
  Match3Harness.Eq(Sync.Native.bPlaying, false)
  local RejectedSync, RejectedWidget = MakeController(Catalog)
  RejectedWidget.bSynchronousIdle, RejectedWidget.bRejectSubmit = true, true
  RejectedSync:_SubmitCommand(Command)
  Match3Harness.Eq(RejectedSync.Events, nil, "\232\162\171\230\139\146\231\187\157\230\137\185\230\172\161\231\154\132\229\144\140\230\173\165idle\228\184\141\232\131\189\230\179\132\230\188\143")
  local Input = MakeController(Catalog)
  Input:_SubmitCommand(Command)
  Input.Native:Receive(Json.encode({
    kind = "idle",
    session = "RecoveryTest",
    batch = 1,
    revision = 1
  }))
  local EventCount = Input.Events
  for _, Event in ipairs({
    {batch = 0, revision = 0},
    {batch = 0, revision = 1},
    {batch = 1, revision = 0},
    {}
  }) do
    Event.kind, Event.session, Event.r, Event.c = "cell", "RecoveryTest", 0, 0
    Input.Native:Receive(Json.encode(Event))
  end
  Match3Harness.Eq(Input.Events, EventCount, "\229\144\140\228\188\154\232\175\157\230\151\167\231\137\136\230\156\172/\231\188\186\229\176\145\231\137\136\230\156\172\232\190\147\229\133\165\228\184\162\229\188\131")
  Input.Native:Receive(Json.encode({
    kind = "cell",
    session = "RecoveryTest",
    batch = 1,
    revision = 1,
    r = 0,
    c = 0
  }))
  Match3Harness.Eq(Input.Events, EventCount + 1)
  local OldWidget = MakeWidget()
  OldWidget.bOldInput = true
  local OldAdapter = Match3NativeAdapter.New(OldWidget, "old-input", Input.Configuration, function()
    return Match3Failure.Reject("\230\151\167\232\190\147\229\133\165\228\184\141\229\190\151\233\128\154\231\159\165\233\161\181\233\157\162")
  end)
  local bBound, OldReason = Match3Failure.Try(OldAdapter.BindHUD, OldAdapter, {})
  Match3Harness.Eq(bBound, false)
  Match3Harness.Eq(tostring(OldReason):find("inputContextVersion=1", 1, true) ~= nil, true)
  local Empty = MakeController(Catalog)
  Empty.Native, Empty.Session, Empty.Scene = nil, nil, nil
  Empty:_Dialog("exit", "\229\136\157\229\167\139\229\140\150\229\164\177\232\180\165\229\144\142\233\128\128\229\135\186")
  Match3Harness.Eq(Empty.Dialog, "exit")
  Match3Harness.Eq(Empty.Visibility.Confirmation, true)
  Empty:_CloseDialog()
  Match3Harness.Eq(Empty.Dialog, nil)
  local Partial = MakeController(Catalog)
  Partial.Session = nil
  Partial:_Dialog("exit", "\228\187\133\229\142\159\231\148\159\229\136\157\229\167\139\229\140\150\229\174\140\230\136\144")
  Partial:_CloseDialog()
  Match3Harness.Eq(Partial.Dialog, nil)
  local PauseFault, PauseWidget = MakeController(Catalog)
  PauseFault:_Dialog("exit", "\233\128\128\229\135\186")
  PauseWidget.bRejectPause = true
  PauseFault:_CloseDialog()
  Match3Harness.Eq(PauseFault.Native.bFaulted, true)
  Match3Harness.Eq(PauseWidget.bInputEnabled, false, "\229\133\179\233\151\173\229\188\185\229\177\130\231\154\132\230\154\130\229\129\156\230\142\165\229\143\163\229\164\177\232\180\165\228\184\141\232\131\189\229\134\141\230\172\161\232\167\163\233\148\129\229\142\159\231\148\159")
  Match3Harness.Eq(PauseFault.Session.paused, true)
  local StepFault, StepWidget = MakeController(Catalog)
  StepFault:_SubmitCommand(Command)
  StepWidget.bRejectPause = true
  local bStepped, StepReason = StepFault.Native:Step()
  Match3Harness.Eq(bStepped, false)
  Match3Harness.Eq(StepReason, "PauseRejected", "\230\154\130\229\129\156\229\164\177\232\180\165\231\155\180\230\142\165\229\129\156\230\173\162\230\173\165\232\191\155\239\188\140\228\184\141\229\134\141\232\174\191\233\151\174/\229\174\154\228\189\141\229\142\159\231\148\159")
  Match3Harness.Eq(StepFault.Native.bFaulted, true)
  local SeekFault = MakeController(Catalog)
  SeekFault:_SubmitCommand(Command)
  local bSought = SeekFault.Native:Seek(0)
  Match3Harness.Eq(bSought, false)
  Match3Harness.Eq(SeekFault.Native.bFaulted, true, "\230\132\143\229\164\150\229\174\154\228\189\141\230\142\165\229\143\163\229\164\177\232\180\165\228\185\159\229\191\133\233\161\187\229\176\129\233\148\129\232\190\147\229\133\165")
  local PreviousUEForReplay = UE
  if not UE then
    UE = {
      ESlateVisibility = {Visible = "Visible", Collapsed = "Collapsed"}
    }
  end
  local bReplayChecked, ReplayReason = Match3Failure.Try(function()
    for _, FailureKind in ipairs({
      "prepare",
      "hud",
      "snapshot",
      "success"
    }) do
      local Replay, ReplayWidget = MakeController(Catalog)
      Replay:_SubmitCommand(Command)
      Replay.Native:Receive(Json.encode({
        kind = "idle",
        session = "RecoveryTest",
        batch = 1,
        revision = 1
      }))
      local OldSession, OldNative = Replay.Session, Replay.Native
      ReplayWidget.bRejectResources = "prepare" == FailureKind
      ReplayWidget.bRejectHUDBinding = "hud" == FailureKind
      ReplayWidget.bRejectSnapshot = "snapshot" == FailureKind
      Replay:_ReplayStep()
      Match3Harness.Eq(OldSession.cancelled, true)
      Match3Harness.Eq(OldNative.bCancelled, true)
      Match3Harness.Eq(Replay.ReplayIndex, 1)
      Match3Harness.Eq(#Replay.ReplayRecord.commands, 1)
      if "success" == FailureKind then
        Match3Harness.Eq(Replay.InitializationFailure, nil)
        Match3Harness.Eq(Replay.Native.SessionId, "Match3GameTest-nil-1")
        Match3Harness.Eq(Replay.Session.board.revision, 0)
        local Recorded = Replay.ReplayRecord.commands[1]
        Replay.ReplayRecord.commands[1] = {
          kind = "item",
          item = "Hammer",
          r = 100,
          c = 100
        }
        Replay:_ReplayStep()
        Match3Harness.Eq(Replay.ReplayIndex, 1)
        Match3Harness.Eq(Replay.Session.board.revision, 0)
        Replay.ReplayRecord.commands[1] = Recorded
        Replay:_ReplayStep()
        Match3Harness.Eq(Replay.ReplayIndex, 2)
        Match3Harness.Eq(Match3Util.Encode(Replay.Session.board), Match3Util.Encode(OldSession.board))
      else
        Match3Harness.Eq(Replay.Native, nil)
        Match3Harness.Eq(Replay.Session.paused, true)
        Match3Harness.Eq(Replay.Visibility.Text_BuildState, true)
        Match3Harness.Eq(Replay.InitializationFailure ~= nil, true)
        Replay:_Dialog("exit", "\229\155\158\230\148\190\233\135\141\229\187\186\229\164\177\232\180\165\229\144\142\233\128\128\229\135\186")
        Replay:_CloseDialog()
        Match3Harness.Eq(Replay.Session.paused, true, "\229\136\157\229\167\139\229\140\150\229\164\177\232\180\165\228\184\141\232\131\189\233\157\160\229\133\179\233\151\173\229\188\185\229\177\130\230\129\162\229\164\141\228\188\154\232\175\157")
        local Revision = Replay.Session.board.revision
        Replay:_ReplayStep()
        Match3Harness.Eq(Replay.Session.board.revision, Revision)
      end
    end
    local WrongScene, SceneWidget = MakeController(Catalog)
    SceneWidget.SetInteractionPolicy = nil
    WrongScene:_InitializationFailure("WrongNativeClass")
    Match3Harness.Eq(WrongScene.InitializationFailure.reason, "WrongNativeClass")
    Match3Harness.Eq(#WrongScene.InitializationFailure.cleanupReasons, 1)
    Match3Harness.Eq(SceneWidget.Visibility, UE.ESlateVisibility.Collapsed, "\229\133\179\233\151\173\228\186\164\228\186\146\229\164\177\232\180\165\228\184\141\232\131\189\232\183\179\232\191\135\233\154\144\232\151\143\229\146\140\232\175\138\230\150\173")
    Match3Harness.Eq(WrongScene.Visibility.Text_BuildState, true)
    local HelpFault, HelpWidget = MakeController(Catalog)
    HelpWidget.bRejectPause = true
    HelpFault:_OpenGuideHelp()
    Match3Harness.Eq(HelpFault.Native.bFaulted, true)
    Match3Harness.Eq(HelpFault.Dialog, nil)
    Match3Harness.Eq(HelpFault.Visibility.GuideOverlay, false, "\230\154\130\229\129\156\229\164\177\232\180\165\228\184\141\232\131\189\231\187\167\231\187\173\230\152\190\231\164\186\229\184\174\229\138\169\229\185\182\232\166\134\231\155\150\230\149\133\233\154\156")
  end)
  UE = PreviousUEForReplay
  if not bReplayChecked then
    return Match3Failure.Reject(ReplayReason)
  end
  local InitFault, InitWidget = MakeController(Catalog)
  InitFault.Generation = 0
  InitFault.WidgetBP = {BoardScene = InitWidget}
  local PreviousDataManager, PreviousUE = _SP.DataManager, UE
  local BrokenDataManager = {}
  
  function BrokenDataManager:GetTable()
    return Match3Failure.Reject("InjectedDataManagerInitializationFailure")
  end
  
  _SP.DataManager = BrokenDataManager
  if not UE then
    UE = {
      ESlateVisibility = {Visible = "Visible", Collapsed = "Collapsed"}
    }
  end
  local bRestarted, RestartReason = Match3Failure.Try(InitFault._Restart, InitFault)
  _SP.DataManager, UE = PreviousDataManager, PreviousUE
  if not bRestarted then
    return Match3Failure.Reject(RestartReason)
  end
  Match3Harness.Eq(InitFault.Session, nil)
  Match3Harness.Eq(InitFault.Native, nil)
  Match3Harness.Eq(InitFault.Visibility.Text_BuildState, true)
  Match3Harness.Eq(InitFault.Texts.Text_BuildState:find("InjectedDataManagerInitializationFailure", 1, true) ~= nil, true)
  InitFault:_Dialog("exit", "\229\174\158\233\153\133\229\136\157\229\167\139\229\140\150\229\164\177\232\180\165\229\144\142\231\154\132\233\128\128\229\135\186")
  Match3Harness.Eq(InitFault.Visibility.Confirmation, true)
  InitFault:_CloseDialog()
  Empty.bActive = false
  Empty:_Dialog("exit", "\230\151\167\229\155\158\232\176\131")
  Match3Harness.Eq(Empty.Dialog, nil)
  local PreviousDelegates, PreviousCursor, PreviousCleanupUE = _SP.DelegateEntry, _SP.SPUtil, UE
  local CleanupCase, CleanupWidget = MakeController(Catalog)
  local OldNative, OldSession = CleanupCase.Native, CleanupCase.Session
  local Attempts, CapturedButton, CursorReleased = {}, nil, false
  local bRejectUnregister = true
  local Delegates = {}
  
  function Delegates:RegisterMulticastCPPDelegate(_, _, Callback)
    CapturedButton = Callback
    return "button"
  end
  
  function Delegates:UnRegisterCppMulticastDelegate(Handle)
    Attempts[Handle] = (Attempts[Handle] or 0) + 1
    if bRejectUnregister and "bad" == Handle then
      return Match3Failure.Reject("UnregisterRejected")
    end
  end
  
  _SP.DelegateEntry = Delegates
  _SP.SPUtil = {
    ShowMouseCursor = function(bVisible)
      CursorReleased = not bVisible
    end
  }
  if not UE then
    UE = {
      ESlateVisibility = {Visible = "Visible", Collapsed = "Collapsed"}
    }
  end
  local bCleaned, CleanupReason = Match3Failure.Try(function()
    CleanupCase.DelegateHandles = {"bad", "good"}
    CleanupCase.WidgetBP.Button_Restart = {
      OnClicked = {}
    }
    local ButtonCalls = 0
    CleanupCase:_Button("Restart", function()
      ButtonCalls = ButtonCalls + 1
    end)
    CapturedButton(CleanupCase, "button")
    Match3Harness.Eq(ButtonCalls, 1)
    CleanupCase.SceneHandle = "scene"
    
    function CleanupCase:_Visible(Name, bVisible)
      if "GuideOverlay" == Name then
        return Match3Failure.Reject("DestroyedGuideWidget")
      end
      self.Visibility[Name] = bVisible
    end
    
    function CleanupWidget:CancelSession()
      CleanupCase:_SceneEvent("scene", Json.encode({
        kind = "idle",
        session = "RecoveryTest"
      }))
      self.bCancelled = true
    end
    
    CleanupCase:_Cleanup()
    Match3Harness.Eq(CleanupCase.bActive, false)
    Match3Harness.Eq(CleanupCase.Native, nil)
    Match3Harness.Eq(CleanupCase.Session, nil)
    Match3Harness.Eq(CleanupCase.SceneHandle, nil)
    Match3Harness.Eq(OldNative.bCancelled, true)
    Match3Harness.Eq(OldSession.cancelled, true)
    Match3Harness.Eq(CleanupWidget.bCancelled, true)
    Match3Harness.Eq(CursorReleased, true)
    Match3Harness.Eq(Attempts.good, 1)
    Match3Harness.Eq(Attempts.scene, 1)
    Match3Harness.Eq(Attempts.button, 1)
    Match3Harness.Eq(#CleanupCase.CleanupReasons, 2)
    Match3Harness.Eq(#CleanupCase.PendingDelegateHandles, 1)
    Match3Harness.Eq(CleanupCase.PendingDelegateHandles[1], "bad")
    CleanupCase.bActive = true
    CapturedButton(CleanupCase, "button")
    Match3Harness.Eq(ButtonCalls, 1, "\233\135\141\230\152\190\228\184\141\232\131\189\228\189\191\228\184\138\230\172\161\232\167\163\231\187\145\229\164\177\232\180\165\231\154\132\230\151\167\230\140\137\233\146\174\231\148\159\230\149\136")
    CleanupCase.bActive = false
    bRejectUnregister = false
    CleanupCase:_Cleanup()
    Match3Harness.Eq(Attempts.bad, 2, "\233\148\128\230\175\129\232\183\175\229\190\132\233\135\141\232\175\149\228\184\138\230\172\161\229\164\177\232\180\165\232\167\163\231\187\145")
    Match3Harness.Eq(Attempts.good, 1, "\230\136\144\229\138\159\232\167\163\231\187\145\228\184\141\233\135\141\229\164\141\229\155\158\230\148\182")
    Match3Harness.Eq(#CleanupCase.PendingDelegateHandles, 0)
    Match3Harness.Eq(CursorReleased, true)
    local RestartCase, RestartWidget = MakeController(Catalog)
    local RestartNative, RestartSession = RestartCase.Native, RestartCase.Session
    RestartCase.SceneHandle = "bad"
    bRejectUnregister = true
    RestartCase:_Restart()
    Match3Harness.Eq(RestartNative.bCancelled, true)
    Match3Harness.Eq(RestartSession.cancelled, true)
    Match3Harness.Eq(RestartCase.Native, nil)
    Match3Harness.Eq(RestartCase.Session, nil, "\230\151\167\229\167\148\230\137\152\230\184\133\231\144\134\229\164\177\232\180\165\228\184\141\232\131\189\231\187\167\231\187\173\229\187\186\230\150\176\228\188\154\232\175\157")
    Match3Harness.Eq(RestartCase.SceneHandle, nil)
    Match3Harness.Eq(RestartCase.InitializationFailure.reason:find("UnregisterRejected", 1, true) ~= nil, true)
    Match3Harness.Eq(RestartCase.PendingDelegateHandles[1], "bad")
    Match3Harness.Eq(RestartWidget.bInputEnabled, false)
    RestartCase:_Dialog("exit", "\230\184\133\231\144\134\229\164\177\232\180\165\229\144\142\228\187\141\229\133\129\232\174\184\233\128\128\229\135\186")
    Match3Harness.Eq(RestartCase.Dialog, "exit")
    bRejectUnregister = false
    RestartCase:_Cleanup()
    Match3Harness.Eq(#RestartCase.PendingDelegateHandles, 0)
    for _, CleanupMethod in ipairs({
      "OnHidden",
      "OnUnInitialize"
    }) do
      local InitCleanupCase, InitCleanupWidget = MakeController(Catalog)
      local InitNative, InitSession = InitCleanupCase.Native, InitCleanupCase.Session
      local BeforeAttempts = Attempts.bad or 0
      local BeforeEvents = InitCleanupCase.Events or 0
      local Authority = Match3Util.Encode(InitSession.board)
      InitCleanupCase.SceneHandle = "bad"
      bRejectUnregister = true
      InitCleanupCase:_InitializationFailure("InjectedFailureAfterSceneBinding")
      Match3Harness.Eq(Attempts.bad, BeforeAttempts + 1)
      Match3Harness.Eq(InitCleanupCase.SceneHandle, nil)
      Match3Harness.Eq(InitCleanupCase.Native, nil)
      Match3Harness.Eq(InitNative.bCancelled, true)
      Match3Harness.Eq(InitSession.paused, true)
      Match3Harness.Eq(InitCleanupWidget.bInputEnabled, false)
      Match3Harness.Eq(InitCleanupCase.InitializationFailure.reason, "InjectedFailureAfterSceneBinding")
      Match3Harness.Eq(#InitCleanupCase.InitializationFailure.cleanupReasons, 1)
      Match3Harness.Eq(InitCleanupCase.PendingDelegateHandles, {"bad"}, "\229\136\157\229\167\139\229\140\150\232\167\163\231\187\145\229\164\177\232\180\165\228\184\141\232\131\189\228\184\162\229\164\177\233\135\141\232\175\149\229\143\165\230\159\132")
      InitCleanupCase:_SceneEvent("bad", Json.encode({
        kind = "idle",
        session = "RecoveryTest"
      }))
      Match3Harness.Eq(InitCleanupCase.Events or 0, BeforeEvents, "\229\176\154\230\156\170\232\167\163\231\187\145\231\154\132\230\151\167\229\155\158\232\176\131\229\191\133\233\161\187\229\133\136\230\146\164\233\148\128Lua\232\183\175\231\148\177")
      Match3Harness.Eq(Match3Util.Encode(InitSession.board), Authority, "\230\184\133\231\144\134\228\184\141\232\131\189\233\135\141\230\188\148\229\145\189\228\187\164\230\136\150\230\148\185\229\143\152\229\183\178\230\143\144\228\186\164\230\163\139\231\155\152")
      bRejectUnregister = false
      InitCleanupCase[CleanupMethod](InitCleanupCase)
      Match3Harness.Eq(Attempts.bad, BeforeAttempts + 2)
      Match3Harness.Eq(InitCleanupCase.PendingDelegateHandles, {})
      Match3Harness.Eq(InitSession.cancelled, true)
      InitCleanupCase:OnUnInitialize()
      Match3Harness.Eq(Attempts.bad, BeforeAttempts + 2, "\230\136\144\229\138\159\229\144\142\233\135\141\229\164\141\233\148\128\230\175\129\228\184\141\229\190\151\233\135\141\229\164\141\232\167\163\231\187\145")
    end
  end)
  _SP.DelegateEntry, _SP.SPUtil, UE = PreviousDelegates, PreviousCursor, PreviousCleanupUE
  if not bCleaned then
    return Match3Failure.Reject(CleanupReason)
  end
end

function Match3PlaybackRecoveryTests.Run(Catalog)
  local OriginalSave = Match3FailureArtifact.Save
  local ArtifactIO = {writes = 0}
  
  function Match3FailureArtifact.Save(Context)
    return OriginalSave(Context, {
      newId = function()
        return "PlaybackRecoveryTest"
      end,
      write = function(_, Text)
        ArtifactIO.writes = ArtifactIO.writes + 1
        ArtifactIO.lastRecord = Json.decode(Text)
        return not ArtifactIO.bRejectWrite
      end
    })
  end
  
  local bCompleted, Reason = Match3Failure.Try(RunCases, Catalog, ArtifactIO)
  Match3FailureArtifact.Save = OriginalSave
  if not bCompleted then
    return Match3Failure.Reject(Reason)
  end
end

return Match3Failure.Expose(Match3PlaybackRecoveryTests)
