local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3InitializationResolver = require(Match3ModulePath .. "Core/Match3InitializationResolver")
local Match3Footprint = require(Match3ModulePath .. "Core/Match3Footprint")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")

local function MakeBoard(Rows, Columns, EntityType, States, Count)
  local Cells, Mask = {}, {}
  for RowIndex = 1, Rows do
    for ColumnIndex = 1, Columns do
      Cells[#Cells + 1] = {
        content = Match3Harness.Animal((RowIndex + ColumnIndex) % 6 + 1),
        ground = {type = "Ice", hp = 1}
      }
      Mask[#Mask + 1] = {r = RowIndex, c = ColumnIndex}
    end
  end
  local Board = Match3Harness.Board(Rows, Columns, Cells)
  Board.level.initializers = {
    {
      id = "Flags",
      kind = "SeaFlag",
      selectionPolicy = "SeededPackingV1",
      groups = {
        {
          entityType = EntityType,
          states = States,
          count = Count,
          cells = Mask
        }
      }
    }
  }
  return Board
end

local function Match3SeaFlagMechanismRuleTests(Catalog)
  for _, Shape in ipairs({
    {
      Type = "SeaBear",
      State = 0,
      Rows = 3,
      Columns = 3
    },
    {
      Type = "SeaSeal",
      State = 0,
      Rows = 2,
      Columns = 3
    },
    {
      Type = "SeaSeal",
      State = 10,
      Rows = 3,
      Columns = 2
    },
    {
      Type = "SeaPenguin",
      State = 0,
      Rows = 2,
      Columns = 1
    },
    {
      Type = "SeaPenguin",
      State = 10,
      Rows = 1,
      Columns = 2
    }
  }) do
    local Before = MakeBoard(Shape.Rows, Shape.Columns, Shape.Type, {
      Shape.State
    }, 1)
    local Encoded = Match3Util.Encode(Before)
    local Board = Match3InitializationResolver.Apply(Before, Catalog)
    if 1 ~= Board.initializationResults[1].count then
      return Match3Failure.Reject("Tests/Mechanisms/Match3SeaFlagMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local Parts = Match3Footprint.Parts(Board, 1, 1, "underlay", Catalog)
    if #Parts ~= Shape.Rows * Shape.Columns then
      return Match3Failure.Reject("Tests/Mechanisms/Match3SeaFlagMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Board.cells[1].underlay.type ~= Shape.Type or Board.cells[1].underlay.state ~= Shape.State then
      return Match3Failure.Reject("Tests/Mechanisms/Match3SeaFlagMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3Harness.Eq(Match3Util.Encode(Before), Encoded)
    if Board.moves ~= Before.moves or Board.revision ~= Before.revision or 0 ~= Board.score or 0 ~= #Board.commands then
      return Match3Failure.Reject("Tests/Mechanisms/Match3SeaFlagMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Match3Failure.Try(Match3InitializationResolver.Apply, Board, Catalog) then
      return Match3Failure.Reject("\228\184\141\232\131\189\233\135\141\229\164\141\229\136\157\229\167\139\229\140\150\229\144\140\228\184\128\230\163\139\231\155\152")
    end
  end
  for Seed = 1, 40 do
    local Before = MakeBoard(2, 3, "SeaPenguin", {0, 10}, 3)
    Before.rng.state = Seed
    local Board = Match3InitializationResolver.Apply(Before, Catalog)
    if 3 ~= Board.initializationResults[1].count then
      return Match3Failure.Reject("Tests/Mechanisms/Match3SeaFlagMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3Harness.Eq(Match3InitializationResolver.Apply(Before, Catalog), Board)
    if not Match3Footprint.Check(Board, Catalog) then
      return Match3Failure.Reject("Tests/Mechanisms/Match3SeaFlagMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local Mixed = MakeBoard(3, 4, "SeaPenguin", {0, 10}, 3)
  local Seal = Match3Util.Copy(Mixed.level.initializers[1].groups[1])
  Seal.entityType, Seal.count = "SeaSeal", 1
  Mixed.level.initializers[1].groups[2] = Seal
  if 4 ~= Match3InitializationResolver.Apply(Mixed, Catalog).initializationResults[1].count then
    return Match3Failure.Reject("Tests/Mechanisms/Match3SeaFlagMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Existing = MakeBoard(2, 4, "SeaPenguin", {0, 10}, 3)
  Existing.cells[1].underlay = Match3BoardModel.Entity(Existing, {type = "SeaPenguin", state = 0})
  Existing.cells[5].underlay = Match3BoardModel.Entity(Existing, {
    type = "Body",
    headItemType = "SeaPenguin",
    headPos = {r = 1, c = 1}
  })
  local Preserved = Match3InitializationResolver.Apply(Existing, Catalog)
  Match3Harness.Eq(Preserved.cells[1].underlay, Existing.cells[1].underlay)
  Match3Harness.Eq(Preserved.cells[5].underlay, Existing.cells[5].underlay)
  if 3 ~= Preserved.initializationResults[1].count or not Match3Footprint.Check(Preserved, Catalog) then
    return Match3Failure.Reject("Tests/Mechanisms/Match3SeaFlagMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Multiple = MakeBoard(2, 2, "SeaPenguin", {0, 10}, 1)
  Multiple.level.initializers[1].id = "B"
  Multiple.level.initializers[2] = Match3Util.Copy(Multiple.level.initializers[1])
  Multiple.level.initializers[2].id = "A"
  local FirstOrder = Match3InitializationResolver.Apply(Multiple, Catalog)
  Multiple.level.initializers[1], Multiple.level.initializers[2] = Multiple.level.initializers[2], Multiple.level.initializers[1]
  local SecondOrder = Match3InitializationResolver.Apply(Multiple, Catalog)
  Match3Harness.Eq(FirstOrder.cells, SecondOrder.cells)
  Match3Harness.Eq(FirstOrder.rng, SecondOrder.rng)
  Match3Harness.Eq(FirstOrder.initializationResults, SecondOrder.initializationResults)
  if FirstOrder.initializationResults[1].id ~= "A" or FirstOrder.initializationResults[2].id ~= "B" then
    return Match3Failure.Reject("Tests/Mechanisms/Match3SeaFlagMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local SeaFlag = Catalog.Get("Mechanisms", "SeaFlag")
  local IsolatedRule = Match3Util.Copy(SeaFlag)
  
  function IsolatedRule.BuildInitialization(Layout, Definition, RuleCatalog, RandomState)
    local Requests = SeaFlag.BuildInitialization(Layout, Definition, RuleCatalog, RandomState)
    Layout.moves = -1
    Layout.cells[1].content = nil
    return Requests
  end
  
  local IsolatedCatalog = {}
  
  function IsolatedCatalog.Get(Category, Id)
    if "Mechanisms" == Category and "SeaFlag" == Id then
      return Match3Failure.Expose(IsolatedRule)
    end
    return Catalog.Get(Category, Id)
  end
  
  local Isolated = MakeBoard(2, 1, "SeaPenguin", {0}, 1)
  local Clean = Match3InitializationResolver.Apply(Isolated, IsolatedCatalog)
  if Clean.moves ~= Isolated.moves or not Clean.cells[1].content then
    return Match3Failure.Reject("Tests/Mechanisms/Match3SeaFlagMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Mutations = {
    function(Level)
      Level.initializers = false
    end,
    function(Level)
      Level.initializers = {unknown = true}
    end,
    function(Level)
      Level.initializers[1].selectionPolicy = nil
    end,
    function(Level)
      Level.initializers[1].groups[1].entityType = "Animal"
    end,
    function(Level)
      Level.initializers[1].groups[1].count = 0
    end,
    function(Level)
      Level.initializers[1].groups[1].states = {20}
    end,
    function(Level)
      Level.initializers[1].groups[1].cells[1].c = 0
    end,
    function(Level)
      Level.initializers[1].groups[1].cells[2] = Level.initializers[1].groups[1].cells[1]
    end,
    function(Level)
      Level.initializers[1].groups[1].cells[1].unknown = true
    end,
    function(Level)
      Level.initializers[1].groups[1].states = {0, 0}
    end,
    function(Level)
      Level.initializers[1].groups[1].unknown = true
    end,
    function(Level)
      Level.initializers[1].unknown = true
    end,
    function(Level)
      Level.initializers[2] = Match3Util.Copy(Level.initializers[1])
    end,
    function(Level)
      Level.cells[1].hole = true
    end,
    function(Level)
      Level.initializers[1].kind = "Rope"
    end
  }
  for _, Mutate in ipairs(Mutations) do
    local Before = MakeBoard(2, 3, "SeaPenguin", {0, 10}, 3)
    Mutate(Before.level)
    if Match3Failure.Try(Match3InitializationResolver.Check, Before.level, Catalog) then
      return Match3Failure.Reject("\233\157\158\230\179\149\229\136\157\229\167\139\229\140\150\228\184\141\232\131\189\233\157\153\233\187\152\230\142\165\229\143\151")
    end
    local InvalidEncoded = Match3Util.Encode(Before)
    if Match3Failure.Try(Match3InitializationResolver.Apply, Before, Catalog) then
      return Match3Failure.Reject("Tests/Mechanisms/Match3SeaFlagMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3Harness.Eq(Match3Util.Encode(Before), InvalidEncoded)
  end
  local Impossible = MakeBoard(2, 3, "SeaPenguin", {10}, 3)
  local Encoded = Match3Util.Encode(Impossible)
  if Match3Failure.Try(Match3InitializationResolver.Apply, Impossible, Catalog) then
    return Match3Failure.Reject("Tests/Mechanisms/Match3SeaFlagMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(Impossible), Encoded)
  local NoFlags = Match3Harness.Board(1, 1)
  if Match3InitializationResolver.Apply(NoFlags, Catalog) ~= NoFlags or not not NoFlags.initializationResults then
    return Match3Failure.Reject("Tests/Mechanisms/Match3SeaFlagMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3SeaFlagMechanismRuleTests
