local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3ObstacleGuide = require(Match3ModulePath .. "Session/Match3ObstacleGuide")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3NativeAdapter = require(Match3ModulePath .. "Presentation/Match3NativeAdapter")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Json = require("Util/Json/dkjson")
local Match3ObstacleGuideTests = {}

local function LoadController()
  local ControllerPath = Match3ModulePath .. "Controller/c_UMG_Match3GameTest_Main"
  local PreviousProject, PreviousController = _SP, package.loaded[ControllerPath]
  if not _SP or not _SP.MakeClass then
    local OfflineProject = {
      Logger = PreviousProject and PreviousProject.Logger
    }
    
    function OfflineProject.MakeClass()
      local ControllerDefinition = {}
      return ControllerDefinition
    end
    
    _SP = OfflineProject
  end
  local bLoaded, Definition = Match3Failure.Try(require, ControllerPath)
  _SP, package.loaded[ControllerPath] = PreviousProject, PreviousController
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
      screenEffects = true,
      anchorEffectsVersion = 1
    })
  end
  
  function Widget:PrepareResources()
    return true
  end
  
  function Widget:ApplySnapshot()
    self.Snapshots = (self.Snapshots or 0) + 1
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
    return "GuideTestRejected"
  end
  
  function Widget:CancelSession()
    self.bCancelled = true
  end
  
  return Match3Failure.Expose(Widget)
end

