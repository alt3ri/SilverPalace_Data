local Match3IcicleDemoLevel = {
  schemaVersion = 2,
  id = "IcicleDemo",
  name = "\229\134\176\230\159\177\229\136\134\229\177\130\227\128\129\230\136\170\230\150\173\228\184\142\232\167\163\233\153\164",
  rows = 5,
  cols = 5,
  moves = 5,
  seed = 188,
  refill = false,
  allowDeadlock = true,
  cells = {},
  edgeObstacles = {
    ["3,3:3,4"] = {
      entity = {type = "Icicle", hp = 2}
    },
    ["1,2:2,2"] = {
      entity = {type = "Icicle", hp = 1}
    },
    ["4,1:4,2"] = {
      entity = {type = "Icicle", hp = 3}
    },
    ["4,5:5,5"] = {
      entity = {type = "Icicle", hp = 1}
    }
  },
  goals = {
    {
      kind = "EntityClear",
      type = "Icicle",
      count = 4
    }
  },
  items = {
    Hammer = 30,
    RocketH = 10,
    RocketV = 10,
    ForceSwap = 10
  },
  itemSlots = {
    "Hammer",
    "RocketH",
    "RocketV",
    "ForceSwap"
  },
  stars = {
    100,
    500,
    1500
  }
}
for RowIndex = 1, Match3IcicleDemoLevel.rows do
  for ColumnIndex = 1, Match3IcicleDemoLevel.cols do
    Match3IcicleDemoLevel.cells[(RowIndex - 1) * Match3IcicleDemoLevel.cols + ColumnIndex] = {
      content = {
        type = "Animal",
        color = (RowIndex + ColumnIndex * 2) % 6 + 1
      }
    }
  end
end
Match3IcicleDemoLevel.cells[13].content.special = "LineH"
return Match3IcicleDemoLevel
