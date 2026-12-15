local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3HUDPresentation = {}

local function CountStars(Score, Thresholds)
  local Stars = 0
  for _, Threshold in ipairs(Thresholds or {}) do
    if Threshold <= Score then
      Stars = Stars + 1
    end
  end
  return Stars
end

local function Lerp(From, To, Alpha)
  if type(From) == "number" then
    return From + (To - From) * Alpha
  end
  local Result = {}
  for Index, Value in ipairs(From) do
    Result[Index] = Value + (To[Index] - Value) * Alpha
  end
  return Result
end

function Match3HUDPresentation.Sample(Packet, TargetId, Channel, TimeSeconds)
  local Value
  for _, Target in ipairs(Packet.textTargets) do
    if Target.id == TargetId then
      Value = Match3Util.Copy(Target["number" == Channel and "value" or Channel])
    end
  end
  if nil == Value then
    return Match3Failure.Reject("\231\188\186\229\176\145\230\150\135\230\156\172\232\161\168\231\142\176\231\155\174\230\160\135\239\188\154" .. TargetId)
  end
  for _, Track in ipairs(Packet.textTracks) do
    if Track.id == TargetId and Track.channel == Channel and TimeSeconds >= Track.delay then
      local Alpha = 0 == Track.duration and 1 or math.min(1, (TimeSeconds - Track.delay) / Track.duration)
      Value = Lerp(Track.from, Track.to, Alpha)
    end
  end
  return Value
end

