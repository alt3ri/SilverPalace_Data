local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3DamageResolver = require(Match3ModulePath .. "Core/Match3DamageResolver")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3VenomTurnAbilityRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 4, {
    {
      content = {type = "Octopus"}
    },
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = {type = "Venom"}
    },
    {
      content = Match3Harness.Animal(2)
    }
  })
  local RuleContext = Match3Harness.Context(Board, Catalog)
  local RandomBefore = Match3Util.Encode(Board.rng)
  local Requests = Catalog.Get("Entities", "Octopus").Turn(RuleContext, Board.cells[1].content)
  Match3Harness.Eq(#Requests, 1)
  Match3Harness.Eq(#Catalog.Get("Entities", "Venom").Turn(RuleContext, Board.cells[3].content), 0)
  Match3Harness.Eq(Requests[1].candidates, {
    {r = 1, c = 2},
    {r = 1, c = 4}
  })
  Match3Harness.Eq(Match3Util.Encode(Board.rng), RandomBefore, "\230\158\154\228\184\190\229\128\153\233\128\137\228\184\141\232\131\189\230\143\144\229\137\141\230\182\136\232\180\185\233\154\143\230\156\186")
  Match3DamageResolver.Apply(Board, Catalog, RuleContext, Requests, Match3DamageResolver.NewRuntime())
  local VenomCount = 0
  for _, Cell in ipairs(Board.cells) do
    if Cell.content and Cell.content.type == "Venom" then
      VenomCount = VenomCount + 1
    end
  end
  Match3Harness.Eq(VenomCount, 2, "\229\164\154\228\184\170\230\186\144\228\184\141\232\131\189\233\135\141\229\164\141\230\138\149\230\148\190")
  Match3DamageResolver.Apply(Board, Catalog, RuleContext, RuleContext:Attack({
    RuleContext:Get(1, 3)
  }, "item"), Match3DamageResolver.NewRuntime())
  Match3Harness.Eq(#Catalog.Get("Entities", "Octopus").Turn(RuleContext, Board.cells[1].content), 0)
end

return Match3VenomTurnAbilityRuleTests
