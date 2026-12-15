local Match3BombExplosionDemoLevel = {
  schemaVersion = 2,
  id = "BombExplosionDemo",
  name = "\231\130\184\229\188\185UMG\230\142\165\229\133\165\230\160\183\228\190\139",
  rows = 5,
  cols = 5,
  moves = 20,
  seed = 20261021,
  cells = {},
  goals = {
    {kind = "Score", count = 999999}
  },
  items = {
    Hammer = 20,
    Wand = 20,
    RocketH = 20,
    RocketV = 20
  },
  itemSlots = {
    "Hammer",
    "Wand",
    "RocketH",
    "RocketV"
  },
  stars = {
    100,
    500,
    1000
  },
  source = {
    kind = "synthetic",
    adaptations = {
      "\231\139\172\231\171\139UMG\230\149\153\231\168\139\239\188\140\230\151\160\229\142\159\229\167\139\230\157\165\230\186\144\231\188\150\229\143\183"
    }
  }
}
for RowIndex = 1, 5 do
  for ColumnIndex = 1, 5 do
    Match3BombExplosionDemoLevel.cells[(RowIndex - 1) * 5 + ColumnIndex] = {
      content = {
        type = "Animal",
        color = (RowIndex + ColumnIndex) % 6 + 1
      }
    }
  end
end
Match3BombExplosionDemoLevel.cells[1].content.color = 1
Match3BombExplosionDemoLevel.cells[2].content.color = 2
Match3BombExplosionDemoLevel.cells[3].content.color = 1
Match3BombExplosionDemoLevel.cells[7].content.color = 1
Match3BombExplosionDemoLevel.cells[13].content.special = "Bomb"
return Match3BombExplosionDemoLevel
