local Match3CupboardDemoLevel = {
  schemaVersion = 2,
  id = "CupboardDemo",
  rows = 7,
  cols = 7,
  moves = 20,
  seed = 611,
  refill = false,
  allowDeadlock = true,
  goals = {
    {
      kind = "EntityClear",
      type = "Cupboard",
      count = 99
    },
    {
      kind = "LayerClear",
      type = "Cupboard",
      count = 999
    }
  },
  items = {
    Hammer = 99,
    RocketH = 99,
    RocketV = 99,
    Shuffle = 99,
    ForceSwap = 99,
    Wand = 99
  },
  itemSlots = {
    "Hammer",
    "RocketH",
    "RocketV",
    "Wand"
  },
  stars = {
    100,
    500,
    1000
  },
  cells = {}
}
for RowIndex = 1, 7 do
  for ColumnIndex = 1, 7 do
    Match3CupboardDemoLevel.cells[(RowIndex - 1) * 7 + ColumnIndex] = {
      content = {
        type = "Animal",
        color = (RowIndex + ColumnIndex * 2) % 6 + 1
      }
    }
  end
end
for _, Example in ipairs({
  {
    Row = 2,
    Column = 2,
    State = 1,
    Hp = 2,
    Policy = "OpenOnly"
  },
  {
    Row = 2,
    Column = 5,
    State = 1,
    Hp = 2,
    Policy = "OpenAndCollect"
  },
  {
    Row = 5,
    Column = 2,
    State = 0,
    Hp = 1,
    Policy = "OpenOnly"
  }
}) do
  for RowOffset = 0, 1 do
    for ColumnOffset = 0, 1 do
      local Entity
      if 0 == RowOffset and 0 == ColumnOffset then
        Entity = {
          type = "Cupboard",
          hp = Example.Hp,
          state = Example.State,
          openingPolicy = Example.Policy,
          cupboardDogAmount = 0
        }
      else
        Entity = {
          type = "Body",
          headItemType = "Cupboard",
          headPos = {
            r = Example.Row,
            c = Example.Column
          }
        }
      end
      Match3CupboardDemoLevel.cells[(Example.Row + RowOffset - 1) * 7 + Example.Column + ColumnOffset].content = Entity
    end
  end
end
return Match3CupboardDemoLevel
