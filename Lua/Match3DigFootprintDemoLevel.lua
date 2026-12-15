local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3DigFootprintDemoLevel = Match3Util.Copy(require(Match3ModulePath .. "Data/Match3DigWindowDemoLevel"))
Match3DigFootprintDemoLevel.id = "DigFootprintDemo"
Match3DigFootprintDemoLevel.name = "\230\140\150\229\156\176\239\188\154\229\164\154\230\160\188\229\136\134\230\137\185\230\152\190\233\156\178\239\188\143\230\149\180\229\157\151\233\128\128\229\156\186\239\188\143\233\155\170\230\128\170\229\174\140\230\149\180\229\140\186\229\159\159"
Match3DigFootprintDemoLevel.allowDeadlock = nil
Match3DigFootprintDemoLevel.goals = {
  {
    kind = "EntityClear",
    type = "SnowMonster",
    count = 1
  },
  {
    kind = "Rescue",
    type = "SeaBear",
    count = 1
  },
  {
    kind = "EntityClear",
    type = "GemCloud",
    count = 1
  }
}
Match3DigFootprintDemoLevel.digMode.footprintPolicy = "VisiblePartsAtomicV1"
Match3DigFootprintDemoLevel.digMode.stages[1].gates = {
  {
    r = 9,
    c = 9,
    slot = "content"
  }
}
Match3DigFootprintDemoLevel.digMode.stages[2].gates = {
  {
    r = 13,
    c = 9,
    slot = "content"
  }
}
for _, RowIndex in ipairs({9, 13}) do
  Match3DigFootprintDemoLevel.cells[(RowIndex - 1) * 9 + 5].content = {
    type = "Animal",
    color = (RowIndex * 2 + 5) % 6 + 1
  }
end
Match3DigFootprintDemoLevel.cells[81].content = {type = "Snow", hp = 1}
Match3DigFootprintDemoLevel.cells[117].content = {type = "Snow", hp = 5}

local function AddFootprint(Head, RowIndex, ColumnIndex, Height, Width, Slot)
  for RowOffset = 0, Height - 1 do
    for ColumnOffset = 0, Width - 1 do
      local Cell = Match3DigFootprintDemoLevel.cells[(RowIndex + RowOffset - 1) * 9 + ColumnIndex + ColumnOffset]
      if 0 == RowOffset and 0 == ColumnOffset then
        Cell[Slot] = Match3Util.Copy(Head)
      else
        Cell[Slot] = {
          type = "Body",
          headItemType = Head.type,
          headPos = {r = RowIndex, c = ColumnIndex}
        }
      end
    end
  end
end

AddFootprint({
  type = "Cupboard",
  hp = 1,
  state = 0,
  openingPolicy = "OpenOnly",
  cupboardDogAmount = 0
}, 3, 6, 2, 2, "content")
AddFootprint({
  type = "SnowMonster",
  targetPolicy = "SeededLegalV1"
}, 9, 3, 2, 2, "content")
AddFootprint({type = "SeaBear"}, 9, 6, 3, 3, "underlay")
Match3DigFootprintDemoLevel.cells[87].ground = {type = "Ice", hp = 1}
return Match3DigFootprintDemoLevel
