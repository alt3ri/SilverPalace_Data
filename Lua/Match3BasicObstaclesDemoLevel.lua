local Match3BasicObstaclesDemoLevel = {
  schemaVersion = 2,
  id = "BasicObstaclesDemo",
  name = "\229\159\186\231\161\128\233\154\156\231\162\141\239\188\154\228\186\145\229\157\151\227\128\129\231\189\144\227\128\129\230\151\160\230\149\140\227\128\129\230\175\146\230\182\178\228\184\142\232\156\130\232\156\156",
  rows = 6,
  cols = 6,
  moves = 40,
  seed = 20261022,
  refill = false,
  allowDeadlock = true,
  cells = {},
  goals = {
    {kind = "Score", count = 999999}
  },
  items = {
    Hammer = 60,
    RocketH = 30,
    RocketV = 30,
    ForceSwap = 30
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
      "\229\159\186\231\161\128\233\154\156\231\162\141\231\139\172\231\171\139\232\181\132\228\186\167\228\186\164\230\142\165\239\188\140\228\184\141\229\134\146\229\133\133\230\157\165\230\186\144\229\133\179\229\141\161\230\136\150\229\142\159\231\137\136\233\128\137\231\130\185"
    }
  }
}
for RowIndex = 1, 6 do
  for ColumnIndex = 1, 6 do
    Match3BasicObstaclesDemoLevel.cells[(RowIndex - 1) * 6 + ColumnIndex] = {
      content = {
        type = "Animal",
        color = (RowIndex + ColumnIndex) % 6 + 1
      }
    }
  end
end
Match3BasicObstaclesDemoLevel.cells[1].content.color = 1
Match3BasicObstaclesDemoLevel.cells[2].content.color = 2
Match3BasicObstaclesDemoLevel.cells[3].content.color = 1
Match3BasicObstaclesDemoLevel.cells[8].content.color = 1
Match3BasicObstaclesDemoLevel.cells[19].content = {type = "GemCloud", hp = 3}
Match3BasicObstaclesDemoLevel.cells[20].content = {type = "DigCloud", hp = 3}
Match3BasicObstaclesDemoLevel.cells[21].content = {type = "SugarJar", hp = 3}
Match3BasicObstaclesDemoLevel.cells[22].content = {
  type = "SuperBlocker"
}
Match3BasicObstaclesDemoLevel.cells[23].content = {type = "Octopus"}
Match3BasicObstaclesDemoLevel.cells[24].content = {type = "Venom", hp = 1}
Match3BasicObstaclesDemoLevel.cells[26].cover = {type = "Honey", hp = 1}
Match3BasicObstaclesDemoLevel.cells[26].ground = {type = "Ice", hp = 2}
Match3BasicObstaclesDemoLevel.cells[28].content = {type = "Roost", hp = 3}
return Match3BasicObstaclesDemoLevel
