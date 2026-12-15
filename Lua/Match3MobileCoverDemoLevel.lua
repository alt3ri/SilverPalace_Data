local Match3MobileCoverDemoLevel = {
  schemaVersion = 2,
  id = "MobileCoverDemo",
  name = "\231\167\187\229\138\168\232\166\134\231\155\150\228\184\142\230\175\155\231\144\131\229\136\134\232\163\130",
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
      type = "GreyCuteBall",
      count = 30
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
      "\229\174\152\230\150\185\231\129\176/\232\164\144\230\175\155\231\144\131\231\139\172\231\171\139\229\189\146\228\184\128\230\161\136\228\190\139\239\188\155\233\157\158\229\142\159\231\137\136\229\133\179\229\141\161/\233\128\137\230\139\169\229\153\168"
    }
  }
}
for RowIndex = 1, 5 do
  for ColumnIndex = 1, 5 do
    Match3MobileCoverDemoLevel.cells[(RowIndex - 1) * 5 + ColumnIndex] = {
      content = {
        type = "Animal",
        color = (RowIndex + ColumnIndex) % 6 + 1
      }
    }
  end
end
Match3MobileCoverDemoLevel.cells[1].content.color = 1
Match3MobileCoverDemoLevel.cells[2].content.color = 2
Match3MobileCoverDemoLevel.cells[3].content.color = 1
Match3MobileCoverDemoLevel.cells[7].content.color = 1
Match3MobileCoverDemoLevel.cells[22].cover = {
  type = "GreyCuteBall",
  hp = 1
}
Match3MobileCoverDemoLevel.cells[24].cover = {
  type = "BrownCuteBall"
}
return Match3MobileCoverDemoLevel
