local Match3HoneyProductionDemoLevel = {
  schemaVersion = 2,
  id = "HoneyProductionDemo",
  name = "\232\156\130\232\156\156\231\189\144\232\147\132\231\167\175\227\128\129\231\160\180\231\162\142\228\184\142\230\149\163\229\184\131",
  rows = 7,
  cols = 7,
  moves = 20,
  seed = 21024,
  refill = false,
  allowDeadlock = true,
  cells = {},
  goals = {
    {
      kind = "EntityClear",
      type = "Honey",
      count = 99
    },
    {kind = "Score", count = 999999}
  },
  stars = {
    100,
    500,
    1000
  },
  items = {
    Hammer = 99,
    RocketH = 99,
    RocketV = 99,
    ForceSwap = 99
  },
  itemSlots = {
    "Hammer",
    "RocketH",
    "RocketV",
    "ForceSwap"
  },
  source = {
    kind = "synthetic",
    adaptations = {
      "\229\155\186\229\174\154\228\184\137\228\184\170\229\144\136\230\179\149\229\174\191\228\184\187\239\188\140\233\161\185\231\155\174\229\177\128\233\131\168\233\154\143\230\156\186\230\149\163\229\184\131\228\184\148\228\184\141\232\182\179\232\174\161\231\155\174\230\160\135"
    }
  }
}
for CellIndex = 1, 49 do
  Match3HoneyProductionDemoLevel.cells[CellIndex] = {
    content = {type = "Snow", hp = 5}
  }
end
for ColorId, CellIndex in ipairs({
  1,
  10,
  19
}) do
  Match3HoneyProductionDemoLevel.cells[CellIndex].content = {type = "Animal", color = ColorId}
end
Match3HoneyProductionDemoLevel.cells[7] = {
  content = {type = "Animal", color = 4},
  cover = {type = "Cage", hp = 1}
}
Match3HoneyProductionDemoLevel.cells[14] = {
  content = {type = "Animal", color = 5},
  cover = {type = "Honey", hp = 1}
}
Match3HoneyProductionDemoLevel.cells[25].content = {
  type = "HoneyBottle",
  hp = 3,
  honeys = 4
}
return Match3HoneyProductionDemoLevel
