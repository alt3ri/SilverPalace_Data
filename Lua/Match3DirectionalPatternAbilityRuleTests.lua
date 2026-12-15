local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3MagicStoneFixtures = require(Match3ModulePath .. "Tests/Match3MagicStoneFixtures")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3DirectionalPatternAbilityRuleTests(Catalog)
  local Ability = Catalog.Get("Abilities", "DirectionalPattern")
  local Offsets = Match3MagicStoneFixtures.Entity().attackOffsets
  local Original = Match3Util.Copy(Offsets)
  local Board = Match3Harness.Board(7, 7)
  local Context = Match3Harness.Context(Board, Catalog)
  for _, Direction in ipairs({
    0,
    10,
    20,
    30
  }) do
    local Requests = Ability.Build(Context, {r = 4, c = 4}, Offsets, Direction, 99)
    if 9 ~= #Requests then
      return Match3Failure.Reject("Tests/Abilities/Match3DirectionalPatternAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local Seen, LastRow, LastColumn = {}, 0, 0
    for _, Request in ipairs(Requests) do
      if Request.source ~= "special" or 99 ~= Request.excludedEntityId then
        return Match3Failure.Reject("Tests/Abilities/Match3DirectionalPatternAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if not (LastRow < Request.r) and (Request.r ~= LastRow or not (LastColumn < Request.c)) then
        return Match3Failure.Reject("\232\175\183\230\177\130\229\191\133\233\161\187\229\155\186\229\174\154\232\161\140\229\136\151\230\142\146\229\186\143")
      end
      LastRow, LastColumn = Request.r, Request.c
      Seen[Request.r .. "," .. Request.c] = true
    end
    if not Seen["4,4"] then
      return Match3Failure.Reject("Tests/Abilities/Match3DirectionalPatternAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local FarPoint = ({
      [0] = "2,4",
      [10] = "4,6",
      [20] = "6,4",
      [30] = "4,2"
    })[Direction]
    if not Seen[FarPoint] then
      return Match3Failure.Reject("\230\151\139\232\189\172\230\150\185\229\144\145\228\184\141\231\172\166")
    end
    if 0 == Direction and (not (not Seen["2,1"] and not Seen["3,2"] and not Seen["4,3"] and Seen["2,2"]) or not Seen["3,3"]) then
      return Match3Failure.Reject("Tests/Abilities/Match3DirectionalPatternAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  Match3Harness.Eq(Offsets, Original, "\230\151\139\232\189\172\228\184\141\232\131\189\230\148\185\229\134\153\229\142\159\229\167\139\230\156\157\228\184\138\230\149\176\231\187\132")
  Board.cells[11].hole = true
  if 8 ~= #Ability.Build(Context, {r = 4, c = 4}, Offsets, 0) then
    return Match3Failure.Reject("Tests/Abilities/Match3DirectionalPatternAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 1 ~= #Ability.Build(Context, {r = 1, c = 1}, Offsets, 0) then
    return Match3Failure.Reject("Tests/Abilities/Match3DirectionalPatternAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Invalid in ipairs({
    {
      {0, 0}
    },
    {
      {-1, 0},
      {-1, 0}
    },
    {
      {0.5, 0}
    },
    {
      {-9, 0}
    },
    {
      {"-1", 0}
    }
  }) do
    if Match3Failure.Try(Ability.Validate, Invalid) then
      return Match3Failure.Reject("Tests/Abilities/Match3DirectionalPatternAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local Sparse = {
    [1] = {-1, 0},
    [3] = {-2, 0}
  }
  if Match3Failure.Try(Ability.Validate, Sparse) then
    return Match3Failure.Reject("Tests/Abilities/Match3DirectionalPatternAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Failure.Try(Ability.Build, Context, {r = 4, c = 4}, Offsets, 5) then
    return Match3Failure.Reject("Tests/Abilities/Match3DirectionalPatternAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Failure.Try(Context.Attack, Context, {}, "special", {ExcludedEntityId = 0}) then
    return Match3Failure.Reject("Tests/Abilities/Match3DirectionalPatternAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3DirectionalPatternAbilityRuleTests
