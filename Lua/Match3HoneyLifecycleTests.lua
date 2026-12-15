local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3HoneyLifecycleTests = {}

local function EventsFor(Events, Kind, EntityId)
  local MatchingEvents = {}
  for _, Event in ipairs(Events) do
    if Event.kind == Kind and Event.id == EntityId then
      MatchingEvents[#MatchingEvents + 1] = Event
    end
  end
  return MatchingEvents
end

local function EffectsFor(Packet, EffectId)
  local MatchingEffects = {}
  for _, Effect in ipairs(Packet.effects) do
    if Effect.effectId == EffectId then
      MatchingEffects[#MatchingEffects + 1] = Effect
    end
  end
  return MatchingEffects
end

local function WithRule(Catalog, Category, FeatureId, Definition)
  local TestCatalog = setmetatable({}, {__index = Catalog})
  
  function TestCatalog.Get(RequestCategory, RequestId)
    if RequestCategory == Category and RequestId == FeatureId then
      return Definition
    end
    return Catalog.Get(RequestCategory, RequestId)
  end
  
  return Match3Failure.Expose(TestCatalog)
end

function Match3HoneyLifecycleTests.Run(Catalog)
  local Config = Match3ConfigLoader.Load()
  local InteractionLevel = Match3LevelRepository.Load("HoneyInteractionDemo")
  local HammerCommand = {
    kind = "item",
    item = "Hammer",
    r = 4,
    c = 2
  }
  local SwapCommand = {
    kind = "swap",
    r = 1,
    c = 1,
    tr = 1,
    tc = 2
  }
  local Session = Match3Session.New(InteractionLevel, Catalog)
  local Before = Session:Snapshot()
  local HoneyId, AnimalId = Before.cells[23].cover.id, Before.cells[23].content.id
  local Result = Session:Command(HammerCommand)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  if 1 ~= #EventsFor(Result.events, "removed", HoneyId) or 0 ~= #EventsFor(Result.events, "removed", AnimalId) then
    return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Session.board.cells[23].content.id ~= AnimalId or 2 ~= Session.board.cells[23].ground.hp then
    return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Session.board.moves ~= Before.moves or Session.board.items.Hammer ~= Before.items.Hammer - 1 then
    return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local HammerPacket = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "honey.hammer", 1)
  if 1 ~= #EffectsFor(HammerPacket, "HoneyCollect") then
    return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Result = Session:Command(HammerCommand)
  if not Result.ok or 1 ~= #EventsFor(Result.events, "removed", AnimalId) then
    return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 1 ~= Session.board.cells[23].ground.hp then
    return Match3Failure.Reject("\229\144\142\231\187\173\231\139\172\231\171\139\229\145\189\228\187\164\229\143\175\229\145\189\228\184\173\229\134\133\233\131\168\239\188\155\229\144\140\230\148\187\229\135\187\231\188\147\229\173\152\228\184\141\232\183\168\229\145\189\228\187\164\230\174\139\231\149\153")
  end
  Session = Match3Session.New(InteractionLevel, Catalog)
  Before = Session:Snapshot()
  Result = Session:Command(SwapCommand)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  if Session.board.moves ~= Before.moves - 1 or Session.board.items.Hammer ~= Before.items.Hammer then
    return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, CellIndex in ipairs({
    23,
    25,
    27
  }) do
    local Cell = Before.cells[CellIndex]
    local CoverEvents = EventsFor(Result.events, "removed", Cell.cover.id)
    local ContentEvents = EventsFor(Result.events, "removed", Cell.content.id)
    if 1 ~= #CoverEvents or 1 ~= #ContentEvents or CoverEvents[1].attack ~= ContentEvents[1].attack then
      return Match3Failure.Reject("\229\143\140\233\184\159\229\144\140\228\184\128\230\148\187\229\135\187\231\169\191\232\191\135\232\156\130\232\156\156\239\188\155\228\184\141\232\131\189\228\188\170\233\128\160\231\172\172\228\186\140\230\172\161\230\148\187\229\135\187\231\187\149\232\191\135\229\136\134\229\177\130")
    end
  end
  if 1 ~= #EventsFor(Result.events, "activated", Before.cells[25].content.id) then
    return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 1 ~= #EventsFor(Result.events, "removed", Before.cells[13].cover.id) then
    return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 0 ~= #EventsFor(Result.events, "removed", Before.cells[13].content.id) then
    return Match3Failure.Reject("\232\156\130\232\156\156\233\128\137\230\139\169\230\148\175\230\140\129\229\136\134\229\177\130\231\173\150\231\149\165\239\188\140\228\184\141\228\187\163\232\161\168\231\137\162\231\172\188\231\173\137\229\133\182\228\187\150\232\166\134\231\155\150\231\137\169\228\185\159\232\162\171\229\188\186\229\136\182\231\169\191\233\128\143")
  end
  if 1 ~= Session.board.cells[23].ground.hp then
    return Match3Failure.Reject("\233\135\141\229\164\141\232\140\131\229\155\180\229\146\140\230\151\129\230\182\136\228\184\141\232\131\189\232\174\169\229\143\140\233\184\159\231\187\153\232\175\165\230\160\188\229\134\176\229\177\130\230\137\163\228\184\164\230\172\161")
  end
  local bSweep, bIndependentBomb = false, false
  for _, Record in ipairs(Result.trace.Records) do
    if "attack" == Record.Kind then
      if Record.Details.BindingKind == "combo" and Record.Details.BindingId == "BirdBird" then
        if Record.Details.LayerPolicy ~= "CoverAndContentV1" then
          return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        bSweep = true
      elseif Record.Details.BindingKind == "special" and Record.Details.BindingId == "Bomb" then
        if Record.Details.LayerPolicy ~= nil then
          return Match3Failure.Reject("\231\139\172\231\171\139\233\147\190\231\136\134\228\184\141\231\187\167\230\137\191\229\143\140\233\184\159\229\136\134\229\177\130\232\175\183\230\177\130")
        end
        bIndependentBomb = true
      end
    end
  end
  if not bSweep or not bIndependentBomb then
    return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Authority = Match3Util.Encode(Session.board)
  local SweepPacket = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "honey.sweep", 1)
  if 3 ~= #EffectsFor(SweepPacket, "HoneyCollect") or 1 ~= #EffectsFor(SweepPacket, "HoneyBottleCharge") then
    return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot()) ~= Authority then
    return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local UnrecordedBoard, UnrecordedResult = Match3CommandExecutor.Execute(Before, SwapCommand, Catalog, false)
  if not UnrecordedResult.ok or UnrecordedResult.trace or Match3Util.Encode(UnrecordedBoard) ~= Authority then
    return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local ProductionLevel = Match3LevelRepository.Load("HoneyProductionDemo")
  local Production = Match3Session.New(ProductionLevel, Catalog)
  local BottleCommand = {
    kind = "item",
    item = "Hammer",
    r = 4,
    c = 4
  }
  local ProductionBefore, ProductionResult, ProductionPacket
  for HitIndex = 1, 3 do
    ProductionBefore = Production:Snapshot()
    ProductionResult = Production:Command(BottleCommand)
    if not ProductionResult.ok then
      return Match3Failure.Reject(ProductionResult.reason)
    end
    ProductionPacket = Match3PresentationPlan.Build(Production.board, ProductionBefore, ProductionResult.trace, Config, "honey.produce", HitIndex)
    if 1 ~= #EffectsFor(ProductionPacket, "HoneyBottleCharge") then
      return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if HitIndex < 3 then
      if Production.board.cells[25].content.hp ~= 3 - HitIndex then
        return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if 0 ~= #EffectsFor(ProductionPacket, "HoneyBottleBreak") or 0 ~= #EffectsFor(ProductionPacket, "HoneySpawn") then
        return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  local ProductionAuthority = Match3Util.Encode(Production.board)
  local SourceId = ProductionBefore.cells[25].content.id
  local Breaks, Spawns = EffectsFor(ProductionPacket, "HoneyBottleBreak"), EffectsFor(ProductionPacket, "HoneySpawn")
  if 1 ~= #Breaks or 3 ~= #Spawns or not not Production.board.cells[25].content then
    return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Production.board.cells[7].cover.type ~= "Cage" or Production.board.cells[14].cover.type ~= "Honey" then
    return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Credited, Spawned = 0, {}
  for _, Event in ipairs(ProductionResult.events) do
    if Event.kind == "credited" then
      if Event.type ~= "Honey" or Event.sourceEntityId ~= SourceId then
        return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      Credited = Credited + Event.amount
    elseif Event.kind == "spawned" and Event.type == "Honey" then
      if Event.sourceEntityId ~= SourceId then
        return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      Spawned[Event.id] = Event
    end
  end
  if 1 ~= Credited or 30 ~= Production.board.score then
    return Match3Failure.Reject("\228\184\141\232\182\179\232\174\161\231\155\174\230\160\135\228\189\134\228\184\141\228\188\170\233\128\160\228\188\164\229\174\179/\229\136\134\230\149\176")
  end
  local SourceDeath, BirthCount = nil, 0
  for _, Node in ipairs(ProductionPacket.nodes) do
    if Node.entityId == SourceId and Node.death then
      SourceDeath = math.max(SourceDeath or 0, Node.death)
    end
  end
  if not SourceDeath then
    return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Node in ipairs(ProductionPacket.nodes) do
    local SpawnEvent = Spawned[Node.entityId]
    if SpawnEvent then
      if not (SourceDeath <= Node.birth) or math.floor(Node.position[1]) ~= SpawnEvent.c - 1 or math.floor(Node.position[2]) ~= SpawnEvent.r - 1 then
        return Match3Failure.Reject("\229\135\186\231\148\159\231\173\137\229\190\133\231\156\159\229\174\158\230\157\165\230\186\144\233\128\128\229\135\186\229\185\182\229\174\154\228\189\141\229\174\158\233\153\133\230\138\149\230\148\190\230\160\188")
      end
      BirthCount = BirthCount + 1
    end
  end
  if 3 ~= BirthCount then
    return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Effect in ipairs(Spawns) do
    if not (Effect.delay + 1.0E-6 >= Breaks[1].delay + Breaks[1].duration) then
      return Match3Failure.Reject("\231\155\174\230\160\135\232\156\130\232\156\156\232\163\133\233\165\176\229\191\133\233\161\187\231\173\137\229\190\133\231\189\144\228\189\147\231\160\180\231\162\142\230\148\182\230\157\159\239\188\140\228\184\141\229\143\170\232\174\169\229\159\186\231\161\128\232\138\130\231\130\185\231\173\137\229\190\133")
    end
    if 1 ~= Effect.size[1] or 1 ~= Effect.size[2] then
      return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  if Match3Util.Encode(Match3Replay.Play(Match3Replay.Export(Production.board), Catalog):Snapshot()) ~= ProductionAuthority then
    return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local WithoutTrace = Match3Session.New(ProductionLevel, Catalog)
  for HitIndex = 1, 3 do
    local NextBoard, NextResult = Match3CommandExecutor.Execute(WithoutTrace.board, BottleCommand, Catalog, false)
    if not NextResult.ok or not not NextResult.trace then
      return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    WithoutTrace.board = NextBoard
  end
  if Match3Util.Encode(WithoutTrace.board) ~= ProductionAuthority then
    return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, HostCount in ipairs({0, 1}) do
    local LimitedLevel = Match3Util.Copy(ProductionLevel)
    LimitedLevel.cells[25].content.hp = 1
    for HostIndex, CellIndex in ipairs({
      1,
      10,
      19
    }) do
      if HostCount < HostIndex then
        LimitedLevel.cells[CellIndex].content = {type = "Snow", hp = 5}
      end
    end
    local Limited = Match3Session.New(LimitedLevel, Catalog)
    local LimitedBefore = Limited:Snapshot()
    local LimitedResult = Limited:Command(BottleCommand)
    if not LimitedResult.ok then
      return Match3Failure.Reject(LimitedResult.reason)
    end
    local LimitedPacket = Match3PresentationPlan.Build(Limited.board, LimitedBefore, LimitedResult.trace, Config, "honey.limited", 1)
    if #EffectsFor(LimitedPacket, "HoneySpawn") ~= HostCount or 1 ~= #EffectsFor(LimitedPacket, "HoneyBottleBreak") then
      return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local CreditCount = 0
    for _, Event in ipairs(LimitedResult.events) do
      if Event.kind == "credited" then
        CreditCount = CreditCount + Event.amount
      end
    end
    if CreditCount ~= 4 - HostCount or 10 ~= Limited.board.score then
      return Match3Failure.Reject("\233\155\182/\229\176\145\229\174\191\228\184\187\228\187\141\233\128\128\229\135\186\231\189\144\228\189\147\229\185\182\230\140\137\229\174\158\233\153\133\228\184\141\232\182\179\232\174\176\228\191\161\231\148\168\239\188\140\228\184\141\229\138\160\228\188\170\231\148\159\228\186\167\229\136\134")
    end
  end
  local MultipleLevel = Match3Util.Copy(ProductionLevel)
  MultipleLevel.cells[25].content.hp = 1
  MultipleLevel.cells[26].content = {
    type = "HoneyBottle",
    hp = 1,
    honeys = 4
  }
  local Multiple = Match3Session.New(MultipleLevel, Catalog)
  local MultipleResult = Multiple:Command({
    kind = "item",
    item = "RocketH",
    r = 4,
    c = 1
  })
  if not MultipleResult.ok then
    return Match3Failure.Reject(MultipleResult.reason)
  end
  local SpawnCount, MultipleCredit, Occupied = 0, 0, {}
  for _, Event in ipairs(MultipleResult.events) do
    if Event.kind == "spawned" and Event.type == "Honey" then
      local Position = Event.r .. "," .. Event.c
      if Occupied[Position] then
        return Match3Failure.Reject("\229\164\154\228\184\170\231\168\179\229\174\154\230\157\165\230\186\144\228\184\141\232\131\189\233\162\132\229\133\136\230\138\162\229\141\160\229\144\140\228\184\128\229\174\191\228\184\187")
      end
      Occupied[Position], SpawnCount = true, SpawnCount + 1
    elseif Event.kind == "credited" then
      MultipleCredit = MultipleCredit + Event.amount
    end
  end
  if 3 ~= SpawnCount or 5 ~= MultipleCredit then
    return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Replacement = Match3ConfigLoader.Load({
    LevelOverrides = {
      Effects = {
        HoneySpawn = {
          WidgetResourceId = "Match3.Effect.ColumnClear",
          DurationSeconds = 0.7,
          ImpactNormalizedTime = 0.6
        }
      }
    }
  })
  local Replaced = Match3PresentationPlan.Build(Production.board, ProductionBefore, ProductionResult.trace, Replacement, "honey.replace", 1)
  for _, Effect in ipairs(EffectsFor(Replaced, "HoneySpawn")) do
    if "Match3.Effect.ColumnClear" ~= Effect.resource or Effect.duration ~= 0.7 or 0.6 ~= Effect.impact then
      return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local Disabled = Match3ConfigLoader.Load({
    LevelOverrides = {
      Effects = {
        HoneyCollect = {bEnabled = false},
        HoneyBottleCharge = {bEnabled = false},
        HoneyBottleBreak = {bEnabled = false},
        HoneySpawn = {bEnabled = false},
        HoneyBottleFlight = {bEnabled = false}
      }
    }
  })
  local ZeroBudget, ZeroDensity = Match3Util.Copy(Config), Match3Util.Copy(Config)
  ZeroBudget.MaxEffectInstances, ZeroDensity.DecorationDensity = 0, 0
  for _, BasicConfig in ipairs({
    Disabled,
    ZeroBudget,
    ZeroDensity
  }) do
    local Basic = Match3PresentationPlan.Build(Production.board, ProductionBefore, ProductionResult.trace, BasicConfig, "honey.off", 1)
    for _, EffectId in ipairs({
      "HoneyCollect",
      "HoneyBottleCharge",
      "HoneyBottleBreak",
      "HoneySpawn",
      "HoneyBottleFlight"
    }) do
      if 0 ~= #EffectsFor(Basic, EffectId) then
        return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
    if not (#Basic.tracks > 0) or not (Basic.duration > 0) then
      return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local StyleDemo = Match3ConfigLoader.Load({ProfileId = "StyleDemo"})
  for _, Renderer in ipairs({
    "Sprite",
    "Material",
    "UMG"
  }) do
    local ReferenceStyle = "Sprite" == Renderer and Config.ObstacleStyles["Obstacle.Honey"] or StyleDemo.GemStyles["UMG" == Renderer and "Gem.Blue" or "Gem.Green"]
    local RenderConfig = Match3ConfigLoader.Load({
      LevelOverrides = {
        ObstacleStyles = {
          ["Obstacle.Honey"] = {
            Renderer = Renderer,
            ResourceId = ReferenceStyle.ResourceId,
            Material = Match3Util.Copy(ReferenceStyle.Material),
            Widget = Match3Util.Copy(ReferenceStyle.Widget)
          }
        }
      }
    })
    local RenderPacket = Match3PresentationPlan.Build(Production.board, ProductionBefore, ProductionResult.trace, RenderConfig, "honey.renderer", 1)
    if 3 ~= #EffectsFor(RenderPacket, "HoneySpawn") or not (#RenderPacket.nodes > 0) then
      return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  if Match3Util.Encode(Production.board) ~= ProductionAuthority then
    return Match3Failure.Reject("\230\141\162\232\130\164/\231\188\150\230\142\146\228\184\141\229\190\151\229\134\141\230\172\161\233\154\143\230\156\186\230\136\150\232\174\176\228\191\161\231\148\168")
  end
  local OriginalCombo = Catalog.Get("Combos", "BirdBird")
  local FailingCombo = Match3Util.Copy(OriginalCombo)
  
  function FailingCombo.Build(RuleContext, FirstCell, SecondCell)
    local Requests = OriginalCombo.Build(RuleContext, FirstCell, SecondCell)
    Requests[#Requests + 1] = {
      kind = "honeyRollbackAfterRealWrites"
    }
    return Requests
  end
  
  local FailingCatalog = WithRule(Catalog, "Combos", "BirdBird", FailingCombo)
  local BeforeEncoding = Match3Util.Encode(Before)
  local FailedBoard, FailedResult = Match3CommandExecutor.Execute(Before, SwapCommand, FailingCatalog)
  if FailedResult.ok or FailedResult.trace or FailedBoard ~= Before then
    return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not FailedResult.reason:find("honeyRollbackAfterRealWrites", 1, true) then
    return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Before) ~= BeforeEncoding then
    return Match3Failure.Reject("\229\164\177\232\180\165\228\184\141\233\129\151\231\149\153\229\141\138\230\172\161\229\143\140\233\184\159/\229\136\134\230\149\176/\230\173\165\230\149\176/\233\154\143\230\156\186/\229\145\189\228\187\164")
  end
  local OriginalScatter = Catalog.Get("Abilities", "CoverScatter")
  local FailingScatter = Match3Util.Copy(OriginalScatter)
  
  function FailingScatter.Build(RuleContext, SourceEntity, Origin, Parameters)
    local Requests = OriginalScatter.Build(RuleContext, SourceEntity, Origin, Parameters)
    Requests[#Requests + 1] = {
      kind = "honeyRollbackAfterRealScatter"
    }
    return Requests
  end
  
  local FailingProductionCatalog = WithRule(Catalog, "Abilities", "CoverScatter", FailingScatter)
  local ProductionBeforeEncoding = Match3Util.Encode(ProductionBefore)
  local FailedProductionBoard, FailedProductionResult = Match3CommandExecutor.Execute(ProductionBefore, BottleCommand, FailingProductionCatalog)
  if FailedProductionResult.ok or FailedProductionResult.trace or FailedProductionBoard ~= ProductionBefore then
    return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not FailedProductionResult.reason:find("honeyRollbackAfterRealScatter", 1, true) then
    return Match3Failure.Reject("Tests/Match3HoneyLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(ProductionBefore) ~= ProductionBeforeEncoding then
    return Match3Failure.Reject("\233\154\143\230\156\186\233\128\137\231\130\185\229\144\142\231\154\132\229\164\177\232\180\165\228\184\128\232\181\183\229\155\158\230\187\154\231\189\144\228\189\147\227\128\129\232\166\134\231\155\150\227\128\129\231\155\174\230\160\135\228\191\161\231\148\168\227\128\129\229\186\147\229\173\152\227\128\129\233\154\143\230\156\186\229\146\140ID")
  end
end

return Match3Failure.Expose(Match3HoneyLifecycleTests)
