local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3FootprintFixtures = require(Match3ModulePath .. "Tests/Match3FootprintFixtures")
local Match3Footprint = require(Match3ModulePath .. "Core/Match3Footprint")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3ResolveTrace = require(Match3ModulePath .. "Core/Match3ResolveTrace")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3FootprintLifecycleTests = {}

local function CheckInvalidLayouts(Catalog)
  local Level = Match3FootprintFixtures.Level(Catalog, "SeaBear", nil, 1)
  local HeadIndex, BodyIndex = Level.cols + 2, Level.cols + 3
  for _, Mutation in ipairs({
    "missing",
    "hole",
    "wrongHead",
    "extra",
    "bounds",
    "slot",
    "goal",
    "cycle"
  }) do
    local Invalid = Match3Util.Copy(Level)
    if "missing" == Mutation then
      Invalid.cells[BodyIndex].underlay = nil
    elseif "hole" == Mutation then
      Invalid.cells[BodyIndex] = {hole = true}
    elseif "wrongHead" == Mutation then
      Invalid.cells[BodyIndex].underlay.headPos.r = 1
    elseif "extra" == Mutation then
      Invalid.cells[1].underlay = {
        type = "Body",
        headItemType = "SeaBear",
        headPos = {r = 2, c = 2}
      }
    elseif "bounds" == Mutation then
      Invalid.cells[HeadIndex].underlay = nil
      Invalid.cells[#Invalid.cells].underlay = {type = "SeaBear"}
    elseif "slot" == Mutation then
      Invalid.cells[BodyIndex].content = Invalid.cells[BodyIndex].underlay
      Invalid.cells[BodyIndex].underlay = nil
    elseif "goal" == Mutation then
      Invalid.goals[1].type = "Ice"
    else
      Invalid.cells[BodyIndex].underlay.headItemType = "Body"
    end
    if Match3Failure.Try(Match3Session.New, Invalid, Catalog) then
      return Match3Failure.Reject("\233\148\153\232\175\175\230\139\147\230\137\145\230\156\170\230\139\146\231\187\157\239\188\154" .. Mutation)
    end
  end
  local Board = Match3BoardModel.New(Level)
  Board.cells[BodyIndex].underlay.id = Board.cells[HeadIndex].underlay.id
  if Match3Failure.Try(Match3BoardModel.Check, Board, Catalog) then
    return Match3Failure.Reject("\230\150\176\229\177\130\228\185\159\229\191\133\233\161\187\230\163\128\230\159\165\233\135\141\229\164\141\232\186\171\228\187\189")
  end
end

local function CheckAllPresentations(Catalog, Config)
  for _, Example in ipairs({
    {
      Type = "SeaBear",
      Width = 3,
      Height = 3
    },
    {
      Type = "SeaPenguin",
      Width = 1,
      Height = 2
    },
    {
      Type = "SeaPenguin",
      State = 10,
      Width = 2,
      Height = 1
    },
    {
      Type = "SeaSeal",
      Width = 3,
      Height = 2
    },
    {
      Type = "SeaSeal",
      State = 10,
      Width = 2,
      Height = 3
    }
  }) do
    local Board = Match3BoardModel.New(Match3FootprintFixtures.Level(Catalog, Example.Type, Example.State, nil))
    local Before = Match3Util.Copy(Board)
    local Cell = Match3BoardModel.Get(Board, 2, 2)
    local HeadId = Cell.underlay.id
    local Parts = Match3Footprint.Parts(Board, 2, 2, "underlay", Catalog)
    Match3ResolveTrace.Begin(Board, {
      kind = "technical-rescue"
    })
    Match3Harness.Hit(Board, Catalog, function(RuleContext)
      return Catalog.Get("Entities", Example.Type).Stable(RuleContext, Cell.underlay, Cell)
    end)
    local Trace = Match3ResolveTrace.Finish(Board, true)
    local Encoded = Match3Util.Encode(Board)
    local Plan = Match3PresentationPlan.Build(Board, Before, Trace, Config, "shape", 1)
    local RescueEffects, BodyVisuals = 0, 0
    for _, Node in ipairs(Plan.nodes) do
      if Node.entityId == HeadId then
        Match3Harness.Eq(Node.size, {
          Example.Width,
          Example.Height
        })
        if 1 ~= Node.layer or Node.bDraggable or not not Node.bPointerTarget then
          return Match3Failure.Reject("Tests/Match3FootprintLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
      end
      if Node.styleSource == "Obstacle.Body" then
        if 0 ~= Node.color[4] or Node.bPointerTarget or not not Node.bDraggable then
          return Match3Failure.Reject("Tests/Match3FootprintLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        BodyVisuals = BodyVisuals + 1
      end
    end
    for _, Effect in ipairs(Plan.effects) do
      if Effect.effectId == Example.Type .. "Rescue" then
        RescueEffects = RescueEffects + 1
        Match3Harness.Eq(Effect.size, {
          Example.Width,
          Example.Height
        })
        Match3Harness.Eq(Effect.position, {
          1 + Example.Width * 0.5,
          1 + Example.Height * 0.5
        })
      end
    end
    if 1 ~= RescueEffects or BodyVisuals ~= #Parts - 1 then
      return Match3Failure.Reject("Tests/Match3FootprintLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if #Trace.Records[1].Changes ~= #Parts then
      return Match3Failure.Reject("\229\144\140\228\184\128\229\142\159\229\173\144\232\174\176\229\189\149\229\191\133\233\161\187\229\144\171\229\164\180\233\131\168\229\146\140\229\133\168\233\131\168Body")
    end
    local Disabled = Match3Util.Copy(Config)
    Disabled.DecorationDensity = 0
    local Basic = Match3PresentationPlan.Build(Board, Before, Trace, Disabled, "no-decoration", 1)
    if 0 ~= #Basic.effects or not (#Basic.tracks > 0) then
      return Match3Failure.Reject("Tests/Match3FootprintLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3Harness.Eq(Match3Util.Encode(Board), Encoded)
  end
end

function Match3FootprintLifecycleTests.Run(Catalog)
  CheckInvalidLayouts(Catalog)
  local Config = Match3ConfigLoader.Load()
  CheckAllPresentations(Catalog, Config)
  local Session = Match3Session.New(Match3LevelRepository.Load("SeaRescueDemo"), Catalog)
  local Before = Session:Snapshot()
  local Command = {
    kind = "item",
    item = "RocketV",
    r = 1,
    c = 5
  }
  local Result = Session:Command(Command)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  local RescueCount = 0
  for _, Event in ipairs(Result.events) do
    RescueCount = RescueCount + (Event.kind == "rescued" and 1 or 0)
  end
  if 1 ~= RescueCount or 1 ~= Session.board.goals[2].progress or Session.board.moves ~= Before.moves then
    return Match3Failure.Reject("Tests/Match3FootprintLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Plan = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "sea", 1)
  if not (Plan.duration > 0) or not (#Plan.tracks > 0) then
    return Match3Failure.Reject("Tests/Match3FootprintLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Unrecorded, UnrecordedResult = Match3CommandExecutor.Execute(Before, Command, Catalog, false)
  if not UnrecordedResult.ok or not not UnrecordedResult.trace then
    return Match3Failure.Reject("Tests/Match3FootprintLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Unrecorded, Session.board, "\232\174\176\229\189\149\229\188\128\229\133\179\228\184\141\230\148\185\229\143\152\230\149\145\230\143\180\231\187\147\230\158\156")
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
  local InitialLevel = Match3FootprintFixtures.Level(Catalog, "SeaPenguin", nil, nil)
  local Initial = Match3Session.New(InitialLevel, Catalog).board
  if 1 ~= Initial.goals[1].progress or not not Match3BoardModel.Get(Initial, 2, 2).underlay then
    return Match3Failure.Reject("Tests/Match3FootprintLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 0 ~= #Initial.commands or 0 ~= Initial.revision or 10 ~= Initial.moves or 0 ~= Initial.score then
    return Match3Failure.Reject("Tests/Match3FootprintLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  InitialLevel.goals[1].count = 1
  local InitialWin = Match3Session.New(InitialLevel, Catalog).board
  if InitialWin.status ~= "won" or 0 ~= InitialWin.moves or 0 ~= #InitialWin.commands then
    return Match3Failure.Reject("Tests/Match3FootprintLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local bRescueRequested = false
  local OriginalRule = Catalog.Get("Entities", "SeaPenguin")
  local ObservedRule = Match3Util.Copy(OriginalRule)
  
  function ObservedRule.Stable(RuleContext, Entity, Cell)
    local Requests = OriginalRule.Stable(RuleContext, Entity, Cell)
    bRescueRequested = bRescueRequested or #Requests > 0
    return Requests
  end
  
  local FailingCatalog = {
    MechanismQueries = Catalog.MechanismQueries
  }
  
  function FailingCatalog.Get(Category, Id)
    if "Entities" == Category and "SeaPenguin" == Id then
      return Match3Failure.Expose(ObservedRule)
    end
    if "Mechanisms" == Category and "Collector" == Id and bRescueRequested then
      return Match3Failure.Reject("\230\181\139\232\175\149\239\188\154\230\149\180\229\157\151\230\149\145\230\143\180\229\144\142\233\135\141\229\138\155\229\164\177\232\180\165")
    end
    return Catalog.Get(Category, Id)
  end
  
  local EncodedBefore = Match3Util.Encode(Before)
  local FailedBoard, FailedResult = Match3CommandExecutor.Execute(Before, Command, FailingCatalog)
  if not bRescueRequested or FailedResult.ok or FailedResult.trace or FailedBoard ~= Before then
    return Match3Failure.Reject("Tests/Match3FootprintLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(Before), EncodedBefore)
  local SourceSession = Match3Session.New(Match3LevelRepository.Load("SeaSource256"), Catalog)
  local Counts = {}
  for _, Cell in ipairs(SourceSession.board.cells) do
    for _, Slot in ipairs({
      "content",
      "ground",
      "underlay"
    }) do
      local Entity = Cell[Slot]
      if Entity then
        Counts[Entity.type] = (Counts[Entity.type] or 0) + 1
      end
    end
  end
  Match3Harness.Eq(Counts, {
    Animal = 49,
    Ice = 49,
    Body = 39,
    SeaBear = 2,
    SeaPenguin = 3,
    SeaSeal = 4
  })
  Match3LevelValidator.Check(SourceSession.board.level, Catalog)
  if not SourceSession:Command({
    kind = "item",
    item = "RocketV",
    r = 2,
    c = 5
  }).ok then
    return Match3Failure.Reject("Tests/Match3FootprintLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not (SourceSession.board.goals[1].progress >= 1) then
    return Match3Failure.Reject("Tests/Match3FootprintLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Overrides in ipairs({
    {
      Bindings = {
        EntityFeedbackEffectBindings = {
          Snow = {
            ClearEffectId = "SeaBearRescue"
          }
        }
      }
    },
    {
      Bindings = {
        SpecialEffectBindings = {
          LineV = {
            ActivateEffectId = "SeaBearRescue"
          }
        }
      }
    }
  }) do
    if Match3Failure.Try(Match3ConfigLoader.Load, {LevelOverrides = Overrides}) then
      return Match3Failure.Reject("Tests/Match3FootprintLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local OffsetConfig = Match3Util.Copy(Config)
  for _, Style in pairs(OffsetConfig.GemStyles) do
    Style.OffsetCells = {1.2, -0.4}
  end
  local InvalidSwap = Match3PresentationPlan.BuildInvalidSwap(Before, {
    kind = "swap",
    r = 7,
    c = 1,
    tr = 7,
    tc = 2
  }, OffsetConfig, "offset", 2)
  if not InvalidSwap or 4 ~= #InvalidSwap.tracks then
    return Match3Failure.Reject("\229\155\158\229\188\185\229\145\189\228\184\173\229\191\133\233\161\187\228\190\157\232\181\150\229\155\186\229\174\154cell/bDraggable\239\188\140\228\184\141\228\190\157\232\181\150\229\177\130\229\143\183\230\136\150\229\155\190\229\189\162\229\129\143\231\167\187")
  end
end

return Match3Failure.Expose(Match3FootprintLifecycleTests)
