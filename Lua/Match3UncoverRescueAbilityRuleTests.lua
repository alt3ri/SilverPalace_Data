local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3FootprintFixtures = require(Match3ModulePath .. "Tests/Match3FootprintFixtures")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3FootprintResolver = require(Match3ModulePath .. "Core/Match3FootprintResolver")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3UncoverRescueAbilityRuleTests(Catalog)
  local Board = Match3BoardModel.New(Match3FootprintFixtures.Level(Catalog, "SeaPenguin", nil, nil))
  local HeadCell = Match3BoardModel.Get(Board, 2, 2)
  local BodyCell = Match3BoardModel.Get(Board, 3, 2)
  local Before = Match3Util.Encode(Board)
  local Requests = Catalog.Get("Abilities", "UncoverRescue").Build(Match3Harness.Context(Board, Catalog), HeadCell.underlay, HeadCell, "underlay")
  if 1 ~= #Requests or 2 ~= #Requests[1].parts then
    return Match3Failure.Reject("Tests/Abilities/Match3UncoverRescueAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(Board), Before)
  local Invalid = Match3Util.Copy(Requests[1])
  Invalid.id = -1
  if Match3FootprintResolver.Rescue(Board, Catalog, Invalid) then
    return Match3Failure.Reject("Tests/Abilities/Match3UncoverRescueAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Invalid = Match3Util.Copy(Requests[1])
  Invalid.parts[2].id = -1
  if Match3FootprintResolver.Rescue(Board, Catalog, Invalid) then
    return Match3Failure.Reject("Tests/Abilities/Match3UncoverRescueAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  BodyCell.ground = Match3BoardModel.Entity(Board, {type = "Ice", hp = 1})
  if Match3FootprintResolver.Rescue(Board, Catalog, Requests[1]) then
    return Match3Failure.Reject("Tests/Abilities/Match3UncoverRescueAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  BodyCell.ground = nil
  if not (HeadCell.underlay and BodyCell.underlay) or 0 ~= #Board.events then
    return Match3Failure.Reject("Tests/Abilities/Match3UncoverRescueAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local RandomBefore = Match3Util.Encode(Board.rng)
  if not Match3FootprintResolver.Rescue(Board, Catalog, Requests[1]) then
    return Match3Failure.Reject("Tests/Abilities/Match3UncoverRescueAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3FootprintResolver.Rescue(Board, Catalog, Requests[1]) then
    return Match3Failure.Reject("Tests/Abilities/Match3UncoverRescueAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if HeadCell.underlay or BodyCell.underlay or 1 ~= #Board.events or Board.events[1].kind ~= "rescued" then
    return Match3Failure.Reject("Tests/Abilities/Match3UncoverRescueAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 1 ~= Board.goals[1].progress or 0 ~= Board.score then
    return Match3Failure.Reject("Tests/Abilities/Match3UncoverRescueAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(Board.rng), RandomBefore)
end

return Match3UncoverRescueAbilityRuleTests
