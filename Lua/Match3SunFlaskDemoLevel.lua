local Match3SunFlaskDemoLevel = {
  schemaVersion = 2,
  id = "SunFlaskDemo",
  name = "\233\152\179\229\133\137\231\147\182\229\136\134\229\177\130\228\184\142\230\173\187\228\186\161\232\191\158\233\148\129",
  rows = 5,
  cols = 5,
  moves = 30,
  seed = 20261022,
  refill = false,
  allowDeadlock = true,
  cells = {},
  goals = {
    {
      kind = "EntityClear",
      type = "SunFlask",
      count = 99
    }
  },
  items = {
    Hammer = 30,
    RocketH = 20,
    RocketV = 20,
    ForceSwap = 20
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
  },
  source = {
    kind = "synthetic",
    adaptations = {
      "\229\183\178\230\152\142\231\161\174\231\154\132\229\174\152\230\150\1851\226\128\1483\229\177\130\229\143\1383\195\1513\230\173\187\228\186\161\231\136\134\231\130\184\239\188\155\233\157\158\230\157\165\230\186\144\229\133\179\229\184\131\229\177\128",
      "movementPolicy\228\184\186\233\161\185\231\155\174\230\152\190\229\188\143\228\189\156\232\128\133\233\128\137\230\139\169\239\188\140\228\184\141\229\163\176\231\167\176\229\174\152\230\150\185\231\188\186\231\156\129\231\167\187\229\138\168\230\128\167\239\188\155collectCount\230\156\170\232\167\163\233\135\138\239\188\140\228\184\141\230\182\136\232\180\185"
    }
  }
}
for RowIndex = 1, 5 do
  for ColumnIndex = 1, 5 do
    Match3SunFlaskDemoLevel.cells[(RowIndex - 1) * 5 + ColumnIndex] = {
      content = {
        type = "Animal",
        color = (RowIndex + ColumnIndex) % 6 + 1
      }
    }
  end
end
Match3SunFlaskDemoLevel.cells[1].content = {
  type = "SunFlask",
  hp = 2,
  movementPolicy = "FallAndSwap"
}
Match3SunFlaskDemoLevel.cells[13].content = {
  type = "SunFlask",
  hp = 1,
  movementPolicy = "Fixed"
}
Match3SunFlaskDemoLevel.cells[14].content = {
  type = "SunFlask",
  hp = 1,
  movementPolicy = "Fixed"
}
Match3SunFlaskDemoLevel.cells[14].ground = {type = "Ice", hp = 3}
Match3SunFlaskDemoLevel.cells[19].content = {type = "Snow", hp = 3}
Match3SunFlaskDemoLevel.cells[23].content = {
  type = "SunFlask",
  hp = 3,
  movementPolicy = "Fixed"
}
return Match3SunFlaskDemoLevel
