local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3CupboardFixtures = require(Match3ModulePath .. "Tests/Match3CupboardFixtures")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function ApplyHit(Board, Catalog, Position, AttackId, Runtime)
  return Match3Harness.Hit(Board, Catalog, function()
    local Requests = {
      {
        kind = "hit",
        r = Position.r,
        c = Position.c,
        attack = AttackId,
        source = "item"
      }
    }
    return Requests
  end, Runtime)
end

local function Match3CupboardEntityRuleTests(Catalog)
  for _, Policy in ipairs({
    "OpenOnly",
    "OpenAndCollect"
  }) do
    for _, Position in ipairs({
      {r = 2, c = 2},
      {r = 2, c = 3},
      {r = 3, c = 2},
      {r = 3, c = 3}
    }) do
      local Level = Match3CupboardFixtures.Level(Policy, 2)
      Match3LevelValidator.Check(Level, Catalog)
      local Board = Match3BoardModel.New(Level)
      local Head = Board.cells[6].content
      if Match3BoardModel.Query(Board, Board.cells[(Position.r - 1) * 4 + Position.c], "movable", Catalog) then
        return Match3Failure.Reject("Tests/Entities/Match3CupboardEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if not Match3BoardModel.QuerySlot(Board, Board.cells[(Position.r - 1) * 4 + Position.c], "content", "attackTarget", Catalog) then
        return Match3Failure.Reject("Tests/Entities/Match3CupboardEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      local Runtime = ApplyHit(Board, Catalog, Position, 1)
      local ExpectedHp = "OpenOnly" == Policy and 2 or 1
      if 0 ~= Head.state or Head.hp ~= ExpectedHp then
        return Match3Failure.Reject("Tests/Entities/Match3CupboardEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      for _, Duplicate in ipairs({
        {r = 2, c = 2},
        {r = 2, c = 3},
        {r = 3, c = 2},
        {r = 3, c = 3}
      }) do
        ApplyHit(Board, Catalog, Duplicate, 1, Runtime)
      end
      if Head.hp ~= ExpectedHp then
        return Match3Failure.Reject("\229\144\140\228\184\128\230\172\161\230\148\187\229\135\187\230\137\171\232\191\135\229\155\155\230\160\188\228\184\141\232\131\189\229\164\154\230\172\161\229\188\128\231\155\150/\230\137\163\233\165\188\229\185\178")
      end
      if Board.score ~= ("OpenOnly" == Policy and 0 or 10) then
        return Match3Failure.Reject("Tests/Entities/Match3CupboardEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if 0 ~= Board.goals[1].progress or Board.goals[2].progress ~= 2 - ExpectedHp then
        return Match3Failure.Reject("Tests/Entities/Match3CupboardEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      for AttackId = 2, ExpectedHp + 1 do
        ApplyHit(Board, Catalog, Position, AttackId, Runtime)
      end
      for _, Index in ipairs({
        6,
        7,
        10,
        11
      }) do
        if Board.cells[Index].content then
          return Match3Failure.Reject("\229\191\133\233\161\187\229\142\159\229\173\144\231\167\187\233\153\164\229\164\180\233\131\168\229\143\138\228\184\137Body")
        end
      end
      local Removed = 0
      for _, Event in ipairs(Board.events) do
        if Event.type == "Body" then
          return Match3Failure.Reject("Body\228\184\141\232\131\189\228\186\167\231\148\159\233\162\157\229\164\150\231\155\174\230\160\135/\229\136\134\230\149\176\228\186\139\228\187\182")
        end
        Removed = Removed + (Event.kind == "removed" and Event.type == "Cupboard" and 1 or 0)
      end
      if 1 ~= Removed or 1 ~= Board.goals[1].progress or 2 ~= Board.goals[2].progress or 20 ~= Board.score then
        return Match3Failure.Reject("Tests/Entities/Match3CupboardEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if not Match3BoardModel.Check(Board, Catalog) then
        return Match3Failure.Reject("Tests/Entities/Match3CupboardEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  local Covered = Match3BoardModel.New(Match3CupboardFixtures.Level("OpenOnly", 2, 1))
  Covered.cells[11].cover = Match3BoardModel.Entity(Covered, {type = "Cage", hp = 1})
  local Runtime = ApplyHit(Covered, Catalog, {r = 3, c = 3}, 1)
  ApplyHit(Covered, Catalog, {r = 3, c = 3}, 1, Runtime)
  if Covered.cells[11].cover or 1 ~= Covered.cells[6].content.state then
    return Match3Failure.Reject("\231\160\180\231\172\188\229\144\140\230\148\187\229\135\187\228\184\141\232\131\189\231\169\191\233\128\143Body\229\142\187\229\188\128\231\155\150")
  end
  ApplyHit(Covered, Catalog, {r = 3, c = 3}, 2, Runtime)
  if 0 ~= Covered.cells[6].content.state then
    return Match3Failure.Reject("Tests/Entities/Match3CupboardEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Grounded = Match3BoardModel.New(Match3CupboardFixtures.Level("OpenOnly", 2, 0))
  Grounded.cells[6].ground = Match3BoardModel.Entity(Grounded, {type = "Ice", hp = 2})
  Grounded.cells[11].ground = Match3BoardModel.Entity(Grounded, {type = "Ice", hp = 2})
  ApplyHit(Grounded, Catalog, {r = 3, c = 3}, 1)
  if 1 ~= Grounded.cells[6].content.hp or 2 ~= Grounded.cells[6].ground.hp or 1 ~= Grounded.cells[11].ground.hp then
    return Match3Failure.Reject("\228\188\164\229\174\179\233\135\141\229\174\154\229\144\145\229\143\170\233\153\144\229\134\133\229\174\185\229\177\130\239\188\140\228\184\141\232\131\189\230\138\138\229\174\158\233\153\133\230\160\188\231\154\132\229\134\176\229\177\130\232\189\172\230\137\147\229\164\180\233\131\168\230\160\188")
  end
  for _, InvalidField in ipairs({
    "policy",
    "dog",
    "state",
    "hp",
    "body"
  }) do
    local Level = Match3CupboardFixtures.Level("OpenOnly", 2, 1)
    if "policy" == InvalidField then
      Level.cells[6].content.openingPolicy = nil
    elseif "dog" == InvalidField then
      Level.cells[6].content.cupboardDogAmount = 3
    elseif "state" == InvalidField then
      Level.cells[6].content.state = 10
    elseif "hp" == InvalidField then
      Level.cells[6].content.hp = 11
    else
      Level.cells[11].content.headPos.r = 1
    end
    if Match3Failure.Try(Match3LevelValidator.Check, Level, Catalog) then
      return Match3Failure.Reject("\233\148\153\232\175\175\232\167\132\230\160\188\230\156\170\230\139\146\231\187\157\239\188\154" .. InvalidField)
    end
  end
  local Entity = {
    type = "Cupboard",
    hp = 2,
    state = 1,
    openingPolicy = "OpenAndCollect",
    cupboardDogAmount = 0
  }
  local Encoded = Match3Util.Encode(Entity)
  Catalog.Get("Entities", "Cupboard").Hit(nil, Entity)
  Match3Harness.Eq(Match3Util.Encode(Entity), Encoded, "\232\167\132\229\136\153Hit\228\184\141\232\131\189\229\142\159\229\156\176\228\191\174\230\148\185\232\190\147\229\133\165\229\191\171\231\133\167")
end

return Match3CupboardEntityRuleTests
