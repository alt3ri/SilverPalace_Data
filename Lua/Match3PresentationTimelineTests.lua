local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3PresentationTimelineTests = {}

local function CheckTriggeredSpecialCausality(Catalog)
  local Cells = {}
  for Index = 1, 25 do
    Cells[Index] = {
      content = Match3Harness.Animal(Index % 6 + 1)
    }
  end
  Cells[13].content.special = "Bomb"
  Cells[14].content.special = "LineV"
  local Before = Match3Harness.Board(5, 5, Cells)
  local Final, Result = Match3CommandExecutor.Execute(Before, {
    kind = "item",
    item = "Hammer",
    r = 3,
    c = 3
  }, Catalog)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  local AttacksById = {}
  local SpecialAttacks = {}
  for _, Record in ipairs(Result.trace.Records) do
    if Record.Kind == "attack" then
      AttacksById[Record.Details.AttackId] = Record.Details
      if "special" == Record.Details.BindingKind then
        local Details = Record.Details
        if not (Details.EntityId and Details.Origin) or not AttacksById[Details.ParentAttackId] then
          return Match3Failure.Reject("Tests/Match3PresentationTimelineTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        if not (Details.ParentAttackId < Details.AttackId) then
          return Match3Failure.Reject("Tests/Match3PresentationTimelineTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        SpecialAttacks[Details.BindingId] = Details
      end
    end
  end
  if not SpecialAttacks.Bomb or not SpecialAttacks.LineV then
    return Match3Failure.Reject("Tests/Match3PresentationTimelineTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if SpecialAttacks.LineV.ParentAttackId ~= SpecialAttacks.Bomb.AttackId then
    return Match3Failure.Reject("Tests/Match3PresentationTimelineTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Config = Match3ConfigLoader.Load()
  local BoardEncoding = Match3Util.Encode(Final)
  local Plan = Match3PresentationPlan.Build(Final, Before, Result.trace, Config, "chain", 1)
  local BombEffects = {}
  local ColumnEffect
  for _, Effect in ipairs(Plan.effects) do
    if Effect.effectId == "BombExplosion" then
      BombEffects[#BombEffects + 1] = Effect
    elseif Effect.effectId == "ColumnClear" then
      ColumnEffect = Effect
    end
  end
  if 2 ~= #BombEffects or not ColumnEffect then
    return Match3Failure.Reject("Tests/Match3PresentationTimelineTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not (BombEffects[2].delay >= BombEffects[1].delay + BombEffects[1].duration * BombEffects[1].impact) then
    return Match3Failure.Reject("Tests/Match3PresentationTimelineTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not (ColumnEffect.delay >= BombEffects[2].delay + BombEffects[2].duration * BombEffects[2].impact) then
    return Match3Failure.Reject("Tests/Match3PresentationTimelineTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local AudioConfig = Match3Util.Copy(Config)
  AudioConfig.Audio.bEnabled = true
  AudioConfig.Audio.Bindings.hit = {AudioID = 1001}
  local AudioPlan = Match3PresentationPlan.Build(Final, Before, Result.trace, AudioConfig, "chain-audio", 1)
  for _, Marker in ipairs(AudioPlan.markers) do
    if Marker.audioId and not (Marker.time >= Config.Effects.BombExplosion.DurationSeconds * Config.Effects.BombExplosion.ImpactNormalizedTime) then
      return Match3Failure.Reject("Tests/Match3PresentationTimelineTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  for _, bDisableEffects in ipairs({false, true}) do
    local MinimalConfig = Match3Util.Copy(Config)
    if bDisableEffects then
      for _, Effect in pairs(MinimalConfig.Effects) do
        Effect.bEnabled = false
      end
    else
      MinimalConfig.DecorationDensity = 0
    end
    local MinimalPlan = Match3PresentationPlan.Build(Final, Before, Result.trace, MinimalConfig, "chain-basic", 1)
    if 0 ~= #MinimalPlan.effects or not (#MinimalPlan.tracks > 0) then
      return Match3Failure.Reject("Tests/Match3PresentationTimelineTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local SourceNode, TargetNode
    for _, Node in ipairs(MinimalPlan.nodes) do
      if Node.entityId == Before.cells[14].content.id then
        SourceNode = Node
      elseif Node.entityId == Before.cells[4].content.id then
        TargetNode = Node
      end
    end
    if not SourceNode or not TargetNode then
      return Match3Failure.Reject("Tests/Match3PresentationTimelineTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local bFoundTargetExit = false
    for _, Track in ipairs(MinimalPlan.tracks) do
      if Track.id == TargetNode.id and Track.channel == "opacity" and 0 == Track.to then
        if not (Track.delay >= SourceNode.death) then
          return Match3Failure.Reject("\232\163\133\233\165\176\229\133\179\233\151\173\229\144\142\239\188\140\231\171\150\231\186\191\232\191\156\231\171\175\228\187\141\233\161\187\231\173\137\229\190\133\232\162\171\229\135\187\228\184\173\231\171\150\231\186\191\231\154\132\233\128\128\229\135\186")
        end
        bFoundTargetExit = true
      end
    end
    if not bFoundTargetExit then
      return Match3Failure.Reject("Tests/Match3PresentationTimelineTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3Harness.Eq(Match3Util.Encode(Final), BoardEncoding)
  end
end

function Match3PresentationTimelineTests.Run(Catalog)
  CheckTriggeredSpecialCausality(Catalog)
  local Cells = {}
  for Index = 1, 25 do
    Cells[Index] = {
      content = Match3Harness.Animal(Index % 6 + 1)
    }
  end
  Cells[13].content.special = "Bomb"
  local Board = Match3Harness.Board(5, 5, Cells)
  local Final, Result = Match3CommandExecutor.Execute(Board, {
    kind = "item",
    item = "Hammer",
    r = 3,
    c = 3
  }, Catalog)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  local Config = Match3ConfigLoader.Load()
  local Plan = Match3PresentationPlan.Build(Final, Board, Result.trace, Config, "test", 1)
  if not (2 == Plan.version and #Plan.tracks > 0) or not (Plan.duration > 0) then
    return Match3Failure.Reject("Tests/Match3PresentationTimelineTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Bomb
  for _, Effect in ipairs(Plan.effects) do
    if Effect.effectId == "BombExplosion" and 3 == Effect.size[1] then
      Bomb = Effect
    end
  end
  if not Bomb or 3 ~= Bomb.size[2] or Bomb.duration ~= 0.45 then
    return Match3Failure.Reject("\231\130\184\229\188\185\231\156\159\229\174\1583x3/\233\133\141\231\189\174\230\151\182\233\149\191\229\191\133\233\161\187\228\188\160\229\136\176\229\142\159\231\148\159")
  end
  local Exits = 0
  for _, Node in ipairs(Plan.nodes) do
    if Node.death < 100000 then
      Exits = Exits + 1
      if not (Node.death > Node.birth) then
        return Match3Failure.Reject("Tests/Match3PresentationTimelineTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  if not (Exits >= 9) then
    return Match3Failure.Reject("\233\128\128\229\135\186\229\174\158\228\190\139\229\191\133\233\161\187\228\191\157\231\149\153\229\136\176\230\182\136\233\153\164\229\174\140\230\136\144")
  end
  local Last = Plan.markers[#Plan.markers]
  if Last.hud.Score ~= Final.score or Last.hud.Moves ~= Final.moves then
    return Match3Failure.Reject("Tests/Match3PresentationTimelineTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Channels = {}
  for _, Track in ipairs(Plan.tracks) do
    local Key = Track.id .. ":" .. Track.channel
    if not (Track.delay >= (Channels[Key] or 0) - 1.0E-5) then
      return Match3Failure.Reject("\229\144\140\229\174\158\228\189\147\229\144\140\233\128\154\233\129\147\228\184\141\229\190\151\233\135\141\229\143\160")
    end
    Channels[Key] = Track.delay + Track.duration
  end
  local Mutable = Match3Util.Copy(Config)
  for _, Effect in pairs(Mutable.Effects) do
    Effect.bEnabled = false
  end
  local WithoutDecoration = Match3PresentationPlan.Build(Final, Board, Result.trace, Mutable, "test", 1)
  if 0 ~= #WithoutDecoration.effects or not (#WithoutDecoration.tracks > 0) then
    return Match3Failure.Reject("\232\163\133\233\165\176\229\133\179\233\151\173\228\184\141\232\131\189\232\183\179\232\191\135\229\159\186\231\161\128\232\161\168\231\142\176")
  end
  local Snapshot = Match3PresentationPlan.Build(Board, nil, nil, Config, "test", 0)
  if 50 ~= #Snapshot.nodes or 0 ~= #Snapshot.tracks or 0 ~= Snapshot.duration then
    return Match3Failure.Reject("Tests/Match3PresentationTimelineTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Feedback = Match3PresentationPlan.BuildInvalidSwap(Board, {
    kind = "swap",
    r = 1,
    c = 1,
    tr = 1,
    tc = 2
  }, Config, "test", 1)
  if not Feedback.feedback or Feedback.fromRevision ~= Feedback.toRevision or 4 ~= #Feedback.tracks then
    return Match3Failure.Reject("Tests/Match3PresentationTimelineTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Feedback.duration ~= Config.Actions.InvalidSwapOutSeconds + Config.Actions.InvalidSwapReturnSeconds then
    return Match3Failure.Reject("Tests/Match3PresentationTimelineTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Feedback.finalNodes[1].position[1] ~= Snapshot.nodes[1].position[1] then
    return Match3Failure.Reject("\229\155\158\229\188\185\231\187\136\230\128\129\228\184\141\232\131\189\230\148\185\229\143\152\231\155\152\233\157\162")
  end
  local AudioConfig = Match3Util.Copy(Config)
  AudioConfig.Audio.bEnabled = true
  AudioConfig.Audio.Bindings.hit = {AudioID = 1001}
  local AudioPlan = Match3PresentationPlan.Build(Final, Board, Result.trace, AudioConfig, "test", 1)
  local SoundCount = 0
  for _, Marker in ipairs(AudioPlan.markers) do
    if Marker.audioId then
      SoundCount = SoundCount + 1
      if 1001 ~= Marker.audioId or not (Marker.audioCueId > 0) then
        return Match3Failure.Reject("Tests/Match3PresentationTimelineTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  if not (SoundCount > 0) or not (SoundCount < 9) then
    return Match3Failure.Reject("\229\144\140\230\179\162\229\144\140\231\177\187\229\143\151\229\135\187\229\163\176\233\159\179\229\186\148\229\144\136\229\185\182")
  end
end

return Match3Failure.Expose(Match3PresentationTimelineTests)
