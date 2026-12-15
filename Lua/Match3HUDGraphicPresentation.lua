local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3HUDPresentation = require(Match3ModulePath .. "Presentation/Match3HUDPresentation")
local Match3HUDGraphicPresentation = {}

function Match3HUDGraphicPresentation.ResolveGoalIcon(Definition, Config)
  local Settings = Config.HUDGraphics
  if Definition.color then
    local ValidatedReturnValue = Settings.ColorIcons[tostring(Definition.color)]
    if not ValidatedReturnValue then
      return Match3Failure.Reject("Presentation/Match3HUDGraphicPresentation.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    return ValidatedReturnValue
  end
  local GoalIcon = Settings.EntityIcons[Definition.type] or Settings.KindIcons[Definition.kind]
  if not GoalIcon then
    return Match3Failure.Reject("\231\155\174\230\160\135\231\188\186\229\176\145\229\174\158\228\189\147\230\136\150\231\167\141\231\177\187\229\155\190\230\160\135\239\188\154" .. tostring(Definition.kind))
  end
  return GoalIcon
end

function Match3HUDGraphicPresentation.Sample(Packet, TargetId, Channel, TimeSeconds)
  local Values = {
    textTargets = Packet.imageTargets,
    textTracks = Packet.imageTracks
  }
  return Match3HUDPresentation.Sample(Values, TargetId, Channel, TimeSeconds)
end

local function AddTrack(Packet, TargetId, Channel, TimeSeconds, DurationSeconds, From, To)
  Packet.imageTracks[#Packet.imageTracks + 1] = {
    id = TargetId,
    channel = Channel,
    delay = TimeSeconds,
    duration = DurationSeconds,
    from = Match3Util.Copy(From),
    to = Match3Util.Copy(To)
  }
end

local function AddPulse(Packet, TargetId, TimeSeconds, DurationSeconds, Scale)
  local HalfDuration = DurationSeconds * 0.5
  local Peak = {Scale, Scale}
  AddTrack(Packet, TargetId, "scale", TimeSeconds, HalfDuration, {1, 1}, Peak)
  AddTrack(Packet, TargetId, "scale", TimeSeconds + HalfDuration, HalfDuration, Peak, {1, 1})
end

local function Multiply(Left, Right)
  local Color = {}
  for Index = 1, 4 do
    Color[Index] = Left[Index] * Right[Index]
  end
  return Color
end

function Match3HUDGraphicPresentation.Append(Packet, Board, Config)
  local Settings = Config.HUDGraphics
  local Initial = Packet.initialHUD or {
    Goals = Board.goals
  }
  local Goals = Initial.Goals or Board.goals or {}
  local Stars = 0
  for _, Target in ipairs(Packet.textTargets) do
    if Target.id == "HUD.Stars" then
      Stars = Target.value
    end
  end
  Packet.imageTargets, Packet.imageTracks = {}, {}
  
  local function AddTarget(TargetId, ResourceId, Tint, bVisible)
    local Color = Match3Util.Copy(Tint)
    if not Settings.bEnabled or not bVisible then
      Color[4] = 0
    end
    Packet.imageTargets[#Packet.imageTargets + 1] = {
      id = TargetId,
      resource = ResourceId,
      color = Color,
      scale = {1, 1}
    }
  end
  
  for GoalIndex = 1, 3 do
    local Goal = Goals[GoalIndex]
    local Icon = Goal and Match3HUDGraphicPresentation.ResolveGoalIcon(Goal.definition, Config) or Settings.KindIcons.EntityClear
    local Color = Goal and Goal.progress >= Goal.definition.count and Multiply(Icon.Tint, Settings.GoalCompletedTintMultiplier) or Icon.Tint
    AddTarget("HUD.GoalIcon." .. GoalIndex, Icon.ResourceId, Color, nil ~= Goal)
  end
  for StarIndex = 1, 3 do
    AddTarget("HUD.StarUnlit." .. StarIndex, Settings.StarUnlitResourceId, Settings.StarUnlitTint, true)
    AddTarget("HUD.StarLit." .. StarIndex, Settings.StarLitResourceId, Settings.StarLitTint, StarIndex <= Stars)
  end
  if not Settings.bEnabled then
    return
  end
  for _, Track in ipairs(Packet.textTracks) do
    if Track.channel == "number" and "HUD.Stars" == Track.id then
      for StarIndex = 1, 3 do
        if StarIndex > Track.from and StarIndex <= Track.to or StarIndex <= Track.from and StarIndex > Track.to then
          local TargetId = "HUD.StarLit." .. StarIndex
          local Before = Match3Util.Copy(Settings.StarLitTint)
          local After = Match3Util.Copy(Settings.StarLitTint)
          Before[4] = StarIndex <= Track.from and Before[4] or 0
          After[4] = StarIndex <= Track.to and After[4] or 0
          AddTrack(Packet, TargetId, "color", Track.delay, 0, Before, After)
          if StarIndex <= Track.to then
            AddPulse(Packet, TargetId, Track.delay, Settings.StarPulseDurationSeconds, Settings.StarPulseScale)
          end
        end
      end
    elseif Track.channel == "number" then
      local GoalIndex = tonumber(Track.id:match("^HUD%.Goal%.(%d+)$"))
      local Goal = GoalIndex and Goals[GoalIndex]
      if Goal and Track.from < Goal.definition.count and Track.to >= Goal.definition.count then
        local TargetId = "HUD.GoalIcon." .. GoalIndex
        local Icon = Match3HUDGraphicPresentation.ResolveGoalIcon(Goal.definition, Config)
        AddTrack(Packet, TargetId, "color", Track.delay, 0, Icon.Tint, Multiply(Icon.Tint, Settings.GoalCompletedTintMultiplier))
        AddPulse(Packet, TargetId, Track.delay, Settings.GoalPulseDurationSeconds, Settings.GoalPulseScale)
      end
    end
  end
  local ResultDelay = Board.status ~= "playing" and Config.HUD.ResultDelaySeconds or 0
  local Horizon = math.max(0, Packet.duration - ResultDelay)
  for _, Track in ipairs(Packet.imageTracks) do
    Horizon = math.max(Horizon, Track.delay + Track.duration)
  end
  if #Packet.imageTracks > 0 then
    Packet.duration = Horizon + ResultDelay
  end
end

return Match3Failure.Expose(Match3HUDGraphicPresentation)
