local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3NativeAdapter = require(Match3ModulePath .. "Presentation/Match3NativeAdapter")
local Match3ResultSummary = require(Match3ModulePath .. "Presentation/Match3ResultSummary")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3HostMock = require(Match3ModulePath .. "Session/Match3HostMock")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3ObstacleGuide = require(Match3ModulePath .. "Session/Match3ObstacleGuide")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Json = require("Util/Json/dkjson")
local Match3ResultPresentationTests = {}

local function LoadController()
  local ControllerPath = Match3ModulePath .. "Controller/c_UMG_Match3GameTest_Main"
  local PreviousProject, PreviousDefinition = _SP, package.loaded[ControllerPath]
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
  local bLoaded, Definition = Match3Failure.Try(require, ControllerPath)
  _SP, package.loaded[ControllerPath] = PreviousProject, PreviousDefinition
  if not bLoaded then
    return Match3Failure.Reject(Definition)
  end
  return Definition
end

local function MakeWidget()
  local Widget = {
    Packets = {}
  }
  
  function Widget:GetCapabilities()
    return Json.encode({
      version = 2,
      lifecycle = true,
      pooledUMG = true,
      visualStateVersion = 1,
      textPresentationVersion = 1,
      imagePresentationVersion = 1,
      anchorEffectsVersion = 1,
      screenEffects = true
    })
  end
  
  function Widget:PrepareResources()
    return true
  end
  
  function Widget:ApplySnapshot()
    return true
  end
  
  function Widget:SubmitBatch(Text)
    self.Packets[#self.Packets + 1] = Json.decode(Text)
    return not self.bReject
  end
  
  function Widget:SetVisualStateContext()
    return true
  end
  
  function Widget:SetInteractionPolicy(bEnabled)
    self.bInputEnabled = bEnabled
  end
  
  function Widget:SetPlaybackState(bPaused, Speed)
    self.bPaused, self.Speed = bPaused, Speed
  end
  
  function Widget:GetLastError()
    return "ResultTestRejected"
  end
  
  function Widget:CancelSession()
    self.bCancelled = true
  end
  
  return Match3Failure.Expose(Widget)
end

local function MakeController(Level, Catalog)
  local Configuration = Match3ConfigLoader.Load({
    LevelOverrides = Level.presentationOverrides
  })
  local Widget = MakeWidget()
  local Controller = setmetatable({
    Session = Match3Session.New(Level, Catalog),
    Configuration = Configuration,
    Host = Match3HostMock.New(),
    Guide = Match3ObstacleGuide.New(),
    Mode = 1,
    PlaybackSpeed = 1,
    bPlaybackPaused = false,
    Scene = Widget,
    bActive = true,
    Texts = {},
    Visibility = {},
    Tints = {},
    WidgetBP = {
      ResultScroll = {ResetCount = 0}
    }
  }, {
    __index = LoadController()
  })
  
  function Controller.WidgetBP.ResultScroll:ScrollToStart()
    self.ResetCount = self.ResetCount + 1
  end
  
  function Controller:_Visible(Name, bShown)
    self.Visibility[Name] = bShown
  end
  
  function Controller:_Text(Name, Text)
    self.Texts[Name] = tostring(Text)
  end
  
  function Controller:_SetResultTint(Name, Tint)
    self.Tints[Name] = Match3Util.Copy(Tint)
  end
  
  function Controller:_RefreshHUD()
    self.RefreshCount = (self.RefreshCount or 0) + 1
  end
  
  function Controller:_Log(Message)
    self.LastLog = Message
  end
  
  function Controller:GetParentSubModule()
    local Parent = {}
    
    function Parent:CloseWidget(Name)
      Controller.ClosedName = Name
    end
    
    return Match3Failure.Expose(Parent)
  end
  
  local OriginalSubmit = Controller.Host.Submit
  
  function Controller.Host:Submit(SessionId, Result)
    self.SubmitCalls = (self.SubmitCalls or 0) + 1
    return OriginalSubmit(self, SessionId, Result)
  end
  
  Controller.Native = Match3NativeAdapter.New(Widget, "ResultPresentationTest", Configuration, function(Event)
    if Controller.bActive then
      Controller:_NativeEvent(Event)
    end
  end)
  Controller.Native:Snapshot(Controller.Session.board)
  return Controller, Widget
end

local function Finish(Controller, BatchId, SessionId)
  local Native = Controller.Native
  Native:Receive(Json.encode({
    kind = "idle",
    session = SessionId or Native.SessionId,
    batch = BatchId or Native.PendingBatchId,
    revision = Native.Revision
  }))
end

function Match3ResultPresentationTests.Run(Catalog)
  local Command = {
    kind = "swap",
    r = 1,
    c = 2,
    tr = 2,
    tc = 2
  }
  local Config = Match3ConfigLoader.Load()
  local WinLevel = Match3LevelRepository.Load("ResultWinDemo")
  local WinSession = Match3Session.New(WinLevel, Catalog)
  if Match3ResultSummary.Build(WinSession.board, Config) then
    return Match3Failure.Reject("Tests/Match3ResultPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Previous = WinSession:Snapshot()
  local Result = WinSession:Command(Command)
  if not Result.ok or WinSession.board.status ~= "won" then
    return Match3Failure.Reject(Result.reason)
  end
  if 0 ~= WinSession.board.moves or not (WinSession.board.score >= 330) then
    return Match3Failure.Reject("\229\165\150\229\138\177\229\156\168\232\167\132\229\136\153\228\186\139\229\138\161\228\184\173\231\187\147\229\174\140")
  end
  local BeforeSummary = Match3Util.Encode(WinSession.board)
  local Summary = Match3ResultSummary.Build(WinSession.board, Config)
  if not (3 == Summary.Stars and Summary.Goals[1].bCompleted) or not (Summary.Goals[1].Progress >= 3) then
    return Match3Failure.Reject("Tests/Match3ResultPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Summary.Goals[1].Progress = -100
  if Match3Util.Encode(WinSession.board) ~= BeforeSummary then
    return Match3Failure.Reject("\231\187\147\230\158\156\230\152\175\231\139\172\231\171\139\229\137\175\230\156\172\239\188\140\228\184\141\232\131\189\229\134\153\229\155\158\230\157\131\229\168\129\230\136\150\230\182\136\232\128\151\233\154\143\230\156\186")
  end
  local Plan = Match3PresentationPlan.Build(WinSession.board, Previous, Result.trace, Config, "result-tail", 1)
  for _, Collection in ipairs({
    Plan.textTracks,
    Plan.tracks,
    Plan.effects
  }) do
    for _, Track in ipairs(Collection) do
      if not (Plan.duration + 1.0E-5 >= Track.delay + Track.duration + Config.HUD.ResultDelaySeconds) then
        return Match3Failure.Reject("\231\187\147\230\158\156\229\129\156\233\161\191\229\191\133\233\161\187\230\153\154\228\186\142\230\156\128\229\144\142\230\187\154\229\136\134/\228\186\174\230\152\159/\230\149\136\230\158\156/\229\138\168\228\189\156")
      end
    end
  end
  local LastStep = Match3Util.Copy(WinLevel)
  LastStep.moves = 1
  local LastStepSession = Match3Session.New(LastStep, Catalog)
  if not LastStepSession:Command(Command).ok or LastStepSession.board.status ~= "won" then
    return Match3Failure.Reject("\230\156\128\229\144\142\228\184\128\230\173\165\229\174\140\230\136\144\231\155\174\230\160\135\228\188\152\229\133\136\232\131\156\229\136\169")
  end
  local LoseLevel = Match3LevelRepository.Load("ResultLoseDemo")
  local LoseSession = Match3Session.New(LoseLevel, Catalog)
  if not LoseSession:Command(Command).ok or LoseSession.board.status ~= "lost" then
    return Match3Failure.Reject("Tests/Match3ResultPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Lost = Match3ResultSummary.Build(LoseSession.board, Config)
  if 30 ~= Lost.Score or 1 ~= Lost.Stars or 0 ~= Lost.Moves then
    return Match3Failure.Reject("Tests/Match3ResultPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Lost.Goals[1].bCompleted or Lost.Goals[2].bCompleted or not not Lost.Goals[3].bCompleted then
    return Match3Failure.Reject("Tests/Match3ResultPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, GoalId in ipairs({
    "EntityClear",
    "LayerClear",
    "ExitCollect",
    "Rescue"
  }) do
    local BoardCopy = Match3Util.Copy(LoseSession.board)
    BoardCopy.goals = {
      {
        definition = {
          kind = GoalId,
          type = "ExitCollect" == GoalId and "Pod" or "Rescue" == GoalId and "SeaBear" or "Snow",
          count = 2
        },
        progress = 5
      }
    }
    local Typed = Match3ResultSummary.Build(BoardCopy, Config)
    if 5 ~= Typed.Goals[1].Progress or 2 ~= Typed.Goals[1].Required or not Typed.Goals[1].bCompleted then
      return Match3Failure.Reject("Tests/Match3ResultPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if not Typed.Goals[1].Name:find(Config.Result.GoalKindNames[GoalId], 1, true) then
      return Match3Failure.Reject("\229\177\149\231\164\186\229\144\141\231\167\176\229\191\133\233\161\187\228\191\157\231\149\153\231\187\159\232\174\161\229\141\149\228\189\141")
    end
  end
  local bLoaded, Reason = Match3Failure.Try(Match3ConfigLoader.Load, {
    LevelOverrides = {
      Result = {WonTitle = " "}
    }
  })
  if bLoaded or not tostring(Reason):find("Result.WonTitle", 1, true) then
    return Match3Failure.Reject("Tests/Match3ResultPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  bLoaded, Reason = Match3Failure.Try(Match3ConfigLoader.Load, {
    LevelOverrides = {
      Result = {
        GoalKindNames = {Typo = "\229\157\143\231\155\174\230\160\135"}
      }
    }
  })
  if bLoaded or not tostring(Reason):find("\230\156\170\231\159\165\231\155\174\230\160\135", 1, true) then
    return Match3Failure.Reject("Tests/Match3ResultPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  bLoaded, Reason = Match3Failure.Try(Match3ConfigLoader.Load, {
    LevelOverrides = {
      Result = {WonTtile = "\233\148\153\229\136\171\229\173\151"}
    }
  })
  if bLoaded or not tostring(Reason):find("WonTtile", 1, true) then
    return Match3Failure.Reject("Tests/Match3ResultPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Override = Match3ConfigLoader.Load({
    LevelOverrides = {
      Result = {
        WonTitle = "\232\135\170\229\174\154\228\185\137\230\160\135\233\162\152"
      }
    }
  })
  if "\232\135\170\229\174\154\228\185\137\230\160\135\233\162\152" ~= Match3ResultSummary.Build(WinSession.board, Override).Title then
    return Match3Failure.Reject("Tests/Match3ResultPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Controller, Widget = MakeController(WinLevel, Catalog)
  Controller:_SubmitCommand(Command)
  local FinalAuthority = Match3Util.Encode(Controller.Session.board)
  if not Controller.Native.bPlaying or Controller.Dialog or Controller.LastResult or next(Controller.Host.results) ~= nil then
    return Match3Failure.Reject("Tests/Match3ResultPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Finish(Controller, 999)
  Finish(Controller, nil, "old-session")
  if Controller.LastResult or not Controller.Native.bPlaying then
    return Match3Failure.Reject("\230\151\167\230\137\185\230\172\161\228\184\141\232\131\189\230\143\144\229\137\141\229\188\185\233\161\181\230\136\150\230\143\144\228\186\164\229\174\191\228\184\187")
  end
  local BatchId = Controller.Native.PendingBatchId
  Finish(Controller)
  if not (Controller.Dialog == "result" and Controller.Visibility.ResultOverlay) or not Controller.Session.paused then
    return Match3Failure.Reject("Tests/Match3ResultPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 1 ~= Controller.WidgetBP.ResultScroll.ResetCount then
    return Match3Failure.Reject("\231\187\147\230\158\156\233\161\181\233\166\150\230\172\161\230\152\190\231\164\186\229\186\148\228\187\142\230\160\135\233\162\152\229\188\128\229\167\139")
  end
  if Controller.LastResult.Score ~= Controller.Session.board.score or Controller.Texts.Text_ResultTitle ~= Config.Result.WonTitle then
    return Match3Failure.Reject("Tests/Match3ResultPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not (not Widget.bInputEnabled and Widget.bPaused) or not Controller.Host.results[Controller.Native.SessionId] then
    return Match3Failure.Reject("Tests/Match3ResultPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for RepeatIndex = 1, 100 do
    Controller:_CloseResult()
    if Controller.Dialog or Widget.bInputEnabled or not not Controller.Session.paused then
      return Match3Failure.Reject("Tests/Match3ResultPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Finish(Controller, BatchId)
    if Controller.Dialog then
      return Match3Failure.Reject("\233\135\141\229\164\141idle/\229\164\141\231\156\139\229\133\179\233\151\173\228\184\141\232\131\189\229\134\141\230\172\161\232\135\170\229\138\168\229\188\185\233\161\181")
    end
    Controller:_OpenResult()
    if Controller.Dialog ~= "result" or not Controller.Visibility.ResultOverlay then
      return Match3Failure.Reject("Tests/Match3ResultPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  if 101 ~= Controller.WidgetBP.ResultScroll.ResetCount then
    return Match3Failure.Reject("\231\153\190\230\172\161\229\164\141\231\156\139\228\184\141\232\131\189\231\187\167\230\137\191\228\184\138\230\172\161\230\187\154\229\138\168\228\189\141\231\189\174")
  end
  if Match3Util.Encode(Controller.Session.board) ~= FinalAuthority then
    return Match3Failure.Reject("\231\153\190\230\172\161\229\164\141\231\156\139\228\184\141\230\148\185\230\157\131\229\168\129\231\187\147\230\158\156")
  end
  if 1 ~= Controller.Host.SubmitCalls then
    return Match3Failure.Reject("\228\184\141\232\131\189\233\157\160\229\174\191\228\184\187\229\185\130\231\173\137\230\142\169\231\155\150Controller\233\135\141\229\164\141\230\143\144\228\186\164")
  end
  if Controller.Session:Command(Command).ok then
    return Match3Failure.Reject("\231\187\147\230\158\156\233\161\181\230\154\130\229\129\156\228\184\141\232\131\189\231\187\167\231\187\173\229\145\189\228\187\164")
  end
  Controller:_CloseResult()
  if Controller.Session:Command(Command).ok then
    return Match3Failure.Reject("\231\187\136\229\177\128\229\133\179\233\151\173\229\188\185\233\161\181\228\187\141\230\139\146\231\187\157\231\142\169\230\179\149")
  end
  Controller:_OpenResult()
  Controller:_ExitResult()
  if Controller.ClosedName ~= "UMG_Match3GameTest_Main" then
    return Match3Failure.Reject("Tests/Match3ResultPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local RestartCount = 0
  
  function Controller:_Restart()
    RestartCount = RestartCount + 1
  end
  
  Controller:_RetryResult()
  if 1 ~= RestartCount then
    return Match3Failure.Reject("Tests/Match3ResultPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Controller:_CloseResult()
  Controller:_RetryResult()
  if 1 ~= RestartCount then
    return Match3Failure.Reject("\232\191\135\230\156\159\233\135\141\232\175\149\229\155\158\232\176\131\229\191\133\233\161\187\230\156\137\231\187\147\230\158\156\229\188\185\229\177\130\233\151\168\230\142\167")
  end
  Controller.Dialog, Controller.bActive = "result", false
  Controller.ClosedName = nil
  Controller:_RetryResult()
  Controller:_ExitResult()
  if 1 ~= RestartCount or not not Controller.ClosedName then
    return Match3Failure.Reject("\233\154\144\232\151\143\233\161\181\233\157\162\228\184\141\232\131\189\229\147\141\229\186\148\230\151\167\231\187\147\230\158\156\230\140\137\233\146\174\229\155\158\232\176\131")
  end
  local ReplayController = MakeController(WinLevel, Catalog)
  ReplayController.ReplayRecord = {
    commands = {Command}
  }
  ReplayController:_SubmitCommand(Command, true)
  Finish(ReplayController)
  if ReplayController.LastResult or ReplayController.Dialog or next(ReplayController.Host.results) ~= nil then
    return Match3Failure.Reject("\229\155\158\230\148\190\228\184\141\232\131\189\229\144\145\229\174\191\228\184\187\229\134\141\230\172\161\230\143\144\228\186\164\231\187\147\230\158\156\230\136\150\230\143\146\229\133\165\231\187\147\230\158\156\229\188\185\233\161\181")
  end
  local FailedController, FailedWidget = MakeController(LoseLevel, Catalog)
  FailedWidget.bReject = true
  FailedController:_SubmitCommand(Command)
  if FailedController.Native.bPlaying or FailedController.Dialog ~= "result" or "lost" ~= FailedController.LastResult.Status then
    return Match3Failure.Reject("\232\161\168\231\142\176\230\139\146\231\187\157\229\143\170\230\129\162\229\164\141\229\183\178\230\143\144\228\186\164\229\191\171\231\133\167\239\188\140\228\184\141\232\131\189\228\184\162\229\164\177\231\187\136\229\177\128\230\136\150\233\135\141\230\150\176\230\137\167\232\161\140\229\145\189\228\187\164")
  end
  if 1 ~= #FailedController.Session.board.commands or 30 ~= FailedController.Session.board.score then
    return Match3Failure.Reject("Tests/Match3ResultPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local HelpController = MakeController(LoseLevel, Catalog)
  HelpController:_SubmitCommand(Command)
  HelpController:_OpenGuideHelp()
  Finish(HelpController)
  if HelpController.Dialog ~= "guide" or not not HelpController.LastResult then
    return Match3Failure.Reject("Tests/Match3ResultPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  HelpController:_CloseGuide(true)
  if HelpController.Dialog ~= "result" then
    return Match3Failure.Reject("\229\184\174\229\138\169\229\133\179\233\151\173\229\144\142\228\184\141\232\131\189\230\188\143\230\142\137\229\136\154\229\174\140\230\136\144\231\154\132\231\187\136\229\177\128")
  end
end

return Match3Failure.Expose(Match3ResultPresentationTests)
