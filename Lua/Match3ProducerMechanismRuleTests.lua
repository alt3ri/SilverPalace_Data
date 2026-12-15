local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3ProducerMechanismRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 1)
  local Rule = Catalog.Get("Mechanisms", "Producer")
  local Producer = {
    queue = {
      {
        entity = {type = "Pod"},
        totalMax = 1
      },
      {
        entity = Match3Harness.Animal(2)
      }
    }
  }
  local Spec, Index = Rule.Choose(Match3Harness.Context(Board, Catalog), Producer, {
    cursor = 1,
    counts = {1, 0}
  })
  Match3Harness.Eq(Index, 2)
  Match3Harness.Eq(Spec.color, 2)
  Board.level.producers = {
    ["1,1"] = {
      queue = {
        {
          entity = {type = "Pod"},
          selector = "unknown"
        }
      }
    }
  }
  Match3Harness.Eq(Match3Failure.Try(require(Match3ModulePath .. "Core/Match3LevelValidator").Check, Board.level, Catalog), false)
  local Validator = require(Match3ModulePath .. "Core/Match3LevelValidator")
  local BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
  local Gravity = require(Match3ModulePath .. "Core/Match3GravityResolver")
  local Level = Match3Harness.Board(2, 1, {
    {
      content = {type = "Snow", hp = 2}
    },
    {}
  }).level
  Level.refill = true
  Level.colorWeights = {
    0,
    0,
    7,
    0,
    0,
    0
  }
  Level.producers = {
    ["2,1"] = {
      queuePolicy = "WeightedFallbackV1"
    }
  }
  Validator.Check(Level, Catalog)
  local Actual = BoardModel.New(Level)
  local Before = Match3Util.Encode(Actual.rng)
  Gravity.Resolve(Actual, Catalog, Match3Harness.Context(Actual, Catalog))
  Match3Harness.Eq(Actual.cells[1].content.type, "Snow")
  Match3Harness.Eq(Actual.cells[2].content.color, 3, "\229\134\133\233\131\168\230\153\174\233\128\154\229\143\163\228\189\191\231\148\168\229\142\159\229\167\139\230\157\131\233\135\141\239\188\140\228\184\141\230\148\185\228\184\186\229\133\173\232\137\178\231\173\137\230\157\131")
  Match3Harness.Eq(Actual.production, {}, "\230\153\174\233\128\154\229\143\163\228\184\141\232\131\189\232\153\154\230\158\132\230\156\137\233\153\144\233\152\159\229\136\151\230\184\184\230\160\135\230\136\150\230\182\136\232\128\151\233\162\157\229\186\166")
  Match3Harness.Eq(Match3Util.Encode(Actual.rng) ~= Before, true)
  local Stable = Match3Util.Encode(Actual)
  Gravity.Resolve(Actual, Catalog, Match3Harness.Context(Actual, Catalog))
  Match3Harness.Eq(Match3Util.Encode(Actual), Stable, "\229\183\178\229\141\160\230\160\188\229\143\163\228\184\141\230\138\189\233\154\143\230\156\186\227\128\129\228\184\141\229\136\134\233\133\141ID")
  local NoMouth = Match3Util.Copy(Level)
  NoMouth.producers = {}
  local Empty = BoardModel.New(NoMouth)
  Gravity.Resolve(Empty, Catalog, Match3Harness.Context(Empty, Catalog))
  Match3Harness.Eq(Empty.cells[2].content, nil, "\228\184\141\230\152\175\233\161\182\231\171\175\228\185\159\230\151\160\230\152\190\229\188\143\229\143\163\230\151\182\228\184\141\229\190\151\229\164\154\232\161\165\229\138\168\231\137\169")
  local Explicit = Match3Util.Copy(Level)
  Explicit.rows, Explicit.cols = 1, 2
  Explicit.cells = {
    {},
    {}
  }
  Explicit.producerPolicy = "ExplicitMouthsV1"
  Explicit.producers = {
    ["1,2"] = {
      queuePolicy = "WeightedFallbackV1"
    }
  }
  Validator.Check(Explicit, Catalog)
  local ExactMouths = BoardModel.New(Explicit)
  Gravity.Resolve(ExactMouths, Catalog, Match3Harness.Context(ExactMouths, Catalog))
  Match3Harness.Eq(ExactMouths.cells[1].content, nil, "\230\152\190\229\188\143\231\173\150\231\149\165\228\184\141\232\131\189\229\156\168\230\156\170\229\163\176\230\152\142\231\154\132\230\180\158\229\136\134\230\174\181\233\161\182\231\171\175\229\136\155\233\128\160\232\161\165\230\163\139\229\143\163")
  Match3Harness.Eq(ExactMouths.cells[2].content.color, 3, "\230\152\190\229\188\143\230\160\185\231\148\159\228\186\167\229\143\163\228\187\141\233\161\187\230\173\163\229\184\184\231\148\159\228\186\167")
  Explicit.producerPolicy = nil
  local Legacy = BoardModel.New(Explicit)
  Gravity.Resolve(Legacy, Catalog, Match3Harness.Context(Legacy, Catalog))
  Match3Harness.Eq(Legacy.cells[1].content.color, 3, "\230\151\167\229\133\179\229\141\161\233\187\152\232\174\164\230\160\185\232\161\165\230\163\139\228\184\141\229\143\152")
  for _, Policy in ipairs({
    false,
    "unknown",
    1
  }) do
    Explicit.producerPolicy = Policy
    Match3Harness.Eq(Match3Failure.Try(Validator.Check, Explicit, Catalog), false)
  end
  for _, Invalid in ipairs({
    {},
    {queuePolicy = "unknown"},
    {
      queuePolicy = "WeightedFallbackV1",
      queue = {}
    },
    {
      queuePolicy = "WeightedFallbackV1",
      queue = {
        {
          entity = Match3Harness.Animal(1)
        }
      }
    },
    {
      queuePolicy = "WeightedFallbackV1",
      cycleTimes = 1
    },
    {
      queuePolicy = "WeightedFallbackV1",
      sharedGroup = "hiddenQuota"
    }
  }) do
    local Broken = Match3Util.Copy(Level)
    Broken.producers["2,1"] = Invalid
    Match3Harness.Eq(Match3Failure.Try(Validator.Check, Broken, Catalog), false)
  end
end

return Match3ProducerMechanismRuleTests
