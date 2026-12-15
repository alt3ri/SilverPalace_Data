local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Fixtures = require(Match3ModulePath .. "Tests/Match3SnowMonsterFixtures")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3Context = require(Match3ModulePath .. "Core/Match3Context")
local Match3DamageResolver = require(Match3ModulePath .. "Core/Match3DamageResolver")
local Match3FootprintAbilityResolver = require(Match3ModulePath .. "Core/Match3FootprintAbilityResolver")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3SnowMonsterLifecycleTests = {}

local function CountEvents(Board, Kind)
  local Count = 0
  for _, Event in ipairs(Board.events) do
    if Event.kind == Kind and Event.type == "SnowMonster" then
      Count = Count + 1
    end
  end
  return Count
end

local function SkillAttacks(Trace)
  local Attacks = {}
  for _, Record in ipairs(Trace.Records) do
    if Record.Kind == "attack" and Record.Details.BindingKind == "entity" and Record.Details.BindingId == "SnowMonster" then
      Attacks[#Attacks + 1] = Record
    end
  end
  return Attacks
end

function Match3SnowMonsterLifecycleTests.Run(Catalog)
  local Level = Match3Fixtures.Level()
  local Session = Match3Session.New(Level, Catalog)
  local Config = Match3ConfigLoader.Load()
  local Initial = Session:Snapshot()
  local InitialPacket = Match3PresentationPlan.Build(Initial, nil, nil, Config, "snow-monster", 0)
  local PartIds = {}
  for _, Position in ipairs({
    {3, 3},
    {3, 4},
    {4, 3},
    {4, 4}
  }) do
    PartIds[Match3BoardModel.Get(Initial, Position[1], Position[2]).content.id] = true
  end
  local PartNodes = 0
  for _, Node in ipairs(InitialPacket.nodes) do
    if PartIds[Node.entityId] then
      PartNodes = PartNodes + 1
      if not (Node.bPointerTarget and not Node.bDraggable and Node.size[1] < 1) or not (Node.size[2] < 1) then
        return Match3Failure.Reject("Tests/Match3SnowMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  if 4 ~= PartNodes then
    return Match3Failure.Reject("\229\155\155\228\184\170\229\174\158\233\153\133\230\160\188\229\191\133\233\161\187\230\156\137\231\139\172\231\171\139\229\143\175\232\167\129\232\138\130\231\130\185\232\128\140\233\157\158\233\128\143\230\152\142Body")
  end
  local Commands = {
    {
      kind = "item",
      item = "Hammer",
      r = 3,
      c = 3
    },
    {
      kind = "item",
      item = "Hammer",
      r = 3,
      c = 4
    },
    {
      kind = "item",
      item = "Hammer",
      r = 4,
      c = 3
    },
    {
      kind = "item",
      item = "Hammer",
      r = 4,
      c = 4
    }
  }
  local Before, Result
  for Index, Command in ipairs(Commands) do
    Before = Session:Snapshot()
    Result = Session:Command(Command)
    if not Result.ok then
      return Match3Failure.Reject(Result.reason)
    end
    if Index < 4 then
      if 0 ~= CountEvents(Session.board, "reacted") or 1 ~= CountEvents(Session.board, "damaged") then
        return Match3Failure.Reject("Tests/Match3SnowMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if Match3BoardModel.Get(Session.board, 3, 3).content.type ~= "SnowMonster" then
        return Match3Failure.Reject("Tests/Match3SnowMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "snow-monster", Index)
      local BreakCount = 0
      for _, Effect in ipairs(Packet.effects) do
        if Effect.effectId == "SnowMonsterBreak" then
          BreakCount = BreakCount + 1
          if Effect.position[1] ~= Command.c - 0.5 or Effect.position[2] ~= Command.r - 0.5 then
            return Match3Failure.Reject("Tests/Match3SnowMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
          end
          if not (Effect.delay >= 0.134999) then
            return Match3Failure.Reject("\229\134\176\233\148\165\231\160\180\229\157\143\228\184\141\229\190\151\230\151\169\228\186\142\231\156\159\229\174\158\233\148\164\229\173\144\229\145\189\228\184\173")
          end
        end
      end
      if 1 ~= BreakCount then
        return Match3Failure.Reject("\229\174\158\233\153\133Body\228\184\142\229\164\180\233\131\168\229\157\135\233\161\187\230\182\136\232\180\185\229\144\140\228\184\128\231\139\172\231\171\139Break\231\187\145\229\174\154")
      end
    end
  end
  if 1 ~= CountEvents(Session.board, "reacted") or 1 ~= CountEvents(Session.board, "removed") then
    return Match3Failure.Reject("Tests/Match3SnowMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 1 ~= Session.board.goals[2].progress or Session.board.moves ~= Initial.moves or Session.board.items.Hammer ~= Initial.items.Hammer - 4 then
    return Match3Failure.Reject("Tests/Match3SnowMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Attacks = SkillAttacks(Result.trace)
  if 4 ~= #Attacks then
    return Match3Failure.Reject("\229\141\149\229\143\170\229\191\133\233\161\187\229\155\155\230\172\161\231\156\159\229\174\158\231\159\169\229\189\162\230\148\187\229\135\187\239\188\140\228\184\141\230\152\175\229\155\155\228\184\170\231\186\175\232\163\133\233\165\176\230\149\136\230\158\156")
  end
  for _, Attack in ipairs(Attacks) do
    if 6 ~= #Attack.Details.Cells then
      return Match3Failure.Reject("Tests/Match3SnowMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local First = Attack.Details.Cells[1]
    for Index, Cell in ipairs(Attack.Details.Cells) do
      if Cell.r ~= First.r + math.floor((Index - 1) / 3) or Cell.c ~= First.c + (Index - 1) % 3 then
        return Match3Failure.Reject("Tests/Match3SnowMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "snow-monster", 4)
  local ReleaseCount = 0
  for _, Effect in ipairs(Packet.effects) do
    ReleaseCount = ReleaseCount + (Effect.effectId == "SnowMonsterRelease" and 1 or 0)
  end
  if 4 ~= ReleaseCount then
    return Match3Failure.Reject("Tests/Match3SnowMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Encoded = Match3Util.Encode(Session.board)
  local Disabled = Match3Util.Copy(Config)
  Disabled.DecorationDensity = 0
  local Basic = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Disabled, "snow-monster", 4)
  if not (0 == #Basic.effects and #Basic.tracks > 0) or Match3Util.Encode(Session.board) ~= Encoded then
    return Match3Failure.Reject("Tests/Match3SnowMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
  local NoTrace = Match3Session.New(Level, Catalog)
  for _, Command in ipairs(Commands) do
    local NewBoard, NoTraceResult = Match3CommandExecutor.Execute(NoTrace.board, Command, Catalog, false)
    if not NoTraceResult.ok or not not NoTraceResult.trace then
      return Match3Failure.Reject("Tests/Match3SnowMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    NoTrace.board = NewBoard
  end
  Match3Harness.Eq(NoTrace:Snapshot(), Session:Snapshot())
  local Joint = Match3Session.New(Match3Fixtures.Level(true), Catalog)
  if not Joint:Command({
    kind = "item",
    item = "RocketH",
    r = 3,
    c = 1
  }).ok then
    return Match3Failure.Reject("Tests/Match3SnowMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local JointBefore = Joint:Snapshot()
  local JointResult = Joint:Command({
    kind = "item",
    item = "RocketH",
    r = 4,
    c = 1
  })
  if not JointResult.ok then
    return Match3Failure.Reject(JointResult.reason)
  end
  if 2 ~= CountEvents(Joint.board, "reacted") or 2 ~= CountEvents(Joint.board, "removed") then
    return Match3Failure.Reject("Tests/Match3SnowMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local JointAttacks = SkillAttacks(JointResult.trace)
  if 1 ~= #JointAttacks or #JointAttacks[1].Details.Cells ~= Joint.board.rows * Joint.board.cols then
    return Match3Failure.Reject("\229\144\140\230\137\185\228\184\164\229\143\170\229\186\148\228\184\128\228\187\189\229\133\168\231\155\152\230\148\187\229\135\187\239\188\140\228\184\141\232\131\189\229\144\132\232\135\170\229\155\155\230\172\161")
  end
  if Joint.board.rng.state ~= JointBefore.rng.state then
    return Match3Failure.Reject("\232\129\148\229\144\136\229\133\168\229\177\143\228\184\141\230\182\136\232\180\185\229\140\186\229\159\159\233\128\137\231\130\185\233\154\143\230\156\186")
  end
  if 2 ~= Joint.board.goals[2].progress then
    return Match3Failure.Reject("Tests/Match3SnowMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local ReadyBoard = Match3BoardModel.New(Level)
  local ReadyContext = Match3Context.New(ReadyBoard, Catalog)
  Match3DamageResolver.Apply(ReadyBoard, Catalog, ReadyContext, ReadyContext:Attack({
    {r = 3, c = 3},
    {r = 3, c = 4},
    {r = 4, c = 3},
    {r = 4, c = 4}
  }, "special"), Match3DamageResolver.NewRuntime())
  local HeadCell = Match3BoardModel.Get(ReadyBoard, 3, 3)
  local Request = Catalog.Get("Entities", "SnowMonster").Stable(ReadyContext, HeadCell.content, HeadCell)[1]
  local Stale = Match3Util.Copy(Request)
  Stale.sources[1].parts[2].id = 99999
  local ReadyBytes = Match3Util.Encode(ReadyBoard)
  if 0 ~= #Match3FootprintAbilityResolver.Apply(ReadyBoard, Catalog, ReadyContext, Stale) or Match3Util.Encode(ReadyBoard) ~= ReadyBytes then
    return Match3Failure.Reject("Tests/Match3SnowMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local bRemovedBeforeFailure = false
  local FailingAbility = Match3Util.Copy(Catalog.Get("Abilities", "AreaVolley"))
  
  function FailingAbility.Build(RuleContext, Entity, Origin, Parameters)
    bRemovedBeforeFailure = RuleContext:Get(Origin.r, Origin.c).content == nil
    return Match3Failure.Reject("\230\181\139\232\175\149\239\188\154\233\155\170\230\128\170\229\183\178\229\142\159\229\173\144\233\128\128\229\135\186\229\144\142\231\154\132\230\138\128\232\131\189\230\149\133\233\154\156")
  end
  
  local Proxy = {
    MechanismQueries = Catalog.MechanismQueries,
    MechanismRules = Catalog.MechanismRules
  }
  
  function Proxy.Get(Category, Id)
    if "Abilities" == Category and "AreaVolley" == Id then
      return Match3Failure.Expose(FailingAbility)
    end
    return Catalog.Get(Category, Id)
  end
  
  local FailureBefore = Before
  local FailureBytes = Match3Util.Encode(FailureBefore)
  local Unchanged, Failed = Match3CommandExecutor.Execute(FailureBefore, Commands[4], Proxy)
  if not bRemovedBeforeFailure or Failed.ok or Failed.trace or Unchanged ~= FailureBefore then
    return Match3Failure.Reject("Tests/Match3SnowMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(FailureBefore) ~= FailureBytes then
    return Match3Failure.Reject("Tests/Match3SnowMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local bReachedRandomAttack = false
  local OriginalAnimal = Catalog.Get("Entities", "Animal")
  local FailingAnimal = Match3Util.Copy(OriginalAnimal)
  
  function FailingAnimal.Hit(RuleContext, Entity, Cell, HitRequest)
    if HitRequest.source == "entity" then
      bReachedRandomAttack = true
      return Match3Failure.Reject("\230\181\139\232\175\149\239\188\154\231\159\169\229\189\162\233\154\143\230\156\186\229\183\178\230\182\136\232\180\185\228\184\148\230\157\165\230\186\144\229\183\178\233\128\128\229\135\186\229\144\142\229\143\151\229\135\187\230\149\133\233\154\156")
    end
    return OriginalAnimal.Hit(RuleContext, Entity, Cell, HitRequest)
  end
  
  local RandomFailureCatalog = {
    MechanismQueries = Catalog.MechanismQueries,
    MechanismRules = Catalog.MechanismRules
  }
  
  function RandomFailureCatalog.Get(Category, Id)
    if "Entities" == Category and "Animal" == Id then
      return Match3Failure.Expose(FailingAnimal)
    end
    return Catalog.Get(Category, Id)
  end
  
  local RandomUnchanged, RandomFailed = Match3CommandExecutor.Execute(FailureBefore, Commands[4], RandomFailureCatalog)
  if not bReachedRandomAttack or RandomFailed.ok or RandomFailed.trace or RandomUnchanged ~= FailureBefore then
    return Match3Failure.Reject("Tests/Match3SnowMonsterLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(FailureBefore) ~= FailureBytes then
    return Match3Failure.Reject("\229\177\128\233\131\168\233\154\143\230\156\186\229\183\178\230\182\136\232\180\185\228\185\159\229\191\133\233\161\187\229\174\140\230\149\180\229\155\158\230\187\154")
  end
end

return Match3Failure.Expose(Match3SnowMonsterLifecycleTests)
