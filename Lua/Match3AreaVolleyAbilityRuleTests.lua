local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3Context = require(Match3ModulePath .. "Core/Match3Context")
local Match3AreaVolleyResolver = require(Match3ModulePath .. "Core/Match3AreaVolleyResolver")

local function Match3AreaVolleyAbilityRuleTests(Catalog)
  local Cells = {}
  for Index = 1, 42 do
    Cells[Index] = {
      content = {
        type = "Animal",
        color = Index % 6 + 1
      }
    }
  end
  local Board = Match3Harness.Board(6, 7, Cells)
  local Context = Match3Context.New(Board, Catalog)
  local Ability = Catalog.Get("Abilities", "AreaVolley")
  local Seed = Board.rng.state
  local Requests = Ability.Build(Context, {
    id = 999,
    type = "SnowMonster"
  }, {r = 3, c = 3}, {
    count = 4,
    rows = 2,
    cols = 3,
    targetPolicy = "SeededLegalV1"
  })
  if 1 ~= #Requests or Requests[1].kind ~= "areaVolley" or Board.rng.state ~= Seed then
    return Match3Failure.Reject("Tests/Abilities/Match3AreaVolleyAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Hits = Match3AreaVolleyResolver.Apply(Board, Catalog, Context, Requests[1])
  if 24 ~= #Hits or Board.rng.state == Seed then
    return Match3Failure.Reject("Tests/Abilities/Match3AreaVolleyAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Origins = {}
  for Index = 1, #Hits, 6 do
    local First = Hits[Index]
    local Key = First.r .. "," .. First.c
    if Origins[Key] then
      return Match3Failure.Reject("\229\164\154\230\172\161\231\159\169\229\189\162\232\181\183\231\130\185\228\184\141\229\190\151\233\135\141\229\164\141")
    end
    Origins[Key] = true
    for Offset = 0, 5 do
      local Hit = Hits[Index + Offset]
      if Hit.attack ~= First.attack or Hit.r ~= First.r + math.floor(Offset / 3) or Hit.c ~= First.c + Offset % 3 then
        return Match3Failure.Reject("Tests/Abilities/Match3AreaVolleyAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  local Small = Match3Harness.Board(1, 3, {
    {
      content = {type = "Animal", color = 1}
    }
  })
  local SmallSeed = Small.rng.state
  if 0 ~= #Match3AreaVolleyResolver.Apply(Small, Catalog, Match3Context.New(Small, Catalog), Requests[1]) then
    return Match3Failure.Reject("Tests/Abilities/Match3AreaVolleyAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Small.rng.state ~= SmallSeed then
    return Match3Failure.Reject("\230\178\161\230\156\137\229\144\136\230\179\149\229\174\140\230\149\180\229\140\186\229\159\159\228\184\141\229\186\148\230\182\136\232\180\185\233\154\143\230\156\186")
  end
  local OneCandidate = Match3Harness.Board(2, 3, {
    {
      content = {type = "Animal", color = 1}
    }
  })
  local OneHits = Match3AreaVolleyResolver.Apply(OneCandidate, Catalog, Match3Context.New(OneCandidate, Catalog), Requests[1])
  if 6 ~= #OneHits then
    return Match3Failure.Reject("\229\143\170\230\156\137\228\184\128\228\184\170\229\144\136\230\179\149\232\181\183\231\130\185\229\143\170\230\148\187\229\135\187\228\184\128\230\172\161\239\188\140\228\184\141\233\135\141\229\164\141\229\155\155\233\129\141\229\135\145\230\149\176")
  end
  local NoTarget = Match3Harness.Board(2, 3, {
    {
      content = {
        type = "SuperBlocker"
      }
    }
  })
  local NoTargetSeed = NoTarget.rng.state
  if 0 ~= #Match3AreaVolleyResolver.Apply(NoTarget, Catalog, Match3Context.New(NoTarget, Catalog), Requests[1]) then
    return Match3Failure.Reject("Tests/Abilities/Match3AreaVolleyAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if NoTarget.rng.state ~= NoTargetSeed then
    return Match3Failure.Reject("\229\133\141\231\150\171\233\161\182\229\177\130\228\184\141\230\152\175\229\144\136\230\179\149\233\128\137\231\130\185\239\188\140\228\184\141\229\190\151\230\182\136\232\180\185\233\154\143\230\156\186")
  end
  if Match3Failure.Try(Ability.Validate, {
    count = 4,
    rows = 2,
    cols = 3,
    targetPolicy = "unknown"
  }) then
    return Match3Failure.Reject("Tests/Abilities/Match3AreaVolleyAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Failure.Try(Ability.Validate, {
    count = 4,
    rows = 2,
    cols = 3,
    targetPolicy = "SeededLegalV1",
    typo = true
  }) then
    return Match3Failure.Reject("Tests/Abilities/Match3AreaVolleyAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3AreaVolleyAbilityRuleTests
