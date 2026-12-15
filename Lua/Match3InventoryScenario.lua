local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3InventoryScenario = {}

function Match3InventoryScenario.Build(Kind)
  local Level = Match3Util.Copy(require(Match3ModulePath .. "Data/Match3RewardProductionDemoLevel"))
  local Command = {
    kind = "item",
    item = "RocketH",
    r = 3,
    c = 1
  }
  Level.id = "Inventory" .. Kind
  if "SixItems" == Kind then
    Level.itemSlots = nil
    Level.cells[12].content.propList = {}
    for Index, ItemId in ipairs({
      "Shuffle",
      "Hammer",
      "ForceSwap",
      "Wand",
      "RocketH",
      "RocketV"
    }) do
      Level.items[ItemId] = 20
      Level.cells[12].content.propList[Index] = {
        item = ItemId,
        count = Index + 1
      }
    end
  elseif "Pair" == Kind then
    Level.cells[14].content = {
      type = "Gift",
      color = 4,
      propList = {
        {item = "Hammer", count = 3},
        {item = "RocketH", count = 2}
      }
    }
  elseif "Moved" == Kind then
    Level.cells[6].content = {type = "Animal", color = 2}
    Level.cells[8].content = {type = "Animal", color = 2}
    Command = {
      kind = "swap",
      r = 3,
      c = 2,
      tr = 2,
      tc = 2
    }
  elseif "Hidden" == Kind then
    Level.itemSlots = {"RocketH", "RocketV"}
  elseif "Normal" ~= Kind then
    return Match3Failure.Reject("\230\156\170\231\159\165\229\186\147\229\173\152\230\161\136\228\190\139\239\188\154" .. tostring(Kind))
  end
  return Level, Command
end

return Match3Failure.Expose(Match3InventoryScenario)
