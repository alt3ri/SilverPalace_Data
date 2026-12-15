local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local c_UMG_Match3GameTest_Main = _SP.MakeClass(Match3ModulePath .. "ControllerBase/c_UMG_Match3GameTest_Main_Base")
local Match3Catalog = require(Match3ModulePath .. "Catalog/Match3Catalog")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3Inspector = require(Match3ModulePath .. "Diagnostics/Match3Inspector")
local Match3NativeAdapter = require(Match3ModulePath .. "Presentation/Match3NativeAdapter")
local Match3Runner = require(Match3ModulePath .. "Tests/Match3Runner")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local FileLoader = require("Util/FileLoaderHelper")
local Match3HostMock = require(Match3ModulePath .. "Session/Match3HostMock")
local Match3ConfigLoader = require(Match3ModulePath .. "Presentation/Match3ConfigLoader")
local Match3ObstacleGuide = require(Match3ModulePath .. "Session/Match3ObstacleGuide")
local Match3ResultSummary = require(Match3ModulePath .. "Presentation/Match3ResultSummary")
local Match3FailureArtifact = require(Match3ModulePath .. "Diagnostics/Match3FailureArtifact")
local Match3LevelBrowserPanel = require(Match3ModulePath .. "Presentation/Match3LevelBrowserPanel")
local Match3ExperiencePanel = require(Match3ModulePath .. "Presentation/Match3ExperiencePanel")
local Items = {
  "Shuffle",
  "Hammer",
  "ForceSwap",
  "Wand",
  "RocketH",
  "RocketV"
}

function c_UMG_Match3GameTest_Main:OnInitialize()
  self.DelegateHandles = {}
  self.History = {}
  self.Generation = 0
  self.Mode = 1
  self.CaseIndex = 1
  self.LevelIndex = 0
  self.PlayableLevels = Match3LevelRepository.List()
  self.LevelBrowserPanel = Match3LevelBrowserPanel.New(self, self.PlayableLevels)
  self.ExperiencePanel = Match3ExperiencePanel.New(self)
  self.Host = Match3HostMock.New()
  self.bActive = false
  self.Guide = Match3ObstacleGuide.New()
end

function c_UMG_Match3GameTest_Main:_Text(Name, Value)
  self.WidgetBP[Name]:SetText(tostring(Value))
end

