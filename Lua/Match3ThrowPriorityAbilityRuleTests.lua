local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3ThrowPriorityAbilityRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 5, {
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(2)
    },
    {
      content = Match3Harness.Animal(3)
    },
    {
      content = Match3Harness.Animal(6)
    },
    {
      content = Match3Harness.Animal(4, "Bomb")
    }
  })
  Board.level.restrictions = {
    ["1,1"] = {
      lowPriorityThrow = {Roost = true}
    },
    ["1,2"] = {
      lowPriorityThrow = {Venom = true}
    }
  }
  local RuleContext = Match3Harness.Context(Board, Catalog)
  local Priority = Catalog.Get("Abilities", "ThrowPriority")
  local Candidates = {
    {r = 1, c = 1},
    {r = 1, c = 2},
    {r = 1, c = 3}
  }
  local Authority, CandidateBytes = Match3Util.Encode(Board), Match3Util.Encode(Candidates)
  Match3Harness.Eq(RuleContext:GetThrowPriority(1, 1, "Roost"), 1)
  Match3Harness.Eq(RuleContext:GetThrowPriority(1, 1, "Venom"), 0)
  Match3Harness.Eq(Priority.Order(RuleContext, Candidates, "Roost"), {
    Candidates[2],
    Candidates[3],
    Candidates[1]
  })
  Match3Harness.Eq(Priority.BestTier(RuleContext, Candidates, "Roost"), {
    Candidates[2],
    Candidates[3]
  })
  Match3Harness.Eq(Priority.Order(RuleContext, Candidates), Candidates, "\230\151\160\230\157\165\230\186\144\229\133\188\229\174\185\229\142\159\229\167\139\231\168\179\229\174\154\233\161\186\229\186\143")
  Match3Harness.Eq(Priority.BestTier(RuleContext, {}, "Roost"), {})
  local Effects = Catalog.Get("Abilities", "Throw").Build(RuleContext, 3, 6, "Roost")
  Match3Harness.Eq({
    Effects[1].c,
    Effects[2].c,
    Effects[3].c
  }, {
    2,
    3,
    1
  }, "\228\184\141\232\182\179\230\149\176\233\135\143\229\155\158\233\128\128\228\189\142\228\188\152\229\133\136")
  Match3Harness.Eq(Match3Util.Encode(Board), Authority, "\229\136\134\229\177\130\228\184\141\229\134\153\230\163\139\231\155\152\227\128\129\233\154\143\230\156\186\227\128\129\228\186\139\228\187\182\230\136\150\229\145\189\228\187\164")
  Match3Harness.Eq(Match3Util.Encode(Candidates), CandidateBytes, "\228\184\141\229\142\159\229\156\176\230\142\146\229\186\143\229\133\177\228\186\171\229\128\153\233\128\137")
  Board.level.restrictions["1,1"].throwTarget = false
  Effects = Catalog.Get("Abilities", "Throw").Build(RuleContext, 9, 6, "Roost")
  Match3Harness.Eq(#Effects, 2, "\228\189\142\228\188\152\229\133\136\228\184\141\229\190\151\232\182\138\232\191\135\231\166\129\230\173\162\227\128\129\233\187\132\232\137\178\230\136\150\231\137\185\230\174\138\230\163\139\229\173\144\232\181\132\230\160\188")
  for _, Position in ipairs(Candidates) do
    Board.level.restrictions["1," .. Position.c] = {
      lowPriorityThrow = {Roost = true}
    }
  end
  Match3Harness.Eq(Priority.BestTier(RuleContext, Candidates, "Roost"), Candidates, "\229\133\168\228\189\142\228\188\152\229\133\136\228\187\141\229\143\175\230\138\149\230\148\190")
  local SpreadBoard = Match3Harness.Board(2, 3, {
    {
      content = {type = "Venom"}
    },
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = {type = "Venom"}
    },
    {
      content = Match3Harness.Animal(2)
    },
    {
      content = {type = "Snow", hp = 1}
    },
    {
      content = Match3Harness.Animal(3)
    }
  })
  local SpreadContext = Match3Harness.Context(SpreadBoard, Catalog)
  SpreadBoard.level.restrictions = {
    ["1,2"] = {
      lowPriorityThrow = {Venom = true}
    },
    ["2,1"] = {
      lowPriorityThrow = {Venom = true}
    }
  }
  local Spread = Catalog.Get("Abilities", "Spread")
  Match3Harness.Eq(Spread.Build(SpreadContext, "Venom")[1].candidates, {
    {r = 2, c = 3}
  })
  SpreadBoard.level.restrictions["2,3"] = {
    lowPriorityThrow = {Venom = true}
  }
  Match3Harness.Eq(Spread.Build(SpreadContext, "Venom")[1].candidates, {
    {r = 1, c = 2},
    {r = 2, c = 1},
    {r = 2, c = 3}
  }, "\229\142\187\233\135\141\229\144\142\229\133\168\228\189\142\228\188\152\229\133\136\228\191\157\230\140\129\229\142\159\233\154\143\230\156\186\229\128\153\233\128\137\233\161\186\229\186\143")
  SpreadBoard.cells[1].content.type = "Octopus"
  SpreadBoard.level.restrictions["2,3"] = nil
  Match3Harness.Eq(Spread.Build(SpreadContext, "Venom", "venomSource")[1].candidates, {
    {r = 2, c = 3}
  }, "\231\171\160\233\177\188\229\146\140\230\175\146\230\182\178\229\133\177\229\144\140\230\138\149\230\148\190\228\187\141\230\140\137Venom\231\177\187\229\136\171\231\173\155\233\128\137\239\188\140\228\184\141\232\131\189\230\140\137\228\187\163\232\161\168\230\157\165\230\186\144\229\144\141\231\167\176\231\187\149\232\191\135\228\189\142\228\188\152\229\133\136")
  SpreadBoard.cells[1].content.type = "Venom"
  SpreadBoard.level.restrictions = nil
  local LegacyCandidates = Spread.Build(SpreadContext, "Venom")[1].candidates
  SpreadBoard.level.restrictions = {
    ["1,2"] = {
      lowPriorityThrow = {Roost = true}
    }
  }
  Match3Harness.Eq(Spread.Build(SpreadContext, "Venom")[1].candidates, LegacyCandidates, "\233\184\161\231\170\157\230\160\135\232\174\176\228\184\141\229\189\177\229\147\141\230\175\146\230\182\178")
  SpreadBoard.cells[6].cover = {type = "Cage", hp = 1}
  if 2 ~= #Spread.Build(SpreadContext, "Venom")[1].candidates then
    return Match3Failure.Reject("\230\153\174\233\128\154\228\188\152\229\133\136\232\162\171\233\148\129\230\151\182\228\184\141\232\131\189\232\142\183\229\190\151\232\181\132\230\160\188")
  end
  SpreadBoard.cells[2].content, SpreadBoard.cells[4].content = nil, nil
  Match3Harness.Eq(Spread.Build(SpreadContext, "Venom"), {}, "\230\137\128\230\156\137\231\155\174\230\160\135\233\157\158\230\179\149\230\151\182\228\184\141\229\143\145\233\154\143\230\156\186\233\128\137\230\139\169\232\175\183\230\177\130")
end

return Match3ThrowPriorityAbilityRuleTests
