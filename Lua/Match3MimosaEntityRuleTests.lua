local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Fixtures = require(Match3ModulePath .. "Tests/Match3MimosaFixtures")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3DamageResolver = require(Match3ModulePath .. "Core/Match3DamageResolver")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")

local function Match3MimosaEntityRuleTests(Catalog)
  for _, State in ipairs({
    0,
    10,
    20,
    30
  }) do
    local Board, Context, Runtime = Match3Fixtures.Direct(Catalog, State, 4, 4)
    local Head = Board.cells[25].content
    local RandomBefore = Match3Util.Copy(Board.rng)
    for _, Property in ipairs({
      "movable",
      "swappable",
      "matchable",
      "collectible"
    }) do
      if Match3BoardModel.Query(Board, Board.cells[25], Property, Catalog) then
        return Match3Failure.Reject("Tests/Entities/Match3MimosaEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
    Match3Fixtures.Grow(Board, Catalog, Context, Runtime, 4, 4)
    if 2 ~= Match3Fixtures.Count(Board) then
      return Match3Failure.Reject("Tests/Entities/Match3MimosaEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Board.events = {}
    Match3Fixtures.Grow(Board, Catalog, Context, Runtime, 4, 4)
    if 3 ~= Match3Fixtures.Count(Board) then
      return Match3Failure.Reject("\233\129\135\232\190\185\231\149\140\228\187\133\229\137\169\228\184\128\230\160\188\230\151\182\229\174\158\233\153\133\229\135\143\229\176\145\239\188\140\228\184\141\232\182\138\231\149\140")
    end
    if not Match3BoardModel.Check(Board, Catalog) then
      return Match3Failure.Reject("Tests/Entities/Match3MimosaEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3DamageResolver.Apply(Board, Catalog, Context, Context:Attack({
      {r = 4, c = 4}
    }, "item"), Runtime)
    if 0 ~= Match3Fixtures.Count(Board) or Board.cells[25].content.id ~= Head.id or 0 ~= Board.score then
      return Match3Failure.Reject("Tests/Entities/Match3MimosaEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3Fixtures.Grow(Board, Catalog, Context, Runtime, 4, 4)
    if 0 ~= Match3Fixtures.Count(Board) then
      return Match3Failure.Reject("\229\143\151\229\135\187\229\145\189\228\187\164\230\156\171\229\176\190\228\184\141\229\190\151\229\134\141\233\149\191")
    end
    Match3Harness.Eq(Board.rng, RandomBefore, "\231\148\159\233\149\191/\229\155\158\230\148\182\228\184\141\232\131\189\230\182\136\232\180\185\232\167\132\229\136\153\233\154\143\230\156\186")
  end
  for _, Barrier in ipairs({
    "hole",
    "snow",
    "cover",
    "rope"
  }) do
    local Board, Context, Runtime = Match3Fixtures.Direct(Catalog)
    if "hole" == Barrier then
      Board.cells[24] = {
        r = 4,
        c = 3,
        hole = true
      }
    elseif "snow" == Barrier then
      Board.cells[24].content = Match3BoardModel.Entity(Board, {type = "Snow", hp = 5})
    elseif "cover" == Barrier then
      Board.cells[24].cover = Match3BoardModel.Entity(Board, {type = "Cage", hp = 1})
    else
      Board.level.ropes = {
        [Match3BoardModel.Edge(4, 2, 4, 3)] = true
      }
    end
    Match3Fixtures.Grow(Board, Catalog, Context, Runtime)
    if 1 ~= Match3Fixtures.Count(Board) or not not Board.cells[25].cover then
      return Match3Failure.Reject("\228\184\141\229\190\151\232\183\179\232\191\135\233\152\187\230\140\161\239\188\154" .. Barrier)
    end
  end
  local Board, Context, Runtime = Match3Fixtures.Direct(Catalog)
  local Attack = Context:Attack({
    {r = 4, c = 1}
  }, "adjacent")
  Match3DamageResolver.Apply(Board, Catalog, Context, Attack, Runtime)
  Match3DamageResolver.Apply(Board, Catalog, Context, Attack, Runtime)
  if 1 ~= Context:CountEntityEvents("reacted", Board.cells[22].content.id) then
    return Match3Failure.Reject("Tests/Entities/Match3MimosaEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Fixtures.Grow(Board, Catalog, Context, Runtime)
  if 0 ~= Match3Fixtures.Count(Board) then
    return Match3Failure.Reject("\230\151\160\232\151\164\232\148\147\231\154\132\229\164\180\233\131\168\229\143\151\229\135\187\228\187\141\230\138\145\229\136\182\231\148\159\233\149\191")
  end
  Board.events = {}
  Board.status = "won"
  Match3Fixtures.Grow(Board, Catalog, Context, Runtime)
  if 0 ~= Match3Fixtures.Count(Board) then
    return Match3Failure.Reject("\233\128\154\229\133\179\229\165\150\229\138\177\228\184\141\232\131\189\231\187\167\231\187\173\231\148\159\233\149\191")
  end
  for _, Change in ipairs({
    "hp",
    "state",
    "policy",
    "level",
    "attacked",
    "goal",
    "vine"
  }) do
    local Level = Match3Util.Copy(require(Match3ModulePath .. "Data/Match3MimosaDemoLevel"))
    local Head = Level.cells[22].content
    if "hp" == Change then
      Head.hp = 1
    elseif "state" == Change then
      Head.state = 1
    elseif "policy" == Change then
      Head.growthPolicy = nil
    elseif "level" == Change then
      Head.level = 1
    elseif "attacked" == Change then
      Head.attacked = false
    elseif "vine" == Change then
      Level.cells[23].cover = {type = "MimosaVine"}
    else
      Level.goals[1] = {
        kind = "EntityClear",
        type = "Mimosa",
        count = 1
      }
    end
    if Match3Failure.Try(Match3LevelValidator.Check, Level, Catalog) then
      return Match3Failure.Reject("\233\157\158\230\179\149\229\173\151\230\174\181\229\186\148\230\152\142\231\161\174\230\139\146\231\187\157\239\188\154" .. Change)
    end
  end
end

return Match3MimosaEntityRuleTests
