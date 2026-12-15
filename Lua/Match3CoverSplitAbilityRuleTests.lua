local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3CoverResolver = require(Match3ModulePath .. "Core/Match3CoverResolver")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3CoverSplitAbilityRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 3, {
    {
      content = Match3Harness.Animal(1),
      cover = {
        type = "BrownCuteBall",
        ready = true
      }
    },
    {
      content = Match3Harness.Animal(2)
    },
    {
      content = Match3Harness.Animal(3),
      cover = {
        type = "BrownCuteBall",
        ready = true
      }
    }
  })
  local Requests = {}
  for _, Index in ipairs({1, 3}) do
    Requests[#Requests + 1] = Catalog.Get("Abilities", "CoverSplit").Build(Match3Harness.Context(Board, Catalog), Board.cells[Index].cover, Board.cells[Index], {
      spec = {
        type = "GreyCuteBall",
        hp = 1
      }
    })[1]
  end
  local WrongHost = Match3Util.Copy(Requests[1])
  WrongHost.hostId = -1
  local Before = Match3Util.Encode(Board)
  if 0 ~= Match3CoverResolver.Split(Board, Catalog, WrongHost) then
    return Match3Failure.Reject("Tests/Abilities/Match3CoverSplitAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(Board), Before)
  if 2 ~= Match3CoverResolver.Split(Board, Catalog, Requests[1]) then
    return Match3Failure.Reject("Tests/Abilities/Match3CoverSplitAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local RandomAfterFirst = Match3Util.Encode(Board.rng)
  if 1 ~= Match3CoverResolver.Split(Board, Catalog, Requests[2]) then
    return Match3Failure.Reject("\229\142\159\230\160\188\228\184\141\228\188\154\232\162\171\233\130\187\230\157\165\230\186\144\230\138\162\232\181\176")
  end
  if 0 ~= Match3CoverResolver.Split(Board, Catalog, Requests[1]) then
    return Match3Failure.Reject("Tests/Abilities/Match3CoverSplitAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(Board.rng), RandomAfterFirst)
  local Removed, Spawned = 0, 0
  for _, Event in ipairs(Board.events) do
    Removed = Removed + (Event.kind == "removed" and 1 or 0)
    Spawned = Spawned + (Event.kind == "spawned" and 1 or 0)
  end
  if 2 ~= Removed or 3 ~= Spawned or 0 ~= Board.score then
    return Match3Failure.Reject("Tests/Abilities/Match3CoverSplitAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Cell in ipairs(Board.cells) do
    if Cell.cover.type ~= "GreyCuteBall" then
      return Match3Failure.Reject("Tests/Abilities/Match3CoverSplitAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local Invalid = Match3Util.Copy(Requests[1])
  Invalid.spec = {type = "Unknown"}
  if Match3Failure.Try(Match3CoverResolver.Split, Board, Catalog, Invalid) then
    return Match3Failure.Reject("Tests/Abilities/Match3CoverSplitAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3CoverSplitAbilityRuleTests
