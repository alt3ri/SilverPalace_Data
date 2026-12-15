local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3ObstacleGuide = require(Match3ModulePath .. "Session/Match3ObstacleGuide")
local Match3CupboardFixtures = require(Match3ModulePath .. "Tests/Match3CupboardFixtures")
local Match3AttackRestrictionLifecycleTests = {}

local function Commit(Catalog, Level, Command, Config)
  local Session = Match3Session.New(Level, Catalog)
  local Before = Session:Snapshot()
  local Result = Session:Command(Command)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  local Unrecorded, UnrecordedResult = Match3CommandExecutor.Execute(Before, Command, Catalog, false)
  if not UnrecordedResult.ok or not not UnrecordedResult.trace then
    return Match3Failure.Reject("Tests/Match3AttackRestrictionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Unrecorded, Session.board, "\229\188\128\229\133\179Trace\228\184\141\232\131\189\230\148\185\229\143\152\231\177\187\229\136\171\230\136\150\232\167\132\229\136\153\231\187\147\230\158\156")
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
  local Authority = Match3Util.Encode(Session.board)
  local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "attack-restriction", 1)
  Match3Harness.Eq(Match3Util.Encode(Session.board), Authority)
  return Session, Packet, Result, Before
end

local function EffectsOf(Packet, EffectId)
  local Effects = {}
  for _, Effect in ipairs(Packet.effects) do
    if Effect.effectId == EffectId then
      Effects[#Effects + 1] = Effect
    end
  end
  return Effects
end

function Match3AttackRestrictionLifecycleTests.Run(Catalog)
  local Config = Match3ConfigLoader.Load()
  local Level = Match3LevelRepository.Load("AttackRestrictionDemo")
  local Command = {
    kind = "item",
    item = "Hammer",
    r = 4,
    c = 4
  }
  local Session, Packet, Result, Before = Commit(Catalog, Level, Command, Config)
  if 2 ~= Session.board.cells[23].content.hp or 2 ~= Session.board.cells[17].content.hp then
    return Match3Failure.Reject("Tests/Match3AttackRestrictionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Session.board.cells[27], Before.cells[27], "\232\162\171\231\166\129\230\160\188\229\164\154\229\177\130\229\157\135\228\184\141\229\143\151\231\155\180\231\186\191/\230\151\129\230\182\136\230\148\187\229\135\187")
  local FarId, bFarRemoved = Before.cells[28].content.id, false
  for _, Event in ipairs(Session.board.events) do
    bFarRemoved = bFarRemoved or Event.kind == "removed" and Event.id == FarId
  end
  if not bFarRemoved or 20 ~= Session.board.moves or 29 ~= Session.board.items.Hammer then
    return Match3Failure.Reject("\228\191\157\230\138\164\228\184\141\230\136\170\230\150\173\228\188\160\230\146\173\239\188\155\233\129\147\229\133\183\230\136\144\229\138\159\229\143\170\230\137\163\228\184\128\230\172\161\239\188\140\228\184\141\232\128\151\230\173\165")
  end
  local FeedbackCount, Seen = 0, {}
  for _, Record in ipairs(Result.trace.Records) do
    if Record.Kind == "mechanismFeedback" then
      local Key = Record.Details.AttackId .. ":" .. Record.Details.Row .. ":" .. Record.Details.Column
      if Seen[Key] or Record.Details.MechanismId ~= "AttackRestriction" or Record.Details.AttackClass ~= "Line" then
        return Match3Failure.Reject("Tests/Match3AttackRestrictionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      Seen[Key], FeedbackCount = true, FeedbackCount + 1
    end
  end
  if 3 ~= FeedbackCount or #EffectsOf(Packet, "AttackBlocked") ~= FeedbackCount then
    return Match3Failure.Reject("Tests/Match3AttackRestrictionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Scan = EffectsOf(Packet, "ColumnClear")[1]
  if not Scan or 7 ~= Scan.size[1] or 1 ~= Scan.size[2] then
    return Match3Failure.Reject("\230\152\190\231\164\186\232\183\175\229\190\132\228\184\141\232\131\189\229\156\168\228\191\157\230\138\164\230\160\188\230\136\170\230\150\173")
  end
  local AttackImpact = Scan.delay + Scan.duration * Scan.impact
  for _, Effect in ipairs(EffectsOf(Packet, "AttackBlocked")) do
    if not (AttackImpact <= Effect.delay) or not (Effect.delay + Effect.duration <= Packet.duration) then
      return Match3Failure.Reject("Tests/Match3AttackRestrictionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local Present = Match3ObstacleGuide.FindPresent(Before)
  if not Present["Mechanisms/AttackRestriction"] or not not Present["Mechanisms/ThrowRestriction"] then
    return Match3Failure.Reject("\228\187\133\231\166\129\231\186\191\230\160\135\232\174\176\228\184\141\232\131\189\232\175\175\230\138\165\230\138\149\230\148\190\230\160\135\232\174\176\228\187\139\231\187\141")
  end
  local Bomb, _, BombResult = Commit(Catalog, Level, {
    kind = "item",
    item = "Hammer",
    r = 2,
    c = 6
  }, Config)
  local bBombHit = false
  for _, Event in ipairs(Bomb.board.events) do
    bBombHit = bBombHit or Event.kind == "damaged" and Event.id == Before.cells[20].content.id and Event.source == "special"
  end
  if not bBombHit or not BombResult.ok then
    return Match3Failure.Reject("\231\156\159\229\174\158\231\130\184\229\188\185\228\184\141\231\187\167\230\137\191Line\239\188\155\229\144\142\231\187\173\231\139\172\231\171\139\229\140\185\233\133\141\228\187\141\229\143\175\232\131\189\231\187\167\231\187\173\229\137\138\229\177\130\239\188\140\228\184\141\232\131\189\229\129\135\229\174\154\230\156\128\231\187\136\232\191\152\229\137\169\228\184\128\229\177\130")
  end
  local Rocket = Commit(Catalog, Level, {
    kind = "item",
    item = "RocketH",
    r = 4,
    c = 1
  }, Config)
  local bRocketHit = false
  for _, Event in ipairs(Rocket.board.events) do
    bRocketHit = bRocketHit or Event.kind == "damaged" and Event.id == Before.cells[23].content.id
  end
  if not bRocketHit or not not Rocket.board.cells[27].cover then
    return Match3Failure.Reject("\231\129\171\231\174\173\229\144\136\230\179\149\229\145\189\228\184\173\229\143\151\228\191\157\230\138\164\230\160\188\239\188\140\228\187\141\233\129\181\229\174\136\229\136\134\229\177\130")
  end
  local ChainBoard = Match3Harness.Board(2, 2, {
    {
      content = Match3Harness.Animal(1, "Bomb")
    },
    {
      content = Match3Harness.Animal(2)
    },
    {
      content = {type = "Snow", hp = 2}
    },
    {
      content = Match3Harness.Animal(3)
    }
  })
  ChainBoard.level.restrictions = {
    ["2,1"] = {
      prohibitAttack = {Line = true}
    }
  }
  Match3Harness.Hit(ChainBoard, Catalog, function(Context)
    return Context:Attack({
      {r = 1, c = 1}
    }, "special", {AttackClass = "Line"})
  end)
  if 1 ~= ChainBoard.cells[3].content.hp then
    return Match3Failure.Reject("\231\139\172\231\171\139\231\130\184\229\188\185\232\131\189\229\144\136\230\179\149\229\145\189\228\184\173\239\188\140\231\136\182\231\155\180\231\186\191\230\151\129\230\182\136\228\187\141\228\184\141\232\131\189\229\134\141\229\135\143\228\184\128\229\177\130")
  end
  local CupboardLevel = Match3CupboardFixtures.Level("OpenAndCollect", 3, 1)
  CupboardLevel.restrictions = {
    ["2,3"] = {
      prohibitAttack = {Line = true}
    }
  }
  local Cupboard = Match3Session.New(CupboardLevel, Catalog)
  Match3Harness.Hit(Cupboard.board, Catalog, function(Context)
    return Context:Attack({
      {r = 2, c = 3}
    }, "special", {AttackClass = "Line"})
  end)
  if 3 ~= Cupboard.board.cells[6].content.hp or 1 ~= Cupboard.board.cells[6].content.state then
    return Match3Failure.Reject("Tests/Match3AttackRestrictionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Hit(Cupboard.board, Catalog, function(Context)
    return Context:Attack({
      {r = 3, c = 3}
    }, "special", {AttackClass = "Line"})
  end)
  if 2 ~= Cupboard.board.cells[6].content.hp or 0 ~= Cupboard.board.cells[6].content.state then
    return Match3Failure.Reject("Tests/Match3AttackRestrictionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local EdgeLevel = Match3Util.Copy(Match3Harness.Board(1, 2, {
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(2)
    }
  }).level)
  EdgeLevel.edgeObstacles = {
    ["1,1:1,2"] = {
      entity = {type = "Icicle", hp = 2}
    }
  }
  EdgeLevel.restrictions = {
    ["1,1"] = {
      prohibitAttack = {Line = true}
    }
  }
  local EdgeSession = Match3Session.New(EdgeLevel, Catalog)
  Match3Harness.Hit(EdgeSession.board, Catalog, function(Context)
    return Context:Attack({
      {r = 1, c = 1}
    }, "special", {AttackClass = "Line"})
  end)
  if 2 ~= EdgeSession.board.edgeObstacles["1,1:1,2"].entity.hp then
    return Match3Failure.Reject("Tests/Match3AttackRestrictionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Hit(EdgeSession.board, Catalog, function(Context)
    return Context:Attack({
      {r = 1, c = 2}
    }, "special", {AttackClass = "Line"})
  end)
  if 1 ~= EdgeSession.board.edgeObstacles["1,1:1,2"].entity.hp then
    return Match3Failure.Reject("Tests/Match3AttackRestrictionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Coordinate in ipairs({"0,1", "8,1"}) do
    local Outside = Match3Util.Copy(Level)
    Outside.restrictions = {
      [Coordinate] = {
        prohibitAttack = {Line = true}
      }
    }
    if Match3Failure.Try(Match3LevelValidator.Check, Outside, Catalog) then
      return Match3Failure.Reject("\232\182\138\231\149\140\230\160\135\232\174\176\229\191\133\233\161\187\230\139\146\231\187\157")
    end
  end
  local Hole = Match3Util.Copy(Level)
  Hole.cells[23] = {hole = true}
  if Match3Failure.Try(Match3LevelValidator.Check, Hole, Catalog) then
    return Match3Failure.Reject("\231\169\186\230\180\158\230\160\135\232\174\176\228\184\141\232\131\189\229\138\160\232\189\189")
  end
  local Technical = Match3ConfigLoader.Load({ProfileId = "StyleDemo"})
  for _, Renderer in ipairs({
    "Sprite",
    "Material",
    "UMG"
  }) do
    local Source = Technical.GemStyles["UMG" == Renderer and "Gem.Blue" or "Gem.Green"]
    local Overrides = {Renderer = Renderer}
    if "Sprite" ~= Renderer then
      Overrides.ResourceId, Overrides.Widget, Overrides.Material = Source.ResourceId, Match3Util.Copy(Source.Widget), Match3Util.Copy(Source.Material)
    end
    local Skinned = Match3ConfigLoader.Load({
      LevelOverrides = {
        ObstacleStyles = {
          ["Mechanism.AttackRestriction"] = Overrides
        }
      }
    })
    local SkinPacket = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Skinned, "skin", 1)
    local Fixed, Pulses = 0, 0
    for _, Node in ipairs(SkinPacket.nodes) do
      if "Mechanism.AttackRestriction" == Node.styleSource then
        if Node.renderer ~= Renderer or 0 ~= Node.entityId or not not Node.bPointerTarget then
          return Match3Failure.Reject("Tests/Match3AttackRestrictionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        if Node.death < 100000 then
          Pulses = Pulses + 1
          if not (AttackImpact <= Node.birth) or not (Node.death <= SkinPacket.duration) then
            return Match3Failure.Reject("Tests/Match3AttackRestrictionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
          end
        else
          Fixed = Fixed + 1
        end
      end
    end
    if 4 ~= Fixed or Pulses ~= FeedbackCount then
      return Match3Failure.Reject("Tests/Match3AttackRestrictionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local DisabledEffect = Match3ConfigLoader.Load({
    LevelOverrides = {
      Effects = {
        AttackBlocked = {bEnabled = false}
      }
    }
  })
  local ZeroBudget = Match3Util.Copy(Config)
  ZeroBudget.DecorationDensity = 0
  for _, Disabled in ipairs({DisabledEffect, ZeroBudget}) do
    local DisabledPacket = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Disabled, "fallback", 1)
    if 0 ~= #EffectsOf(DisabledPacket, "AttackBlocked") then
      return Match3Failure.Reject("Tests/Match3AttackRestrictionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local Pulses = 0
    for _, Node in ipairs(DisabledPacket.nodes) do
      if "Mechanism.AttackRestriction" == Node.styleSource and Node.death < 100000 then
        Pulses = Pulses + 1
      end
    end
    if Pulses ~= FeedbackCount then
      return Match3Failure.Reject("\229\133\179\233\151\173/\232\182\133\233\162\132\231\174\151\228\187\141\228\191\157\231\149\153\229\159\186\231\161\128\229\143\141\233\166\136\239\188\140\228\184\141\228\186\167\231\148\159\233\154\144\229\189\162\231\173\137\229\190\133")
    end
  end
  for _, InvalidFlags in ipairs({
    {prohibitAttack = true},
    {
      prohibitAttack = {Line = false}
    },
    {
      prohibitAttack = {Line = 1}
    },
    {
      prohibitAttack = {Firecracker = true}
    },
    {
      prohibitAttack = {
        [1] = true
      }
    },
    {
      prohibitAttack = {Bomb = true}
    }
  }) do
    local InvalidLevel = Match3Util.Copy(Level)
    InvalidLevel.restrictions = {
      ["1,1"] = InvalidFlags
    }
    local bValid, Reason = Match3Failure.Try(Match3LevelValidator.Check, InvalidLevel, Catalog)
    if bValid or not tostring(Reason):find("restrictions[1,1].prohibitAttack", 1, true) then
      return Match3Failure.Reject("Tests/Match3AttackRestrictionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  for _, Overrides in ipairs({
    {
      Bindings = {
        MechanismFeedbackEffectBindings = {
          AttackRestriction = {ActivateEffectId = "Unknown"}
        }
      }
    },
    {
      Bindings = {
        MechanismFeedbackEffectBindings = {
          AttackRestriction = {
            ActivateEffectId = "ColumnClear"
          }
        }
      }
    },
    {
      Bindings = {
        MechanismFeedbackEffectBindings = {
          Rope = {
            ActivateEffectId = "AttackBlocked",
            PulseScale = 1.2,
            PulseDurationSeconds = 0.2
          }
        }
      }
    },
    {
      Bindings = {
        MechanismFeedbackEffectBindings = {
          AttackRestriction = {PulseDurationSeconds = 0}
        }
      }
    }
  }) do
    if Match3Failure.Try(Match3ConfigLoader.Load, {LevelOverrides = Overrides}) then
      return Match3Failure.Reject("\230\156\170\231\159\165/\228\184\141\229\140\185\233\133\141/\230\156\170\230\182\136\232\180\185\229\173\151\230\174\181\229\191\133\233\161\187\230\139\146\231\187\157")
    end
  end
  local FaultyLine = Match3Util.Copy(Catalog.Get("Specials", "LineH"))
  
  function FaultyLine.Activate(Context, Entity, Cell)
    local Requests = Catalog.Get("Specials", "LineH").Activate(Context, Entity, Cell)
    Requests[#Requests + 1] = {
      kind = "ExpectedAttackRestrictionRollback"
    }
    return Requests
  end
  
  local FaultyCatalog = setmetatable({}, {__index = Catalog})
  
  function FaultyCatalog.Get(Category, FeatureId)
    if "Specials" == Category and "LineH" == FeatureId then
      return Match3Failure.Expose(FaultyLine)
    end
    return Catalog.Get(Category, FeatureId)
  end
  
  local BeforeBytes = Match3Util.Encode(Before)
  local Failed, FailedResult = Match3CommandExecutor.Execute(Before, Command, FaultyCatalog)
  if FailedResult.ok or FailedResult.trace or Failed ~= Before then
    return Match3Failure.Reject("Tests/Match3AttackRestrictionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not FailedResult.reason:find("ExpectedAttackRestrictionRollback", 1, true) then
    return Match3Failure.Reject("Tests/Match3AttackRestrictionLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(Before), BeforeBytes, "\229\134\153\229\133\165\229\144\142\229\164\177\232\180\165\228\184\141\230\174\139\231\149\153\230\137\163\233\129\147\229\133\183/\231\167\187\233\153\164/\231\155\174\230\160\135/\233\154\143\230\156\186")
end

return Match3Failure.Expose(Match3AttackRestrictionLifecycleTests)