local function Interrupt(Packet, TargetId, Channel, TimeSeconds)
  local Current = Match3HUDPresentation.Sample(Packet, TargetId, Channel, TimeSeconds)
  local Retained = {}
  for _, Track in ipairs(Packet.textTracks) do
    if Track.id ~= TargetId or Track.channel ~= Channel or TimeSeconds > Track.delay then
      if Track.id == TargetId and Track.channel == Channel and TimeSeconds < Track.delay + Track.duration then
        Track.duration = TimeSeconds - Track.delay
        Track.to = Match3Util.Copy(Current)
      end
      Retained[#Retained + 1] = Track
    end
  end
  Packet.textTracks = Retained
  return Current
end

local function AddTrack(Packet, TargetId, Channel, TimeSeconds, DurationSeconds, From, To)
  Packet.textTracks[#Packet.textTracks + 1] = {
    id = TargetId,
    channel = Channel,
    delay = TimeSeconds,
    duration = DurationSeconds,
    from = Match3Util.Copy(From),
    to = Match3Util.Copy(To)
  }
end

function Match3HUDPresentation.Append(Packet, Board, Config)
  local Settings = Config.HUD
  local Initial = Packet.initialHUD or {
    Score = Board.score,
    Moves = Board.moves
  }
  
  local function MovesColor(Moves)
    return Moves <= Settings.LowMovesThreshold and Settings.LowMovesTint or Settings.TextTint
  end
  
  Packet.textTargets = {
    {
      id = "HUD.Score",
      value = Initial.Score,
      prefix = Settings.ScoreTextPrefix,
      suffix = "",
      scale = {1, 1},
      color = Match3Util.Copy(Settings.TextTint)
    },
    {
      id = "HUD.Moves",
      value = Initial.Moves,
      prefix = Settings.MovesTextPrefix,
      suffix = "",
      scale = {1, 1},
      color = Match3Util.Copy(MovesColor(Initial.Moves))
    },
    {
      id = "HUD.Stars",
      value = CountStars(Initial.Score, Board.level.stars),
      prefix = Settings.StarsTextPrefix,
      suffix = "/3",
      scale = {1, 1},
      color = Match3Util.Copy(Settings.TextTint)
    }
  }
  Packet.textTracks = {}
  for _, Binding in ipairs(Config.Inventory.ItemBindings) do
    Packet.textTargets[#Packet.textTargets + 1] = {
      id = "HUD.Item." .. Binding.ItemId,
      value = (Initial.Items or Board.items or {})[Binding.ItemId] or 0,
      prefix = Binding.Label .. " ",
      suffix = "",
      scale = {1, 1},
      color = Match3Util.Copy(Settings.TextTint)
    }
  end
  local InitialGoals = Initial.Goals or Board.goals or {}
  for GoalIndex, Goal in ipairs(InitialGoals) do
    local Definition = Goal.definition
    local Description = Definition.type or Definition.kind
    if Definition.color then
      Description = Description .. "[" .. Definition.color .. "]"
    end
    Packet.textTargets[#Packet.textTargets + 1] = {
      id = "HUD.Goal." .. GoalIndex,
      value = math.min(Goal.progress, Definition.count),
      prefix = Description .. " ",
      suffix = "/" .. Definition.count,
      scale = {1, 1},
      color = Match3Util.Copy(Settings.TextTint)
    }
  end
  local PreviousScore, PreviousMoves = Initial.Score, Initial.Moves
  for _, Marker in ipairs(Packet.markers) do
    if Marker.inventoryProgress then
      local Progress = Marker.inventoryProgress
      local TargetId = "HUD.Item." .. Progress.item
      local Current = Interrupt(Packet, TargetId, "number", Marker.time)
      AddTrack(Packet, TargetId, "number", Marker.time, 0, Current, Current + Progress.delta)
    end
    local Progress = Marker.goalProgress
    if Progress then
      local TargetId = "HUD.Goal." .. Progress.index
      local Current = Interrupt(Packet, TargetId, "number", Marker.time)
      local Limit = InitialGoals[Progress.index].definition.count
      AddTrack(Packet, TargetId, "number", Marker.time, 0, Current, math.min(Limit, Current + Progress.delta))
    end
    local Display = Marker.hud
    if Display then
      local TimeSeconds = Marker.time
      if Display.Score ~= PreviousScore then
        local Current = Interrupt(Packet, "HUD.Score", "number", TimeSeconds)
        AddTrack(Packet, "HUD.Score", "number", TimeSeconds, Settings.ScoreCountDurationSeconds, Current, Display.Score)
        PreviousScore = Display.Score
      end
      if Display.Moves ~= PreviousMoves then
        AddTrack(Packet, "HUD.Moves", "number", TimeSeconds, 0, PreviousMoves, Display.Moves)
        AddTrack(Packet, "HUD.Moves", "color", TimeSeconds, 0, MovesColor(PreviousMoves), MovesColor(Display.Moves))
        PreviousMoves = Display.Moves
      end
    end
  end
  local StarEvents = {}
  for _, Track in ipairs(Packet.textTracks) do
    if Track.id == "HUD.Score" and "number" == Track.channel then
      for Index, Threshold in ipairs(Board.level.stars or {}) do
        local bUp = Threshold > Track.from and Threshold <= Track.to
        local bDown = Threshold <= Track.from and Threshold > Track.to
        if bUp or bDown then
          StarEvents[#StarEvents + 1] = {
            Time = Track.delay + Track.duration * (Threshold - Track.from) / (Track.to - Track.from),
            Stars = bUp and Index or Index - 1
          }
        end
      end
    end
  end
  table.sort(StarEvents, function(Left, Right)
    return Left.Time == Right.Time and Left.Stars < Right.Stars or Left.Time < Right.Time
  end)
  local PreviousStars = CountStars(Initial.Score, Board.level.stars)
  for _, Event in ipairs(StarEvents) do
    AddTrack(Packet, "HUD.Stars", "number", Event.Time, 0, PreviousStars, Event.Stars)
    local CurrentScale = Interrupt(Packet, "HUD.Stars", "scale", Event.Time)
    local HalfDuration = Settings.StarFeedbackDurationSeconds * 0.5
    local Peak = {
      Settings.StarFeedbackScale,
      Settings.StarFeedbackScale
    }
    AddTrack(Packet, "HUD.Stars", "scale", Event.Time, HalfDuration, CurrentScale, Peak)
    AddTrack(Packet, "HUD.Stars", "scale", Event.Time + HalfDuration, HalfDuration, Peak, {1, 1})
    PreviousStars = Event.Stars
  end
  if 0 == #Packet.markers and 0 == Packet.duration then
    return
  end
  local ResultDelay = Board.status ~= "playing" and Settings.ResultDelaySeconds or 0
  local Horizon = math.max(0, Packet.duration - ResultDelay)
  for _, Track in ipairs(Packet.textTracks) do
    Horizon = math.max(Horizon, Track.delay + Track.duration)
  end
  Packet.duration = Horizon + ResultDelay
end

return Match3Failure.Expose(Match3HUDPresentation)
