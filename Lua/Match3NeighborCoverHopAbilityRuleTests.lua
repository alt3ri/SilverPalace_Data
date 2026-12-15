local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3CoverResolver = require(Match3ModulePath .. "Core/Match3CoverResolver")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3NeighborCoverHopAbilityRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 3, {
    {
      content = Match3Harness.Animal(1),
      cover = {
        type = "GreyCuteBall",
        hp = 1
      }
    },
    {
      content = Match3Harness.Animal(2)
    },
    {
      content = Match3Harness.Animal(3),
      cover = {
        type = "GreyCuteBall",
        hp = 1
      }
    }
  })
  local RuleContext = Match3Harness.Context(Board, Catalog)
  local Ability = Catalog.Get("Abilities", "NeighborCoverHop")
  local Original = Match3Util.Encode(Board)
  local First = Ability.Build(RuleContext, Board.cells[1].cover, Board.cells[1])[1]
  local Last = Ability.Build(RuleContext, Board.cells[3].cover, Board.cells[3])[1]
  Match3Harness.Eq(Match3Util.Encode(Board), Original, "\230\158\132\233\128\160\232\175\183\230\177\130\229\143\170\232\175\187")
  local FirstId, LastId = Board.cells[1].cover.id, Board.cells[3].cover.id
  local HostId = Board.cells[1].content.id
  if not Match3CoverResolver.Hop(Board, Catalog, First) then
    return Match3Failure.Reject("Tests/Abilities/Match3NeighborCoverHopAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local RandomAfterFirst = Match3Util.Encode(Board.rng)
  if Match3CoverResolver.Hop(Board, Catalog, Last) then
    return Match3Failure.Reject("\229\144\142\230\157\165\231\154\132\230\157\165\230\186\144\228\184\141\229\143\175\230\138\162\229\141\160")
  end
  if Match3CoverResolver.Hop(Board, Catalog, First) then
    return Match3Failure.Reject("\232\191\135\230\156\159\232\181\183\231\130\185\232\186\171\228\187\189\228\184\141\229\143\175\233\135\141\229\164\141\232\183\179")
  end
  Match3Harness.Eq(Match3Util.Encode(Board.rng), RandomAfterFirst)
  if Board.cells[2].cover.id ~= FirstId or Board.cells[3].cover.id ~= LastId then
    return Match3Failure.Reject("Tests/Abilities/Match3NeighborCoverHopAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Board.cells[1].content.id ~= HostId then
    return Match3Failure.Reject("Tests/Abilities/Match3NeighborCoverHopAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Blocker in ipairs({
    "rope",
    "hole",
    "nohost",
    "cover"
  }) do
    local Trial = Match3Harness.Board(1, 2, {
      {
        content = Match3Harness.Animal(1),
        cover = {
          type = "GreyCuteBall",
          hp = 1
        }
      },
      {
        content = Match3Harness.Animal(2)
      }
    })
    if "rope" == Blocker then
      Trial.level.ropes = {
        [Match3BoardModel.Edge(1, 1, 1, 2)] = true
      }
    elseif "hole" == Blocker then
      Trial.cells[2].hole = true
    elseif "nohost" == Blocker then
      Trial.cells[2].content = {type = "Coin", id = 100}
    else
      Trial.cells[2].cover = {
        type = "Cage",
        hp = 1,
        id = 100
      }
    end
    local RandomBefore = Match3Util.Encode(Trial.rng)
    if Match3CoverResolver.Hop(Trial, Catalog, Ability.Build(Match3Harness.Context(Trial, Catalog), Trial.cells[1].cover, Trial.cells[1])[1]) then
      return Match3Failure.Reject(Blocker)
    end
    Match3Harness.Eq(Match3Util.Encode(Trial.rng), RandomBefore)
  end
end

return Match3NeighborCoverHopAbilityRuleTests
