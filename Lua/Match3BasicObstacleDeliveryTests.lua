local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3BasicObstacleDeliveryTests = {}

local function CountEffects(Packet, EffectId)
  local Count = 0
  for _, Effect in ipairs(Packet.effects) do
    if Effect.effectId == EffectId then
      Count = Count + 1
    end
  end
  return Count
end

function Match3BasicObstacleDeliveryTests.Run(Catalog)
  local Config = Match3ConfigLoader.Load()
  local Level = Match3LevelRepository.Load("BasicObstaclesDemo")
  local Initial = Match3Session.New(Level, Catalog):Snapshot()
  local Snapshot = Match3PresentationPlan.Build(Initial, nil, nil, Config, "basic-snapshot", 0)
  local Styles = {}
  for _, Node in ipairs(Snapshot.nodes) do
    Styles[Node.styleSource] = Node.label
  end
  for _, EntityType in ipairs({
    "GemCloud",
    "DigCloud",
    "SugarJar",
    "SuperBlocker",
    "Octopus",
    "Venom",
    "Honey"
  }) do
    if not Styles["Obstacle." .. EntityType] or Styles["Obstacle." .. EntityType] == "" then
      return Match3Failure.Reject("\231\188\186\229\176\145\230\138\128\230\156\175\229\164\150\232\167\130\239\188\154" .. EntityType)
    end
  end
  for ColumnIndex, EntityType in ipairs({
    "GemCloud",
    "DigCloud",
    "SugarJar"
  }) do
    local Session = Match3Session.New(Level, Catalog)
    local OriginalId = Session.board.cells[18 + ColumnIndex].content.id
    for HitIndex = 1, 3 do
      local Before = Session:Snapshot()
      local Result = Session:Command({
        kind = "item",
        item = "Hammer",
        r = 4,
        c = ColumnIndex
      })
      if not Result.ok then
        return Match3Failure.Reject(Result.reason)
      end
      local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, EntityType, HitIndex)
      if HitIndex < 3 then
        if 1 ~= CountEffects(Packet, "ObstacleHit") then
          return Match3Failure.Reject("Tests/Match3BasicObstacleDeliveryTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        if Session.board.cells[18 + ColumnIndex].content.hp ~= 3 - HitIndex then
          return Match3Failure.Reject("Tests/Match3BasicObstacleDeliveryTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
      else
        local EffectId = "DigCloud" == EntityType and "ObstacleClear" or "ObstacleCollect"
        if 1 ~= CountEffects(Packet, EffectId) then
          return Match3Failure.Reject(EntityType .. "\230\156\128\231\187\136\233\128\128\229\135\186\229\143\141\233\166\136\230\156\170\230\182\136\232\180\185")
        end
        for _, Cell in ipairs(Session.board.cells) do
          if Cell.content and Cell.content.id == OriginalId then
            return Match3Failure.Reject("Tests/Match3BasicObstacleDeliveryTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
          end
        end
      end
      if Session.board.moves ~= Before.moves or Session.board.items.Hammer ~= Before.items.Hammer - 1 then
        return Match3Failure.Reject("Tests/Match3BasicObstacleDeliveryTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  for _, ColumnIndex in ipairs({4, 5}) do
    local Session = Match3Session.New(Level, Catalog)
    local Before = Session:Snapshot()
    local Result = Session:Command({
      kind = "item",
      item = "Hammer",
      r = 4,
      c = ColumnIndex
    })
    if not Result.ok then
      return Match3Failure.Reject(Result.reason)
    end
    local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "immune", 1)
    if 1 ~= CountEffects(Packet, "ObstacleImmune") or not (#Packet.tracks >= 2) then
      return Match3Failure.Reject("Tests/Match3BasicObstacleDeliveryTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Session.board.cells[18 + ColumnIndex].content.id ~= Before.cells[18 + ColumnIndex].content.id then
      return Match3Failure.Reject("Tests/Match3BasicObstacleDeliveryTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local HoneySession = Match3Session.New(Level, Catalog)
  local HoneyBefore = HoneySession:Snapshot()
  local HoneyResult = HoneySession:Command({
    kind = "item",
    item = "Hammer",
    r = 5,
    c = 2
  })
  if not HoneyResult.ok or not not HoneySession.board.cells[26].cover then
    return Match3Failure.Reject("Tests/Match3BasicObstacleDeliveryTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if HoneySession.board.cells[26].content.id ~= HoneyBefore.cells[26].content.id then
    return Match3Failure.Reject("Tests/Match3BasicObstacleDeliveryTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 2 ~= HoneySession.board.cells[26].ground.hp then
    return Match3Failure.Reject("\229\164\150\230\148\187\228\184\141\231\169\191\233\128\143\232\156\130\232\156\156\230\137\163\229\186\149\229\134\176")
  end
  local HoneyPacket = Match3PresentationPlan.Build(HoneySession.board, HoneyBefore, HoneyResult.trace, Config, "honey", 1)
  if 1 ~= CountEffects(HoneyPacket, "HoneyCollect") then
    return Match3Failure.Reject("\232\156\130\232\156\156\228\189\191\231\148\168\231\139\172\231\171\139\230\148\182\233\155\134\233\133\141\231\189\174\239\188\140\228\184\141\229\134\141\229\141\160\231\148\168\233\128\154\231\148\168ObstacleCollect")
  end
  local Session = Match3Session.New(Level, Catalog)
  local Before = Session:Snapshot()
  local Command = {
    kind = "swap",
    r = 1,
    c = 2,
    tr = 2,
    tc = 2
  }
  local Result = Session:Command(Command)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  local SpreadCount, SpawnState = 0
  for _, Event in ipairs(Result.events) do
    if Event.kind == "spread" then
      SpreadCount = SpreadCount + 1
    end
  end
  for _, Record in ipairs(Result.trace.Records) do
    if Record.Kind == "entityFeedback" and "spread" == Record.Details.Source then
      SpawnState = Record.Details.State
      if Record.Details.FeedbackKind ~= "Spawn" or "Venom" ~= SpawnState.Entity.type then
        return Match3Failure.Reject("Tests/Match3BasicObstacleDeliveryTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  if 1 ~= SpreadCount or not SpawnState then
    return Match3Failure.Reject("\230\175\146\230\182\178/\231\171\160\233\177\188\229\133\177\231\148\168\228\184\128\230\172\161\231\156\159\229\174\158\232\148\147\229\187\182\228\184\142\229\135\186\231\148\159\229\143\141\233\166\136")
  end
  local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "spread", 1)
  if 1 ~= CountEffects(Packet, "VenomSpawn") then
    return Match3Failure.Reject("Tests/Match3BasicObstacleDeliveryTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local BirthNode
  for _, Node in ipairs(Packet.nodes) do
    if Node.entityId == SpawnState.Entity.id then
      BirthNode = Node
    end
  end
  if not BirthNode then
    return Match3Failure.Reject("Tests/Match3BasicObstacleDeliveryTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(BirthNode.position, {
    SpawnState.Column - 1 + 0.05,
    SpawnState.Row - 1 + 0.05
  })
  for _, Track in ipairs(Packet.tracks) do
    if Track.id == BirthNode.id and "position" == Track.channel then
      return Match3Failure.Reject("\230\137\169\230\149\163\228\184\141\230\152\175\228\187\142\228\184\138\230\150\185\232\144\189\228\184\139\228\184\128\230\160\188")
    end
  end
  local SemanticState = Match3Util.Encode(Session.board)
  local Override = Match3ConfigLoader.Load({
    LevelOverrides = {
      Effects = {
        VenomSpawn = {
          DurationSeconds = 0.67,
          WidgetResourceId = "Match3.Effect.ColumnClear"
        }
      }
    }
  })
  local Rebound = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Override, "rebound", 1)
  for _, Effect in ipairs(Rebound.effects) do
    if "VenomSpawn" == Effect.effectId and (0.67 ~= Effect.duration or "Match3.Effect.ColumnClear" ~= Effect.resource) then
      return Match3Failure.Reject("Tests/Match3BasicObstacleDeliveryTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  for _, bEnabled in ipairs({false, true}) do
    local Minimal = Match3Util.Copy(Config)
    Minimal.Effects.VenomSpawn.bEnabled = bEnabled
    if bEnabled then
      Minimal.DecorationDensity = 0
    end
    local MinimalPacket = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Minimal, "minimal", 1)
    if 0 ~= CountEffects(MinimalPacket, "VenomSpawn") or not (#MinimalPacket.tracks > 0) then
      return Match3Failure.Reject("Tests/Match3BasicObstacleDeliveryTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  Match3Harness.Eq(Match3Util.Encode(Session.board), SemanticState)
  local Unrecorded, WithoutTrace = Match3CommandExecutor.Execute(Before, Command, Catalog, false)
  if not WithoutTrace.ok or not not WithoutTrace.trace then
    return Match3Failure.Reject("Tests/Match3BasicObstacleDeliveryTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Unrecorded, Session.board)
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
end

return Match3Failure.Expose(Match3BasicObstacleDeliveryTests)
