local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3Context = require(Match3ModulePath .. "Core/Match3Context")
local Match3DamageResolver = require(Match3ModulePath .. "Core/Match3DamageResolver")
local Match3Harness = {}

function Match3Harness.Eq(Actual, Expected, Message)
  if not Match3Util.Equal(Actual, Expected) then
    return Match3Failure.Reject((Message or "\230\150\173\232\168\128\229\164\177\232\180\165") .. " actual(" .. type(Actual) .. ")=" .. Match3Util.Encode(Actual) .. " expected(" .. type(Expected) .. ")=" .. Match3Util.Encode(Expected))
  end
end

function Match3Harness.Board(Rows, Cols, Cells)
  local Level = {
    schemaVersion = 2,
    rows = Rows,
    cols = Cols,
    moves = 10,
    seed = 123,
    refill = false,
    allowDeadlock = true,
    cells = Cells or {},
    goals = {
      {kind = "Score", count = 999999}
    },
    items = {
      Shuffle = 9,
      Hammer = 9,
      ForceSwap = 9,
      Wand = 9,
      RocketH = 9,
      RocketV = 9
    }
  }
  return Match3BoardModel.New(Level)
end

function Match3Harness.Animal(Color, Special)
  local AnimalSpec = {
    type = "Animal",
    color = Color,
    special = Special
  }
  return AnimalSpec
end

function Match3Harness.Hit(Board, Catalog, Effects, DamageRuntime)
  local RuleContext = Match3Context.New(Board, Catalog)
  DamageRuntime = DamageRuntime or Match3DamageResolver.NewRuntime()
  Match3DamageResolver.Apply(Board, Catalog, RuleContext, Effects(RuleContext), DamageRuntime)
  return DamageRuntime
end

function Match3Harness.Context(Board, Catalog)
  return Match3Context.New(Board, Catalog)
end

return Match3Failure.Expose(Match3Harness)
