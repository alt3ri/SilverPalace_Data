local Match3RoostDemoLevel = {
  schemaVersion = 2,
  id = "RoostDemo",
  name = "\233\184\161\231\170\157\232\147\132\231\167\175\227\128\129\229\173\181\229\140\150\228\184\142\231\166\187\230\149\163\230\159\147\233\187\132",
  rows = 7,
  cols = 7,
  moves = 20,
  seed = 21022,
  refill = false,
  allowDeadlock = true,
  cells = {},
  goals = {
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
      "\231\139\172\231\171\139\229\173\181\229\140\150\228\186\164\230\142\165\231\155\152\239\188\140\231\155\174\230\160\135\230\140\137\233\161\185\231\155\174\229\155\186\229\174\154\232\161\140\229\136\151\233\128\137\231\130\185"
    }
  }
}
for CellIndex = 1, 49 do
  Match3RoostDemoLevel.cells[CellIndex] = {
    content = {type = "Snow", hp = 5}
  }
end
for ColorId, CellIndex in ipairs({
  1,
  10,
  19
}) do
  Match3RoostDemoLevel.cells[CellIndex].content = {type = "Animal", color = ColorId}
end
Match3RoostDemoLevel.cells[7].content = {type = "Animal", color = 6}
Match3RoostDemoLevel.cells[14].content = {
  type = "Animal",
  color = 2,
  special = "Bomb"
}
Match3RoostDemoLevel.cells[21] = {
  content = {type = "Animal", color = 3},
  cover = {type = "Cage", hp = 1}
}
Match3RoostDemoLevel.cells[25].content = {
  type = "Roost",
  hp = 3,
  throwCount = 3
}
return Match3RoostDemoLevel
