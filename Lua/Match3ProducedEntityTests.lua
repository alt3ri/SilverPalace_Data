local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Random = require(Match3ModulePath .. "Core/Match3Random")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")
local Match3GravityResolver = require(Match3ModulePath .. "Core/Match3GravityResolver")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3ProducerColorSelectionRule = require(Match3ModulePath .. "Rules/Mechanisms/Match3ProducerColorSelectionRule")
local Match3ProducedEntityTests = {}

local function CheckInvalidRecipes(Catalog, Level)
  local InvalidRecipes = {
    {
      entity = {type = "Animal", color = 1},
      useLevelColors = true
    },
    {
      entity = {type = "Animal"},
      useLevelColors = "true"
    },
    {
      entity = {type = "Coin"},
      useLevelColors = true
    },
    {
      entity = {type = "Animal"},
      useLevelColors = true,
      colorWeights = {
        1,
        1,
        1,
        1,
        1,
        1
      }
    },
    {
      entity = {type = "Animal"},
      colorWeights = {
        0,
        0,
        0,
        0,
        0,
        0
      }
    },
    {
      entity = {type = "Animal"},
      colorWeights = {
        1,
        1,
        1,
        1,
        1
      }
    },
    {
      entity = {type = "Animal"},
      colorWeights = {
        1,
        1,
        1,
        1,
        1,
        0.5
      }
    },
    {
      entity = {type = "Animal"},
      colorWeights = {
        1,
        1,
        1,
        1,
        1,
        -1
      }
    },
    {
      entity = {type = "Animal"},
      colorWeights = {
        1,
        1,
        1,
        1,
        1,
        10001
      }
    },
    {
      entity = {type = "Animal"},
      colorWeights = {
        [1] = 1,
        [3] = 1,
        [6] = 1
      }
    },
    {
      entity = {type = "Animal", useLevelColors = true},
      useLevelColors = true
    },
    {
      entity = {type = "Animal"},
      useLevelColours = true
    },
    {
      entity = {type = "Snow", hp = 1}
    },
    {
      entity = {
        type = "SpecialBox",
        hp = 3,
        itemBuilders = {
          {
            weight = 1,
            entity = {type = "SugarJar", hp = 4}
          }
        }
      }
    }
  }
  for _, Recipe in ipairs(InvalidRecipes) do
    local InvalidLevel = Match3Util.Copy(Level)
    InvalidLevel.producers["1,1"].queue = {Recipe}
    if Match3Failure.Try(Match3LevelValidator.Check, InvalidLevel, Catalog) then
      return Match3Failure.Reject("\231\148\159\228\186\167\233\133\141\230\150\185\229\191\133\233\161\187\229\174\140\230\149\180\230\139\146\231\187\157\233\157\158\230\179\149\229\173\151\230\174\181/\229\181\140\229\165\151\229\174\158\228\189\147")
    end
  end
end

