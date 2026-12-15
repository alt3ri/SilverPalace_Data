local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Fixtures = require(Match3ModulePath .. "Tests/Match3MimosaFixtures")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3DamageResolver = require(Match3ModulePath .. "Core/Match3DamageResolver")

local function Match3MimosaVineEntityRuleTests(Catalog)
  local Board, Context, Runtime = Match3Fixtures.Direct(Catalog)
  Match3Fixtures.Grow(Board, Catalog, Context, Runtime)
  Board.events = {}
  Match3Fixtures.Grow(Board, Catalog, Context, Runtime)
  if 4 ~= Match3Fixtures.Count(Board) then
    return Match3Failure.Reject("Tests/Entities/Match3MimosaVineEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local HostId = Board.cells[24].content.id
  if Match3BoardModel.Query(Board, Board.cells[24], "swappable", Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3MimosaVineEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3BoardModel.Query(Board, Board.cells[24], "movable", Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3MimosaVineEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3BoardModel.Query(Board, Board.cells[24], "matchable", Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3MimosaVineEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3DamageResolver.Apply(Board, Catalog, Context, Context:Attack({
    {r = 4, c = 3}
  }, "adjacent"), Runtime)
  if 4 ~= Match3Fixtures.Count(Board) or Board.cells[24].content.id ~= HostId then
    return Match3Failure.Reject("Tests/Entities/Match3MimosaVineEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Board.cells[24].ground = Match3BoardModel.Entity(Board, {type = "Ice", hp = 2})
  Match3DamageResolver.Apply(Board, Catalog, Context, Context:Attack({
    {r = 4, c = 3}
  }, "match"), Runtime)
  if 1 ~= Match3Fixtures.Count(Board) or 1 ~= Board.cells[23].cover.segmentIndex then
    return Match3Failure.Reject("Tests/Entities/Match3MimosaVineEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Board.cells[24].content or 1 ~= Board.cells[24].ground.hp or 20 ~= Board.score then
    return Match3Failure.Reject("Tests/Entities/Match3MimosaVineEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3BoardModel.Check(Board, Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3MimosaVineEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Multiple, MultipleContext, MultipleRuntime = Match3Fixtures.Direct(Catalog)
  Match3Fixtures.Grow(Multiple, Catalog, MultipleContext, MultipleRuntime)
  Multiple.events = {}
  Match3Fixtures.Grow(Multiple, Catalog, MultipleContext, MultipleRuntime)
  Match3DamageResolver.Apply(Multiple, Catalog, MultipleContext, MultipleContext:Attack({
    {r = 4, c = 3},
    {r = 4, c = 4},
    {r = 4, c = 5},
    {r = 4, c = 3}
  }, "match"), MultipleRuntime)
  if 1 ~= Match3Fixtures.Count(Multiple) or 30 ~= Multiple.score then
    return Match3Failure.Reject("Tests/Entities/Match3MimosaVineEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Multiple.cells[24].content or Multiple.cells[25].content or not not Multiple.cells[26].content then
    return Match3Failure.Reject("Tests/Entities/Match3MimosaVineEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3BoardModel.Check(Multiple, Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3MimosaVineEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Source in ipairs({"special", "item"}) do
    local Direct, DirectContext, DirectRuntime = Match3Fixtures.Direct(Catalog)
    Match3Fixtures.Grow(Direct, Catalog, DirectContext, DirectRuntime)
    local OriginalHost = Direct.cells[24].content.id
    local Attack = DirectContext:Attack({
      {r = 4, c = 3},
      {r = 4, c = 3}
    }, Source)
    Match3DamageResolver.Apply(Direct, Catalog, DirectContext, Attack, DirectRuntime)
    Match3DamageResolver.Apply(Direct, Catalog, DirectContext, Attack, DirectRuntime)
    if 0 ~= Match3Fixtures.Count(Direct) or Direct.cells[24].content.id ~= OriginalHost or 0 ~= Direct.score then
      return Match3Failure.Reject("\230\148\182\229\155\158\229\144\142\229\144\140\230\148\187\229\135\187\228\184\141\232\131\189\233\135\141\229\164\141\231\169\191\233\128\143\229\134\133\233\131\168\229\138\168\231\137\169")
    end
    if Direct.cells[22].content.type ~= "Mimosa" then
      return Match3Failure.Reject("Tests/Entities/Match3MimosaVineEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
end

return Match3MimosaVineEntityRuleTests
