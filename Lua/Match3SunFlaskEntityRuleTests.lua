local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3GravityResolver = require(Match3ModulePath .. "Core/Match3GravityResolver")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")
local Match3EntitySpecValidator = require(Match3ModulePath .. "Core/Match3EntitySpecValidator")

local function Match3SunFlaskEntityRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 2, {
    {
      content = {
        type = "SunFlask",
        hp = 3,
        movementPolicy = "Fixed"
      }
    },
    {
      content = Match3Harness.Animal(2)
    }
  })
  Board.goals = {
    {
      definition = {
        kind = "EntityClear",
        type = "SunFlask",
        count = 10
      },
      progress = 0
    }
  }
  local SourceId = Board.cells[1].content.id
  Match3Harness.Hit(Board, Catalog, function(RuleContext)
    local Requests = RuleContext:Attack({
      {r = 1, c = 1}
    }, "adjacent")
    Requests[#Requests + 1] = Match3Util.Copy(Requests[1])
    return Requests
  end)
  if not (2 == Board.cells[1].content.hp and Board.cells[2].content) or 10 ~= Board.score then
    return Match3Failure.Reject("Tests/Entities/Match3SunFlaskEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Hit(Board, Catalog, function(RuleContext)
    return RuleContext:Attack({
      {r = 1, c = 1}
    }, "item")
  end)
  if not (1 == Board.cells[1].content.hp and Board.cells[2].content) or 20 ~= Board.score then
    return Match3Failure.Reject("Tests/Entities/Match3SunFlaskEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Hit(Board, Catalog, function(RuleContext)
    return RuleContext:Attack({
      {r = 1, c = 1}
    }, "special")
  end)
  if Board.cells[1].content or not not Board.cells[2].content then
    return Match3Failure.Reject("Tests/Entities/Match3SunFlaskEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 1 ~= Board.goals[1].progress or 40 ~= Board.score then
    return Match3Failure.Reject("\230\156\128\231\187\136\231\167\187\233\153\164\228\184\141\233\162\157\229\164\150\233\135\141\232\174\161\229\135\143\229\177\130\229\136\134")
  end
  local Removed = 0
  for _, Event in ipairs(Board.events) do
    if Event.kind == "removed" and Event.id == SourceId then
      Removed = Removed + 1
    end
  end
  if 1 ~= Removed then
    return Match3Failure.Reject("Tests/Entities/Match3SunFlaskEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Chain = Match3Harness.Board(3, 4)
  Chain.cells[6].content = Match3BoardModel.Entity(Chain, {
    type = "SunFlask",
    hp = 1,
    movementPolicy = "Fixed"
  })
  Chain.cells[7].content = Match3BoardModel.Entity(Chain, {
    type = "SunFlask",
    hp = 1,
    movementPolicy = "Fixed"
  })
  Chain.cells[11].content = Match3BoardModel.Entity(Chain, {type = "Snow", hp = 3})
  Match3Harness.Hit(Chain, Catalog, function(RuleContext)
    return RuleContext:Attack({
      {r = 2, c = 2}
    }, "item")
  end)
  if Chain.cells[6].content or Chain.cells[7].content or 1 ~= Chain.cells[11].content.hp then
    return Match3Failure.Reject("Tests/Entities/Match3SunFlaskEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 40 ~= Chain.score then
    return Match3Failure.Reject("Tests/Entities/Match3SunFlaskEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Layered = Match3Harness.Board(1, 4, {
    {
      content = {
        type = "SunFlask",
        hp = 1,
        movementPolicy = "Fixed"
      }
    },
    {
      content = Match3Harness.Animal(1),
      cover = {type = "Cage", hp = 1},
      ground = {type = "Ice", hp = 2}
    },
    {
      content = {type = "Pod"}
    },
    {
      content = {type = "Coin"}
    }
  })
  Match3Harness.Hit(Layered, Catalog, function(RuleContext)
    return RuleContext:Attack({
      {r = 1, c = 1}
    }, "item")
  end)
  if not (not Layered.cells[2].cover and Layered.cells[2].content) or 2 ~= Layered.cells[2].ground.hp then
    return Match3Failure.Reject("Tests/Entities/Match3SunFlaskEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Layered.cells[3].content or not Layered.cells[4].content then
    return Match3Failure.Reject("\229\140\186\229\159\159\229\164\150\228\184\141\232\131\189\229\145\189\228\184\173")
  end
  local Area = Match3Harness.Board(1, 3, {
    {
      content = {type = "Coin"}
    },
    {
      content = {
        type = "SunFlask",
        hp = 1,
        movementPolicy = "Fixed"
      }
    },
    {
      content = {type = "Pod"}
    }
  })
  Match3Harness.Hit(Area, Catalog, function(RuleContext)
    return RuleContext:Attack({
      {r = 1, c = 2}
    }, "item")
  end)
  if Area.cells[1].content or Area.cells[2].content or Area.cells[3].content.type ~= "Pod" then
    return Match3Failure.Reject("Tests/Entities/Match3SunFlaskEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Policy in ipairs({
    "Fixed",
    "FallAndSwap"
  }) do
    local Falling = Match3Harness.Board(2, 1, {
      {
        content = {
          type = "SunFlask",
          hp = 2,
          movementPolicy = Policy
        }
      },
      {}
    })
    if Match3BoardModel.Query(Falling, Falling.cells[1], "movable", Catalog) ~= ("FallAndSwap" == Policy) then
      return Match3Failure.Reject("Tests/Entities/Match3SunFlaskEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Match3BoardModel.Query(Falling, Falling.cells[1], "swappable", Catalog) ~= ("FallAndSwap" == Policy) then
      return Match3Failure.Reject("Tests/Entities/Match3SunFlaskEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Match3BoardModel.Query(Falling, Falling.cells[1], "matchable", Catalog) then
      return Match3Failure.Reject("Tests/Entities/Match3SunFlaskEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3GravityResolver.Resolve(Falling, Catalog, Match3Harness.Context(Falling, Catalog))
    if "SunFlask" ~= Falling.cells["Fixed" == Policy and 1 or 2].content.type then
      return Match3Failure.Reject("Tests/Entities/Match3SunFlaskEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local Spec = {
    type = "SunFlask",
    hp = 2,
    movementPolicy = "FallAndSwap"
  }
  Match3EntitySpecValidator.Check(Spec, "content", Catalog)
  for _, Mutation in ipairs({
    "missing",
    "unknown",
    "collectCount",
    "color",
    "special",
    "hp",
    "throwCount"
  }) do
    local Invalid = Match3Util.Copy(Spec)
    if "missing" == Mutation then
      Invalid.movementPolicy = nil
    elseif "unknown" == Mutation then
      Invalid.movementPolicy = "Guess"
    elseif "collectCount" == Mutation then
      Invalid.collectCount = 1
    elseif "color" == Mutation then
      Invalid.color = 1
    elseif "special" == Mutation then
      Invalid.special = "Bomb"
    elseif "hp" == Mutation then
      Invalid.hp = 0
    else
      Invalid.throwCount = 1
    end
    if Match3Failure.Try(Match3EntitySpecValidator.Check, Invalid, "content", Catalog) then
      return Match3Failure.Reject(Mutation)
    end
  end
  local Level = Match3Harness.Board(1, 2).level
  Level.producers = {
    ["1,1"] = {
      queue = {
        {entity = Spec, totalMax = 1}
      }
    }
  }
  Match3LevelValidator.Check(Level, Catalog)
  Level.producers["1,1"].queue[1].entity.movementPolicy = "Fixed"
  local bValid, Reason = Match3Failure.Try(Match3LevelValidator.Check, Level, Catalog)
  if bValid or not tostring(Reason):find("\231\148\159\228\186\167\229\174\158\228\189\147\229\191\133\233\161\187\229\143\175\230\142\137\232\144\189", 1, true) then
    return Match3Failure.Reject("Tests/Entities/Match3SunFlaskEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3SunFlaskEntityRuleTests
