local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3AudioPlayer = require(Match3ModulePath .. "Presentation/Match3AudioPlayer")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3NativeAdapter = require(Match3ModulePath .. "Presentation/Match3NativeAdapter")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Json = require("Util/Json/dkjson")
local Match3AudioPlaybackTests = {}

local function MarkerEvent(Packet, Marker)
  local Event = Match3Util.Copy(Marker)
  Event.kind, Event.session, Event.batch, Event.revision = "marker", Packet.session, Packet.batch, Packet.toRevision
  return Event
end

local function AudioMarkersForComparison(Packet)
  local Markers = {}
  for _, Marker in ipairs(Packet.markers) do
    if Marker.audioId then
      if Marker.audioCueId ~= #Markers + 1 or Marker.SoundKey ~= nil then
        return Match3Failure.Reject("\233\159\179\230\149\136\229\144\136\229\185\182\229\144\142cue\229\191\133\233\161\187\232\191\158\231\187\173\228\184\148\228\184\141\230\179\132\230\188\143\229\134\133\233\131\168\229\144\136\229\185\182\233\148\174")
      end
      Markers[#Markers + 1] = {
        audioId = Marker.audioId,
        time = Marker.time,
        sequence = Marker.sequence
      }
    end
  end
  return Markers
end

local function CheckActualMarkerMerging(Session, Before, Trace, Configuration)
  local Original = Match3Util.Encode({
    board = Session.board,
    before = Before,
    trace = Trace,
    config = Configuration
  })
  local UnmergedConfiguration = Match3Util.Copy(Configuration)
  UnmergedConfiguration.Audio.MergeWindowSeconds = 0
  local Unmerged = AudioMarkersForComparison(Match3PresentationPlan.Build(Session.board, Before, Trace, UnmergedConfiguration, "AudioMerge", 1))
  local HitCount, ActivationCount = 0, 0
  for _, Marker in ipairs(Unmerged) do
    if Marker.audioId == 1001 then
      HitCount = HitCount + 1
    elseif Marker.audioId == 1002 then
      ActivationCount = ActivationCount + 1
    else
      return Match3Failure.Reject("\229\144\136\229\185\182\229\164\185\229\133\183\229\143\170\232\131\189\229\140\133\229\144\171\228\184\164\228\184\170\230\152\190\229\188\143\231\187\145\229\174\154\232\191\135\231\168\139")
    end
  end
  if not (HitCount > 1) or 1 ~= ActivationCount then
    return Match3Failure.Reject("\231\156\159\229\174\158\231\130\184\229\188\185\229\145\189\228\187\164\233\161\187\230\143\144\228\190\155\229\164\154\230\172\161hit\228\184\142\228\184\128\230\172\161\231\139\172\231\171\139\230\191\128\230\180\187\239\188\140\228\184\141\232\131\189\231\169\186\233\155\134\229\144\136\233\128\154\232\191\135")
  end
  local MergeConfiguration = Match3Util.Copy(Configuration)
  MergeConfiguration.Audio.MergeWindowSeconds = 1
  local Expected, LastKeptTimes = {}, {}
  for _, Marker in ipairs(Unmerged) do
    local LastKept = LastKeptTimes[Marker.audioId]
    if nil == LastKept or Marker.time >= LastKept + 1 then
      Expected[#Expected + 1] = Match3Util.Copy(Marker)
      LastKeptTimes[Marker.audioId] = Marker.time
    end
  end
  local Merged = AudioMarkersForComparison(Match3PresentationPlan.Build(Session.board, Before, Trace, MergeConfiguration, "AudioMerge", 2))
  if not (#Merged < #Unmerged) or not Match3Util.Equal(Merged, Expected) then
    return Match3Failure.Reject("\231\156\159\229\174\158\229\144\140\231\177\187\230\160\135\232\174\176\229\191\133\233\161\187\230\140\137\230\152\190\231\164\186\230\151\182\233\151\180\229\144\136\229\185\182\239\188\140\229\159\186\230\149\176/\232\191\135\231\168\139/\230\151\182\233\151\180/\233\128\187\232\190\145\229\186\143\229\143\183\229\157\135\233\161\187\229\140\185\233\133\141")
  end
  local SharedIDConfiguration = Match3Util.Copy(MergeConfiguration)
  SharedIDConfiguration.Audio.Bindings["activate.Bomb"].AudioID = 1001
  local SharedExpected = Match3Util.Copy(Expected)
  for _, Marker in ipairs(SharedExpected) do
    Marker.audioId = 1001
  end
  local Shared = AudioMarkersForComparison(Match3PresentationPlan.Build(Session.board, Before, Trace, SharedIDConfiguration, "AudioMerge", 3))
  if not Match3Util.Equal(Shared, SharedExpected) or not (#Shared >= 2) then
    return Match3Failure.Reject("\228\184\141\229\144\140\232\191\135\231\168\139\229\141\179\228\189\191AudioID\231\155\184\229\144\140\228\185\159\228\184\141\232\131\189\228\186\146\231\155\184\229\144\136\229\185\182")
  end
  if Match3Util.Encode({
    board = Session.board,
    before = Before,
    trace = Trace,
    config = Configuration
  }) ~= Original then
    return Match3Failure.Reject("\233\159\179\230\149\136\229\144\136\229\185\182\230\163\128\230\159\165\228\184\141\232\131\189\228\191\174\230\148\185\230\157\131\229\168\129\227\128\129\229\142\134\229\143\178\232\191\135\231\168\139\230\136\150\229\142\159\233\133\141\231\189\174")
  end
end

function Match3AudioPlaybackTests.Run(Catalog)
  local Configuration = Match3ConfigLoader.Load({
    LevelOverrides = {
      Audio = {
        bEnabled = true,
        Bindings = {
          hit = {AudioID = 1001},
          ["activate.Bomb"] = {AudioID = 1002}
        }
      }
    }
  })
  for _, AudioID in ipairs({
    0,
    -1,
    1.5,
    2147483648,
    "1001",
    false
  }) do
    if Match3Failure.Try(Match3ConfigLoader.Load, {
      LevelOverrides = {
        Audio = {
          Bindings = {
            hit = {AudioID = AudioID}
          }
        }
      }
    }) then
      return Match3Failure.Reject("AudioID\229\191\133\233\161\187\228\184\186\233\161\185\231\155\174\230\173\163\230\149\180\230\149\176\239\188\140\230\139\146\231\187\157\239\188\154" .. tostring(AudioID))
    end
  end
  for _, Overrides in ipairs({
    {
      Audio = {MasterVolume = 1}
    },
    {
      Audio = {MaxConcurrent = 8}
    },
    {
      Audio = {
        Bindings = {
          hit = {AudioID = 1, Volume = 1}
        }
      }
    },
    {
      Audio = {
        Bindings = {
          hit = {ResourceId = "OldSound"}
        }
      }
    },
    {
      Resources = {
        OldSound = {
          Type = "Sound",
          Path = "/Game/OldSound.OldSound"
        }
      }
    },
    {
      Audio = {
        Bindings = {
          unknown = {AudioID = 1}
        }
      }
    }
  }) do
    if Match3Failure.Try(Match3ConfigLoader.Load, {LevelOverrides = Overrides}) then
      return Match3Failure.Reject("\231\167\187\233\153\164\231\154\132UE\233\159\179\233\162\145\229\173\151\230\174\181/\230\156\170\231\159\165\232\191\135\231\168\139\229\191\133\233\161\187\230\138\165\233\148\153")
    end
  end
  local PreviousProject = _SP
  local Calls, bThrowAudio = {}, false
  local MockAudioUtil = {}
  
  function MockAudioUtil.PlayAudioAt2DSync(...)
    if 1 ~= select("#", ...) then
      return Match3Failure.Reject("\229\143\170\232\131\189\228\188\160\229\133\165AudioID\239\188\140\228\184\141\228\188\170\233\128\160Volume/Pitch/\228\184\150\231\149\140\229\143\130\230\149\176")
    end
    Calls[#Calls + 1] = select(1, ...)
    if bThrowAudio then
      return Match3Failure.Reject("ExpectedAudioFailure")
    end
    return #Calls
  end
  
  local TestProject = {AudioUtil = MockAudioUtil}
  if PreviousProject then
    setmetatable(TestProject, {__index = PreviousProject})
  end
  _SP = TestProject
  local bPassed, Reason = Match3Failure.TryWithReason(function()
    local Session = Match3Session.New(require(Match3ModulePath .. "Data/Match3BombExplosionDemoLevel"), Catalog)
    local Before = Session:Snapshot()
    local Result = Session:Command({
      kind = "item",
      item = "Hammer",
      r = 3,
      c = 3
    })
    if not Result.ok then
      return Match3Failure.Reject(Result.reason)
    end
    local Authority = Match3Util.Encode(Session.board)
    CheckActualMarkerMerging(Session, Before, Result.trace, Configuration)
    local Widget, Notifications = {}, {}
    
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
    
    function Widget:PrepareResources(Text)
      self.Preparation = Json.decode(Text)
      if self.Preparation.Audio ~= nil then
        return Match3Failure.Reject("\229\142\159\231\148\159\228\184\141\229\190\151\230\142\165\230\148\182\233\159\179\233\162\145\233\133\141\231\189\174")
      end
      for _, Resource in pairs(self.Preparation.Resources) do
        if Resource.Type == "Sound" then
          return Match3Failure.Reject("\228\184\141\229\190\151\230\179\168\229\134\140UE\229\163\176\233\159\179\232\181\132\230\186\144")
        end
      end
      return true
    end
    
    function Widget:ApplySnapshot()
      return true
    end
    
    function Widget:SubmitBatch(Text)
      self.Packet = Json.decode(Text)
      return not self.bReject
    end
    
    function Widget:SetVisualStateContext()
      return true
    end
    
    function Widget:SetInteractionPolicy()
    end
    
    function Widget:SetPlaybackState(bPaused, Speed)
      self.bPaused, self.Speed = bPaused, Speed
    end
    
    function Widget:SeekPlayback(TimeSeconds)
      self.LastSeek = TimeSeconds
      return true
    end
    
    function Widget:CancelSession()
      self.bCancelled = true
    end
    
    function Widget:GetLastError()
      return "ExpectedReject"
    end
    
    local Adapter = Match3NativeAdapter.New(Widget, "AudioTest", Configuration, function(Event)
      Notifications[#Notifications + 1] = Event
    end)
    Adapter:Snapshot(Before)
    if not Adapter:Submit(Session.board, Before, Result.trace) then
      return Match3Failure.Reject("Tests/Match3AudioPlaybackTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if 0 ~= #Calls then
      return Match3Failure.Reject("\230\143\144\228\186\164\232\174\161\229\136\146\228\184\141\232\131\189\230\143\144\229\137\141\230\146\173\230\148\190\233\159\179\230\149\136")
    end
    local Packet, AudioMarkers = Widget.Packet, {}
    for _, Marker in ipairs(Packet.markers) do
      if Marker.audioId then
        if Marker.soundResource or Marker.soundVolume or not (Marker.audioCueId > 0) then
          return Match3Failure.Reject("Tests/Match3AudioPlaybackTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        AudioMarkers[#AudioMarkers + 1] = Marker
      end
    end
    if not (#AudioMarkers > 0) then
      return Match3Failure.Reject("\231\156\159\229\174\158\230\148\187\229\135\187\229\191\133\233\161\187\231\148\159\230\136\144\229\183\178\231\187\145\229\174\154\233\159\179\230\149\136")
    end
    local Event = MarkerEvent(Packet, AudioMarkers[1])
    for _, Field in ipairs({
      "session",
      "batch",
      "revision",
      "audioId",
      "audioCueId",
      "time"
    }) do
      local Stale = Match3Util.Copy(Event)
      Stale[Field] = "session" == Field and "old" or Stale[Field] + 99
      Adapter:Receive(Json.encode(Stale))
    end
    if 0 ~= #Calls then
      return Match3Failure.Reject("\230\151\167\231\137\136\230\156\172/\228\188\170\233\128\160\230\160\135\232\174\176\228\184\141\232\131\189\232\181\183\230\146\173")
    end
    Adapter:Pause(true, 2)
    if not Adapter:Seek(Packet.duration) or 0 ~= #Calls then
      return Match3Failure.Reject("\232\175\138\230\150\173\229\174\154\228\189\141\228\184\141\232\131\189\231\171\139\229\141\179\232\181\183\230\146\173")
    end
    local Sample = Match3Util.Copy(Event)
    Sample.sampleOnly = true
    Adapter:Receive(Json.encode(Sample))
    if 0 ~= #Calls then
      return Match3Failure.Reject("\229\185\130\231\173\137\229\174\154\228\189\141\228\186\139\228\187\182\228\184\141\229\190\151\230\144\186\229\184\166\228\184\128\230\172\161\230\128\167\233\159\179\230\149\136")
    end
    Adapter:Pause(false, 2)
    for _, Marker in ipairs(AudioMarkers) do
      local Callback = Json.encode(MarkerEvent(Packet, Marker))
      Adapter:Receive(Callback)
      Adapter:Receive(Callback)
    end
    if #Calls ~= #AudioMarkers then
      return Match3Failure.Reject("\230\175\143\228\184\170\231\156\159\229\174\158\230\160\135\232\174\176\229\143\170\232\175\183\230\177\130\228\184\128\230\172\161")
    end
    if Calls[1] ~= AudioMarkers[1].audioId or 2 ~= Widget.Speed then
      return Match3Failure.Reject("Tests/Match3AudioPlaybackTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Adapter:Receive(Json.encode({
      kind = "idle",
      session = Packet.session,
      batch = Packet.batch,
      revision = Packet.toRevision
    }))
    Adapter:Receive(Json.encode(Event))
    if #Calls ~= #AudioMarkers then
      return Match3Failure.Reject("idle\228\185\139\229\144\142\230\151\167\230\160\135\232\174\176\228\184\141\232\131\189\233\135\141\230\146\173")
    end
    Adapter:Snapshot(Before)
    if not Adapter:Submit(Session.board, Before, Result.trace) then
      return Match3Failure.Reject("Tests/Match3AudioPlaybackTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local NewEvent = MarkerEvent(Widget.Packet, AudioMarkers[1])
    Adapter:Receive(Json.encode(NewEvent))
    if #Calls ~= #AudioMarkers + 1 then
      return Match3Failure.Reject("\230\150\176\230\137\185\230\172\161\229\143\175\228\187\165\229\164\141\231\148\168\231\155\184\229\144\140cue\232\186\171\228\187\189")
    end
    Adapter:Snapshot(Session.board)
    Adapter:Receive(Json.encode(NewEvent))
    if #Calls ~= #AudioMarkers + 1 then
      return Match3Failure.Reject("\229\191\171\231\133\167\230\129\162\229\164\141\230\184\133\233\153\164\230\151\167\230\137\185\230\172\161")
    end
    Adapter:Snapshot(Before)
    Widget.bReject = true
    if Adapter:Submit(Session.board, Before, Result.trace) then
      return Match3Failure.Reject("Tests/Match3AudioPlaybackTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Adapter:Receive(Json.encode(MarkerEvent(Widget.Packet, AudioMarkers[1])))
    if #Calls ~= #AudioMarkers + 1 then
      return Match3Failure.Reject("\230\139\146\231\187\157\230\137\185\230\172\161\228\184\141\232\131\189\230\146\173\230\148\190")
    end
    Adapter:Cancel()
    Adapter:Receive(Json.encode(NewEvent))
    if not Widget.bCancelled or #Calls ~= #AudioMarkers + 1 then
      return Match3Failure.Reject("Tests/Match3AudioPlaybackTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local Disabled = Match3AudioPlayer.New(Match3ConfigLoader.Load())
    Disabled:SetBatch(Packet)
    if Disabled:Receive(Event) or #Calls ~= #AudioMarkers + 1 then
      return Match3Failure.Reject("\229\133\179\233\151\173\233\159\179\230\149\136\228\184\141\232\176\131\231\148\168\233\161\185\231\155\174\230\156\141\229\138\161")
    end
    local Player = Match3AudioPlayer.New(Configuration)
    Player:SetBatch(Packet)
    for _, InvalidTime in ipairs({
      0 / 0,
      math.huge,
      -math.huge,
      Event.time + 0.001
    }) do
      local InvalidEvent = Match3Util.Copy(Event)
      InvalidEvent.time = InvalidTime
      if Player:Receive(InvalidEvent) then
        return Match3Failure.Reject("\230\151\182\233\151\180\229\174\185\229\183\174\228\184\141\232\131\189\230\142\165\229\143\151\233\157\158\230\156\137\233\153\144\229\128\188\230\136\150\231\156\159\230\173\163\229\129\143\231\167\187\231\154\132\230\160\135\232\174\176")
      end
    end
    bThrowAudio = true
    local bRequested, AudioError = Player:Receive(Event)
    if bRequested or not AudioError:find("ExpectedAudioFailure", 1, true) then
      return Match3Failure.Reject("Tests/Match3AudioPlaybackTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local CountAfterError = #Calls
    if Player:Receive(Event) or #Calls ~= CountAfterError then
      return Match3Failure.Reject("\230\156\141\229\138\161\229\164\177\232\180\165\228\184\141\233\135\141\229\164\141\232\175\183\230\177\130")
    end
    Widget.bReject = false
    local ErrorAdapter = Match3NativeAdapter.New(Widget, "AudioErrorTest", Configuration, function(Notification)
      Notifications[#Notifications + 1] = Notification
    end)
    ErrorAdapter:Snapshot(Before)
    if not ErrorAdapter:Submit(Session.board, Before, Result.trace) then
      return Match3Failure.Reject("Tests/Match3AudioPlaybackTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local ErrorEvent = MarkerEvent(Widget.Packet, AudioMarkers[1])
    local NotificationCount = #Notifications
    ErrorAdapter:Receive(Json.encode(ErrorEvent))
    ErrorAdapter:Receive(Json.encode(ErrorEvent))
    if Notifications[NotificationCount + 1].kind ~= "audioError" then
      return Match3Failure.Reject("Tests/Match3AudioPlaybackTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if not Notifications[NotificationCount + 1].reason:find("ExpectedAudioFailure", 1, true) then
      return Match3Failure.Reject("Tests/Match3AudioPlaybackTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if #Calls ~= CountAfterError + 1 or not ErrorAdapter.bPlaying then
      return Match3Failure.Reject("\230\156\141\229\138\161\229\188\130\229\184\184\229\143\170\232\175\183\230\177\130\228\184\128\230\172\161\228\184\148\228\184\141\229\129\135\232\163\133\230\149\180\230\173\165\229\174\140\230\136\144")
    end
    ErrorAdapter:Receive(Json.encode({
      kind = "idle",
      session = Widget.Packet.session,
      batch = Widget.Packet.batch,
      revision = Widget.Packet.toRevision
    }))
    if ErrorAdapter.bPlaying or Notifications[#Notifications].kind ~= "idle" then
      return Match3Failure.Reject("\230\156\141\229\138\161\229\188\130\229\184\184\229\144\142\230\173\163\229\184\184\230\148\182\230\157\159")
    end
    ErrorAdapter:Cancel()
    Player:SetBatch(Packet)
    _SP = nil
    local bMissingRequested, MissingError = Player:Receive(Event)
    if bMissingRequested or not MissingError:find("AudioManager\230\142\165\229\143\163\228\184\141\229\143\175\231\148\168", 1, true) then
      return Match3Failure.Reject("Tests/Match3AudioPlaybackTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Match3Util.Encode(Session.board) ~= Authority then
      return Match3Failure.Reject("\229\163\176\233\159\179\230\181\129\231\168\139\228\184\141\229\190\151\230\148\185\230\157\131\229\168\129\230\136\150\233\154\143\230\156\186")
    end
  end, debug.traceback)
  _SP = PreviousProject
  if not bPassed then
    return Match3Failure.Reject(Reason)
  end
end

return Match3Failure.Expose(Match3AudioPlaybackTests)
