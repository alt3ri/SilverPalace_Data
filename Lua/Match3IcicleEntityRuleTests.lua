local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3Context = require(Match3ModulePath .. "Core/Match3Context")
local Match3DamageResolver = require(Match3ModulePath .. "Core/Match3DamageResolver")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3IcicleEntityRuleTests(Catalog)
  local Level = Match3Util.Copy(require(Match3ModulePath .. "Data/Match3IcicleDemoLevel"))
  Level.edgeObstacles = {
    ["1,1:1,2"] = {
      entity = {type = "Icicle", hp = 2}
    }
  }
  Level.goals = {
    {
      kind = "LayerClear",
      type = "Icicle",
      count = 2
    },
    {
      kind = "EntityClear",
      type = "Icicle",
      count = 1
    }
  }
  if not Match3LevelValidator.Check(Level, Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3IcicleEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Board = Match3BoardModel.New(Level)
  local Context = Match3Context.New(Board, Catalog)
  local Runtime = Match3DamageResolver.NewRuntime()
  local Edge = Board.edgeObstacles["1,1:1,2"]
  if Edge.entity.edgeAxis ~= "V" or not (Edge.entity.id > Board.cells[25].content.id) then
    return Match3Failure.Reject("Tests/Entities/Match3IcicleEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3DamageResolver.Apply(Board, Catalog, Context, {
    {
      kind = "hit",
      r = 1,
      c = 1,
      attack = 1,
      source = "adjacent"
    },
    {
      kind = "hit",
      r = 1,
      c = 1,
      attack = 1,
      source = "item"
    },
    {
      kind = "hit",
      r = 1,
      c = 2,
      attack = 1,
      source = "item"
    },
    {
      kind = "hit",
      r = 1,
      c = 2,
      attack = 1,
      source = "item"
    }
  }, Runtime)
  if 1 ~= Edge.entity.hp or 1 ~= Board.goals[1].progress or 0 ~= Board.goals[2].progress then
    return Match3Failure.Reject("Tests/Entities/Match3IcicleEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3DamageResolver.Apply(Board, Catalog, Context, {
    {
      kind = "hit",
      r = 1,
      c = 2,
      attack = 2,
      source = "special"
    }
  }, Runtime)
  if next(Board.edgeObstacles) or 2 ~= Board.goals[1].progress or 1 ~= Board.goals[2].progress then
    return Match3Failure.Reject("Tests/Entities/Match3IcicleEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local EdgeScore = 0
  for _, Event in ipairs(Board.events) do
    if Event.type == "Icicle" then
      if Event.kind ~= "damaged" and Event.kind ~= "removed" then
        return Match3Failure.Reject("Tests/Entities/Match3IcicleEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      EdgeScore = EdgeScore + (Event.kind == "damaged" and 10 or 0)
    end
  end
  if 20 ~= EdgeScore or 40 ~= Board.score or not Match3BoardModel.Check(Board, Catalog) then
    return Match3Failure.Reject("\228\184\164\229\138\168\231\137\16920\229\136\134+\228\184\164\229\177\13020\229\136\134\239\188\140\231\167\187\233\153\164\228\184\141\233\135\141\229\164\141\232\174\161\229\136\134")
  end
  local InvalidEdges = {
    {
      [1] = {
        entity = {type = "Icicle", hp = 1}
      }
    },
    {
      ["1,2:1,1"] = {
        entity = {type = "Icicle", hp = 1}
      }
    },
    {
      ["1,1:2,2"] = {
        entity = {type = "Icicle", hp = 1}
      }
    },
    {
      ["0,0:0,1"] = {
        entity = {type = "Icicle", hp = 1}
      }
    },
    {
      ["6,5:7,5"] = {
        entity = {type = "Icicle", hp = 1}
      }
    },
    {
      ["1,1:1,2"] = {
        entity = {type = "Icicle", hp = 6}
      }
    },
    {
      ["1,1:1,2"] = {
        entity = {type = "Animal", color = 1}
      }
    },
    {
      ["1,1:1,2"] = {
        entity = {
          type = "Icicle",
          hp = 1,
          edgeAxis = "H"
        }
      }
    },
    {
      ["1,1:1,2"] = {
        entity = {type = "Icicle", hp = 1},
        blockGenerationA = 1
      }
    },
    {
      ["1,1:1,2"] = {
        entity = {type = "Icicle", hp = 1},
        unknown = true
      }
    }
  }
  for _, Edges in ipairs(InvalidEdges) do
    local Invalid = Match3Util.Copy(Level)
    Invalid.edgeObstacles = Edges
    if Match3Failure.Try(Match3LevelValidator.Check, Invalid, Catalog) then
      return Match3Failure.Reject("\233\148\153\232\175\175\232\190\185\233\133\141\231\189\174\229\191\133\233\161\187\230\139\146\231\187\157")
    end
  end
  local Boundary = Match3Util.Copy(Level)
  Boundary.edgeObstacles = {
    ["0,1:1,1"] = {
      entity = {type = "Icicle", hp = 1}
    }
  }
  if not Match3LevelValidator.Check(Boundary, Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3IcicleEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Hole = Match3Util.Copy(Level)
  Hole.cells[1] = {hole = true}
  if not Match3LevelValidator.Check(Hole, Catalog) then
    return Match3Failure.Reject("\231\169\186\230\180\158\228\184\142\229\143\175\231\148\168\230\160\188\228\185\139\233\151\180\229\133\129\232\174\184\229\134\176\232\190\185")
  end
  Hole.cells[2] = {hole = true}
  if Match3Failure.Try(Match3LevelValidator.Check, Hole, Catalog) then
    return Match3Failure.Reject("\228\184\164\231\171\175\231\169\186\230\180\158\231\154\132\229\134\176\232\190\185\230\178\161\230\156\137\229\143\151\229\135\187\229\133\165\229\143\163")
  end
  local InvalidBoard = Match3BoardModel.New(Level)
  InvalidBoard.edgeObstacles["1,1:1,2"].entity.hp = 6
  if Match3Failure.Try(Match3BoardModel.Check, InvalidBoard, Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3IcicleEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Level.edgeObstacles["1,1:1,2"].entity.hp, 2, "\230\157\131\229\168\129\229\134\153\229\133\165\228\184\141\229\190\151\230\177\161\230\159\147\230\157\165\230\186\144\229\133\179\229\141\161")
end

return Match3IcicleEntityRuleTests
