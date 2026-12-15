local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Fixtures = require(Match3ModulePath .. "Tests/Match3BigEyeMonsterFixtures")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3DamageResolver = require(Match3ModulePath .. "Core/Match3DamageResolver")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3BigEyeMonsterEntityRuleTests(Catalog)
  local Rule = Catalog.Get("Entities", "BigEyeMonster")
  for _, Source in ipairs({
    "match",
    "special",
    "item"
  }) do
    local Board = Match3BoardModel.New(Match3Fixtures.Level())
    local Context = Match3Harness.Context(Board, Catalog)
    local Runtime = Match3DamageResolver.NewRuntime()
    local Entity = Board.cells[25].content
    if not Match3BoardModel.Query(Board, Board.cells[25], "movable", Catalog) then
      return Match3Failure.Reject("Tests/Entities/Match3BigEyeMonsterEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if not Match3BoardModel.Query(Board, Board.cells[25], "matchable", Catalog) then
      return Match3Failure.Reject("Tests/Entities/Match3BigEyeMonsterEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Match3BoardModel.Query(Board, Board.cells[25], "shuffleable", Catalog) then
      return Match3Failure.Reject("Tests/Entities/Match3BigEyeMonsterEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Match3BoardModel.Query(Board, Board.cells[25], "specialConvertible", Catalog) then
      return Match3Failure.Reject("Tests/Entities/Match3BigEyeMonsterEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3DamageResolver.Apply(Board, Catalog, Context, Context:Attack({
      Board.cells[25]
    }, "adjacent"), Runtime)
    if 4 ~= Entity.hp or 0 ~= Board.score then
      return Match3Failure.Reject("Tests/Entities/Match3BigEyeMonsterEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    for HitIndex = 1, 4 do
      local Requests = Context:Attack({
        Board.cells[25]
      }, Source)
      Match3DamageResolver.Apply(Board, Catalog, Context, Requests, Runtime)
      Match3DamageResolver.Apply(Board, Catalog, Context, Requests, Runtime)
      if Entity.hp ~= math.max(1, 4 - HitIndex) or Board.score ~= HitIndex * 10 then
        return Match3Failure.Reject("Tests/Entities/Match3BigEyeMonsterEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
    if not Entity.ready or not not Match3BoardModel.Query(Board, Board.cells[25], "matchable", Catalog) then
      return Match3Failure.Reject("Tests/Entities/Match3BigEyeMonsterEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3DamageResolver.Apply(Board, Catalog, Context, Context:Attack({
      Board.cells[25]
    }, Source), Runtime)
    if 40 ~= Board.score or 1 ~= Entity.hp then
      return Match3Failure.Reject("Tests/Entities/Match3BigEyeMonsterEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local Before = Match3Util.Copy(Entity)
    local Requests = Rule.Stable(Context, Entity, Board.cells[25])
    if 1 ~= #Requests or Requests[1].id ~= Entity.id or 4 ~= Requests[1].resetPatch.hp then
      return Match3Failure.Reject("Tests/Entities/Match3BigEyeMonsterEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3Harness.Eq(Entity, Before)
    Board.cells[25].cover = Match3BoardModel.Entity(Board, {type = "Cage", hp = 1})
    if Match3BoardModel.Query(Board, Board.cells[25], "movable", Catalog) then
      return Match3Failure.Reject("Tests/Entities/Match3BigEyeMonsterEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  for _, Field in ipairs({
    "directions",
    "initColors",
    "scope",
    "policy",
    "selection",
    "hp",
    "color",
    "special",
    "ready",
    "goal"
  }) do
    local Level = Match3Fixtures.Level()
    local Entity = Level.cells[25].content
    if "directions" == Field or "initColors" == Field then
      Entity[Field] = {}
    elseif "scope" == Field then
      Entity.activationScope = nil
    elseif "policy" == Field then
      Entity.releasePolicy = "Unknown"
    elseif "selection" == Field then
      Entity.selectionPolicy = nil
    elseif "hp" == Field then
      Entity.hp = 5
    elseif "color" == Field then
      Entity.color = 7
    elseif "special" == Field then
      Entity.special = "LineH"
    elseif "ready" == Field then
      Entity.ready = true
    else
      Level.goals[1] = {
        kind = "EntityClear",
        type = "BigEyeMonster",
        count = 1
      }
    end
    if Match3Failure.Try(Match3LevelValidator.Check, Level, Catalog) then
      return Match3Failure.Reject("\233\157\158\230\179\149\229\174\158\228\189\147\229\173\151\230\174\181\229\191\133\233\161\187\230\139\146\231\187\157\239\188\154" .. Field)
    end
  end
end

return Match3BigEyeMonsterEntityRuleTests
