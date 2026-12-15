local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Failure = require(Match3ModulePath .. "Core/Match3Failure")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3LevelBrowser = require(Match3ModulePath .. "Diagnostics/Match3LevelBrowser")
local Match3LevelBrowserPanel = require(Match3ModulePath .. "Presentation/Match3LevelBrowserPanel")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3NativeAdapter = require(Match3ModulePath .. "Presentation/Match3NativeAdapter")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3ObstacleGuide = require(Match3ModulePath .. "Session/Match3ObstacleGuide")
local Match3FailureArtifact = require(Match3ModulePath .. "Diagnostics/Match3FailureArtifact")
local Json = require("Util/Json/dkjson")
local Match3LevelBrowserTests = {}

local function LoadController()
  local Path = Match3ModulePath .. "Controller/c_UMG_Match3GameTest_Main"
  local PreviousProject, PreviousDefinition = _SP, package.loaded[Path]
  if not _SP.MakeClass then
    local OfflineProject = {
      Logger = _SP.Logger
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

local function CheckModel()
  local Entries = Match3LevelRepository.List()
  local Browser = Match3LevelBrowser.New(Entries)
  local NormalCount, DiagnosticCount = 0, 0
  for _, Entry in ipairs(Entries) do
    local Row = Browser:Resolve(Entry.Id)
    Match3Harness.Eq(Row.Id, Entry.Id)
    if Entry.EvidenceClass == "normal_candidate" then
      NormalCount = NormalCount + 1
    else
      DiagnosticCount = DiagnosticCount + 1
    end
  end
  Match3Harness.Eq(Browser.Registered, NormalCount)
  Match3Harness.Eq(Browser.Diagnostic, DiagnosticCount)
  Match3Harness.Eq(#Browser.Rows, 500 + DiagnosticCount)
  Match3Harness.Eq(Browser:Resolve(" 0001 ").Id, "Campaign001")
  Match3Harness.Eq(Browser:Resolve(1).Id, "Campaign001")
  Match3Harness.Eq(Browser:Resolve("Source137").AcceptanceStatus, "ineligible")
  for _, Invalid in ipairs({
    "0",
    "501",
    "-1",
    "1.0",
    "1e0",
    "",
    "../Data/Campaign001",
    "Campaign1",
    "campaign001",
    string.rep("1", 65),
    1.5,
    false
  }) do
    local Row, Reason = Browser:Resolve(Invalid)
    Match3Harness.Eq(Row, nil, "\233\157\158\230\179\149\231\155\180\232\190\190\228\184\141\232\131\189\230\148\185\229\143\152\228\188\154\232\175\157")
    Match3Harness.Eq(type(Reason), "string")
  end
  local Isolated = Match3LevelBrowser.New({
    {Id = "Source137", EvidenceClass = "diagnostic"}
  })
  Match3Harness.Eq(Isolated:Resolve("137"), nil)
  Match3Harness.Eq(Isolated:Resolve("Source137").Id, "Source137")
  Match3Harness.Eq(Isolated:SetFilter("campaign"), true)
  Match3Harness.Eq(#Isolated:Matches(), 500, "\230\151\160\233\153\144\229\136\151\232\161\168\228\184\128\230\172\161\231\187\153\229\135\186\229\133\168\233\131\168\229\140\185\233\133\141\233\161\185\239\188\140\228\184\141\229\134\141\229\136\134\233\161\181")
  Match3Harness.Eq(Isolated:IndexOfId("Campaign500"), 500, "\228\184\139\230\160\135\231\155\180\230\142\165\229\175\185\229\186\148\229\136\151\232\161\168\228\189\141\231\189\174")
  Match3Harness.Eq(Isolated:IndexOfId("Source137"), nil, "\229\189\147\229\137\141\231\173\155\233\128\137\229\164\150\231\154\132\232\161\140\230\178\161\230\156\137\228\184\139\230\160\135")
  Match3Harness.Eq(Isolated:SetQuery(" 0137 "), true)
  Match3Harness.Eq(#Isolated:Matches(), 1)
  Match3Harness.Eq(Isolated:Matches()[1].Id, "Campaign137")
  Match3Harness.Eq(Isolated:Matches()[1].Selectable, false)
  Match3Harness.Eq(Isolated:SetQuery("["), true)
  Match3Harness.Eq(#Isolated:Matches(), 0, "\229\133\179\233\148\174\232\175\141\228\184\141\232\131\189\228\189\156\228\184\186Lua\230\168\161\229\188\143\230\137\167\232\161\140")
  Match3Harness.Eq(Isolated:IndexOfId("Campaign137"), nil)
  Match3Harness.Eq(Isolated:SetQuery("Source"), true)
  Match3Harness.Eq(Isolated:SetFilter("diagnostic"), true)
  Match3Harness.Eq(#Isolated:Matches(), 1)
  Match3Harness.Eq(Isolated:IndexOfId("Source137"), 1)
  local Copy = Isolated:Matches()
  Copy[1].Id = "Campaign137"
  Match3Harness.Eq(Isolated:Resolve("Source137").Id, "Source137", "\229\136\151\232\161\168\229\137\175\230\156\172\228\184\141\232\131\189\230\148\185\231\155\174\229\189\149")
  local Before = Match3Util.Encode({
    Isolated.Filter,
    Isolated.Query
  })
  Match3Harness.Eq(Isolated:SetFilter("won"), false, "\228\184\141\232\131\189\231\173\155\233\128\137\230\156\170\231\139\172\231\171\139\232\175\129\230\152\142\231\154\132\230\136\144\229\138\159\230\160\135\231\173\190")
  Match3Harness.Eq(Isolated:SetQuery(string.rep("x", 65)), false)
  Match3Harness.Eq(Match3Util.Encode({
    Isolated.Filter,
    Isolated.Query
  }), Before)
  for _ = 1, 4 do
    Isolated:NextFilter()
  end
  Match3Harness.Eq(Isolated.Filter, "diagnostic")
  local Stats = Browser:Stats()
  Match3Harness.Eq(Stats.Total, 500)
  Match3Harness.Eq(Stats.Registered, NormalCount)
  Match3Harness.Eq(Stats.Unregistered, 500 - NormalCount)
  Match3Harness.Eq(Stats.Experimental, 0, "\230\178\161\230\156\137\228\189\147\233\170\140\231\155\174\229\189\149\230\151\182\228\184\141\232\153\154\230\138\165\229\174\158\233\170\140\230\149\176\233\135\143")
  Match3Harness.Eq(Stats.KnownPath, 0)
  for _, BadEntries in ipairs({
    {
      {
        Id = "Campaign501",
        EvidenceClass = "normal_candidate"
      }
    },
    {
      {
        Id = "Campaign001",
        EvidenceClass = "diagnostic"
      }
    },
    {
      {Id = "Source137"}
    },
    {
      {Id = "Source137", EvidenceClass = "diagnostic"},
      {Id = "Source137", EvidenceClass = "diagnostic"}
    }
  }) do
    local bAccepted = Match3Failure.Try(Match3LevelBrowser.New, BadEntries)
    Match3Harness.Eq(bAccepted, false)
  end
end

local function MakeWidget()
  local Widget = {
    OnClicked = {},
    OnTextChanged = {}
  }
  
  function Widget:SetText(Text)
    self.Text = tostring(Text)
  end
  
  function Widget:GetText()
    return self.Text or ""
  end
  
  function Widget:SetVisibility(Value)
    self.Visibility = Value
  end
  
  function Widget:SetIsEnabled(bEnabled)
    self.Enabled = bEnabled
  end
  
  return Widget
end

local function MakeEntry()
  local Entry = {
    Child = {}
  }
  local Root = MakeWidget()
  Root.OnClicked = {}
  
  function Root:SetBackgroundColor(Value)
    self.Brush = Value
  end
  
  Entry.RowRoot, Entry.Child.RowRoot = Root, Root
  for _, Name in ipairs({
    "Text_Index",
    "Text_Main",
    "Text_Detail",
    "Text_Evidence"
  }) do
    local Child = MakeWidget()
    
    function Child:SetColorAndOpacity(Value)
      self.Tint = Value
    end
    
    Entry[Name], Entry.Child[Name] = Child, Child
  end
  return Entry
end

local function MakeLevelList()
  local List = MakeWidget()
  List.BP_OnEntryInitialized = {}
  List.BP_OnItemClicked = {}
  
  function List:BP_SetListItems(Count)
    self.Count = Count
    self.SetCount = (self.SetCount or 0) + 1
  end
  
  function List:BP_NavigateToItem(Index)
    self.Navigated = Index
  end
  
  return List
end

local function MakeController(Catalog)
  local Controller = setmetatable({
    bActive = true,
    Mode = 2,
    Generation = 1,
    DelegateGeneration = 1,
    DelegateHandles = {},
    History = {},
    WidgetBP = {},
    PlaybackSpeed = 1,
    Guide = Match3ObstacleGuide.New(),
    Configuration = Match3ConfigLoader.Load(),
    PlayableLevels = Match3LevelRepository.List()
  }, {
    __index = LoadController()
  })
  
  function Controller:_Log(Text)
    self.History[#self.History + 1] = Text
  end
  
  for _, Name in ipairs(Match3LevelBrowserPanel.RequiredWidgets()) do
    Controller.WidgetBP[Name] = MakeWidget()
  end
  Controller.WidgetBP.UniFallView_Levels = MakeLevelList()
  for _, Name in ipairs({
    "Confirmation",
    "GuideOverlay",
    "ResultOverlay",
    "Button_ResultSummary",
    "Text_BuildState",
    "Text_Status"
  }) do
    Controller.WidgetBP[Name] = MakeWidget()
  end
  for _, Name in ipairs({
    "Restart",
    "Mode",
    "Case",
    "Tests",
    "RunCase",
    "Replay",
    "PausePlayback",
    "StepPlayback",
    "SpeedPlayback",
    "Help",
    "ResultSummary",
    "ResultRetry",
    "ResultReview",
    "ResultExit",
    "GuidePrevious",
    "GuideNext",
    "GuideClose",
    "Exit",
    "Confirm",
    "Cancel",
    "Shuffle",
    "Hammer",
    "ForceSwap",
    "Wand",
    "RocketH",
    "RocketV"
  }) do
    Controller.WidgetBP["Button_" .. Name] = MakeWidget()
  end
  local Scene = MakeWidget()
  
  function Scene:GetCapabilities()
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
      inputContextVersion = 1
    })
  end
  
  function Scene:PrepareResources()
    return true
  end
  
  function Scene:ApplySnapshot()
    return true
  end
  
  function Scene:SetVisualStateContext()
    return true
  end
  
  function Scene:SetInteractionPolicy(bEnabled)
    self.InputEnabled = bEnabled
  end
  
  function Scene:SetPlaybackState(bPaused)
    if self.bRejectPause then
      return Match3Failure.Reject("BrowserPauseRejected")
    end
    self.Paused = bPaused
  end
  
  function Scene:CancelSession()
    self.Cancelled = true
  end
  
  Controller.Scene, Controller.WidgetBP.BoardScene = Scene, Scene
  Controller.Session = Match3Session.New(require(Match3ModulePath .. "Data/Match3BombExplosionDemoLevel"), Catalog)
  Controller.Native = Match3NativeAdapter.New(Scene, "BrowserTest", Controller.Configuration, function()
  end)
  Match3Harness.Eq(Controller.Native:Snapshot(Controller.Session.board), true)
  Controller.LevelBrowserPanel = Match3LevelBrowserPanel.New(Controller, Controller.PlayableLevels)
  
  function Controller:_Restart()
    self.Restarts = (self.Restarts or 0) + 1
    self.LevelAtRestart, self.ModeAtRestart = self.SelectedLevelId, self.Mode
    self.Dialog = nil
  end
  
  return Controller
end

local function FindBinding(Delegates, Signal)
  for Handle, Binding in pairs(Delegates.Bindings) do
    if Binding.Signal == Signal then
      return Handle, Binding
    end
  end
  return nil
end

local function CheckPanel(Catalog, Delegates)
  local Controller = MakeController(Catalog)
  local Panel = Controller.LevelBrowserPanel
  Controller:_BindDelegates()
  Match3Harness.Eq(Panel.Ready, true)
  local Handles = #Controller.DelegateHandles
  Controller:_BindDelegates()
  Match3Harness.Eq(#Controller.DelegateHandles, Handles, "\228\184\187\233\161\181\233\157\162\233\135\141\229\164\141\231\187\145\229\174\154\228\184\141\229\162\158\229\138\160\230\181\143\232\167\136\229\167\148\230\137\152")
  Match3Harness.Eq(Panel:Bind(), true)
  Match3Harness.Eq(#Controller.DelegateHandles, Handles, "\229\144\140\228\187\163\230\172\161\230\181\143\232\167\136\231\187\145\229\174\154\229\185\130\231\173\137")
  local TextHandle, TextBinding = FindBinding(Delegates, Controller.WidgetBP.Editable_LevelQuery.OnTextChanged)
  Match3Harness.Eq(type(TextHandle), "number", "\230\150\135\230\156\172\229\143\152\229\140\150\229\191\133\233\161\187\231\187\145\229\174\154")
  local OldTextCallback = TextBinding.Callback
  local EntryHandle, EntryBinding = FindBinding(Delegates, Controller.WidgetBP.UniFallView_Levels.BP_OnEntryInitialized)
  local ClickHandle, ClickBinding = FindBinding(Delegates, Controller.WidgetBP.UniFallView_Levels.BP_OnItemClicked)
  Match3Harness.Eq(type(EntryHandle), "number", "\232\161\140\229\136\157\229\167\139\229\140\150\229\191\133\233\161\187\231\187\145\229\174\154")
  Match3Harness.Eq(type(ClickHandle), "number", "\232\161\140\231\130\185\229\135\187\229\191\133\233\161\187\231\187\145\229\174\154")
  Controller.Mode = 1
  for Handle, Binding in pairs(Delegates.Bindings) do
    if Binding.Signal == Controller.WidgetBP.Button_Case.OnClicked then
      Binding.Callback(Controller, Handle)
    end
  end
  Match3Harness.Eq(Controller.Restarts, nil, "\230\150\176\232\181\132\228\186\167\231\154\132\229\136\135\229\133\179\230\140\137\233\146\174\229\133\136\230\137\147\229\188\128\230\181\143\232\167\136\232\128\140\233\157\158\231\171\139\229\136\187\228\184\162\229\188\131\231\142\176\229\177\128")
  Match3Harness.Eq(Controller.Dialog, "levels")
  Match3Harness.Eq(Controller.Session.paused, true)
  Match3Harness.Eq(Controller.Scene.InputEnabled, false)
  Match3Harness.Eq(Controller.WidgetBP.Confirmation.Visibility, UE.ESlateVisibility.Collapsed)
  Match3Harness.Eq(Controller.WidgetBP.LevelBrowserOverlay.Visibility, UE.ESlateVisibility.Visible)
  Match3Harness.Eq(Controller.WidgetBP.UniFallView_Levels.Count, #Panel.VisibleRows, "\229\136\151\232\161\168\230\149\176\233\135\143\231\173\137\228\186\142\229\133\168\233\131\168\229\140\185\233\133\141\233\161\185")
  Match3Harness.Eq(Controller.WidgetBP.Text_LevelEmpty.Visibility, UE.ESlateVisibility.Collapsed)
  local Before = Match3Util.Encode(Controller.Session.board)
  Controller:_SubmitCommand({
    kind = "item",
    item = "Hammer",
    r = 3,
    c = 3
  })
  Match3Harness.Eq(Match3Util.Encode(Controller.Session.board), Before, "\230\181\143\232\167\136\229\188\185\229\177\130\228\184\141\232\131\189\229\143\145\232\167\132\229\136\153\229\145\189\228\187\164")
  local FirstRow = Panel.VisibleRows[1]
  local Entry = MakeEntry()
  EntryBinding.Callback(Controller, EntryHandle, 0, Entry)
  Match3Harness.Eq(Entry.Child.Text_Index.Text, string.format("%03d", FirstRow.SourceNumber))
  Match3Harness.Eq(Entry.Child.Text_Main.Text:find(FirstRow.RegistrationStatus == "registered" and "\230\173\163\229\188\143\229\128\153\233\128\137" or "\229\174\158\233\170\140\228\189\147\233\170\140", 1, true) ~= nil, true)
  Match3Harness.Eq(Entry.Child.Text_Evidence.Text, FirstRow.Experience and FirstRow.Experience.knownPath and "\230\156\137\233\128\154\229\133\179\232\183\175\229\190\132" or "\230\156\170\231\161\174\232\174\164\229\143\175\233\128\154\229\133\179")
  EntryBinding.Callback(Controller, EntryHandle, #Panel.VisibleRows, MakeEntry())
  Match3Harness.Eq(Controller.Restarts, nil, "\232\182\138\231\149\140\228\184\139\230\160\135\228\184\141\232\131\189\233\128\137\230\139\169\229\133\179\229\141\161")
  local PreviousMode = Controller.Mode
  Match3Harness.Eq(Panel:Select("501"), false)
  Match3Harness.Eq(Controller.Restarts, nil)
  Match3Harness.Eq(Controller.Mode, PreviousMode)
  Match3Harness.Eq(Controller.SelectedLevelId, nil)
  Match3Harness.Eq(Match3Util.Encode(Controller.Session.board), Before)
  OldTextCallback(Controller, TextHandle, "0001")
  Match3Harness.Eq(#Panel.VisibleRows, 1)
  Match3Harness.Eq(Panel.VisibleRows[1].Id, "Campaign001")
  Match3Harness.Eq(Controller.WidgetBP.UniFallView_Levels.Count, 1)
  local ClickEntry = MakeEntry()
  EntryBinding.Callback(Controller, EntryHandle, 0, ClickEntry)
  Match3Harness.Eq(ClickEntry.Child.Text_Index.Text, "001")
  local RowHandle, RowBinding = FindBinding(Delegates, ClickEntry.RowRoot.OnClicked)
  Match3Harness.Eq(type(RowHandle), "number", "\232\161\140\230\157\161\231\155\174Button\229\191\133\233\161\187\231\187\145\229\174\154\231\130\185\229\135\187")
  RowBinding.Callback(Controller, RowHandle)
  Match3Harness.Eq(Controller.Restarts, 1)
  Match3Harness.Eq(Controller.LevelAtRestart, "Campaign001")
  Match3Harness.Eq(Controller.ModeAtRestart, 1)
  Match3Harness.Eq(Panel.VisibleRows, nil)
  OldTextCallback(Controller, TextHandle, "0099")
  Match3Harness.Eq(Panel.VisibleRows, nil, "\233\135\141\229\188\128\229\183\178\230\184\133\231\169\186\229\188\185\229\177\130\239\188\140\230\151\167\230\150\135\230\156\172\229\155\158\232\176\131\228\184\141\232\131\189\229\134\141\230\148\185\229\136\151\232\161\168")
  Match3Harness.Eq(Panel.Browser.Query, "0001", "\230\151\167\230\150\135\230\156\172\229\155\158\232\176\131\228\184\141\232\131\189\230\148\185\230\159\165\232\175\162")
  Controller:_CloseDialog()
  Match3Harness.Eq(Controller.Session.paused, false)
  Match3Harness.Eq(Controller.Scene.InputEnabled, true)
  Match3Harness.Eq(Controller.WidgetBP.LevelBrowserOverlay.Visibility, UE.ESlateVisibility.Collapsed)
  Match3Harness.Eq(Panel:Select("1"), false, "\229\133\179\233\151\173\229\188\185\229\177\130\229\144\142\230\151\167\232\161\140\228\184\141\232\131\189\229\143\145\232\181\183\233\135\141\229\188\128")
  Match3Harness.Eq(Panel:Open(), true)
  Match3Harness.Eq(Panel:Select("1"), true)
  Match3Harness.Eq(Controller.Restarts, 2)
  Match3Harness.Eq(Controller.LevelAtRestart, "Campaign001")
  Controller:_CloseDialog()
  Panel:Open()
  Panel.Browser:SetQuery("zzz-not-a-level")
  Panel:Refresh()
  Match3Harness.Eq(#Panel.VisibleRows, 0)
  Match3Harness.Eq(Controller.WidgetBP.Text_LevelEmpty.Visibility, UE.ESlateVisibility.Visible)
  Match3Harness.Eq(Controller.WidgetBP.UniFallView_Levels.Visibility, UE.ESlateVisibility.Collapsed)
  Panel.Browser:SetQuery("")
  Panel:Refresh()
  Match3Harness.Eq(Controller.WidgetBP.UniFallView_Levels.Visibility, UE.ESlateVisibility.Visible)
  Controller.WidgetBP.Editable_LevelQuery:SetText("Source137")
  local GoHandle, GoBinding = FindBinding(Delegates, Controller.WidgetBP.Button_LevelGo.OnClicked)
  Match3Harness.Eq(type(GoHandle), "number", "\231\155\180\232\190\190\230\140\137\233\146\174\229\191\133\233\161\187\231\187\145\229\174\154")
  GoBinding.Callback(Controller, GoHandle)
  local TargetIndex = Panel.Browser:IndexOfId("Source137")
  Match3Harness.Eq(Controller.WidgetBP.UniFallView_Levels.Navigated, TargetIndex - 1, "\231\155\180\232\190\190\229\143\170\229\174\154\228\189\141\239\188\140\228\184\141\231\155\180\230\142\165\233\135\141\229\188\128")
  Match3Harness.Eq(Panel.VisibleRows[TargetIndex].Id, "Source137", "\229\174\154\228\189\141\228\184\139\230\160\135\229\191\133\233\161\187\230\140\135\229\144\145\231\155\174\230\160\135\232\161\140")
  Match3Harness.Eq(Controller.Restarts, 2)
  ClickBinding.Callback(Controller, ClickHandle, TargetIndex - 1)
  Match3Harness.Eq(Controller.LevelAtRestart, "Source137")
  Match3Harness.Eq(Controller.Restarts, 3)
  local OldNative, OldSession = Controller.Native, Controller.Session
  Controller:_Cleanup()
  Match3Harness.Eq(OldNative.bCancelled, true)
  Match3Harness.Eq(OldSession.cancelled, true)
  Match3Harness.Eq(#Controller.DelegateHandles, 0)
  Match3Harness.Eq(Controller.WidgetBP.LevelBrowserOverlay.Visibility, UE.ESlateVisibility.Collapsed)
  for _, Count in pairs(Delegates.Released) do
    Match3Harness.Eq(Count, 1)
  end
  Controller.bActive = true
  OldTextCallback(Controller, TextHandle, "500")
  Match3Harness.Eq(Panel.Browser.Query, "", "\233\135\141\230\152\190\228\185\159\228\184\141\232\131\189\229\164\141\230\180\187\230\151\167\230\150\135\230\156\172\229\167\148\230\137\152")
  Match3Harness.Eq(Panel:Select("1"), false)
  Controller:_Cleanup()
  local Partial = MakeController(Catalog)
  Partial.WidgetBP.UniFallView_Levels = nil
  Match3Harness.Eq(Partial.LevelBrowserPanel:Bind(), false)
  Match3Harness.Eq(#Partial.DelegateHandles, 0)
  Match3Harness.Eq(Partial.LevelBrowserPanel.Ready, false)
  Match3Harness.Eq(Partial.LevelBrowserPanel:Open(), false)
  Partial:_Cleanup()
  local Fault = MakeController(Catalog)
  Fault.LevelBrowserPanel:Bind()
  Fault.Scene.bRejectPause = true
  Match3Harness.Eq(Fault.LevelBrowserPanel:Open(), false)
  Match3Harness.Eq(Fault.Native.bFaulted, true)
  Match3Harness.Eq(Fault.Session.paused, true)
  Match3Harness.Eq(Fault.WidgetBP.LevelBrowserOverlay.Visibility, UE.ESlateVisibility.Collapsed)
  Match3Harness.Eq(Fault.LevelBrowserPanel:Select("1"), false)
  Fault:_Cleanup()
  local EntryController = MakeController(Catalog)
  EntryController.Session = Match3Session.New(require(Match3ModulePath .. "Data/Match3TechnicalLevel"), Catalog)
  EntryController:_BindDelegates()
  local Card = Match3ObstacleGuide.New():Start(EntryController.Session.board, Match3ConfigLoader.Load())
  Match3Harness.Eq(Card and Card.Key, "Entities/Snow", "\233\187\152\232\174\164\229\133\165\229\143\163\229\133\179\231\161\174\229\174\158\228\188\154\232\167\166\229\143\145\232\135\170\229\138\168\228\187\139\231\187\141")
  local Consulted = 0
  EntryController.Guide = {
    Start = function()
      Consulted = Consulted + 1
      return nil
    end,
    Cancel = function()
    end
  }
  EntryController.bDeferIntroductions = true
  EntryController:_StartIntroductions()
  Match3Harness.Eq(Consulted, 0, "\233\128\137\229\133\179\230\152\190\231\164\186\230\156\159\233\151\180\228\184\141\229\190\151\229\146\168\232\175\162\228\187\139\231\187\141")
  Match3Harness.Eq(EntryController.Dialog, nil, "\233\128\137\229\133\179\230\152\190\231\164\186\230\156\159\233\151\180Dialog\229\191\133\233\161\187\231\149\153\231\187\153\229\188\185\229\177\130")
  Match3Harness.Eq(EntryController.LevelBrowserPanel:Open(), true, "\233\187\152\232\174\164\229\133\179\232\135\170\229\138\168\228\187\139\231\187\141\228\184\141\232\131\189\233\152\187\230\173\162\233\128\137\229\133\179\229\133\165\229\143\163\230\137\147\229\188\128")
  EntryController.Mode = 1
  EntryController:_CloseDialog()
  Match3Harness.Eq(Consulted, 1, "\229\133\179\233\151\173\233\128\137\229\133\179\229\144\142\230\129\162\229\164\141\233\187\152\232\174\164\229\133\179\233\166\150\230\172\161\228\187\139\231\187\141")
  EntryController:_Cleanup()
end

function Match3LevelBrowserTests.Run(Catalog)
  CheckModel()
  local PreviousDelegates, PreviousCursor, PreviousUE, PreviousSave = _SP.DelegateEntry, _SP.SPUtil, UE, Match3FailureArtifact.Save
  local Delegates = {
    Bindings = {},
    Released = {},
    Next = 0
  }
  
  function Delegates:RegisterMulticastCPPDelegate(Signal, Owner, Callback)
    self.Next = self.Next + 1
    self.Bindings[self.Next] = {
      Signal = Signal,
      Owner = Owner,
      Callback = Callback
    }
    return self.Next
  end
  
  function Delegates:RegisterEntryInitializedDelegate(Signal, Owner, Callback)
    return self:RegisterMulticastCPPDelegate(Signal, Owner, Callback)
  end
  
  function Delegates:UnRegisterCppMulticastDelegate(Handle)
    self.Released[Handle] = (self.Released[Handle] or 0) + 1
  end
  
  _SP.DelegateEntry, _SP.SPUtil = Delegates, {
    ShowMouseCursor = function()
    end
  }
  UE = UE or {
    ESlateVisibility = {Visible = "Visible", Collapsed = "Collapsed"}
  }
  UE.FSlateColor = UE.FSlateColor or function()
    local SlateColor = {}
    return SlateColor
  end
  UE.FLinearColor = UE.FLinearColor or function(R, G, B, A)
    local LinearColor = {
      R = R,
      G = G,
      B = B,
      A = A
    }
    return LinearColor
  end
  
  function Match3FailureArtifact.Save(Context)
    return PreviousSave(Context, {
      newId = function()
        return "LevelBrowserTests"
      end,
      write = function()
        return true
      end
    })
  end
  
  local bCompleted, Reason = Match3Failure.Try(CheckPanel, Catalog, Delegates)
  _SP.DelegateEntry, _SP.SPUtil, UE, Match3FailureArtifact.Save = PreviousDelegates, PreviousCursor, PreviousUE, PreviousSave
  if not bCompleted then
    return Match3Failure.Reject(Reason)
  end
end

return Match3Failure.Expose(Match3LevelBrowserTests)
