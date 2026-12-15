local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3GravityResolver = require(Match3ModulePath .. "Core/Match3GravityResolver")
local Match3ResolveTrace = require(Match3ModulePath .. "Core/Match3ResolveTrace")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3GravityPresentationPaths = require(Match3ModulePath .. "Presentation/Match3GravityPresentationPaths")
local Match3GravityPresentationTests = {}

local function Resolve(Board, Catalog)
  local Before = Match3Util.Copy(Board)
  Match3ResolveTrace.Begin(Board, {
    kind = "gravity-test"
  })
  Match3GravityResolver.Resolve(Board, Catalog, Match3Harness.Context(Board, Catalog))
  local Trace = Match3ResolveTrace.Finish(Board, true)
  local EncodedTrace = Match3Util.Encode(Trace)
  local Packet = Match3PresentationPlan.Build(Board, Before, Trace, Match3ConfigLoader.Load(), "gravity", 1)
  if Match3Util.Encode(Trace) ~= EncodedTrace then
    return Match3Failure.Reject("\232\183\175\229\190\132\228\188\152\229\140\150\228\184\141\232\131\189\230\177\161\230\159\147\232\174\176\229\189\149/\229\155\158\230\148\190\232\175\138\230\150\173")
  end
  return Packet, Trace
end

function Match3GravityPresentationTests.Run(Catalog)
  local Board = Match3Harness.Board(6, 1, {
    [1] = {
      content = Match3Harness.Animal(1)
    }
  })
  local Packet, Trace = Resolve(Board, Catalog)
  local Positions, Scales = {}, {}
  for _, Track in ipairs(Packet.tracks) do
    if Track.channel == "position" then
      Positions[#Positions + 1] = Track
    end
    if Track.channel == "scale" then
      Scales[#Scales + 1] = Track
    end
  end
  if 1 ~= #Positions or 6 ~= #Positions[1].path then
    return Match3Failure.Reject("\233\128\144\230\160\188\232\167\132\229\136\153\229\191\133\233\161\187\229\142\139\230\136\144\231\156\159\229\174\158\229\133\173\231\130\185\232\191\158\231\187\173\232\183\175\229\190\132")
  end
  if 2 ~= #Scales then
    return Match3Failure.Reject("\229\143\170\229\156\168\231\187\136\231\130\185\230\146\173\230\148\190\228\184\128\231\187\132\229\142\139\231\188\169/\230\129\162\229\164\141\239\188\140\228\184\141\233\128\144\230\160\188\229\155\158\229\188\185")
  end
  local Actions = Match3ConfigLoader.Load().Actions
  local Expected = math.max(Actions.FallMinDurationSeconds, math.min(Actions.FallMaxDurationSeconds, math.sqrt(10 / Actions.FallAccelerationCellsPerSecondSquared)))
  if not (math.abs(Positions[1].duration - Expected) < 1.0E-6) then
    return Match3Failure.Reject("\230\151\182\233\149\191\230\140\137\230\128\187\232\183\157\231\166\187\232\128\140\233\157\158\233\128\144\230\160\188\231\180\175\229\138\160")
  end
  if not (#Trace.Records > #Positions) then
    return Match3Failure.Reject("\230\181\139\232\175\149\229\191\133\233\161\187\229\174\158\233\153\133\231\187\143\232\191\135\229\164\154\230\172\161\232\167\132\229\136\153\231\167\187\229\138\168")
  end
  local PortalBoard = Match3Harness.Board(3, 2, {
    [1] = {
      content = Match3Harness.Animal(2)
    }
  })
  PortalBoard.level.portals = {
    ["2,1"] = {r = 1, c = 2}
  }
  local PortalPacket = Resolve(PortalBoard, Catalog)
  local Hidden, FadeOut, FadeIn
  for _, Track in ipairs(PortalPacket.tracks) do
    if Track.channel == "position" and Track.path[1].point[1] ~= Track.path[#Track.path].point[1] then
      Hidden = Track
    elseif Track.channel == "opacity" and 0 == Track.to then
      FadeOut = Track
    elseif Track.channel == "opacity" and 1 == Track.to then
      FadeIn = Track
    end
  end
  if not (Hidden and FadeOut) or not FadeIn then
    return Match3Failure.Reject("\228\188\160\233\128\129\229\191\133\233\161\187\230\156\137\229\133\165\229\143\163\230\183\161\229\135\186/\233\154\144\232\151\143\228\189\141\231\167\187/\229\135\186\229\143\163\230\183\161\229\133\165")
  end
  if not (Hidden.delay >= FadeOut.delay + FadeOut.duration - 1.0E-6) then
    return Match3Failure.Reject("Tests/Match3GravityPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not (FadeIn.delay >= Hidden.delay + Hidden.duration - 1.0E-6) then
    return Match3Failure.Reject("Tests/Match3GravityPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not (math.abs(Hidden.duration - Actions.PortalHiddenTravelSeconds) < 1.0E-6) then
    return Match3Failure.Reject("Tests/Match3GravityPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local First, Second = Trace.Records[1], Trace.Records[2]
  local Split = Match3GravityPresentationPaths.BuildRecords({
    First,
    {
      Kind = "barrier",
      Details = {},
      Changes = {}
    },
    Second
  })
  if Split[1].Changes[1].After.Row ~= First.Changes[1].After.Row then
    return Match3Failure.Reject("Tests/Match3GravityPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 2 ~= #Split[1].Changes[1].MotionPath or 1 ~= #Split[3].Changes then
    return Match3Failure.Reject("Tests/Match3GravityPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Collected = Match3GravityPresentationPaths.BuildRecords({
    First,
    {
      Kind = "collect",
      Details = {},
      Changes = {}
    },
    Second
  })
  if 2 ~= #Collected[1].Changes[1].MotionPath or 1 ~= #Collected[3].Changes then
    return Match3Failure.Reject("Tests/Match3GravityPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local SpawnBoard = Match3Harness.Board(5, 1)
  SpawnBoard.level.refill = true
  local SpawnPacket = Resolve(SpawnBoard, Catalog)
  local LongSpawn
  for _, Track in ipairs(SpawnPacket.tracks) do
    if Track.channel == "position" and #Track.path > 2 then
      LongSpawn = Track
    end
  end
  if not LongSpawn or not (LongSpawn.path[1].point[2] < 0) then
    return Match3Failure.Reject("\229\135\186\231\148\159\228\187\142\229\174\158\233\153\133\229\133\165\229\143\163\228\184\138\230\150\185\230\142\165\231\187\173\239\188\136\229\144\171\230\160\183\229\188\143\229\129\143\231\167\187\239\188\137\239\188\140\228\184\141\232\131\189\228\187\142\231\187\136\231\130\185\228\184\138\230\150\185\228\188\170\233\128\160")
  end
end

return Match3Failure.Expose(Match3GravityPresentationTests)
