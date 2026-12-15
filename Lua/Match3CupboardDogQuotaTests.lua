local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3CupboardFixtures = require(Match3ModulePath .. "Tests/Match3CupboardFixtures")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3CollectionQuotaResolver = require(Match3ModulePath .. "Core/Match3CollectionQuotaResolver")
local Match3CupboardDogQuotaTests = {}

local function SingleLevel(Hp, Amount)
  local Level = Match3CupboardFixtures.Level("OpenOnly", Hp, 1)
  Level.collectionQuotas = {
    Dog = {count = Amount}
  }
  local Head = Level.cells[6].content
  Head.cupboardDogAmount, Head.dogPolicy, Head.dogQuotaId = Amount, "SharedCollectionQuotaV1", "Dog"
  Level.goals[3] = {
    kind = "QuotaCollect",
    quotaId = "Dog",
    count = Amount
  }
  return Level
end

local function Effects(Packet, EffectId)
  local Result = {}
  for _, Effect in ipairs(Packet.effects) do
    if Effect.effectId == EffectId then
      Result[#Result + 1] = Effect
    end
  end
  return Result
end

function Match3CupboardDogQuotaTests.Run(Catalog)
  local Config = Match3ConfigLoader.Load()
  local Command = {
    kind = "item",
    item = "Hammer",
    r = 3,
    c = 3
  }
  local Session = Match3Session.New(SingleLevel(1, 1), Catalog)
  local Open = Session:Command(Command)
  if not Open.ok or 1 ~= Session.board.collectionQuotas.Dog.remaining or 0 ~= Session.board.score then
    return Match3Failure.Reject("Tests/Match3CupboardDogQuotaTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Before = Session:Snapshot()
  local HeadId = Before.cells[6].content.id
  local Result = Session:Command(Command)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  if 0 ~= Session.board.collectionQuotas.Dog.remaining or 1 ~= Session.board.collectionQuotas.Dog.collected then
    return Match3Failure.Reject("Tests/Match3CupboardDogQuotaTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 1 ~= Session.board.goals[1].progress or 1 ~= Session.board.goals[2].progress or 1 ~= Session.board.goals[3].progress then
    return Match3Failure.Reject("Tests/Match3CupboardDogQuotaTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 10 ~= Session.board.score or 10 ~= Session.board.moves or 97 ~= Session.board.items.Hammer then
    return Match3Failure.Reject("Tests/Match3CupboardDogQuotaTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, CellIndex in ipairs({
    6,
    7,
    10,
    11
  }) do
    local Remaining = Session.board.cells[CellIndex].content
    if Remaining and (Remaining.type == "Cupboard" or Remaining.type == "Body") then
      return Match3Failure.Reject("\230\156\128\229\144\142\228\184\128\229\177\130\229\144\142\229\155\155\233\131\168\228\187\182\229\191\133\233\161\187\229\142\159\229\173\144\233\128\128\229\135\186\239\188\155\230\173\163\229\184\184\230\142\137\232\144\189\229\138\168\231\137\169\229\143\175\228\187\165\229\161\171\229\133\165\229\142\159\228\189\141\231\189\174")
    end
  end
  local QuotaEvents, SourceSnapshots = 0, 0
  for _, Event in ipairs(Session.board.events) do
    if Event.kind == "quotaCollected" then
      QuotaEvents = QuotaEvents + 1
      if Event.id ~= HeadId or 1 ~= Event.amount or Event.state or not not Event.State then
        return Match3Failure.Reject("Tests/Match3CupboardDogQuotaTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  for _, Record in ipairs(Result.trace.Records) do
    for _, Progress in ipairs(Record.GoalProgress or {}) do
      if "quotaCollected" == Progress.Event.kind then
        SourceSnapshots = SourceSnapshots + 1
        if Progress.SourceState.Entity.id ~= HeadId or 1 ~= Progress.SourceState.Entity.hp then
          return Match3Failure.Reject("Tests/Match3CupboardDogQuotaTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
      end
    end
  end
  if 1 ~= QuotaEvents or 1 ~= SourceSnapshots then
    return Match3Failure.Reject("\229\183\178\233\128\128\229\135\186\230\157\165\230\186\144\228\187\141\230\156\137\231\156\159\229\174\158\228\184\148\229\148\175\228\184\128\231\154\132\231\155\174\230\160\135\230\157\165\230\186\144\229\191\171\231\133\167")
  end
  local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "DogLast", 1)
  local Collect, Clear = Effects(Packet, "CupboardDogCollect"), Effects(Packet, "CupboardClear")
  if 1 ~= #Collect or 1 ~= #Clear or not (Collect[1].delay >= Clear[1].delay + Clear[1].duration) then
    return Match3Failure.Reject("Tests/Match3CupboardDogQuotaTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Collect[1].size, {2, 2})
  local QuotaArrival
  for _, Marker in ipairs(Packet.markers) do
    if Marker.goalProgress and 3 == Marker.goalProgress.index then
      QuotaArrival = Marker.time
    end
  end
  if not QuotaArrival or not (QuotaArrival >= Collect[1].delay + Collect[1].duration * Collect[1].impact + Config.HUD.GoalFlyDurationSeconds) then
    return Match3Failure.Reject("\233\162\157\229\164\150\231\155\174\230\160\135\233\163\158\232\161\140\229\191\133\233\161\187\231\173\137\229\190\133\233\162\157\229\186\166\231\156\159\229\174\158\229\143\141\233\166\136\229\145\189\228\184\173")
  end
  local Authority = Match3Util.Encode(Session.board)
  for _, Overrides in ipairs({
    {
      Effects = {
        CupboardDogCollect = {bEnabled = false}
      }
    },
    {
      Bindings = {
        EntityFeedbackEffectBindings = {
          Cupboard = {CollectEffectId = ""}
        }
      }
    }
  }) do
    local OtherConfig = Match3ConfigLoader.Load({LevelOverrides = Overrides})
    local OtherPacket = Match3PresentationPlan.Build(Session.board, Before, Result.trace, OtherConfig, "DogOff", 1)
    if 0 ~= #Effects(OtherPacket, "CupboardDogCollect") or Match3Util.Encode(Session.board) ~= Authority then
      return Match3Failure.Reject("Tests/Match3CupboardDogQuotaTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local ZeroBudget = Match3Util.Copy(Config)
  ZeroBudget.DecorationDensity = 0
  local ZeroPacket = Match3PresentationPlan.Build(Session.board, Before, Result.trace, ZeroBudget, "DogZero", 1)
  if 0 ~= #ZeroPacket.effects or Match3Util.Encode(Session.board) ~= Authority then
    return Match3Failure.Reject("Tests/Match3CupboardDogQuotaTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local WithoutTrace, NoTraceResult = Match3CommandExecutor.Execute(Before, Command, Catalog, false)
  if not NoTraceResult.ok or not not NoTraceResult.trace then
    return Match3Failure.Reject("Tests/Match3CupboardDogQuotaTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(WithoutTrace, Session.board, "\232\174\176\229\189\149\229\188\128\229\133\179\228\184\141\232\131\189\230\148\185\229\143\152\233\162\157\229\186\166/\231\155\174\230\160\135/\233\154\143\230\156\186")
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
  local RejectBefore = Session:Snapshot()
  if Session:Command({
    kind = "item",
    item = "Hammer",
    r = 0,
    c = 0
  }).ok then
    return Match3Failure.Reject("Tests/Match3CupboardDogQuotaTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Session:Snapshot(), RejectBefore)
  local PairLevel = Match3Util.Copy(require(Match3ModulePath .. "Data/Match3CupboardDogDemoLevel"))
  PairLevel.collectionQuotas.CupboardDog.count, PairLevel.goals[3].count = 1, 1
  for _, CellIndex in ipairs({9, 12}) do
    PairLevel.cells[CellIndex].content.state = 0
    PairLevel.cells[CellIndex].content.cupboardDogAmount = 1
  end
  local Pair = Match3Session.New(PairLevel, Catalog)
  local FirstHeadId = Pair.board.cells[9].content.id
  local Runtime = Match3Harness.Hit(Pair.board, Catalog, function()
    local Requests = {}
    for _, HeadColumn in ipairs({2, 5}) do
      for _, Offset in ipairs({
        {0, 0},
        {0, 1},
        {1, 0},
        {1, 1}
      }) do
        Requests[#Requests + 1] = {
          kind = "hit",
          r = 2 + Offset[1],
          c = HeadColumn + Offset[2],
          attack = 71,
          source = "item"
        }
      end
    end
    return Requests
  end)
  if 3 ~= Pair.board.cells[9].content.hp or 3 ~= Pair.board.cells[12].content.hp or 20 ~= Pair.board.score then
    return Match3Failure.Reject("Tests/Match3CupboardDogQuotaTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 1 ~= Pair.board.collectionQuotas.CupboardDog.collected or 1 ~= Pair.board.goals[3].progress then
    return Match3Failure.Reject("Tests/Match3CupboardDogQuotaTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local FirstQuotaEvent
  for _, Event in ipairs(Pair.board.events) do
    if Event.kind == "quotaCollected" then
      if FirstQuotaEvent or Event.id ~= FirstHeadId then
        return Match3Failure.Reject("FIFO\233\166\150\228\184\170\231\156\159\229\174\158\230\148\182\233\155\134\229\143\150\229\190\151\229\137\169\228\189\153\233\162\157\229\186\166\239\188\140\228\184\141\230\140\137\228\184\141\231\168\179\229\174\154\233\129\141\229\142\134\228\186\137\230\138\162")
      end
      FirstQuotaEvent = Event
    end
  end
  if not FirstQuotaEvent then
    return Match3Failure.Reject("Tests/Match3CupboardDogQuotaTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Hit(Pair.board, Catalog, function()
    local Requests = {
      {
        kind = "hit",
        r = 2,
        c = 5,
        attack = 72,
        source = "item"
      }
    }
    return Requests
  end, Runtime)
  if 2 ~= Pair.board.cells[12].content.hp or 30 ~= Pair.board.score or 1 ~= Pair.board.collectionQuotas.CupboardDog.collected then
    return Match3Failure.Reject("\233\162\157\229\186\166\232\128\151\229\176\189\228\184\141\233\152\187\230\173\162\230\173\163\229\184\184\233\165\188\229\185\178\230\148\182\233\155\134")
  end
  Match3CollectionQuotaResolver.Check(Pair.board)
  local FaultSession = Match3Session.New(SingleLevel(2, 3), Catalog)
  if not FaultSession:Command(Command).ok then
    return Match3Failure.Reject("Tests/Match3CupboardDogQuotaTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local FaultBefore = FaultSession:Snapshot()
  local OriginalCollect = Match3CollectionQuotaResolver.Collect
  local bFaultTestPassed, FaultReason = Match3Failure.TryWithReason(function()
    function Match3CollectionQuotaResolver.Collect(...)
      OriginalCollect(...)
      
      return Match3Failure.Reject("ExpectedQuotaRollback")
    end
    
    local Failed = FaultSession:Command(Command)
    if not (not Failed.ok and Failed.reason:find("ExpectedQuotaRollback", 1, true)) or not not Failed.trace then
      return Match3Failure.Reject("Tests/Match3CupboardDogQuotaTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3Harness.Eq(FaultSession:Snapshot(), FaultBefore)
  end, debug.traceback)
  Match3CollectionQuotaResolver.Collect = OriginalCollect
  if not bFaultTestPassed then
    return Match3Failure.Reject(FaultReason)
  end
  if not FaultSession:Command(Command).ok or 1 ~= FaultSession.board.collectionQuotas.Dog.collected then
    return Match3Failure.Reject("Tests/Match3CupboardDogQuotaTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local CancelBefore = FaultSession:Snapshot()
  FaultSession:Cancel()
  if FaultSession:Command(Command).ok then
    return Match3Failure.Reject("Tests/Match3CupboardDogQuotaTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(FaultSession:Snapshot(), CancelBefore)
  for _, Invalid in ipairs({
    "missingQuota",
    "mismatch",
    "policy",
    "unknown",
    "negative",
    "fraction",
    "goal",
    "zeroPolicy"
  }) do
    local Level = SingleLevel(2, 3)
    if "missingQuota" == Invalid then
      Level.collectionQuotas = nil
    elseif "mismatch" == Invalid then
      Level.collectionQuotas.Dog.count = 4
    elseif "policy" == Invalid then
      Level.cells[6].content.dogPolicy = nil
    elseif "unknown" == Invalid then
      Level.collectionQuotas.Dog.typo = true
    elseif "negative" == Invalid then
      Level.collectionQuotas.Dog.count = -1
    elseif "fraction" == Invalid then
      Level.collectionQuotas.Dog.count = 1.5
    elseif "goal" == Invalid then
      Level.goals[3].quotaId = "Unknown"
    else
      Level.cells[6].content.cupboardDogAmount = 0
    end
    if Match3Failure.Try(Match3LevelValidator.Check, Level, Catalog) then
      return Match3Failure.Reject("\230\173\167\228\185\137/\233\157\158\230\179\149\233\162\157\229\186\166\233\133\141\231\189\174\230\156\170\230\139\146\231\187\157\239\188\154" .. Invalid)
    end
  end
  local Legacy = Match3Session.New(Match3CupboardFixtures.Level("OpenOnly", 2, 1), Catalog)
  if Legacy.board.collectionQuotas ~= nil then
    return Match3Failure.Reject("\230\151\167\233\155\182\231\139\151\229\133\179\229\141\161\228\184\141\229\190\151\230\150\176\229\162\158\229\186\143\229\136\151\229\140\150\231\138\182\230\128\129")
  end
  local OpenAndCollectLevel = SingleLevel(2, 1)
  OpenAndCollectLevel.cells[6].content.openingPolicy = "OpenAndCollect"
  local OpenAndCollect = Match3Session.New(OpenAndCollectLevel, Catalog)
  if not OpenAndCollect:Command(Command).ok then
    return Match3Failure.Reject("Tests/Match3CupboardDogQuotaTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 0 ~= OpenAndCollect.board.cells[6].content.state or 1 ~= OpenAndCollect.board.cells[6].content.hp or 10 ~= OpenAndCollect.board.score or 1 ~= OpenAndCollect.board.collectionQuotas.Dog.collected then
    return Match3Failure.Reject("OpenAndCollect\233\166\150\230\172\161\231\161\174\229\174\158\230\148\182\233\155\134\233\165\188\229\185\178\230\151\182\229\144\140\230\160\183\230\182\136\232\180\185\233\162\157\229\186\166\239\188\140\228\184\141\230\138\138\229\188\128\231\155\150\230\156\172\232\186\171\229\189\147\230\136\144\229\143\166\228\184\128\228\187\189")
  end
  local Inspection = require(Match3ModulePath .. "Diagnostics/Match3Inspector").Describe(OpenAndCollect.board, 2, 2, Catalog)
  if not Inspection:find("\229\133\168\229\133\179\229\133\177\228\186\171\230\148\182\233\155\134\233\162\157\229\186\166", 1, true) or not Inspection:find("\"collected\":\"1\"", 1, true) then
    return Match3Failure.Reject("\230\178\161\230\156\137\233\162\157\229\164\150\231\139\151\231\155\174\230\160\135\231\154\132\229\133\179\229\141\161\228\185\159\229\191\133\233\161\187\232\131\189\229\156\168\230\163\128\230\159\165\229\153\168\230\159\165\231\156\139\231\156\159\229\174\158\233\162\157\229\186\166")
  end
  local Nested = Match3CupboardFixtures.Level("OpenOnly", 2, 1)
  Nested.collectionQuotas = {
    Dog = {count = 3}
  }
  Nested.cells[1].content = {
    type = "SpecialBox",
    hp = 3,
    itemBuilders = {
      {
        weight = 1,
        entity = {type = "Animal", color = 1}
      },
      {
        weight = 0,
        entity = {
          type = "Cupboard",
          hp = 2,
          state = 1,
          openingPolicy = "OpenOnly",
          cupboardDogAmount = 3,
          dogPolicy = "SharedCollectionQuotaV1",
          dogQuotaId = "Missing"
        }
      }
    }
  }
  local bNestedAccepted, NestedReason = Match3Failure.Try(Match3LevelValidator.Check, Nested, Catalog)
  if bNestedAccepted or not tostring(NestedReason):find("dogQuotaId\229\188\149\231\148\168\230\156\170\231\159\165\229\133\177\228\186\171\233\162\157\229\186\166", 1, true) then
    return Match3Failure.Reject("\229\141\179\228\189\191\229\128\153\233\128\137\230\157\131\233\135\141\228\184\1860\239\188\140\228\185\159\229\191\133\233\161\187\230\163\128\230\159\165\229\133\182\229\163\176\230\152\142\229\188\149\231\148\168\239\188\140\232\128\140\228\184\141\230\152\175\231\173\137\233\154\143\230\156\186\230\138\189\229\136\176\230\137\141\230\138\165\233\148\153")
  end
  for _, BrokenField in ipairs({
    "missing",
    "negative",
    "fraction",
    "sum",
    "unknown"
  }) do
    local Broken = OpenAndCollect:Snapshot()
    if "missing" == BrokenField then
      Broken.collectionQuotas.Dog = nil
    elseif "negative" == BrokenField then
      Broken.collectionQuotas.Dog.remaining = -1
    elseif "fraction" == BrokenField then
      Broken.collectionQuotas.Dog.collected = 0.5
    elseif "sum" == BrokenField then
      Broken.collectionQuotas.Dog.remaining = 1
    else
      Broken.collectionQuotas.Unknown = {remaining = 0, collected = 1}
    end
    if Match3Failure.Try(Match3CollectionQuotaResolver.Check, Broken) then
      return Match3Failure.Reject("\230\141\159\229\157\143\232\191\144\232\161\140\230\128\129\228\184\141\232\131\189\230\143\144\228\186\164\239\188\154" .. BrokenField)
    end
  end
  local Demo = Match3Session.New(require(Match3ModulePath .. "Data/Match3CupboardDogDemoLevel"), Catalog)
  for Attempt = 1, 10 do
    local NextHead
    for _, Candidate in ipairs(Demo.board.cells) do
      if Candidate.content and Candidate.content.type == "Cupboard" then
        NextHead = Candidate
        break
      end
    end
    if not NextHead then
      break
    end
    local DemoResult = Demo:Command({
      kind = "item",
      item = "Hammer",
      r = NextHead.r,
      c = NextHead.c
    })
    if not DemoResult.ok then
      return Match3Failure.Reject(DemoResult.reason)
    end
  end
  if Demo.board.status ~= "won" or 8 ~= Demo.board.goals[1].progress or 2 ~= Demo.board.goals[2].progress or 3 ~= Demo.board.goals[3].progress or 3 ~= Demo.board.collectionQuotas.CupboardDog.collected or 0 ~= Demo.board.moves then
    return Match3Failure.Reject("\229\143\175\231\142\169\229\133\165\229\143\163\229\186\148\229\174\140\230\136\144\229\133\168\233\131\168\228\184\137\231\155\174\230\160\135\227\128\129\233\162\157\229\186\166\229\174\136\230\129\146\229\146\140\228\184\128\230\172\161\229\137\169\228\189\153\230\173\165\230\149\176\229\165\150\229\138\177\230\148\182\230\157\159")
  end
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Demo.board), Catalog):Snapshot(), Demo:Snapshot())
end

return Match3Failure.Expose(Match3CupboardDogQuotaTests)
