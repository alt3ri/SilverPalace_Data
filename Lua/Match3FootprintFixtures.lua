local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Footprint = require(Match3ModulePath .. "Core/Match3Footprint")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")
local Match3DamageResolver = require(Match3ModulePath .. "Core/Match3DamageResolver")
local Match3FootprintFixtures = {}

function Match3FootprintFixtures.Level(Catalog, TypeId, State, IceHp)
  local Shape = Match3Footprint.Shape({type = TypeId, state = State}, Catalog)
  local Level = {
    schemaVersion = 2,
    rows = Shape.rows + 2,
    cols = Shape.cols + 2,
    moves = 10,
    seed = 123,
    refill = false,
    allowDeadlock = true,
    cells = {},
    goals = {
      {
        kind = "Rescue",
        type = TypeId,
        count = 99
      }
    },
    items = {
      Hammer = 99,
      RocketH = 99,
      RocketV = 99
    }
  }
  for RowIndex = 1, Level.rows do
    for ColumnIndex = 1, Level.cols do
      Level.cells[(RowIndex - 1) * Level.cols + ColumnIndex] = {
        content = {
          type = "Animal",
          color = (RowIndex + ColumnIndex * 2) % 6 + 1
        }
      }
    end
  end
  for RowOffset = 0, Shape.rows - 1 do
    for ColumnOffset = 0, Shape.cols - 1 do
      local Cell = Level.cells[(RowOffset + 1) * Level.cols + ColumnOffset + 2]
      if 0 == RowOffset and 0 == ColumnOffset then
        Cell.underlay = {type = TypeId, state = State}
      else
        Cell.underlay = {
          type = "Body",
          headItemType = TypeId,
          headPos = {r = 2, c = 2}
        }
      end
      if IceHp then
        Cell.ground = {type = "Ice", hp = IceHp}
      end
    end
  end
  return Level
end

function Match3FootprintFixtures.CheckEntity(Catalog, TypeId, State, ExpectedWidth, ExpectedHeight)
  local Level = Match3FootprintFixtures.Level(Catalog, TypeId, State, 2)
  Match3LevelValidator.Check(Level, Catalog)
  local Board = Match3BoardModel.New(Level)
  local Parts, Shape = Match3Footprint.Parts(Board, 2, 2, "underlay", Catalog)
  if Shape.cols ~= ExpectedWidth or Shape.rows ~= ExpectedHeight or #Parts ~= ExpectedWidth * ExpectedHeight then
    return Match3Failure.Reject("Tests/Match3FootprintFixtures.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local RuleContext = Match3Harness.Context(Board, Catalog)
  local HeadCell = Match3BoardModel.Get(Board, 2, 2)
  local Head = HeadCell.underlay
  if 0 ~= #Catalog.Get("Entities", TypeId).Stable(RuleContext, Head, HeadCell) then
    return Match3Failure.Reject("Tests/Match3FootprintFixtures.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3BoardModel.Query(Board, HeadCell, "movable", Catalog) then
    return Match3Failure.Reject("Tests/Match3FootprintFixtures.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3BoardModel.Query(Board, HeadCell, "matchable", Catalog) then
    return Match3Failure.Reject("Tests/Match3FootprintFixtures.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local DirectResult = Catalog.Get("Entities", TypeId).Hit(RuleContext, Head, HeadCell, {source = "item"})
  if DirectResult.remove or DirectResult.loss or not not DirectResult.effects then
    return Match3Failure.Reject("Tests/Match3FootprintFixtures.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Requests = {}
  for _, Part in ipairs(Parts) do
    for DuplicateIndex = 1, 2 do
      Requests[#Requests + 1] = {
        kind = "hit",
        r = Part.r,
        c = Part.c,
        attack = 1,
        source = "item"
      }
    end
  end
  local Runtime = Match3DamageResolver.NewRuntime()
  Match3DamageResolver.Apply(Board, Catalog, RuleContext, Requests, Runtime)
  for _, Part in ipairs(Parts) do
    if 1 ~= Match3BoardModel.Get(Board, Part.r, Part.c).ground.hp then
      return Match3Failure.Reject("Tests/Match3FootprintFixtures.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  if HeadCell.underlay ~= Head or 0 ~= #Catalog.Get("Entities", TypeId).Stable(RuleContext, Head, HeadCell) then
    return Match3Failure.Reject("Tests/Match3FootprintFixtures.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Requests = {}
  for _, Part in ipairs(Parts) do
    Requests[#Requests + 1] = {
      kind = "hit",
      r = Part.r,
      c = Part.c,
      attack = 2,
      source = "special"
    }
  end
  Match3DamageResolver.Apply(Board, Catalog, RuleContext, Requests, Runtime)
  local BeforeScore = Board.score
  Requests = Catalog.Get("Entities", TypeId).Stable(RuleContext, Head, HeadCell)
  if 1 ~= #Requests or #Requests[1].parts ~= #Parts then
    return Match3Failure.Reject("Tests/Match3FootprintFixtures.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Requests[2] = Requests[1]
  Match3DamageResolver.Apply(Board, Catalog, RuleContext, Requests, Runtime)
  for _, Part in ipairs(Parts) do
    if Match3BoardModel.Get(Board, Part.r, Part.c).underlay then
      return Match3Failure.Reject("Tests/Match3FootprintFixtures.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local RescueCount = 0
  for _, Event in ipairs(Board.events) do
    RescueCount = RescueCount + (Event.kind == "rescued" and 1 or 0)
    if Event.kind == "removed" and (Event.type == TypeId or Event.type == "Body") then
      return Match3Failure.Reject("Tests/Match3FootprintFixtures.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  if 1 ~= RescueCount or 1 ~= Board.goals[1].progress or Board.score ~= BeforeScore then
    return Match3Failure.Reject("Tests/Match3FootprintFixtures.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3Failure.Expose(Match3FootprintFixtures)
