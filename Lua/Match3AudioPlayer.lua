local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3AudioPlayer = {}

local function RequestAudio(AudioID)
  return _SP.AudioUtil.PlayAudioAt2DSync(AudioID)
end

function Match3AudioPlayer.New(Configuration)
  local AudioPlayer = {
    bEnabled = Configuration.Audio.bEnabled,
    Cues = {},
    Played = {}
  }
  
  function AudioPlayer:Reset()
    self.SessionId, self.BatchId, self.Revision = nil, nil, nil
    self.Cues, self.Played = {}, {}
  end
  
  function AudioPlayer:SetBatch(Packet)
    self:Reset()
    self.SessionId, self.BatchId, self.Revision = Packet.session, Packet.batch, Packet.toRevision
    for _, Marker in ipairs(Packet.markers or {}) do
      if Marker.audioCueId then
        if self.Cues[Marker.audioCueId] then
          return Match3Failure.Reject("\233\159\179\230\149\136\232\174\161\229\136\146\229\173\152\229\156\168\233\135\141\229\164\141audioCueId")
        end
        self.Cues[Marker.audioCueId] = {
          AudioID = Marker.audioId,
          TimeSeconds = Marker.time
        }
      end
    end
  end
  
  function AudioPlayer:Receive(Event)
    if not self.bEnabled or Event.kind ~= "marker" or Event.sampleOnly or Event.session ~= self.SessionId or Event.batch ~= self.BatchId or Event.revision ~= self.Revision then
      return false
    end
    local Cue = self.Cues[Event.audioCueId]
    if not Cue or self.Played[Event.audioCueId] or Event.audioId ~= Cue.AudioID or type(Event.time) ~= "number" or not (math.abs(Event.time - Cue.TimeSeconds) <= 1.0E-6) then
      return false
    end
    self.Played[Event.audioCueId] = true
    if not (_SP and _SP.AudioUtil) or type(_SP.AudioUtil.PlayAudioAt2DSync) ~= "function" then
      return false, "AudioManager\230\142\165\229\143\163\228\184\141\229\143\175\231\148\168\239\188\154_SP.AudioUtil.PlayAudioAt2DSync"
    end
    local bCalled, Reason = Match3Failure.Try(RequestAudio, Cue.AudioID)
    if not bCalled then
      return false, "AudioManager\230\146\173\230\148\190\232\175\183\230\177\130\229\164\177\232\180\165\239\188\140AudioID=" .. Cue.AudioID .. "\239\188\154" .. tostring(Reason)
    end
    return true
  end
  
  return Match3Failure.Expose(AudioPlayer)
end

return Match3Failure.Expose(Match3AudioPlayer)
