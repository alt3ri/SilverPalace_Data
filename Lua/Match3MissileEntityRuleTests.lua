local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3GravityResolver = require(Match3ModulePath .. "Core/Match3GravityResolver")
local Match3DamageResolver = require(Match3ModulePath .. "Core/Match3DamageResolver")
local Match3ResolvePipeline = require(Match3ModulePath .. "Core/Match3ResolvePipeline")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3MissileEntityRuleTests(Catalog)
  local Board = Match3Harness.Board(2, 1, {
    {
      content = {
        type = "Missile",
        hp = 3,
        attackCount = 81
      }
    },
    {}
  })
  if not Match3LevelValidator.Check(Board.level, Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3MissileEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3BoardModel.Query(Board, Board.cells[1], "movable", Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3MissileEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3BoardModel.Query(Board, Board.cells[1], "matchable", Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3MissileEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3BoardModel.Query(Board, Board.cells[1], "shuffleable", Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3MissileEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local EntityId = Board.cells[1].content.id
  local RuleContext = Match3Harness.Context(Board, Catalog)
  Match3GravityResolver.Resolve(Board, Catalog, RuleContext)
  Match3Harness.Eq(Board.cells[2].content.id, EntityId)
  local Runtime = Match3DamageResolver.NewRuntime()
  for HitIndex, Source in ipairs({
    "adjacent",
    "special",
    "item"
  }) do
    local Effects = RuleContext:Attack({
      {r = 2, c = 1},
      {r = 2, c = 1}
    }, Source)
    Match3DamageResolver.Apply(Board, Catalog, RuleContext, Effects, Runtime)
    Match3Harness.Eq(Board.score, HitIndex * 10, "\229\144\140\228\184\128\230\172\161\230\148\187\229\135\187\233\135\141\229\164\141\230\160\188\229\143\170\229\135\143\228\184\128\229\177\130")
  end
  if not Board.cells[2].content.ready or not Match3BoardModel.Check(Board) then
    return Match3Failure.Reject("Tests/Entities/Match3MissileEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(#Catalog.Get("Entities", "Missile").Stable(RuleContext, {id = 9, hp = 2}, {r = 2, c = 1}), 0)
  Match3ResolvePipeline.Run(Board, Catalog, RuleContext, {}, nil, false, Runtime)
  if Board.cells[2].content then
    return Match3Failure.Reject("\230\178\161\230\156\137\229\144\136\230\179\149\231\155\174\230\160\135\228\187\141\230\173\163\229\184\184\233\135\138\230\148\190\229\185\182\231\167\187\233\153\164")
  end
  Match3Harness.Eq(Board.score, 30, "\233\135\138\230\148\190\228\184\141\233\135\141\229\164\141\229\162\158\229\138\160\232\147\132\231\167\175\229\136\134")
  local Removed = 0
  for _, Event in ipairs(Board.events) do
    if Event.kind == "removed" and Event.id == EntityId then
      Removed = Removed + 1
    end
  end
  Match3Harness.Eq(Removed, 1)
  Board.cells[2].content = Match3BoardModel.Entity(Board, Match3Harness.Animal(1))
  local ReplacementId = Board.cells[2].content.id
  Match3DamageResolver.Apply(Board, Catalog, RuleContext, {
    {
      kind = "release",
      id = EntityId,
      r = 2,
      c = 1,
      slot = "content",
      ability = "TargetAttack",
      parameters = {count = 1}
    }
  }, Runtime)
  Match3Harness.Eq(Board.cells[2].content.id, ReplacementId, "\232\191\159\229\136\176\233\135\138\230\148\190\228\184\141\232\131\189\231\167\187\233\153\164\230\155\191\228\187\163\229\174\158\228\189\147")
  for _, Count in ipairs({
    0,
    82,
    1.5,
    "1"
  }) do
    Board.level.cells[1].content.attackCount = Count
    if Match3Failure.Try(Match3LevelValidator.Check, Board.level, Catalog) then
      return Match3Failure.Reject("Tests/Entities/Match3MissileEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local Original = Match3Harness.Board(1, 2, {
    {
      content = {type = "Missile", hp = 1}
    },
    {
      content = Match3Harness.Animal(2)
    }
  })
  local Before = Match3Util.Encode(Original)
  local FailingCatalog = {
    MechanismQueries = Catalog.MechanismQueries
  }
  
  function FailingCatalog.Get(Category, Id)
    if "Abilities" == Category and "TargetAttack" == Id then
      return Match3Failure.Reject("\230\181\139\232\175\149\239\188\154\229\183\178\231\167\187\233\153\164\233\135\138\230\148\190\230\186\144\228\185\139\229\144\142\232\131\189\229\138\155\229\164\177\232\180\165")
    end
    return Catalog.Get(Category, Id)
  end
  
  local Final, Result = Match3CommandExecutor.Execute(Original, {
    kind = "item",
    item = "Hammer",
    r = 1,
    c = 1
  }, FailingCatalog)
  if Result.ok or Final ~= Original or Result.trace or 0 ~= #Result.events then
    return Match3Failure.Reject("Tests/Entities/Match3MissileEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(Original), Before, "\232\131\189\229\138\155\229\164\177\232\180\165\230\149\180\230\173\165\229\155\158\230\187\154\229\186\147\229\173\152/\230\186\144/\229\136\134\230\149\176/\233\154\143\230\156\186")
end

return Match3MissileEntityRuleTests
