local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Fixtures = require(Match3ModulePath .. "Tests/Match3MimosaFixtures")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3Resolver = require(Match3ModulePath .. "Core/Match3DirectionalCoverResolver")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3DirectionalCoverAbilityRuleTests(Catalog)
  local Board, Context, Runtime = Match3Fixtures.Direct(Catalog)
  local Before = Match3Util.Copy(Board)
  local Request = Catalog.Get("Abilities", "DirectionalCover").Build(Context, Context:Get(4, 1).content, Context:Get(4, 1), "grow")[1]
  Match3Harness.Eq(Board, Before, "\230\158\132\233\128\160\232\131\189\229\138\155\228\184\141\229\190\151\229\134\153\230\157\131\229\168\129\231\138\182\230\128\129")
  local Stale = Match3Util.Copy(Request)
  Stale.id = 999999
  if Match3Resolver.Apply(Board, Catalog, Stale) then
    return Match3Failure.Reject("Tests/Abilities/Match3DirectionalCoverAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Board, Before)
  Board.cells[28].content = Match3BoardModel.Entity(Board, {
    type = "Mimosa",
    state = 30,
    growthPolicy = "ValidSwapEndV1"
  })
  local FirstId, SecondId = Board.cells[22].content.id, Board.cells[28].content.id
  Match3Fixtures.Grow(Board, Catalog, Context, Runtime)
  Match3Fixtures.Grow(Board, Catalog, Context, Runtime, 4, 7)
  Board.events = {}
  Match3Fixtures.Grow(Board, Catalog, Context, Runtime)
  Match3Fixtures.Grow(Board, Catalog, Context, Runtime, 4, 7)
  if 3 ~= Match3Fixtures.Count(Board, FirstId) or 2 ~= Match3Fixtures.Count(Board, SecondId) then
    return Match3Failure.Reject("Tests/Abilities/Match3DirectionalCoverAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Retract = Catalog.Get("Abilities", "DirectionalCover").Build(Context, Context:Get(4, 1).content, Context:Get(4, 1), "retract", true)[1]
  if not Match3Resolver.Apply(Board, Catalog, Retract) then
    return Match3Failure.Reject("Tests/Abilities/Match3DirectionalCoverAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 2 ~= Match3Fixtures.Count(Board, SecondId) then
    return Match3Failure.Reject("\228\184\141\232\131\189\230\148\182\229\155\158\229\133\182\228\187\150\230\157\165\230\186\144\231\154\132\232\151\164\232\148\147")
  end
  if not Match3BoardModel.Check(Board, Catalog) then
    return Match3Failure.Reject("Tests/Abilities/Match3DirectionalCoverAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Invalid = Match3Util.Copy(Board)
  Invalid.cells[26].cover.ownerId = 99999
  if Match3Failure.Try(Match3Resolver.Check, Invalid, Catalog) then
    return Match3Failure.Reject("\229\173\164\229\132\191\229\186\148\230\139\146\231\187\157")
  end
  Invalid = Match3Util.Copy(Board)
  Invalid.cells[27].cover = nil
  if Match3Failure.Try(Match3Resolver.Check, Invalid, Catalog) then
    return Match3Failure.Reject("\228\184\173\233\151\180\230\150\173\232\163\130\229\186\148\230\139\146\231\187\157")
  end
  Invalid = Match3Util.Copy(Board)
  Invalid.cells[26].cover.state = 10
  if Match3Failure.Try(Match3Resolver.Check, Invalid, Catalog) then
    return Match3Failure.Reject("\233\131\168\228\187\182\230\150\185\229\144\145\228\184\141\228\184\128\232\135\180\229\186\148\230\139\146\231\187\157")
  end
  for _, Value in ipairs({
    0,
    1.5,
    30,
    "1"
  }) do
    local Bad = Match3Util.Copy(Retract)
    Bad.fromIndex = Value
    if Match3Failure.Try(Match3Resolver.Apply, Board, Catalog, Bad) then
      return Match3Failure.Reject("\233\157\158\230\179\149\230\136\170\229\176\190\231\180\162\229\188\149\229\186\148\230\139\146\231\187\157")
    end
  end
end

return Match3DirectionalCoverAbilityRuleTests