function c_UMG_Match3GameTest_Main:_Visible(Name, bShow)
  self.WidgetBP[Name]:SetVisibility(bShow and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_Match3GameTest_Main:_Log(Message)
  Match3Inspector.Append(self.History, Message)
  _SP.Logger.LogWithGFrameNumber("[Match3GameTest] %s", Message)
  self:_Text("Text_Status", Message)
end

function c_UMG_Match3GameTest_Main:_Button(Name, Callback)
  local DelegateGeneration = self.DelegateGeneration or 0
  self.DelegateHandles[#self.DelegateHandles + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP["Button_" .. Name].OnClicked, self, function(Controller, DelegateID)
    if not Controller.bActive or DelegateGeneration ~= (Controller.DelegateGeneration or 0) then
      return
    end
    if (Controller.InitializationFailure or Controller.Native and Controller.Native.bFaulted) and "Restart" ~= Name and "Exit" ~= Name and "Confirm" ~= Name and "Cancel" ~= Name and "OpenLevels" ~= Name and "ExportPath" ~= Name and "ImportPath" ~= Name and "ExportWin" ~= Name and "ExportLoss" ~= Name and "StopReplay" ~= Name and not Name:match("^Level") then
      return
    end
    Callback(Controller, DelegateID)
  end)
end

function c_UMG_Match3GameTest_Main:_BindDelegates()
  if #self.DelegateHandles > 0 then
    return
  end
  self.DelegateGeneration = (self.DelegateGeneration or 0) + 1
  self:_Button("Restart", function(Controller, DelegateID)
    Controller:_Restart()
  end)
  self:_Button("Mode", function(Controller, DelegateID)
    if Controller.Dialog then
      return
    end
    Controller.Mode = Controller.Mode % 3 + 1
    Controller.Selected, Controller.InspectedCell, Controller.HintedCells = nil, nil, nil
    Controller:_SyncVisualContext()
    Controller:_RefreshHUD()
  end)
  self:_Button("Case", function(Controller, DelegateID)
    if Controller.Dialog or Controller.Native and Controller.Native.bPlaying then
      return
    end
    if 1 == Controller.Mode then
      if Controller.LevelBrowserPanel and Controller.LevelBrowserPanel.Ready then
        Controller.LevelBrowserPanel:Open()
        return
      end
      Controller.LevelIndex = Controller.LevelIndex % #Controller.PlayableLevels + 1
      Controller.SelectedLevelId = Controller.PlayableLevels[Controller.LevelIndex].Id
      Controller:_Restart()
    else
      Controller.CaseIndex = Controller.CaseIndex % #Match3Catalog.entries + 1
      Controller:_RefreshHUD()
    end
  end)
  self:_Button("Tests", function(Controller, DelegateID)
    Controller:_Tests(nil)
  end)
  self:_Button("RunCase", function(Controller, DelegateID)
    local Entity = Match3Catalog.entries[Controller.CaseIndex]
    Controller:_Tests(Entity.category .. "/" .. Entity.id)
  end)
  self:_Button("Replay", function(Controller, DelegateID)
    Controller:_ReplayStep()
  end)
  self:_Button("PausePlayback", function(Controller, DelegateID)
    if not (not Controller.Dialog and Controller.Native) or not Controller.Native.bPlaying then
      return
    end
    Controller.bPlaybackPaused = not Controller.bPlaybackPaused
    Controller:_PauseNative(Controller.bPlaybackPaused)
    Controller:_RefreshHUD()
  end)
  self:_Button("StepPlayback", function(Controller, DelegateID)
    if not (not Controller.Dialog and Controller.Native) or not Controller.Native.bPlaying then
      return
    end
    Controller.bPlaybackPaused = true
    local bSuccess, Reason = Controller.Native:Step()
    if not bSuccess then
      if Controller.Native.bFaulted then
        Controller:_PresentationFailure(Reason)
      else
        Controller:_Log("\232\161\168\231\142\176\230\173\165\232\191\155\229\164\177\232\180\165\239\188\154" .. tostring(Reason))
      end
    end
    Controller:_RefreshHUD()
  end)
  self:_Button("SpeedPlayback", function(Controller, DelegateID)
    if not Controller.Native or Controller.Dialog then
      return
    end
    local Steps = Controller.Configuration.Diagnostics.SpeedSteps
    local NextIndex = 1
    for Index, Speed in ipairs(Steps) do
      if Speed == Controller.PlaybackSpeed then
        NextIndex = Index % #Steps + 1
        break
      end
    end
    Controller.PlaybackSpeed = Steps[NextIndex]
    Controller:_PauseNative(Controller.bPlaybackPaused)
    Controller:_RefreshHUD()
  end)
  self:_Button("Help", function(Controller, DelegateID)
    Controller:_OpenGuideHelp()
  end)
  self:_Button("ResultSummary", function(Controller, DelegateID)
    Controller:_OpenResult()
  end)
  self:_Button("ResultRetry", function(Controller, DelegateID)
    Controller:_RetryResult()
  end)
  self:_Button("ResultReview", function(Controller, DelegateID)
    Controller:_CloseResult()
  end)
  self:_Button("ResultExit", function(Controller, DelegateID)
    Controller:_ExitResult()
  end)
  self:_Button("GuidePrevious", function(Controller, DelegateID)
    if Controller.Dialog == "guide" then
      Controller.Guide:Navigate(-1)
      Controller:_RefreshGuideCard()
    end
  end)
  self:_Button("GuideNext", function(Controller, DelegateID)
    if Controller.Dialog == "guide" then
      Controller.Guide:Navigate(1)
      Controller:_RefreshGuideCard()
    elseif Controller.Dialog == "introduction" then
      local bApplied, Reason = Controller.Native:Snapshot(Controller.Session.board)
      if bApplied then
        Controller:_AdvanceIntroduction()
      else
        Controller:_PresentationFailure(Reason)
      end
    end
  end)
  self:_Button("GuideClose", function(Controller, DelegateID)
    Controller:_CloseGuide(true)
  end)
  self:_Button("Exit", function(Controller, DelegateID)
    Controller:_Dialog("exit", "\231\161\174\232\174\164\233\128\128\229\135\186\229\189\147\229\137\141\228\188\154\232\175\157\239\188\159\228\184\141\228\191\157\229\173\152\229\177\128\228\184\173\232\191\155\229\186\166\227\128\130")
  end)
  self:_Button("Confirm", function(Controller, DelegateID)
    if Controller.Dialog == "exit" then
      Controller:GetParentSubModule():CloseWidget("UMG_Match3GameTest_Main")
    else
      Controller:_CloseDialog()
    end
  end)
  self:_Button("Cancel", function(Controller, DelegateID)
    Controller:_CloseDialog()
  end)
  for _, Id in ipairs(Items) do
    self:_Button(Id, function(Controller, DelegateID)
      if Controller.Dialog or Controller.Native and Controller.Native.bPlaying then
        return
      end
      Controller.Selected = nil
      Controller.HintedCells = nil
      Controller.PendingItem = Id
      Controller:_SyncVisualContext()
      if "Shuffle" == Id then
        Controller:_SubmitCommand({kind = "item", item = Id})
      else
        Controller:_Log("\229\183\178\233\128\137\230\139\169 " .. Id .. "\239\188\140\232\175\183\233\128\137\230\139\169\231\155\174\230\160\135\239\188\136\233\173\148\230\179\149\230\163\146\229\143\175\230\139\150\229\138\168\233\128\137\230\139\169\230\150\185\229\144\145\239\188\137")
      end
    end)
  end
  if self.LevelBrowserPanel then
    self.LevelBrowserPanel:Bind()
  end
  if self.ExperiencePanel then
    self.ExperiencePanel:Bind()
  end
end

function c_UMG_Match3GameTest_Main:OnShow()
  self.bActive = true
  self.SelectedLevelId = nil
  self.LevelIndex = 0
  self.Guide = Match3ObstacleGuide.New()
  _SP.SPUtil.ShowMouseCursor(true, "Match3GameTest")
  if self.ExperiencePanel then
    self.ExperiencePanel:LoadIndex()
  end
  self:_BindDelegates()
  self.bDeferIntroductions = true
  self:_Restart()
  local bLevels = self.LevelBrowserPanel and self.LevelBrowserPanel:Open()
  if not bLevels then
    self.bDeferIntroductions = nil
    self:_StartIntroductions()
  end
end

function c_UMG_Match3GameTest_Main:_InitializationFailure(Reason)
  local Failure = {
    reason = tostring(Reason),
    cleanupReasons = {}
  }
  Failure.nativeFailure = self.Native and Match3Util.Copy(self.Native.Failure) or nil
  self.InitializationFailure = Failure
  
  local function Cleanup(Callback)
    local bCleaned, CleanupReason = Match3Failure.Try(Callback)
    if not bCleaned then
      Failure.cleanupReasons[#Failure.cleanupReasons + 1] = tostring(CleanupReason)
    end
    return bCleaned
  end
  
  if self.Session then
    Cleanup(function()
      self.Session:Pause(true)
    end)
  end
  local Native, Handle = self.Native, self.SceneHandle
  self.Native, self.SceneHandle = nil, nil
  if Native then
    Cleanup(function()
      Native:Cancel()
    end)
  end
  if Handle then
    local bUnregistered = Cleanup(function()
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
    end)
    if not bUnregistered then
      self.PendingDelegateHandles = self.PendingDelegateHandles or {}
      local bRetained = false
      for _, PendingHandle in ipairs(self.PendingDelegateHandles) do
        bRetained = bRetained or PendingHandle == Handle
      end
      if not bRetained then
        self.PendingDelegateHandles[#self.PendingDelegateHandles + 1] = Handle
      end
    end
  end
  if self.Scene then
    Cleanup(function()
      self.Scene:SetInteractionPolicy(false)
    end)
    Cleanup(function()
      self.Scene:SetVisibility(UE.ESlateVisibility.Collapsed)
    end)
  end
  self:_Visible("Text_BuildState", true)
  self:_Text("Text_BuildState", "\233\133\141\231\189\174/\228\188\154\232\175\157/\232\181\132\230\186\144\229\136\157\229\167\139\229\140\150\229\164\177\232\180\165\239\188\155\232\175\183\228\191\174\229\164\141\229\144\142\233\135\141\229\188\128\230\136\150\233\128\128\229\135\186\239\188\154\n" .. Failure.reason .. (#Failure.cleanupReasons > 0 and "\n\230\184\133\231\144\134\232\175\138\230\150\173\239\188\154" .. table.concat(Failure.cleanupReasons, "\239\188\155") or ""))
  self:_Log("\229\136\157\229\167\139\229\140\150\229\164\177\232\180\165\239\188\155\230\156\170\229\188\128\230\148\190\232\190\147\229\133\165")
  self:_RecordFailure("initialization", Failure.reason)
end

function c_UMG_Match3GameTest_Main:_Restart()
  local PendingReplay = self.PendingReplay
  self.PendingReplay, self.ReplayVerifiedBoard, self.bAutoReplay = nil, nil, false
  self.InitializationFailure = nil
  self.LastArtifactFailure, self.FailureArtifactResult, self.LastSubmittedCommand = nil, nil, nil
  self.Configuration = nil
  local Native, Session, Handle = self.Native, self.Session, self.SceneHandle
  local PendingHandles = self.PendingDelegateHandles or {}
  self.Native, self.Session, self.SceneHandle, self.Scene = nil, nil, nil, nil
  self.PendingDelegateHandles = {}
  local CleanupReasons = {}
  
  local function Release(Label, Callback)
    local bReleased, Reason = Match3Failure.Try(Callback)
    if not bReleased then
      CleanupReasons[#CleanupReasons + 1] = Label .. ":" .. tostring(Reason)
    end
    return bReleased
  end
  
  Release("native", function()
    if Native then
      Native:Cancel()
    end
  end)
  Release("session", function()
    if Session then
      Session:Cancel()
    end
  end)
  local Seen = {}
  
  local function Unregister(OldHandle)
    if not OldHandle or Seen[OldHandle] then
      return
    end
    Seen[OldHandle] = true
    if not Release("delegate/" .. tostring(OldHandle), function()
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(OldHandle)
    end) then
      self.PendingDelegateHandles[#self.PendingDelegateHandles + 1] = OldHandle
    end
  end
  
  Unregister(Handle)
  for _, OldHandle in ipairs(PendingHandles) do
    Unregister(OldHandle)
  end
  Release("guide", function()
    self.Guide:Cancel()
  end)
  Release("levelBrowser", function()
    if self.LevelBrowserPanel then
      self.LevelBrowserPanel:Hide()
    end
  end)
  for _, Name in ipairs({
    "GuideOverlay",
    "ResultOverlay",
    "Button_ResultSummary"
  }) do
    Release(Name, function()
      self:_Visible(Name, false)
    end)
  end
  self.LastResult = nil
  self.Scene = nil
  self.Generation = self.Generation + 1
  self.Selected = nil
  self.InspectedCell = nil
  self.HintedCells = nil
  self.PendingItem = nil
  self.Dialog = nil
  self.ReplayRecord = nil
  self:_Visible("Confirmation", false)
  self.DisplayHUD = nil
  self.bPlaybackPaused = false
  self.PlaybackSpeed = 1
  self.Scene = self.WidgetBP.BoardScene
  if #CleanupReasons > 0 then
    self:_InitializationFailure("\228\184\138\230\172\161\228\188\154\232\175\157\230\184\133\231\144\134\229\164\177\232\180\165\239\188\155\229\176\154\230\156\170\229\136\155\229\187\186\230\150\176\228\188\154\232\175\157\239\188\154" .. table.concat(CleanupReasons, "\239\188\155"))
    return
  end
  if self.Scene then
    self.Scene:SetVisibility(UE.ESlateVisibility.Visible)
  end
  local bReady, FailureReason = Match3Failure.TryWithReason(function()
    local Options = {}
    local Match3PlannerConfigAdapter = require(Match3ModulePath .. "Presentation/Match3PlannerConfigAdapter")
    local Match3PlannerConfigContract = require(Match3ModulePath .. "Contracts/Match3PlannerConfigContract")
    if self.Scene and self.Scene.UseEditorSourceConfiguration and self.Scene:UseEditorSourceConfiguration() then
      for _, TableDefinition in ipairs(Match3PlannerConfigContract.Tables) do
        _SP.DataManager:UnLoadTable(TableDefinition.Sheet)
      end
    end
    local PlannerRows = Match3PlannerConfigAdapter.Capture(function(Sheet)
      return _SP.DataManager:GetTable(Sheet)
    end)
    
    function Options.ReadPlannerTable(Sheet)
      return PlannerRows[Sheet]
    end
    
    if self.Scene and self.Scene.UseEditorSourceConfiguration and self.Scene:UseEditorSourceConfiguration() then
      function Options.ReadSource(SourcePath)
        return _SP.LoadManager:LoadFileToString("Script/" .. SourcePath, "Match3GameTest.Config", _SP.PathUtil.DirectoryType.Content)
      end
    end
    self.Configuration = Match3ConfigLoader.Load(Options)
    local LevelId = self.SelectedLevelId or self.Configuration.Entry.DefaultLevelId
    local Level = PendingReplay and Match3Util.Copy(PendingReplay.replay.level) or self:_LoadLevel(LevelId)
    if PendingReplay then
      self.ReplayRecord = Match3Util.Copy(PendingReplay.replay)
      self.ReplayVerifiedBoard = PendingReplay.verifiedBoard
      self.ReplayIndex = 1
    end
    for LevelIndex, Entry in ipairs(self.PlayableLevels) do
      if Entry.Id == LevelId then
        self.LevelIndex = LevelIndex
      end
    end
    if Level.presentationOverrides then
      Options.LevelOverrides = Level.presentationOverrides
      self.Configuration = Match3ConfigLoader.Load(Options)
    end
    self.Session = Match3Session.New(Level, Match3Catalog)
  end, debug.traceback)
  if not bReady then
    self.Session = nil
    self:_InitializationFailure(FailureReason)
    return
  end
  if self.Scene and self.Scene.GetCapabilities then
    local bNativeReady, NativeFailure = Match3Failure.TryWithReason(function()
      self.Scene:SetPlaybackState(false, 1)
      if self.Scene.SetScreenEffectLayer then
        self.Scene:SetScreenEffectLayer(self.WidgetBP.Canvas_ScreenEffects)
      end
      self.Native = Match3NativeAdapter.New(self.Scene, "Match3GameTest-" .. tostring(self.ControllerID) .. "-" .. self.Generation, self.Configuration, function(Event)
        if self.bActive then
          self:_NativeEvent(Event)
        end
      end)
      self.Native:BindHUD(self.WidgetBP)
      self.SceneHandle = _SP.DelegateEntry:RegisterCPPDelegate_String(self.Scene.OnSceneEvent, self, c_UMG_Match3GameTest_Main._SceneEvent)
      local bApplied, Reason = self.Native:Snapshot(self.Session.board)
      if not bApplied then
        return Match3Failure.Reject(Reason)
      end
      self:_Visible("Text_BuildState", false)
    end, debug.traceback)
    if not bNativeReady then
      self:_InitializationFailure(NativeFailure)
      self:_RefreshHUD()
      return
    end
  else
    self:_InitializationFailure("\228\184\187UMG\231\188\186\229\176\145\229\142\159\231\148\159 BoardScene \229\143\152\233\135\143\n\232\175\183\230\163\128\230\159\165\232\181\132\228\186\167\231\188\150\232\175\145\229\143\138 Match3SceneWidget \230\168\161\229\157\151\229\138\160\232\189\189\n\231\186\175Lua\230\181\139\232\175\149\228\187\141\229\143\175\228\187\142\228\184\138\230\150\185\230\140\137\233\146\174\232\191\144\232\161\140")
    self:_RefreshHUD()
    return
  end
  self:_RefreshHUD()
  if not self.ReplayRecord and not self:_TryFinalizeResult() then
    self:_StartIntroductions()
  end
end

function c_UMG_Match3GameTest_Main:_LoadLevel(LevelId)
  if type(LevelId) == "string" and LevelId:match("^Experience%d%d%d$") then
    return self.ExperiencePanel:LoadLevel(LevelId)
  end
  return Match3LevelRepository.Load(LevelId, function(JsonPath)
    return FileLoader.LoadJsonFile(JsonPath, "Match3GameTest", _SP.PathUtil.DirectoryType.Content)
  end)
end

function c_UMG_Match3GameTest_Main:_SceneEvent(DelegateID, Text)
  if self.bActive and DelegateID == self.SceneHandle and self.Native then
    self.Native:Receive(Text)
  end
end

function c_UMG_Match3GameTest_Main:_NativeEvent(Event)
  if Event.kind == "audioError" then
    self:_Log("\233\159\179\230\149\136\232\175\183\230\177\130\229\188\130\229\184\184\239\188\154" .. tostring(Event.reason))
    return
  end
  if not (self.bActive ~= false and self.Session) or self.Native and self.Native.bFaulted then
    return
  end
  if Event.kind == "marker" then
    if Event.hud then
      self.DisplayHUD = Event.hud
      self:_RefreshHUD()
    end
    return
  end
  if Event.kind == "idle" then
    if self.Dialog == "introduction" then
      self:_AdvanceIntroduction()
      return
    end
    self.DisplayHUD = nil
    self.Scene:SetInteractionPolicy(not self.Dialog and not self.ReplayRecord and self.Session.board.status == "playing")
    self:_SyncVisualContext()
    self:_RefreshHUD()
    if not self.ReplayRecord and not self:_TryFinalizeResult() then
      self:_StartIntroductions()
    end
    if self.ExperiencePanel then
      self.ExperiencePanel:Pump()
    end
    return
  end
  if self.Dialog then
    return
  end
  if Event.kind == "hint" then
    local Moves = Match3CommandExecutor.LegalMoves(self.Session.board, Match3Catalog)
    local Command = Moves[1]
    if Command then
      self.HintedCells = {
        {
          r = Command.r,
          c = Command.c
        },
        {
          r = Command.tr,
          c = Command.tc
        }
      }
      self:_Log(string.format("\230\143\144\231\164\186\239\188\154(%d,%d) \226\134\146 (%d,%d)", Command.r, Command.c, Command.tr, Command.tc))
    end
  elseif Event.kind == "cancelled" then
    self.Selected, self.InspectedCell, self.HintedCells = nil, nil, nil
    self:_Log("\230\140\135\233\146\136\230\141\149\232\142\183\229\143\150\230\182\136")
  elseif Event.kind == "cell" or Event.kind == "swap" then
    self.HintedCells = nil
    if 2 == self.Mode then
      self.InspectedCell = {
        r = Event.r,
        c = Event.c
      }
      self:_Text("Text_Diagnostics", Match3Inspector.Describe(self.Session.board, Event.r, Event.c, Match3Catalog) .. "\n\n\229\142\159\231\148\159\230\152\190\231\164\186\230\128\129\239\188\136\231\139\172\231\171\139\228\186\142\232\167\132\229\136\153\239\188\137\239\188\154\n" .. self.Native:DescribeCellVisuals(Event.r, Event.c))
      self:_SyncVisualContext()
      return
    end
    if self.PendingItem then
      local Item = self.PendingItem
      if "ForceSwap" == Item then
        if Event.kind == "swap" then
          self:_SubmitCommand({
            kind = "item",
            item = Item,
            r = Event.r,
            c = Event.c,
            tr = Event.tr,
            tc = Event.tc
          })
        elseif self.Selected then
          self:_SubmitCommand({
            kind = "item",
            item = Item,
            r = self.Selected.r,
            c = self.Selected.c,
            tr = Event.r,
            tc = Event.c
          })
        else
          self.Selected = {
            r = Event.r,
            c = Event.c
          }
        end
      else
        self:_SubmitCommand({
          kind = "item",
          item = Item,
          r = Event.r,
          c = Event.c,
          direction = Event.kind == "swap" and Event.tr ~= Event.r and "LineV" or "LineH"
        })
      end
    elseif Event.kind == "swap" then
      self:_SubmitCommand({
        kind = "swap",
        r = Event.r,
        c = Event.c,
        tr = Event.tr,
        tc = Event.tc
      })
    elseif self.Selected and 1 == math.abs(self.Selected.r - Event.r) + math.abs(self.Selected.c - Event.c) then
      self:_SubmitCommand({
        kind = "swap",
        r = self.Selected.r,
        c = self.Selected.c,
        tr = Event.r,
        tc = Event.c
      })
    else
      self.Selected = {
        r = Event.r,
        c = Event.c
      }
      self:_Log("\233\128\137\230\139\169\230\160\188(" .. Event.r .. "," .. Event.c .. ")")
    end
  end
  self:_SyncVisualContext()
end

function c_UMG_Match3GameTest_Main:_StartIntroductions()
  if not (not self.bDeferIntroductions and not self.Dialog and 1 == self.Mode and not self.ReplayRecord and self.Native and not self.Native.bFaulted and not self.Native.bPlaying and self.Session) or self.Session.board.status ~= "playing" then
    return
  end
  if self.Guide:Start(self.Session.board, self.Configuration) then
    self.bDialogWasPlaybackPaused = self.bPlaybackPaused
    self.Dialog = "introduction"
    self.Session:Pause(true)
    self.Selected, self.InspectedCell, self.HintedCells = nil, nil, nil
    self:_SyncVisualContext()
    self:_PresentIntroduction()
  end
end

function c_UMG_Match3GameTest_Main:_PresentIntroduction()
  self:_RefreshGuideCard()
  if not self:_PauseNative(false) then
    return
  end
  local bSubmitted, Reason = self.Native:TimedFeedback(self.Session.board, self.Configuration.HUD.ObstacleIntroSeconds)
  if not bSubmitted then
    self:_CloseGuide(false)
    self:_PresentationFailure(Reason)
  end
end

function c_UMG_Match3GameTest_Main:_AdvanceIntroduction()
  if self.Guide:Advance() then
    self:_PresentIntroduction()
  else
    self:_CloseGuide(false)
  end
end

function c_UMG_Match3GameTest_Main:_OpenGuideHelp()
  if not (not self.Dialog and self.Session and self.Native) or self.Native.bFaulted then
    return
  end
  if not self.Guide:OpenHelp(self.Configuration) then
    return
  end
  self.bDialogWasPlaybackPaused = self.bPlaybackPaused
  self.Dialog = "guide"
  self.Session:Pause(true)
  self.Selected, self.InspectedCell, self.HintedCells = nil, nil, nil
  self:_SyncVisualContext()
  if not self:_PauseNative(true) then
    return
  end
  self.Scene:SetInteractionPolicy(false)
  self:_RefreshGuideCard()
end

function c_UMG_Match3GameTest_Main:_RefreshGuideCard()
  local Card = self.Guide:Current()
  if not Card then
    return
  end
  self:_Visible("GuideOverlay", true)
  self:_Text("Text_GuideTitle", Card.Definition.Title)
  self:_Text("Text_GuideDescription", Card.Definition.Description)
  self:_Text("Text_GuideProgress", string.format("%s  %d/%d  |  \233\161\185\231\155\174V1  |  %s", self.Guide.bAutomatic and "\233\166\150\230\172\161\233\129\135\232\167\129" or "\232\138\130\231\130\185\229\184\174\229\138\169", self.Guide.Index, #self.Guide.Cards, Card.Key))
  self:_Text("Label_GuideNext", self.Guide.bAutomatic and "\228\184\139\228\184\128\229\188\160" or "\228\184\139\228\184\128\233\161\185")
  self:_Text("Label_GuideClose", self.Guide.bAutomatic and "\230\156\172\230\137\185\232\183\179\232\191\135" or "\232\191\148\229\155\158\230\184\184\230\136\143")
  self:_Visible("Button_GuidePrevious", not self.Guide.bAutomatic)
end

function c_UMG_Match3GameTest_Main:_CloseGuide(bDismiss)
  if self.Dialog ~= "guide" and self.Dialog ~= "introduction" then
    return
  end
  local bAutomatic = self.Dialog == "introduction"
  if bDismiss then
    self.Guide:Dismiss()
  else
    self.Guide:Cancel()
  end
  if bAutomatic and self.Native and self.Native.bPlaying then
    local bApplied, Reason = self.Native:Snapshot(self.Session.board)
    if not bApplied then
      self:_PresentationFailure(Reason)
    end
  end
  self:_Visible("GuideOverlay", false)
  self:_CloseDialog()
  self:_RefreshHUD()
end

function c_UMG_Match3GameTest_Main:_SyncVisualContext()
  if self.Native and not self.Native.bCancelled and not self.Native.bFaulted then
    local SelectedCell = self.Selected
    if 2 == self.Mode then
      SelectedCell = self.InspectedCell
    end
    local ContextMode = 2 == self.Mode and "Inspect" or self.PendingItem and "ItemTarget" or "Play"
    local bApplied, Reason = self.Native:SetVisualContext(SelectedCell, self.HintedCells, self.Dialog ~= nil, ContextMode)
    if false == bApplied then
      self:_PresentationFailure(Reason)
    end
  end
end

function c_UMG_Match3GameTest_Main:_PresentationFailure(Reason)
  self.DisplayHUD = nil
  if self.Native and self.Native.bFaulted then
    if self.Session then
      self.Session:Pause(true)
    end
    self.Selected, self.InspectedCell, self.HintedCells, self.PendingItem = nil, nil, nil, nil
    self.Guide:Cancel()
    if self.Dialog ~= "exit" then
      self.Dialog = nil
    end
    self:_Visible("GuideOverlay", false)
    self:_Visible("ResultOverlay", false)
    if self.LevelBrowserPanel then
      self.LevelBrowserPanel:Hide()
    end
    self:_Visible("Text_BuildState", true)
    local Failure = self.Native.Failure or {}
    self:_Text("Text_BuildState", "\232\161\168\231\142\176\230\149\133\233\154\156\239\188\155\229\183\178\229\176\129\233\148\129\232\190\147\229\133\165\239\188\140\232\175\183\233\135\141\229\188\128\230\136\150\233\128\128\229\135\186\227\128\130\n\229\142\159\229\167\139\229\142\159\229\155\160\239\188\154" .. tostring(Failure.reason or Reason) .. "\n\230\129\162\229\164\141\229\142\159\229\155\160\239\188\154" .. tostring(Failure.recoveryReason or "\229\191\171\231\133\167\229\164\177\232\180\165"))
    self:_Log("\232\161\168\231\142\176\230\129\162\229\164\141\229\164\177\232\180\165\239\188\155\229\183\178\228\191\157\231\149\153\232\167\132\229\136\153\231\187\147\230\158\156\229\185\182\229\176\129\233\148\129\232\190\147\229\133\165\239\188\154" .. tostring(Reason))
  else
    self:_Log("\232\161\168\231\142\176\229\183\178\230\129\162\229\164\141\230\157\131\229\168\129\229\191\171\231\133\167\239\188\154" .. tostring(Reason))
  end
  self:_RecordFailure("presentation", Reason)
end

function c_UMG_Match3GameTest_Main:_RecordFailure(Stage, Reason)
  local Failure = not self.InitializationFailure and self.Native and self.Native.Failure
  local Key = Failure or Stage .. ":" .. tostring(Reason)
  if self.LastArtifactFailure == Key then
    return
  end
  self.LastArtifactFailure = Key
  local Native = self.Native
  local Result = Match3FailureArtifact.Save({
    stage = Stage,
    reason = Reason,
    failure = Failure,
    generation = self.Generation,
    board = self.Session and self.Session.board,
    configuration = self.Configuration,
    levelId = self.SelectedLevelId,
    lastSubmittedCommand = self.LastSubmittedCommand,
    presentation = Native and {
      state = Native.State,
      revision = Native.Revision,
      batchId = Native.PendingBatchId,
      sessionId = Native.SessionId
    } or nil
  })
  self.FailureArtifactResult = Result
  if Result.ok then
    Match3Failure.Log("\230\149\133\233\154\156\232\175\138\230\150\173\229\183\178\229\134\153\229\133\165Saved/" .. Result.path .. "\239\188\136\228\184\141\230\152\175\230\173\163\229\184\184\233\128\154\229\133\179\232\175\129\230\141\174\239\188\137")
  else
    Match3Failure.Log("\230\149\133\233\154\156\232\175\138\230\150\173\230\156\170\232\144\189\231\155\152\239\188\155\229\142\159\230\149\133\233\154\156\229\176\129\233\148\129\228\191\157\230\140\129\239\188\154" .. tostring(Result.reason))
  end
end

function c_UMG_Match3GameTest_Main:_PauseNative(bPaused)
  if not self.Native or self.Native.bFaulted or self.Native.bCancelled then
    return false
  end
  local bApplied, Reason = self.Native:Pause(bPaused, self.PlaybackSpeed)
  if not bApplied then
    self:_PresentationFailure(Reason)
    return false
  end
  return true
end

function c_UMG_Match3GameTest_Main:_SubmitCommand(Command, FromReplay)
  if not (self.bActive ~= false and not self.Dialog and self.Session and self.Native) or self.Native.bCancelled or self.Native.bFaulted or self.Native.bPlaying then
    return
  end
  if self.ReplayRecord and not FromReplay then
    self:_Log("\229\155\158\230\148\190\230\156\159\233\151\180\232\175\183\228\189\191\231\148\168\229\155\158\230\148\190\229\141\149\230\173\165\230\136\150\233\135\141\229\188\128")
    return
  end
  local Previous = self.Session:Snapshot()
  local Result = self.Session:Command(Command)
  self.Selected = nil
  self.HintedCells = nil
  if Result.ok then
    self.LastRejectedCommand = nil
    self.LastSubmittedCommand = Match3Util.Copy(Command)
    self.PendingItem = nil
    self.DisplayHUD = Result.trace and Result.trace.InitialHUD or nil
    local bPlayed, PlaybackError = self.Native:Submit(self.Session.board, Previous, Result.trace)
    if not bPlayed then
      self:_PresentationFailure(PlaybackError)
    else
      self:_Log("\229\145\189\228\187\164\229\183\178\230\143\144\228\186\164\239\188\140revision=" .. self.Session.board.revision .. "\239\188\155\228\186\139\228\187\182=" .. #Result.events)
    end
  else
    self.LastRejectedCommand = {
      command = Match3Util.Copy(Command),
      reason = tostring(Result.reason):match([[
^[^
]*]])
    }
    self:_Log("\230\156\170\230\143\144\228\186\164\239\188\154" .. tostring(Result.reason):match([[
^[^
]*]]))
    if tostring(Result.reason):find("match", 1, true) or tostring(Result.reason):find("\229\140\185\233\133\141", 1, true) then
      local bPlayed, Reason = self.Native:InvalidSwap(self.Session.board, Command)
      if not bPlayed and Reason then
        self:_PresentationFailure(Reason)
      end
    end
  end
  self:_RefreshHUD()
  self:_SyncVisualContext()
  self:_TryFinalizeResult()
  if self.ExperiencePanel then
    self.ExperiencePanel:Refresh()
  end
  return Result
end

function c_UMG_Match3GameTest_Main:_RefreshHUD()
  if not self.Session then
    return
  end
  local Board = self.Session.board
  for Index, Name in ipairs(self.Configuration.HUD.GoalWidgetNames) do
    self:_Visible(Name, Board.goals[Index] ~= nil)
  end
  self:_Text("Text_HUD", string.format("%s | %s | %s", Board.level.name or Board.level.id, ({
    "\230\184\184\231\142\169",
    "\230\163\128\230\159\165",
    "\231\148\168\228\190\139"
  })[self.Mode], Board.level.source and Board.level.source.kind == "normal_campaign_candidate" and "\230\173\163\229\184\184\229\186\147\229\173\152\229\128\153\233\128\137\194\183\230\156\170\229\174\140\230\136\144Editor\233\170\140\230\148\182" or Board.level.source and Board.level.source.kind == "experimental_experience" and "\229\174\158\233\170\140\228\189\147\233\170\140\194\183\230\156\186\229\136\182\229\143\151\233\153\144\194\183\228\184\141\232\174\161\229\142\159\229\133\179\233\128\154\229\133\179" or "\232\175\138\230\150\173\230\160\183\228\190\139\194\183\228\184\141\232\174\161\230\173\163\229\184\184\233\128\154\229\133\179"))
  local Entry = Match3Catalog.entries[self.CaseIndex]
  self:_Visible("PlaybackControls", 3 == self.Mode)
  self:_Text("Label_PausePlayback", self.bPlaybackPaused and "\231\187\167\231\187\173\230\146\173\230\148\190" or "\230\154\130\229\129\156\230\146\173\230\148\190")
  self:_Text("Label_SpeedPlayback", tostring(self.PlaybackSpeed) .. "\229\128\141\233\128\159")
  self.WidgetBP.Button_PausePlayback:SetIsEnabled(self.Native and self.Native.bPlaying or false)
  self.WidgetBP.Button_StepPlayback:SetIsEnabled(self.Native and self.Native.bPlaying or false)
  self:_Text("Text_Diagnostics", "\233\128\187\232\190\145revision=" .. Board.revision .. "\239\188\155\231\138\182\230\128\129=" .. Board.status .. "\n\230\146\173\230\148\190=" .. tostring(self.Native and self.Native.bPlaying or false) .. "\239\188\155\232\161\168\231\142\176\231\138\182\230\128\129=" .. tostring(self.Native and self.Native.State or "\230\156\170\229\176\177\231\187\170") .. "\n\233\133\141\231\189\174\239\188\154" .. (self.Configuration and self.Configuration.ProfileId .. "/" .. self.Configuration.PlatformId .. " " .. self.Configuration.VersionDigest .. " " .. self.Configuration.LoadMode .. " " .. self.Configuration.PlannerSource or "\230\156\170\229\176\177\231\187\170") .. "\n\231\148\168\228\190\139\239\188\154" .. Entry.category .. "/" .. Entry.id .. "\n" .. Entry.rule .. "\n" .. Entry.test .. [[


]] .. table.concat(self.History, "\n"))
  local Slots = {}
  for _, Id in ipairs(Board.level.itemSlots or Items) do
    Slots[Id] = true
  end
  for _, Id in ipairs(Items) do
    self:_Visible("Button_" .. Id, 1 ~= self.Mode or Slots[Id])
    self.WidgetBP["Button_" .. Id]:SetIsEnabled((Board.items[Id] or 0) > 0 and Board.status == "playing" and nil ~= self.Native and not self.Native.bPlaying and not self.Native.bFaulted and not self.Dialog)
  end
  local bFaulted = nil ~= self.InitializationFailure or self.Native and self.Native.bFaulted or false
  for _, Name in ipairs({
    "Mode",
    "Case",
    "Tests",
    "RunCase",
    "Replay",
    "Help",
    "SpeedPlayback",
    "ResultSummary"
  }) do
    self.WidgetBP["Button_" .. Name]:SetIsEnabled(not bFaulted)
  end
  self:_Visible("Button_ResultSummary", nil ~= self.LastResult and not self.ReplayRecord)
  if self.ExperiencePanel then
    self.ExperiencePanel:Refresh()
  end
end

function c_UMG_Match3GameTest_Main:_TryFinalizeResult()
  if not (self.bActive ~= false and self.Session and self.Native) or self.Native.bCancelled or self.Native.bFaulted or self.Native.bPlaying or self.ReplayRecord or self.Session.board.status == "playing" or self.Dialog then
    return false
  end
  if self.LastResult then
    return true
  end
  local Board = self.Session.board
  self.LastResult = Match3ResultSummary.Build(Board, self.Configuration)
  if self.ExperiencePanel then
    self.ExperiencePanel:Terminal()
  end
  local HostResult = {
    status = Board.status,
    score = Board.score,
    revision = Board.revision
  }
  self.Host:Submit(self.Native.SessionId, HostResult)
  self:_Visible("Button_ResultSummary", true)
  self:_Text("Label_ResultSummary", self.Configuration.Result.SummaryLabel)
  if 1 == self.Mode then
    self:_OpenResult()
  end
  return true
end

function c_UMG_Match3GameTest_Main:_SetResultTint(WidgetName, Components)
  local TextWidget = self.WidgetBP[WidgetName]
  local SlateColor = UE.FSlateColor()
  SlateColor.SpecifiedColor = UE.FLinearColor(Components[1], Components[2], Components[3], Components[4])
  TextWidget:SetColorAndOpacity(SlateColor)
end

function c_UMG_Match3GameTest_Main:_OpenResult()
  if not (self.bActive and not self.Dialog and self.LastResult and not self.ReplayRecord and self.Native) or self.Native.bFaulted or self.Native.bPlaying then
    return
  end
  local Summary, Settings = self.LastResult, self.Configuration.Result
  self.bDialogWasPlaybackPaused = self.bPlaybackPaused
  self.Dialog = "result"
  self.Selected, self.InspectedCell, self.HintedCells, self.PendingItem = nil, nil, nil, nil
  self.Session:Pause(true)
  if not self:_PauseNative(true) then
    return
  end
  self.Scene:SetInteractionPolicy(false)
  self:_SyncVisualContext()
  self:_Text("Text_ResultTitle", Summary.Title)
  self:_SetResultTint("Text_ResultTitle", Summary.TitleTint)
  self:_Text("Text_ResultLevel", Summary.LevelName)
  self:_Text("Text_ResultDescription", Summary.Description)
  self:_Text("Text_ResultScore", Settings.ScoreLabel .. "  " .. Summary.Score)
  self:_Text("Text_ResultStars", Settings.StarsLabel .. "  " .. Summary.Stars .. "/3")
  self:_Text("Text_ResultMoves", Settings.MovesLabel .. "  " .. Summary.Moves)
  self:_Text("Text_ResultGoalsTitle", Settings.GoalsTitle)
  for Index = 1, 3 do
    local Name, Goal = "Text_ResultGoal" .. Index, Summary.Goals[Index]
    self:_Visible(Name, nil ~= Goal)
    if Goal then
      self:_Text(Name, string.format("%s  %s/%s  \194\183  %s", Goal.Name, Goal.Progress, Goal.Required, Goal.StateLabel))
      self:_SetResultTint(Name, Goal.Tint)
    end
  end
  self:_Text("Label_ResultRetry", Settings.RetryLabel)
  self:_Text("Label_ResultReview", Settings.ReviewLabel)
  self:_Text("Label_ResultExit", Settings.ExitLabel)
  self.WidgetBP.ResultScroll:ScrollToStart()
  self:_Visible("ResultOverlay", true)
end

function c_UMG_Match3GameTest_Main:_CloseResult()
  if self.Dialog ~= "result" then
    return
  end
  self:_Visible("ResultOverlay", false)
  self:_CloseDialog()
end

function c_UMG_Match3GameTest_Main:_RetryResult()
  if self.bActive and self.Dialog == "result" then
    self:_Restart()
  end
end

function c_UMG_Match3GameTest_Main:_ExitResult()
  if self.bActive and self.Dialog == "result" then
    self:GetParentSubModule():CloseWidget("UMG_Match3GameTest_Main")
  end
end

function c_UMG_Match3GameTest_Main:_Tests(Filter)
  local Report = Match3Runner.Run(Filter)
  self:_Log("\232\161\140\228\184\186\230\181\139\232\175\149\239\188\154" .. Report.passed .. "\233\128\154\232\191\135\239\188\140" .. Report.failed .. "\229\164\177\232\180\165")
  local Lines = {}
  for _, Case in ipairs(Report.cases) do
    Lines[#Lines + 1] = (Case.ok and "PASS " or "FAIL ") .. Case.id .. (Case.reason and "\n" .. Case.reason or "")
  end
  self:_Text("Text_Diagnostics", table.concat(Lines, "\n"))
end

function c_UMG_Match3GameTest_Main:_ReplayStep()
  if not (self.bActive ~= false and self.Session and self.Native) or self.Native.bFaulted or self.Native.bPlaying or self.Dialog then
    return
  end
  if not self.ReplayRecord then
    self.LastResult = nil
    self:_Visible("Button_ResultSummary", false)
    self.ReplayRecord = Match3Replay.Export(self.Session.board)
    self.ReplayIndex = 1
    local bReady, FailureReason = Match3Failure.Try(function()
      self.Session:Cancel()
      self.Native:Cancel()
      self.Native = nil
      self.Session = Match3Session.New(self.ReplayRecord.level, Match3Catalog)
      self.Generation = self.Generation + 1
      self.Native = Match3NativeAdapter.New(self.Scene, "Match3GameTest-" .. tostring(self.ControllerID) .. "-" .. self.Generation, self.Configuration, function(Event)
        if self.bActive then
          self:_NativeEvent(Event)
        end
      end)
      self.DisplayHUD = nil
      self.Native:BindHUD(self.WidgetBP)
      local bApplied, Reason = self.Native:Snapshot(self.Session.board)
      if not bApplied then
        return Match3Failure.Reject(Reason)
      end
    end)
    if not bReady then
      self:_InitializationFailure(FailureReason)
      self:_RefreshHUD()
      return
    end
    self:_Log("\229\183\178\233\135\141\231\189\174\229\136\176\229\155\158\230\148\190\232\181\183\231\130\185\239\188\140\229\134\141\230\172\161\231\130\185\229\135\187\229\155\158\230\148\190\233\128\144\229\145\189\228\187\164\230\142\168\232\191\155")
    self:_RefreshHUD()
    return
  end
  local Command = self.ReplayRecord.commands[self.ReplayIndex]
  if not Command then
    self:_Log("\229\155\158\230\148\190\229\174\140\230\136\144")
    return
  end
  local Result = self:_SubmitCommand(Command, true)
  if Result and Result.ok then
    self.ReplayIndex = self.ReplayIndex + 1
  elseif Result then
    self.bAutoReplay = false
    self:_Log("\232\183\175\229\190\132\229\145\189\228\187\164\230\156\170\230\143\144\228\186\164\239\188\155\229\155\158\230\148\190\229\129\156\230\173\162\239\188\154" .. tostring(Result.reason))
  end
  if self.ExperiencePanel then
    self.ExperiencePanel:Refresh()
  end
end

function c_UMG_Match3GameTest_Main:_Dialog(Kind, Text)
  if self.bActive == false or self.Dialog then
    return
  end
  self.bDialogWasPlaybackPaused = self.bPlaybackPaused
  self.Dialog = Kind
  self.Selected, self.InspectedCell, self.HintedCells = nil, nil, nil
  self:_Visible("Confirmation", true)
  if self.Session then
    self.Session:Pause(true)
  end
  if self.Native and not self.Native.bFaulted then
    local bPaused, Reason = self.Native:Pause(true, self.PlaybackSpeed)
    if not bPaused then
      self:_PresentationFailure(Reason)
    end
    if self.Scene then
      self.Scene:SetInteractionPolicy(false)
    end
  end
  self:_SyncVisualContext()
  self:_Log(Text)
end

function c_UMG_Match3GameTest_Main:_CloseDialog()
  if self.bActive == false then
    return
  end
  local ClosedKind = self.Dialog
  self.Dialog = nil
  if self.LevelBrowserPanel then
    self.LevelBrowserPanel:Hide()
  end
  self:_SyncVisualContext()
  self:_Visible("Confirmation", false)
  if self.Session and not self.InitializationFailure and (not self.Native or not self.Native.bFaulted) then
    self.Session:Pause(false)
  end
  if self.Native and not self.Native.bFaulted then
    self.bPlaybackPaused = self.bDialogWasPlaybackPaused or false
    local bPaused, Reason = self.Native:Pause(self.bPlaybackPaused, self.PlaybackSpeed)
    if false == bPaused then
      self:_PresentationFailure(Reason)
    end
    if self.Scene and not self.Native.bFaulted then
      self.Scene:SetInteractionPolicy(nil ~= self.Session and self.Session.board.status == "playing" and not self.Native.bPlaying)
    end
  end
  self:_TryFinalizeResult()
  if "levels" == ClosedKind then
    self.bDeferIntroductions = nil
    self:_StartIntroductions()
  end
  if self.ExperiencePanel then
    self.ExperiencePanel:Pump()
  end
end

function c_UMG_Match3GameTest_Main:_Cleanup()
  self.bActive = false
  self.bAutoReplay, self.PendingReplay, self.bDeferIntroductions = false, nil, nil
  self.DelegateGeneration = (self.DelegateGeneration or 0) + 1
  local Native, Session, SceneHandle = self.Native, self.Session, self.SceneHandle
  local Handles, PendingHandles = self.DelegateHandles or {}, self.PendingDelegateHandles or {}
  self.Native, self.Session, self.SceneHandle, self.Scene = nil, nil, nil, nil
  self.DelegateHandles, self.PendingDelegateHandles = {}, {}
  self.LastResult = nil
  self.Dialog = nil
  local Reasons = {}
  
  local function Cleanup(Label, Callback)
    local bCleaned, Reason = Match3Failure.Try(Callback)
    if not bCleaned then
      Reasons[#Reasons + 1] = Label .. ":" .. tostring(Reason)
    end
    return bCleaned
  end
  
  Cleanup("guide", function()
    if self.Guide then
      self.Guide:Cancel()
    end
  end)
  Cleanup("levelBrowser", function()
    if self.LevelBrowserPanel then
      self.LevelBrowserPanel:Hide()
    end
  end)
  for _, Name in ipairs({
    "GuideOverlay",
    "ResultOverlay",
    "Button_ResultSummary"
  }) do
    Cleanup(Name, function()
      self:_Visible(Name, false)
    end)
  end
  Cleanup("native", function()
    if Native then
      Native:Cancel()
    end
  end)
  Cleanup("session", function()
    if Session then
      Session:Cancel()
    end
  end)
  local Seen = {}
  
  local function Unregister(Handle)
    if not Handle or Seen[Handle] then
      return
    end
    Seen[Handle] = true
    if not Cleanup("delegate/" .. tostring(Handle), function()
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
    end) then
      self.PendingDelegateHandles[#self.PendingDelegateHandles + 1] = Handle
    end
  end
  
  Unregister(SceneHandle)
  for _, Handle in ipairs(Handles) do
    Unregister(Handle)
  end
  for _, Handle in ipairs(PendingHandles) do
    Unregister(Handle)
  end
  Cleanup("cursor", function()
    _SP.SPUtil.ShowMouseCursor(false, "Match3GameTest")
  end)
  self.CleanupReasons = Reasons
  if #Reasons > 0 then
    Match3Failure.Log("\233\161\181\233\157\162\230\184\133\231\144\134\230\156\170\229\133\168\233\131\168\230\136\144\229\138\159\239\188\155\230\151\167\229\155\158\232\176\131\229\183\178\230\146\164\233\148\128\239\188\140\232\167\163\231\187\145\229\143\165\230\159\132\228\191\157\231\149\153\229\190\133\233\135\141\232\175\149\239\188\154" .. table.concat(Reasons, "\239\188\155"))
  end
end

function c_UMG_Match3GameTest_Main:OnHidden()
  self:_Cleanup()
end

function c_UMG_Match3GameTest_Main:OnUnInitialize()
  self:_Cleanup()
end

return Match3Failure.Expose(c_UMG_Match3GameTest_Main)
