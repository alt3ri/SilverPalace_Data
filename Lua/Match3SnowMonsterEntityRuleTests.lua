local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3Context = require(Match3ModulePath .. "Core/Match3Context")
local Match3DamageResolver = require(Match3ModulePath .. "Core/Match3DamageResolver")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3SnowMonsterFixtures = require(Match3ModulePath .. "Tests/Match3SnowMonsterFixtures")

local function Match3SnowMonsterEntityRuleTests(Catalog)
  local Level = Match3SnowMonsterFixtures.Level()
  if not Match3LevelValidator.Check(Level, Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3SnowMonsterEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Board = Match3BoardModel.New(Level)
  local Context = Match3Context.New(Board, Catalog)
  local Runtime = Match3DamageResolver.NewRuntime()
  local Head = Match3BoardModel.Get(Board, 3, 3).content
  if Context:Query(3, 3, "movable") or not not Context:Query(3, 4, "matchable") then
    return Match3Failure.Reject("Tests/Entities/Match3SnowMonsterEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Context:QuerySlot(3, 4, "content", "attackTarget") then
    return Match3Failure.Reject("Tests/Entities/Match3SnowMonsterEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Targets = {
    {r = 3, c = 3},
    {r = 3, c = 4},
    {r = 3, c = 4}
  }
  Match3DamageResolver.Apply(Board, Catalog, Context, Context:Attack(Targets, "special"), Runtime)
  if not Head.partCleared or not Match3BoardModel.Get(Board, 3, 4).content.partCleared then
    return Match3Failure.Reject("Tests/Entities/Match3SnowMonsterEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3BoardModel.Get(Board, 4, 3).content.partCleared or 20 ~= Board.score then
    return Match3Failure.Reject("Tests/Entities/Match3SnowMonsterEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Context:QuerySlot(3, 3, "content", "attackTarget") or not not Context:QuerySlot(3, 4, "content", "attackTarget") then
    return Match3Failure.Reject("Tests/Entities/Match3SnowMonsterEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3DamageResolver.Apply(Board, Catalog, Context, Context:Attack(Targets, "item"), Runtime)
  if 20 ~= Board.score or 0 ~= #Catalog.Get("Entities", "SnowMonster").Stable(Context, Head, {r = 3, c = 3}) then
    return Match3Failure.Reject("Tests/Entities/Match3SnowMonsterEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Patch in ipairs({
    {hp = 4},
    {partCleared = true},
    {targetPolicy = "Original"},
    {waitingSkillMark = true}
  }) do
    local Invalid = Match3Util.Copy(Level)
    for Field, Value in pairs(Patch) do
      Invalid.cells[21].content[Field] = Value
    end
    if Match3Failure.Try(Match3LevelValidator.Check, Invalid, Catalog) then
      return Match3Failure.Reject("Tests/Entities/Match3SnowMonsterEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
end

return Match3SnowMonsterEntityRuleTests
