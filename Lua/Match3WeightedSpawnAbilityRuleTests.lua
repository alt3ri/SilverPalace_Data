local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3SpawnResolver = require(Match3ModulePath .. "Core/Match3SpawnResolver")
local Match3EntitySpecValidator = require(Match3ModulePath .. "Core/Match3EntitySpecValidator")
local Match3Random = require(Match3ModulePath .. "Core/Match3Random")

local function Match3WeightedSpawnAbilityRuleTests(Catalog)
  local Ability = Catalog.Get("Abilities", "WeightedSpawn")
  local Builders = {
    {
      weight = 0,
      entity = Match3Harness.Animal(1, "Bird")
    },
    {
      weight = 1,
      entity = Match3Harness.Animal(1),
      colorWeights = {
        0,
        0,
        0,
        0,
        0,
        1
      },
      specialWeights = {
        {special = "", weight = 0},
        {special = "Bomb", weight = 1}
      }
    }
  }
  Ability.ValidateBuilders(Builders, Catalog)
  for Seed = 1, 20 do
    local Board = Match3Harness.Board(1, 1)
    Board.rng = Match3Random.New(Seed)
    local Requests = Ability.Build(Match3Harness.Context(Board, Catalog), {id = 900}, {r = 1, c = 1}, {builders = Builders})
    Match3Harness.Hit(Board, Catalog, function()
      return Requests
    end)
    if 6 ~= Board.cells[1].content.color or "Bomb" ~= Board.cells[1].content.special then
      return Match3Failure.Reject("Tests/Abilities/Match3WeightedSpawnAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if 900 == Board.cells[1].content.id then
      return Match3Failure.Reject("Tests/Abilities/Match3WeightedSpawnAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local Occupied = Match3Util.Encode(Board)
    if Match3SpawnResolver.SpawnContent(Board, Catalog, Requests[1]) then
      return Match3Failure.Reject("Tests/Abilities/Match3WeightedSpawnAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3Harness.Eq(Match3Util.Encode(Board), Occupied, "\229\141\160\228\189\141\230\151\182\228\184\141\232\166\134\231\155\150\227\128\129\228\184\141\229\136\134\233\133\141\232\186\171\228\187\189\227\128\129\228\184\141\230\142\168\232\191\155\233\154\143\230\156\186")
  end
  local LevelColors = Match3Harness.Board(1, 1)
  LevelColors.level.colorWeights = {
    0,
    0,
    1,
    0,
    0,
    0
  }
  Match3SpawnResolver.SpawnContent(LevelColors, Catalog, {
    r = 1,
    c = 1,
    builders = {
      {
        weight = 1,
        entity = Match3Harness.Animal(1),
        useLevelColors = true
      }
    }
  })
  Match3Harness.Eq(LevelColors.cells[1].content.color, 3)
  local SeenColors = {}
  for Seed = 1, 40 do
    local First, Second = Match3Harness.Board(1, 1), Match3Harness.Board(1, 1)
    First.rng, Second.rng = Match3Random.New(Seed), Match3Random.New(Seed)
    local Mixed = {
      r = 1,
      c = 1,
      builders = {
        {
          weight = 3,
          entity = Match3Harness.Animal(2)
        },
        {
          weight = 1,
          entity = Match3Harness.Animal(5, "Bird")
        }
      }
    }
    Match3SpawnResolver.SpawnContent(First, Catalog, Mixed)
    Match3SpawnResolver.SpawnContent(Second, Catalog, Mixed)
    Match3Harness.Eq(First, Second, "\231\155\184\229\144\140\231\167\141\229\173\144\229\146\140\229\128\153\233\128\137\233\161\186\229\186\143\228\186\167\231\148\159\231\155\184\229\144\140\229\174\158\228\189\147/\233\154\143\230\156\186\231\187\136\230\128\129")
    SeenColors[First.cells[1].content.color] = true
  end
  if not SeenColors[2] or not SeenColors[5] then
    return Match3Failure.Reject("\229\138\160\230\157\131\230\138\189\229\143\150\228\184\141\232\131\189\233\128\128\229\140\150\230\136\144\229\155\186\229\174\154\229\128\153\233\128\137")
  end
  local InvalidBuilders = {
    {},
    {
      {
        weight = 0,
        entity = Match3Harness.Animal(1)
      }
    },
    {
      {
        weight = 1.5,
        entity = Match3Harness.Animal(1)
      }
    },
    {
      {
        weight = 1,
        entity = {type = "Unknown"}
      }
    },
    {
      {
        weight = 1,
        entity = {type = "Honey", hp = 1}
      }
    },
    {
      {
        weight = 1,
        entity = Match3Harness.Animal(1),
        selector = "guess"
      }
    },
    {
      {
        weight = 1,
        entity = Match3Harness.Animal(1),
        colorWeights = {
          0,
          0,
          0,
          0,
          0,
          0
        }
      }
    },
    {
      {
        weight = 1,
        entity = Match3Harness.Animal(1),
        useLevelColors = true,
        colorWeights = {
          1,
          1,
          1,
          1,
          1,
          1
        }
      }
    },
    {
      {
        weight = 1,
        entity = {type = "Coin"},
        specialWeights = {
          {special = "Bomb", weight = 1}
        }
      }
    },
    {
      {
        weight = 1,
        entity = Match3Harness.Animal(1),
        specialWeights = {
          {special = "Missing", weight = 1}
        }
      }
    },
    {
      {
        weight = 0,
        entity = {type = "Unknown"}
      },
      {
        weight = 1,
        entity = Match3Harness.Animal(1)
      }
    },
    {
      {
        weight = 1,
        entity = {
          type = "SpecialBox",
          hp = 1,
          itemBuilders = {
            {
              weight = 1,
              entity = {type = "Unknown"}
            }
          }
        }
      }
    }
  }
  for _, Invalid in ipairs(InvalidBuilders) do
    if Match3Failure.Try(Ability.ValidateBuilders, Invalid, Catalog) then
      return Match3Failure.Reject("Tests/Abilities/Match3WeightedSpawnAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local Recursive = {type = "SpecialBox", hp = 1}
  Recursive.itemBuilders = {
    {weight = 1, entity = Recursive}
  }
  local bRecursive, Reason = Match3Failure.Try(Match3EntitySpecValidator.Check, Recursive, "content", Catalog)
  if bRecursive or not tostring(Reason):find("16", 1, true) then
    return Match3Failure.Reject("\232\135\170\229\188\149\231\148\168\229\128\153\233\128\137\229\156\168\230\183\177\229\186\166\232\190\185\231\149\140\230\139\146\231\187\157")
  end
  if Match3Failure.Try(Match3EntitySpecValidator.Check, {
    type = "Animal",
    color = 1,
    ready = true
  }, "content", Catalog) then
    return Match3Failure.Reject("Tests/Abilities/Match3WeightedSpawnAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local HoleBoard = Match3Harness.Board(1, 1, {
    {hole = true}
  })
  local Before = Match3Util.Encode(HoleBoard)
  if Match3SpawnResolver.SpawnContent(HoleBoard, Catalog, {
    r = 1,
    c = 1,
    builders = Builders
  }) then
    return Match3Failure.Reject("Tests/Abilities/Match3WeightedSpawnAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(HoleBoard), Before)
end

return Match3WeightedSpawnAbilityRuleTests