local function CheckColorSelection(Catalog)
  local Recipe = {
    entity = {type = "Animal", special = "Bomb"},
    colorWeights = {
      0,
      2,
      0,
      0,
      5,
      0
    }
  }
  local RecipeBefore = Match3Util.Encode(Recipe)
  local Probe = Match3ProducerColorSelectionRule.Validate(Recipe, Catalog)
  if 1 ~= Probe.color or Recipe.entity.color ~= nil then
    return Match3Failure.Reject("Tests/Match3ProducedEntityTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for Seed = 1, 32 do
    local Board = Match3Harness.Board(1, 1)
    Board.rng = Match3Random.New(Seed)
    local ExpectedRandom = Match3Util.Copy(Board.rng)
    for _ = 1, 10 do
      local ExpectedColor = Match3Random.Index(ExpectedRandom, 7) <= 2 and 2 or 5
      local Produced = Match3ProducerColorSelectionRule.Resolve(Board, Recipe, Catalog)
      if Produced.color ~= ExpectedColor or Produced.special ~= "Bomb" then
        return Match3Failure.Reject("Tests/Match3ProducedEntityTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      Match3Harness.Eq(Board.rng, ExpectedRandom, "\229\138\168\230\128\129\233\133\141\230\150\185\230\175\143\230\172\161\229\143\170\230\182\136\232\180\185\228\184\128\230\172\161\229\174\140\230\149\180\229\138\160\230\157\131\230\138\189\230\160\183")
      Produced.color = 6
    end
  end
  local Board = Match3Harness.Board(1, 1)
  Board.level.colorWeights = {
    0,
    0,
    0,
    0,
    0,
    1
  }
  local LevelRecipe = {
    entity = {type = "Animal", special = "LineV"},
    useLevelColors = true
  }
  if 6 ~= Match3ProducerColorSelectionRule.Resolve(Board, LevelRecipe, Catalog).color then
    return Match3Failure.Reject("Tests/Match3ProducedEntityTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local RandomBefore = Match3Util.Encode(Board.rng)
  for _, Entity in ipairs({
    {type = "Coin"},
    {type = "Pod"},
    {
      type = "Missile",
      hp = 3,
      attackCount = 1
    },
    {type = "SugarJar", hp = 3},
    {
      type = "Animal",
      color = 1,
      special = "Bird"
    }
  }) do
    local StaticRecipe = {entity = Entity}
    Match3ProducerColorSelectionRule.Validate(StaticRecipe, Catalog)
    Match3Harness.Eq(Match3ProducerColorSelectionRule.Resolve(Board, StaticRecipe, Catalog), Entity)
  end
  if Match3Util.Encode(Board.rng) ~= RandomBefore then
    return Match3Failure.Reject("\233\157\153\230\128\129\233\154\156\231\162\141\229\146\140\233\184\159\232\189\189\228\189\147\232\137\178\228\184\141\232\131\189\233\162\157\229\164\150\230\182\136\232\128\151\233\128\137\232\137\178\233\154\143\230\156\186")
  end
  if Match3Util.Encode(Recipe) ~= RecipeBefore or LevelRecipe.entity.color ~= nil then
    return Match3Failure.Reject("Tests/Match3ProducedEntityTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

local function CheckWaiting(Catalog, Level)
  local Board = Match3Session.New(Level, Catalog):Snapshot()
  local RuleContext = Match3Harness.Context(Board, Catalog)
  local ProducerRule = Catalog.Get("Mechanisms", "Producer")
  local State = {
    cursor = 1,
    counts = {}
  }
  local Before = Match3Util.Encode(Board)
  for _ = 1, 4 do
    local Spec = ProducerRule.Choose(RuleContext, Level.producers["1,1"], State)
    if Spec.special ~= "LineH" or Spec.color ~= nil or 1 ~= State.cursor or nil ~= next(State.counts) then
      return Match3Failure.Reject("Tests/Match3ProducedEntityTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  if Match3Util.Encode(Board) ~= Before then
    return Match3Failure.Reject("Tests/Match3ProducedEntityTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3GravityResolver.Resolve(Board, Catalog, RuleContext) then
    return Match3Failure.Reject("\230\187\161\231\155\152\228\184\141\232\131\189\233\162\157\229\164\150\231\148\159\228\186\167")
  end
  if nil ~= next(Board.production) or not Match3Util.Equal(Board.rng, Match3Session.New(Level, Catalog).board.rng) then
    return Match3Failure.Reject("Tests/Match3ProducedEntityTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local WaitingLevel = Match3Util.Copy(Level)
  WaitingLevel.producers["1,1"].queue[1].aliveMax = 0
  local WaitingBoard = Match3Session.New(WaitingLevel, Catalog):Snapshot()
  local OrdinaryBoard = Match3Util.Copy(WaitingBoard)
  WaitingBoard.cells[1].content, OrdinaryBoard.cells[1].content = nil, nil
  OrdinaryBoard.level.producers = {}
  Match3GravityResolver.Resolve(WaitingBoard, Catalog, Match3Harness.Context(WaitingBoard, Catalog))
  Match3GravityResolver.Resolve(OrdinaryBoard, Catalog, Match3Harness.Context(OrdinaryBoard, Catalog))
  Match3Harness.Eq(WaitingBoard.cells, OrdinaryBoard.cells, "\229\143\151\233\153\144\230\151\182\228\187\133\230\153\174\233\128\154\229\155\158\233\128\128\239\188\140\228\184\141\229\129\183\230\138\149\231\137\185\230\174\138")
  Match3Harness.Eq(WaitingBoard.rng, OrdinaryBoard.rng, "\231\173\137\229\190\133\230\151\182\230\178\161\230\156\137\233\162\157\229\164\150\231\154\132\233\133\141\230\150\185\233\128\137\232\137\178")
  if WaitingBoard.cells[1].content.special or 1 ~= WaitingBoard.production["1,1"].cursor or nil ~= next(WaitingBoard.production["1,1"].counts) then
    return Match3Failure.Reject("Tests/Match3ProducedEntityTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

local function CheckProducedActions(Catalog, ProducedBoard)
  local Cases = {
    {
      Column = 1,
      Hits = 1,
      Special = "LineH",
      Effect = "ColumnClear"
    },
    {
      Column = 3,
      Hits = 1,
      Special = "LineV",
      Effect = "ColumnClear"
    },
    {
      Column = 5,
      Hits = 1,
      Special = "Bomb",
      Effect = "BombExplosion"
    },
    {
      Column = 7,
      Hits = 1,
      Special = "Bird",
      Effect = "BirdColorAttack"
    },
    {
      Column = 6,
      Hits = 3,
      EntityType = "Missile",
      Effect = "MissileRelease"
    },
    {
      Column = 9,
      Hits = 3,
      EntityType = "SpecialBox",
      Effect = "SpecialBoxOpen"
    }
  }
  for _, Case in ipairs(Cases) do
    local Session = Match3Session.New(ProducedBoard.level, Catalog)
    Session.board = Match3Util.Copy(ProducedBoard)
    local SourceId = ProducedBoard.cells[Case.Column].content.id
    local Before, Result
    for _ = 1, Case.Hits do
      Before = Session:Snapshot()
      Result = Session:Command({
        kind = "item",
        item = "Hammer",
        r = 1,
        c = Case.Column
      })
      if not Result.ok then
        return Match3Failure.Reject(Result.reason)
      end
    end
    local bActualAction = false
    for _, Record in ipairs(Result.trace.Records) do
      if Case.Special and Record.Kind == "activate" and Record.Details.EntityId == SourceId then
        if Record.Details.SpecialId ~= Case.Special then
          return Match3Failure.Reject("Tests/Match3ProducedEntityTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        bActualAction = true
      elseif Case.EntityType and Record.Kind == "release" and Record.Details.EntityId == SourceId then
        bActualAction = true
      end
      if Case.Special == "LineH" and Record.Kind == "attack" and "LineH" == Record.Details.BindingId then
        Match3Harness.Eq(Record.Details.Cells, {
          {r = 1, c = 1},
          {r = 1, c = 2}
        }, "\231\148\159\228\186\167\230\168\170\231\186\191\228\187\141\232\162\171\229\174\158\233\153\133\233\147\182\229\184\129\230\136\170\230\150\173\239\188\140\228\184\141\232\131\189\231\148\187\230\136\144\230\149\180\232\161\140")
      end
    end
    if not bActualAction then
      return Match3Failure.Reject("\231\148\159\228\186\167\231\137\169\229\191\133\233\161\187\231\187\143\231\156\159\229\174\158\232\186\171\228\187\189\230\191\128\230\180\187/\233\135\138\230\148\190")
    end
    local Authority = Match3Util.Encode(Session.board)
    local Config = Match3ConfigLoader.Load()
    local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "ProducedAction", 1)
    local bConfiguredEffect = false
    for _, Effect in ipairs(Packet.effects) do
      bConfiguredEffect = bConfiguredEffect or Effect.effectId == Case.Effect
    end
    if not bConfiguredEffect then
      return Match3Failure.Reject("\229\174\158\233\153\133\231\148\159\228\186\167\231\137\169\229\191\133\233\161\187\230\182\136\232\180\185\229\183\178\230\156\137\231\139\172\231\171\139\231\137\185\230\149\136\233\133\141\231\189\174\239\188\154" .. Case.Effect)
    end
    local DisabledEffects = {}
    for EffectId in pairs(Config.Effects) do
      DisabledEffects[EffectId] = {bEnabled = false}
    end
    local Disabled = Match3ConfigLoader.Load({
      LevelOverrides = {Effects = DisabledEffects}
    })
    local PlainPacket = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Disabled, "ProducedPlain", 1)
    if 0 ~= #PlainPacket.effects or not (#PlainPacket.tracks > 0) then
      return Match3Failure.Reject("\231\166\129\231\148\168\232\163\133\233\165\176\228\184\141\233\154\144\232\151\143\229\159\186\231\161\128\232\189\168\233\129\147")
    end
    if Match3Util.Encode(Session.board) ~= Authority then
      return Match3Failure.Reject("Tests/Match3ProducedEntityTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local PlainBoard, PlainResult = Match3CommandExecutor.Execute(Before, Result.trace.Command, Catalog, false)
    if not PlainResult.ok or not not PlainResult.trace then
      return Match3Failure.Reject("Tests/Match3ProducedEntityTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3Harness.Eq(PlainBoard, Session.board, "\231\148\159\228\186\167\231\137\169\229\144\142\231\187\173\230\191\128\230\180\187Trace\229\188\128\229\133\179\231\173\137\228\187\183")
    Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
  end
end

function Match3ProducedEntityTests.Run(Catalog)
  local Level = Match3LevelRepository.Load("ProductionPaletteDemo")
  local LevelBefore = Match3Util.Encode(Level)
  CheckInvalidRecipes(Catalog, Level)
  CheckColorSelection(Catalog)
  CheckWaiting(Catalog, Level)
  local Session = Match3Session.New(Level, Catalog)
  local Initial = Session:Snapshot()
  local Commands = {
    {
      kind = "item",
      item = "RocketH",
      r = 1,
      c = 1
    },
    {
      kind = "item",
      item = "Hammer",
      r = 1,
      c = 2
    },
    {
      kind = "item",
      item = "Hammer",
      r = 1,
      c = 8
    },
    {
      kind = "item",
      item = "Hammer",
      r = 1,
      c = 8
    },
    {
      kind = "item",
      item = "Hammer",
      r = 1,
      c = 8
    },
    {
      kind = "item",
      item = "RocketV",
      r = 1,
      c = 4
    }
  }
  local ProducedBoard
  for CommandIndex, Command in ipairs(Commands) do
    local Before = Session:Snapshot()
    local Result = Session:Command(Command)
    if not Result.ok then
      return Match3Failure.Reject(Result.reason)
    end
    local PlainBoard, PlainResult = Match3CommandExecutor.Execute(Before, Command, Catalog, false)
    if not PlainResult.ok or not not PlainResult.trace then
      return Match3Failure.Reject("Tests/Match3ProducedEntityTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3Harness.Eq(PlainBoard, Session.board, "\231\148\159\228\186\167/\230\148\182\233\155\134/\229\165\150\229\138\177\228\184\141\228\190\157\232\181\150Trace")
    if 1 == CommandIndex then
      ProducedBoard = Session:Snapshot()
      local ExpectedTypes = {
        "Animal",
        "Coin",
        "Animal",
        "Pod",
        "Animal",
        "Missile",
        "Animal",
        "SugarJar",
        "SpecialBox"
      }
      for ColumnIndex, EntityType in ipairs(ExpectedTypes) do
        if ProducedBoard.cells[ColumnIndex].content.type ~= EntityType then
          return Match3Failure.Reject("Tests/Match3ProducedEntityTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        if 1 ~= ProducedBoard.production["1," .. ColumnIndex].completedCycles then
          return Match3Failure.Reject("Tests/Match3ProducedEntityTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
      end
      if ProducedBoard.cells[1].content.special ~= "LineH" or ProducedBoard.cells[3].content.special ~= "LineV" or ProducedBoard.cells[5].content.special ~= "Bomb" or ProducedBoard.cells[7].content.special ~= "Bird" then
        return Match3Failure.Reject("Tests/Match3ProducedEntityTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      local ExpectedRandom = Match3Util.Copy(Initial.rng)
      for _ = 1, 3 do
        Match3Random.Index(ExpectedRandom, 6)
      end
      Match3Harness.Eq(ProducedBoard.rng, ExpectedRandom, "\228\185\157\231\177\187\229\136\157\230\172\161\231\148\159\228\186\167\229\143\170\230\156\137\228\184\137\230\172\161\229\138\168\230\128\129\233\128\137\232\137\178\239\188\140\230\151\160\229\129\135\233\154\143\230\156\186")
      local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Match3ConfigLoader.Load(), "Produced", 1)
      local Born = {}
      for _, Node in ipairs(Packet.nodes) do
        if Node.birth then
          Born[Node.entityId] = true
        end
      end
      for ColumnIndex = 1, 9 do
        if not Born[ProducedBoard.cells[ColumnIndex].content.id] then
          return Match3Failure.Reject("\230\175\143\228\184\170\231\156\159\229\174\158\229\135\186\231\148\159\229\191\133\233\161\187\230\156\137\229\174\140\230\149\180\230\152\190\231\164\186\231\148\159\229\145\189\229\145\168\230\156\159")
        end
      end
    end
  end
  if Session.board.status ~= "won" or 0 ~= Session.board.moves then
    return Match3Failure.Reject("\229\133\173\230\157\161\231\156\159\229\174\158\229\145\189\228\187\164\229\174\140\230\136\144\231\155\174\230\160\135\229\185\182\230\182\136\232\128\151\229\165\150\229\138\177\229\137\169\228\189\153\230\173\165\230\149\176")
  end
  for _, Goal in ipairs(Session.board.goals) do
    if not (Goal.progress >= 1) then
      return Match3Failure.Reject("Tests/Match3ProducedEntityTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
  CheckProducedActions(Catalog, ProducedBoard)
  local OriginalGoal = Catalog.Get("Goals", "EntityClear")
  local FailingGoal = Match3Util.Copy(OriginalGoal)
  local bObserved = false
  
  function FailingGoal.Count(Definition, Event)
    if Event.kind == "spawned" then
      bObserved = true
      return Match3Failure.Reject("ExpectedProducedEntitySpawnFailure")
    end
    return OriginalGoal.Count(Definition, Event)
  end
  
  local FailureCatalog = setmetatable({}, {__index = Catalog})
  
  function FailureCatalog.Get(Category, Id)
    if "Goals" == Category and "EntityClear" == Id then
      return Match3Failure.Expose(FailingGoal)
    end
    return Catalog.Get(Category, Id)
  end
  
  local InitialEncoding = Match3Util.Encode(Initial)
  local RolledBack, Failure = Match3CommandExecutor.Execute(Initial, Commands[1], FailureCatalog)
  if not bObserved or Failure.ok or not Failure.reason:find("ExpectedProducedEntitySpawnFailure", 1, true) then
    return Match3Failure.Reject("Tests/Match3ProducedEntityTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if RolledBack ~= Initial or Failure.trace or 0 ~= #Failure.events then
    return Match3Failure.Reject("Tests/Match3ProducedEntityTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Initial) ~= InitialEncoding or Match3Util.Encode(Level) ~= LevelBefore then
    return Match3Failure.Reject("Tests/Match3ProducedEntityTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3Failure.Expose(Match3ProducedEntityTests)