function Match3ObstacleGuideTests.Run(Catalog)
  local Config = Match3ConfigLoader.Load()
  local Session = Match3Session.New(Match3LevelRepository.Load("BasicObstaclesDemo"), Catalog)
  local Before = Match3Util.Encode(Session.board)
  local Guide = Match3ObstacleGuide.New()
  local First = Guide:Start(Session.board, Config)
  if not First then
    return Match3Failure.Reject("Tests/Match3ObstacleGuideTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if First.Key == "Entities/Animal" or not (#Guide.Cards > 1) then
    return Match3Failure.Reject("Tests/Match3ObstacleGuideTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Ordered = {}
  for Index, Card in ipairs(Guide.Cards) do
    Ordered[Index] = Card.Key
    if not Card.Definition.bAutoIntroduce or not not Guide.Seen[Card.Key] then
      return Match3Failure.Reject("Tests/Match3ObstacleGuideTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if 1 ~= Index and not (Ordered[Index - 1] < Card.Key) then
      return Match3Failure.Reject("\228\187\139\231\187\141\229\191\133\233\161\187\230\140\137\231\168\179\229\174\154\233\148\174\230\142\146\229\186\143\228\184\148\229\142\187\233\135\141")
    end
  end
  Guide:Advance()
  if not Guide.Seen[First.Key] or not Guide:Current() then
    return Match3Failure.Reject("Tests/Match3ObstacleGuideTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Unread = Guide:Current().Key
  Guide:Cancel()
  if Guide.Seen[Unread] then
    return Match3Failure.Reject("\230\149\133\233\154\156/\233\135\141\229\188\128\229\143\150\230\182\136\228\184\141\228\188\170\232\163\133\229\183\178\232\175\187")
  end
  Guide:Start(Session.board, Config)
  Guide:Dismiss()
  if Guide:Start(Session.board, Config) then
    return Match3Failure.Reject("\230\152\190\229\188\143\232\183\179\232\191\135\231\154\132\229\144\140\230\137\185\232\138\130\231\130\185\228\184\141\232\131\189\230\175\143\230\157\161\229\145\189\228\187\164\233\135\141\230\150\176\229\188\185\229\135\186")
  end
  local Disabled = Match3ConfigLoader.Load({
    LevelOverrides = {
      HUD = {ObstacleIntroSeconds = 0}
    }
  })
  local Fresh = Match3ObstacleGuide.New()
  if Fresh:Start(Session.board, Disabled) or next(Fresh.Seen) ~= nil then
    return Match3Failure.Reject("Tests/Match3ObstacleGuideTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Fresh:OpenHelp(Disabled) or not (#Fresh.Cards > #Ordered) then
    return Match3Failure.Reject("0\231\167\146\228\184\141\232\131\189\229\133\179\233\151\173\229\174\140\230\149\180\229\184\174\229\138\169\231\155\174\229\189\149")
  end
  local Last = Fresh:Navigate(-1)
  if Last.Key ~= Fresh.Cards[#Fresh.Cards].Key then
    return Match3Failure.Reject("Tests/Match3ObstacleGuideTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Fresh:Navigate(1).Key ~= Fresh.Cards[1].Key then
    return Match3Failure.Reject("Tests/Match3ObstacleGuideTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Fresh:Dismiss()
  if Fresh:Current() then
    return Match3Failure.Reject("Tests/Match3ObstacleGuideTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3ObstacleGuide.New():Start(Session.board, Match3ConfigLoader.Load({
    LevelOverrides = {
      Guide = {bEnabled = false}
    }
  })) then
    return Match3Failure.Reject("Tests/Match3ObstacleGuideTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Present = Match3ObstacleGuide.FindPresent(Match3Session.New(Match3LevelRepository.Load("ProductionTopologyDemo"), Catalog).board)
  for _, Kind in ipairs({
    "Rope",
    "Portal",
    "Producer",
    "Collector",
    "SpawnLimit",
    "ThrowRestriction"
  }) do
    if not Present["Mechanisms/" .. Kind] then
      return Match3Failure.Reject("\231\156\159\229\174\158\230\139\147\230\137\145\233\129\151\230\188\143\232\175\180\230\152\142\239\188\154" .. Kind)
    end
  end
  if Present["Entities/Pod"] then
    return Match3Failure.Reject("\231\148\159\228\186\167\233\152\159\229\136\151\229\176\154\230\156\170\229\135\186\231\148\159\231\154\132\232\177\134\232\141\154\228\184\141\232\131\189\230\143\144\229\137\141\229\189\147\228\189\156\231\155\152\233\157\162\229\174\158\228\189\147")
  end
  local Snails = Match3ObstacleGuide.FindPresent(Match3Session.New(Match3LevelRepository.Load("SnailProductionDemo"), Catalog).board)
  if not (Snails["Entities/SnailPath"] and Snails["Entities/CustomProducer"]) or not Snails["Mechanisms/SnailPath"] then
    return Match3Failure.Reject("Tests/Match3ObstacleGuideTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Edges = Match3ObstacleGuide.FindPresent(Match3Session.New(Match3LevelRepository.Load("IcicleDemo"), Catalog).board)
  if not Edges["Entities/Icicle"] then
    return Match3Failure.Reject("\232\190\185\231\188\152\233\154\156\231\162\141\228\184\141\229\156\168cells\233\135\140\239\188\140\228\185\159\229\191\133\233\161\187\232\162\171\229\143\145\231\142\176")
  end
  local SeaFlags = Match3ObstacleGuide.FindPresent(Match3Session.New(Match3LevelRepository.Load("SeaFlagDemo"), Catalog).board)
  if not SeaFlags["Mechanisms/SeaFlag"] then
    return Match3Failure.Reject("\229\136\157\229\167\139\229\140\150\230\160\135\232\174\176\229\191\133\233\161\187\228\187\142\230\173\163\229\188\143initializers\229\163\176\230\152\142\232\175\134\229\136\171\239\188\140\228\184\141\232\131\189\230\159\165\232\175\162\228\184\141\229\173\152\229\156\168\231\154\132\229\173\151\230\174\181")
  end
  for _, Entry in ipairs(Match3LevelRepository.List()) do
    if Entry.Module then
      local Board = Match3Session.New(Match3LevelRepository.Load(Entry.Id), Catalog).board
      for FeatureKey in pairs(Match3ObstacleGuide.FindPresent(Board)) do
        if not Config.Guide.Entries[FeatureKey] then
          return Match3Failure.Reject(Entry.Id .. "\231\188\186\229\176\145\229\184\174\229\138\169\239\188\154" .. FeatureKey)
        end
      end
    end
  end
  local bValid, Failure = Match3Failure.Try(Match3ConfigLoader.Load, {
    LevelOverrides = {
      Guide = {
        Entries = {
          ["Entities/Typo"] = {
            Title = "\229\157\143ID",
            Description = "\229\186\148\232\162\171\230\139\146\231\187\157",
            bAutoIntroduce = true
          }
        }
      }
    }
  })
  if bValid or not tostring(Failure):find("\230\156\170\231\159\165\229\138\159\232\131\189\229\188\149\231\148\168", 1, true) then
    return Match3Failure.Reject("Tests/Match3ObstacleGuideTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  bValid, Failure = Match3Failure.Try(Match3ConfigLoader.Load, {
    LevelOverrides = {
      Guide = {
        Entries = {
          ["Entities/Snow"] = {Description = " "}
        }
      }
    }
  })
  if bValid or not tostring(Failure):find("Description", 1, true) then
    return Match3Failure.Reject("Tests/Match3ObstacleGuideTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Widget = MakeWidget()
  local Events = {}
  local Adapter = Match3NativeAdapter.New(Widget, "GuideTest", Config, function(Event)
    Events[#Events + 1] = Event
  end)
  Adapter:Snapshot(Session.board)
  if not Adapter:TimedFeedback(Session.board, 4) then
    return Match3Failure.Reject("Tests/Match3ObstacleGuideTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Packet = Widget.Packets[#Widget.Packets]
  if true ~= Packet.feedback or 4 ~= Packet.duration or Packet.fromRevision ~= Packet.toRevision or 0 ~= #Packet.tracks or 0 ~= #Packet.effects then
    return Match3Failure.Reject("Tests/Match3ObstacleGuideTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Adapter.bPlaying or Widget.bInputEnabled or not not Adapter:TimedFeedback(Session.board, 4) then
    return Match3Failure.Reject("Tests/Match3ObstacleGuideTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Adapter:Pause(true, 2)
  if not Widget.bPaused or 2 ~= Widget.Speed then
    return Match3Failure.Reject("Tests/Match3ObstacleGuideTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Adapter:Receive(Json.encode({
    kind = "idle",
    session = "GuideTest",
    batch = 999,
    revision = Session.board.revision
  }))
  if not Adapter.bPlaying or 0 ~= #Events then
    return Match3Failure.Reject("Tests/Match3ObstacleGuideTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Adapter:Receive(Json.encode({
    kind = "idle",
    session = "GuideTest",
    batch = 1,
    revision = Session.board.revision
  }))
  if Adapter.bPlaying or 1 ~= #Events then
    return Match3Failure.Reject("Tests/Match3ObstacleGuideTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Widget.bReject = true
  if Adapter:TimedFeedback(Session.board, 4) or not not Adapter.bPlaying then
    return Match3Failure.Reject("Tests/Match3ObstacleGuideTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Widget.bReject = false
  if Adapter:TimedFeedback(Session.board, 0 / 0) then
    return Match3Failure.Reject("Tests/Match3ObstacleGuideTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Session.board) ~= Before then
    return Match3Failure.Reject("\229\184\174\229\138\169/\228\187\139\231\187\141\228\184\141\232\131\189\230\148\185\229\143\152\228\187\187\228\189\149\230\157\131\229\168\129\229\173\151\230\174\181\227\128\129\233\154\143\230\156\186\230\136\150\229\155\158\230\148\190")
  end
  local ControllerDefinition = LoadController()
  local Controller = setmetatable({
    Session = Session,
    Configuration = Config,
    Native = Adapter,
    Scene = Widget,
    Guide = Match3ObstacleGuide.New(),
    Mode = 1,
    PlaybackSpeed = 2,
    bPlaybackPaused = true
  }, {__index = ControllerDefinition})
  
  function Controller:_Visible(Name, bShown)
    self.Visibility = self.Visibility or {}
    self.Visibility[Name] = bShown
  end
  
  function Controller:_Text(Name, Text)
    self.Texts = self.Texts or {}
    self.Texts[Name] = Text
  end
  
  function Controller:_RefreshHUD()
    self.HUDRefreshes = (self.HUDRefreshes or 0) + 1
  end
  
  function Controller:_Log(Message)
    self.LastLog = Message
  end
  
  Controller:_StartIntroductions()
  if not (Controller.Dialog == "introduction" and Adapter.bPlaying) or not not Widget.bPaused then
    return Match3Failure.Reject("Tests/Match3ObstacleGuideTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Shown = 0
  while Controller.Dialog == "introduction" do
    Adapter.bPlaying = false
    Controller:_NativeEvent({kind = "idle"})
    Shown = Shown + 1
    if not (Shown < 50) then
      return Match3Failure.Reject("Tests/Match3ObstacleGuideTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  if not (Shown == #Ordered and not Controller.Visibility.GuideOverlay and Widget.bPaused) or not Controller.bPlaybackPaused then
    return Match3Failure.Reject("Tests/Match3ObstacleGuideTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Controller.Dialog or not not Controller.Guide:Current() then
    return Match3Failure.Reject("Tests/Match3ObstacleGuideTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for RepeatIndex = 1, 100 do
    Controller.bPlaybackPaused = 0 == RepeatIndex % 2
    Adapter:Pause(Controller.bPlaybackPaused, 2)
    if not Adapter:TimedFeedback(Session.board, 1) then
      return Match3Failure.Reject("Tests/Match3ObstacleGuideTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local Pending = Adapter.PendingBatchId
    Controller:_OpenGuideHelp()
    if not (Controller.Dialog == "guide" and Widget.bPaused) or Adapter.PendingBatchId ~= Pending then
      return Match3Failure.Reject("Tests/Match3ObstacleGuideTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Controller.Guide:Navigate(1)
    Controller:_RefreshGuideCard()
    Controller:_CloseGuide(true)
    if not Adapter.bPlaying or Adapter.PendingBatchId ~= Pending or Widget.bPaused ~= Controller.bPlaybackPaused then
      return Match3Failure.Reject("Tests/Match3ObstacleGuideTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Adapter:Snapshot(Session.board)
  end
  Controller.Guide = Match3ObstacleGuide.New()
  Controller:_StartIntroductions()
  Controller:_CloseGuide(true)
  if Adapter.bPlaying or not not Controller.Dialog then
    return Match3Failure.Reject("Tests/Match3ObstacleGuideTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Session.board) ~= Before then
    return Match3Failure.Reject("Tests/Match3ObstacleGuideTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Adapter:Cancel()
  if Adapter:TimedFeedback(Session.board, 4) then
    return Match3Failure.Reject("Tests/Match3ObstacleGuideTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3Failure.Expose(Match3ObstacleGuideTests)
