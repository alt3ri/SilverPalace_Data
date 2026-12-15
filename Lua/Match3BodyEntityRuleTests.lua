local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3FootprintFixtures = require(Match3ModulePath .. "Tests/Match3FootprintFixtures")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")
local Match3EntitySpecValidator = require(Match3ModulePath .. "Core/Match3EntitySpecValidator")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3BodyEntityRuleTests(Catalog)
  local Level = Match3FootprintFixtures.Level(Catalog, "SeaPenguin", nil, 1)
  local BodyIndex = 2 * Level.cols + 2
  local Body = Level.cells[BodyIndex].underlay
  Match3EntitySpecValidator.Check(Body, "underlay", Catalog)
  if Catalog.Get("Entities", "Body").Hit(nil, Body, nil, {source = "special"}).remove then
    return Match3Failure.Reject("Tests/Entities/Match3BodyEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Mutation in ipairs({
    "type",
    "pos",
    "extra",
    "hp",
    "orphan",
    "goal"
  }) do
    local Invalid = Match3Util.Copy(Level)
    local InvalidBody = Invalid.cells[BodyIndex].underlay
    if "type" == Mutation then
      InvalidBody.headItemType = "Body"
    elseif "pos" == Mutation then
      InvalidBody.headPos = {r = 3, c = 2}
    elseif "extra" == Mutation then
      InvalidBody.headPos.axis = 1
    elseif "hp" == Mutation then
      InvalidBody.hp = 1
    elseif "orphan" == Mutation then
      Invalid.cells[Level.cols + 2].underlay = nil
    else
      Invalid.goals = {
        {
          kind = "EntityClear",
          type = "Body",
          count = 1
        }
      }
    end
    if Match3Failure.Try(Match3LevelValidator.Check, Invalid, Catalog) then
      return Match3Failure.Reject(Mutation)
    end
  end
end

return Match3BodyEntityRuleTests
