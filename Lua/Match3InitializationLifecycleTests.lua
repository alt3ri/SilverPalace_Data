local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3InitializationResolver = require(Match3ModulePath .. "Core/Match3InitializationResolver")
local Match3Footprint = require(Match3ModulePath .. "Core/Match3Footprint")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3Inspector = require(Match3ModulePath .. "Diagnostics/Match3Inspector")
local Match3InitializationLifecycleTests = {}

local function CountEntities(Board)
  local Counts = {}
  for _, Cell in ipairs(Board.cells) do
    for _, Slot in ipairs({
      "content",
      "cover",
      "ground",
      "underlay"
    }) do
      local Entity = Cell[Slot]
      if Entity then
        Counts[Entity.type] = (Counts[Entity.type] or 0) + 1
      end
    end
  end
  return Counts
end

function Match3InitializationLifecycleTests.Run(Catalog)
  local Level = Match3LevelRepository.Load("SeaFlagDemo")
  local OriginalLevel = Match3Util.Encode(Level)
  local Session = Match3Session.New(Level, Catalog)
  local Before = Session:Snapshot()
  Match3Harness.Eq(Match3Util.Encode(Level), OriginalLevel)
  Match3Harness.Eq(Match3Session.New(Level, Catalog):Snapshot(), Before)
  local Counts = CountEntities(Before)
  if 2 ~= Counts.SeaPenguin or 1 ~= Counts.SeaSeal or 1 ~= Counts.SeaBear or 15 ~= Counts.Body then
    return Match3Failure.Reject("Tests/Match3InitializationLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 4 ~= Before.initializationResults[1].count or 30 ~= Before.moves or 0 ~= Before.revision or 0 ~= #Before.commands then
    return Match3Failure.Reject("Tests/Match3InitializationLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 0 ~= Before.score or 0 ~= Before.goals[1].progress or not not Counts.SeaFlag then
    return Match3Failure.Reject("Tests/Match3InitializationLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3Footprint.Check(Before, Catalog) then
    return Match3Failure.Reject("Tests/Match3InitializationLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3Inspector.Describe(Before, 1, 1, Catalog):find("SeaFlag.Technical", 1, true) then
    return Match3Failure.Reject("Tests/Match3InitializationLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Command = {
    kind = "item",
    item = "RocketH",
    r = 2,
    c = 1
  }
  local Result = Session:Command(Command)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  if 2 ~= Session.board.goals[1].progress or not not CountEntities(Session.board).SeaPenguin then
    return Match3Failure.Reject("Tests/Match3InitializationLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Session.board.moves ~= Before.moves or Session.board.items.RocketH ~= Before.items.RocketH - 1 then
    return Match3Failure.Reject("Tests/Match3InitializationLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Config = Match3ConfigLoader.Load()
  local Plan = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "sea-flags", 1)
  local Effects = 0
  for _, Effect in ipairs(Plan.effects) do
    if Effect.effectId == "SeaPenguinRescue" then
      Effects = Effects + 1
      if 1 ~= Effect.size[1] or 2 ~= Effect.size[2] then
        return Match3Failure.Reject("Tests/Match3InitializationLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  if 2 ~= Effects then
    return Match3Failure.Reject("\228\184\164\228\184\170\231\156\159\229\174\158\229\164\180\233\131\168\229\144\132\230\146\173\228\184\128\230\172\161\230\149\180\229\157\151\230\149\145\230\143\180\239\188\140\228\184\141\232\131\189\230\140\137\230\160\135\232\174\176/Body\233\135\141\229\164\141")
  end
  for _, Node in ipairs(Plan.nodes) do
    if "SeaFlag" == Node.styleSource then
      return Match3Failure.Reject("\230\160\135\232\174\176\228\184\141\229\136\155\229\187\186\230\163\139\231\155\152\229\141\160\230\160\188\232\138\130\231\130\185")
    end
  end
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
  local Unrecorded, WithoutTrace = Match3CommandExecutor.Execute(Before, Command, Catalog, false)
  if not WithoutTrace.ok or not not WithoutTrace.trace then
    return Match3Failure.Reject("Tests/Match3InitializationLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Unrecorded, Session.board)
  Session:Pause(true)
  local Paused = Session:Snapshot()
  if Session:Command(Command).ok then
    return Match3Failure.Reject("Tests/Match3InitializationLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Session:Snapshot(), Paused)
  Session:Cancel()
  if Session:Command(Command).ok then
    return Match3Failure.Reject("Tests/Match3InitializationLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local SourceLevel = Match3LevelRepository.Load("SeaFlagSource272")
  local Source = Match3Session.New(SourceLevel, Catalog)
  local SourceCounts = CountEntities(Source.board)
  if 3 ~= SourceCounts.SeaPenguin or 1 ~= SourceCounts.SeaSeal or 1 ~= SourceCounts.SeaBear or 16 ~= SourceCounts.Body then
    return Match3Failure.Reject("Tests/Match3InitializationLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 60 ~= SourceCounts.Ice or 25 ~= SourceCounts.Snow or 23 ~= Source.board.moves then
    return Match3Failure.Reject("Tests/Match3InitializationLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 5 ~= Source.board.initializationResults[1].count or 44 ~= SourceLevel.source.sourceCounts.SeaFlag then
    return Match3Failure.Reject("Tests/Match3InitializationLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Source.board), Catalog):Snapshot(), Source:Snapshot())
  local NoPenguinIce = Match3Util.Copy(Level)
  for RowIndex = 1, 2 do
    for ColumnIndex = 1, NoPenguinIce.cols do
      NoPenguinIce.cells[(RowIndex - 1) * NoPenguinIce.cols + ColumnIndex].ground = nil
    end
  end
  local InitiallyRescued = Match3Session.New(NoPenguinIce, Catalog)
  if 2 ~= InitiallyRescued.board.goals[1].progress or not not CountEntities(InitiallyRescued.board).SeaPenguin then
    return Match3Failure.Reject("Tests/Match3InitializationLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 4 ~= InitiallyRescued.board.initializationResults[1].count then
    return Match3Failure.Reject("Tests/Match3InitializationLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if InitiallyRescued.board.moves ~= Level.moves or 0 ~= InitiallyRescued.board.revision then
    return Match3Failure.Reject("Tests/Match3InitializationLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 0 ~= #InitiallyRescued.board.commands or InitiallyRescued.board.items.RocketH ~= Level.items.RocketH then
    return Match3Failure.Reject("Tests/Match3InitializationLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(InitiallyRescued.board), Catalog):Snapshot(), InitiallyRescued:Snapshot())
  local Raw = Match3BoardModel.New(Level)
  local RawEncoded = Match3Util.Encode(Raw)
  local bBodyCheckReached = false
  local FailingInitializationCatalog = {}
  
  function FailingInitializationCatalog.Get(Category, Id)
    if "Entities" == Category and "Body" == Id then
      bBodyCheckReached = true
      return Match3Failure.Reject("\230\181\139\232\175\149\239\188\154\229\136\157\229\167\139\229\140\150Body\230\143\144\228\186\164\229\144\142\229\189\146\229\177\158\230\160\161\233\170\140\229\164\177\232\180\165")
    end
    return Catalog.Get(Category, Id)
  end
  
  if Match3Failure.Try(Match3InitializationResolver.Apply, Raw, FailingInitializationCatalog) or not bBodyCheckReached then
    return Match3Failure.Reject("Tests/Match3InitializationLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(Raw), RawEncoded)
  local bIceHit = false
  local Ice = Catalog.Get("Entities", "Ice")
  local ObservedIce = Match3Util.Copy(Ice)
  
  function ObservedIce.Hit(RuleContext, Entity, Cell, HitRequest)
    bIceHit = true
    return Ice.Hit(RuleContext, Entity, Cell, HitRequest)
  end
  
  local FailingCatalog = {
    MechanismQueries = Catalog.MechanismQueries,
    MechanismRules = Catalog.MechanismRules
  }
  
  function FailingCatalog.Get(Category, Id)
    if "Entities" == Category and "Ice" == Id then
      return Match3Failure.Expose(ObservedIce)
    end
    if "Mechanisms" == Category and "Collector" == Id and bIceHit then
      return Match3Failure.Reject("\230\181\139\232\175\149\239\188\154\229\136\157\229\167\139\231\148\159\231\137\169\231\155\152\228\188\164\229\174\179\229\144\142\230\149\133\233\154\156")
    end
    return Catalog.Get(Category, Id)
  end
  
  local BeforeEncoded = Match3Util.Encode(Before)
  local FailedBoard, Failed = Match3CommandExecutor.Execute(Before, Command, FailingCatalog)
  if not bIceHit or Failed.ok or Failed.trace or FailedBoard ~= Before then
    return Match3Failure.Reject("Tests/Match3InitializationLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(Before), BeforeEncoded)
end

return Match3Failure.Expose(Match3InitializationLifecycleTests)
