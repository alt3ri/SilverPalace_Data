local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3NativeAdapter = require(Match3ModulePath .. "Presentation/Match3NativeAdapter")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Json = require("Util/Json/dkjson")
local Match3PlaybackControlTests = {}

function Match3PlaybackControlTests.Run(Catalog)
  local State = {
    time = 0.1,
    duration = 1,
    nextMarkerTime = 0.4
  }
  local Widget = {}
  
  function Widget:GetCapabilities()
    return Json.encode({
      version = 2,
      lifecycle = true,
      pooledUMG = true,
      seek = true,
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
  
  function Widget:SetVisualStateContext(Text)
    self.VisualContext = Json.decode(Text)
    return true
  end
  
  function Widget:ApplySnapshot()
    return true
  end
  
  function Widget:SubmitBatch()
    return true
  end
  
  function Widget:SetInteractionPolicy(Value)
    self.bInteraction = Value
  end
  
  function Widget:SetPlaybackState(bPaused, Speed)
    self.bPaused, self.Speed = bPaused, Speed
  end
  
  function Widget:GetPlaybackState()
    return Json.encode(State)
  end
  
  function Widget:SeekPlayback(TimeSeconds)
    self.LastSeek = TimeSeconds
    return true
  end
  
  function Widget:GetLastError()
    return "MockRejected"
  end
  
  function Widget:CancelSession()
    self.bCancelled = true
  end
  
  local Notifications = {}
  local Adapter = Match3NativeAdapter.New(Widget, "PlaybackTest", Match3ConfigLoader.Load(), function(Event)
    Notifications[#Notifications + 1] = Event
  end)
  if Adapter:Step() then
    return Match3Failure.Reject("\230\178\161\230\156\137\230\137\185\230\172\161\230\151\182\228\184\141\232\131\189\228\188\170\233\128\160\230\136\144\229\138\159\230\173\165\232\191\155")
  end
  local Session = Match3Session.New(require(Match3ModulePath .. "Data/Match3BombExplosionDemoLevel"), Catalog)
  local Before = Session:Snapshot()
  Adapter:Snapshot(Before)
  local Result = Session:Command({
    kind = "item",
    item = "Hammer",
    r = 3,
    c = 3
  })
  if not Result.ok then
    return Match3Failure.Reject("Tests/Match3PlaybackControlTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Authoritative = Match3Util.Encode(Session.board)
  if not Adapter:Submit(Session.board, Before, Result.trace) then
    return Match3Failure.Reject("Tests/Match3PlaybackControlTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Adapter:Pause(true, 2)
  if not (Adapter:Step() and Widget.bPaused) or 2 ~= Widget.Speed or 0.4 ~= Widget.LastSeek then
    return Match3Failure.Reject("Tests/Match3PlaybackControlTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  State.nextMarkerTime, State.time = nil, 0.95
  if not Adapter:Step() or 1 ~= Widget.LastSeek then
    return Match3Failure.Reject("\230\151\160\230\160\135\232\174\176\230\151\182\233\133\141\231\189\174\230\173\165\233\149\191\228\184\141\229\190\151\232\182\138\232\191\135\230\137\185\230\172\161\230\156\171\229\176\190")
  end
  if not Adapter.bPlaying or 1 ~= Adapter.PendingBatchId then
    return Match3Failure.Reject("\229\174\154\228\189\141\230\156\171\229\176\190\228\184\141\231\173\137\228\186\142\229\174\140\230\136\144\239\188\140\228\187\141\233\148\129\229\174\154\232\190\147\229\133\165")
  end
  if Match3Util.Encode(Session.board) ~= Authoritative or Adapter.Revision ~= Session.board.revision then
    return Match3Failure.Reject("Tests/Match3PlaybackControlTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Adapter:Receive(Json.encode({
    kind = "idle",
    session = "OldSession",
    batch = 1,
    revision = Adapter.Revision
  }))
  if not Adapter.bPlaying or 0 ~= #Notifications then
    return Match3Failure.Reject("Tests/Match3PlaybackControlTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Adapter:Receive(Json.encode({
    kind = "idle",
    session = "PlaybackTest",
    batch = 1,
    revision = Adapter.Revision
  }))
  if Adapter.bPlaying or 1 ~= #Notifications then
    return Match3Failure.Reject("Tests/Match3PlaybackControlTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Adapter:Cancel()
  if not Widget.bCancelled or not not Adapter:Step() then
    return Match3Failure.Reject("Tests/Match3PlaybackControlTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Adapter:Receive(Json.encode({
    kind = "cell",
    session = "PlaybackTest",
    r = 0,
    c = 0
  }))
  if 1 ~= #Notifications then
    return Match3Failure.Reject("\229\143\150\230\182\136\229\144\142\232\190\147\229\133\165/\229\174\140\230\136\144\229\155\158\232\176\131\229\157\135\228\184\141\229\190\151\233\135\141\229\188\128\228\188\154\232\175\157")
  end
end

return Match3Failure.Expose(Match3PlaybackControlTests)
