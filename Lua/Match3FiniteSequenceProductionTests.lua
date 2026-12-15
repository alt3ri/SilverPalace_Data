local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3FiniteSequenceProducerRule = require(Match3ModulePath .. "Rules/Mechanisms/Match3FiniteSequenceProducerRule")
local Match3FiniteSequenceProductionTests = {}

function Match3FiniteSequenceProductionTests.Run(Catalog)
  local Rule = Catalog.Get("Mechanisms", "Producer")
  local Level = Match3LevelRepository.Load("FiniteSequenceDemo")
  local Producer = Match3Util.Copy(Level.producers["1,5"])
  Producer.cycleTimes = 2
  local State = {
    cursor = 1,
    counts = {}
  }
  local RuleContext = Match3Harness.Context(Match3Harness.Board(1, 1), Catalog)
  for _, ExpectedColor in ipairs({
    5,
    5,
    3,
    5,
    5,
    3
  }) do
    local Before = Match3Util.Encode(State)
    local Spec, QueueIndex = Rule.Choose(RuleContext, Producer, State)
    if Spec.color ~= ExpectedColor or Match3Util.Encode(State) ~= Before then
      return Match3Failure.Reject("\233\128\137\230\139\169\228\184\141\232\131\189\230\182\136\232\180\185\229\186\143\229\136\151")
    end
    Rule.Commit(Producer, State, QueueIndex)
    Match3FiniteSequenceProducerRule.Check(Producer, State)
  end
  if Rule.Choose(RuleContext, Producer, State) or 2 ~= State.completedCycles then
    return Match3Failure.Reject("Tests/Match3FiniteSequenceProductionTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(State.counts, {4, 2})
  local WaitingProducer = Match3Util.Copy(Producer)
  WaitingProducer.queue[1].aliveMax = 0
  local Waiting = {
    cursor = 1,
    counts = {}
  }
  if Rule.Choose(RuleContext, WaitingProducer, Waiting) or 1 ~= Waiting.cursor or next(Waiting.counts) ~= nil then
    return Match3Failure.Reject("\229\189\147\229\137\141\233\161\185\229\143\151\233\153\144\229\186\148\231\173\137\229\190\133\239\188\140\228\184\141\232\183\179\230\146\173\231\172\172\228\186\140\233\161\185")
  end
  WaitingProducer.queue[1].aliveMax = nil
  if 5 ~= Rule.Choose(RuleContext, WaitingProducer, Waiting).color then
    return Match3Failure.Reject("Tests/Match3FiniteSequenceProductionTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Field in ipairs({
    "cursor",
    "repeated",
    "completedCycles",
    "counts"
  }) do
    local Invalid = Match3Util.Copy(State)
    Invalid[Field] = "counts" == Field and {999, 2} or 99
    if Match3Failure.Try(Match3FiniteSequenceProducerRule.Check, Producer, Invalid) then
      return Match3Failure.Reject("\232\191\155\229\186\166\231\175\161\230\148\185\229\191\133\233\161\187\230\139\146\231\187\157")
    end
  end
  for _, InvalidValue in ipairs({
    0,
    -1,
    1.5,
    false,
    "2",
    10001
  }) do
    for _, Field in ipairs({
      "cycleTimes",
      "repeatCount"
    }) do
      local Invalid = Match3Util.Copy(Level)
      if "cycleTimes" == Field then
        Invalid.producers["1,5"].cycleTimes = InvalidValue
      else
        Invalid.producers["1,5"].queue[1].repeatCount = InvalidValue
      end
      if Match3Failure.Try(Match3LevelValidator.Check, Invalid, Catalog) then
        return Match3Failure.Reject("\230\156\137\233\153\144\229\186\143\229\136\151\229\143\130\230\149\176\229\191\133\233\161\187\231\178\190\231\161\174\230\160\161\233\170\140")
      end
    end
  end
  local Legacy = Match3Util.Copy(Level)
  Legacy.producers["1,5"].queuePolicy = nil
  if Match3Failure.Try(Match3LevelValidator.Check, Legacy, Catalog) then
    return Match3Failure.Reject("\230\151\167\231\173\150\231\149\165\228\184\141\233\157\153\233\187\152\230\142\165\229\143\151\230\156\137\233\153\144\229\186\143\229\136\151\229\173\151\230\174\181")
  end
  local Session = Match3Session.New(Level, Catalog)
  if Session.board.production then
    return Match3Failure.Reject("\229\155\186\229\174\154\229\136\157\231\155\152\228\184\141\230\182\136\232\128\151\230\156\137\233\153\144\229\186\143\229\136\151")
  end
  local Command = {
    kind = "item",
    item = "Hammer",
    r = 1,
    c = 5
  }
  local Config = Match3ConfigLoader.Load()
  for CommandIndex, ExpectedColor in ipairs({
    5,
    5,
    3
  }) do
    local Before = Session:Snapshot()
    local Result = Session:Command(Command)
    if not Result.ok then
      return Match3Failure.Reject(Result.reason)
    end
    if Session.board.cells[5].content.color ~= ExpectedColor then
      return Match3Failure.Reject("Tests/Match3FiniteSequenceProductionTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Session.board.moves ~= Level.moves or Session.board.items.Hammer ~= Level.items.Hammer - CommandIndex then
      return Match3Failure.Reject("Tests/Match3FiniteSequenceProductionTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local Plan = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "FiniteSequence", CommandIndex)
    local SpawnId
    for _, Event in ipairs(Result.events) do
      if Event.kind == "spawned" and 1 == Event.r and 5 == Event.c then
        if SpawnId then
          return Match3Failure.Reject("\232\175\165\230\156\128\229\176\143\229\145\189\228\187\164\229\191\133\233\161\187\229\143\170\229\156\168\231\148\159\228\186\167\229\143\163\230\138\149\230\148\190\228\184\128\230\172\161")
        end
        SpawnId = Event.id
      end
    end
    local bBirth = false
    for _, Node in ipairs(Plan.nodes) do
      if Node.entityId == SpawnId then
        bBirth = nil ~= Node.birth and Node.birth > 0
      end
    end
    if not (SpawnId and bBirth) or not (#Plan.tracks > 0) then
      return Match3Failure.Reject("\231\156\159\229\174\158\229\135\186\231\148\159\229\191\133\233\161\187\232\191\155\229\133\165\229\183\178\230\156\137\232\161\168\231\142\176\232\128\140\228\184\141\230\152\175\229\143\170\230\141\162\230\156\128\231\187\136\231\155\152\233\157\162")
    end
    local WithoutTrace, Unrecorded = Match3CommandExecutor.Execute(Before, Command, Catalog, false)
    if not Unrecorded.ok or not not Unrecorded.trace then
      return Match3Failure.Reject("Tests/Match3FiniteSequenceProductionTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3Harness.Eq(WithoutTrace, Session.board, "Trace\229\188\128\229\133\179\228\184\141\232\131\189\230\148\185\231\148\159\228\186\167\230\136\150\233\154\143\230\156\186")
  end
  local Exhausted = Match3Util.Copy(Session.board.production["1,5"])
  local Fourth = Session:Command(Command)
  if not Fourth.ok then
    return Match3Failure.Reject(Fourth.reason)
  end
  Match3Harness.Eq(Session.board.production["1,5"], Exhausted, "\232\128\151\229\176\189\229\144\142\230\153\174\233\128\154\232\161\165\230\163\139\228\184\141\229\134\141\230\142\168\232\191\155\230\136\150\229\164\141\230\180\187\229\186\143\229\136\151")
  local Authority = Match3Util.Encode(Session.board)
  if Session:Command({
    kind = "swap",
    r = 1,
    c = 5,
    tr = 5,
    tc = 5
  }).ok then
    return Match3Failure.Reject("Tests/Match3FiniteSequenceProductionTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Session.board) ~= Authority then
    return Match3Failure.Reject("Tests/Match3FiniteSequenceProductionTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
  local OriginalGoal = Catalog.Get("Goals", "AnimalCollect")
  local FailureGoal = Match3Util.Copy(OriginalGoal)
  local bObserved = false
  
  function FailureGoal.Count(Definition, Event)
    if Event.kind == "spawned" then
      bObserved = true
      return Match3Failure.Reject("ExpectedFiniteSequenceSpawnFailure")
    end
    return OriginalGoal.Count(Definition, Event)
  end
  
  local FailureCatalog = setmetatable({}, {__index = Catalog})
  
  function FailureCatalog.Get(Category, Id)
    if "Goals" == Category and "AnimalCollect" == Id then
      return Match3Failure.Expose(FailureGoal)
    end
    return Catalog.Get(Category, Id)
  end
  
  local Fresh = Match3Session.New(Level, Catalog):Snapshot()
  local FreshAuthority = Match3Util.Encode(Fresh)
  local RolledBack, Failure = Match3CommandExecutor.Execute(Fresh, Command, FailureCatalog)
  if not bObserved or Failure.ok or RolledBack ~= Fresh or Failure.trace or 0 ~= #Failure.events then
    return Match3Failure.Reject("Tests/Match3FiniteSequenceProductionTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Failure.reason:find("ExpectedFiniteSequenceSpawnFailure", 1, true) then
    return Match3Failure.Reject("Tests/Match3FiniteSequenceProductionTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Fresh) ~= FreshAuthority then
    return Match3Failure.Reject("Tests/Match3FiniteSequenceProductionTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3BoardModel.Check(Session.board, Catalog) then
    return Match3Failure.Reject("Tests/Match3FiniteSequenceProductionTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3Failure.Expose(Match3FiniteSequenceProductionTests)
